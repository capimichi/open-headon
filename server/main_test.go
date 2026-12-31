package main

import (
	"encoding/json"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gorilla/websocket"

	"open-headon/server/internal/helpers"
)

type testConn struct {
	t    *testing.T
	conn *websocket.Conn
}

func dial(t *testing.T, url string) *testConn {
	t.Helper()
	conn, _, err := websocket.DefaultDialer.Dial(url, nil)
	if err != nil {
		t.Fatalf("dial: %v", err)
	}
	return &testConn{t: t, conn: conn}
}

func (c *testConn) sendJSON(v any) {
	c.t.Helper()
	b, err := json.Marshal(v)
	if err != nil {
		c.t.Fatal(err)
	}
	if err := c.conn.WriteMessage(websocket.TextMessage, b); err != nil {
		c.t.Fatalf("write json: %v", err)
	}
}

func (c *testConn) sendText(s string) {
	c.t.Helper()
	if err := c.conn.WriteMessage(websocket.TextMessage, []byte(s)); err != nil {
		c.t.Fatalf("write text: %v", err)
	}
}

func (c *testConn) sendBinary(b []byte) {
	c.t.Helper()
	if err := c.conn.WriteMessage(websocket.BinaryMessage, b); err != nil {
		c.t.Fatalf("write binary: %v", err)
	}
}

// read returns the kind and payload of the next frame within 2 seconds.
func (c *testConn) read() (int, []byte) {
	c.t.Helper()
	_ = c.conn.SetReadDeadline(time.Now().Add(2 * time.Second))
	kind, payload, err := c.conn.ReadMessage()
	if err != nil {
		c.t.Fatalf("read: %v", err)
	}
	return kind, payload
}

func (c *testConn) readJSON() map[string]any {
	c.t.Helper()
	kind, payload := c.read()
	if kind != websocket.TextMessage {
		c.t.Fatalf("expected text frame, got kind %d (%q)", kind, payload)
	}
	var m map[string]any
	if err := json.Unmarshal(payload, &m); err != nil {
		c.t.Fatalf("bad json %q: %v", payload, err)
	}
	return m
}

func (c *testConn) expectType(want string) map[string]any {
	c.t.Helper()
	m := c.readJSON()
	if m["type"] != want {
		c.t.Fatalf("message type = %v, want %s (%v)", m["type"], want, m)
	}
	return m
}

// expectNothing asserts that no frame arrives within 150 ms.
func (c *testConn) expectNothing() {
	c.t.Helper()
	_ = c.conn.SetReadDeadline(time.Now().Add(150 * time.Millisecond))
	kind, payload, err := c.conn.ReadMessage()
	if err == nil {
		c.t.Fatalf("unexpected frame kind=%d payload=%q", kind, payload)
	}
}

func (c *testConn) close() { _ = c.conn.Close() }

func newTestServer(t *testing.T, maxRooms int) string {
	t.Helper()
	mux, _ := build(maxRooms, 15*time.Minute)
	srv := httptest.NewServer(mux)
	t.Cleanup(srv.Close)
	return "ws" + strings.TrimPrefix(srv.URL, "http") + "/ws"
}

func createRoom(c *testConn) string {
	c.t.Helper()
	c.sendJSON(map[string]any{"type": "create", "max_players": 2})
	m := c.expectType("created")
	code, _ := m["code"].(string)
	if !helpers.ValidCode(code) {
		c.t.Fatalf("created code %q is not valid", code)
	}
	if m["max_players"] != float64(2) {
		c.t.Fatalf("max_players = %v", m["max_players"])
	}
	return code
}

func TestCreateFormat(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	defer host.close()
	code := createRoom(host)
	if len(code) != helpers.CodeLength {
		t.Fatalf("code length = %d", len(code))
	}
	if strings.ContainsAny(code, "IO01") {
		t.Fatalf("code %q contains ambiguous characters", code)
	}
}

func TestJoinRelayAndFull(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	defer host.close()
	code := createRoom(host)

	guest := dial(t, url)
	defer guest.close()
	guest.sendJSON(map[string]any{"type": "join", "code": code})
	joined := guest.expectType("joined")
	if joined["code"] != code {
		t.Fatalf("joined code = %v", joined["code"])
	}
	host.expectType("peer_joined")

	// Binary relay both ways, opaque bytes.
	host.sendBinary([]byte{0x11, 0x22, 0x33})
	kind, payload := guest.read()
	if kind != websocket.BinaryMessage || string(payload) != "\x11\x22\x33" {
		t.Fatalf("host->guest relay = kind %d %v", kind, payload)
	}
	guest.sendBinary([]byte{0xAA})
	kind, payload = host.read()
	if kind != websocket.BinaryMessage || string(payload) != "\xaa" {
		t.Fatalf("guest->host relay = kind %d %v", kind, payload)
	}

	// A third player is refused.
	third := dial(t, url)
	defer third.close()
	third.sendJSON(map[string]any{"type": "join", "code": code})
	errMsg := third.expectType("error")
	if errMsg["code"] != "full" {
		t.Fatalf("third join error = %v", errMsg["code"])
	}
}

func TestJoinErrors(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	defer host.close()
	code := createRoom(host)

	c := dial(t, url)
	defer c.close()
	c.sendJSON(map[string]any{"type": "join", "code": "ABCD1"})
	if m := c.expectType("error"); m["code"] != "invalid_code" {
		t.Fatalf("malformed code error = %v", m["code"])
	}
	c.sendJSON(map[string]any{"type": "join", "code": "abcde"})
	if m := c.expectType("error"); m["code"] != "invalid_code" {
		t.Fatalf("lowercase code error = %v", m["code"])
	}
	// Unknown but well-formed code (retry once in case of the 1/33M collision).
	for i := 0; i < 2; i++ {
		c.sendJSON(map[string]any{"type": "join", "code": "ZZZZZ"})
		m := c.expectType("error")
		if code == "ZZZZZ" {
			t.Skip("random collision with ZZZZZ")
		}
		if m["code"] != "not_found" {
			t.Fatalf("unknown code error = %v", m["code"])
		}
	}
}

func TestMalformedControlClosesConnection(t *testing.T) {
	url := newTestServer(t, 100)
	c := dial(t, url)
	defer c.close()
	c.sendText("{")
	if m := c.expectType("error"); m["code"] != "bad_request" {
		t.Fatalf("malformed json error = %v", m["code"])
	}
	_ = c.conn.SetReadDeadline(time.Now().Add(2 * time.Second))
	if _, _, err := c.conn.ReadMessage(); err == nil {
		t.Fatal("connection should be closed after bad_request")
	}
}

func TestGuestDisconnectNotifiesHostAndRoomStaysOpen(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	defer host.close()
	code := createRoom(host)

	guest := dial(t, url)
	guest.sendJSON(map[string]any{"type": "join", "code": code})
	guest.expectType("joined")
	host.expectType("peer_joined")
	guest.close()

	host.expectType("peer_left")

	// Guest left in lobby: room re-armed, a new guest can join.
	guest2 := dial(t, url)
	defer guest2.close()
	guest2.sendJSON(map[string]any{"type": "join", "code": code})
	guest2.expectType("joined")
	host.expectType("peer_joined")
}

func TestAbruptGuestDropNotifiesHost(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	defer host.close()
	code := createRoom(host)

	guest := dial(t, url)
	guest.sendJSON(map[string]any{"type": "join", "code": code})
	guest.expectType("joined")
	host.expectType("peer_joined")
	// Close the TCP connection without a WebSocket close frame.
	_ = guest.conn.UnderlyingConn().Close()

	host.expectType("peer_left")
}

func TestHostLeaveNotifiesGuestAndFreesCode(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	code := createRoom(host)

	guest := dial(t, url)
	defer guest.close()
	guest.sendJSON(map[string]any{"type": "join", "code": code})
	guest.expectType("joined")
	host.expectType("peer_joined")
	host.close()

	guest.expectType("peer_left")

	// Code is freed: another player cannot join it, and the host can reuse
	// nothing — the room no longer exists.
	other := dial(t, url)
	defer other.close()
	other.sendJSON(map[string]any{"type": "join", "code": code})
	if m := other.expectType("error"); m["code"] != "not_found" {
		t.Fatalf("join freed code -> %v", m["code"])
	}
}

func TestRoomCapBusy(t *testing.T) {
	url := newTestServer(t, 2)
	a := dial(t, url)
	defer a.close()
	b := dial(t, url)
	defer b.close()
	createRoom(a)
	createRoom(b)

	c := dial(t, url)
	defer c.close()
	c.sendJSON(map[string]any{"type": "create", "max_players": 2})
	if m := c.expectType("error"); m["code"] != "busy" {
		t.Fatalf("create over cap -> %v", m["code"])
	}
}

func TestOversizeFrameDropsConnection(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	defer host.close()
	code := createRoom(host)
	guest := dial(t, url)
	defer guest.close()
	guest.sendJSON(map[string]any{"type": "join", "code": code})
	guest.expectType("joined")
	host.expectType("peer_joined")

	big := make([]byte, 64*1024+1)
	if err := guest.conn.WriteMessage(websocket.BinaryMessage, big); err != nil {
		t.Fatalf("write big: %v", err)
	}
	// The server drops the guest and tells the host.
	host.expectType("peer_left")
	_ = guest.conn.SetReadDeadline(time.Now().Add(2 * time.Second))
	if _, _, err := guest.conn.ReadMessage(); err == nil {
		t.Fatal("guest connection should be closed after oversize frame")
	}
}

func TestSecondCreateOrJoinOnSameConnectionRejected(t *testing.T) {
	url := newTestServer(t, 100)
	host := dial(t, url)
	defer host.close()
	code := createRoom(host)
	host.sendJSON(map[string]any{"type": "create", "max_players": 2})
	if m := host.expectType("error"); m["code"] != "bad_request" {
		t.Fatalf("second create -> %v", m["code"])
	}
	_ = code
}
