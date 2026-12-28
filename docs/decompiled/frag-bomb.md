# Bomba a frammentazione (Special 1)

Fonti: `FUN_00401000` (sparo dello special), `FUN_0040b330` (quantizzazione
angolo), `FUN_00405010` (update dei "bird" a 7 float), `FUN_00409360` (scoppio),
`FUN_00406400` (pool di scarico, spinta navi).

## Record e tipo

Gli special vivono nel pool a 7 float che parte da `DAT_00453d38`:

| idx | campo | note |
|-----|-------|------|
| 0,1 | `x, y` | posizione px |
| 2,3 | `vx, vy` | unità/tick |
| 4 | contatore | parte da `0xff` (bomba 1 e 3) o `0` (homing) |
| 5 | tipo | **9** = special |
| 6 | owner | indice nave 0–3 |

Il tipo 9 non distingue *quale* special è: in `FUN_00405010` il comportamento
dipende dallo **special selezionato dall'owner** (`DAT_0043bed8[owner*0x3c]`),
quindi cambiare special dopo lo sparo cambia anche un bird già in volo. Il port
usa il `Kind` salvato nel proiettile, più leggibile; la differenza è un caso
limite (nella pratica lo special non si cambia in volo).

## Sparo (`FUN_00401000`, casi 1 e 3)

- costo `0x3333` = **13107**; ricarica `0x43340000` = **180 unità**;
  flag `bee4[owner] = 1` finché il bird è vivo;
- posizione = nave + **15 px** (`0x420628`) lungo l'angolo nave;
- velocità = velocità nave + **4 unità/tick** (`0x4205b8`) lungo lo stesso
  angolo (lo special 2, homing, usa 3 unità/tick, `0x420610`);
- contatore index4 = `0xff` per bomba (1) e onda (3), `0` per homing (2).

`FUN_0040b330` quantizza l'angolo in passi di `0x4206fc` = **5.625°** con
**troncamento** (`ftol`) prima di calcolare seno e coseno; il port fa lo stesso
(`ShipState.quantize_degrees`, vedi [`guns.md`](guns.md)).

## Timer (`FUN_00405010`)

Con `dt = 72/fps` (`0x422084`; al riferimento 72 Hz vale 1.0):

- casi 1 e 3: `contatore += ftol(dt * -6.0)` (`0x4206a0`). A 72 Hz sono
  **−6 per tick**; partendo da 255 si scende sotto zero al **43° tick**
  (`255 - 6*43 = -3`): **43/72 = 0.597 s**, 172 px a 4 unità/tick. A frame
  rate più bassi l'`ftol` arrotonda diversamente (a 60 fps sarebbe −7/frame):
  il port usa la durata in secondi del riferimento 72 Hz, come per respawn e
  homing.
- caso 2 (homing): `contatore += ftol(dt * 10.0)`; oltre 511 inizia a sterzare
  di 1.3 unità/tick per asse (`0x420688`), cioè 52 tick ≈ 0.72 s.

Allo scadere del timer parte `FUN_00409360(x, y, vx*0.25, vy*0.25, owner)`:
la velocità del bird viene passata a **1/4** (`0x42069c` = 0.25) e diventa la
velocità base di tutti i detriti (il port: `FRAG_INHERITED_VELOCITY`).

## Scoppio (`FUN_00409360`)

Se la cella della bomba è solida (`mappa == -0x80`, cioè `0x80`), la funzione
**ritorna senza generare nulla**: il bird muore e basta. Altrimenti:

1. `FUN_00411d80`: suono di scoppio;
2. **250 puff** nel pool a 7 float: angolo `rand(2047) * 0.17857` rad, velocità
   `rand(2047) * 0.05°` convertita in unità/tick (fino a 1.786), direzione
   `sin/cos`, tipo `rand(511)` (fade), owner; è la nube che si vede;
3. **150 shard** nel pool dei proiettili normali (5 float): angolo
   `rand(2047) * 0.17857`, velocità `(rand(255) + 2048) * 0.02°` = 0.72–0.80
   unità/tick (**51–58 px/s**), owner;
4. **100 shard ad anello**: angolo `i * 0.06281407` rad (`i` = 0..99, passo
   3.6°), velocità **π unità/tick = 226 px/s**.

I 250 puff finiscono nello stesso pool dello scarico: `FUN_00406400` li muove
e, se atterrano su un marcatore nave (`0xf0`/`0xf1`), spingono la nave di
`vel/30` (vedi [thruster-flow](thruster-flow.md)). Le 250 shard invece sono
proiettili normali veri: in `FUN_00405ab0` tolgono `1200 * moltiplicatore`
allo scudo della nave colpita e muoiono sui solidi. **I detriti fanno danno
davvero**, anche se lo scoppio in sé non ha un raggio di danno.

## Impatto diretto su una nave (prima del timer)

Dopo il movimento, `FUN_00405010` legge la cella sotto il bird:

- cella acqua `1` → una goccia (`FUN_00409820(..., 1, 0x13)`);
- codice `>= 0x80` (solido o marcatore): suono **S3_2** (`DAT_004687e4`,
  quello che nel gioco è chiamato `snd_S3_2`) e **50 puff tipo `0x10`**
  (`FUN_00408f10`): posizione bird con ricerca dello spot (cella esatta, poi
  fino a 14 ritentativi su un vicino diagonale se è `0x80`; posizione emessa =
  bird + offset intero; se tutti falliscono nessun puff), velocità per asse
  `(rand(255) - rand(255)) * 1/64` unità/tick (`0x4206d8`), tipo `0xff`;
  - **speciale 1 su marcatore nave**: oltre ai 50 puff,
    `scudo = -5000 - int(shield * -0.85)` = `int(0.85 * scudo) - 5000`
    (`0x420674` = −0.85, offset −5000) e `vel += bird.vel * 2/3`
    (`0x420670`); il bird si consuma **senza scoppiare**;
  - speciale 2 e 3: si consumano con i loro effetti (puff/suono), senza il
    calcolo di scudo dello speciale 1.

I 50 puff finiscono nel pool dello scarico: se nascono dentro la sagoma della
nave la spingono anche loro con la regola del propulsore (nella bilancia
originale succede, perché lo spawn è sulla maschera). Il port replica questo.

## Port

- `ProjectileController.Kind.FRAGMENT`:
  - `FRAGMENT_DELAY = 43.0/72.0` = 0.597 s; `lifetime = delay + 1 s` solo come
    guardia;
  - `_detonate_frag()`: se la cella è solida genera solo l'effetto e ritorna;
    altrimenti emette `frag_burst_requested` con `velocity * 0.25` e crea le
    shard;
  - `_impact_frag(ship)`: suono `S3_2` + 50 puff (`hit_puffs_requested`) e, se
    c'è una nave, `ShipController.apply_fragment_impact` (scudo
    `floor(0.85*scudo) - 5000`, velocità `+2/3`); niente scoppio. Chiamato sia
    su una maschera nave sia su una cella solida;
  - `_spawn_frag_shards()`: 150 shard casuali (51–58 px/s) + 100 ad anello
    (226 px/s), `Kind.NORMAL`, danno 1200 (moltiplicato dalla nave al colpo).
- `ParticlePool.emit_frag_burst()`: i 250 puff, stesso pool dello scarico, con
  base velocity del bird × 0.25 → possono spingere le navi col meccanismo del
  propulsore.
- `ParticlePool.emit_hit_puffs()`: i 50 puff d'impatto (tipo `0xff`, spread
  ±1/64 unità/tick per asse).
- Regressione: `tools/test_weapons.gd`, sezione SPECIAL 1 (volo > 80 px, ancora
  in volo dopo 0.5 s, 250 shard, ≥200 puff, danno ai detriti) e SPECIAL 1 /
  direct hit (bird consumato, nessuna shard, scudo 60000 → 46000, spinta 2/3).
  La sezione BULLET LIFE AND SELF HITS verifica che il bird colpisca anche il
  proprietario e che i proiettili non abbiano scadenza (vedi
  [`bullet-life.md`](bullet-life.md)).
