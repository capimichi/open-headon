# Cambio armi da agganciati

Fonte: `FUN_00401000`, ramo per nave (`0x40170e`–`0x4026b8`), più i lettori di
tastiera `FUN_0040d290` (sinistra), `FUN_0040d3a0` (destra), `FUN_0040d5c0`
(gun), `FUN_0040d6b0` (special) e `FUN_004085f0` (nessun tasto premuto).

## Meccanica

Campi per nave: modalità `0x43bed0` (0 = normale, 1 = scelta gun, 2 = scelta
special), gun scelto `0x43bed4`, special scelto `0x43bed8`, cooldown `0x43be30`,
flag agganciato `0x43bee6`.

- **Da agganciati**, il tasto **Special** incrementa la modalità:
  `0 → 1 → 2 → 0` (oltre 2 torna a 0). Suona `changeWeapon` (id `0x50`) e imposta
  il cooldown a `0x41c00000` = **24.0** unità dt. Serve la modalità attiva per
  cambiare la variante.
- **Sinistra/Destra** in modalità 1 o 2 cambiano la variante con clamp 1..4:
  **Destra +1**, **Sinistra −1** (nessun wrap) e cooldown `0x41800000` = **16.0**.
  Il cambio variante non suona nulla.
- Se `FUN_004085f0()` restituisce 0 (nessun tasto premuto) e la modalità non è
  zero, il cooldown `be30` viene azzerato: il tap successivo è immediato.
- **Gun** non cambia modalità: fuori dall'aggancio spara l'arma scelta, da
  agganciati il ramo di tiro non è raggiunto dal port (nel binario non c'è un
  controllo esplicito di `bee6`, ma la nave agganciata è ferma e la funzione di
  aggiornamento la salta).
- Al decollo, se `bee6 == 0`, la modalità torna a 0 (`0x4026a7`).
- Prompt: con modalità 1 compare `Gun%d`, con modalità 2 `Special%d` sopra la
  nave (`FUN_00403e10`/`FUN_00404270`); il port non li disegna ancora (font in
  `sprites.png`, task separato).

## Port nel progetto

`ShipController._handle_discrete_input`: Special cicla `% 3`, Destra +1 /
Sinistra −1 con `clampi(1, 4)` e cooldown 24/16 unità; il cooldown viene azzerato
quando nessun tasto del giocatore è premuto. Regressione: `tools/test_weapons.gd`,
sezione `DOCKED SELECTION`. Il prompt `Gun%d`/`Special%d` non è ancora
renderizzato (manca il font bitmap).
