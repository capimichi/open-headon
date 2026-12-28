# Vita dei proiettili e colpi sul proprietario

Fonti: `FUN_00405ab0` (proiettili normali, record a 5 float in `0x460994`),
`FUN_00405010` (specials, record a 7 float in `0x453d38`), `FUN_0040b820`
(marcatori nave).

## Nessun timer per i proiettili normali

`FUN_00405ab0` aggiorna l'array dei proiettili e per ognuno fa **un solo**
controllo sulla mappa, dopo averlo spostato di `velocità * _DAT_00422084`.
Non esiste nessun contatore di vita: un proiettile viene liberato solo quando

- il proprietario non è valido (`owner > 3`), o
- il centro esce dalla mappa (`x < 0`, `x > larghezza`, `y < 0`, `y > altezza`):
  il ramo "Runaway Bullet" lo sposta a `(100,100)`, azzera la velocità e lo
  marca morto;
- la cella è `0x84` (materiale reattivo): **30 puff di polvere** tipo `0x14`
  (`FUN_00408f10(x, y, 0x1e, 0x14, 2)`), contatore `0x468700`; quando il
  contatore supera `0x32` (cioè al **51° colpo**) esplode: `FUN_004096f0`
  (350 puff di schegge), `FUN_004095c0` (100 forme detrito, owner 2),
  suono `shipExp` (`0x4687f0`) e contatore azzerato;
- la cella è tra `0x80` e `0xEF`: morte; se il punto d'impatto cade in un
  rettangolo vista, 50 polveri in `old_x`/`old_y` e `shipHit2`/ric (vedi sotto);
- la cella è `0xF0`/`0xF1`, cioè un **marcatore nave**: il proiettile colpisce
  la nave di quell'indice.

Anche le shard della bomba a frammentazione sono proiettili normali
(`FUN_00409360` li accoda allo stesso array), quindi non scadono mai: volano
finché non colpiscono terreno/nave o escono dalla mappa.

## Suoni del colpo

Il ramo marcatore (`0xF0`/`0xF1`) suona **sempre** `DAT_004687f8`, cioè
`gameData/snd/shipHit1.bear`, prima di applicare il danno: ogni proiettile che
finisce su una nave si sente, compreso quello che colpisce la nave che l'ha
sparato.

Il ramo terreno (`0x80..0xEF`, `0x405d2f–0x405e51`) è decodificato. Il
proiettile muore sempre; prima di liberarlo il binario scorre i rettangoli
vista dei giocatori (`DAT_00429960 + 0x24·i`, 8 slot) e verifica con i valori
tratti dalla **nuova** posizione (`ftol(new_x)`, `ftol(new_y)`):

- `ebp = 0x429974 + 0x24·i`: `[ebp-4]` = `x` (`0x429970`), `[ebp]` = `y`
  (`0x429974`), `[ebp-0xc]` = `w` (`0x429968`), `[ebp-8]` = `h`
  (`0x42996c`);
- colpisce se `0 < ftol(new_x) − x < w − 1` **e** `0 < ftol(new_y) − y < h − 1`
  (confronti stretti, `0x405d77–0x405d99`).

Al primo rettangolo colpito (`bVar5` = 1, azzerato per proiettile a
`0x405f08`): con probabilità 118/128 (`rand(0x7f) <= 0x75`, `0x405da9`) suona
`shipHit2` (`0x4687fc`) a volume `0x49 + rand(0xf)`, altrimenti `FUN_0040b580(2)`
sceglie uno tra `ric1`/`ric2`/`ric3` (`0x468818`/`0x46881c`/`0x468820`) a
volume `0x52`; poi `FUN_00408f10(old_x, old_y, 0x32, 0x14, 0)` = **50 polveri
tipo `0x14` nella posizione pre-movimento**. Fuori da tutti i rettangoli il
proiettile muore in silenzio, senza polvere né suono. Le celle `0x84` (materiale
reattivo) non hanno suono finché il contatore `0x468700` non arriva a 51: lì
esplosione, shrapnel e `shipExp` (sempre in `old_x`/`old_y`, `0x405bb7–0x405c06`).

## Rettangoli vista (`0x402bb2–0x402d12`, `FUN_004081e0`)

`FUN_004081e0` (`0x408227–0x408368`) inizializza la tabella a `DAT_00429960`
+ `0x24·i` (9 dword per giocatore). Campi: `+0` = 8, `+4` = dimensioni cella
frame (8, 4 o 0xf2 a seconda del layout), `+8` = `w`, `+0xc` = `h`, `+0x10` =
`x`, `+0x14` = `y`. I valori `0x429984` = 324 e `0x429988` = `0xf2` sono bordi
del bezel, **non** `x`/`y` logiche. Valori logici (640×480):

| Layout | Rettangolo base per nave |
| --- | --- |
| singolo (`DAT_0043b460` = 0) | `(20, 20, 624, 440)` |
| verticale (`DAT_0043b460` = 1) | `(20, 20, 308, 419)` per entrambe |
| orizzontale | `(0, 0, 624, 216)` per entrambe (x/y in BSS, ricalcolate) |
| 2P a vista singola (`DAT_00468744`) | `(20, 20, 624, 440)` per entrambe |

Ogni frame, **dopo** l'update dei bird (`FUN_00405010`) e prima del disegno,
per ogni nave con timer di respawn `be3c == 0` (viva):

- `half_w = w >> 1`, `half_h = h >> 1` (divisione intera: 419/2 = 209);
- `x = ftol(ship.x) − half_w`, `y = ftol(ship.y) − half_h`;
- se `x < 0` → 0; se `x >= mapW − w` → `mapW − w − 1`; idem `y` con `h`/`mapH`.

Le navi morte/in respawn **conservano** l'ultimo rettangolo (la tabella non
viene toccata). La `x`/`y` di base dello slot 1 (e di entrambe in orizzontale)
parte da 0 in BSS, ma per ogni nave viva viene ricalcolata al primo frame, quindi
il valore iniziale non conta.

## Posizione pre-movimento (`old_x`/`old_y`)

Sia `FUN_00405ab0` sia `FUN_00405010` salvano `old_x`/`old_y` all'inizio
dell'iterazione (prima di spostare), leggono la cella mappa nella posizione
nuova e usano `old_x`/`old_y` per **tutti** gli effetti:

- reattivo `0x84`: 30 polveri; al 51° colpo 350 schegge (`FUN_004096f0`), 100
  forme (`FUN_004095c0`) e `shipExp` (`0x405bb7–0x405c06`);
- marcatore nave: 150 polveri (`0x405cda–0x405ce0`); le 5 gocce d'acqua vanno
  in `old`, ma la cella acqua è letta nella posizione nuova
  (`0x405ce5–0x405d1c`);
- terreno: 50 polveri come sopra;
- bird di tipo 9/21 su acqua: 1 goccia in `old` (`0x4057a6`);
- speciali: il timer della bomba 1 chiama `FUN_00409360(old, vel*0.25, owner)`
  (`0x4053c1–0x4053e7`), che legge la cella `(ftol(old_x), ftol(old_y))` e se
  è `0x80` esce senza suono, polveri né schegge; altrimenti 250 schegge e
  `DAT_004687cc`. Il timer dell'onda (`0x4051cd`) e l'impatto (`0x4057e6`)
  chiamano `FUN_004096f0(old, ...)`, che allo stesso modo ritorna su cella
  `0x80` e altrimenti suona `S3_2` e mette 350 polveri tipo `0xff`. L'impatto
  dell'homing (`0x40583a–0x405878`) mette in `old` i 100 proiettili e le 50
  polveri `S2_3`/`S3_2`.

Il materiale reattivo coincide con il **livello verde con l'aereo**: ogni
proiettile che lo colpisce lascia una piccola nuvola di polvere e dopo 51 colpi
la zona "esplode" sprigionando schegge. Nel port questo è
`LevelMapService.register_reactive_hit` (soglia 51) più
`dust_puffs_requested`/`shape_burst_requested`.

Il bird della bomba a frammentazione su una nave suona invece `S3_2`
(`0x4687e4`), come su qualsiasi cella `>= 0x80`.

Il port riproduce `shipHit1` sul colpo in nave, `S3_2` sul bird e, dal
2026-12-27, il ramo terreno con il gating sui rettangoli vista (vedi Port).

## Il colpo vale anche per chi ha sparato

Il controllo del marcatore non guarda il proprietario del proiettile:

```c
fVar1 = (float)(uVar9 - 0xf0);           /* player colpito */
if ((pfVar15[3] != fVar1) && (DAT_00422047 != '\0'))
    (&DAT_0043bebc)[(int)pfVar15[3] * 0x3c]++;   /* solo punto WAR al tiratore */
uVar9 = shield[fVar1] - ftol(<danno>);   /* applicato sempre */
```

Quindi un proiettile che torna indietro e tocca la propria nave **le fa danno**;
l'unica cosa saltata è il punto WAR, contato solo se tiratore e bersaglio sono
diversi. Lo stesso vale per il bird della bomba a frammentazione
(`FUN_00405010`, scudo `-5000 - ftol(0.85 * scudo)` applicato al proprietario del
marcatore, senza controlli sull'owner).

Nota: poiché la verifica avviene una volta per frame sulla posizione finale, il
proiettile sparato a 7 px (Gun 2) parte dentro la sagoma della propria nave ma
al primo controllo è già uscito. Il port mantiene i substep solo per il
terreno, non per le navi, così il comportamento resta identico.

## Port

- `ProjectileController.Kind.NORMAL`: `lifetime = INF`; `_left_map()` chiude il
  proiettile appena il centro esce dalla mappa.
- `_move()` fa i controlli del terreno in substep da 2 px e il controllo delle
  navi una volta sola, dopo l'intero spostamento del frame.
- `_find_ship_hit()` non esclude più il tiratore; `apply_damage`/
  `apply_fragment_impact` continuano a saltare il punto WAR quando
  `attacker_id == player_id`.
- Il colpo normale su una nave emette `shipHit1` (prima mancava: i proiettili
  colpivano senza suono).
- La bomba a frammentazione ha ancora `lifetime = 43/72 + 1 s` come guardia (il
  suo timer reale è `FRAGMENT_DELAY`).
- **Posizione pre-movimento** (2026-12-27): `ProjectileController` ha
  `last_old_position`, inizializzata a `origin` in `setup()`, riassegnata a
  `global_position` all'inizio di `_physics_process` (prima del controllo
  `lifetime` e del timer, così `_finish()`/`_detonate_frag`/`_burst_shockwave`
  usano la posizione di inizio frame) e di nuovo all'inizio di `_move` (prima
  dei substep). Tutti gli effetti — polvere 30 e 51° colpo reattivo (350
  schegge, 100 forme, `shipExp`), 150 polveri del colpo nave, 5 gocce (cella
  acqua letta in `global_position`), goccia dei bird su acqua, 50 polveri del
  ramo terreno, impatto homing (100 proiettili e 50 puff), impatto bomba
  (`S3_2` + 50 puff), detonazione bomba (`explosion_occurred`,
  `frag_burst_requested`, shard), onda (`S3_2` + 350 puff, guardia `0x80`
  inclusa) — leggono `last_old_position`. La cella mappa resta letta in
  `global_position`.
- **Ramo terreno** (`_terrain_hit()`): attivo solo per `Kind.NORMAL` su codice
  `0x80..0xef` (la condizione del ramo solido è ora `< CODE_SHIP_MARKER_1`,
  perché i marcatori `0xf0`+ sono gestiti a parte via `_find_ship_hit`). Se
  l'arena (parametro opzionale `arena` in `setup()`, altrimenti gruppo
  `"arena"`) ha `view_rect_hit(global_position)` vero: `randi() & 0x7f <=
  0x75` → `shipHit2`, altrimenti `TERRAIN_RIC_SOUNDS[randi_range(0, 2)]`;
  sempre 50 polveri (`TERRAIN_HIT_DUST`) in `last_old_position`. Fuori dai
  rettangoli `queue_free()` muto. Lo `_spawn_hit_spark` del port è stato tolto
  dal ramo terreno (resta su reattivo `0x84` e marcatore).
- **Rettangoli vista** in `ArenaController`: `VIEW_RECTS` con i valori logici
  di `FUN_004081e0`, `view_rects: Array[Rect2i]` (una voce per nave) e
  `_update_view_rects()`: per le navi vive (`state.is_alive`, cioè timer
  `be3c == 0`) `x = floori(ship.x) − (w >> 1)`, `y = floori(ship.y) − (h >> 1)`,
  clamp a `[0, maxi(0, map − size − 1)]`; le navi morte/in respawn congelano
  l'ultimo rettangolo. Chiamata in `_physics_process` prima di `_update_get`,
  in `set_layout()` e in `load_level()`. `view_rect_hit(point)` usa
  `floori(point)` e i confronti stretti `0 < dx < w − 1`, `0 < dy < h − 1` su
  ogni rettangolo. `_ready()` aggiunge l'arena al gruppo `"arena"`.
- **Puff GET** (`ArenaController._update_get`): snapshot `had_star` e
  `(star_x, star_y)` troncati a intero dopo l'eventuale spawn e prima del ciclo
  di raccolta; dopo il pickup, se `had_star`,
  `EventBus.hit_puffs_requested.emit(Vector2(float(star_x), float(star_y)), 1, 0)`
  (pool exhaust, spot search, jitter `(rand(255)−rand(255))/64`, owner 0).
  Anche nel frame di raccolta.
- `tests`: le suite a 2 giocatori che non vogliono la stella (`test_weapons`,
  `test_particles`, `test_ship_collision`, `test_stress`, `test_arena`) ora
  impostano `game_mode = MatchRulesService.Mode.WAR`, perché il puff GET di
  ogni frame finirebbe nel pool exhaust contato dai test.
- Regressione: `tools/test_weapons.gd`, sezione BULLET LIFE AND SELF HITS
  (proiettile senza scadenza, rimozione fuori mappa, colpo e danno al
  proprietario, `shipHit1` sul colpo a una nave), sezione TERRAIN HIT BRANCH
  (cella solida dentro un rettangolo vista → 50 polveri in `old_x`/`old_y` +
  `shipHit2` o ric, 80 tiri coprono entrambi i rami; cella fuori → nessuna
  polvere, nessun suono, proiettile rimosso), sezione SPECIAL 2 (raffica e
  puff in `last_old_position`, missile in movimento che muore sul muro con
  `S2_3`/`S3_2` e puff in posizione di inizio frame) e sezione REACTIVE
  MATERIAL (polvere 30, 350 schegge, 100 forme con owner 2 e `shipExp` tutti
  in `old_x`/`old_y`); `tools/test_match.gd` (un puff GET per tick nella
  posizione intera della stella, owner 0, presente anche nel frame di raccolta
  e in quello di spawn).
