# Schermata Options (stato 6)

Fonti: `FUN_0040f390` (stato 6, asm `0x40f390`–`0x40fd90`), `FUN_0040cef0`
(marcatore), `FUN_0040cf90` (nome di un tasto), `FUN_0040a460`/`FUN_0040a540`
(font bitmap), `FUN_004079b0` (caricamento BEAR3), `FUN_00408570` (tasto
catturato), `FUN_00408640` (fuoco), `FUN_00408490` (attesa rilascio),
`FUN_0040d2d0`/`FUN_0040d3e0`/`FUN_0040d4f0`/`FUN_0040d6f0` (frecce),
`FUN_0040d260` (Esc), `FUN_0040c4f0`/`FUN_0040c7d0` (scrittura/lettura
`head-on.cfg`), `FUN_0040c4a0` (svuota il buffer tastiera), `FUN_00407e80`
(stato iniziale), avvio dal menu principale a `0x4100eb`.

## Ingresso in due fasi (`DAT_00422044`)

Il menu principale, scegliendo OPTIONS (indice 2), fa `DAT_00422090 = 6` e
`DAT_00422044 = 1`. Lo stato 6 controlla il flag a ogni frame:

- **flag diverso da 0** (frame di transizione): azzera `DAT_004686e0`, cursore
  `DAT_0042a0b8 = 6`, blink `_DAT_0042203c = 127.0`, `DAT_00422044 = 0`; blocca
  la superficie (`FUN_00403740`), carica `optionsMenu.bear` sullo sfondo con
  offset tavolozza 0 (`FUN_004079b0(param_4 = 0)`), **stampa i due timbri**
  (sotto), sblocca (`FUN_00403780`), presenta le due superfici, imposta
  `DAT_004220a4 = 1` (colonna P1) e `DAT_00468704 = 0` (non in cattura), poi
  `FUN_0040dd60` (chiude i device non usati), `FUN_0040d8f0` (enumera),
  `FUN_0040d9b0` (apre), `FUN_0040cd80` (remap dei GUID), e ritorna: in quel
  frame non disegna né legge l'input.
- **flag a 0** (frame normale): disegna strisce, marcatore, testi e gestisce
  input, cattura, fuoco e blink.

`optionsMenu.bear` è un BEAR3 di tipo 1 con 128 colori, caricato con
`param_4 = 0`: il loader scrive le voci di default nella palette RAM
(`0x460378`), quindi gli indici oltre 127 sono già pronti al primo ingresso.

## Timbri delle due punte (ciclo a `0x40f40b`)

Legge il foglio sprite in `0x4494f0` (riga = 640 byte, stride della copia
`0xc0` byte), righe `y = 0xb1..0xb0 + 0x18`, colonne `0..0x17`: cioè il
blocco 24×24 a **`(0, 96)`** di `sprites.bear` (nel PNG del port: indice di
file 1 bianco = scafo, 66 px; indice 2 grigio = macchie, 59 px; indice 11
trasparente, 451 px). Il pixel trasparente (`DAT_004444cf0`) viene saltato;
gli altri sono scritti:

- sull'immagine **sinistra** in `buf[riga*640 + 0xfd + col]`, cioè a
  **`(253, 177)`**, con l'indice **grezzo**: `0xC1` = (0,192,160) `#00c0a0`
  teal, `0xC2` = (0,96,80) `#006050` teal scuro;
- sull'immagine **destra** in `buf[riga*640 + 0x210 + col]`, cioè a
  **`(528, 177)`**, con l'indice **rimappato** da `DAT_0043bfcc`/`DAT_0043bfd0`:
  `0xC1 → 0xCB` = (255,0,0) `#ff0000`, `0xC2 → 0xFD` = (128,34,0) `#802200`
  (se `al` è altro porta avanti il valore rimappato precedente).

I valori 193, 194, 203, 253 della palette RAM sono proprio quelli che
`FUN_004079b0` scrive con `param_4 = 0`; sono gli stessi indici di
`frames640.bear` con offset `0xC0`. Ne segue che **a sinistra la punta è
teal, a destra rossa/marrone**, sempre, non solo dopo altri caricamenti: la
tavolozza del file `optionsMenu.bear` (pal[1] bianco, pal[2] = (8,8,181)…) non
entra in gioco per gli indici > 127. Il PNG `optionsMenu.png` del port non
contiene i timbri: li disegna il controller.

## Cursore e coordinate

`DAT_0042a0b8` vale 6..14 (all'ingresso 6), con wrap: `> 14 → 6`,
`< 6 → 14`.

| indice | voce | X | Y (`DAT_00460870`) | centro marcatore |
|---:|---|---:|---:|---:|
| 6 | LEFT | 64 | 209 | 185 (P1) / 460 (P2) |
| 7 | RIGHT | 64 | 231 | 185 / 460 |
| 8 | THRUST | 64 | 253 | 185 / 460 |
| 9 | GUN | 64 | 275 | 185 / 460 |
| 10 | SPECIAL | 64 | 297 | 185 / 460 |
| 11 | MUSIC | 241 | 325 | 320 |
| 12 | SPLIT | 201 | 346 | 320 |
| 13 | DUALHEAD | 182 | 367 | 320 |
| 14 | RETURN | 241 | 410 | 320 |

Le tabelle X/Y sono `DAT_00460780`/`DAT_00460870`, condivise con il menu
principale (indici 0–5) e la scelta livello (15–16). `DAT_004220a4 = 1`
colonna P1, `0` colonna P2. Nella colonna P2 le righe 6..10 sono traslate di
`0x113` = **275** px (`X − 0x1cc − …` secondo la formula
`center = 0x1cc, offset = 0x113`).

## Strisce dei valori (`mainMenu2`, con la palette di `optionsMenu`)

Blittate nel frame normale, destinazione `(x, y)` dal rettangolo
`_DAT_00460970..7c` = (left, top, right, bottom) nel foglio `mainMenu2`:

| voce | destinazione | condizione | rettangolo | testo |
|---|---|---|---|---|
| SPLIT | (290, 339) | `DAT_0043b460 != 0` (verticale) | (0, 97, 132, 16) | `VERTICAL` |
| SPLIT | (290, 339) | altrimenti (orizzontale) | (0, 82, 132, 15) | `HORIZONTAL` |
| DUALHEAD | (326, 360) | `DAT_00468745 != 0` | (8, 116, 124, 16) | `ENABLED` |
| DUALHEAD | (326, 360) | altrimenti, `DAT_00468740 ≥ 2` monitor | (8, 134, 124, 15) | `DISABLED` |
| DUALHEAD | (326, 360) | `DAT_00468740 < 2` | (8, 151, 124, 16) | `NOT FOUND` |
| MUSIC | (339, 320) | `DAT_004220a5 == 0` | (1, 168, 131, 16) | `OFF` |
| MUSIC | (339, 320) | altrimenti | (1, 184, 131, 16) | `ON` |

Il ramo DUALHEAD copia `DAT_00468745` in `DAT_00468744` (valore salvato nel
cfg) e, se attivo e il modulo non era ancora inizializzato
(`DAT_00468754 == 0`), chiama `FUN_00406d60(DAT_004220a8, DAT_004220ac)` e
`FUN_00411f00` (applica la palette al secondo schermo).

## Marcatore e testi

- Marcatore `FUN_0040cef0(X[cursore] + offset, Y[cursore], centro, colore)`:
  frame 16 del foglio sprite (la freccia del menu principale), disegnata
  centrata e specchiata sul pixel `2·centro − x` (nel port: `2·centro − x − 11`
  per il ritaglio 24×24). `colore` = `(char)ftol(_DAT_0042203c)`, il timer di
  sfumatura 127→88 (0,7 per frame), forzato a `0x7f` mentre si cattura.
- Testi: `FUN_0040cf90(valore)` dà la stringa, poi
  `FUN_0040a540(x, y, 2, 0, 0x7f, 0x65, 0, 0, 0)` (scala 2, spaziatura 0,
  primario `0x7f` = `#010101`, secondario `0x65` = `#e2e2e2`). Dieci chiamate:
  - P1 (colonna sinistra) a **x = 64 + 0x82 = 194**, y = `Y − 5` = 204, 226,
    248, 270, 292 per i tasti in `DAT_0043be50` (left), `0x43be54` (right),
    `0x43be4c` (thrust), `0x43be58` (gun), `0x43be5c` (special);
  - P2 a **x = 64 + 0x195 = 469**, y uguali, da `DAT_0043bf40`,
    `0x43bf44`, `0x43bf3c`, `0x43bf48`, `0x43bf4c`. Il record del giocatore 2
    è il record 1 traslato di `0x3c` (campi del giocatore 1 a `0x43be4c..`,
    quelli del giocatore 2 a `0x43be88..`).

I nomi delle voci (`LEFT`, `RIGHT`, `THRUST`, `GUN`, `SPECIAL`, `MUSIC:`,
`SPLIT:`, `DUALHEAD:`, `RETURN`) sono già nell'arte di `optionsMenu.bear`,
insieme alle righe nere.

## Tasti di questo schermo

Il gioco sceglie il ramo "menu" (`DAT_00422090 != 4`, `DAT_00422048 = 1`,
che fa scorrere prima il giocatore 1 e poi il 2). In quel ramo gli helper
leggono `DAT_0043bb98[DIK] & 0x80` (stato dei tasti della scancode set 1):

| azione | helper | tasti |
|---|---|---|
| sinistra | `FUN_0040d2d0` | freccia sinistra DIK `0xCB`; joystick `|2` |
| destra | `FUN_0040d3e0` | freccia destra DIK `0xCD`; joystick `|1` |
| su | `FUN_0040d4f0` | freccia su DIK `0xC8`; joystick `|4` |
| giù | `FUN_0040d6f0` | freccia giù DIK `0xD0`; oppure il tasto **special** configurato del giocatore (`(&DAT_0043be5c)[giocatore·0x3c]`); joystick `|3` |
| fuoco | `FUN_00408640` | solo Spazio DIK `0x39`, Invio `0x1C`, Invio tastierino `0x9C` |
| Esc | `FUN_0040d260` | DIK `0x01` |

Nel ramo menu **non** si usano i binding configurati di left/right/thrust/gun
(`FUN_0040d2d0`/`d3e0`/`d4f0` leggono solo le frecce): una rimappatura non
può bloccare l'uscita dallo schermo. Solo "giù" passa dalla tabella dei tasti
(configurato *special*), come del resto fa il menu principale.

## Input nel frame normale (`DAT_00468704 == 0`)

L'ordine è quello del codice (`0x40f8e9`+):

1. se cursore < `0xb` e (`FUN_0040d290(0)` o `FUN_0040d3a0(0)`): lockout = 0,
   blink = 127, colonna `DAT_004220a4` invertita; il lockout azzerato
   blocca giù/su che seguono nello stesso frame;
2. `FUN_0040d6b0(0)` (giù): lockout = 0, blink = 127, cursore +1;
3. `FUN_0040d4b0(0)` (su): lockout = 0, blink = 127, cursore −1;
4. wrap del cursore: `> 0xe → 6`, `< 6 → 0xe`;
5. `FUN_0040d260()` (Esc): se non si sta catturando → `FUN_0040c4f0` (scrive
   il cfg), `FUN_0040c7d0` (lo rilegge), `DAT_00422090 = 2` (menu
   principale), `DAT_00422041 = 1`, `DAT_0042a0b8 = 2` (cursore su OPTIONS),
   `FUN_0040de30` (chiude i device non più usati), `DAT_004686e0 = 1`,
   `FUN_00408490`; se si sta catturando → solo `DAT_00468704 = 0`; in
   entrambi i casi poi `FUN_00408490`, lockout = 0, blink = 127;
6. fuoco `FUN_00408640()` con `DAT_00468704 == 0`: lockout = 0, blink = 127,
   poi per cursore:
   - 6..10: `DAT_00468704 = 1` (entra in cattura);
   - 11 MUSIC: inverte `DAT_004220a5`; se diventa 1 ferma il campione
     `DAT_00468824` (`FUN_00411e40`), se 0 lo fa partire (`FUN_00411ec0`);
   - 12 SPLIT: inverte `DAT_0043b460` (`!= 0` = verticale);
   - 13 DUALHEAD: inverte `DAT_00468745`; se `DAT_00468740 == 1` (un solo
     monitor) suona `DAT_004687c4` = `gun1Sound1` (volume 0x55) e rimette
     `DAT_00468745 = 0`;
   - 14 RETURN: come l'Esc fuori cattura (scrive/rilegge il cfg, stato 2,
     cursore 2, `FUN_00408490`, lockout = 0).

Ogni helper di input controlla il lockout: la funzione legge `_DAT_00422038`
e ritorna 0 se è sotto **30**; cresce di `_DAT_00422084` per frame (dt).

### Lockout

- Ogni azione lo azzera (`_DAT_00422038 = 0`) e riporta il blink a 127,0.
- Nel ciclo principale (`0x40131b`) ogni frame `_DAT_00422038 += dt`; se lo
  stato non è 4 e `FUN_004085f0()` dice che nessun tasto (tranne Shift) è
  premuto e il joystick è fermo, `_DAT_00422038` viene riportato a 110.0.
  Tenere premuto un tasto non ripete quindi un'azione: si ripete solo dopo
  averlo rilasciato e ripremuto.
- `FUN_00408490` ("waitKeyUp") chiama per fino a 100 volte (10 ms) i cinque
  lettori sopra e conta i tasti premuti: quando non ce n'è nessuno ritorna; se
  scade logga `waitKeyUp - stuck key`.

## Cattura di un tasto (`DAT_00468704 != 0 && cursore < 0xb`)

- `FUN_00408570()`: se il lockout è < 30 ritorna 0; altrimenti scorre
  `DAT_0043bb98[0..255]` e ritorna l'**indice più alto** con il bit `0x80`
  (scancode set 1); se non ce n'è chiama `FUN_0040df80` (joystick) e, se
  valido, codifica `((v | 0x80) << 8) | (v >> 32)`; altrimenti 0.
- Disegna `"Press Key!"` con `wsprintf` e
  `FUN_0040a460(X[cursore] + 0x82 + iVar10, Y[cursore] − 5, 2, 0, blink, 1, 1)`,
  dove `iVar10 = 0x113` se colonna P2, altrimenti 0 (quindi x = 194 o 469);
  primario = colore blink, secondario e sfondo = 1 (bianco).
  `FUN_0040a460` riempie il rettangolo di sfondo
  `[x − 2s, x + (Σ(largh. + spaziatura) + 1)·s)` × `[y − 2s, y + (max altezza + 1)·s)`,
  cioè `(Σ(largh.) + 3)·s × (maxH + 2)·s`; per `"Press Key!"` a scala 2:
  80×24 px a `(x − 4, y − 4)` (P1 gun: (190, 266); P2 gun: (465, 266)), poi
  `FUN_0040a540` scrive il testo.
- Se `FUN_00408570()` dà un codice non nullo: giocatore
  `uVar5 = (DAT_004220a4 == 0 ? 0 : 1)` (0 = P1, 1 = P2), scrive il codice nel
  campo del cursore (`(&DAT_0043be50)[uVar5·0x3c]` left, `+4` right, `−4`
  thrust, `+8` gun, `+0xc` special) e copia la GUID di 16 byte da
  `0x42e0c4 + ((codice >> 8) & 0x7f)·0x91` in `(&DAT_0043be70…)[uVar5·0x3c]`
  (left `0x43be70`, right `0x43be80`, thrust `0x43be60`, gun `0x43be90`,
  special `0x43bea0`). Poi `DAT_00468704 = 0`, blink = 127,0,
  `_DAT_00422038 = 0` e `FUN_0040c4a0` (svuota il buffer tastiera). La nuova
  mappatura sostituisce il solo codice di quel controllo.

## `head-on.cfg` (per riferimento; il port usa JSON)

`FUN_0040c4f0` apre `gameData\head-on.cfg` e scrive per ciascuno dei due
giocatori (record a `0x43be4c + 0xf0·giocatore`, 0xF0 byte): cinque codici
da 4 byte in ordine thrust (`0x43be4c`), gun (`0x43be58`), special
(`0x43be5c`), left (`0x43be50`), right (`0x43be54`), poi cinque GUID da 16
byte (`0x43be60`, `0x43be70`, `0x43be80`, `0x43be90`, `0x43bea0`). Seguono i
byte di flag: split (`DAT_0043b460`) `0xFF`/`0`, numero giocatori
(`DAT_0043b42c`) grezzo, war (`DAT_00422047`) `0xFF`/`0`, dualhead
(`DAT_00468744`) `0xFF`/`0`, music (`DAT_004220a5`) `0xFF`/`0` — cioè gli
offset `0xC8..0xCC` del file; poi le classifiche con XOR PRNG (seed
`0x9ad85`) e i nomi (`Player1`/`Player2`, 16 byte l'uno).
`FUN_0040c7d0` li rilegge: `DAT_0043b460 = (byte == 0xff)`, `DAT_0043b42c =
byte`, `DAT_00468744 = DAT_00468745 = 1` solo se `byte == 0xff && giocatori >
1`, altrimenti 0, `DAT_004220a5 = (byte == 0xff)`.

**Il byte `0xC8` è il flag SPLIT**, non un flag audio: `decode_config.py` lo
etichetta `sound_enabled` per errore (nel cfg non esiste alcun suono). Il
default del file (`0xFF`) è verticale.

## Port

`OptionsScreenController` (`src/ui/controllers/options_screen_controller.gd`,
vista `src/ui/views/options.tscn`):

- sfondo `optionsMenu.png`; due `TextureRect` per i timbri, ricavati da
  `sprites.png` (blocco (0,96) 24×24) con i colori di sopra: sinistro
  `#00c0a0`/`#006050`, destro `#ff0000`/`#802200`;
- strisce `AtlasTexture` da `mainMenu2.png`: MUSIC sempre `OFF`, DUALHEAD
  sempre `NOT FOUND`, SPLIT `VERTICAL`/`HORIZONTAL` da `ConfigService.config`;
- dieci `BitmapText` alle stesse coordinate (194 / 469, y 204..292), marcatore
  dai due `TextureRect` specchiati come nel menu principale, blink 127→88,
  colore congelato a `#010101` in cattura;
- cursore 6..14 con wrap, colonna P1/P2, ordine degli input dello stato 6,
  lockout 30 unità (1,2 per frame a 60 Hz);
- tasti: frecce (`ui_left`/`ui_right`/`ui_up`/`ui_down`, più i binding
  `p1_special`/`p2_special` per il giù), fuoco `ui_accept` (Spazio/Invio/Invio
  tastierino), Esc;
- cattura: `"Press Key!"` con rettangolo bianco calcolato dai glifi del font
  del port (80×24), il primo `InputEventKey` premuto non echo dopo il lockout
  diventa l'unico tasto del controllo; Shift/Ctrl/Alt conservano il lato da
  `event.location` (`Left Ctrl`, `Right Ctrl`, …), gli altri `location = 0`;
  Esc annulla; ogni evento è consumato e si attende il rilascio
  (`FUN_00408490`) prima di tornare a leggere l'input;
- MUSIC e DUALHEAD: non disponibili, suonano `gun1Sound1` e non cambiano
  nulla. SPLIT commuta `ConfigService.config.split`;
- RETURN/Esc fuori cattura: `ConfigService.save_config()`,
  `ControlsService.apply(ConfigService.config)`, `back_requested`; `main.gd`
  riapre il menu principale con il cursore su OPTIONS. Le nuove mappature
  valgono da lì, non durante la cattura;
- le classifiche (GET/WAR), `player_names`, `player_count`, `war_mode`,
  `dual_head`, `music_enabled` stanno nello stesso JSON (vedi
  `docs/config-format.md`); `player_count`/`war_mode` vengono scritti in
  config quando il menu li cambia, `high_scores` a ogni `submit`.

Deviazioni consapevoli:

- **persistenza**: `user://head-on.json` (superset leggibile del cfg a 957
  byte; niente XOR/PRNG, niente GUID joystick).

  | campo JSON | cfg originale | note |
  |---|---|---|
  | `players[0..1].{left,right,thrust,gun,special}.keys` | codice + GUID per controllo | rimappando si sostituisce con un tasto solo; i default sono la somma di cfg decodificato + default di fabbrica |
  | `split` | byte `0xC8` (0xFF = verticale) | `"vertical"` / `"horizontal"` |
  | `player_count` | byte `0xC9` | 1 o 2 |
  | `war_mode` | byte `0xCA` | |
  | `dual_head` | byte `0xCB` | forzato `false` |
  | `music_enabled` | byte `0xCC` | forzato `false` |
  | `player_names` | 0x39D… 16 byte ×2 | |
  | `high_scores.get` / `.war` | 0xCD… XOR PRNG | 10 voci ciascuna |
  | `version` | — | 1 |

- **MUSIC e DUALHEAD** non esistono nel port: MUSIC resta `OFF` e DUALHEAD
  `NOT FOUND`, entrambe suonano il deny. Le bande `ON`, `ENABLED`, `DISABLED`
  sono definite nel controller ma non usate;
- **niente joystick**: i campi `joystick` del modello restano `null`, la
  cattura accetta solo tasti; non ci sono `enumDevices`/`remapGUID` né
  `FUN_0040de30` (i device sono sempre gli stessi);
- **tasti**: il port mappa le frecce e Spazio/Invio del gioco sulle azioni
  `ui_*` di Godot (che includono anche i tasti del tastierino dove previsto);
  il giù accetta anche i binding configurati `special` dei due giocatori;
- **cattura**: guidata da eventi (`_input`) invece che dal polling del buffer
  tastiera; il tasto catturato è il primo `InputEventKey` premuto non echo, non
  l'indice più alto (che dipende dall'ordine con cui Windows riporta due tasti
  premuti nello stesso frame); i tasti `ui_*` catturati sono consumati
  (`set_input_as_handled`) e non navigano; l'attesa del rilascio è gestita in
  `_process` finché i tasti non sono su;
- **applicazione dei binding**: `ControlsService.apply()` all'uscita dallo
  schermo, non alla cattura (nella schermata i tasti di navigazione restano
  quelli fissi, quindi non cambia nulla di visibile);
- **lockout**: non c'è il ripristino a 110 quando non è premuto nulla; il
  contatore si ferma al massimo (110) e resta lì, quindi dopo il rilascio
  l'azione riparte subito come nell'originale;
- **rettangolo di sfondo** di `"Press Key!"`: calcolato dalla tabella dei
  glifi del port (`BitmapText.GLYPHS`, `"Press Key!"` = 37 px di glifi →
  80×24) invece che dalla tabella font `0x420170` del binario (stessi
  valori per questa stringa);
- **timbri**: due texture 24×24 pre-costruite in `_ready` invece del ciclo di
  copia pixel per pixel sul buffer (il timbro del port è una texture 24×24
  con i due colori pieni, ricavata dal blocco (0, 96) di `sprites.png`);
- **AltGr**: su Windows con layout italiano AltGr può arrivare come Ctrl
  sinistro + Alt destro; con i default di P1 (gun = Left Shift / Left Ctrl)
  AltGr potrebbe sparare o risultare in una cattura. Non c'è logica speciale
  nel port; da verificare a mano e annotare qui se serve.

Regressione: `tools/test_options.tscn` (layout, strisce, marcatore, input,
cattura, attesa rilascio, uscita e applicazione, flusso nel menu principale).
Persistenza: `tools/test_config.tscn`; formato in `docs/config-format.md`.
