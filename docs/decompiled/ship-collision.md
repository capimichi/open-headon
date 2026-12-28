# Collisione tra le navi

Fonte: `FUN_0040b820`, secondo passaggio (`0x40c2d8`–`0x40c495`), più
`FUN_0040b350`/`FUN_0040b410` (salvataggio e ripristino della mappa).

## Meccanica

Il primo passaggio della funzione gestisce terreno, piattaforme e aggancio.
Poi, per ogni nave viva (timer di respawn `0x43be3c == 0`):

1. Salva la mappa sotto la sagoma della nave (`FUN_0040b350`).
2. Per ogni pixel opaco della maschera 24×24 (angolo in alto a sinistra
   `(int(x) − 12, int(y) − 12)`) legge il byte della mappa:
   - se è `> 0x7f` segna collisione e ricorda il codice;
   - scrive nella cella il marcatore della nave: `0xf0` per la nave 0,
     `0xf1` per la nave 1.
3. Se c'è stata collisione:
   - inverte `vx` e `vy` della nave stessa (`fchs` su `0x43be24`/`0x43be28`);
   - inverte `vx` e `vy` dell'altra nave letta dal marcatore
     (`0xf0` → nave 0, `0xf1` → nave 1);
   - se il codice colpito è `>= 0xf0` (cioè una nave, non un muro), entrambe le
     navi perdono `4096 * moltiplicatore` di scudo. Il moltiplicatore è quello
     del bilanciamento WAR della nave colpita:
     `[0x43ba20 + codice*4]` con codice `0xf0`/`0xf1` finisce su
     `0x43bde0`/`0x43bde4` (1.0 o 1.15).
4. La mappa viene ripristinata (`FUN_0040b410`) dopo il disegno: i marcatori
   `0xf0/0xf1` esistono solo per questo passaggio.

Note:

- Gli urti con i muri sono già risolti dal primo passaggio, quindi in pratica i
  marcatori trovati sono sempre le altre navi.
- La rilevazione avviene sulla nave con indice più alto del ciclo (la seconda
  scritta sovrascrive la prima): è per questo che l'inversione viene applicata
  a entrambe.
- Le navi agganciate sono vive e partecipano; la loro velocità è zero, quindi
  l'inversione non cambia nulla, ma lo scudo può calare (la ricarica lo compensa).

## Parametri

| Costante | Valore | Uso |
| --- | --- | --- |
| `0x420700` | `-4096.0` | danno scudo per contatto nave-nave |
| `0x43bde0` | 1.0 / 1.15 | moltiplicatore WAR della nave 1 |
| `0x43bde4` | 1.0 / 1.15 | moltiplicatore WAR della nave 2 |

## Port nel progetto

Implementato in `ShipController._resolve_ship_contact()`:
sovrapposizione diretta delle maschere delle due navi (equivalente ai marcatori
in mappa), inversione delle velocità e `4096` di danno scudo a testa, con il
moltiplicatore applicato da `apply_damage()`. Il prodotto è **troncato**
(`__ftol` a `0x414434`), come tutti i danni: `4096 * 1.15` costa 4710, non
4710.4. Regressione: `tools/test_ship_collision.tscn`. Il quadro completo dei
danni è in [`damage.md`](damage.md).
