# Armi principali (Gun 1–4)

Fonti: `FUN_00401000`, nel blocco input della nave, con salto `jmp [0x403280+gun*4]`
ai quattro casi `0x401e79` (1), `0x401ed5` (2), `0x40208c` (3), `0x402500` (4);
coda comune da `0x401f5f`; quantizzatore `FUN_0040b330`; proiettili in
`FUN_00405ab0`.

## Quantizzatore `FUN_0040b330`

Ogni angolo usato dalle armi passa di qui prima di seno/coseno:

```
deg * 0.17777777777777778 -> ftol (troncamento verso zero) -> * 5.625
```

cioè un passo a 64 direzioni (`0x4206fc` = 5.625, `0x420650` = doppio
1/5.625). **È un troncamento, non un arrotondamento**: 183/5.625 = 32.53 →
32 → 180° (l'arrotondamento darebbe 185.625°). Il port ora usa lo stesso troncamento
(`ShipState.quantize_degrees`); prima arrotondava e poteva sparare un passo più
avanti.

## Coda comune

Il proiettile nasce a `pos + dir·offset` (dir = quantizzato per 1, 2, 4; per il
3 vedi sotto) con velocità `vel_nave + dir_aim · speed`, guarda se il muso è in
acqua (una goccia) e scala munizioni e ricarica. Tutte le armi sparano il suono
`0x5b` (`0x4687c4`).

| gun | muso | velocità | costo | ricarica |
|-----|------|----------|-------|----------|
| 1 | 15 px (`0x420628`) | 4.0 u/tick (`0x4205b8`) lungo q(angolo) | 300 | 4.0 (`0x40800000`) |
| 2 | 7 px (`0x4205a4`) lungo q(angolo ∓ 70) | 4.0 lungo q(angolo) | 300 | 4.0 |
| 3 | 12 px (`0x4205a0`) centro, 7 px ali | centro 4.3 (`0x42059c`), ali 4.0 | 900 | 12.0 |
| 4 | 15 px lungo q(angolo) | 4.0 lungo angolo grezzo + spread | 300 | 4.0 |

## Gun 1 (`0x401e79`)

Un proiettile 15 px avanti lungo `q(angolo)`, velocità lungo `q(angolo)` a
4 unità/tick.

## Gun 2 (`0x401ed5`) — alterna il lato

- Lo stack locale `[esp+0x1c]` vale `0x428c0000` = **+70.0**, e diventa
  `0xc28c0000` = **−70.0** se il flag `bee5` della nave è diverso da zero.
- Il muso usa `q(angolo − offset)`: con offset −70 esce **q(angolo + 70)**.
- `sete dl` scrive in `bee5` il valore di ZF rimasto dal `test al,al` di
  partenza, quindi il flag si inverte a ogni sparo.
- `bee5` è inizializzato a **1** a `0x40b6e1` (`mov BYTE [0x43bee5], cl`, con
  `ecx = 1`): **il primo colpo esce dal lato +70°, il secondo da −70°**, e così
  via. Il proiettile però viaggia sempre lungo `q(angolo)`: cambia solo il punto
  di partenza, quindi il colpo sembra "sghemo" rispetto alla canna.
- Il port prima sparava dritto davanti: corretto in `ship_controller.gd`
  (`gun2_muzzle_side`, partenza +1.0).

## Gun 3 (`0x40208c`) — tre colpi

1. **centro**: muso 12 px lungo `q(angolo)`, velocità 4.3 lungo `q(angolo)`;
2. **ala A**: muso 7 px lungo `q(angolo − 70)`, velocità 4.0 lungo
   `q(angolo) − 3°` (`0x420610`);
3. **ala B**: muso 7 px lungo `q(angolo + 70)`, velocità 4.0 lungo
   `q(angolo) + 3°`.

Il ±70 viene **ri-quantizzato** dal `FUN_0040b330` (a 180°: 247.5° e 106.875°,
non 250° e 110°); il ±3 no, è già dopo la quantizzazione. Anche qui il port è
stato allineato.

## Gun 4 (`0x402500`) — spread casuale

Muso 15 px lungo `q(angolo)`; la direzione del colpo è l'angolo **grezzo** più
`(rand(255) − rand(255)) · 0.025°` (`0x420594`), cioè ±6.375° al massimo. Se il
risultato è negativo il binario aggiunge 360° (`0x420590`) prima di
sin/cos — irrilevante per il port, che usa direttamente l'angolo.

## Munizioni e selezione

`bec0` (munizioni gun) parte da `0xffff`; ogni colpo scala 300, la gun 3 scala
900. La ricarica `be30` viene scritta a fine caso (4.0 o 12.0 unità) e conta
giù di `dt`; sotto zero si può risparare. La selezione delle armi da agganciati
è in [`docked-weapon-selection.md`](docked-weapon-selection.md).

## Port e regressione

- `src/ship/models/ship_state.gd`: `quantize_degrees()` = troncamento, usato da
  `get_quantized_angle_degrees()` (armi e specials).
- `src/ship/controllers/ship_controller.gd::_try_fire_gun`: casi 1–4 come sopra.
- `tools/test_weapons.gd`: sezione GUN 2 verifica i due musi (93.5328, 97.3212)
  e (106.6986, 97.9680) a 180° e il ritorno del flag a +70; GUN 3 verifica il
  muso d'ala a 247.5° (y 97.3212) e la divergenza ±3°.
