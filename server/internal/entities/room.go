package entities

// Room is a lobby waiting for or hosting a second player. Host is set at
// creation; Guest is nil until someone joins. Every field is guarded by the
// repository lock: the service never exposes a Room pointer outside it.
type Room struct {
	Code       string
	MaxPlayers int
	Host       *Client
	Guest      *Client
}

// Other returns the peer of c inside the room (or nil).
func (r *Room) Other(c *Client) *Client {
	if c == nil {
		return nil
	}
	if r.Host == c {
		return r.Guest
	}
	if r.Guest == c {
		return r.Host
	}
	return nil
}

// HasMember reports whether c belongs to the room.
func (r *Room) HasMember(c *Client) bool {
	return c != nil && (r.Host == c || r.Guest == c)
}
