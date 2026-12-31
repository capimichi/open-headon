// Package controllers adapts WebSocket connections to the room service: it
// upgrades the HTTP request, runs one reader and one writer goroutine per
// client, decodes text frames as JSON control messages, forwards binary frames
// opaquely and handles pings, limits and cleanup on disconnect.
package controllers

import (
	"encoding/json"
	"net/http"
	"time"

	"github.com/gorilla/websocket"

	"open-headon/server/internal/entities"
	"open-headon/server/internal/models"
	"open-headon/server/internal/repositories"
	"open-headon/server/internal/services"
)

const (
	// MaxMessageBytes is the largest accepted WebSocket message (64 KiB).
	MaxMessageBytes = 64 * 1024
	// SendBuffer is the per-client outbound queue length.
	SendBuffer = 256
	// PingPeriod is how often the server pings an idle client.
	PingPeriod = 15 * time.Second
	// PongTimeout is how long a client may stay silent before being dropped.
	PongTimeout = 30 * time.Second
	// WriteTimeout bounds every single write.
	WriteTimeout = 10 * time.Second
)

// WSController serves /ws.
type WSController struct {
	rooms *services.RoomService
	// upgrader accepts any Origin: the server is a public relay with no cookie
	// auth, and the Web client is served from another origin.
	upgrader websocket.Upgrader
}

// NewWSController builds the controller.
func NewWSController(rooms *services.RoomService) *WSController {
	return &WSController{
		rooms: rooms,
		upgrader: websocket.Upgrader{
			ReadBufferSize:  4096,
			WriteBufferSize: 4096,
			CheckOrigin:     func(r *http.Request) bool { return true },
		},
	}
}

// ServeHTTP upgrades the request and runs the connection until it closes.
func (c *WSController) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	conn, err := c.upgrader.Upgrade(w, r, nil)
	if err != nil {
		// Upgrade already wrote the HTTP error.
		return
	}
	client := entities.NewClient(SendBuffer)
	writerDone := make(chan struct{})
	go func() {
		c.writeLoop(conn, client)
		close(writerDone)
	}()
	c.readLoop(conn, client)
	// readLoop already queued peer_left (if any) and closed the output: wait
	// for the writer to flush what is queued before closing the connection.
	<-writerDone
	_ = conn.Close()
}

// readLoop reads frames from conn and dispatches them until an error or a
// close frame. On exit it detaches the client from its room, notifies the
// peer with peer_left and stops the writer goroutine.
func (c *WSController) readLoop(conn *websocket.Conn, client *entities.Client) {
	defer func() {
		action, peer := c.rooms.Leave(client)
		if peer != nil && (action == repositories.LeftHost || action == repositories.LeftGuest) {
			c.send(peer, models.PeerLeftMessage{Type: "peer_left"})
		}
		client.CloseOutput()
	}()
	conn.SetReadLimit(MaxMessageBytes)
	_ = conn.SetReadDeadline(time.Now().Add(PongTimeout))
	conn.SetPongHandler(func(string) error {
		return conn.SetReadDeadline(time.Now().Add(PongTimeout))
	})
	for {
		kind, payload, err := conn.ReadMessage()
		if err != nil {
			return
		}
		_ = conn.SetReadDeadline(time.Now().Add(PongTimeout))
		switch kind {
		case websocket.TextMessage:
			if !c.handleText(client, payload) {
				return
			}
		case websocket.BinaryMessage:
			c.rooms.Relay(client, payload)
		}
	}
}

// writeLoop is the only goroutine that writes on conn. It drains the client's
// outbound queue, pings on a ticker and, once the client is closed, flushes
// what is queued and sends a close frame before returning.
func (c *WSController) writeLoop(conn *websocket.Conn, client *entities.Client) {
	defer conn.Close()
	ticker := time.NewTicker(PingPeriod)
	defer ticker.Stop()
	write := func(frame entities.OutboundFrame) bool {
		_ = conn.SetWriteDeadline(time.Now().Add(WriteTimeout))
		kind := websocket.BinaryMessage
		if frame.Kind == entities.FrameText {
			kind = websocket.TextMessage
		}
		return conn.WriteMessage(kind, frame.Payload) == nil
	}
	for {
		select {
		case frame := <-client.Out:
			if !write(frame) {
				return
			}
		case <-ticker.C:
			_ = conn.SetWriteDeadline(time.Now().Add(WriteTimeout))
			if err := conn.WriteMessage(websocket.PingMessage, nil); err != nil {
				return
			}
		case <-client.Done():
			for {
				select {
				case frame := <-client.Out:
					if !write(frame) {
						return
					}
				default:
					_ = conn.SetWriteDeadline(time.Now().Add(WriteTimeout))
					_ = conn.WriteMessage(websocket.CloseMessage,
						websocket.FormatCloseMessage(websocket.CloseNormalClosure, ""))
					return
				}
			}
		}
	}
}

// handleText decodes one control message and applies it. It returns false
// when the connection must be closed (malformed request).
func (c *WSController) handleText(client *entities.Client, payload []byte) bool {
	var env models.Envelope
	if err := json.Unmarshal(payload, &env); err != nil {
		c.sendError(client, models.ErrBadRequest)
		return false
	}
	switch env.Type {
	case "create":
		var req models.CreateRequest
		if err := json.Unmarshal(payload, &req); err != nil {
			c.sendError(client, models.ErrBadRequest)
			return false
		}
		if c.rooms.InRoom(client) {
			c.sendError(client, models.ErrBadRequest)
			return false
		}
		code, maxPlayers, errCode := c.rooms.Create(client, req.MaxPlayers)
		if errCode != "" {
			c.sendError(client, errCode)
			return true
		}
		c.send(client, models.CreatedMessage{Type: "created", Code: code, MaxPlayers: maxPlayers})
		return true

	case "join":
		var req models.JoinRequest
		if err := json.Unmarshal(payload, &req); err != nil {
			c.sendError(client, models.ErrBadRequest)
			return false
		}
		if c.rooms.InRoom(client) {
			c.sendError(client, models.ErrBadRequest)
			return false
		}
		host, errCode := c.rooms.Join(client, req.Code)
		if errCode != "" {
			c.sendError(client, errCode)
			return true
		}
		c.send(client, models.JoinedMessage{Type: "joined", Code: req.Code})
		if host != nil {
			c.send(host, models.PeerJoinedMessage{Type: "peer_joined"})
		}
		return true

	default:
		c.sendError(client, models.ErrBadRequest)
		return false
	}
}

// sendError queues an error message for client.
func (c *WSController) sendError(client *entities.Client, code string) {
	c.send(client, models.ErrorMessage{Type: "error", Code: code})
}

// send queues a JSON control message for client. The payload is encoded now so
// the channel holds immutable bytes.
func (c *WSController) send(client *entities.Client, msg any) {
	payload, err := json.Marshal(msg)
	if err != nil {
		return
	}
	client.TrySend(entities.OutboundFrame{Kind: entities.FrameText, Payload: payload})
}
