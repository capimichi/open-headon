# Special armi (Special 1–4)

Fonti: `FUN_00401000` (ramo special, switch su `bed8`), `FUN_00405010` (update e
collisioni dei bird tipo 9), `FUN_00408f10` (emettitore particelle generico),
`FUN_00409360`/`FUN_004096f0`/`FUN_004095c0` (scoppio bomba, schegge, morte
nave), `FUN_00410b80` (piuma del boost).

La bomba a frammentazione (Special 1) ha una scheda dedicata:
[`frag-bomb.md`](frag-bomb.md).

## Sparo comune

- costo `0x3333` = **13107**, ricarica `be34 = 180.0` unità;
- posizione = nave + **15 px** (`0x420628`) lungo `q(angolo)`
  (`FUN_0040b330`, passo 5.625°, troncamento);
- velocità = velocità nave + N unità/tick lungo `q(angolo)`: 4.0 per 1 e 3,
  3.0 (`0x420610`) per 2, 4.0 per 4 (che però va sulla nave, non su un bird);
- record tipo **9** nel pool `0x453d38`, flag `bee4 = 1` finché il bird vive.

Il tipo 9 non dice *quale* special è: `FUN_00405010` legge lo special
**attualmente selezionato dall'owner** (`bed8`). Il port salva il `Kind` nel
proiettile.

## Special 2 (homing)

### Bersaglio (`0x4051ff`–`0x4053a4`)

Il contatore del bird parte da 0 e cresce di `ftol(dt * 10)` per frame: supera
511 dopo **52 tick** (`52/72 ≈ 0.72 s`) e da lì inizia a sterzare.

Il bersaglio è **la nave più vicina, senza filtro "avversario"**: anche quella
che ha sparato è candidata. Il loop:

1. distanza euclidea dal bird alla nave 0;
2. se `DAT_0043b42c == 2` (due navi) anche la nave 1, con confronto minore;
3. una nave con timer di respawn/block (`be3c`/`bf2c`) diverso da 0 vale
   **99999** (`0x42068c`), ma se è l'unica resta il bersaglio: in single player
   il missile punta sempre la nave 0, il giocatore, anche da esplosa.

La distanza usa la posizione del bird **prima** del movimento del frame.

### Movimento

Ogni asse della posizione viene **sovrascritto**: `x = old_x ± dt·1.3`,
`y = old_y ± dt·1.3` (`0x420688`), con il segno verso il bersaglio. La
velocità di sparo (3 unità/tick) viene quindi **buttata via**: il missile
striscia a 1.3 unità/tick per asse (93.6 px/s), 132 px/s in diagonale.

### Impatto (cella ≥ 0x80, muro o marcatore nave)

Il caso 2 dello switch di collisione (`0x4057fb`):

1. `DAT_0043be00--`; se arriva a zero ferma il tono di aggancio S2_2
   (`0x4687dc`, avviato al primo frame di homing con `0x411dd0`); il contatore
   è poi limitato a ≥ 0.
2. se il contatore del bird (`[esi+0x10]`) > **400** (`0x190`, cioè dal tick
   41, `41/72 ≈ 0.57 s`): `FUN_00408f10(x, y, 100, 8, owner)` + suono S2_3
   (`0x4687d8`). Il tipo **8** scrive nel **pool dei proiettili**
   (`0x460990`), quindi sono **100 proiettili veri** con velocità
   `(rand(255) − rand(255))/64` unità/tick per asse (fino a ±287 px/s) e **nessuna**
   velocità ereditata dal missile, owner dello sparo: fanno danno 1200 come
   qualsiasi proiettile. È questo il vero
   danno dello Special 2 — non c'è nessun colpo diretto.
3. sempre: suono S3_2 (`0x4687e4`) + `FUN_00408f10(x, y, 50, 0x10, owner)`.
   Il tipo **0x10** scrive nel pool di scarico (`0x430508`) con fade `0xff`,
   quindi sono pixel gialli singoli che spingono le navi con la regola
   `velocità/30` (vedi [thruster-flow](thruster-flow.md)).
4. il bird muore (`bee4 = 0`).

Quindi: nessun `apply_damage` diretto; una raffica di 100 proiettili lenti al
punto d'impatto, più una nuvola di 50 puff che spinge.

Con 100 proiettili da 1200 lo scudo del bersaglio (99999) sparisce nello stesso
frame — lo spostamento percepito all'impatto non è un colpo dell'ordigno ma la
nuvola di proiettili e puff che spinge mentre la nave muore.

### Disegno: il cerchio pulsante (`FUN_004046e0`)

I bird tipo 9 sono disegnati da `FUN_004046e0`, che legge lo special selezionato
dall'owner (`bed8`). Per `bed8 == 2` (homing), dopo la croce 3×3, se il
contatore del bird è **> 0x1ff** (la stessa soglia dell'aggancio) viene tracciato
un anello di pixel attorno al missile (`0x4048a5`–`0x404985`):

```
R      = ((contatore >> 3) & 0x1f) + 1          ; 1..32 px, giro completo ogni 256
passo  = int(6283 / (2π·R)) = int(1000 / R)     ; milliradianti, ~1 px d'arco
per a = 0; a < 6283; a += passo:
    pixel( x + int(R·sin(a·0.001) + 1),
           y + int(R·cos(a·0.001) + 1) ) = 0xdf + (R >> 1)
```

Il colore è la rampa grigia della tavolozza sprite: **0xdf..0xef** (223..239),
cioè dall'estremo bianco al grigio scuro `#373737`. Con il contatore che cresce
di 10 per tick il raggio avanza di ~1.25 px per frame: un anello che si allarga
e si scurisce, poi riparte da 1. La croce del missile per lo special 2 usa
`0xf0` (giallo) sulle braccia e `0xcb` (rosso) al centro; per gli altri livelli
i due colori si invertono.

Anche i proiettili sparati dalla raffica sono disegnati con gioco di posizione:
`FUN_00408f10` sceglie **un** offset intero `(±1, ±1)` (diagonale: `rand(2)`
vale −1 o +1, mai 0) condiviso da tutta la raffica, e lo somma alla posizione
float del missile; lo cerca sulla cella esatta e, se è `0x80`, ritenta al
massimo 14 volte (15 controlli in tutto). Se tutti falliscono la raffica **non
viene emessa** (`return` a `0x409270`), quindi niente proiettili. Vedi
[`damage.md`](damage.md#ricerca-dello-spot-di-fun_00408f10).

## Special 3 (onda)

Sparo come lo Special 1 (4 unità/tick, contatore 0xff). Il bird perde
`ftol(dt * -6)` per tick: allo scadere del timer
(`0x4051d1`, bird counter < 0) chiama

```c
FUN_004096f0(fVar1, fVar2, pfVar14[2] * _DAT_0042069c, pfVar14[3] * _DAT_0042069c);
pfVar14[5] = 0.0;      /* il bird muore */
```

cioè con **un quarto** della velocità del bird (`0x42069c` = 0.25) come
velocità base delle particelle.

### Scoppio (`FUN_004096f0(x, y, base_vx, base_vy)`)

1. se la cella sotto il bird è `0x80` (solido pieno) **ritorna subito**: niente
   suono, niente particelle;
2. altrimenti suono S3_2 (`0x4687e4`) e **`0x15e` = 350 puff** nel pool di
   scarico `0x430508`: posizione = punto dello scoppio, tipo `0xff`, angolo
   `rand(0x7ff) * 0.17857143` rad, velocità
   `(rand(0x1ff) + 3072) * 0.1 * π/180` unità/tick (386–450 px/s) **più la
   velocità base** passata dal chiamante; field5 = field6 = `0`, quindi i puff
   non sono "spesi" e spingono le navi con la regola `velocità/30`
   ([thruster-flow](thruster-flow.md)). Il pool è lo stesso dello scarico, con
   lo stesso tetto di `0x5dc` = 1500 record.

### Collisione (`FUN_00405010`, caso 3)

Su **qualsiasi cella ≥ 0x80** — muro o marcatore nave `0xf0`/`0xf1` — il bird
chiama `FUN_004096f0(x, y, 0, 0)` (velocità base **zero**) e muore. Anche la
cella acqua `1` fa la solita goccia (`FUN_00409820(..., 1, 0x13)`).

**Non c'è nessun raggio di danno e nessuna scheggia-proiettile**: lo shockwave
non tocca lo scudo di nessuno. Tutto l'effetto su una nave viene dai 350 puff,
che spingendosi sopra la sagoma la spostano con `velocità/30` per puff; se il
bird scoppia dentro il proprio hull (spawn a 15 px) la nave che ha sparato si
prende la spinta dei puff come l'avversario — nessun filtro owner.

## Special 4 (boost)

`FUN_00401000` casi 4: `bee4` messo a 1 e subito a 0 (non è un bird),
`vel_nave += 4.0` unità/tick lungo `q(angolo)`, poi `FUN_00410b80(100, 100.0,
angolo, owner)`:

- 100 puff tipo `0xff` a **6..31 px dietro** (`−6 − rand(0x1a)`) lungo l'angolo;
- velocità = `be24 + 5.0` unità/tick (`0x420770`) lungo
  `angolo + 180° + (rand−rand)·0.06666667°` (`0x420774`);
- **field5 = field6 = 0** (verificato in asm): i puff non sono "spesi" e
  spingono la nave con `velocità/30` quando la toccano. Se l'avversario è
  dentro la piuma, si becca la spinta.

**Attenzione all'origine della velocità**: `FUN_00410b80` legge `be24`/`be28`,
la velocità lasciata dal passaggio fisico **precedente**. I +4 unità/tick del
boost finiscono in `be10`/`be14` e **non** entrano nella piuma. Da fermo la
piuma esce quindi a esattamente **5 unità/tick = 360 px/s**; con la nave in
moto a `v` la piuma vale `v + 5` all'indietro.

Era questo il vero motivo per cui il propulsore "spingeva via" molto di più
nell'originale: il port passava a `emit_boost` la velocità **dopo** il +4,
quindi da fermo la piuma usciva a `4 − 5 = −1` unità/tick (72 px/s, quasi
ferma rispetto alla nave) invece di 5, e ogni puff toccato valeva 1/5 della
spinta. Correggere l'argomento riporta la spinta massima a 100 puff × 5/30 =
16.7 unità/tick (1200 px/s) contro i ~240 px/s di prima (non tutti i puff
colpiscono: misurato ~680 px/s con l'avversario a 24 px dalla bocca).

## Port

- `ProjectileController.Kind.HOMING`: `HOMING_DELAY = 0.72`;
  `HOMING_SPEED = 1.3 × 72 px/s` per asse; `_nearest_ship()` include lo
  sparatore e dà 99999 alle navi morte; `_impact_homing()` = 100 proiettili
  (+ S2_3) se `age ≥ 41/72`, 50 puff (+ S3_2), nessun danno diretto.
  Il tono S2_2 parte una volta al primo frame di homing (il binario lo tiene in
  loop e lo ferma all'impatto; il port non ha handle in loop).
- Anello pulsante: `homing_counter()` = `age × 720` (10 per tick a 72 Hz),
  `homing_ring_radius()` = `((counter >> 3) & 31) + 1`,
  `homing_ring_active()` solo con `counter > 0x1ff` (cioè dallo stesso frame in
  cui parte lo steering), disegno in `_draw_homing_ring()` con
  `ParticlePool.grey_entry(0xdf + (radius >> 1))` (la tavolozza grigia
  239..224; 223 è fuori rampa e viene limitato al bianco). Regressione in
  `test_weapons` (raggio 1, 21 al contatore 160, wrap al contatore 256, attivo
  dopo il lock).
- Special 4: `_try_fire_special` cattura la velocità **prima** del +4 e la passa
  a `emit_boost`. Regressione in `test_weapons` (puff a 360 px/s da fermo).
- `ParticlePool.emit_hit_puffs`: ora scrive nel pool di scarico (fade 0xff,
  jitter ±1/64 unità/tick), non più nel pool dei bird; passa dalla ricerca
  dello spot `ParticlePool._spot_search` come `FUN_00408f10`.
- `_spawn_homing_bullets()` risolve lo spot una volta con
  `ParticlePool.spot_search` (se fallisce i 100 proiettili non nascono) e dà a
  ciascuno solo il jitter `(rand(255) − rand(255))/64` unità/tick per asse,
  senza velocità del missile né offset casuali per proiettile.
- `ProjectileController.Kind.SHOCKWAVE`: nessun danno radiale.
  `_burst_shockwave(base_velocity)` = controllo cella `0x80` (ritorno muto) +
  S3_2 + 350 puff (`SHOCKWAVE_PUFFS`, velocità 386–450 px/s) con
  `base_velocity`; il timer passa `velocity * SHOCKWAVE_INHERITED_VELOCITY`
  (0.25), la collisione su cella ≥ 0x80 o su marcatore nave passa `Vector2.ZERO`.
  `shrapnel_requested`/`emit_shrapnel` accettano ora la velocità base
  (lo scoppio del materiale reattivo passa zero).
- Regressione: `tools/test_weapons.gd`, sezione SPECIAL 3 (350 puff, nessun
  proiettile liberato, scudo intatto, media delle velocità = 25 % della
  velocità del bird, scoppio sul marcatore nave senza danno, cella solida =
  nessun puff).
- Regressione: `tools/test_weapons.gd`, sezione SPECIAL 2 (bersaglio = la nave
  più vicina anche se è lo sparatore, nessuna deriva sull'asse, velocità di
  homing, cambio bersaglio, 100 proiettili, 50 puff, zero danno diretto).
