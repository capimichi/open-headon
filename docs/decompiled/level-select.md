# Scelta livello

Fonti: `FUN_0040e180` (stato 3), `FUN_0040d290`/`FUN_0040d3a0` (sinistra e
destra, `A`/`D`), `FUN_0040d4b0`/`FUN_0040d6b0` (su e giù, `W`/`S`),
`FUN_0040d5c0` (fuoco), `FUN_0040d260` (Esc), `FUN_0040cef0` (marcatore),
`FUN_0040a540` (font bitmap), `FUN_004079b0` (caricamento BEAR3), tavolozza di
`levelsMenu.bear`.

## Disegno

Lo stato 3 disegna un buffer composito (640×480) e lo copia ogni frame sullo
schermo:

1. `levelsMenu.bear` sull'intero buffer; contiene titolo, scritta
   `CHOOSE LEVEL` e la voce in basso `MAIN MENU`;
2. **anteprima del livello**: `level%02dt.bear` disegnata in `(224, 180)` a
   dimensioni naturali (larghezza fissa 192, altezza variabile 127–177). Il
   nome del livello è già inciso nell'anteprima: non esiste nessun'altra
   etichetta. Prima di caricare la nuova anteprima la zona viene cancellata
   copiando sopra il rettangolo bianco `(0, 200)-(192, 420)` della stessa
   arte (slittamento `(224, 180)`); il riquadro riservato è quindi 192×220;
3. **marcatore**: `FUN_0040cef0` centra la freccia 24×24 (frame 16 del foglio
   sprite) in `(435, 198)` quando `DAT_0042a0b8 = 0xF`, in `(206, 410)` quando
   vale `0x10`, e ripete la copia specchiata sul pixel `640 - x - i`. Le due
   posizioni danno lo stesso paio di frecce, a `x = 194` e `x = 423`, cambia
   solo la riga (`y = 186` oppure `398`);
4. **cancellazione** delle quattro frecce del frame precedente con patch
   bianche 31×31 prese da `(1, 1)` di `levelsMenu` in `(193, 186)`,
   `(423, 186)`, `(194, 398)`, `(422, 398)`. Nel port non serve: ogni frame
   ridisegna tutto da capo.

Il timer della sfumatura è lo stesso del menu principale: `_DAT_0042203c`
parte da 127,0, scende di `0,7` per unità dt e torna a 127,0 sotto 88,0
(rampa di grigi 88–127 della tavolozza).

## Cursore e input

`DAT_0042a0b8` è condiviso con il menu principale ma qui vale solo 15 o 16;
all'ingresso viene impostato a `0xF`. Ogni azione azzera `_DAT_00422038` e
riporta la sfumatura a 127,0; sotto 30 l'input è ignorato (stesso lockout del
menu).

| tasto | effetto |
|---|---|
| `A` / sinistra (`FUN_0040d290`) | livello precedente |
| `D` / destra (`FUN_0040d3a0`) | livello successivo |
| `W` / su (`FUN_0040d4b0`) | cursore su 15 (elenco) |
| `S` / giù (`FUN_0040d6b0`) | cursore su 16 (MAIN MENU) |
| fuoco (`FUN_0040d5c0`) | avvia la partita (15) o torna al menu (16) |
| Esc (`FUN_0040d260`) | torna al menu |

A/D funzionano solo con il cursore su 15. Il livello è in `DAT_004686d4` e
resta memorizzato tra una visita e l'altra.

I limiti dell'elenco:

- scendendo sotto 0, `DAT_004686d4` viene riportato a 0 e parte il campione
  `gun1Sound1` (`DAT_004687c4`);
- il limite superiore non è una costante: `DAT_004686d4` viene incrementato e
  solo quando `level%02dt.bear` non si apre il valore viene riportato indietro,
  con lo stesso campione. Nel port l'elenco finisce al livello 09.

Il fuoco su 15 azzera la tastiera (`FUN_0040c4a0`), scambia il seme PRNG
(`DAT_00422098`), carica la mappa e genera le navi (vedi
[respawn e aggancio](respawn-and-docking.md) e
[livello 09 frattale](level09-fractal.md)). Su 16 imposta `DAT_0042a0b8 = 3`
e torna allo stato 2, come Esc.

## Riga del seme (F11)

Con l'override F11 attivo (`DAT_00468714`) e il livello 09 caricato
(`DAT_00422050 == 9`) lo stato 3 stampa ogni frame:

- una barra di cancellazione bianca `(1, 150)-(600, 160)` in `(0, h + 186)`,
  dove `h = DAT_00468710` è l'altezza dell'anteprima;
- il testo `Fractal Seed = %u` con `DAT_0046870c`, in
  `x = ftol(323 - 2,5 × caratteri)`, `y = h + 186`, inchiostro nero
  (tavolozza 0) con ombra indice 12 (`#cdcedd`).

`wsprintfA` restituisce il numero di caratteri, non i pixel: la formula
approssima un glifo largo 5 px e lascia il testo qualche pixel a sinistra del
centro, esattamente come l'originale.

Le cifre (`FUN_0040ea10`) sono accettate solo in questo stato, con Backspace
(0x08) e Delete (0x9F) che tolgono l'ultima cifra; la moltiplicazione si ferma
oltre `0x19999999`.

## Port

`LevelSelectController` (`src/ui/views/level_select.tscn`) riproduce la
schermata:

- sfondo `levelsMenu.png`, anteprima in `(224, 180)` senza scala, valori letti
  da `LevelMetadataService`;
- marcatore dal frame 16 come nel menu principale (silhouette bianca
  colorata sulla rampa `BLINK_RAMP`), stesse costanti di lockout e sfumatura
  importate da `MainMenuController`;
- le cancellazioni del buffer composito non servono in Godot;
- il limite superiore è `MAX_LEVELS = 10`, con `gun1Sound1` emesso in entrambi
  i casi di rifiuto;
- la riga del seme è un `BitmapText` con i colori della tavolozza
  `levelsMenu`.

Deviazioni consapevoli: oltre ad `A`/`D`/`W`/`S`/Ctrl sono accettate le
frecce, Invio/Spazio e `ui_cancel`, come nelle altre schermate del port; la
scrittura della riga del seme avviene solo sulla riga di stato, come
nell'originale.
