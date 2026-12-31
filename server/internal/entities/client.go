// Package entities holds the domain structs shared by the server layers.
// It imports only the standard library; in particular it knows nothing about
// the WebSocket library (the controller adapts the concrete connection).
package entities

import "sync"

// FrameKind distinguishes WebSocket text frames (control JSON) from binary
// frames (opaque game payloads).
type FrameKind int

const (
	FrameText FrameKind = iota
	FrameBinary
)

// OutboundFrame is one message queued for delivery to a client.
type OutboundFrame struct {
	Kind    FrameKind
	Payload []byte
}

// Client is one connected WebSocket. Out is the buffered channel drained by
// the single writer goroutine of the controller (gorilla/websocket allows
// only one concurrent writer per connection). Out is never closed: Done is
// closed to tell the writer to drain and finish, so concurrent TrySend calls
// from other connections never panic.
type Client struct {
	Out       chan OutboundFrame
	done      chan struct{}
	closeOnce sync.Once
}

// NewClient builds a client with an output buffer.
func NewClient(buffer int) *Client {
	return &Client{
		Out:  make(chan OutboundFrame, buffer),
		done: make(chan struct{}),
	}
}

// Done is closed when the client has been detached and the writer must finish.
func (c *Client) Done() <-chan struct{} { return c.done }

// TrySend queues a frame without blocking. It returns false when the client is
// closed or its buffer is full: the caller decides whether to drop it.
func (c *Client) TrySend(frame OutboundFrame) bool {
	select {
	case <-c.done:
		return false
	default:
	}
	select {
	case c.Out <- frame:
		return true
	default:
		return false
	}
}

// CloseOutput signals the writer goroutine to drain what is queued and finish.
// Safe to call more than once.
func (c *Client) CloseOutput() {
	c.closeOnce.Do(func() { close(c.done) })
}
