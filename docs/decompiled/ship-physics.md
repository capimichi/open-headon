# Fisica della nave (primo passaggio di `FUN_0040b820`)

Fonti: `FUN_0040b820` (`0x40b820`–`0x40c1ff`), `FUN_00401000` (input e spinta),
`FUN_0040b330` (quantizzazione dell'angolo), `FUN_0040c4c0` (modulo della
velocità), `FUN_00408f10` (particelle). Verificato riga per riga su
`exe-objdump.asm` il 2026-12-25.

Il primo passaggio lavora solo sulle navi con timer di respawn `be3c <= 0`
(vive). Per ognuna:

## 1. Spostamento e attrito (`0x40b861`–`0x40b8bd`)

```
be08 = be1c + dt * be10                  ; bersaglio x
be0c = be20 + dt * be14                  ; bersaglio y
be10 = be10 * (1 - 0.01*dt)              ; attrito aria, 0x42208c
be14 = be14 * (1 - 0.01*dt) + 0.008*dt   ; gravità, 0x422088
```

`dt = 72/fps` (`0x422084`): **1.2** a 60 Hz. Le velocità sono in unità/tick
(1 unità = 72 px/s), le posizioni in pixel.

La collisione viene cercata sulla posizione **bersaglio**: si scandisce la
maschera 24×24 del frame corrente (angolo in alto a sinistra
`(int(x) − 12, int(y) − 12)`) e per ogni pixel opaco si legge la cella; l'ultima
cella `> 0x7f` incontrata (scansione riga per riga) decide codice e offset. Gli
offset relativi al centro finiscono in `be40`/`be44` (`local - 12`).

`bee6` (agganciato) = 1 se la cella `(int(x) + 12, int(y) + 8)` è `0x81`,
`0x82` o `0x83` **e** `|be2c − 180| < 5°` (`0x420750`).

## 2. Ricarica da piattaforma (`0x40ba26`–`0x40bb76`)

Se `|be2c − 180| < 5°` e `|be14| < 0.05` (`0x420748`, cioè la nave è
verticalmente quasi ferma dopo l'attrito) e la cella sotto è una piattaforma:

- cella `0x81`/`0x82`: mitragliatrice e speciale `+= ftol(200·dt)` (240/frame,
  14400/s), tetto `0xffff`;
- `bee6` (quindi anche `0x83`): scudo e carburante `+= ftol(200·dt)`; inoltre
  `be28 = 0` e `be10 = −(attrito·be10)`.

La ricarica non richiede l'urto: basta essere verticali sopra una piattaforma e
fermi in verticale. Il port la riproduce con lo stato `is_docked`.

## 3. Risposta alla collisione (`0x40bb76`–`0x40be2b`)

Ripristina la posizione salvata e nega la velocità **del passaggio
precedente** (`be24`/`be28`), non quella di questo frame:

```
be08 = be1c; be0c = be20
be10 = -0.5 * be24            ; 0x42073c
be14 = -0.5 * be28
se be18 != be2c:              ; la nave ha ruotato in questo frame
    spingi di ±1 px (0x420648) sul lato dell'ultimo pixel che ha toccato
be18 = be2c
```

**Le celle piattaforma (`0x81`–`0x83`) hanno un ramo proprio:**

```
assistenza angolo: 180<ang<225 -> ang-10; 135<ang<180 -> ang+10
                   225<ang<290 -> ang+10;  75<ang<135 -> ang-10
                   |ang-180| < 10 -> ang = 180      (0x420728)
se |be24| < 0.5 -> be24 = 0                 ; 0x420640
se |be28| < 0.5 -> be28 = 0
be10 = +0.5 * be24                          ; nessun rimbalzo sull'asse x
```

L'asse y resta quindi `−0.5·be28`: la nave si ferma contro la superficie
invece di rimbalzarne via, e l'angolo viene raddrizzato a 10° per frame fino
all'aggancio.

## 4. Effetti dell'urto (`0x40be3b`–`0x40bf0e`)

```
muro   : suona shipHit2 (0x4687fc) sempre
piattaforma: se |v| = sqrt(be24²+be28²) > 0.15 (0x420720) suona shipHitPLatform (0x468800)
se max(|be24|, |be28|) > 0.5 (0x420640):
    25 puff tipo 0x14 (FUN_00408f10) nel pixel d'impatto
    muro: + shipHit1 (0x4687f8); piattaforma: + shipHitPLatform (di nuovo)
```

Il punto d'impatto è `(ftol(be1c) + be40, ftol(be20) + be44)`, cioè la
posizione vecchia più l'offset del pixel che ha toccato. `FUN_00408f10` prova
la cella esatta e, se è `0x80`, ritenta al massimo 14 volte con un offset
diagonale `(±1, ±1)` (mai 0; 15 controlli in tutto); la posizione emessa è la
posizione originale più l'offset intero, non l'angolo della cella. Se tutti i
controlli falliscono non emette nulla. Ogni puff riceve
`(rand(255) − rand(255))/64` unità/tick per asse. Vedi
[`damage.md`](damage.md#ricerca-dello-spot-di-fun_00408f10).

## 5. Danno (`0x40bf0f`–`0x40bfb4`)

```
unità  = ftol(max(|be24|, |be28|))
danno  = ftol(moltiplicatore * -12000) * unità
se codice > 0x7f e bee6 == 0: danno += ftol(moltiplicatore * -4096)
```

Dettagli in [`damage.md`](damage.md).

## 6. Acqua (`0x40bfc0`–`0x40c1c0`)

Solo se **non** c'è stata collisione. La cella campionata è acqua (`0x01`) o
`'A'`:

```
se be38 < 127 - 3*dt (0x420708, 0x420610): suona inToWater
be10 *= 1 - 0.05*dt          ; 0x4206ec, si somma all'attrito aria
be14 *= 1 - 0.05*dt
be38 = 127 + dt
rand(15)                     ; scartato
```

Quindi in acqua l'attrito è `0.99 · 0.95` per frame (0.9306 a 60 Hz), non solo
il termine acqua. La cella non è acqua:

```
se be38 == 127.0 esatto: suona outOfWater
se 0 < be38 e rand(127) < be38:
    bird tipo 0x12 in (x,y) ± rand(7) px, vx = 0, vy = -rand(31)*0.01 unità/tick
```

`be38` perde `dt` in fondo a ogni frame: dopo essere uscita dall'acqua la nave
lascia una scia di bollicine per 127/72 ≈ 1.76 s, con probabilità decrescente.

## 7. Chiusura del frame (`0x40c1c6`–`0x40c240`)

```
be1c/be20 = bersaglio;  be2c = be18;  be24/be28 = be10/be14
be30 -= dt; be34 -= dt; be38 -= dt
```

`be24`/`be28` sono quindi la velocità che il passaggio fisico successivo
userà per muoversi: è quella che leggono la piuma del boost (Special 4), i puff
del propulsore e il rimbalzo.

## Port

| Originale | Port |
| --- | --- |
| `be10 = be24 + spinta`, poi attrito/gravità | `ShipPhysicsService.build_move_velocity` / `apply_post_move_forces` |
| rimbalzo `-0.5` | `bounce_velocity` |
| ramo piattaforma (`+0.5·vx`, azzera < 0.5) | `platform_bounce_velocity` |
| suoni e polvere d'impatto | `ShipController._on_impact` / `_emit_impact_dust` |
| timer `be38` e scia di bollicine | `ShipController.water_timer` / `ParticlePool.emit_water_trail` |

Regressioni: `tools/test_physics.gd` (attrito acqua sovrapposto, rimbalzo
piattaforma, carburante) e `tools/test_arena.gd` (impatto, aggancio, acqua).
