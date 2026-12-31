// Package models holds the JSON DTOs of the control protocol and the error
// codes. Only the standard library is imported.
//
// Control messages are WebSocket text frames; every frame is one JSON object
// with a "type" field:
//
//	client -> server: {"type":"create","max_players":2}
//	                  {"type":"join","code":"ABCDE"}
//	server -> client: {"type":"created","code":"ABCDE","max_players":2}
//	                  {"type":"joined","code":"ABCDE"}
//	                  {"type":"peer_joined"}
//	                  {"type":"peer_left"}
//	                  {"type":"error","code":"not_found"}
//
// WebSocket binary frames are relayed verbatim to the other member of the
// room: the game protocol inside them is opaque to the server.
package models

// Error codes of the "error" message.
const (
	ErrNotFound    = "not_found"
	ErrFull        = "full"
	ErrInvalidCode = "invalid_code"
	ErrBusy        = "busy"
	ErrBadRequest  = "bad_request"
)

// MaxPlayersLimit is the largest room the server accepts.
const MaxPlayersLimit = 2

type CreateRequest struct {
	Type       string `json:"type"`
	MaxPlayers int    `json:"max_players"`
}

type JoinRequest struct {
	Type string `json:"type"`
	Code string `json:"code"`
}

type CreatedMessage struct {
	Type       string `json:"type"`
	Code       string `json:"code"`
	MaxPlayers int    `json:"max_players"`
}

type JoinedMessage struct {
	Type string `json:"type"`
	Code string `json:"code"`
}

type PeerJoinedMessage struct {
	Type string `json:"type"`
}

type PeerLeftMessage struct {
	Type string `json:"type"`
}

type ErrorMessage struct {
	Type string `json:"type"`
	Code string `json:"code"`
}

// Envelope peeks at the "type" field before decoding the full message.
type Envelope struct {
	Type string `json:"type"`
}
