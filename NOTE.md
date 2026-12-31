# NOTE — bug osservati e novità da progettare

Stato al **2026-12-27**. Qui si annotano i sintomi, **non** le correzioni: si
indaga un punto per volta, si decompila solo quel tanto che serve e si documenta
in `docs/decompiled/`.

I punti delle note precedenti sono chiusi: sono stati lavorati uno per uno e il
loro esito è in `ROADMAP.md` §3.3 e §3.4.

---

## Bug / discrepanze dall'originale

### 1. Propulsore ruotato di ~45° rispetto alla nave

**Come lo intendo** (confermato a voce): la piuma di scarico non è allineata
all'asse della nave. Invece di aprirsi simmetricamente dietro la poppa — un lato
verso indietro-sinistra e l'altro verso indietro-destra — appare come un
triangolo **ruotato di circa 45°**: un lato va dritto dietro e l'altro va
indietro-sinistra, come se la spinta uscisse verso l'alto-destra mentre la nave
punta in alto.

**Da verificare** (nessuna ipotesi ancora verificata):

- l'offset dei puff usa `angle_degrees` grezzo, la velocità usa
  `quantize_degrees`: lo scarto è al massimo 5.6°, non 45°;
- sospetto principale: `angle_step_index` dello sprite — 45° ≈ **8 frame** della
  griglia a 5.625° — cioè una rotazione del disegno non coerente con l'angolo
  usato per la piuma;
- seconda ipotesi: convenzione `(sin, cos)` di `ShipState.direction_from_degrees`
  (0° = giù) usata per l'offset ma non per il disegno (o viceversa).
- prova pratica: nave ferma a 180° (dritta verso l'alto) e a 90° (verso destra),
  confrontando piuma e sagoma a schermo.

**Fatto** (2026-12-27, confermato dall'utente): la posizione della piuma non va
troncata a intero; si tiene in float come nel binario (`__ftol` solo per bordi e
cella mappa). Dettagli in `docs/decompiled/thruster-flow.md`.

### 2. Costo reale dei colpi subiti — da misurare

Sensazione dell'utente: nell'originale proiettili, impatti e frammenti
toglievano **molta più vita** di adesso. Da verificare contro il binario: la
memoria potrebbe sbagliare.

Valori attuali del port, da riconfermare a uno a uno sul binario 1.1a
(`docs/decompiled/damage.md`):

| Sorgente | Valore nel port |
| --- | --- |
| proiettile (mitragliatrice, shard, raffica special 2) | 1200, × moltiplicatore WAR (1.0 / 1.15) |
| muro | `12000 × unità/tick` + 4096 fissi per frame di contatto |
| contatto nave-nave | 4096 a testa |
| bomba 1 (frammentazione), impatto diretto | 15 % dello scudo − 5000 |
| esplosione / onda (special 3) / boost (special 4) | nessun danno diretto |

In particolare da controllare se manchi un termine (danno dei proiettili
moltiplicato, danno da urto fra navi, danno da esplosione ravvicinata) o se i
numeri giusti siano altri.

**Fatto** (verifica 2026-12-27 contro `exe-objdump.asm` e `all-decompiled.c`;
dettagli in `docs/decompiled/damage.md`):

- tutti i valori della tabella sono stati riconfermati sul binario: proiettile
  `ftol(mult · 1200)` (1379 col leader WAR), muro `ftol(mult · −12000) · unità +
  ftol(mult · −4096)` (13799 / 4710 col leader), contatto nave-nave 4096 a testa
  (4710 col leader), bird dello speciale 1 `ftol(0.85 · scudo) − 5000` (nessun
  moltiplicatore), forma `0x15` su nave `ftol(mult · 2000)` (2299 col leader),
  raffica dello speciale 2 = 100 proiettili normali da 1200, speciali 2/3/4 e
  morte nave senza danno radiale. **Il port è già corretto sul danno**:
  nessuna modifica ai numeri.
- Ricontrollati anche gli effetti collegati: nel binario polvere, schegge,
  forme `0x15`, gocce d'acqua e puff dei bird speciali usano la posizione
  **pre-movimento** (`old_x`/`old_y`), mentre la cella mappa si legge in
  posizione nuova; il port li emette ancora in posizione nuova.
- Decodificato il ramo terreno dei proiettili (`FUN_00405ab0`,
  `0x405d2f–0x405e51`): 50 polveri in `old_pos` + suono (`shipHit2` con
  probabilità 118/128, altrimenti `ric1`/`ric2`/`ric3`) solo se il pixel
  d'impatto cade dentro il rettangolo della vista di un giocatore
  (`DAT_00429960 + 0x24·i`: singolo 20,20 → 624×440; verticale due viste
  308×419; orizzontale 624×216), altrimenti morte silenziosa. Nel port il ramo
  manca del tutto.
- Verificata la stella GET: la posizione del pickup è troncata a intero anche
  nell'originale (nessuna differenza pratica); il timer mostra
  `floor(t/655)` come nel port.
**Fatto** (implementazione 2026-12-27, dettagli in
`docs/decompiled/bullet-life.md` §Port e `ROADMAP.md` §3.8):

- `ProjectileController.last_old_position` (posizione pre-movimento):
  inizializzata a `origin`, aggiornata all'inizio di `_physics_process` e di
  `_move`; usata da polvere 30 e 51° colpo reattivo (350 schegge, 100 forme,
  `shipExp`), 150 polveri del colpo nave, gocce d'acqua (cella acqua letta in
  posizione nuova), goccia dei bird su acqua;
- ramo terreno `Kind.NORMAL` (`_terrain_hit()`): dentro i rettangoli vista 50
  polveri in `old_position` + `shipHit2` (118/128) oppure `ric1-3`; fuori
  morte silenziosa. Rettangoli vista in `ArenaController` (`VIEW_RECTS`,
  `view_rects`, `_update_view_rects()`, `view_rect_hit()`), congelati mentre la
  nave è morta; arena nel gruppo `"arena"`;
- bird speciali (`_impact_homing`, `_spawn_homing_bullets`, `_impact_frag`,
  `_detonate_frag`, `_burst_shockwave`): effetti e guardia cella solida in
  `last_old_position`, cella letta in posizione nuova dove il binario lo fa;
- stella GET (`ArenaController._update_get`): 1 puff tipo `0x10` per tick
  (pool exhaust, owner 0) nella posizione intera della stella, anche nel frame
  di raccolta;
- test: `test_weapons` (sezione TERRAIN HIT BRANCH, richieste di polvere/schegge/puff
  in `old_position`, missile in movimento sul muro) e `test_match` (puff GET
  per tick, frame di raccolta e di spawn); le suite a 2 giocatori che non
  vogliono la stella ora girano in WAR;
- documentazione aggiornata: `bullet-life.md`, `damage.md`, `sprites-sheet.md`,
  `ROADMAP.md` §3.8.

### 3. Morte per bomba 2 senza frammenti

Sintomo: quando una nave viene distrutta, in **qualsiasi** modalità, deve
sempre rilasciare i frammenti dell'esplosione (le 100 particelle radiali tipo
`0x15`). Con la bomba 2 (homing, 100 proiettili al punto d'impatto) sembra che
non venga rilasciato nulla.

**Fatto** (verifica 2026-12-28, dettagli in `docs/decompiled/damage.md`
§«Stokes della nave morente» e `ROADMAP.md` §3.9):

- il difetto c'era: fino al 27/12 `emit_death_burst` usava il tetto sbagliato
  `MAX_BIRDS = 1500` (introdotto il 18/12) invece di `0x6a4 = 1700` del
  binario. Ogni colpo della raffica della bomba 2 lascia 150 polveri e al ~55°
  colpo il pool bird è già a 1500: il burst usciva subito senza aggiungere
  nulla. Con un colpo normale (pool a 150) il problema non si vedeva;
- corretto il 27/12 in `ParticlePool.emit_death_burst` (`DEATH_BURST_CAP =
  1700`); `_destroy_ship` chiamava comunque sempre `emit_death_burst`;
- ricontrollato il 28/12 con sonda headless e catture a schermo: 100 forme
  `0x15` nascono alla morte in GET e WAR, per P1 e P2, con colpo normale,
  bomba 2 reale e pool già saturo a 1500 (pool 1600 = 1500 polveri + 100
  forme); sono disegnate sopra le polveri e sopravvivono ai frame successivi.
  A schermo la raffica riempie l'area di polvere grigia e flash, ma i frammenti
  colorati ci sono;
- nessun numero di danno né tetto è stato cambiato. Owner: `player_id` (1/2)
  nel port contro l'indice nave (0/1) del binario, senza effetto perché la
  palette confronta `player_id`;
- regressione: `tools/test_weapons.gd` §«DEATH BURST ON KILL» (colpo normale,
  bomba 2 reale WAR P1/P2 e GET, pool saturo + danno letale).

---

## Novità rispetto all'originale (da progettare, non ancora implementate)

Regola di lavoro: il port resta **1:1** con HEAD-ON 1.1a. Le novità non
entrano mai nel codice che replica il binario: stanno in un livello separato,
attivabile, e la build "fedele" deve continuare a passare le suite esistenti.
Se una novità tocca le regole (es. più di 2 navi), va isolata in un ramo
"esteso" esplicito e non nel percorso dell'originale.

### 4.1 Multiplayer online fino a 4 giocatori

Da valutare come "trasporto", non come gioco nuovo: la simulazione autoritativa
resta quella del single player (stesso step fisso, stesse regole), in rete
viaggiano solo input e stato. Vincolo del binario: il gioco originale conosce
2 navi (`0x43b42c` = numero navi, slot da `0x3c` float), quindi 4 slot sono una
estensione da tenere dietro un flag, con le selezioni piattaforma/arma e la
logica GET/WAR da generalizzare da 2 a N.

**Come non "montarci sopra":**

- cartelle assets separate e un'impostazione che sceglie il set;
- mappe logiche e mappe di collisione uniche, indipendenti dal set grafico;
- novità sempre dietro una modalità/flag ("Online") così che la modalità
  fedele resti verificabile con le regressioni attuali;
- documentare in `docs/decompiled/` **solo** ciò che viene dal binario; le
  scelte nuove vanno in un documento a parte (`docs/novita.md`).

**Sottotask in parallelo (utente): font completo.** La tabella glifi del
binario (`0x420170`, qui `BitmapText.GLYPHS`) copre 80 dei 95 caratteri ASCII
32..126: `#` `$` `%` `&` `*` `;` `<` `>` `\` `_` `` ` `` `{` `|` `}` `~`
puntano al blocco vuoto.
Per le schermate online (codice stanza, lobby) bastano A–Z, a–z, 0–9 e la
punteggiatura presente, ma per un font completo servono anche i 15 glifi
mancanti: da recuperare dall'originale (area inserimento nome dei migliori
punteggi, VM Windows XP / compatibility mode) come foglio PNG + tabella dei
rettangoli; poi si innestano in `BitmapText`.

**Stato (2026-12-30):** primo traguardo fatto, WAR 1v1 online su desktop:
server relay Go (`server/`), trasporto WebSocket, `NetService` + `MatchNetwork`
(host autoritario con snapshot 60 Hz + eventi, guest che replica e manda solo
input), schermate online (menu, codice, lobby), campi di configurazione
`multiplayer` e `online_server`. Scelte e protocollo in
`docs/novita-multiplayer.md`; test `test_net_match`, `test_net_transport`,
`test_online_ui`, `test_ship_input` e `go test ./...` in `server/`. Prossimi
passi: GET online sulla stessa rete, più di 2 giocatori (generalizzare regole
e selezioni da 2 a N), prova della partita nel browser (serve `wss://`), font
completo (sottotask qui sopra).
