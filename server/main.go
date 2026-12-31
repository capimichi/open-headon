// Command server is the Open-HeadOn rendezvous and relay server: WebSocket
// /ws, JSON control messages in text frames, opaque relay of binary frames
// between the two members of a room. Rooms live in memory only.
package main

import (
	"context"
	"errors"
	"flag"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"open-headon/server/internal/controllers"
	"open-headon/server/internal/repositories"
	"open-headon/server/internal/services"
)

const (
	// MaxRooms is the hard cap on live rooms; beyond it create answers busy.
	MaxRooms = 2000
	// IdleTTL is how long a room without a guest stays alive.
	IdleTTL = 15 * time.Minute
	// SweepPeriod is how often expired rooms are purged.
	SweepPeriod = time.Minute
)

// build wires repository, service and controller and returns the HTTP routes
// and the service (for the expiry sweep).
func build(maxRooms int, idleTTL time.Duration) (*http.ServeMux, *services.RoomService) {
	repo := repositories.NewRoomRepository(maxRooms, idleTTL)
	rooms := services.NewRoomService(repo)
	ws := controllers.NewWSController(rooms)

	mux := http.NewServeMux()
	mux.Handle("/ws", ws)
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("ok\n"))
	})
	return mux, rooms
}

func main() {
	addr := flag.String("addr", ":8787", "listen address")
	flag.Parse()

	mux, rooms := build(MaxRooms, IdleTTL)

	srv := &http.Server{
		Addr:              *addr,
		Handler:           mux,
		ReadHeaderTimeout: 10 * time.Second,
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	go func() {
		ticker := time.NewTicker(SweepPeriod)
		defer ticker.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
				if expired := rooms.PurgeExpired(); len(expired) > 0 {
					log.Printf("rooms: expired %d", len(expired))
				}
			}
		}
	}()

	go func() {
		log.Printf("open-headon server listening on %s (ws path /ws)", *addr)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Printf("listen: %v", err)
			stop()
		}
	}()

	<-ctx.Done()
	shutdownCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		log.Printf("shutdown: %v", err)
	}
}
