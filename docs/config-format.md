# Formato del file di configurazione (`head-on.json`)

La configurazione del port vive in un unico JSON leggibile, `user://head-on.json`:
è un **superset documentato** del `gameData/head-on.cfg` originale (957 byte
binari con classifiche offuscate da XOR/PRNG). Contiene i controlli dei due
giocatori, le opzioni della schermata Options, le scelte del menu principale,
i nomi dei giocatori e le due classifiche. Il codice è in `src/core/models/`
(modelli) e `src/core/services/config_service.gd` (autoload `ConfigService`).

Esempio completo con tutti i default: [`config.example.json`](config.example.json),
generato da `GameConfig.defaults()`.

## Dove sta il file

`user://` è la cartella dati utente di Godot per il progetto (`config/name =
"Open-HeadOn"`, nessuna cartella personalizzata):

| sistema | percorso |
|---|---|
| macOS | `~/Library/Application Support/Godot/app_userdata/Open-HeadOn/head-on.json` |
| Windows | `%APPDATA%\Godot\app_userdata\Open-HeadOn\head-on.json` |
| Linux | `~/.local/share/godot/app_userdata/Open-HeadOn/head-on.json` |

File vicini, prodotti da `ConfigService`:

- `head-on.json.tmp`: file temporaneo di scrittura, rinominato sopra quello
  buono; non resta dopo un salvataggio riuscito;
- `head-on.json.bak`: copia di sicurezza. Viene creato quando un salvataggio
  non riesce a rinominare sopra il file esistente (può succedere su Windows)
  oppure quando all'avvio il file non è un oggetto JSON valido: in quel caso
  l'originale viene spostato in `.bak` e il gioco riparte dai default, così il
  salvataggio successivo non distrugge il file. Niente viene cancellato se non
  dopo che la sostituzione è riuscita: si perde al massimo il nome, non il
  contenuto.

In modalità headless (test automatici, `validate_config.gd`) l'autoload parte
con `save_enabled = false` e un percorso di test separato
(`user://test_config.json`): la suite non legge né sovrascrive il file del
giocatore. I test che verificano la persistenza riattivano il salvataggio sul
proprio file temporaneo e lo cancellano a fine test.

## Modelli

Ogni classe è un `Resource` con campi `@export`; il nome del campo è la chiave
JSON (eccezione: `get_table`/`war_table` → `"get"`/`"war"`). La mappatura
classe ⇄ JSON è generica, in `JsonModel` (`src/core/models/json_model.gd`),
costruita sulla riflessione di Godot (`get_property_list`).

| classe | file | campi JSON | regole |
|---|---|---|---|
| `GameConfig` | `game_config.gd` | `version` (1), `players` (2), `split` (`"vertical"`/`"horizontal"`), `player_count` (1 o 2), `war_mode`, `multiplayer`, `dual_head`, `music_enabled`, `player_names` (2 stringhe ≤ 16), `high_scores`, `online_server` | `version == 1`; `dual_head` e `music_enabled` forzati a `false`; `online_server` `ws://` o `wss://` con host non vuoto e senza spazi |
| `PlayerControls` | `player_controls.gd` | `left`, `right`, `thrust`, `gun`, `special` | — |
| `ControlBinding` | `control_binding.gd` | `keys` (array di `KeySpec`, non vuoto), `joystick` (`JoystickBinding` o `null`) | `keys` non vuoto |
| `KeySpec` | `key_spec.gd` | `keycode`, `location` (0, 1, 2) | `keycode > 0`; `location ≠ 0` solo per Shift/Ctrl/Alt |
| `JoystickBinding` | `joystick_binding.gd` | `kind` (`"button"`/`"axis"`), `index` (≥ 0), `device_guid` | opzionale, oggi sempre `null` |
| `HighScores` | `high_scores.gd` | `get`, `war` (array di 10 `ScoreEntry`) | 10 voci ciascuno |
| `ScoreEntry` | `score_entry.gd` | `score` (≥ 0), `name` (≤ 12 caratteri) | |

API dei modelli: `Classe.defaults()` dove esistono (`GameConfig`, `HighScores`),
`Classe.from_dict(data, warnings) -> Classe`, `to_dict() -> Dictionary`,
`validate() -> Array[String]`. `from_dict` non lancia mai eccezioni e
restituisce sempre un oggetto valido (`validate()` vuoto); i problemi finiscono
in `warnings`.

## Significato dei campi di `GameConfig`

| campo | default | significato |
|---|---|---|
| `version` | `1` | versione del formato; un valore diverso → default + avviso |
| `players[0]`, `players[1]` | vedi sotto | controlli di P1 e P2 (`left`, `right`, `thrust`, `gun`, `special`) |
| `split` | `"vertical"` | layout della partita a 2 giocatori: `"vertical"` (due aree giocatore affiancate, divise da una barra verticale: default) o `"horizontal"` (una sopra l'altra, divise da una barra orizzontale). È il vecchio byte `0xC8` di `head-on.cfg` (0xFF = verticale; `decode_config.py` lo chiamava per errore `sound_enabled`: nel cfg non esiste un flag audio) |
| `player_count` | `2` | 1 o 2 giocatori, voce PLAYER del menu principale |
| `war_mode` | `true` | modalità WAR (con un giocatore si gioca comunque GET, come l'originale) |
| `dual_head` | `false` | flag DualHead del cfg; **non disponibile**, forzato a `false` |
| `music_enabled` | `false` | flag musica del cfg; **non disponibile**, forzato a `false` |
| `multiplayer` | `false` | il menu principale parte con MODE = MULTIPLAYER (flusso online, v. `docs/novita-multiplayer.md`) |
| `player_names` | `["Player1", "Player2"]` | nomi dei giocatori (massimo 16 caratteri) |
| `high_scores.get` | 10 voci | classifica GET (1000+ punti); default dai dati decodificati |
| `high_scores.war` | 10 voci | classifica WAR a 2 giocatori |
| `online_server` | `"ws://127.0.0.1:8787"` | URL del server relay del multiplayer online (`ws://` in locale/LAN, `wss://` per il Web; host non vuoto, nessuno spazio; senza percorso il client usa `/ws`, l'endpoint del server) |

`dual_head: true` o `music_enabled: true` scritti a mano vengono riportati a
`false` con un avviso: un file vecchio o modificato non può avviare partite in
vista singola né attivare una musica che non esiste. Anche il salvataggio li
scrive `false`.

I campi di `players[n]` sono `left`, `right`, `thrust`, `gun`, `special`. Un
controllo può avere più tasti (solo i default lo fanno); la schermata Options
mostra il primo e una rimappatura sostituisce la lista con un solo tasto, come
l'originale. Assegnare lo stesso tasto a più controlli è permesso (l'originale
non lo controlla).

## Tasti (`KeySpec`)

- `keycode`: codice tasto Godot (`KEY_*`). Esempi: `W` 87, `A` 65, `D` 68,
  `S` 83, frecce 4194319–4194322 (Left, Up, Right, Down), `Shift` 4194325,
  `Ctrl` 4194326, `Alt` 4194327, `Space` 32, `Enter` 4194309, `Esc` 4194305,
  tastierino `Num 0` 4194438 … `Num 5` 4194443, `Num Enter` 4194462. In
  `docs/config.example.json` ci sono gli stessi valori scritti per esteso.
- `location`: `0` = qualsiasi, `1` = sinistro, `2` = destro. Ha senso solo per
  i tre modificatori che Godot distingue per lato (`KEY_SHIFT`, `KEY_CTRL`,
  `KEY_ALT`); per tutti gli altri tasti deve essere `0` (altrimenti la coppia
  viene scartata con un avviso e resta il default). Nella cattura Shift/Ctrl/Alt
  salvano il lato premuto; gli altri tasti `0`.
- `JoystickBinding` (`kind`: `"button"` o `"axis"`, `index`, `device_guid`)
  resta nel formato per fedeltà al cfg ma la schermata Options non cattura
  joystick: oggi è sempre `null`.

### Default dei controlli

I default sono la somma del `head-on.cfg` decodificato (che ha la precedenza,
essendo il primo tasto mostrato) e dei default di fabbrica del port, cioè il
comportamento che il port aveva con l'InputMap fisso:

| controllo | P1 | P2 |
|---|---|---|
| `left` | `A` | `Left Arrow` |
| `right` | `D` | `Right Arrow` |
| `thrust` | `W` | `Up Arrow` |
| `gun` | `Left Shift` (loc 1), `Left Ctrl` (loc 1) | `Right Shift` (loc 2), `Num 0` |
| `special` | `S` | `Down Arrow`, `Num 5` |

Con `ControlsService.apply(config)` i tasti senza lato vanno nelle azioni
`InputMap` `p1_*`/`p2_*`; Shift/Ctrl/Alt con lato vanno in
`KeyboardStateService`, che ne segue lo stato per lato e lo azzera alla perdita
del focus (Alt+Tab con un modificatore premuto non lascia tasti appesi). I
binding vengono applicati all'avvio e all'uscita dalla schermata Options.

### Nomi mostrati

`ControlsService.key_display_name` porta `FUN_0040cf90`: `Left/Right Shift`,
`Left/Right Ctrl`, `Left/Right Alt`, `Up/Left/Right/Down Arrow`, i tasti del
tastierino con i nomi di Windows (`Num 0`…`Num 9`, `Num .`, `Num /`, `Num *`,
`Num -`, `Num +`, `Num Enter`), poi `OS.get_keycode_string` (es. `Space`,
`Enter`, `A`) con fallback `"(%d)"`.

## Regole di caricamento e merge

`GameConfig.from_dict(data, warnings)` parte sempre dai default e vi fonde il
dizionario:

- **campi mancanti**: restano i default e ogni campo mancante aggiunge un
  avviso `missing "campo", using default`;
- **tipi**: i numeri JSON arrivano come `float`; un intero viene accettato solo
  se è un numero intero (`3.0` sì, `3.5` no); i booleani richiedono un vero
  booleano; una stringa per un intero, o viceversa, è invalida;
- **valori invalidi** (regola fallita, tipo sbagliato, `null` dove non ammesso):
  il campo tiene il default e si aggiunge un avviso. Se una regola fallisce su
  un campo che ne influenza un altro (es. `location` non nullo su un tasto che
  non è un modificatore), resta il valore precedente e la regola dell'altro
  campo può comunque accettarlo: `{"keycode": 65, "location": 2}` dà il tasto
  `A` con `location` riportato a 0;
- **chiavi sconosciute**: ignorate con un avviso (il file può essere più nuovo
  del gioco);
- **array a lunghezza fissa** (`players`: 2, `player_names`: 2,
  `high_scores.get`: 10, `high_scores.war`: 10): merge **elemento per
  elemento** sull'array di default. Un oggetto P2 parziale completa i campi
  mancanti con i default di **P2** (non con `PlayerControls.new()`); una voce
  di classifica mancante o invalida lascia quella di default a quell'indice; le
  voci in eccesso vengono troncate con un avviso; un valore che non è un array
  lascia l'intero array ai default con un avviso;
- **array a lunghezza variabile** (`keys`): ricostruiti voce per voce, ogni
  `KeySpec` parte dai propri default; un elemento non oggetto viene saltato
  con un avviso; una lista vuota non è ammessa (`keys` non vuoto → resta il
  default);
- **normalizzazione finale** (`GameConfig._normalize`): `dual_head` e
  `music_enabled` a `false` con avviso se erano `true`;
- nessuna eccezione: ogni problema è una stringa in `warnings`; `from_dict`
  restituisce sempre un oggetto con `validate()` vuoto.

Al caricamento `ConfigService.load_config()`:

1. file assente → default;
2. file illeggibile o che non è un oggetto JSON → l'originale va in `.bak`, si
   usano i default, un avviso in `last_warnings` e nel log;
3. oggetto valido → `from_dict` e gli avvisi in `last_warnings` e nel log;
4. `ConfigService.apply()`: `ControlsService.apply(config)` e
   `HighScoreService.load_from(config.high_scores)`.

`save_config()` scrive `JSON.stringify(config.to_dict(), "\t")` (indentato con
tab, chiavi ordinate alfabeticamente, un a capo finale) su `.tmp` e lo rinomina
sul file; se il rename fallisce e il file esiste, sposta il vecchio in `.bak`,
riprova e, se ancora fallisce, rimette il `.bak` al suo posto. `save_high_scores()`
copia le tabelle correnti di `HighScoreService` in `config.high_scores` e salva.
`reset_defaults(keep_high_scores = true)` riporta opzioni e controlli ai default
conservando classifiche e nomi.

## Validazione da riga di comando

```
godot --headless --path . --script res://tools/validate_config.gd -- FILE [--strict]
godot --headless --path . --script res://tools/validate_config.gd -- --example
```

- stampa gli avvisi su stderr e il JSON normalizzato su stdout, poi
  `OK: FILE (N warnings)`;
- exit code **0**: file leggibile e caricabile come oggetto JSON (campi
  mancanti o invalidi → avviso e default, come fa il gioco);
- exit code **1**: file illeggibile o JSON malformato/non oggetto; con
  `--strict` anche se c'è almeno un avviso; argomenti errati;
- `--example` riscrive `docs/config.example.json` da `GameConfig.defaults()`.

## Differenze rispetto a `head-on.cfg`

| `head-on.cfg` (957 byte) | `head-on.json` |
|---|---|
| 2 record da 0xF0 byte: 5 codici DIK (4 byte) + 5 GUID joystick (16 byte) per giocatore | `players[n].<controllo>.keys` / `.joystick` |
| byte `0xC8` split, `0xC9` giocatori, `0xCA` war, `0xCB` dualhead, `0xCC` music | `split`, `player_count`, `war_mode`, `dual_head`, `music_enabled` |
| 20 voci classifica XOR PRNG (seed `0x9ad85`), nomi 32 byte | `high_scores.get` / `.war`, testo in chiaro, nomi ≤ 12 |
| nomi giocatore a `0x39D`/`0x3AD` (16 byte) | `player_names` |
| — | `version` |
| codici DIK (scancode set 1) | `keycode` Godot (`KEY_*`) + `location` |

Il file binario non viene più letto né scritto.

## Nota AltGr (da verificare a mano)

Su Windows con layout italiano AltGr può essere riportato come Ctrl sinistro +
Alt destro. Con i default P1 (`gun` = Left Shift, Left Ctrl) premere AltGr
potrebbe far sparare il giocatore 1 o essere catturato come `Left Ctrl` in
Options. Il port non ha logica speciale: se succede va annotato in
`docs/decompiled/options.md` e valutato un filtro per le coppie AltGr.
