# Livello 09 “Fractal Frenzy” — generatore procedurale

Fonti: blocco di avvio partita `0x40E64A–0x40E7D4`, `FUN_00410cf0` (crescita),
`FUN_004117a0` (flood), `FUN_004118a0` (dettaglio), `FUN_004108b0` (griglia
mini), `FUN_00410ab0` (flood mini), `FUN_00411110` (piazzamento piattaforme),
`FUN_00411560` (piloni), `FUN_00411640` (scansione piattaforme),
`FUN_0040c4c0` (distanza), `FUN_0040b580` (intero in intervallo),
`FUN_004086f0` (PRNG).

## PRNG

Stato globale a `0x422098`, seme salvato a `0x46870c`. Un passo:

```
seed = (seed - ror32(seed, 7)) & 0xFFFFFFFF
```

`FUN_004086f0(mask)` restituisce `seed & mask`. `FUN_0040b580(n)` costruisce la
maschera con l'OR di tutti i bit di `n` e ripete finché `r <= n` (intervallo
inclusivo). Un seme salvato nullo viene sostituito con `0x2dcd74e7`.

I valori negativi in `seed` non compaiono: ogni operazione è mascherata a 32 bit.

## Ordine di avvio

1. Lettura del seme (salvato o default).
2. `FUN_00410cf0()` — crescita, flood, colore visuale.
3. `FUN_004118a0()` — passata di dettaglio (punti blu).
4. `FUN_00411640()` — scansione piattaforme già presenti.
5. Se non ne trova: `FUN_00411110(3)` e nuova `FUN_00411640()`.

La passata di dettaglio dipinge prima dei piloni, che quindi possono
sovrascrivere i pixel 0xDF.

## Dimensioni

```
W = rng(640) + 832      (640 × 1.3, double 1.3 a 0x420760)
H = rng(480) + 624
```

Col seme `0x2dcd74e7`: **1342 × 699**.

I buffer logico e visuale sono `W*H` byte. Il logico parte a 0, il visuale a
`0xC0`.

## Crescita (`FUN_00410cf0`)

Semi iniziali:

- bordo di 10 pixel su tutti e quattro i lati, riga per riga nell'ordine
  alto/basso e sinistra/destra (per ogni coordinata vengono accodati entrambi
  i lati opposti);
- `rng(20) + 20` semi casuali in `(rng(W), rng(H))`.

Il conteggio iniziale è quindi `2·10·W + 2·10·H + rng(20)+20` — col seme
default **40.842** semi e **22** extra.

145 iterazioni. In ogni iterazione:

- per ogni seme dello snapshot corrente: la cella diventa logica `1`;
- si estraggono 9 byte, uno per vicino nell'ordine
  `(dy,dx) = (-1,-1), (-1,0), (-1,1), (0,-1), (0,0), (0,1), (1,-1), (1,0), (1,1)`;
- il vicino diventa `1` ed entra nei semi della prossima iterazione **solo se
  il byte è `> 0xBE`**, cioè nel 25,39 % dei casi (65 valori su 256). Il
  REPORT riportava erroneamente “~74 %”: 0xBE–0xFF è il 25,4 %, non il 74 %.

Dopo ogni iterazione:

- il seme processato viene marcato con `x = -1`;
- il conteggio attivo viene limitato a 200.000 (i semi in eccesso restano in
  coda ma non vengono processati);
- i semi vivi vengono compattati in testa;
- **il conteggio attivo diventa “sopravvissuti − 1”**: l'ultimo seme della
  coda viene perso a ogni round. È un quirk dell'originale, replicato.

Attenzione all'implementazione: il C tiene un contatore esplicito e il round
successivo accoda i nuovi semi **a quell'indice**, sovrascrivendo il seme
scartato. Nel port i `PackedInt32Array` vanno quindi troncati a
`sopravvissuti − 1` dopo la compattazione: senza il troncamento la coda stale
verrebbe riconteggiata come semi vivi, il loop crescerebbe invece di
restringersi e la mappa risulterebbe diversa dall'originale.

Consumo PRNG col seme default: **2.562.003** estrazioni (non 117.950.463: era
l'effetto del bug della coda stale).

## Flood (`FUN_004117a0`)

Scansione del logico riga per riga; per ogni cella `1` si esegue un flood
8-connesso delle celle dello stesso valore, che diventano `0x80`.

Il flood, per ogni cella estratta dallo stack, esamina il blocco 3×3 attorno
alla cella **incluso il centro** (offset 0), ma con il vincolo
`0 < idx < W*H`. Conseguenze:

- la cella di partenza viene ricollorata come tutte le altre;
- l'indice piatto 0 è escluso: se il componente contiene `(0,0)`, quella cella
  resta `1`. Col seme default il bordo superiore appartiene al primo componente
  percorrendo la scansione, quindi resta **esattamente una cella d'acqua in
  (0,0)**.

`FUN_00410cf0` richiama poi `FUN_004117a0(x, y, 0)` quando il primo flood
restituisce meno di **1500** celle colorate. Il secondo flood legge come target
il valore corrente della cella di partenza (ormai `0x80`) e lo sostituisce con
0: **i componenti piccoli vengono quindi cancellati**, non lasciati solidi.
Il port esegue questa seconda passata; conteggi col seme default:
`{0: 677596, 1: 1, 128: 259501, 129: 960}` dopo i piloni.

## Colore visuale

Per ogni cella: `0xF9` se il logico è `0x80`, altrimenti `0xCD`.
Nella tavolozza di `frames640.bear` (base 0xC0) `0xF9` è `#a76600` (terra
arancione) e `0xCD` è `#000000` (aria nera).

## Dettaglio (`FUN_004118a0`)

Cinque valori:

```
A = rng(200000) * 0.001f    (0x420658 è un float32: 0.0010000000474974513)
B, C, D, E = stesso calcolo
```

Tutti e cinque vengono **memorizzati come float32**. 250.000 iterazioni:

```
mag  = copysign(sqrt(|D*A - E|), A)
newA = B - mag
newB = C - A
x = W/2 + int(newA)
y = H/2 + int(newB)          (troncamento verso zero; ftol vede il valore non arrotondato)
```

Se `0 < x < W`, `0 < y < H` e il logico è 0, il visuale diventa `0xDF`
(`#000069`, blu scuro). Poi `A = float32(newA)`, `B = float32(newB)`.

Emulare l'arrotondamento float32 a ogni passo è indispensabile: con double
puri gli hash divergono. Col seme default si producono **201.893** punti.

## Griglia mini e regioni (`FUN_004108b0`)

Griglia 128×128, indice **column-major** `x*128 + y`, dove
`cols = W/24`, `rows = H/24`.

- una cella vale `0xFF` se nel blocco 23×23 a `(24·bx, 24·by)` esiste almeno
  una cella logica diversa da 0 (la 24ª riga/colonna è esclusa);
- i bordi `x=0`, `x=cols`, `y=0`, `y=rows` sono forzati a `0xFF`;
- ogni cella 0 viene riempita con un id univoco crescente da 1
  (`FUN_00410AB0`); viene restituito l'id della regione più grande, oppure
  `rows` se non esiste alcuna regione.

Quirk del flood mini: se `nx < 1` o `ny < 1` il ciclo `break` interrompe il
resto della riga (non un semplice `continue`); per `cx = 1` il vicino `x+1`
viene saltato.

## Piazzamento piattaforme (`FUN_00411110(3)`)

Tre piattaforme. Candidato:

```
x = rng(W - 0x72) + 0x32
y = rng(H - 0x72) + 0x32
```

Accettato se `mini[(y-32)/24 + ((x+32)/24)*128] == region_id` (divisioni
intere). Un contatore condiviso consente 1001 tentativi totali; dopo, i
candidati vengono accettati alla cieca.

Poi:

- serve un quadrato 64×64 tutto a logico 0 (contatore condiviso, cap 3000);
- `y` scende riga per riga finché la riga contiene almeno una cella `0x80`
  (si rinuncia se `y > H-12` o contatore > 3000);
- se esiste già una piattaforma, la distanza euclidea (`FUN_0040c4c0`, con
  `pow(d,2.0)` e `ftol`) dalla **sola ultima piazzata** deve essere `>= 150`.
  Il ciclo originale sovrascrive la variabile a ogni confronto: non vengono
  controllate tutte le piattaforme, solo l'ultima;
- vengono dipinte 5 righe × 64 colonne: logico `0x81`, visuale
  `0xE3 + riga` (`0xE3..#E7`, grigi da `#d7d7d7` a `#a2a2a2`);
- alla riga `y+5` si contano le celle non nulle in tre strisce larghe 21:
  sinistra `x..x+20`, centro `x+21..x+41`, destra `x+42..x+62`;
- si sondano i piloni in `(x+12, y+5, dir 0)`, `(x+52, y+5, dir 0)`,
  `(x+32, y+5, dir -1)`, `(x+32, y+5, dir +1)`;
- si dipingono i piloni secondo la logica decompilata:
  - se il pilone sinistro è più corto di 0x20 → dipingi sinistro;
  - se il pilone destro è più corto di 0x20 → dipingi destro;
  - se sinistra e centro sono vuoti e destra non lo è e il pilone destro
    è più corto di 0x40 → dipingi il pilone destro obliquo;
  - se destra e centro sono vuoti, sinistra non lo è e il pilone sinistro è
    più corto di 0x40 → dipingi il pilone sinistro obliquo;
- si registra `(x, y)` e si azzera il contatore ausiliario.

Col seme default, in ordine di piazzamento:
`(385,494)`, `(952,612)`, `(679,608)`.

## Piloni (`FUN_00411560`)

Per righe successive verso il basso, banda `x-|dir|-2 .. x+|dir|+2` inclusa.
Ogni cella logica 0 viene dipinta `0x80`; la tonalità parte da `base-0x16`
con `base` da 4 a 0 (`0xEE..#0xEA`, da `#444444` a `#7a7a7a`), scende di 2 a
sinistra di `x` e sale di 2 da `x` in poi, mascherata a un byte. Il pilone si
ferma alla prima riga in cui la banda non contiene più celle vuote; viene
restituito il numero di righe disegnate. Le sonde di misura usano la stessa
funzione con `paint = 0`.

## Scansione piattaforme (`FUN_00411640`)

Cerca sequenze orizzontali di `0x81` e produce `{x_start, x_end, y, height,
width}`. È la stessa scansione usata da `LevelMapService.find_platforms()`.

## Fidelity e prestazioni

Il port GDScript (`FractalLevelGenerator`) riproduce il generatore bit per
bit. Col seme default:

| grandezza | valore |
|-----------|--------|
| dimensioni | 1342 × 699 |
| semi iniziali | 40.842 (+22 casuali) |
| estrazioni PRNG | 2.562.003 |
| componenti flood | 13 |
| punti di dettaglio | 201.893 |
| SHA-256 logico | `db88215a9a822798b4cc75a8c6b97f5e8b6666726cdd989479f718be95667dd3` |
| SHA-256 visuale | `8f546a5093ea95b30001ee2c67689af48ed3df2eeb2438a9a80ff1dd240c08bd` |

In GDScript la generazione completa richiede circa **0,8 s** (785 ms nella
misura headless). Le mappe del seme default restano asset precompilati
(`levelm09.png` logica L8, `level09.png` visuale RGB), prodotti da
`tools/generate_level09.gd`, ma la generazione è ormai abbastanza rapida da
poter essere eseguita all'avvio partita. Il generatore alimenta comunque la
futura immissione del seme con F11.

## Spawn

Convenzione del progetto, identica al binario (`FUN_00411640` salva
`x` = centro della run, `y` = riga superiore `- 8`): per il livello 09
`(417,486)`, `(711,600)`, `(984,604)`, nell'ordine della scansione. Per le
mappe generate da un seme personalizzato `ArenaController._generated_spawns()`
usa lo stesso `- 8` sui risultati di `FUN_00411640`.

## Immissione del seme (F11)

Nel WndProc, WM_KEYDOWN con `wParam == 0x7A` (F11) salta a `0x403DD3`, che
inverte il flag `0x468714` **solo nello stato 3** (selezione livello).
Non è richiesto che sia selezionato il livello 09 per il toggle, ma la riga e
l'editor funzionano solo con `DAT_00422050 == 9`.

Nello stato 3 con flag attivo e livello 09 (`0x40E880`):

- tasti `0x30..0x39`: `seed = digit + seed*10` in aritmetica a 32 bit; il
  digit è ignorato se `seed > 0x19999999` (guardia dell'originale; con
  `seed == 0x19999999` e digit 9 il risultato comunque va in wrap a 3);
- Backspace (`8`) o `0x9F`: `seed /= 10`, con decremento del cursore
  `0x4686B4`;
- la riga `Fractal Seed = %u` (stringa a `0x425EC8`) è disegnata a
  `y = DAT_00468710 + 0xBA`, cioè 186 px sotto il bordo superiore
  dell'anteprima (subito sotto l'immagine), con `x = 323 - 2.5 * len`, usando
  `FUN_0040A540` con `scale=1, spacing=1, color5=0, color6=0xC, color7=0xC`.
  Nella tavolozza di `levelsMenu.bear` gli indici 0 e 0xC sono `#000000` e
  `#cdcedd`: testo nero con ombra chiara;
- il testo è ridisegnato a ogni tasto; senza flag o senza livello 09 la
  schermata resta quella normale.

All'avvio partita (`0x40E646`):

```
if (flag F11)  PRNG_state = typed_seed;
saved_seed = PRNG_state;
if (PRNG_state == 0) PRNG_state = 0x2dcd74e7;
```

Quindi un seme azzerato torna al default; il seme salvato conserva il valore
digitato (0 resta 0). Se il flag è spento, l'originale parte dallo stato PRNG
corrente — che è cambiato durante la generazione precedente — e quindi
rigenera una mappa diversa a ogni partita.

Nel port:

- `FractalSeedService` riproduce flag, seed digitato, guardia e backspace;
- la level select mostra la riga solo con F11 attivo e livello 09;
- seme default (o F11 spento): si usano gli asset precompilati;
- seme personalizzato: `MainGameController` genera le mappe in un
  `Thread` con schermata di stato e passa il generatore ad
  `ArenaController.generator_override`, che costruisce mappa logica,
  texture visuale, piattaforme e spawn in memoria. La generazione dura
  meno di un secondo in GDScript (vedi sopra), quindi la schermata di stato
  è quasi sempre un lampo;
- deviazione consapevole: con F11 spento il port mantiene la mappa baked del
  seme default invece di rigenerare a ogni partita.
