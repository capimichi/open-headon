package controllers

import (
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gorilla/websocket"

	"open-headon/server/internal/repositories"
	"open-headon/server/internal/services"
)

// TestServerPingsIdleClient checks that the server sends WS pings on an idle
// connection and keeps it alive across one ping period.
func TestServerPingsIdleClient(t *testing.T) {
	repo := repositories.NewRoomRepository(10, time.Minute)
	svc := services.NewRoomService(repo)
	ws := NewWSController(svc)
	srv := httptest.NewServer(ws)
	defer srv.Close()

	url := "ws" + strings.TrimPrefix(srv.URL, "http")
	conn, _, err := websocket.DefaultDialer.Dial(url, nil)
	if err != nil {
		t.Fatalf("dial: %v", err)
	}
	defer conn.Close()
	pingSeen := make(chan struct{}, 1)
	conn.SetPingHandler(func(appData string) error {
		t.Logf("ping received at %s", time.Now().Format("15:04:05.000"))
		select {
		case pingSeen <- struct{}{}:
		default:
		}
		return conn.WriteControl(websocket.PongMessage, []byte(appData), time.Now().Add(time.Second))
	})
	// Read in background so control frames are processed.
	go func() {
		for {
			if _, _, err := conn.ReadMessage(); err != nil {
				return
			}
		}
	}()
	select {
	case <-pingSeen:
	case <-time.After(PingPeriod + 2*time.Second):
		t.Fatal("no ping received")
	}
}
