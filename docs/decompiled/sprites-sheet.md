# Foglio sprite e font bitmap

Fonti: `FUN_004079b0` (caricamento BEAR3), `FUN_00403e10` (disegno navi,
stella e testo), `FUN_0040a540` (blitter di testo), tabella glifi a
`0x420170`, costanti in `.rdata`.

## Caricamento e tavolozza

`gameData/gfx/sprites.bear` è un BEAR3 di tipo 2, 192×320, 64 colori
condivisi, caricato in `DAT_00444cf0` con **offset tavolozza `0xc0` = 192** e
pitch `0xc0`:

```
FUN_004079b0("gameData/gfx/sprites.bear", 0x444cf0, 0, 0xc0)
```

L'offset viene sommato a ogni indice di pixel del file, quindi nel buffer i
valori vanno da 192 a 255. La tavolozza 192–255 arriva da `frames640.bear`,
caricato con lo stesso offset:

```
FUN_004079b0("gameData/gfx/frames640.bear", ..., 0, 0xc0)
```

I file livello invece usano offset 0, e le loro tavolozze hanno al massimo 190
colori (level08): gli indici 192–255 restano quelli del foglio sprite.

Layout del foglio (in pixel del file, 0–63):

| area | y | contenuto |
|------|---|-----------|
| navi | 0–191 | 8×8 frame da 24×24, frame `i` a `x=(i&7)*24, y=(i>>3)*24` |
| font | 195–230 | maiuscole y=195, minuscole y=204, cifre y=214, punteggiatura y=222 |
| stella | 234–256 | 8 frame da 24×24, `frame*24`, riga 234 |

Il pixel `(0,0)` del foglio è il colore chiave di trasparenza (indice file 11
→ 203 nel buffer): `FUN_00403e10` e `FUN_0040a540` lo saltano.

## Tabella dei glifi (`0x420170`)

Quattro byte per ogni codice ASCII: `srcX, srcY, width−1, height−1`. Esempi:

| carattere | srcX | srcY | width | height |
|-----------|------|------|-------|--------|
| spazio | 149 | 195 | 4 | 10 |
| `A` | 0 | 195 | 5 | 8 |
| `G` | 30 | 195 | 5 | 8 |
| `0` | 0 | 214 | 4 | 8 |
| `!` | 46 | 222 | 2 | 8 |

I caratteri non supportati (`#`, `$`, `%`, `&`, `*`, `;`, `<`, `>`, `\`, `_`,
`` ` ``, `{`, `|`, `}`, `~`) puntano tutti a `(150,195)` 11×11, un blocco
completamente trasparente: non disegnano nulla.

## Blitter di testo (`FUN_0040a540`)

```
FUN_0040a540(x, y, scale, spacing, color5, color6, color7, force, surface)
```

- legge la stringa da `DAT_0043ba98` fino al byte `0`;
- per ogni glifo copia `width` colonne e `height` righe da
  `DAT_00444cf0 + srcX + srcY*0xc0`, avanzando di una riga di foglio (0xc0) per
  ogni riga di glifo;
- salta i pixel uguali al primo byte del foglio (trasparente), a meno che
  `force != 0`;
- sostituisce il pixel `0xcc` con `color5` e il pixel `0xcd` con `color6`;
- con `color7`/`force` gestisce anche un secondo colore di sfondo (non usato
  nelle chiamate dell'arena, dove `color7=0`, `force=0`);
- ogni pixel sorgente diventa un blocco `scale×scale` (se `scale > 1`);
- il cursore avanza di `width*scale + spacing` pixel per carattere.

Nel buffer sprite `0xcc` = 204 = indice tavolozza 12 (`#ffffff`) e `0xcd` =
205 = indice 13 (`#000000`). Le chiamate nell'arena passano
`color5=200` (indice sprite 8, `#eeb300` arancio) e `color6=192` (indice
sprite 0, `#00382f` verde scurissimo), con `scale=1`, `spacing=1`.

### Testi dell'arena

- `GET ME!` — `FUN_0040a540(sprite_x − 6, sprite_y − 10, 1, 1, 200, 0xc0, 0, 0, 0)`
  dove `(sprite_x, sprite_y)` è l'angolo in alto a sinistra della cella della
  stella (posizione stella − 12 su entrambi gli assi). Larghezza visiva 37 px.
  Come le etichette delle navi, è disegnato solo mentre il bit `0x2000` del
  contatore della pseudo-nave stella è attivo: il contatore viene inizializzato
  una sola volta all'inizio della partita e **non** viene azzerato quando la
  stella viene raccolta e ricreata, quindi la scritta lampeggia per i primi
  ~7 s e poi sparisce per il resto della partita.
- `Player%d` / `Gun%d` / `Special%d` — sopra le navi, con la stessa coppia di
  colori. Il testo è sempre disegnato a `y = sprite_y − 10`, con l'ascissa
  spostata rispetto all'angolo sinistro della cella: `Player` −3, `Gun` +3,
  `Special` −5 (compensa la diversa larghezza per centrare la scritta).
  - `Player%d`: numero del giocatore (indice entità + 1). Compare solo quando
    la modalità arma `DAT_0043bed0 == 0` e il bit `0x2000` del contatore
    per-nave `DAT_0043becc` è attivo.
  - `Gun%d`: livello del cannone `DAT_0043bed4` (1–4); compare ogni frame in
    cui `bed0 == 1`.
  - `Special%d`: livello dello speciale `DAT_0043bed8` (1–4); compare ogni
    frame in cui `bed0 == 2`.
  - `bed0` è la selezione fatta mentre la nave è agganciata (`DAT_0043bee6`):
    il tasto Speciale la fa ciclare 0→1→2→0 e quando si sgancia torna a 0.
  - Il disegno di Gun/Special azzera `DAT_0043becc`, quindi dopo la prima
    selezione l'etichetta `Player%d` non ricompare più.
  - Il contatore parte da `0x1f400` all'inizio della partita (unico punto di
    inizializzazione, `0x40e853`) e perde `ftol(dt * 250)` per frame
    (costante `0x420630` = 250; a 72 Hz 250/tick). Il bit `0x2000` si accende a
    blocchi di 8192 unità (~0,455 s a 72 Hz): l'etichetta lampeggia per i primi
    ~7 s.

## Navi (`FUN_00403e10`)

- frame = `ftol(angolo_gradi * 0.1777778)` (= `angolo / 5.625°`), 0–63;
- offset nel foglio `x=(frame&7)*24`, `y=(frame>>3)*24`; il frame viene
  disegnato con l'angolo in alto a sinistra a `(int(x)−12, int(y)−12)`,
  ritagliato sul viewport, e copiato solo dove la cella mappa sotto il pixel è
  `< 0x40` (cioè non è solida);
- i pixel `0xC1` e `0xC2` del foglio (indici file 1 e 2) vengono sostituiti
  con i colori per-giocatore `DAT_0043bedc`/`DAT_0043bee0`. In `FUN_0040b660`
  i valori iniziali sono, per le quattro navi possibili:
  `0xC1/0xC2` (`#00c0a0`/`#006050`, verde acqua), `0xCB/0xFD`
  (`#ff0000`/`#802200`, rosso), `0xD7/0xE2` (`#0000b9`/`#e4e4e4`, blu/grigio)
  e i rispettivi campi a +0x1e0; quindi la nave non è bianca con un puntino
  colorato, ma è interamente a due toni. Nel PNG del port la carena è bianca e
  le marcature sono grigie `(170,180,190)`: `ShipView.set_player_colors()`
  sostituisce esattamente quei due colori con la coppia del giocatore e mette
  in cache una texture ricampionata per coppia (l'alpha resta invariato, quindi
  la maschera 24×24 di collisione non cambia); `modulate` resta bianco e serve
  solo al flash del colpo;
- se lo stato entità `DAT_0043bec8 == 4` (la stella), la riga del frame riceve
  `+0xea` = 234: sono gli 8 frame di rotazione della stella.

## Stella

Entità pseudo-nave aggiuntiva (`DAT_0043b42c + 1`). Rotazione:

- `angolo += dt * 0.9375` (`0x420588`) per tick; a 60 Hz `dt=1.2` →
  1,125°/frame;
- quando `angolo > 45.0` (double a `0x420580`) riparte da 0;
- frame = `ftol(angolo * 0.1777778)`: 8 frame da 5,625° ciascuno;
- il frame è disegnato come le navi ma con la riga `y = 0 + 234`, cella 24×24
  centrata sulla posizione stella;
- **puff della stella**: finché la stella è attiva (frame di spawn compreso;
  `0x402e77–0x402f2e`) il blocco GET chiama ogni frame
  `FUN_00408f10((float)lVar22, (float)lVar23, 1, 0x10, 0)` con `lVar22`/`lVar23`
  = posizione stella troncata a intero, **dopo** il controllo di raccolta: il
  frame in cui la stella viene raccolta emette comunque il suo puff. Il puff è
  il tipo `0x10` nel pool exhaust (spot search, jitter
  `(rand(255)−rand(255))/64`, owner 0), quindi un singolo pixel giallo che può
  spingere una nave con la regola `velocity/30`.

## Proiettili e speciali

- `FUN_00405ab0` (pool a 5 float, proiettili normali) scrive un solo pixel
  `0xE0` = 224: tavolozza sprite indice 32, **bianco** `#ffffff`. Tutti i
  proiettili normali — comprese le 250 schegge della frammentazione — sono
  quindi identici.
- `FUN_004046e0` (pool a 7 float, bird e particelle) disegna i bird di tipo 9
  come una croce 3×3 con l'angolo in alto a sinistra in `(ftol(x), ftol(y))`.
  Se il livello speciale del proprietario (`DAT_0043bed8`) è **2**, i bracci
  sono `0xF0` = 240 (indice 48, **giallo** `#ffff00`) e il nucleo `0xCB` = 203
  (indice 11, **rosso** `#ff0000`); per tutti gli altri livelli la coppia è
  **invertita** (bracci rossi, nucleo giallo). Vale per bomba a
  frammentazione, onda e missile; l'homing, quando il contatore supera
  `0x1fe`, aggiunge una scia di pixel lungo un arco con colore
  `((contatore >> 3 & 0x1f) + 1) / 2 − 0x21` = `0xE0..0xEF` (non replicata nel
  port).

### Pool delle particelle

L'originale ha tre pool separati; il port li riproduce tutti in
`ParticlePool`.

**Pool exhaust** (`DAT_00430508`, 7 float, cap 1500, `FUN_00406400`): puffs di
spinta, schegge (`0xFF`), nuvola della frammentazione (`rand(0x1FF)`) e puffs
da impatto. Il tipo cala di `10·dt` per frame; il colore disegnato è
`0xFF − (type >> 4)`, cioè una rampa di 32 entry della tavolozza condivisa:
indici 0–15 → palette 255–240 (`#6d0000` → `#ffff00`, tipi 0–255) e indici
16–31 → palette 239–224 (`#373737` → `#ffffff`, usata dai tipi 256–511 della
nuvola di frammentazione). **Posizione**: l'update scrive `x += dt·vx`,
`y += dt·vy` in **float** (`fstp [esi-0x10]`, `fstp [esi-0xc]` a
`0x406451`/`0x406464`); la troncatura `__ftol` serve solo al controllo bordi e
alla lettura della cella mappa (`0x4064f3`–`0x406516`). Se si troncasse la
posizione salvata, le velocità laterali < 1 px/frame resterebbero congelate e
la scia apparirebbe come colonne verticali staccate invece di un ventaglio
simmetrico. Sul ramo piattaforma `0x81–0x83` la `vy` diventa `vy·−0,25`
(float, senza ftol) e `x/y` tornano alla posizione precedente; sul ramo
`0x80/0x84` la velocità viene azzerata.

**Pool bird** (`DAT_00453d38`, 7 float `[x, y, vx, vy, contatore, tipo,
proprietario]`, cap 1500, `FUN_00405010`):

| tipo | forma / colore | fisica |
|------|----------------|--------|
| `0x10` | croce 3×3 con bracci gialli e nucleo rosso (default del disegno) | nessuna forza, nessun fade |
| `0x12` | pixel `0xD0` = 208, **blu** `#0000ff` | drag 0,99, gravità 0,008; jitter x `±(rand(15)−rand(15))·0,04`; muore sulla prima cella ≠ 0 e < 0xF0 |
| `0x14` | pixel colore `0xEF − (contatore >> 4)` = palette 239–224, grigio chiaro → scuro | drag + gravità; contatore `+= ftol(dt·−16)`; muore sotto 0, su celle > 0x7F, e lascia una goccia sull'acqua |
| `0x15` | forma = contatore (`rand(7)` è `rng & 7`, quindi **0–7**) nei due colori del giocatore | `vy += 2·0,008`; su codice > 0x7F (terreno 0x80–0xEF) emette 50 polveri `0x14` nella posizione **pre-movimento** (`old_pos`) e muore; se la forma è `7` suona `shipHit2` (volume `0x5d`) e si divide in 4 forme (vedi sotto). Su marcatore nave (0xF0/0xF1, ramo `0x40548b`): `shipHit2` volume `0x64`, scudo `max(0, scudo − ftol(moltiplicatore[vittima]·2000))` (`0x43ba20` → `0x43bde0`/`0x43bde4`, cioè il moltiplicatore WAR della nave colpita; `0x420684` = 2000), spinta nave `+= velocità·0,25` (`0x42069c`), 150 polveri `0x14` in `old_pos`, e se la cella in `old_pos` è esattamente `0x01` (acqua; il `0x41` waterfall non conta) 5 gocce d'acqua (`FUN_00409820(old_x, old_y, 5, 0x13)`), poi muore. In aria/acqua/foreground (`< 0x80`, ramo `0x4056bb`) tira `rand(3) == 0` (`rng & 3`, **1 su 4**): emette uno sparkle `0xFF` nel pool exhaust nella posizione **nuova** con velocità `(rand(255)−rand(255))·1/1024` unità/tick (`0x420678`) per asse, `spent = 0`, owner del genitore; la forma sopravvive |

Dettagli del ramo terreno (`0x405562`):

- la polvere `0x14` è `FUN_00408f10(old_x, old_y, 0x32, 0x14, 0)` con la ricerca
  dello spot descritta sotto;
- forma `7`: `shipHit2` volume `0x5d` (93) e ciclo di 4 spawn (ciascuno
  protetto dal tetto del pool bird `0x5dc` = 1500, controllato per ogni
  iterazione): posizione `(old_x, old_x)` — il binario legge due volte
  `[esp+0x14]` (bug originale, anche per la y), `x = [esp+0x14]` e
  `y = [esp+0x14]` a `0x40558d`–`0x4055ac`; velocità = `vel_genitore·−0,25`
  (`0x420680`) più `(rand(255)−rand(255))·0,005` unità/tick (`0x42067c`) per
  asse (ordine dei tiri: x, poi y, poi id); id forma `FUN_0040b580(6)` (0–6);
  tipo `0x15`; owner = quello del genitore. Il genitore muore.

La ricerca dello spot di `FUN_00408f10` (identica per tutti i tipi: `0x408f44`–`0x408f8e`,
tipo `0x10` a `0x4090bf`–`0x40910f`, tipo `8` a `0x409220`–`0x409270`):

- prima prova la cella esatta `(ftol(x), ftol(y))`;
- se il codice è `0x80` (solido) e solo in quel caso, ritenta al massimo **14**
  volte (15 controlli in tutto) con offset per asse `rand(2) − 1`
  (`FUN_004086f0(2) = rng & 2` → −1 oppure +1, **mai 0**: solo i quattro
  vicini diagonali);
- se anche il 15° controllo fallisce ritorna senza emettere nulla;
- la posizione emessa è `posizione originale + offset intero`
  (`(float)local_4 + param_1`, `0x408fe8`/`0x408fee`; per il tipo 8
  `0x409220`–...): la parte frazionaria resta, non è l'angolo della cella;
- **solo** `0x80` viene rifiutato: piattaforme `0x81`–`0x83`, materiale
  reattivo `0x84`, marcatori nave `0xF0`/`0xF1` e acque sono accettati;
- tipo `0x14` (e gli altri non elencati): pool bird; tipo `0x10`: pool exhaust
  (`0x430508`) con fade `0xff`; tipo `8`: pool proiettili (`0x460990`) con
  `(rand(255)−rand(255))·1/64` unità/tick (`0x4206d8`) per asse e `spent = owner`.

`FUN_004095c0(x, y, vx, vy, owner)` (esplosione nave, 100 forme `0x15`):
controlla il tetto del pool bird con **`0x6a4` = 1700** (non `0x5dc` = 1500),
quindi può portare il pool oltre 1500 fino a 1700 voci; ogni forma: id
`rand(7)` = 0–7, angolo `rand(0x7f)·0,049456` rad, velocità
`(rand(0xff) + 0x32)·π/180` unità/tick (0,87–4,45) più il 10 % della velocità
nave (`_DAT_004205a8`), owner parametro. Nel port il parametro owner è
`player_id` (1/2) invece dell'indice nave (0/1) del binario: differenza
innocua perché colori e getter confrontano con `player_id`. Fino al 18/12 il
port usava qui `MAX_BIRDS = 1500`: con la raffica della bomba 2 il pool era
già a 1500 polveri e il burst veniva perso (punto 3 di `NOTE.md`); dal 27/12
il tetto è `DEATH_BURST_CAP = 1700`.

Forme `0x15` (origine `(ftol(x), ftol(y))`, colore primario P e secondario S
del proprietario):

- 0–3: blocco 2×2 di P;
- 4: croce di P; 5: croce di S;
- 6: riga 0 = `P P S S S`, `(0,1)` = S, `(0,2)` = P;
- 7: blocco 4×4 di P — generato da `rand(7)` (1/8 per ogni forma del burst di
  morte e dello split) e anche dal ciclo di split come id del genitore.

**Pool acqua** (`DAT_0043cf78`, 5 float, cap 1500, `FUN_004060a0`): gocce di
spinta/splash disegnate come pixel bianco `0xE0`; quando lasciano l'acqua
generano due bird `0x12` (`FUN_00409820` con modo 0x12). Anche qui la
posizione resta float (`fstp [esi]`, `fstp [esi+0x4]`), `__ftol` solo per la
cella mappa.

## Port

- `ProjectileController`: i bullet normali sono un pixel bianco
  (`BULLET_COLOR`); frammentazione, homing e onda disegnano la croce 3×3 di
  `FUN_004046e0`. `special_arm_color()`/`special_core_color()` leggono il
  livello speciale corrente del proprietario: livello 2 → giallo/rosso, altri
  livelli → rosso/giallo, come il binario (il plus si ridisegna ogni frame).
- `ParticlePool` riproduce i tre pool originali:
  - `PARTICLE_RAMP` contiene le 32 entry della rampa `0xFF − (type >> 4)`;
  - il pool bird disegna `0x12` blu `#0000ff`, `0x14` con la rampa grigia
    `0xEF − (contatore >> 4)`, `0x15` con le forme 0–7 nei colori
    `player_primary`/`player_secondary` della nave proprietaria, e il default
    `0x10` come croce gialla/rossa;
  - `emit_death_burst()` crea 100 bird `0x15` con contatore `randi() & 7`
    (0–7) e proprietario = giocatore, con il proprio tetto 1700;
    `emit_hit_puffs()` crea bird `0x10` nel pool exhaust con il tiratore come
    proprietario (il segnale `hit_puffs_requested` porta ora `owner_id`) e
    passa da `_spot_search`; `_emit_dust`/`emit_dust_puffs` passano da
    `_spot_search`; `_spawn_shape_split` usa `(old_x, old_x)` come nel binario;
  - `_update_birds` ramo `BIRD_SHAPE`: codice > 0x7f → 50 polveri in
    `old_pos` (+ split per la forma 7), nave sullo stesso pixel → 150 polveri,
    danno 2000 tramite `apply_damage`, spinta 0.25, 5 gocce se `old_pos` è
    acqua; altrimenti sparkle 1 su 4 alla posizione `next`;
  - le gocce d'acqua sono bianche e i pop passano dal pool bird (`0x12`).
- `src/ui/views/bitmap_text.gd` (`BitmapText`, `Node2D`):
  - tabella `GLYPHS` con le 95 entry ASCII 32–126 e `BLOCK_GLYPH` per il resto;
  - `measure_text_width` / `measure_text_height` replicano l'avanzamento del
    blitter (larghezza*scale + spacing per carattere);
  - `get_atlas(primary, secondary)` costruisce (e mette in cache) una copia
    RGBA del foglio in cui i pixel `(48,48,255)` e `(52,52,255)` — le due
    entry del font nel PNG del port — diventano i due colori richiesti; i pixel
    trasparenti restano tali. Il disegno usa `draw_texture_rect_region` con
    filtro nearest, quindi i pixel restano nitidi.
- Colori della stella: nel PNG del port la riga 234–256 era stata esportata con
  una rampa sintetica grigio-blu. Poiché gli indici file 48–63 sono usati solo
  dalla stella, l'asset è stato riportato ai colori originali
  `frames640.bear[48..63]` (`#ffff00` → `#6d0000`), ricavando la corrispondenza
  dai conteggi per indice del file BEAR.
- `ArenaController._create_star_node()`: `Sprite2D` con `centered = false`,
  `region_rect = Rect2(frame*24, 234, 24, 24)`, posizione
  `(floor(stella.x)−12, floor(stella.y)−12)`; figlio `BitmapText` "GET ME!"
  a `(-6, -10)`, scala 1, spacing 1, colori `#eeb300`/`#00382f`.
  `star_label_timer` parte da `0x1f400`, perde
  `int(floor(delta*72*250))` per frame di fisica e non viene azzerato quando la
  stella respawna; la scritta è visibile solo con il bit `0x2000` attivo.
  `_update_get()` emette anche il puff della stella per frame:
  `EventBus.hit_puffs_requested.emit(Vector2(float(star_x), float(star_y)), 1, 0)`
  con `had_star`/`star_x`/`star_y` catturati dopo l'eventuale spawn e prima
  della raccolta, emesso dopo il pickup; regressione in `tools/test_match.gd`
  (un puff per tick, posizione intera, owner 0, presente nel frame di raccolta
  e di spawn).
- `ShipView`: figlio `BitmapText` "WeaponLabel" (stessi colori, scala 1,
  spacing 1). `ShipController._update_weapon_label()` lo imposta a
  `Player%d`/`Gun%d`/`Special%d` con gli offset ricavati dalla cella 24×24
  centrata: `(-15, -22)`, `(-9, -22)`, `(-17, -22)`. `player_label_timer`
  parte da `0x1f400`, perde `int(floor(delta*72*250))` per frame e viene
  azzerato quando si seleziona Gun/Special. Il flash del colpo ora modula solo
  lo `Sprite2D`, così l'etichetta mantiene i colori della tavolozza.
- `src/ship/views/ship_view.gd`: `set_player_colors(primary, secondary)` copia
  il foglio navi, sostituisce il bianco (`0xC1`) e il grigio `(170,180,190)`
  (`0xC2`) con i colori del giocatore e usa `ImageTexture`; la cache statica
  `get_player_texture()` restituisce la stessa texture per la stessa coppia.
  `ArenaController` assegna P1 `#00c0a0`/`#006050` e P2 `#ff0000`/`#802200`
  tramite `ShipController.player_primary`/`player_secondary`.
- Regressione: `tools/test_font.tscn` (tabella glifi, metriche, ricampionamento
  della tavolozza, cache), le nuove asserzioni in `tools/test_match.gd`
  (cella stella 24×24 riga 234, origine in alto a sinistra, colori della stella,
  etichetta bitmap e colori, lampeggio/visibilità di GET ME!) e in
  `tools/test_ship_collision.gd` (colori delle navi per i due giocatori,
  nessun `modulate`, cache delle texture, etichette Player/Gun/Special con
  posizioni e azzeramento del contatore introduttivo).
- Particelle: `tools/test_particles.gd` verifica la rampa exhaust a 32 entry,
  il burst di morte nel pool bird (100 forme `0x15`, contatore 0–7 con 8 forme,
  proprietario, tetto 1700), i pop blu `0x12`, il fade delle polveri `0x14`
  (`ftol(dt·−16)` = 19 per frame a 60 Hz) e i colori delle gocce/puffs;
  copre anche le forme `0x15` (150 polveri + 5 gocce + spinta 0,25 + danno
  2000×moltiplicatore su nave, 50 polveri + split a 4 forme per la forma 7 su
  terreno, sparkle 1 su 4 in aria), la ricerca dello spot (posizione + offset
  intero, solo `0x80` rifiutato, blocco 3×3 → nessun emit) e i tetti 1500/1700.
  `tools/test_weapons.gd` verifica l'inversione giallo/rosso del plus di tipo
  9 e che lo spray homing usi lo spot (nessun proiettile in blocco solido,
  posizione float in cella `0x84`). `tools/visual_particles.gd` salva
  `shot_particles_air.png`, `shot_death_burst.png` e gli altri screenshot di
  verifica.
- Il resto dei testi a schermo (valori dell'HUD, menu) usa ancora i `Label` di
  Godot: i valori numerici dell'HUD hanno un layout/colori propri e i menu sono
  in Fase 5; le etichette Shield/Fuel/Gun/Special/Lives/Score sono già cotte
  nell'immagine del bezel.
