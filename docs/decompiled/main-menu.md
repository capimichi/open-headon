# Menu principale

Fonti: `FUN_0040fd90` (stato 2), `FUN_00407e80` (inizializzazione), tabelle
`DAT_00460780`/`DAT_00460870`, `FUN_0040cef0` (marcatore), `FUN_004079b0`
(caricamento BEAR3), costanti in `.rdata` (`0x42062c` = 0, `0x420648` = 1,
`0x420768` = 88, `0x42076c` = 0,7, `0x4206cc` = 30, `0x42063c` = 72).

## Struttura

Lo stato 2 disegna ogni frame, nell'ordine:

1. `mainMenu.bear` (640×480) sull'intero backbuffer;
2. la striscia **PLAYER** dal foglio `mainMenu2` in `(225, 141)`, larga 191 px;
3. la striscia **MODE** dal foglio `mainMenu2` in `(226, 176)`, larga 191 px;
4. il marcatore di selezione ai due lati della voce attiva.

Le etichette `-PLAYER` e `MODE:` stampate in `mainMenu.png` sono solo
segnaposto: le strisce le coprono con un rettangolo bianco 191×20/21 che
contiene il valore completo.

## Voci e cursore

`DAT_0042a0b8` è il cursore, condiviso con la schermata di scelta livello.
All'avvio vale 3 (START). Su/giù lo incrementano/decrementano con wrap su sei
valori:

| indice | voce | azione (fire) |
|---:|---|---|
| 0 | PLAYER | `players = 3 - players` (1 ⇄ 2) |
| 1 | MODE | inverte il flag WAR (`DAT_00422047`) |
| 2 | OPTIONS | stato 6 |
| 3 | START | stato 3 (scelta livello) |
| 4 | HIGHSCORE | stato 7 |
| 5 | EXIT | `PostMessage(WM_CLOSE)` |

Coordinate del centro del marcatore (`DAT_00460780`/`DAT_00460870`):

| indice | x | y |
|---:|---:|---:|
| 0 | 227 | 151 |
| 1 | 203 | 186 |
| 2 | 234 | 221 |
| 3 | 253 | 255 |
| 4 | 208 | 327 |
| 5 | 266 | 361 |

Le stesse tabelle proseguono con le posizioni della schermata di scelta
livello (indici 6–14, `x` 64/241/201/182…, non usate qui).

## Strisce dei valori (`mainMenu2.bear`)

`mainMenu2.bear` è un BEAR3 di tipo 2, 192×256, **senza tavolozza propria**:
usa la CLUT di `mainMenu.bear`, caricata subito prima con offset 0. La
tavolozza del file è in ordine R,G,B (`0` nero, `1` bianco); le strisce
contengono testo nero su fondo bianco con ombre grigie.

| banda (y) | contenuto | destinazione |
|---|---|---|
| 0–20 | `1-PLAYER` | (225, 141), se un giocatore |
| 20–40 | `2-PLAYER` | (225, 141), se due giocatori |
| 40–61 | `MODE: WAR!` | (226, 176), 21 px di altezza |
| 61–81 | `MODE: GET!` | (226, 176), 20 px |

WAR si mostra solo con due giocatori: con un giocatore la striscia WAR viene
sostituita da GET (il flag resta, ma la partita usa GET — vedi la scelta della
tabella high score in `0x4101a0`: `mode == 0 || players == 1` → GET).

## Marcatore (`FUN_0040cef0`)

`FUN_0040cef0(x, y, 0x140, colore)` legge un blocco 24×24 dal foglio sprite a
`0x4470fc`, cioè il **frame 16** (riga 48, colonna 0): una freccia a due toni
con pixel `0xC1`/`0xC2` e trasparenza `0xCB`. Copia i due toni con il byte
`colore` e disegna la freccia centrata in `(x, y)`; poi ripete la copia
specchiata sul pixel `640 - x - i`, ottenendo la freccia rivolta a sinistra a
destra della voce.

`colore` è l'indice di tavolozza `(char)ftol(_DAT_0042203c)`: un timer che parte
da **127,0** e scende di `_DAT_00422084 * 0,7` a ogni frame, tornando a 127,0
sotto **88,0**. In `mainMenu.bear` gli indici 88–127 sono una rampa di grigi da
`#fefefe` a `#010101`: la freccia sfuma dal nero al bianco in circa 0,8 s e
riparte.

## Input

- `FUN_0040d6b0`/`FUN_0040d4b0` (giù/su) leggono i tasti del giocatore 1 e,
  se `DAT_00422048` è attivo, quelli del giocatore 2.
- `FUN_0040d5c0` è il fuoco; con `DAT_00422048` attivo conta anche il
  giocatore 2.
- Ogni azione azzera il contatore `_DAT_00422038` e riporta il timer del
  marcatore a 127,0. Il contatore cresce di `_DAT_00422084` per frame (dt) e
  sotto **30** l'input viene ignorato: tenendo premuto un tasto il cursore si
  ripete ogni ~0,4 s.
- `FUN_0040d260` (Esc) chiude il gioco con `WM_CLOSE`.

Uscendo dalla scelta livello (Esc o voce MAIN MENU) lo stato 3 imposta
`DAT_0042a0b8 = 3`: si torna al menu con il cursore su **START**.

## Port

`MainMenuController` (`src/ui/views/main_menu.tscn`) riproduce la schermata:

- sfondo `mainMenu.png`, strisce `AtlasTexture` da `mainMenu2.png` (`225,141` e
  `226,176`), marcatore dai due `TextureRect` specchiati;
- le due tonalità della freccia sono ridotte a una silhouette bianca
  (`_build_marker_texture`) e colorate con `modulate` sulla rampa `BLINK_RAMP`;
- contatore di blocco e timer di sfumatura in unità dt = 1,2 per frame a 60 Hz
  (`0,84` per frame per il marcatore, `1,2` per il blocco, soglia 30);
- input: su = W / freccia su, giù = S / freccia giù / tastierino 5, fuoco =
  Shift/Enter/Spazio o tasto del giocatore 2; Esc chiude il gioco;
- `effective_mode()` risolve WAR in GET con un solo giocatore, come l'originale.

Deviazioni consapevoli:

- OPTIONS apre la schermata stato 6 (`OptionsScreenController`,
  `src/ui/views/options.tscn`): vedi `docs/decompiled/options.md`. Uscendo da
  lì il menu si riapre con il cursore su OPTIONS (indice 2, come l'originale);
- i tasti delle azioni arrivano da `ControlsService` (configurabili in
  Options), non più da un InputMap fisso;
- oltre ai tasti originali sono accettati Enter/Spazio/frecce, già usati dalle
  altre schermate del port;
- la gestione del mouse non è implementata (l'originale non la usa nei menu).
