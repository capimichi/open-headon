# `level_metadata.json` — dati derivati e spawn iniziali

`assets/standard/environment/level_metadata.json` è generato da
`tools/generate_level_metadata.gd`. Il file non va modificato a mano.

## Origine dei campi

| campo | origine |
|-------|---------|
| `id` | indice del livello |
| `name` | tabella curata in `LevelMetadataService.LEVELS` |
| `width`, `height` | immagine logica `levelmNN.png` |
| `map_texture` | `res://assets/standard/environment/levelNN.png` |
| `thumbnail` | `res://assets/standard/environment/levelNNt.png` |
| `spawns` | tabella curata in `LevelMetadataService.LEVELS` |
| `platforms` | `LevelMapService.find_platforms()` (`FUN_00411640`) |

I campi derivati vengono ricalcolati a ogni generazione:

- le piattaforme sono le run di atterraggio superiori prodotte dalla stessa
  scansione usata dall'originale e a runtime;
- `width = x_end − x_start + 1`;
- le piattaforme sono ordinate per `x_start`, poi per `y`;
- il vecchio campo `solid_mask` (che puntava a `level_solidNN.png` inesistenti)
  è stato rimosso: la collisione arriva da `levelmNN.png`.

La dimensione dichiarata non viene più copiata a mano: per questo il file
contiene i valori corretti anche dove la vecchia versione era stale
(livello 00: run `75..149` e `1334..1408`; livello 02: altezze `9/31/8`).

## Spawn

Gli spawn iniziali sono curati (livelli 0–7: piattaforme più esterne; livello 8:
punti fissi `(74,748)` e `(999,748)`; livello 09: i tre centri). Il validatore
richiede che:

- `y = piattaforma.y − 8`;
- `x` cada nella run superiore della piattaforma;
- la cella della riga superiore sotto `x` sia davvero un codice piattaforma;
- nessuna cella solida stia nel footprint 24×24 (12 px di raggio) **sopra** la
  riga superiore: il riquadro affonda per costruzione di 4 px nella
  piattaforma, come nel binario.

L'8 px è l'offset di `FUN_00411640` (`0x420780 = 8.0`) e vale sia per lo spawn
iniziale sia per il respawn: all'inizio della partita l'originale chiama lo
stesso `FUN_004105c0` che sceglie il punto di respawn (a `0x40e807`). Dettagli
in [`respawn-and-docking.md`](respawn-and-docking.md).

## Rigenerare e validare

```
# controllo (exit code 1 se il file è stale o non valido)
godot --headless --path . --script res://tools/generate_level_metadata.gd

# riscrittura
godot --headless --path . --script res://tools/generate_level_metadata.gd -- --write

# regressione
godot --headless --path . --script res://tools/test_metadata.gd
```

Il formato è `JSON.stringify(data, "  ", false)`: due spazi di indentazione,
nessuna newline finale, ordine delle chiavi quello di `build_entry()`.
