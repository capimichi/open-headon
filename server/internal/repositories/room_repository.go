// Package repositories keeps the in-memory room table. Every state transition
// runs under the same mutex, so multi-step rules (room cap, join of a room
// whose idle timer just expired, guest leaving and re-arming the timer) are
// atomic and cannot race with the periodic expiry sweep.
package repositories

import (
	"sync"
	"time"

	"open-headon/server/internal/entities"
)

// JoinResult is the outcome of an atomic join.
type JoinResult int

const (
	JoinOK JoinResult = iota
	JoinNotFound
	JoinFull
	JoinInvalidCode
)

type entry struct {
	room      *entities.Room
	expiresAt time.Time // zero while a guest is present: no expiry
}

// RoomRepository is the only owner of the room map.
type RoomRepository struct {
	mu       sync.RWMutex
	rooms    map[string]*entry
	maxRooms int
	idleTTL  time.Duration
	now      func() time.Time
}

// NewRoomRepository builds the repository. maxRooms is the hard cap on live
// rooms; idleTTL is how long a room without a guest stays alive.
func NewRoomRepository(maxRooms int, idleTTL time.Duration) *RoomRepository {
	return &RoomRepository{
		rooms:    make(map[string]*entry),
		maxRooms: maxRooms,
		idleTTL:  idleTTL,
		now:      time.Now,
	}
}

// SetClock replaces the time source (tests).
func (r *RoomRepository) SetClock(now func() time.Time) {
	r.mu.Lock()
	r.now = now
	r.mu.Unlock()
}

// purgeLocked removes expired rooms. Caller holds r.mu (write).
func (r *RoomRepository) purgeLocked(now time.Time) {
	for code, e := range r.rooms {
		if e.room.Guest == nil && !e.expiresAt.IsZero() && !now.Before(e.expiresAt) {
			delete(r.rooms, code)
		}
	}
}

// PurgeExpired removes expired rooms and returns their codes. The janitor
// calls it periodically; Create/Join also call it lazily under the same lock.
func (r *RoomRepository) PurgeExpired() []string {
	r.mu.Lock()
	defer r.mu.Unlock()
	now := r.now()
	var expired []string
	for code, e := range r.rooms {
		if e.room.Guest == nil && !e.expiresAt.IsZero() && !now.Before(e.expiresAt) {
			expired = append(expired, code)
			delete(r.rooms, code)
		}
	}
	return expired
}

// CreateResult is the outcome of an atomic create.
type CreateResult int

const (
	CreateOK CreateResult = iota
	CreateBusy
	CreateDuplicate
)

// CreateIfRoom inserts a new room for host when the table has free space.
// An existing code is never overwritten.
func (r *RoomRepository) CreateIfRoom(code string, maxPlayers int, host *entities.Client) CreateResult {
	r.mu.Lock()
	defer r.mu.Unlock()
	now := r.now()
	r.purgeLocked(now)
	if _, exists := r.rooms[code]; exists {
		return CreateDuplicate
	}
	if len(r.rooms) >= r.maxRooms {
		return CreateBusy
	}
	r.rooms[code] = &entry{
		room:      &entities.Room{Code: code, MaxPlayers: maxPlayers, Host: host},
		expiresAt: now.Add(r.idleTTL),
	}
	return CreateOK
}

// Join atomically attaches guest to the room or reports why not. A room whose
// idle timer expired is removed and reported as not found.
func (r *RoomRepository) Join(code string, guest *entities.Client) JoinResult {
	r.mu.Lock()
	defer r.mu.Unlock()
	now := r.now()
	e, ok := r.rooms[code]
	if !ok {
		return JoinNotFound
	}
	if e.room.Guest == nil && !e.expiresAt.IsZero() && !now.Before(e.expiresAt) {
		delete(r.rooms, code)
		return JoinNotFound
	}
	if e.room.Guest != nil || 1 >= e.room.MaxPlayers {
		return JoinFull
	}
	e.room.Guest = guest
	e.expiresAt = time.Time{}
	return JoinOK
}

// Leave removes client from the room it belongs to and reports what happened.
// Leaving as host deletes the room (and the guest is told via the returned
// other client); leaving as guest clears the guest slot, re-arms the idle
// timer and keeps the room waitable for a new guest.
type LeaveAction int

const (
	LeftNothing LeaveAction = iota
	LeftHost
	LeftGuest
)

func (r *RoomRepository) Leave(code string, client *entities.Client) (LeaveAction, *entities.Client) {
	r.mu.Lock()
	defer r.mu.Unlock()
	e, ok := r.rooms[code]
	if !ok {
		return LeftNothing, nil
	}
	if e.room.Host == client {
		other := e.room.Guest
		delete(r.rooms, code)
		return LeftHost, other
	}
	if e.room.Guest == client {
		e.room.Guest = nil
		e.expiresAt = r.now().Add(r.idleTTL)
		return LeftGuest, e.room.Host
	}
	return LeftNothing, nil
}

// RoomOf returns the code of the room client is in (empty when none).
func (r *RoomRepository) RoomOf(client *entities.Client) string {
	r.mu.RLock()
	defer r.mu.RUnlock()
	for code, e := range r.rooms {
		if e.room.HasMember(client) {
			return code
		}
	}
	return ""
}

// PeerOf returns the other member of client's room (nil when none).
func (r *RoomRepository) PeerOf(client *entities.Client) *entities.Client {
	r.mu.RLock()
	defer r.mu.RUnlock()
	for _, e := range r.rooms {
		if e.room.HasMember(client) {
			return e.room.Other(client)
		}
	}
	return nil
}

// HasRoom reports whether a live room with the code exists (expired rooms are
// treated as absent).
func (r *RoomRepository) HasRoom(code string) bool {
	r.mu.RLock()
	defer r.mu.RUnlock()
	e, ok := r.rooms[code]
	if !ok {
		return false
	}
	return !(e.room.Guest == nil && !e.expiresAt.IsZero() && !r.now().Before(e.expiresAt))
}

// Count returns the number of rooms currently stored.
func (r *RoomRepository) Count() int {
	r.mu.RLock()
	defer r.mu.RUnlock()
	return len(r.rooms)
}
