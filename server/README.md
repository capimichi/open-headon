# Open-HeadOn — server relay multiplayer

Server di rendezvous e relay per il multiplayer online di Open-HeadOn (WAR 1v1).
È un singolo binario Go senza stato su disco: tiene in memoria le stanze (codice
di 5 caratteri → host + guest), scambia messaggi di controllo JSON in frame di
testo e inoltra **opachi** i frame binari del gioco all'altro membro della stanza.
Non conosce livelli, navi né protocollo di partita: quello vive nel client
(`src/net/` lato Godot, vedi `docs/novita-multiplayer.md`).

## Avvio rapido

```sh
# dal sorgente (Go 1.25+)
go run .                       # ascolta su :8787, WebSocket su /ws
go run . -addr 127.0.0.1:9000  # porta/indirizzo diverso

# con Docker
docker compose up --build -d
HOST_PORT=9000 docker compose up --build -d   # pubblica un'altra porta
docker compose logs -f
docker compose down
```

L'immagine (`Dockerfile`) è multi-stage (`golang:1.25-alpine` → `alpine:3.21`,
utente non root) e include una `healthcheck` su `/healthz`. La porta interna è
sempre `8787`; `HOST_PORT` (default `8787`) sceglie quella pubblicata.

Endpoint HTTP:

| percorso | uso |
|---|---|
| `/ws` | upgrade WebSocket: qui vivono stanze e relay |
| `/healthz` | `200 ok` con `ok\n` |

Lato client il campo `online_server` di `user://head-on.json` punta al server
(default `ws://127.0.0.1:8787`). Se l'URL non ha un percorso, il client aggiunge
`/ws` da solo (`ws://host:8787` e `wss://host` funzionano; un percorso esplicito
come `/relay` viene usato così com'è). Per il Web servito da https serve `wss://`:
mettere il server dietro un reverse proxy TLS (Caddy, Traefik, nginx) che inoltri
i WebSocket; con `Host()` + `PathPrefix('/ws')` in Traefik o `location /ws` in
nginx basta come `online_server` l'URL `wss://…` senza path.

## Come funziona

```text
                  frame testo = JSON di controllo
client host  ◄──────────────────────────────►  server  ◄──►  client guest
                  frame binari = relay opaco (host ↔ guest)
```

1. L'host manda `{"type":"create","max_players":2}`. Il server genera un codice
   (alfabeto `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`, 5 caratteri, `crypto/rand`,
   senza collisioni) e risponde `{"type":"created","code":"ABCDE","max_players":2}`.
2. Il guest manda `{"type":"join","code":"ABCDE"}`. Il server verifica il
   formato e la presenza della stanza, lo aggiunge come guest, risponde
   `{"type":"joined","code":"ABCDE"}` al guest e `{"type":"peer_joined"}`
   all'host.
3. Da lì ogni frame **binario** del guest viene inoltrato così com'è all'host e
   viceversa. Il gioco usa un canale binario con 1 byte di opcode (vedi
   `docs/novita-multiplayer.md` §3-5); il server non lo guarda.
4. Se un membro si disconnette, l'altro riceve `{"type":"peer_left"}`:
   - esce l'host → la stanza viene cancellata e il codice è di nuovo libero;
   - esce il guest → lo slot guest si libera, la stanza resta viva e riarmata
     (si può rientrare con lo stesso codice), il timer di scadenza riparte.

Messaggi di errore: `{"type":"error","code":"..."}` con

| code | significato |
|---|---|
| `invalid_code` | il codice non è di 5 caratteri nell'alfabeto ammesso |
| `not_found` | nessuna stanza con quel codice (o scaduta) |
| `full` | la stanza ha già un guest |
| `busy` | tetto stanze raggiunto (2000) o errore di generazione del codice |
| `bad_request` | JSON malformato / `type` sconosciuto / già in una stanza (la connessione viene chiusa) |

`create`/`join` sono ammessi solo su una connessione che non è già in una
stanza. `max_players` fuori da 1..2 viene riportato a 2 (il protocollo non
conosce stanze più grandi); con `max_players` 1 il guest non entra (`full`).

Limiti e parametri (costanti in `main.go` e `internal/controllers`):

| parametro | valore |
|---|---|
| stanze massime | 2000 (`busy` oltre) |
| giocatori per stanza | 2 |
| scadenza stanza senza guest | 15 minuti (sweep ogni minuto; la stanza si cancella anche alla prima `join` dopo la scadenza) |
| dimensione massima frame | 64 KiB (oltre → connessione chiusa) |
| ping / timeout pong | 15 s / 30 s |
| coda di uscita per client | 256 frame (se piena, i frame si scartano: il prossimo snapshot rimpiazza il vecchio) |
| timeout di scrittura | 10 s |

Le stanze vivono solo in memoria: riavviare il server chiude tutte le stanze.
Non c'è autenticazione né TLS nel binario: `CheckOrigin` accetta qualsiasi
origine (relay pubblico), TLS e eventuale rate limit vanno messi davanti
(reverse proxy).

### Organizzazione del codice

Package interni sotto `internal/`, con le dipendenze in una sola direzione
(`controllers → services → repositories/helpers`, `entities` e `models` sono
fogli):

| package | file | responsabilità |
|---|---|---|
| `main` (`main.go`) | wiring, flag `-addr`, `/ws`, `/healthz`, sweep periodico, `http.Server.Shutdown` su SIGINT/SIGTERM | |
| `controllers` | `ws_controller.go` | upgrade WebSocket, lettura frame + ping/pong, una goroutine di scrittura per client, decode JSON di controllo, relay binario |
| `services` | `room_service.go` | create/join/leave, relay al peer, `PurgeExpired`; errori come codici di protocollo |
| `repositories` | `room_repository.go` | mappa `codice → stanza` sotto `sync.RWMutex`, transizioni atomiche (`CreateIfRoom`, `Join`, `Leave`), tetto stanze, timer di scadenza |
| `entities` | `room.go`, `client.go` | `Room`, `Client` (canale di uscita, `Done`), `OutboundFrame` testo/binario — niente tipi gorilla/websocket |
| `models` | `protocol.go` | DTO JSON e costanti `Err*`, `MaxPlayersLimit` |
| `helpers` | `room_code.go` | alfabeto, lunghezza 5, validazione e generazione del codice |

## Test

```sh
go test ./...          # unit + end-to-end httptest
go test -race ./...
go vet ./...
```

- `main_test.go`: create/join/relay bidirezionale, stanza piena, errori di join,
  control JSON malformato, `peer_left` su disconnessione normale e brusca, codice
  liberato quando esce l'host, tetto stanze (`busy`), frame oltre 64 KiB, secondo
  `create`/`join` sulla stessa connessione.
- `internal/services/room_service_test.go`: create/join/leave, errori,
  scadenza/annullamento/riarmo del timer, tetto stanze, relay.
- `internal/helpers/room_code_test.go`: alfabeto e validazione.
- `internal/controllers/ping_test.go`: ping ai client inattivi.

Prova completa dal client Godot (due processi headless contro il server vero):
vedi `docs/novita-multiplayer.md` §11 (`tools/live_online_peer.tscn`, env
`OPEN_HEADON_LIVE_WS=ws://127.0.0.1:8787/ws`).
