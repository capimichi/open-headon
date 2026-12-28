# Flusso del propulsore (spinta sui veicoli)

Fonti: `FUN_00401000` (emissione puff), `FUN_0040b820` (marcatori nave),
`FUN_00406400` (update del pool di scarico), ordine nel frame in `FUN_00401000`.

## Pool e ordine nel frame

Lo scarico vive nel pool a 7 float per voce (`x, y, vx, vy, tipo, flag, vivo`),
max 1500 voci, riempito dall'emissione del thrust in `FUN_00401000`:

- posizione: 6 + rand(4) px dietro l'asse nave;
- velocità: `vel_nave + 3 unità/tick` lungo l'asse opposto alla nave
  (più spread `(rand(255)-rand(255)) * 0.04` gradi). `vel_nave` è `be24`, la
  velocità lasciata dal passaggio fisico precedente: l'accelerazione di questo
  frame (`be10 += ...0.04`) non entra nei puff;
- tipo: `0xc0 + rand(63)` (usato anche come fade);
- quantità: 1 puff, più `+2` se `roll < 64`, `+2` se `roll < 128`, `+3` se
  `roll < 192` (stesso `rand(255)` per tutti e tre: 8 / 6 / 4 / 1 puff, media
  4.5). Le soglie sono moltiplicate per la forza del thrust (`param_1`, 1.0 con
  la tastiera): fuori controllo `param_1 = input + 2.5` (`0x4205f8`), quindi le
  soglie diventano 224/448/672 e il motore puffa di continuo anche senza
  tasti. Il carburante scende di `ftol(dt * 20 * param_1)` per frame
  (`0x4205e8` = 20.0: 24 unità/frame a motore pieno, 84 fuori controllo), e
  l'emissione si ferma solo con `param_1 == 0` o carburante a zero.

Fuori controllo (`|be48| > 1.0`, `0x401577`) l'angolo di lavoro viene prima
ruotato di `be48 * 0.5 * dt` e poi quantizzato: i puff seguono la nave che
gira, e la spinta va in `q(angolo + be48)`.

La piuma del boost (Special 4) usa invece `FUN_00410b80`: **100** puff a
6..31 px dietro, velocità `be24 + 5` unità/tick, stesso meccanismo di spinta.

Ordine del frame (da `FUN_00401000`):

1. update navi (incl. emissione puff);
2. `FUN_0040b820`: ogni nave viva timbra la propria maschera nella mappa come
   marcatore `0xf0`/`0xf1`;
3. `FUN_00405010`: proiettili (leggono gli stessi marcatori);
4. `FUN_00406400`: update puff **con i marcatori ancora in mappa**;
5. `FUN_0040b410`: ripristina la mappa.

Poiché i marcatori non esistono al momento dell'emissione (la mappa è già
ripristinata), un puff può nascere dentro la sagoma della nave opposta e
spingerla nello stesso frame.

## Posizione dei puff

`FUN_00406400` aggiorna `x += dt·vx`, `y += dt·vy` tenendo la posizione in
**float** (`fstp [esi-0x10]`/`[esi-0xc]`); `__ftol` entra solo nel test bordi
e nella lettura della cella mappa. Il port fa lo stesso: `_update_exhaust` e
`_update_bubbles` salvano `next` float e usano `int(next.x/y)` solo per
`code_at`/`ship_at_cell`. Truncare la posizione salvata congela le velocità
laterali sotto 1 px/frame e spezza la scia in colonne verticali (bug della
fiamma "storta", corretto il 27/12/2026).

## Spinta (ramo `codice >= 0xf0`)

In `FUN_00406400`, dopo lo spostamento, la cella intera sotto il puff viene
letta dalla mappa. Se il codice è `>= 0xf0` (marcatore nave):

```
i = (codice - 0xf0) * 3            // 0 = nave 1, 3 = nave 2
nave.vel_x (0x43be24) += puff.vx * 0x4206b8
nave.vel_y (0x43be28) += puff.vy * 0x4206b8
puff.vivo = -1                     // consumato in un colpo
```

`0x4206b8 = 0.03333334` (float) = **1/30**. La cella deve essere libera dagli
altri rami (acqua, piattaforme, solidi): i marcatori sono timbrati solo su celle
vuote.

Flag `piVar10[1]` (7° float, indice 5): vale 0 alla nascita e viene portato a
`0xff` quando il puff rimbalza su una piattaforma (`0x81–0x83`). Un puff
"speso" viene comunque consumato dal contatto con la nave ma **non** la
spinge. I solidi (`0x80/0x84`) non impostano il flag.

## Esempio di `NOTE.md`

Nave A va a sinistra: lo scarico esce a destra a `vel_A + 3` unità/tick.
La nave B che passa dietro entra nel flusso: la sua velocità riceve
`(vel_A + 3)/30` unità/tick per ogni puff → viene spinta a destra.

## Port

- `ParticlePool._update_exhaust`: ramo dopo i controlli di terreno, solo su
  celle libere, con `ship_at_cell()` (box 24×24 + maschera opaca del frame
  corrente) e `velocity / EXHAUST_SHIP_PUSH_DIVISOR` (30).
- `ParticlePool.emit_thrust(pos, vel, angolo, amount)`: le soglie 64/128/192
  vengono moltiplicate per `amount`, che `ShipController` porta a 3.5 mentre
  `|out_of_control| > 1.0` (spinta autonoma, vedi
  [`ship-physics.md`](ship-physics.md)).
- `_exhaust_spent` replica il flag `piVar10[1]`; impostato nel ramo piattaforma.
- `ArenaController` imposta `particle_pool.process_priority = 10` perché il
  pool processa dopo le navi, come nel frame originale: la spinta entra nella
  velocità usata dal frame successivo.
- Regressione: `tools/test_particles.gd` (sezione THRUSTER PUSH: spinta +y,
  puff consumati, puff speso su piattaforma inerte, fattore 1/30).
