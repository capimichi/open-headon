# Respawn e aggancio alle piattaforme

Fonti: `FUN_00401000` (timer di respawn), `FUN_004105c0`/`FUN_00410870`
(scelta del punto di respawn), `FUN_00411640` (elenco piattaforme),
`FUN_0040b820` (flag agganciato e ricarica).

## Timer di respawn

Alla morte il campo `0x43be3c` viene impostato a `0x43340000` = **180.0** unità
dt (insieme ad angolo `0x43be2c` e `0x43be18` a 180°, velocità a zero e
scudi/munizioni a `0xffff`). Ogni frame il timer scende di `dt` (1.2): a 60 Hz
sono **150 frame = 2.5 s**. Finché `0x43be3c > 0` la nave non viene aggiornata
né disegnata (i prompt compaiono solo con timer ≤ 0).

Port: `ShipController.RESPAWN_TIME_SECONDS = 180 / 72 = 2.5`.

## Punto di respawn

`FUN_00411640` raccoglie le piattaforme scansionando la mappa per righe: per
ogni run di codice `0x7f` (piattaforma) registra il centro `(x_inizio + x_fine)/2`
e `riga - 8.0` (`0x420780 = 8.0`), scartando quelle a meno di 64 px da una già
trovata (`0x4205c4 = 64.0`), fino a 7 voci.

`FUN_004105c0` sceglie:

- con 2+ piattaforme: fino a 200 tentativi su una piattaforma casuale diversa
  dall'ultima usata (`0x422034`), scartando quelle a meno di una distanza che
  scende da 250 a 1; poi la nave appare al centro a `riga - 8`;
- con 0/1 piattaforme: 150 tentativi di area libera 48×48 (`FUN_00410870`),
  con posizione `x+25, y+25` (in volo, non agganciata).

Nota di fedeltà: il port preferisce sempre una piattaforma reale (richiesta
esplicita dell'utente) e usa l'area libera solo come ripiego. Il centro
piattaforma e l'offset di 8 px coincidono con l'originale.

## Aggancio e ricarica (`FUN_0040b820`)

- Flag agganciato `0x43bee6`: si attiva se la cella a
  `(int(x)+12, int(y)+8)` è un codice piattaforma `0x81–0x83` **e**
  `|angolo − 180| < 5.0` (`0x420750`, double).
- Ricarica (scudo + carburante, più munizioni solo su `0x82/0x83`) solo con
  `|angolo − 180| < 5.0` **e** `|vy| < 0.05` px/frame (3 px/s,
  `0x420748`, double); in quel caso `vy = 0` e `vx` viene compensata
  (`be10 = −vx`).
- Su ogni frame di collisione la nave paga il termine di velocità
  (`int(12000 × moltiplicatore) × int(max(|vx|,|vy|) in unità dt)`, in
  `0x40bf0f`); il **fisso 4096** si aggiunge solo se il codice è `>= 0x80` e
  il flag agganciato è **spento** (`0x40bf4f`). Quindi:
  - appoggiarsi a una piattaforma inclinata o fuori cella di controllo costa
    velocità + 4096 e non ricarica;
  - un atterraggio pulito (flag acceso) costa **solo la velocità**: a 3
    unità/tick sono 36000, a velocità < 1 unità è gratis.
  Vedi [`damage.md`](damage.md).

Port: `_dock_on_platform`/`_check_platform_docking` gestiscono l'aggancio
pulito; `_sim_step` passa dal ramo di aggancio chiamando comunque
`_on_impact(..., docked = true)`, che salta il solo fisso 4096. Tolleranza
angolare portata a 5.0°. Regressioni: `tools/test_respawn.gd` (timer e
piattaforma), `tools/test_arena.gd` (contatto inclinato e atterraggio pulito
da 3 unità/tick → scudo 60000 − 36000).

## Spawn iniziale e respawn: entrambi a `riga − 8`

`FUN_00411640` costruisce la tabella delle piattaforme con coordinate già
pronte per lo spawn:

```c
(&DAT_0043cee0)[i * 2] = (float)(start + end) * 0.5;      /* centro della run */
(&DAT_0043cee4)[i * 2] = (float)row - _DAT_00420780;       /* riga - 8.0 */
```

Lo stesso `FUN_004105c0` che sceglie il punto di respawn viene chiamato **anche
all'inizio della partita** (a `0x40e807`, subito dopo il caricamento della
mappa e prima di `FUN_004081e0`): per ogni nave prende una piattaforma dalla
tabella (`FUN_0040b580`, indice casuale evitando l'ultima usata) e scrive
`x`, `y` in `0x43be1c`/`0x43be20`. Quindi spawn iniziale e respawn coincidono:
**`y = riga superiore − 8`**, `x` = centro della run.

Il controllo di aggancio usa la cella `(int(x), int(y) + 8)`: con la nave a
`riga − 8` cade nella riga superiore della piattaforma. Il mask 24×24 centrato
sulla nave affonda quindi di 4 px nella piattaforma, ed è corretto: l'originale
non fa alcun controllo di collisione in `FUN_004105c0` (solo il ramo senza
piattaforme usa `FUN_00410870` per un'area libera).

Con il flag `is_docked` inizializzato a vero, `_check_platform_docking()` viene
eseguito solo dopo il decollo; la ricarica usa il codice piattaforma
memorizzato all'avvio. Non esiste alcuna costante di **10 px** nel binario.

Port: `LevelMetadataService.SPAWN_OFFSET = 8`, gli spawn curati in
`LEVELS` (`x` scelto a mano, `y = piattaforma.y − 8`) sono validati contro la
mappa logica; il validatore richiede libere solo le righe **sopra** la
piattaforma. Il fallback per mappe generate da seme (`_generated_spawns`) usa
lo stesso −8.

