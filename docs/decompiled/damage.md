# Danni: inventario completo

Fonti: `FUN_00405ab0` (proiettili), `FUN_0040b820` (muri, piattaforme,
contatto nave-nave), `FUN_00405010` (bird dello speciale 1), `FUN_00401000`
(stato fuori controllo). Verificato riga per riga contro
`exe-objdump.asm` il 2026-12-24.

Tutti i valori passano da `__ftol` (`0x414434`), che **tronca verso zero**:
non si arrotonda mai. Lo scudo è un intero con massimo `0xffff` = 65535 e
minimo 0.

## Costanti

| Indirizzo | Valore | Uso |
| --- | --- | --- |
| `0x4206a8` | `1200.0` | danno di un proiettile |
| `0x420718` | `-12000.0` | muro: danno per unità/tick di velocità |
| `0x420714` | `-4096.0` | muro: quota fissa per frame di contatto |
| `0x420700` | `-4096.0` | contatto nave-nave |
| `0x420684` | `2000.0` | forma `0x15` che colpisce un marcatore nave |
| `0x420674` | `-0.85` | bird dello speciale 1: quota percentuale |
| — | `-5000` | bird dello speciale 1: quota fissa |
| `0x43bde0`/`0x43bde4` | 1.0 / 1.15 | moltiplicatore di bilanciamento WAR per nave |
| `0x422084` | `dt = 72/fps` | unità di tempo per frame |

## Proiettili (`FUN_00405ab0`, ramo marcatore `0x405c24`)

```
danno = ftol(moltiplicatore[vittima] * 1200)
scudo = max(0, scudo - danno)
velocità nave += velocità proiettile * 0.1
```

- Ogni proiettile che colpisce una nave fa **150 puff** di polvere
  (`FUN_00408f10(x, y, 0x96, 0x14, 0)`) e suona `shipHit1` (`0x4687f8`).
- Valgono per tutti i proiettili: mitragliatrice, spray dello speciale 2 e le
  150 shard dello speciale 1 (che sono proiettili normali).
- Contatori WAR: ogni colpo valido incrementa il contatore della nave colpita;
  al **51°** (`0x32`) la nave esplode (vedi [`bullet-life.md`](bullet-life.md)).
- Il moltiplicatore è applicato **al singolo colpo**, non al totale, quindi
  `1200 * 1.15` tronca a **1379**, non 1380.

## Muri (`FUN_0040b820`, primo passaggio)

Su **ogni frame** in cui la maschera 24×24 tocca una cella con codice
`>= 0x80`:

```
unità  = ftol(max(|vx|, |vy|))          ; velocità dell'inizio frame
danno  = ftol(moltiplicatore * -12000) * unità     ; 0x40bf1c, 0x40bf23
se codice >= 0x80 e flag agganciato (0x43bee6) == 0:
    danno += ftol(moltiplicatore * -4096)          ; 0x40bf62
scudo -= danno
```

- `unit` è la velocità **prima** del rimbalzo (`be24`/`be28`): il fattore
  `0.5` del rimbalzo non entra nel calcolo.
- Esempi: 288 px/s = 4 unità → `48000 + 4096 = 52096`; 72 px/s = 1 unità →
  `12000 + 4096 = 16096`; sotto 72 px/s l'unica spesa è il fisso 4096.
- Il moltiplicatore tronca **prima** della moltiplicazione per le unità:
  con 1.15 il rate è `13799`, non 13800 (`12000*1.15 = 13799.99…`).
- Il fisso 4096 è saltato solo quando la nave è agganciata (cella piattaforma a
  `(x+12, y+8)` e `|angolo - 180| < 5`). Il termine di velocità **non** è
  saltato: un atterraggio pulito a velocità costa quanto un urto senza il
  fisso. Fermo, a velocità < 1 unità, costa zero.
- Il suono e la polvere dell'urto dipendono dalla velocità (verificato il
  2026-12-25 su `0x40be3b`–`0x40bf0e`):
  - muro: `shipHit2` (`0x4687fc`) sempre;
  - piattaforma: `shipHitPLatform` (`0x468800`) solo se
    `sqrt(vx²+vy²) > 0.15` unità (`0x420720`);
  - con `max(|vx|,|vy|) > 0.5` unità (`0x420640`) — sempre misurato su
    `be24`/`be28` — 25 puff di polvere tipo `0x14` nel pixel d'impatto più
    `shipHit1` (`0x4687f8`) sul muro e un secondo `shipHitPLatform` sulla
    piattaforma. Dettagli in [`ship-physics.md`](ship-physics.md).

## Contatto nave-nave (`FUN_0040b820`, secondo passaggio)

Ogni nave viva stampa i propri pixel opachi in mappa come marcatore
`0xf0 + indice`; la nave con indice più alto che trova un marcatore lo
interpreta come urto:

```
vx, vy della nave corrente = -vx, -vy
vx, vy dell'altra nave (marcatore - 0xf0) = -vx, -vy   ; anche se è un muro
scudo nave corrente -= ftol(moltiplicatore[nave corrente] * 4096)
scudo altra nave    -= ftol(moltiplicatore[marcatore] * 4096)   ; tabella 0x43ba20
```

La tabella `0x43ba20` è indicizzata con il codice del marcatore (`0xf0`,
`0xf1`); l'indirizzo risultante cade dentro la tabella dei moltiplicatori
`0x43bde0`/`0x43bde4`. Quindi **entrambe** le navi perdono `4096 * il proprio
moltiplicatore`, una volta per frame di sovrapposizione. Il port fa lo stesso
via `_resolve_ship_contact` + `_apply_damage_points`.

## Forme `0x15` (esplosione nave, split della forma 7) — `FUN_00405010`, ramo `0x40548b`

Un bird di tipo `0x15` che al controllo di fine movimento cade su un
**marcatore nave** (`0xf0`/`0xf1`):

```
suona shipHit2 (0x4687fc) a volume 0x64 (100)
scudo[vittima] = max(0, scudo[vittima] - ftol(moltiplicatore[vittima] * 2000))
velocità nave += velocità forma * 0.25              ; 0x42069c
150 polveri tipo 0x14 in old_pos (posizione PRE-movimento), FUN_00408f10(old_x, old_y, 0x96, 0x14, 0)
se cella a old_pos == 0x01: 5 gocce d'acqua (FUN_00409820(old_x, old_y, 5, 0x13))
la forma muore
```

`0x420684` = **2000.0**; la tabella letta è `[ebp*4+0x43ba20]` dove `ebp` è il
codice del marcatore `0xf0`/`0xf1`, quindi l'indirizzo coincide con
`0x43bde0`/`0x43bde4`: il moltiplicatore è quello della **vittima** (non del
proprietario della forma) — 2000 in GET, **2299** con il leader WAR
(`ftol(2000 * 1.1499999…)`). Il `ftol` tronca verso zero: con 1.15 si ottiene
2299, non 2300.

Esempi di troncamento del moltiplicatore f32 `1.1499999761581421`:
`ftol(1200·m)` = **1379**, `ftol(2000·m)` = **2299**, `ftol(4096·m)` =
**4710** (`4096·1.1499999… = 4710.4`), `ftol(12000·m)` = **13799**,
`ftol(-12000·m)` = **-13799**, `ftol(-4096·m)` = **-4710**.

Su **terreno** (codice `0x80`–`0xef`) la forma emette 50 polveri `0x14` in
`old_pos` e muore; se il suo id è 7 suona `shipHit2` a volume `0x5d` (93) e si
divide in 4 forme figlie (vedi [`sprites-sheet.md`](sprites-sheet.md)). In
aria/acqua (`< 0x80`) tira `rand(3) == 0` (1 su 4) ed emette uno sparkle
`0xff` nel pool exhaust.

## Ricerca dello spot di `FUN_00408f10`

Tutti gli emettitori `FUN_00408f10(x, y, n, tipo, owner)` (polveri 0x14,
puff 0x10 del pool exhaust, proiettili tipo 8 della raffica homing, altri tipi
nel pool bird) condividono la stessa ricerca prima di scrivere; `FUN_00409820`
(gocce e pop) invece non la fa:

- prova la cella esatta `(ftol(x), ftol(y))`;
- solo se il codice è `0x80` ritenta, al massimo **14** volte (15 controlli,
  `cmp edi,0xf; jl` a `0x408f86`), con offset interi per asse
  `rand(2) − 1` (`rng & 2` → −1 o +1, mai 0: solo i 4 vicini diagonali);
- al 15° fallimento ritorna **senza emettere nulla**;
- la posizione emessa è `posizione originale + offset intero` (non l'angolo
  della cella); solo `0x80` è rifiutato (piattaforme `0x81`–`0x83`, reattivo
  `0x84`, marcatori nave e acque passano).

Conseguenza sul danno: se il punto d'impatto cade in una cella `0x80` circondata
da un blocco solido, polvere, puff e la raffica di 100 proiettili **non vengono
emessi affatto** (le gocce `FUN_00409820` non passano dalla ricerca). La
posizione emessa è quindi `posizione + offset`, con la parte frazionaria
originale intatta.

## Bird dello speciale 1 (`FUN_00405010`)

Impatto diretto su una nave prima del timer:

```
scudo = ftol(scudo * 0.85) - 5000
velocità nave += velocità bird * 2/3
```

Nessun moltiplicatore di bilanciamento. Con scudo ≤ 5882 la nave muore.

Prima del calcolo partono comunque `S3_2` e 50 puff tipo `0x10`
(`FUN_00408f10(x, y, 0x32, 0x10, owner)`), con la ricerca dello spot descritta
sopra: se il punto dell'impatto è in una cella `0x80` circondata da un blocco
solido, i 50 puff non vengono emessi (suono e danno restano). La raffica dello
speciale 2 (`FUN_00408f10(x, y, 100, 8, owner)`, 100 proiettili da 1200) segue
la stessa regola: purché la ricerca dello spot riesca, il danno è quello dei
proiettili normali; se fallisce non viene emesso nulla.

## Stato fuori controllo (`FUN_00401000`, `0x401542`–`0x4019c3`)

Con scudo sotto **10000** e flag `0x43be48` a zero:

- `v = rand(63) - rand(63)`; se `v > 15` (circa 38%) parte
  `outOfControl.bear`, scudo **= 9999**, **8 raffiche da 80** puff tipo
  `0x10` (±7 px attorno alla nave, offset dell'ultimo urto `be40`/`be44`);
- altrimenti il flag vale `1.0` e basta.
- Il blocco che rende la nave davvero fuori controllo è **`|flag| > 1.0`
  stretto** (`0x401577`, `fcomp 1.0` + `jne`): con il flag a esattamente 1.0
  non succede **nulla** (niente deriva, niente bleed, niente spinta) — serve
  solo a impedire un nuovo tiro di dado finché lo scudo non risale.
- Con `|flag| > 1.0`, per frame: angolo `+= flag * 0.5 * dt`; scudo
  `+= ftol(dt * -85)` = **-102 per frame a 60 Hz**; **il propulsore resta
  acceso** con `param_1 += 2.5` (`0x4205f8`), cioè spinge anche senza input
  (direzione `q(angolo + flag)`), brucia `ftol(dt * 20 * param_1)` di carburante
  e continua a emettere i puff di scarico.
- Lo stato si azzera quando lo scudo risale sopra 10000 (la ricarica della
  piattaforma è 240/frame, quindi si esce in fretta); l'allarme si ferma alla
  morte (`FUN_00411e20`).

## Stokes della nave morente (riferimento per il punto 3 di `NOTE.md`)

`FUN_00401000`, ramo morte (`0x401542`→`if shield < 1`, righe 185–210):

```c
FUN_00411d80(DAT_004687f0);                    /* shipExp */
FUN_004095c0(be1c, be20, be24, be28, local_30); /* 100 forme 0x15, owner = indice nave */
/* azzera velocità, timer 180, shield = 0xffff, lives, ... */
```

- La chiamata a `FUN_004095c0` **non è condizionata** al tipo di danno: vale
  per proiettili, forme `0x15`, muri, contatto nave-nave, bleed del fuori
  controllo, timer di respawn ecc. L'owner è `local_30`, l'indice della nave
  (0 per P1, 1 per P2), non `player_id`.
- `FUN_004095c0` (`0x4095c0`): ciclo di 100 iterazioni; ogni iterazione
  controlla `DAT_004686ec < 0x6a4` (**1700**), quindi il tetto è per singola
  particella e non per la chiamata: con 1600 bird già presenti nascono 100
  forme (fino a 1700), con 1700 nessuna. Se il pool bird è pieno a 1700 **per
  una morte precedente**, un'altra morte non aggiunge nulla finché le forme
  precedenti non sono uscite. La nuvola di 50/150 polveri `0x14` e i 350 puff
  dello shockwave restano invece a 1500 (`0x5dc`), ma si rimuovono da soli
  (fade/terreno), quindi non possono svuotare il tetto delle forme.
- Ordine dei passi in `FUN_00401000` (caso 4): `FUN_0040b4b0` (stato/input
  nave) → `FUN_0040b820` (fisica, urti muro/nave-nave) → `FUN_00405010`
  (bird) → `FUN_00405ab0` (proiettili) → `FUN_004060a0` (acqua) →
  `FUN_00406400` (exhaust) → blocco morte/stato. Quindi i proiettili toccano lo
  scudo prima del controllo morte: tra 100 proiettili dello special 2 che
  colpiscono nello stesso frame il primo che arriva a 0 lascia lo scudo a 0 e
  `_destroy_ship` parte una sola volta nello stesso frame (non al successivo);
  gli altri proiettili non hanno più nulla da togliere. In WAR la morte riduce
  `lives` e assegna i 250 punti uccisione nello stesso punto.

## Cosa non fa danno

- Scoppio dello speciale 1 (`FUN_00409360`), onda dello speciale 3
  (`FUN_004096f0`) e boost dello speciale 4 (`FUN_00410b80`): nessun raggio di
  danno, nessun danno diretto. Le 150 shard dello speciale 1 fanno danno solo
  perché sono proiettili.
- La raffica dello speciale 2 (`FUN_004095c0`): sono proiettili normali da
  1200, quindi il danno è quello dei proiettili.

## Port

- `ShipController.apply_damage` applica il moltiplicatore e tronca con
  `int()` come `__ftol`; `_apply_damage_points` applica un valore già scalato.
- `ShipController._on_impact` calcola il danno muro per componente con
  troncamento (`int(12000 * mult) * unità + int(4096 * mult)`), salta il fisso
  quando `docked`, emette la polvere d'impatto (`_emit_impact_dust`, 25 puff) e
  sceglie i suoni `shipHit2`/`shipHit1`/`shipHitPLatform` come sopra; viene
  chiamato anche dal ramo di aggancio pulito (`_sim_step`) con solo il termine
  di velocità.
- `ProjectileController` emette i 150 puff e il suono `shipHit1` sul colpo.
  Dal 2026-12-27 tutti gli effetti dei proiettili e dei bird usano
  `last_old_position` (posizione pre-movimento: `old_x`/`old_y` del binario),
  mentre la cella mappa e il test dei rettangoli vista restano sulla posizione
  nuova: polvere reattiva 30, 51° colpo reattivo (350 schegge, 100 forme,
  `shipExp`), 150 polveri del colpo nave, gocce d'acqua (cella acqua in
  posizione nuova), goccia dei bird su acqua, impatto homing (100 proiettili +
  50 puff), impatto bomba (`S3_2` + 50 puff), detonazione bomba (`FUN_00409360`
  guardia `0x80` e shard in `old`), onda (`FUN_004096f0` guardia `0x80` + 350
  puff in `old`). Dettagli e riferimenti in `bullet-life.md` §«Posizione
  pre-movimento».
- `ShipController.apply_fragment_impact` replica il bird dello speciale 1
  (`floori(0.85 * scudo) - 5000`).
- `ParticlePool` tipo `0x15`: ramo marcatore nave (`shipHit2`, 150 polveri in
  `old_pos`, 5 gocce se `old_pos` è acqua, `ship.apply_damage(2000,
  velocity * 0.25, 0)` → `ftol(mult * 2000)`), ramo terreno (50 polveri, split
  della forma 7 in 4 figlie a `(old_x, old_x)` con `shipHit2` volume 0x5d),
  ramo aria/acqua (sparkle 1 su 4 nel pool exhaust alla nuova posizione).
  `FUN_00408f10` è unificato in `ParticlePool.spot_search` (usata anche da
  `emit_hit_puffs` e da `ProjectileController._spawn_homing_bullets`, che
  risolve lo spot una volta per tutta la raffica).
- `emit_death_burst` usa il tetto `DEATH_BURST_CAP = 1700` (`0x6a4`), gli altri
  emettitori restano a 1500 (`0x5dc`).
- **Esito del punto 3 di `NOTE.md`** (morte per bomba 2 "senza frammenti"):
  `_destroy_ship` chiama sempre `emit_death_burst`; il difetto era un tetto
  sbagliato nel port (introdotto il 18/12, corretto il 27/12): il burst usava
  `MAX_BIRDS = 1500` invece del tetto proprio `1700`. Con la bomba 2 ogni colpo
  della raffica lascia 150 polveri `0x14` e al ~55° colpo il pool bird è già a
  1500, quindi `emit_death_burst` usciva subito e non nasceva **nessuna**
  forma; con un colpo normale il pool è a 150, ben sotto il tetto. Ora le 100
  forme nascono e si vedono in GET e WAR, per P1 e P2, con colpo normale,
  bomba 2 e pool già saturo (totale 1600 voci, 1500 polveri + 100 forme).
  Visivamente la raffica riempie lo schermo di polvere grigia, flash e schizzi,
  ma le forme ci sono e sono disegnate sopra le polveri (indici 1500–1599).
  L'owner resta `player_id` (1/2) nel port contro l'indice nave (0/1) del
  binario: differenza innocua perché `_player_palette` confronta `player_id`.
  Regressione: `tools/test_weapons.gd` §«DEATH BURST ON KILL» (colpo normale,
  bomba 2 reale WAR P1/P2 e GET, pool saturo + danno letale).
- `ShipController._update_out_of_control` replica il ramo `0x401542`
  (soglia 10000, scudo 9999, 8×80 scintille, reset sopra 10000) e lascia
  attivo deriva/bleed/spinta solo con `|flag| > 1.0`; la spinta autonoma e il
  consumo sono in `ShipPhysicsService.build_move_velocity(out_of_control)`,
  i puff continui in `ParticlePool.emit_thrust(..., amount)`.
- Regressioni: `tools/test_ship_collision.tscn` (contatto nave-nave, danno
  muro a 288 e 72 px/s, stato fuori controllo), `tools/test_arena.tscn`
  (urto contro solido, contatto piattaforma inclinato, atterraggio pulito che
  paga solo il termine di velocità), `tools/test_weapons.tscn` (ramo terreno
  con i rettangoli vista `ArenaController.view_rects`/`view_rect_hit`: 50
  polveri in `old_x`/`old_y` e `shipHit2`/`ric` dentro, morte muta fuori;
  effetti reattivi e dei bird in `old_x`/`old_y`) e `tools/test_match.tscn`
  (puff GET per tick nella posizione intera della stella, anche nel frame di
  raccolta).
