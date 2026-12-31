package services

import (
	"testing"
	"time"

	"open-headon/server/internal/entities"
	"open-headon/server/internal/models"
	"open-headon/server/internal/repositories"
)

type fakeClock struct{ t time.Time }

func (c *fakeClock) now() time.Time          { return c.t }
func (c *fakeClock) advance(d time.Duration) { c.t = c.t.Add(d) }

func newTestService(maxRooms int, ttl time.Duration) (*RoomService, *repositories.RoomRepository, *fakeClock) {
	clk := &fakeClock{t: time.Unix(1_000_000, 0)}
	repo := repositories.NewRoomRepository(maxRooms, ttl)
	repo.SetClock(clk.now)
	return NewRoomService(repo), repo, clk
}

func TestCreateJoinLeave(t *testing.T) {
	svc, repo, _ := newTestService(10, 15*time.Minute)
	host := entities.NewClient(8)
	guest := entities.NewClient(8)

	code, maxPlayers, errCode := svc.Create(host, 2)
	if errCode != "" || maxPlayers != 2 || len(code) != 5 {
		t.Fatalf("Create = %q,%d,%q", code, maxPlayers, errCode)
	}
	if !svc.InRoom(host) {
		t.Fatal("host not in room after create")
	}
	if _, errCode := svc.Join(guest, code); errCode != "" {
		t.Fatalf("Join = %q", errCode)
	}
	if repo.PeerOf(host) != guest || repo.PeerOf(guest) != host {
		t.Fatal("peers not wired")
	}

	// Guest leaves: room stays, host is notified, idle timer re-armed.
	action, peer := svc.Leave(guest)
	if action != repositories.LeftGuest || peer != host {
		t.Fatalf("Leave(guest) = %v,%v", action, peer)
	}
	if !svc.InRoom(host) {
		t.Fatal("host should still be in room")
	}
	if svc.InRoom(guest) {
		t.Fatal("guest still in room")
	}
	// Host can receive a new guest.
	guest2 := entities.NewClient(8)
	if _, errCode := svc.Join(guest2, code); errCode != "" {
		t.Fatalf("second Join = %q", errCode)
	}
	// Host leaves: room removed and guest notified.
	action, peer = svc.Leave(host)
	if action != repositories.LeftHost || peer != guest2 {
		t.Fatalf("Leave(host) = %v,%v", action, peer)
	}
	if svc.InRoom(guest2) || repo.Count() != 0 {
		t.Fatal("room should be gone after host left")
	}
}

func TestJoinErrors(t *testing.T) {
	svc, _, _ := newTestService(10, 15*time.Minute)
	host := entities.NewClient(8)
	guest1 := entities.NewClient(8)
	guest2 := entities.NewClient(8)
	code, _, _ := svc.Create(host, 2)

	if _, errCode := svc.Join(guest1, "ABCD1"); errCode != models.ErrInvalidCode {
		t.Fatalf("malformed code -> %q", errCode)
	}
	if _, errCode := svc.Join(guest1, "ZZZZZ"); errCode == "" {
		// ZZZZZ could in theory collide with the random code (1/32^5); retry with a different one.
		if code == "ZZZZZ" {
			t.Skip("random collision")
		}
	} else if errCode != models.ErrNotFound {
		t.Fatalf("unknown code -> %q", errCode)
	}
	// create clamps bad max_players to the server limit
	if _, mp, _ := svc.Create(entities.NewClient(8), 99); mp != models.MaxPlayersLimit {
		t.Fatalf("max_players clamp = %d", mp)
	}
	if _, errCode := svc.Join(guest1, code); errCode != "" {
		t.Fatalf("Join guest1 = %q", errCode)
	}
	if _, errCode := svc.Join(guest2, code); errCode != models.ErrFull {
		t.Fatalf("Join full -> %q", errCode)
	}
}

func TestIdleExpiryCancelAndRearm(t *testing.T) {
	svc, repo, clk := newTestService(10, 15*time.Minute)
	host := entities.NewClient(8)
	guest := entities.NewClient(8)
	code, _, _ := svc.Create(host, 2)

	// At 14 min the room is still joinable; joining cancels the timer.
	clk.advance(14 * time.Minute)
	if _, errCode := svc.Join(guest, code); errCode != "" {
		t.Fatalf("Join before expiry = %q", errCode)
	}
	clk.advance(2 * time.Hour)
	if svc.PurgeExpired() != nil {
		t.Fatal("room with guest must not expire")
	}
	if repo.Count() != 1 {
		t.Fatal("room with guest was purged")
	}

	// Guest leaves in lobby: timer re-armed for 15 min from now.
	svc.Leave(guest)
	clk.advance(10 * time.Minute)
	if svc.PurgeExpired() != nil {
		t.Fatal("re-armed room purged too early")
	}
	clk.advance(5 * time.Minute)
	if expired := svc.PurgeExpired(); len(expired) != 1 || expired[0] != code {
		t.Fatalf("expired = %v, want [%s]", expired, code)
	}
	if svc.InRoom(host) {
		t.Fatal("host still in expired room")
	}
	if _, errCode := svc.Join(guest, code); errCode != models.ErrNotFound {
		t.Fatalf("Join after expiry = %q", errCode)
	}
}

func TestJoinSeesExpiredRoomAsNotFound(t *testing.T) {
	svc, _, clk := newTestService(10, 15*time.Minute)
	host := entities.NewClient(8)
	code, _, _ := svc.Create(host, 2)
	clk.advance(16 * time.Minute)
	if _, errCode := svc.Join(entities.NewClient(8), code); errCode != models.ErrNotFound {
		t.Fatalf("Join expired = %q", errCode)
	}
	if svc.InRoom(host) {
		t.Fatal("expired room still holds host")
	}
}

func TestRoomCap(t *testing.T) {
	svc, repo, _ := newTestService(3, 15*time.Minute)
	for i := 0; i < 3; i++ {
		if _, _, errCode := svc.Create(entities.NewClient(8), 2); errCode != "" {
			t.Fatalf("Create %d = %q", i, errCode)
		}
	}
	if repo.Count() != 3 {
		t.Fatalf("Count = %d", repo.Count())
	}
	if _, _, errCode := svc.Create(entities.NewClient(8), 2); errCode != models.ErrBusy {
		t.Fatalf("Create over cap = %q", errCode)
	}
}

func TestRelay(t *testing.T) {
	svc, _, _ := newTestService(10, 15*time.Minute)
	host := entities.NewClient(8)
	guest := entities.NewClient(8)
	code, _, _ := svc.Create(host, 2)
	svc.Relay(host, []byte{1, 2, 3}) // no peer yet: dropped silently
	if len(guest.Out) != 0 || len(host.Out) != 0 {
		t.Fatal("relay without peer queued a frame")
	}
	if _, errCode := svc.Join(guest, code); errCode != "" {
		t.Fatalf("Join = %q", errCode)
	}
	svc.Relay(host, []byte{1, 2, 3})
	svc.Relay(guest, []byte{4})
	if len(guest.Out) != 1 || len(host.Out) != 1 {
		t.Fatalf("relay queue lengths host=%d guest=%d", len(host.Out), len(guest.Out))
	}
	f := <-guest.Out
	if f.Kind != entities.FrameBinary || string(f.Payload) != "\x01\x02\x03" {
		t.Fatalf("guest got %+v", f)
	}
}
