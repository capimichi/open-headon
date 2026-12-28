# Piano di lavoro — Open-HeadOn

> Audit completo e dettagli tecnici: `ROADMAP.md` (inglese, canonico).
> Questo file è il piano operativo in italiano, con il dettaglio della Fase 1.

## Obiettivo
Port fedele di **HEAD-ON 1.1a** in Godot 4: fisica, collisioni, regole, livelli e HUD
come nel binario originale; 640×480, pixel-perfect, 1–2 giocatori.

## Fasi

| Fase | Contenuto | Stato |
|---|---|---|
| 0 | Igiene repo (`.import`/`.uid`, nomi file, LICENSE/NOTICE, script verifica asset) | da fare |
| 1 | Fisica 60 Hz esatta, collisioni su mappa logica, acqua/primo piano/reattivo, layout bezel + HUD | **fatto** |
| 2 | GET/WAR, timer, punteggi, vite, game over, 1P/2P, pausa | **fatto** |
| 3 | Gun 1–4, Special 1–4, proiettili/effetti | **3.1 fatto**, 3.2 scarico/bolle/shrapnel/splash/font fatto |
| 4 | Livello 09 procedurale, seed, validazione dati | da fare |
| 5 | Menu/opzioni/remapping/high score/config, gamepad, musica | da fare |
| 6 | Polish, test, export macOS/Windows/Linux/Web | da fare |

## Fase 1 — dettaglio

### 1.1 Fisica (60 Hz, valori del binario)
- [x] `dt = 72/60 = 1.2`; thrust `0.04*dt`, gravità `0.008*dt`, attrito `1-0.01*dt`,
      acqua `1-0.05*dt`, rotazione `3*dt`.
- [x] In unità continue a 60 Hz: thrust `172.8 px/s²`, gravità `34.56 px/s²`,
      attrito aria `0.72/s`, acqua `3.6/s`, rotazione `216°/s`.
- [x] Cap velocità `240 px/s` (4 px/frame), caduta `48 px/s` (0.8 px/frame).
- [x] Bounce nave `-0.5` su entrambe le componenti (come `FUN_0040b820`).
- [x] Test headless: 60 passi da fermo, confronto posizione/velocità.

### 1.2 Collisioni su mappa logica
- [x] `LevelMapService`: carica `levelmNN.png`, espone codici, solidi, acqua,
      primo piano, reattivo, piattaforme.
- [x] Maschera 24×24 della nave ricavata dall'alpha dello sprite (per frame).
- [x] Collisione: campiona la mappa sotto la maschera (`code >= 0x80`),
      spingi fuori di 1 px, inverti velocità `* -0.5`.
- [x] Piattaforme ricavate dalle sequenze `0x81–0x83` (non più dal JSON).
- [x] Rimuovi i `CollisionPolygon2D` del terreno e le pareti perimetrali.
- [x] Rinomina `Levelm05.png` → `levelm05.png`.

### 1.3 Acqua / primo piano / materiale reattivo
- [x] Acqua (`0x01`, `0x41`): attrito, suoni `inToWater`/`outOfWater`, bolle.
- [x] Primo piano (`0x40`): layer disegnato sopra le navi.
- [x] Reattivo (`0x84`): contatore globale, 50 impatti → esplosione + reset.
- [x] Respawn su basi reali (0x81, centro piattaforma − 8 px, codice base registrato per la
      ricarica), 4 vite, risorse piene; fallback 48×48 solo senza piattaforme.

### 1.4 Layout e HUD
- [x] Ritagli bezel: singolo `(8,8,624,439)`, verticale `(8,8,308,418)+(324,8,308,418)`,
      orizzontale `(8,4,624,215)+(8,242,624,215)`.
- [x] Frame `frames640` / `framev640` / `frameh640` in base al layout.
- [x] HUD per layout (slot barre: singolo `20/124/228/332`, verticale P1 `18/119`,
      P2 `333/434`, orizzontale riga `20/124/228/332` a y234 e y472).
- [x] Valori Lives/Score a destra delle etichette; `score_updated` emesso.
- [x] Fix tint nave dopo il flash; engine sound (o rimozione del nodo muto).
- [x] Game over completo in Fase 2: overlay `gameOver.png`, punteggi, high score, continue.

## Fase 2 — dettaglio (fatta)

### 2.1 Selezione modalità
- [x] Menu principale: `1`/`2` giocatori, `G`/`W` modalità (GET/WAR), Invio → selezione livello.
- [x] 1 giocatore forza GET e layout singolo; WAR forza 2 giocatori.
- [x] Stato partita esplicito: modalità, numero giocatori, layout.

### 2.2 GET
- [x] Timer `65535`, decremento `9.1*dt` per tick a 60 Hz (`10.92`), secondi mostrati
      `floor(timer/655)` (max 100).
- [x] Suono `tick` al cambio di secondo visibile sotto i 12 secondi; game over a timer ≤ 0.
- [x] Stella in area libera 48×48, +100 punti, `getit`, respawn immediato al tick successivo;
      animazione a 8 frame dal foglio `assets/standard/combat/sprites.png` (riga 234, cella
      24×24 con origine in alto a sinistra), etichetta "GET ME!" col font bitmap
      originale (`BitmapText`).
- [x] In GET le navi non perdono vite.
- [x] Scelta del vincitore a fine timer: punteggio più alto (1P: P1 se punteggio > 0).

### 2.3 WAR
- [x] +1 punto per colpo a segno sull'avversario; +250 al kill; una vita consumata.
- [x] Respawn dopo 2 s; la partita finisce quando un giocatore resta senza vite
      (dopo l'attesa di respawn dell'ultima vita).
- [x] Moltiplicatore catch-up `1.15` applicato a chi è **in testa** (danno subito),
      calcolato sui punteggi a inizio frame, prima del colpo corrente.

### 2.4 Game over, high score, pausa, screenshot
- [x] `gameOver.png`: punteggi 1P/2P ordinati; CONTINUE → eventuale inserimento nome →
      tabella high score (GET/WAR, 10 voci ciascuna, valori iniziali dal config originale).
- [x] High score in memoria per la sessione; persistenza e formato `head-on.cfg` in Fase 5.
- [x] Pausa Esc: overlay `exitLevel.png`; `Y`/Gun esce al menu livelli, `N`/altro riprende.
- [x] F12 salva `user://Head-On %02d.bmp` (encoder BMP 24 bit interno: Godot 4.7 non
      espone `Image.save_bmp`).
- [x] Input 1P/2P già mappato (tastiera); gamepad in Fase 5.

### 2.5 Correzioni emerse dalla verifica visiva
- [x] Maschera del primo piano costruita in `FORMAT_L8`: `blit_rect_mask` legge il canale
      alpha, che in L8 è sempre 1.0, quindi il layer copriva l'intera mappa (navi e stella
      invisibili). Ora la maschera è `FORMAT_LA8` (alpha 255 solo per `0x40`).
- [x] UI globale spostata su `CanvasLayer` (layer 10): i `CanvasLayer` dell'arena (layer 1)
      coprivano l'overlay di pausa.

### 2.6 Correzioni dalla prova di gioco del 2026-12-05
- [x] **Barre HUD invertite nel layout verticale.** Il frame `framev640` stampa
      Shield/Gun sulla riga superiore e Fuel/Special su quella inferiore; il controller
      usava l'ordine orizzontale Shield/Fuel/Gun/Special. Sistemate le coordinate e
      aggiunto un controllo di regressione in `tools/test_arena.gd`.
- [x] **Aggancio assistito alle piattaforme.** `FUN_0040b820` non richiede l'allineamento
      perfetto: a ogni impatto con `0x81–0x83` corregge l'angolo di 10° verso 180° nelle
      bande 135–180 e 180–225, lo porta esattamente a 180° se entro 10°, e azzera le
      componenti di velocità sotto 0.5 px/frame (30 px/s). Il port ora applica la stessa
      correzione in `ShipController._apply_platform_dock_assist`.
      Allineata anche la ricarica: `200*dt` per frame (240 a 60 Hz, ≈14.400/s), gun e
      special solo su `0x81/0x82`, scudo e fuel su ogni piattaforma. Le soglie originali
      |angolo−180| < 5° e |vy| < 0.05 px/frame sono implicite nello stato agganciato.
      Copertura: `tools/test_physics.gd` e `tools/test_arena.gd`.
- [x] **Comandi di tiro verificati sul config originale.** Il cannone si usa solo dopo il
      decollo. Mappatura: P1 `W/A/D` + **Shift sinistro** + `S`; P2 frecce + **Shift
      destro** + **freccia giù**, esattamente come `head-on.cfg` (DIK 42/54/208). Restano
      anche i default di fabbrica: P1 `Ctrl`, P2 tastierino `0`/`5`. Poiché l'InputMap di
      Godot non distingue i due Shift, `KeyboardStateService` traccia `location`; regressione
      in `tools/test_controls.gd` e `tools/test_arena.gd`. Riga comandi aggiunta al menu.
      Remapping e gamepad restano in Fase 5.
- [x] **Particelle di scarico.** L'originale emette 1–4 puff per frame dal punto 6+ px
      dietro la nave lungo l'asse, tipo `0xc0+rand(63)`, pool massimo 1500; la velocità
      è 3 unità/tick (216 px/s) con spread ±10,16°. In acqua gli stessi puff diventano
      bolle a 1/10 della velocità. Implementato in `ParticlePool` (Fase 3.2).

### 2.7 Correzioni da `NOTE.md` (2026-12-11)
- [x] **Proiettili troppo grossi.** Il binario scrive un solo pixel per proiettile
      (`FUN_00405ab0`); la `Line2D` 4×3 è stata sostituita da `_draw()` con un pixel 1×1
      in `ProjectileController`. Regressione in `tools/test_weapons.gd` e verifica visiva
      in `tools/shot_bullet.png`.
- [x] **Calo scudo sui muri.** `FUN_0040b820`: a ogni frame di collisione lo scudo perde
      `12000 * moltiplicatore * int(max(|vx|,|vy|) in unità dt)` più `4096 * moltiplicatore`
      fisso finché la maschera tocca materiale solido. A velocità trascurabile restano
      4096/frame (65535 → 0 in ~16 frame). Le piattaforme restano esenti quando
      l'atterraggio è pulito. Coperto da `tools/test_arena.gd`.
- [x] **Esplosione alla morte.** `FUN_004095c0`: 100 particelle tipo `0x15` a velocità
      radiale `(rand(255)+50) * π/180` unità/tick, più il lampo `explosion_occurred`
      dell'arena. Coperto da `tools/test_arena.gd` e `tools/test_particles.gd`.

### 2.8 Correzioni da `NOTE.md` (2026-12-17)
Metodo: un task per volta, decompilando solo il necessario e salvando i risultati in
`docs/decompiled/`.

- [x] **Collisione nave-nave.** `FUN_0040b820`, secondo passaggio: ogni nave viva scrive
      il proprio marcatore (`0xf0`/`0xf1`) sotto la sagoma; se la maschera dell'altra nave
      trova un codice `> 0x7f`, entrambe le velocità vengono invertite e — se il codice è
      un marcatore (`>= 0xf0`) — entrambe perdono `4096 * moltiplicatore` di scudo.
      Implementato in `ShipController._resolve_ship_contact`, scheda in
      `docs/decompiled/ship-collision.md`, regressione in `tools/test_ship_collision.gd`.
- [x] **Cambio dello special.** Da agganciati il tasto Special cicla la modalità
      `0 → 1 (Gun) → 2 (Special) → 0` (suono `changeWeapon`, cooldown 24 unità); Destra
      aumenta e Sinistra diminuisce la variante 1–4 con clamp (cooldown 16 unità, 16 =
      `0x41800000`). Il port usava Gun e aveva i versi invertiti: corretto in
      `ShipController._handle_discrete_input`, scheda in
      `docs/decompiled/docked-weapon-selection.md`, regressione in `tools/test_weapons.gd`.
- [x] **Respawn su piattaforma.** `FUN_00411640` elenca le piattaforme (centro x, `riga-8`),
      `FUN_004105c0` ne sceglie una diversa dall'ultima e la nave riappare agganciata.
      Verificato col percorso reale del timer in `tools/test_respawn.gd` (`_test_timing`).
- [x] **Tempi di respawn.** Alla morte `0x43be3c = 180.0` unità dt, decrementate di `dt`
      (1.2) per frame: 150 frame = 2.5 s. `RESPAWN_TIME_SECONDS` aggiornato.
- [x] **Appoggio non idoneo sulla piattaforma.** Il danno da piattaforma è saltato solo
      con il flag agganciato `bee6` (cella `(x+12, y+8)` su piattaforma,
      `|angolo-180| < 5°`); la ricarica richiede anche `|vy| < 0.05`. Ora un contatto
      senza aggancio pulito costa scudo: regressione in `tools/test_arena.gd`.
      Scheda in `docs/decompiled/respawn-and-docking.md`.
- [x] **Flusso del propulsore.** In `FUN_00406400` un puff di scarico che finisce sulla
      cella di un marcatore nave (`0xf0`/`0xf1`, cioè dentro la sagoma) aggiunge la
      propria velocità / 30 (`0x4206b8`) alla velocità di quella nave e viene consumato;
      un puff già rimbalzato su piattaforma (flag `piVar10[1] = 0xff`) non spinge.
      Implementato in `ParticlePool._update_exhaust` con `ship_at_cell` e
      `_exhaust_spent`; il pool processa dopo le navi (`process_priority`). Scheda in
      `docs/decompiled/thruster-flow.md`, regressione in `tools/test_particles.gd`.
- [x] **Bomba a frammentazione.** Il contatore del bird parte da `0xff` e cala di
      `ftol(6*dt)` per tick: a 72 Hz (dt = 1) sono 43 tick = 0,597 s (~172 px a
      4 unità/tick), non lo scoppio immediato del port. Allo scadere
      `FUN_00409360` genera 250 puff (pool dello scarico, base velocity 25%) e
      150 + 100 shard come **proiettili normali**, quindi con danno
      `1200 * moltiplicatore`. Costante `FRAGMENT_DELAY = 43/72`. L'impatto
      diretto applica `int(0,85·scudo) − 5000` e una spinta di 2/3, con S3_2 e
      50 puff, senza scoppio (`ShipController.apply_fragment_impact`). Scheda in
      `docs/decompiled/frag-bomb.md`, regressione in `tools/test_weapons.gd`.

## Fase 3 — dettaglio

### 3.1 Armi — **fatto** (2026-12-10)
Valori riletti da `FUN_00401000` e dai gestori dei proiettili speciali. La velocità
della nave e dei proiettili è in unità dt (1 unità = 72 px/s a 60 Hz); i proiettili
ordinari usano l'angolo quantizzato a 64 passi da `FUN_0040b330`, mentre Gun 4
applica la dispersione all'angolo continuo.

- [x] Gun 1: costo 300, cooldown 4 unità (4 frame), bossolo 15 px davanti, 4 unità/tick.
- [x] Gun 2: costo 300, cooldown 4, bossolo 7 px; alterna un flag di lato che il
      binario 1.1a non legge mai.
- [x] Gun 3: costo 900, cooldown 12 unità (~10 frame); centro 12 px a 4.3 unità/tick,
      due ali a ±70° (7 px) mirate a ±3°.
- [x] Gun 4: costo 300, cooldown 4, bossolo 15 px; dispersione `(rand(255)-rand(255))*0.025°`
      (≈±6.35°) sull'angolo continuo.
- [x] Proiettili: gravità `2*0.008*dt = 69.12 px/s²`, impulso `10%` della velocità,
      nessun rimbalzo (i proiettili muoiono sui solidi; i suoni "ric" sono impatti nave).
- [x] Special 1 frammentazione: costo 13107, cooldown 180 unità, 4 unità/tick;
      vola 43 tick = **0,597 s** (contatore `0xff`, −6/tick) prima di esplodere in
      **250 proiettili reali** (150 lenti casuali 51–58 px/s + corona di 100 a
      π unità/tick) più la nuvola di 250 puff (`FUN_00409360`); i detriti tolgono
      `1200 × moltiplicatore`. Il colpo diretto su una nave usa
      `scudo = int(0,85·scudo) − 5000` e `vel += 2/3·vel_bird`, con suono S3_2 e
      50 puff d'impatto, e consuma il bird senza scoppiare. Scheda in
      `docs/decompiled/frag-bomb.md`.
- [x] Special 2 homing: costo 13107, 3 unità/tick, corregge la rotta verso il nemico più
      vicino dopo 52 tick ≈ 0,72 s (1.3 per asse), danno 3500.
- [x] Special 3 shockwave: costo 13107, 4 unità/tick, stesso contatore della bomba
      (43 tick ≈ 0,597 s); raggio 120 px al posto dei 350 detriti del binario.
- [x] Special 4 boost: costo 13107, `+4` unità/tick lungo l'asse (288 px/s); le 100
      particelle arrivano con la 3.2.
- [x] Selezione da agganciati: il tasto Gun cicla la modalità (0→1 armi→2 special→3),
      Left/Right sceglie la variante 1–4, cooldown 24 unità (~20 frame); il decollo
      riporta la modalità a 0.
- [x] Regressione headless: `tools/test_weapons.tscn` (60 asserzioni su bossoli, costi,
      cooldown, pattern, speciali e selezione agganciata).

### 3.2 Effetti — scarico/bolle/font **fatto** (2026-12-10, font 2026-12-18)
Valori riletti da `FUN_00401000` (emissione), `FUN_00406400` (particelle) e
`FUN_004060a0` (bolle). Le costanti sono in `.rdata`: 0x420610 = 3.0 unità/tick,
0x4205cc = ±0.04°, 0x4206bc = −10.0 (fade), 0x4206b0 = 0.1 (bolle). Il binario
disegna un singolo pixel per particella; il port fa lo stesso con `draw_rect(1×1)`.

- [x] **Pool condiviso** (`src/combat/views/particle_pool.gd`, `ParticlePool`): due
      pool da 1500 (scarico a 7 float, bolle a 5 float), uno per arena, creato in
      `ArenaController.load_level` e passato alle navi. La `Line2D` `ThrustFlame` e il
      `CPUParticles2D` `Bubbles` sono stati rimossi da `ship.tscn`/`ship_view.gd`.
- [x] **Emissione** (ramo thrust): 1 puff se thrust > 0, +2 se lo stesso roll
      `rand(255) < 192`, +2 se `< 128`, +3 se `< 64` (≈4,25 puff/frame a spinta piena).
      Offset 6 + `rand(4)` px **dietro** l'asse grezzo; il codice mappa sotto il puff
      decide il tipo: `0x00` scarico, `0x01` bolla, altro nessuna particella.
- [x] **Velocità:** velocità nave + 3 unità/tick (216 px/s) lungo l'angolo
      **quantizzato** + `(rand(255)−rand(255))*0.04°` + 180° (spread ±10,16°).
      Tipo iniziale `0xc0 + rand(63)`, alto nibble = indice nella rampa di 16 colori.
- [x] **Aggiornamento scarico:** posizione troncata a intero; tipo −= 10*dt
      (12/frame); a ≤ 0 muore, con 2 % di probabilità di rinascere a `0xff`; l'acqua
      lo uccide; su solido/reattivo si incolla e azzera la velocità; su piattaforma
      `vy = int(vy * −0.25)` e muore sotto 0,1 unità.
- [x] **Bolle:** emesse al posto dello scarico sulle celle acqua, velocità = 1/10 di
      quella dello scarico; damping ×0,99 per frame, spinta ascensionale
      `dt*0.008` unità/tick per frame (34,56 px/s²), jitter ±1 px in x e ±0,0005
      unità/tick in y, scoppiano fuori dall'acqua. (I valori ×0,012/41,472 delle
      note precedenti erano un errore di decodifica: `0x42208c = 0.99`,
      `0x422088 = 0.008`.)
- [x] **Ordine di disegno:** nel binario `FUN_004060a0`/`FUN_00406400` scrivono nei
      buffer dei viewport **dopo** il composito (`FUN_004037a0`, foreground incluso),
      quindi il pool ha `z_index = 21`, sopra foreground (10) e lampo (20). Senza
      questo le bolle finivano dietro lo strato d'acqua e sparivano.
- [x] **Regressione:** `tools/test_particles.tscn` (arena, offset 6–10 px, 216 px/s,
      spread, fade, bolle a 21,6 px/s, cap 1500, z-order, integrazione
      `ShipController`); `test_arena` verifica le bolle sott'acqua.
- [x] **Verifica visiva:** `tools/visual_particles.tscn` salva
      `tools/shot_particles_air.png` (scia arancione) e
      `tools/shot_particles_water.png` (bolle azzurre sulla superficie).
- [x] **Boost:** 100 puff tipo `0xff` a 6–31 px dietro la nave, 5 unità/tick
      (360 px/s) con spread ±17,07° (`FUN_00410b80`).
- [x] **Shrapnel visivo:** `FUN_004096f0` — 350 puff per shockwave e materiale
      reattivo, tipo `0xff`, direzione `rand(2047)*0.17857` rad e velocità
      386–450 px/s; `FUN_00409360` — la frammentazione usa una nuvola separata di
      250 puff, tipo casuale 0–511 e velocità 0–129 px/s, che eredita il 25% della
      velocità della bomba. Emessi via `EventBus.shrapnel_requested` /
      `frag_burst_requested` e verificati in `test_particles`/`test_weapons`.
- [x] **Schegge reali della frammentazione:** 150 proiettili lenti con direzione
      `rand(2047)*0.17857` rad e velocità `(rand(255)+2048)*0.02*π/180` unità/tick
      (51–58 px/s), più 100 proiettili a corona ogni 3,6° a π unità/tick (226 px/s);
      tutti ereditano il 25% della velocità della bomba, danno 1200 e proprietario
      dello sparatore. Il lampo/particelle sono saltati se la bomba è dentro un
      solido (byte mappa `0x80`), come il binario.
- [x] **Pixel di splash** (`FUN_00409820`): gocce (modo `0x13`) aggiunte al pool
      acqua con velocità `(rand(255)−rand(255))/1024` unità/tick per asse
      (±18 px/s); restano in acqua finché non ne escono e allora si dissolvono in
      2 pixel di "pop" (modo `0x12`, caduta 0,008 unità/tick per frame, jitter x
      ±0,6 px, muoiono sulla prima cella non vuota sotto `0xf0`). Emissioni:
      2 gocce quando uno scarico tocca l'acqua, 1 quando un proiettile speciale
      entra in acqua o un'arma spara sopra l'acqua, 5 quando un colpo va a segno
      su una nave sopra l'acqua. Verificato in `test_particles` e in
      `tools/shot_splash.png`.
- [x] **Proiettili e speciali** (`docs/decompiled/sprites-sheet.md`):
      `FUN_00405ab0` disegna ogni proiettile normale come un pixel `0xE0`
      (bianco); `FUN_004046e0` disegna i bird di tipo 9 come una croce 3×3 con
      bracci `0xF0` (giallo) e nucleo `0xCB` (rosso). I colori sono le entry
      32/48/11 di `frames640.bear`, caricate a partire da 192. Verificato in
      `test_weapons`.
- [x] **Font bitmap e stella** (`docs/decompiled/sprites-sheet.md`): la tabella
      glifi a `0x420170` (95 codici ASCII 32–126, 4 byte ciascuno) e le regole di
      `FUN_0040a540` (pixel trasparente = primo byte del foglio, sostituzione
      `0xcc→200` e `0xcd→192`, scala e spaziatura per glifo) sono in
      `BitmapText`; l'atlante viene ricampionato una volta per coppia di colori.
      La stella usa i suoi 8 frame da 24×24 alla riga 234 con origine in alto a
      sinistra (posizione stella − 12) e la scritta `GET ME!` a (−6, −10) con i
      colori sprite `#eeb300`/`#00382f`. I colori della stella nel PNG del port
      erano una rampa sintetica: sono stati riportati a `frames640.bear[48..63]`
      (`#ffff00` → `#6d0000`) perché quegli indici sono usati solo dalla stella.
      Regressione in `tools/test_font.tscn` (17 asserzioni) e in `test_match`
      (cella, posizione, colori della stella, etichetta).
- [x] **Navi a due toni** (`docs/decompiled/sprites-sheet.md`): i pixel `0xC1`/
      `0xC2` del foglio (carenza bianca e marcature grigie nel PNG del port)
      vengono sostituiti con i colori per-giocatore di `FUN_0040b660` — P1
      `#00c0a0`/`#006050`, P2 `#ff0000`/`#802200`. `ShipView` costruisce e mette
      in cache una texture ricampionata per coppia di colori; la maschera di
      collisione non cambia (l'alpha resta identico) e `modulate` resta bianco
      salvo il flash del colpo. Verificato in `test_ship_collision`.
- [x] **Etichette sopra le navi** (`docs/decompiled/sprites-sheet.md`):
      `Player%d` (numero giocatore), `Gun%d`/`Special%d` (livello selezionato
      1–4) disegnati con `BitmapText` agli offset originali (−15/−9/−17, −22).
      La modalità arma agganciata viene da `weapon_select_mode`; selezionare
      Gun/Special azzera il contatore introduttivo `0x1f400` (bit `0x2000`,
      −`ftol(dt*250)` per frame), che fa lampeggiare `Player%d` per ~7 s.
      Anche `GET ME!` usa lo stesso contatore e smette di lampeggiare alla
      scadenza (non viene resettato quando la stella respawna). Il flash del
      colpo modula solo lo sprite, non l'etichetta. Verificato in
      `test_ship_collision` e `test_match`.
- [x] **Forme delle particelle** (`FUN_004046e0`, `FUN_00405010`): `ParticlePool`
      separa i tre pool originali (exhaust, bird/effetti, acqua). La rampa exhaust
      è quella vera a 32 entry (`0xFF − (type>>4)`: giallo→rosso scuro, grigio per
      la nuvola di frammentazione); i pop d'acqua `0x12` sono pixel blu `0xD0`, le
      polveri `0x14` usano `0xEF − (contatore>>4)` con fade `ftol(dt·−16)`, e il
      burst di morte `0x15` disegna blocchi 2×2, croci e la riga `P P S S S` nei
      colori del giocatore. Il plus delle armi speciali si inverte (bracci rossi,
      nucleo giallo) tranne che a livello 2. Le gocce d'acqua sono bianche.
      Verificato in `test_particles`, `test_weapons` e `shot_death_burst.png`.

### 3.3 Fedeltà aggancio/ricarica
- [x] Ricarica da agganciati allineata al binario (vedi §2.6): 240/frame, gun/special
      solo su `0x81/0x82`, scudo/fuel su ogni piattaforma.

## Criteri di accettazione Fase 1
- [x] `godot --headless --path . --quit` senza errori.
- [x] Nave che non attraversa il terreno a 240 px/s; livello 08 compreso.
- [x] Acqua che frena e cambia suono; primo piano che copre la nave.
- [x] Layout singolo/verticale/orizzontale con ritagli corretti.
- [x] HUD: barre, vite e punteggio coerenti.

## Verifiche eseguite
- `godot --headless --path . --quit` — avvio pulito.
- `godot --headless --path . --script tools/test_physics.gd` — ordine di aggiornamento,
  costanti, rotazione e rimbalzo verificati contro la trascrizione per-frame originale
  (errore < 1e-4).
- `godot --headless --path . --script tools/test_maps.gd` — 9 mappe logiche caricate,
  piattaforme coerenti con i metadati, spawn liberi.
- `godot --headless --path . res://tools/test_arena.tscn` — layout, HUD (incluso l'ordine
  delle barre nel verticale), aggancio assistito e atterraggio su livello 08, collisione
  su terreno solido, calo scudo da impatto/contatto, acqua/bolle, materiale reattivo,
  esplosione alla morte con burst da 100 particelle.
- `godot --headless --path . res://tools/test_match.tscn` — GET (timer, stella, raccolta,
  respawn, fine partita, vincitore) e WAR (colpi, kill, vite, respawn, moltiplicatore,
  eliminazione), più 1P forzato a GET/singolo.
- `godot --headless --path . res://tools/test_respawn.tscn` — respawn su basi reali:
  piattaforma sotto la nave, centro, codice base registrato, maschera libera, lontananza
  dall'altra nave e rotazione fra le basi (livelli 0–8, 1P e 2P).
- `godot --headless --path . res://tools/test_main.tscn` — menu 1P/2P/GET/WAR, avvio
  partita, pausa/ripresa/uscita, game over, inserimento nome e tabella high score.
- `godot --headless --path . --script tools/test_controls.gd` — mappatura tastiera
  rispetto a `head-on.cfg` (Shift sinistro/destro distinti, default di fabbrica inclusi).
- `godot --headless --path . res://tools/test_weapons.tscn` — Fase 3.1: bossoli e
  velocità di Gun 1–4, costi/cooldown, geometria delle ali di Gun 3, dispersione di
  Gun 4, tipi/raggi/homing degli speciali, 250 schegge-proiettile della
  frammentazione, conteggi shrapnel di shockwave/reattivo,
  boost (100 puff) e selezione armi da agganciati (48 asserzioni).
- `godot --headless --path . res://tools/test_font.tscn` — font bitmap originale:
  tabella glifi 32–126, metriche (GET ME! = 37 px), ricampionamento dei colori
  `0xcc`/`0xcd`, cache dell'atlante e fallback trasparente.
- `godot --headless --path . res://tools/test_particles.tscn` — Fase 3.2: pool
  condiviso, offset/velocità/spread dei puff, fade, bolle sott'acqua, burst di morte,
  nuvola di frammentazione, shrapnel, boost, gocce/pop di splash, cap 1500, z-order
  sopra il foreground e alimentazione da `ShipController`.
- `godot --path . res://tools/visual_particles.tscn` — screenshot dello scarico in
  aria, delle bolle in acqua, di un proiettile da 1 px, dello shrapnel di
  frammentazione e delle gocce di splash (`tools/shot_particles_*.png`,
  `shot_bullet.png`, `shot_shrapnel.png`, `shot_splash.png`).
- `godot --path . res://tools/visual_phase2.tscn` — screenshot di menu, GET con stella e
  timer, pausa, WAR, game over e high score (`tools/shot_*.png`), più verifica F12 BMP.
- `godot --path . res://tools/visual_test.tscn` — screenshot dei quattro layout
  (`tools/shot_*.png`).
- `godot --headless --path . tools/test_stress.tscn --quit-after 3000` — soak test 1200
  frame con due navi, armi, acqua e cambio layout; nessun errore di script. Il flag
  `--quit-after` serve perché lo script stampa `soak done` ma non chiude da solo.
