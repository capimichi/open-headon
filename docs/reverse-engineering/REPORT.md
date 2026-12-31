# HEAD-ON 1.1a — reverse engineering

## Esito e perimetro

Analisi del pacchetto locale composto da `Head-On.exe`, `Head-On.htm` e `gameData`. Il gioco è **HEAD-ON 1.1a RETAIL, Full Version**, di Bjørn Bæverfjord e Øyvind Mørk / Headstrong Software.

Sono stati recuperati:

- architettura nativa, dipendenze e stato principale del programma;
- pseudocodice di tutte le funzioni riconosciute da Ghidra;
- 41 immagini BEAR3 in PNG, comprese mappe logiche e miniature;
- 25 effetti sonori BEAR in WAV;
- 7 campioni PCM dalla libreria DLS della musica;
- configurazione, controlli, nomi e 20 high score;
- regole principali di fisica, combattimento, punteggio, respawn e generazione procedurale.

Identità dell'eseguibile: SHA-256 `d05aee212a6f5bd92f144af5824697b65b2e0550f4a9ada62845b78fcd4c3bca`, 180224 byte. Il timestamp PE è 27 luglio 2004; le stringhe interne riportano copyright 1999–2003.

## 1. Architettura tecnica

`Head-On.exe` è un PE32 x86 nativo per Windows, GUI, image base `0x400000`, entry point `0x416627`, quattro sezioni e simboli rimossi. Non è .NET, non è un gioco HTML e non risulta impacchettato. La CRT Microsoft è collegata staticamente; import e runtime sono coerenti con Visual C++ 6.0.

Dipendenze osservate:

- DirectDraw: video a 8 bit con tavolozza, superfici e flipping;
- DirectInput 5: tastiera e controller;
- DirectSound: effetti;
- DirectMusic tramite COM: musica;
- Kernel32, User32 e Ole32.

Non ci sono import di rete. Il README dichiara che il gioco non usa il registry e scrive solo nella propria directory; il codice conferma accessi a configurazione, log e screenshot locali. `FindWindowA` impedisce una seconda istanza e riporta in primo piano quella esistente.

Il rendering di base è 640×480. Sono supportati split verticale/orizzontale e DualHead su due monitor. Le navi usano sprite 24×24 e 64 orientamenti, con passo angolare di 5,625°.

Ghidra ha inventariato 460 procedure inclusi thunk esterni e 521 stringhe definite. `all-decompiled.c` contiene 378 corpi interni; una funzione CRT a `0x414762` non è decompilata per un errore di varnode sovrapposti. Questo non blocca le funzioni del gioco.

## 2. Stati e inizializzazione

La macchina a stati principale è nel loop a `0x401000`:

| Valore | Stato | Funzione |
|---:|---|---|
| 1 | splash | `0x40eff0` |
| 2 | menu principale | `0x40fd90` |
| 3 | scelta livello | `0x40e180` |
| 4 | partita | loop in `0x401000` |
| 5 | game over | `0x4101a0` |
| 6 | opzioni | `0x40f390` |
| 7 | high score | `0x40eab0` |

L'inizializzazione a `0x407e80` crea buffer di livello, video, audio, DirectMusic e input, legge la configurazione e carica sprite e font. Il menu consente 1/2 giocatori, GET/WAR, opzioni, avvio, high score e uscita.

Il frame time usa `QueryPerformanceCounter`. Il passo logico è `dt = 72 / millisecondi`; durate inferiori a 10 ms sono portate a 10 ms. A 60 fps `dt` è quindi circa 1,2. Gravità e attrito generali sono rispettivamente `0,008 * dt` e `1 - 0,01 * dt`; la spinta della nave usa `0,04 * dt`. La rotazione normale è 3° per unità di tempo.

## 3. Regole di gioco

Ogni nave inizia con:

- 4 vite;
- scudo 65535;
- carburante 65535;
- munizioni Gun 65535;
- munizioni Special 65535;
- Gun 1 e Special 1 selezionati;
- angolo iniziale 180°;
- punteggio zero.

Atterraggio sulle piattaforme con orientamento e velocità adeguati ricarica le risorse. Le collisioni usano la sprite mask 24×24 e la mappa logica, non una geometria poligonale separata. Gli urti restituiscono velocità con coefficiente -0,5 e possono danneggiare lo scudo. L'acqua introduce attrito e bolle; gli effetti hanno pool generalmente limitati a 1500 elementi.

### GET

Disponibile in 1 o 2 giocatori. Una stella “GET ME!” appare in un'area libera 48×48; raccoglierla dà 100 punti e ne genera un'altra. Non ci sono punti per colpire o eliminare l'avversario. Il timer parte da 65535 e cala di `9,1 * dt`, con visualizzazione in secondi; la durata effettiva è circa 100 secondi, coerente con i 99 secondi mostrati dal gioco/README.

### WAR

Solo 2 giocatori. Un colpo Gun su un avversario dà 1 punto al proprietario; un'eliminazione dà 250 punti all'altro giocatore e consuma una vita. La partita termina quando un giocatore esaurisce le vite e conclude il tempo di respawn. Il giocatore in vantaggio riceve un moltiplicatore di danno 1,15, contro 1,0 dell'altro: è una forma di bilanciamento dinamico.

### Armi

| Selezione | Comportamento recuperato | Costo/cadence |
|---|---|---|
| Gun 1 | un proiettile diretto, velocità 15 | 300, cooldown 4 |
| Gun 2 | un proiettile più lento, velocità 7, lato alternato | 300, cooldown 4 |
| Gun 3 | raffica di tre proiettili | 900, cooldown 12 |
| Gun 4 | un proiettile con dispersione casuale | 300, cooldown 4 |
| Special 1 | bomba a frammentazione: al termine genera shrapnel e proiettili radiali | 13107 |
| Special 2 | missile con homing verso una nave attiva | 13107 |
| Special 3 | shockwave: spinge senza danno diretto | 13107 |
| Special 4 | boost: aggiunge 4 alle componenti di velocità ed emette 100 particelle | 13107 |

I proiettili Gun subiscono gravità pari a `0,016 * dt` e trasferiscono il 10% della propria velocità alla nave colpita. Il danno base verificato in assembly è 1200, moltiplicato per il fattore di bilanciamento. Le risorse Special permettono cinque utilizzi completi (`5 × 13107 = 65535`).

La selezione avviene da docked: Special apre/cambia categoria, sinistra/destra cambia la variante da 1 a 4. Pausa con Esc; Y/Gun conferma l'uscita, N/altro tasto riprende. F12 salva `Head-On %02d.bmp`.

## 4. Mappe e livelli

Ogni scenario fisso combina:

- `levelNN.bear`: grafica e tavolozza;
- `levelmNN.bear`: collisioni e materiale, stesse dimensioni;
- `levelNNt.bear`: miniature per il menu.

| N. | Nome mostrato | Dimensioni |
|---:|---|---|
| 00 | Arctic Conflict | 1480×677 |
| 01 | Aquatic Adventure | 1605×638 |
| 02 | Angst | 819×1028 |
| 03 | Blue Dream | 876×1198 |
| 04 | Enemy Mine | 1280×890 |
| 05 | Dismal Sport | 1230×731 |
| 06 | New York | 758×825 |
| 07 | Bomb Shelter | 1300×824 |
| 08 | Free Enterprise | 1056×800 |
| 09 | Fractal Frenzy | procedurale, entro la risoluzione configurata |

Codici della mappa logica confermati:

| Codice | Significato |
|---:|---|
| `0x00` | spazio libero |
| `0x01` | acqua |
| `0x40` | primo piano: occulta la nave ma non è solido |
| `0x41` | acqua/cascata generata nella grafica |
| `0x80` | terreno solido |
| `0x81`–`0x83` | piattaforme e loro parti |
| `0x84` | materiale reattivo: 50 impatti accumulati producono un'esplosione |
| `0xf0`/`0xf1` | marker dinamici delle due navi |

Il codice cerca sequenze `0x81` per trovare le piattaforme e sceglie punti di respawn liberi. Se mancano piattaforme, ne genera tre. Le posizioni vengono nuovamente randomizzate al respawn.

### Fractal Frenzy

`0x410cf0` crea il terreno con semi sui bordi e semi casuali, 145 iterazioni di crescita e probabilità di espansione circa 74%. Le regioni vuote piccole vengono riempite tramite flood fill; vengono poi create le piattaforme. `0x4118a0` aggiunge dettagli frattali alla grafica. F11 nel menu permette di vedere/inserire il seed; il seed zero viene sostituito con `0x2dcd74e7`.

Il PRNG di gioco a `0x4086f0` è:

```text
seed = seed - rotate_right_32(seed, 7)   modulo 2^32
```

`0x40b580` lo usa per intervalli casuali. Un secondo PRNG, ereditato dalla CRT, inizializza il seed dai dati temporali.

## 5. Formato BEAR3 grafico

Decoder: `decode_bear.py`. Tutte le 41 immagini arrivano esattamente a `larghezza × altezza` pixel e consumano tutti i byte dei rispettivi file.

Header di 16 byte:

| Offset | Tipo | Contenuto |
|---:|---|---|
| 0 | 9 byte | `BEAR3zzzz` |
| 9 | u8 | T: 1 = tavolozza inclusa, 2 = tavolozza esterna/condivisa |
| 10 | u8 | C, sempre 1 nei file forniti; semantica non dimostrata |
| 11 | u16 LE | larghezza |
| 13 | u16 LE | altezza |
| 15 | u8 | numero colori meno uno; `Z = valore + 1` |
| 16 | variabile | Z triple RGB se T=1, poi RLE |

RLE:

- byte `< Z`: nuovo indice, emesso una volta;
- byte `>= Z`: ripete il valore precedente `byte - Z + 1` volte;
- il valore iniziale è zero.

Il pitch P e l'offset tavolozza O non sono nell'header: sono argomenti del chiamante. Esempi: sprite O=192, miniature O=128, frame O=192.

Esempio:

```bash
python3 analysis/decode_bear.py gameData/Gfx/level07.bear analysis/decoded-gfx/level07.png
```

Le immagini T2 sono state esportate con una tavolozza di visualizzazione; i loro indici, che costituiscono il dato logico, sono esatti.

## 6. Formato BEAR sonoro

Decoder: `decode_sound_bear.py`. Non esiste un header: ogni byte è un delta con segno.

```text
accumulatore = 0
per ogni byte:
    delta = byte & 0x7f
    accumulatore += delta se bit 7 = 0, altrimenti -= delta
    pcm16 = ((accumulatore ^ 0x80) << 8) & 0xffff
```

Il buffer DirectSound è PCM signed 16-bit, mono, 22050 Hz. I 25 WAV sono stati riletti con il modulo `wave`; un controllo `ffprobe` conferma `pcm_s16le`, 22050 Hz, mono.

La musica usa invece formati Microsoft standard:

- `noControl2.sgt`: RIFF `DMSG`, segmento DirectMusic “No control 2”, soggetto “HEAD-ON - Menu”;
- `noControl.dls`: RIFF DLS “No Control”, 7 strumenti e 7 campioni PCM 8-bit mono a 8287 Hz.

I campioni sono in `decoded-snd/dls`. La partitura DirectMusic non è stata convertita in MIDI; questa è una parte non ricostruita, non un file mancante.

## 7. Configurazione e high score

Decoder: `decode_config.py`. `head-on.cfg` è lungo 957 byte (`0x3bd`):

| Offset | Dimensione | Contenuto |
|---:|---:|---|
| `0x000` | 200 | due blocchi controlli da 100 byte |
| `0x0c8` | 1 | sound, `0xff` = attivo |
| `0x0c9` | 1 | numero giocatori |
| `0x0ca` | 1 | modalità, `0xff` = WAR |
| `0x0cb` | 1 | DualHead |
| `0x0cc` | 1 | music, `0xff` = attivo |
| `0x0cd` | 80 | 20 punteggi u32 LE offuscati |
| `0x11d` | 640 | 20 nomi da 32 byte offuscati |
| `0x39d` | 32 | due nomi giocatore da 16 byte |

Ogni blocco controlli contiene cinque codici DirectInput nell'ordine thrust, gun, special, left, right, seguiti da cinque GUID di 16 byte nello stesso ordine. I GUID permettono di riassociare i controller.

Punteggi e nomi sono XORati con il PRNG precedente, seed `0x9ad85`: una chiamata per punteggio (`& 0xffff`) e una per ogni byte del nome. Non è crittografia. Le prime 10 entry formano la classifica primaria/GET; le seconde 10 sono per WAR a due giocatori.

Controlli predefiniti recuperati:

| Azione | Player 1 | Player 2 |
|---|---|---|
| thrust | W | freccia su |
| left | A | freccia sinistra |
| right | D | freccia destra |
| gun | Ctrl sinistro | keypad 0 |
| special | S | keypad 5 |

La configurazione fornita usa invece Shift sinistro per Gun 1, Shift destro per Gun 2 e freccia giù per Special 2. Il risultato completo, inclusi punteggi e GUID, è in `config-decoded.json`.

## 8. Mappa delle funzioni principali

Gli identificatori originali sono persi; i nomi descrittivi seguenti sono assegnazioni dell'analisi.

| Indirizzo | Ruolo |
|---|---|
| `0x401000` | inizializzazione WinMain e loop/stati |
| `0x405010` | aggiornamento proiettili speciali/particelle |
| `0x405ab0` | proiettili, collisioni, danno e punti per hit |
| `0x4060a0` | bolle |
| `0x406400` | scie, shrapnel e detriti |
| `0x407600` | caricamento scenario e acqua |
| `0x4079b0` | decoder BEAR3 |
| `0x407e80` | inizializzazione generale |
| `0x408c10` | creazione buffer DirectSound |
| `0x409360` | burst della bomba a frammentazione |
| `0x4095c0` | esplosione |
| `0x4096f0` | shockwave |
| `0x409a10` | HUD, vite, punteggi e timer |
| `0x40b660` | reset delle navi |
| `0x40b820` | fisica, docking e collisioni |
| `0x40c4f0` | scrittura configurazione |
| `0x40c7d0` | lettura configurazione |
| `0x40e180` | menu livelli e avvio partita |
| `0x40eab0` | inserimento high score |
| `0x40f390` | opzioni e remapping |
| `0x40fd90` | menu principale |
| `0x4101a0` | game over |
| `0x4105c0` | spawn/respawn |
| `0x410cf0` | crescita del livello frattale |
| `0x411110` | posizionamento piattaforme |
| `0x411640` | ricerca piattaforme |
| `0x411bf0` | decoder audio BEAR |
| `0x412dd0` | disegno classifiche |

## 9. Verifica e limiti

Verifiche completate:

- inventario PE, import e risorse;
- analisi Ghidra completa e dump del pseudocodice;
- decodifica di tutti i 41 BEAR grafici, senza trailing byte;
- decodifica e rilettura di tutti i 25 effetti WAV;
- estrazione dei 7 campioni DLS;
- decodifica dell'intera configurazione da 957 byte;
- controllo visivo di menu, livelli, miniature, mappe e sprite;
- avvio in una copia isolata sotto Wine, senza modificare i file originali.

Il runtime Wine carica configurazione, sprite ed effetti, ma `SetDisplayMode` fallisce con `DDERR_UNSUPPORTED` sia su Xvfb a 24 bit sia a 8 bit. Non è quindi stata verificata dinamicamente una partita completa in questo ambiente. Il log storico incluso documenta invece una sessione funzionante su Windows nel 2022.

Il pseudocodice Ghidra non è il sorgente C++ originale. In particolare alcune espressioni x87 appaiono come `__ftol()` senza argomento; i valori numerici citati come esatti nel rapporto sono stati controllati nei dati o nell'assembly. Nomi di variabili e funzioni restano ricostruzioni semantiche.

Per un porting occorre gestire i nomi con maiuscole incoerenti (`Levelm05.bear`, `getit.bear`, `shipHitPLatform.bear`): Windows è case-insensitive, un nuovo runtime su Linux non deve esserlo per forza. I loader originali assumono asset fidati; una reimplementazione dovrebbe aggiungere limiti e controlli di overflow.

## 10. Evidenze REA principali

| Evidenza | Contenuto |
|---|---|
| `ev_b3a5beb0e121381a967cd1271da8e62b8c6e06018ed038cdf6bb3638aba26328` | overview Ghidra |
| `ev_a286f9e8cf3aea343a3bb88d16898c70e57aa5b33c35ba81323d018f1c7ea867` | pseudocodice ReadBEAR3 |
| `ev_b60a3d43d725055862a8de9ee557e998e4db0e0598d47b4cfba8af5c47ea229c` | riferimenti LoadSoundBear |
| `ev_61499d5eb9745d266f37f9046161a140b7fc74053cdb5975442048f69bb460bd` | riferimenti readConfig |
| `ev_3141a557dde26297946fbcd95ed7501556ab7de9bfb8895c34cd3a089bb28c69` | funzione proiettili |
| `ev_4e760c0b324b35f5ae6e8fc064ccdbd76bbc3984f8941d0593567700c94c826a` | generazione frattale |
| `ev_17e74a98df0b7ef8d8382b0ba72b07d2720897df3b64b72ff86334b6fbeb0f1b` | posizionamento piattaforme |
| `ev_b929afe207c2d93b3c83ae03d97773bff603b9e5dc20e24188b66e7df588aff3` | spawn |
| `ev_8f546441c1f83f1a483ab8cb3a7445c8955a79f47298bce86532d6a87547f52e` | esplosione |
| `ev_23700188df3990774fb96bdcacf9b81fa9b91cc09235601c6d26f3212c6b5153` | risorse PE |

## 11. File prodotti

- `REPORT.md`: questo rapporto;
- `all-decompiled.c`: pseudocodice completo esportato;
- `function-index.tsv`: indice indirizzo/funzione;
- `decode_bear.py`, `decode_sound_bear.py`, `decode_config.py`: decoder rieseguibili;
- `decoded-gfx/`: 41 PNG e contact sheet;
- `decoded-snd/`: 25 WAV effetti e 7 WAV DLS;
- `config-decoded.json`: configurazione leggibile;
- `gfx-decode-report.json`, `sound-decode-report.json`, `dls-extract-report.json`: esiti macchina-leggibili;
- `rea-*.json`, `trace-*.json`: evidenze degli strumenti;
- `exe-objdump.asm`, `exe-strings-*`: disassembly e stringhe;
- `runtime-screen*.png`, `runtime-log.utf8.txt`: esito del tentativo runtime.
