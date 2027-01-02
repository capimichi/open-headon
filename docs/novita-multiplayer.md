# Multiplayer online — note di progetto

Questo documento raccoglie le **scelte nuove**, non ricavate dal binario
`Head-On.exe`: la scheda del binario resta in `docs/decompiled/`. Stato al
2026-12-30: WAR 1v1 online completo su desktop (fasi 1–6); GET online, più di
2 giocatori, Web provato in partita e predizione client sono fuori da questo
primo traguardo (§9).

## 1. Decisioni (brainstorming)

- **Obiettivo**: multiplayer online per WAR 1v1. GET online, più di 2
  giocatori e predizione client sono fuori dal primo traguardo.
- **Trasporto**: relay **WebSocket** verso un **server Go nostro**
  (`server/`). WebRTC non è disponibile su desktop in Godot 4.7.2 (verificato:
  *"No default WebRTC extension configured"*); il relay WebSocket funziona
  identico su desktop e browser, senza NAT/port forwarding. Per il Web serve
  `wss://` in produzione.
- **Sincronia**: host autoritario + stato. L'host esegue la stessa simulazione
  del single player; il guest manda solo input (1 byte) e riceve snapshot
  (60 Hz) ed eventi; nessuna predizione del client.
- **Stanza**: codice di 5 caratteri, alfabeto di 32
  (`ABCDEFGHJKLMNPQRSTUVWXYZ23456789`: niente I/O, 0/1), assegnato dal server.
  L'host sceglie il livello nella schermata esistente e poi apre la stanza.
- **Stesso codice single/multiplayer**: `ShipController` legge i controlli da
  un `InputSource` (locale o remoto), il guest replica, l'host simula. Niente
  `SceneMultiplayer`/`@rpc`/`MultiplayerPeerExtension`: canale binario
  proprietario `NetChannel` (1 byte di opcode) sopra `RelayLink`.
- **UI**: cornice/sfondo `onlineFrame.png` vuota (solo cornice e loghi) e
  testi/etichette costruiti dinamicamente con `BitmapText`; il font completo
  (15 glifi mancanti) è un sottotask dell'utente in `NOTE.md`.

## 2. Architettura

```
Server Go (server/)  ← WebSocket: frame testo = controllo JSON, frame binari = relay opaco
   ▲
MainGameController (stati +3: ONLINE_MENU, ONLINE_CODE, ONLINE_LOBBY)
  └─ NetService (autoload) ── RelayLink (WebSocketLink ws/wss; LoopbackLink nei test)
       └─ NetChannel: opcode LOBBY_INFO|START_MATCH|READY|INPUT|SNAPSHOT|EVENT|MATCH_RESULT
            └─ lobby host ↔ guest (codice, livello via LOBBY_INFO)
ArenaController
  ├─ ShipController × 2 ── input_source: LocalInputSource | RemoteInputSource (coda)
  ├─ ProjectileController (host: simula; guest: replica estrapolata con cap)
  ├─ ParticlePool (host: simula; guest: visual_only, solo eventi)
  └─ MatchNetwork (solo online; figlio dell'arena)
       host: snapshot 60 Hz + eventi; guest: replica + interpolazione ~33 ms + input 60 Hz
```

File principali:

| File | Ruolo |
|---|---|
| `src/net/transport/relay_link.gd` | interfaccia del trasporto: `connected`, `text_received`, `binary_received`, `closed`, `poll()`, `send_text`, `send_binary`, `close` |
| `src/net/transport/websocket_link.gd` | `WebSocketPeer`, ws:// e wss:// |
| `src/net/transport/loopback_hub.gd`, `loopback_link.gd` | finto server in-process per i test headless, stesse regole del server Go |
| `src/net/transport/net_channel.gd` | incapsula gli opcode e il framing `[opcode][payload]` |
| `src/net/services/net_service.gd` | autoload di stanza/lobby (solo trasporto, non tocca la simulazione) |
| `src/net/match/match_network.gd` | replica di partita: snapshot, eventi, input, proiettili, risultato |
| `src/ship/models/ship_input.gd`, `src/ship/services/{input_source,local_input_source,remote_input_source}.gd` | maschera a 5 bit e sorgenti di input |
| `src/ui/controllers/online_{menu,code,lobby,screen}_controller.gd` + `src/ui/views/online_*.tscn` | schermate online |
| `src/main.gd` | stati `ONLINE_MENU=8`, `ONLINE_CODE=9`, `ONLINE_LOBBY=10` e flusso stanza/partita |
| `server/` | server Go di rendezvous e relay |
| `tools/generate_ui_frame.gd` | genera `assets/standard/ui/onlineFrame.png` |

## 3. Trasporto e canale

`RelayLink` ha due canali: **testo** (messaggi JSON di controllo del server) e
**binario** (frame di gioco opachi, inoltrati dal server all'altro membro della
stanza). Il link non interpreta mai i frame di gioco.

`NetChannel` aggiunge a ogni frame binario 1 byte di opcode:

| opcode | nome | direzione | payload |
|---|---|---|---|
| 1 | `LOBBY_INFO` | host → guest | `level_id` int16 (little-endian di `StreamPeerBuffer.put_16`) |
| 2 | `START_MATCH` | host → guest | `level_id` int16 |
| 3 | `READY` | guest → host | vuoto |
| 4 | `INPUT` | guest → host | 1 byte: maschera `ShipInput` |
| 5 | `SNAPSHOT` | host → guest | stato del mondo (§5.1) |
| 6 | `EVENT` | host → guest | sequenza di record uno-shot (§5.2) |
| 7 | `MATCH_RESULT` | host → guest | JSON UTF-8 `{winner_id, reason, score_p1, score_p2}` |

`NetService` (autoload, `process_mode = ALWAYS`) possiede il link e lo
interroga con `poll()` a ogni frame finché esiste; espone `role`
(NONE/HOST/GUEST), `room_code`, `peer_present`, `is_online()`, `is_host()`,
`local_player_id()` (host=1, guest=2, offline=0) e i segnali `room_created`,
`room_joined`, `peer_joined`, `peer_left`, `peer_ready`,
`lobby_info_received`, `start_match_received`, `match_result_received`,
`server_error`, `disconnected`. API: `host_room()`, `join_room(code)`,
`leave_room()` (silenzioso), `send_lobby_info(level_id)`,
`start_match(level_id)`, `send_ready()`, `send_input(mask)`,
`send_match_result(result)`. Alla chiusura del link: se una richiesta era in
attesa → `server_error("UNREACHABLE")`; altrimenti `disconnected` (una sola
volta, poi ruolo NONE). Da `project.godot`, l'indirizzo arriva da
`ConfigService.config.online_server`; con prefisso `loopback://` viene usato
`LoopbackLink` (solo test).

## 4. Server Go (`server/`)

Package interni sotto `server/internal/`:

| Package | Responsabilità |
|---|---|
| `controllers` | upgrade `/ws` (`CheckOrigin` esplicito: relay pubblico senza cookie), ping/pong, limite frame, goroutine di scrittura per client, JSON ↔ frame |
| `services` | regole di stanza (create/join/leave host e guest), scadenza/riarmo, tetto stanze, capienza, generazione codice, relay binario |
| `repositories` | mappa stanze in memoria (`sync.RWMutex`), operazioni atomiche (`CreateIfRoom`, `Join`, `Leave`, `RoomOf`, `PeerOf`) |
| `entities` | `Room`, `Client`, `OutboundFrame` (testo/binario), canale di uscita |
| `models` | DTO JSON e codici errore (`not_found`, `full`, `invalid_code`, `busy`) |
| `helpers` | generazione codice (`crypto/rand`) e validazione formato |

Protocollo di controllo (frame **testo**, JSON con campo `type`):

- client → server: `{"type":"create","max_players":2}`,
  `{"type":"join","code":"ABCDE"}`
- server → client: `{"type":"created","code":"ABCDE","max_players":2}`,
  `{"type":"joined","code":"ABCDE"}`, `{"type":"peer_joined"}`,
  `{"type":"peer_left"}`, `{"type":"error","code":"not_found"}`

Regole: stanze in memoria, massimo 2 giocatori (`max_players` oltre il limite
viene ridotto a 2), tetto **2000** stanze (`busy`), codice di 5 caratteri
generato senza collisioni, **codice liberato quando esce l'host**, **scadenza
della stanza senza guest: 15 minuti** (cancellata appena entra il guest,
riarmata se il guest esce in lobby), sweep ogni minuto, frame massimo **64
KiB**, ping ogni **15 s**, timeout pong **30 s**, coda di uscita per client
256 frame, `WriteTimeout` 10 s. Frame binari: inoltrati opachi all'altro
membro della stanza (scartati se non c'è). Route `/healthz` risponde `ok`.

`main.go`: `-addr` (default `:8787`), `http.Server` con `Shutdown` su
`SIGINT`/`SIGTERM` (timeout 5 s).

```
cd server
go run .              # apre :8787, ws su /ws
go test -race ./...   # main_test.go (httptest) + test di controller, helper, service
```

Deploy: `server/README.md` (come funziona il server, messaggi, limiti);
`server/Dockerfile` (multi-stage, utente non root) e `server/docker-compose.yml`
(`docker compose up --build -d`, porta pubblicata `HOST_PORT`, default 8787,
healthcheck su `/healthz`). Per il Web il client è servito da una pagina https,
quindi serve TLS davanti al server (`wss://`, reverse proxy) e il campo
`online_server` deve puntare a `wss://…`; in locale `ws://127.0.0.1:8787`
basta. Se l'URL configurato non ha un percorso, `WebSocketLink.resolve_url`
aggiunge `/ws` (così `ws://host:8787` e `wss://host` funzionano; un percorso
esplicito viene usato com'è).

## 5. Protocollo di partita (host → guest)

### 5.1 `SNAPSHOT` (60 Hz, un pacchetto per tick fisico dell'host)

Campi `StreamPeerBuffer` in ordine (float32 dove non indicato):

| campo | tipo | note |
|---|---|---|
| `tick` | u32 | contatore monotono dei tick dell'host |
| `timer` | float | tempo della modalità (GET; in WAR 0) |
| `star_active` | u8 | stella GET |
| `star_pos.x`, `star_pos.y`, `star_anim` | float ×3 | |
| `ship_count` | u8 | 2 |
| navi | `ship_count` × **74 byte** | v. sotto |
| `projectile_count` | u16 | |
| proiettili | `projectile_count` × **26 byte** | id u32, kind u8, owner u8, pos.x, pos.y, vel.x, vel.y, age (float ×5) |

Record nave (74 byte): pos e vel (float ×4), angolo (float, gradi), `flags`
u8 (bit 0 alive, 1 docked, 2 in_water, 3 thrusting, 4 hit_flash), `docked_platform_code`
u8, `respawn_timer` float, `lives` u8, `score` u32, `shield`, `fuel`,
`ammo_gun`, `ammo_special` (u16 ×4, 0..65535), `selected_gun`,
`selected_special`, `weapon_select_mode` (u8 ×3), `player_label_timer` **s32**
(con segno: `put_32`), `out_of_control`, `water_timer`, `docking_cooldown`,
`gun_cooldown`, `special_cooldown`, `weapon_switch_cooldown`,
`gun2_muzzle_side` (float ×7).

I proiettili sono anche gli stessi id dello snapshot: ogni proiettile
dell'host ha un `net_id` uint32 monotono (assegnato al primo evento oppure dal
primo snapshot che lo vede) mai riusato in partita.

### 5.2 `EVENT` (una busta per frame fisico quando c'è qualcosa)

Una busta è una sequenza di record: ogni record inizia con 1 byte `kind`.
I kind sono stati rinumerati (le vecchie richieste di particelle
`SHRAPNEL`/`FRAG_BURST`/`HIT_PUFFS`/`DUST_PUFFS`/`SPLASH`/`BOOST`/`SHAPES` non
esistono più): host e guest devono usare la stessa build, non c'è una
costante di versione protocollo.

| kind | nome | payload |
|---|---|---|
| 1 | `EV_SFX` | stringa UTF-8 (`put_utf8_string`: u32 lunghezza + byte), pos.x, pos.y |
| 2 | `EV_EXPLOSION` | pos.x, pos.y, raggio |
| 3 | `EV_PARTICLES` | count u16, poi `count` record `EV_PARTICLES` (v. sotto) |
| 4 | `EV_SHIP_DESTROYED` | player u8, killer u8 |
| 5 | `EV_SHIP_SPAWNED` | player u8, pos.x, pos.y |
| 6 | `EV_PROJECTILE` | id u32, kind u8, owner u8, pos.x, pos.y, vel.x, vel.y, age float |

`EV_PARTICLES` trasporta i valori **finali** di ogni particella nata sul pool
dell'host (niente più RNG sul guest). Record: 1 byte `tag` poi i campi; tutti i
float sono f32 (`Vector2` è a 32 bit, quindi il giro sul filo è bit-esatto):

| tag | tipo | campi dopo il tag | byte dopo il tag | totale |
|---|---|---|---|---|
| 0 | `PT_EXHAUST` | pos.x, pos.y, vel.x, vel.y (4 float), `type` u16 (0..511, nube frag), `spent` u8 (0 o 0xff: rimbalzato su piattaforma) | 19 | 20 |
| 1 | `PT_BIRD` | pos.x, pos.y, vel.x, vel.y (4 float), `counter` u8 (al momento dello spawn 0..255: id shape 0..7, dust/pop `rand(255)`, water trail 0), `type` u8 (0x14 dust, 0x15 shape, 0x12 pop, 0x10 plus), `owner` u8 (0 = neutro/mondo: dust, pop, trail; 1/2 = giocatore) | 19 | 20 |
| 2 | `PT_BUBBLE` | pos.x, pos.y, vel.x, vel.y (4 float) | 16 | 17 |

I record sono raggruppati in pacchetti da al più `PARTICLE_BATCH = 512`
record (~10,2 KiB di payload nel caso peggiore, sotto il limite di 64 KiB del
server): un frame con i pool pieni può superare i 1500 record e viene diviso in
più pacchetti `EV_PARTICLES`, mandati in ordine prima dello snapshot del frame.
Il relay è WebSocket su TCP: nessun vincolo di MTU.

Sorgente degli eventi sull'host: i segnali `EventBus` (`play_sfx_requested`,
`explosion_occurred`, `ship_destroyed`, `ship_spawned`, `projectile_fired`,
`match_finished`) e il log di cattura del `ParticlePool` (`net_capture = true`):
ogni spawn nel pool — scarico (`emit_thrust`, incluso quello fuori controllo),
shrapnel, frag, hit puff, boost, scoppio, polvere, splash, pop, water trail,
scintillii e split delle shape — passa dai tre punti di append `_push_exhaust`/
`_push_bird`/`_push_bubble`, che registrano i valori solo se l'append riesce
(tetto del pool rispettato) e il record finisce in `EV_PARTICLES` al flush del
frame. Il traffico particelle non è solo "una tantum": lo scarico (1–8 puff ×
20 B × 60 Hz), gli scintillii delle shape e il water trail sono un flusso
continuo e piccolo; i burst (frag 250, shrapnel 350, scoppio 100, split) sono
limitati e spezzati in batch. `MatchNetwork` ha priorità 20 e il pool 10,
quindi il flush vede anche split e gocce nate nello stesso frame. Se il canale
non è aperto i record catturati vengono scartati. `EV_PROJECTILE` è mandato
subito al `projectile_fired`, prima dello snapshot: un proiettile di vita breve
esiste comunque sul guest; lo snapshot resta la riconciliazione.

Sul guest `_replay_events` svuota la busta: suoni e flash tornano su `EventBus`
(`EV_SFX`, `EV_EXPLOSION`), `EV_PARTICLES` viene decodificato tutto in record
locali e applicato con `add_replica_particles` (decodifica atomica: record
troncato, tag sconosciuto o count incoerente → l'intera batch viene scartata e
la decodifica si ferma, nessun append parziale), `EV_PROJECTILE` crea/aggiorna
la replica. Nessun segnale `EventBus` di particelle viene più emesso sul guest.
La fine partita **non** passa da `EVENT`: solo `MATCH_RESULT` (`main.gd` e HUD
non doppiano).

### 5.3 `INPUT` (guest → host, 60 Hz)

Un byte per tick fisico del guest: bit 0 thrust, bit 1 left, bit 2 right,
bit 3 gun, bit 4 special (`ShipInput`). Nessun contatore di tick.

## 6. Input

`ShipInput` definisce bit e costanti dei 5 controlli (`THRUST=1`, `LEFT=2`,
`RIGHT=4`, `GUN=8`, `SPECIAL=16`, `ALL_BITS=31`).
`LocalInputSource` legge `ControlsService.is_action_down("p%d_<controllo>")`
(default `p%d` = player id; sul guest il giocatore locale è sempre `p1_*`).

`RemoteInputSource` (sull'host per P2): coda FIFO con cap **4**; `push_mask`
accoda (in overflow scarta il più vecchio), `next_mask` consuma una maschera
per tick fisico e, se la coda è vuota, ripete l'ultima (un pacchetto perso non
genera un falso rilascio; un tap `1 → 0` in due pacchetti resta due tick
distinti).

## 7. Replica sul guest

- **Navi**: entrambe sono `ShipController.replica = true`, nessuna fisica
  locale; `MatchNetwork` applica lo snapshot interpolato (`apply_snapshot`).
  Buffer di snapshot (tetto 32, scarta quelli più vecchi di 250 ms), ritardo
  di interpolazione **33 ms** (2 intervalli a 60 Hz, costante
  `INTERP_DELAY_MS` da alzare se serve durante i test live). Posizione e
  velocità lineari, angolo con arco minimo; **snap diretto** quando `alive`
  cambia (respawn/morte) o lo scarto di posizione supera 48 px. HUD: la nave
  locale usa lo slot 1 della vista `single` qualunque sia il suo player id.
  La fiamma del propulsore viene dal bit `thrusting` dello snapshot
  (`_replica_physics` non emette più lo scarico: i puff arrivano dall'host
  come exhaust replicati).
- **Proiettili**: riconciliati per `id` (`_reconcile_projectiles`); ogni
  replica estrapola dalla propria posizione/velocità/età (`pos + vel·t +
  gravità·t²/2` per NORMAL, lineare per gli altri) con **cap 150 ms**, poi si
  ferma fino allo snapshot successivo; nessuna collisione né danno sul guest;
  quando l'id sparisce dallo snapshot la replica viene liberata.
- **`ParticlePool`**: sul guest `visual_only = true` e `net_capture = false`.
  Tutti gli emettitori pubblici e interni sono no-op (nessuno spawn dal RNG
  locale), `_update_exhaust` salta la spinta alle navi e le gocce d'acqua,
  `_update_bubbles`/`_update_birds` saltano pop e polvere, `_update_birds`
  salta `apply_damage`, split e suoni. Le particelle entrano solo da
  `add_replica_particles` (record di `EV_PARTICLES`) con gli stessi tetti
  dell'host: shape fino a `DEATH_BURST_CAP` (1700), altri bird fino a
  `MAX_BIRDS` (1500), exhaust/bolle fino a `MAX_PARTICLES` (1500); a pool
  pieno il nuovo record viene scartato, come fa l'host. Le shape ricevute
  vivono e derivano con lo stesso `_update_birds` visivo; scintillii (exhaust
  type 0xff) e pop delle bolle ora esistono anche sul guest perché sono
  replicati.
- **Audio/effetti**: suoni dagli `EVENT`; hit flash dallo snapshot; HUD dagli
  snapshot.

## 8. Flusso di gioco e UI

`MainMenuController`: MODE cicla `GET! → WAR! → MULTIPLAYER → GET!` (con un
giocatore `GET! → MULTIPLAYER`); con `MULTIPLAYER` `player_count` è forzato a
2, `effective_mode()` è WAR, il valore PLAYER mostra la striscia a due
giocatori ma ricorda la scelta locale (`_online_saved_player_count`) per
ripristinarla uscendo dal flusso; `_sync_menu_choices_to_config` scrive
`cfg.multiplayer = online_mode` e non tocca `war_mode`/`player_count` online.

Schermate (cornice `onlineFrame.png`, testi `BitmapText`, solo glifi ASCII
presenti):

- **online_menu** — `MULTIPLAYER`, voci `HOST` / `JOIN` / `BACK`, riga di
  messaggio in basso. HOST → scelta livello; JOIN → codice; BACK → menu.
- **online_code** — `CODICE STANZA`, 5 caselle; input filtrato
  sull'alfabeto di 32 (convertito in maiuscolo, `0`/`1`/simboli/I/O ignorati),
  Backspace, invio automatico al 5° carattere. Su errore il campo resta
  attivo e modificabile con Backspace: `STANZA NON TROVATA`,
  `STANZA PIENA`, `CODICE NON VALIDO`, `SERVER OCCUPATO`,
  `SERVER NON RAGGIUNGIBILE` (`OnlineScreenController.error_text`).
- **online_lobby** — host: `CODICE: XXXXX`, `CONNESSIONE AL SERVER` finché
  non arriva il codice, poi `IN ATTESA DEL GIOCATORE 2` /
  `GIOCATORE 2 CONNESSO` + `FUOCO PER INIZIARE` (Enter o fuoco partono, solo
  con peer presente); guest: `SALA D'ATTESA`, miniatura del livello scelto
  dall'host (`LOBBY_INFO`), `IN ATTESA DEL LIVELLO` poi `ATTENDI L'HOST`.
  Esc = esci. Se il guest esce in lobby la stanza dell'host resta aperta e
  torna in attesa; se esce l'host il guest torna a `ONLINE_MENU` con
  `HOST DISCONNESSO`.

`main.gd`: l'host sceglie il livello e apre la stanza; il guest entra in
lobby con `room_joined`, riceve il livello con `LOBBY_INFO` e parte con
`START_MATCH`. Errori: `busy` / `UNREACHABLE` dalla lobby → `ONLINE_MENU` con
il messaggio (livello memorizzato, si può riprovare); sul codice → messaggio
nella schermata. In partita: Ready timeout 10 s (`AVVERSARIO NON PRONTO`),
peer perso (`AVVERSARIO DISCONNESSO` per l'host, `HOST DISCONNESSO` in lobby),
connessione persa (`CONNESSIONE PERSA`), Esc = lascia la stanza senza pausa.
Fine partita: l'arena host emette `EventBus.match_finished(result)` e
`MatchNetwork` manda `MATCH_RESULT`; il guest lo rianima su
`EventBus.match_finished`. Da `GAME_OVER` online `_continue_from_game_over`
torna a `ONLINE_MENU` senza voci in classifica.

## 9. Limiti e prossimi passi

- Solo WAR 1v1, 2 navi; GET online, più di 2 giocatori e predizione client
  non sono implementati.
- Web: il client usa `WebSocketPeer` (compatibile), ma partita e flusso online
  non sono ancora stati provati nel browser; per il Web serve `wss://`.
- Niente predizione: il guest vede la propria nave con ~33 ms di ritardo
  (interpolazione) più la latenza del relay.
- Particelle: i valori allo spawn sono esatti (posizione, velocità, tipo,
  contatore, owner, spent), ma la casualità **per-frame** durante
  l'aggiornamento resta locale a ciascuna macchina: jitter ±1 px di bolle e
  pop in `_update_bubbles`/`_update_birds` e il riattivarsi dello scarico
  (`rand(255) < 5` in `_update_exhaust`). Conseguenze: le posizioni di
  bolle/pop possono differire di pochi px; uno scarico che si riattiva solo
  sull'host e tocca l'acqua genera gocce (`bubble`) che il guest riceve senza
  la particella di scarico corrispondente in quel punto, e viceversa un puff
  riattivato solo sul guest può restare visibile più a lungo senza omologo
  sull'host; il conteggio dei pool può quindi differire di poche unità. Una
  shape sul guest può sparire ~1 frame prima o dopo l'arrivo dei record di
  contatto dell'host (nessuna duplicazione stabile: i figli dello split
  nascono solo dai record host). I burst grandi (fino a ~1500 record, ~30 KB)
  e il flusso continuo dello scarico sono trascurabili rispetto agli snapshot
  (60 Hz); su TCP il head-of-line di un burst può ritardare di poco lo
  snapshot successivo.
- Font completo: 15 glifi ASCII mancanti (v. §10); oggi le schermate online
  usano solo i glifi presenti.
- La prova live è stata fatta con due processi headless (`tools/live_online_peer.tscn`,
  v. §11) contro `go run ./server`; il 2026-12-31 la partita reale con due istanze
  desktop contro il relay del server di casa (`wss://open-headon.michelecapicchioni.com/ws`)
  ha rivelato detriti in posizioni diverse tra i due schermi, risolto con `EV_PARTICLES`
  (v. §5.2): resta da rifare la prova con due istanze desktop sulla build nuova; gli
  screenshot delle schermate online non sono ancora stati fatti.

## 10. Font (sottotask utente)

Glifi ASCII mancanti nella tabella del binario: `#` `$` `%` `&` `*` `;` `<` `>`
`\` `_` `` ` `` `{` `|` `}` `~`. Vanno recuperati dall'originale (inserimento
nome high-score) e forniti come foglio PNG + tabella rettangoli; poi si
innestano in `BitmapText`.

## 11. Configurazione e test

Campi nuovi di `GameConfig` (`user://head-on.json`, v. `docs/config-format.md`):

| campo | default | significato |
|---|---|---|
| `multiplayer` | `false` | il menu parte con MODE = MULTIPLAYER |
| `online_server` | `"ws://127.0.0.1:8787"` | URL del relay (`ws://` o `wss://`, con host non vuoto e senza spazi) |

Test automatici:

```
godot --headless --path . res://tools/test_net_match.tscn     # partita host→guest (due "macchine" in un processo)
godot --headless --path . res://tools/test_net_transport.tscn # trasporto, canale, stanza su LoopbackHub
godot --headless --path . res://tools/test_online_ui.tscn     # flusso host/guest, codice, lobby, messaggi
godot --headless --path . res://tools/test_ship_input.tscn    # input locale/remoto
godot --headless --path . --script res://tools/validate_config.gd -- docs/config.example.json
cd server && go test -race ./...
```

`test_net_match` copre: round-trip snapshot, interpolazione e snap, cap
estrapolazione, decodifica EVENT (incluso `EV_PARTICLES`: valori esatti,
exhaust type > 255 e spent 0xff, count 0, tag sconosciuto, record troncato,
count incoerente, nessun segnale particelle su EventBus), guardrail offline
(`net_capture = false` non cattura nulla), pool `visual_only` (emettitori
no-op, `add_replica_particles` e tetti), congelamento host prima del `READY` e
timeout, replica e HUD, input guest → `RemoteInputSource` (incluso il tap gun
di un tick), proiettili per id, replica particelle host → guest confrontata
campo per campo (polvere, scarico, splash, scoppio, nube frag, spent 0xff),
chunking di 600 record in due pacchetti 512 + 88, shape/suoni/nave
distrutta/respawn, fine partita con `MATCH_RESULT`, disconnessione in partita,
Esc che lascia la stanza.

Prova live a due processi headless (`tools/live_online_peer.tscn`, ruolo da
`OPEN_HEADON_LIVE_ROLE=host|guest`) contro il server Go vero e il
`WebSocketLink` vero: l'host apre la stanza e scrive il codice in
`OPEN_HEADON_LIVE_CODE_FILE`, il guest lo legge, entra in lobby, riceve
`LOBBY_INFO`, parte, vola e spara; l'host verifica l'input del guest, poi il
guest esce e l'host controlla `AVVERSARIO DISCONNESSO`. Avvio tipico:

```
cd server && go run . &
cd .. && export OPEN_HEADON_LIVE_WS=ws://127.0.0.1:8787/ws
export OPEN_HEADON_LIVE_CODE_FILE=/tmp/live_code.txt
OPEN_HEADON_LIVE_ROLE=host  godot --headless --path . res://tools/live_online_peer.tscn &
OPEN_HEADON_LIVE_ROLE=guest OPEN_HEADON_LIVE_SECONDS=3 godot --headless --path . res://tools/live_online_peer.tscn
```

`OPEN_HEADON_TEST_WS=ws://127.0.0.1:8787/ws` attiva anche il controllo live di
`test_net_transport`. Entrambi sono stati eseguiti il 2026-12-30 con esito OK.
