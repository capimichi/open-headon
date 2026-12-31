// Package services implements the room rules on top of the repository: create,
// join, leave and relay of binary frames. It knows nothing about WebSocket
// frames; the controller turns JSON and binary frames into calls.
package services

import (
	"open-headon/server/internal/entities"
	"open-headon/server/internal/helpers"
	"open-headon/server/internal/models"
	"open-headon/server/internal/repositories"
)

// RoomService owns the room lifecycle.
type RoomService struct {
	repo *repositories.RoomRepository
}

// NewRoomService builds the service over an existing repository.
func NewRoomService(repo *repositories.RoomRepository) *RoomService {
	return &RoomService{repo: repo}
}

// Create makes a room with a fresh code. maxPlayers is clamped to
// [1, models.MaxPlayersLimit]. Errors are protocol error codes (models.Err*).
func (s *RoomService) Create(host *entities.Client, maxPlayers int) (code string, clamped int, errCode string) {
	if maxPlayers <= 0 || maxPlayers > models.MaxPlayersLimit {
		maxPlayers = models.MaxPlayersLimit
	}
	for attempt := 0; attempt < 32; attempt++ {
		candidate, err := helpers.GenerateCode()
		if err != nil {
			return "", 0, models.ErrBusy
		}
		switch s.repo.CreateIfRoom(candidate, maxPlayers, host) {
		case repositories.CreateOK:
			return candidate, maxPlayers, ""
		case repositories.CreateBusy:
			return "", 0, models.ErrBusy
		case repositories.CreateDuplicate:
			continue // fresh random code collided: retry
		}
	}
	return "", 0, models.ErrBusy
}

// Join attaches guest to the room with the code. On success the host is
// returned so the caller can send it peer_joined.
func (s *RoomService) Join(guest *entities.Client, code string) (host *entities.Client, errCode string) {
	if !helpers.ValidCode(code) {
		return nil, models.ErrInvalidCode
	}
	switch s.repo.Join(code, guest) {
	case repositories.JoinOK:
		return s.repo.PeerOf(guest), ""
	case repositories.JoinFull:
		return nil, models.ErrFull
	default:
		return nil, models.ErrNotFound
	}
}

// Leave detaches client from its room and returns what happened and the peer
// to notify (the guest when the host left, the host when the guest left; nil
// when the client was not in a room).
func (s *RoomService) Leave(client *entities.Client) (repositories.LeaveAction, *entities.Client) {
	code := s.repo.RoomOf(client)
	if code == "" {
		return repositories.LeftNothing, nil
	}
	return s.repo.Leave(code, client)
}

// InRoom reports whether client already belongs to a room.
func (s *RoomService) InRoom(client *entities.Client) bool {
	return s.repo.RoomOf(client) != ""
}

// Relay forwards an opaque binary payload to the other member of the sender's
// room. A slow peer whose output buffer is full loses the frame rather than
// blocking the sender's read loop; the next snapshot replaces it.
func (s *RoomService) Relay(from *entities.Client, payload []byte) {
	peer := s.repo.PeerOf(from)
	if peer == nil {
		return
	}
	peer.TrySend(entities.OutboundFrame{Kind: entities.FrameBinary, Payload: payload})
}

// PurgeExpired drops rooms whose idle timer ran out (called by the janitor and
// lazily by Create/Join).
func (s *RoomService) PurgeExpired() []string {
	return s.repo.PurgeExpired()
}
