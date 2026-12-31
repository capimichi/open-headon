# Documentazione del reverse engineering

Una scheda per ogni meccanica decodificata dal binario `Head-On.exe` 1.1a.
Servono a non ridecompilare tutto ogni volta: qui c'è solo ciò che è stato
verificato, con gli indirizzi e le costanti usate.

- [Menu principale](decompiled/main-menu.md) — `FUN_0040fd90`, voci e cursore, strisce `mainMenu2`, marcatore e sfumatura.
- [Options](decompiled/options.md) — `FUN_0040f390` (stato 6): timbri, strisce MUSIC/SPLIT/DUALHEAD, rimappatura dei tasti, `head-on.cfg`.
- [Scelta livello](decompiled/level-select.md) — `FUN_0040e180`, anteprima a `(224,180)`, cursore 15/16, limiti dell'elenco e riga del seme F11.
- [Vita dei proiettili](decompiled/bullet-life.md) — nessun timer, "Runaway Bullet" fuori mappa, colpi anche sul proprietario.
- [Armi principali](decompiled/guns.md) — quantizzatore a troncamento, musi 15/7/12/15 px, Gun 2 che alterna ±70°, ali della Gun 3 e spread della Gun 4.
- [Collisione nave-nave](decompiled/ship-collision.md) — `FUN_0040b820`, secondo passaggio.
- [Danni](decompiled/damage.md) — inventario completo: proiettili 1200, muri 12000/unità + 4096, contatto nave-nave, bird dello speciale 1, stato fuori controllo e troncamento `__ftol`.
- [Cambio armi da agganciati](decompiled/docked-weapon-selection.md) — `FUN_00401000`, ramo input.
- [Respawn e aggancio](decompiled/respawn-and-docking.md) — timer 180 unità, piattaforme, ricarica; spawn iniziale e respawn a `riga − 8`.
- [Livello 09 frattale](decompiled/level09-fractal.md) — PRNG `seed -= ror32(seed,7)`, crescita, flood, piattaforme, immissione del seme.
- [Metadati dei livelli](decompiled/level-metadata.md) — campi derivati da `levelmNN.png`, spawn curati, tool di rigenerazione.
- [Flusso del propulsore](decompiled/thruster-flow.md) — `FUN_00406400`, spinta sui veicoli.
- [Bomba a frammentazione](decompiled/frag-bomb.md) — timer 43 tick, 250 shard e nube di puff.
- [Special armi](decompiled/specials.md) — homing che insegue la nave più vicina (anche lo sparatore) e raffica di 100 proiettili, onda, boost e piuma che spinge.
- [Foglio sprite e font bitmap](decompiled/sprites-sheet.md) — tabella glifi `0x420170`, blitter `FUN_0040a540`, stella a 8 frame.
- [Formato del file di configurazione](config-format.md) — `user://head-on.json`, modelli, regole di merge, validatore (schema non decodificato dal binario).

## Novità (non ricavate dal binario)

- [Multiplayer online — note di progetto](novita-multiplayer.md) — WAR 1v1 online: decisioni, architettura, protocollo server/canale/snapshot/eventi, replica del guest, UI e limiti (scelte del port, non fatti del binario).
