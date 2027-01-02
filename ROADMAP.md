# Open-HeadOn — Roadmap & Audit

> Snapshot: 2026-12-05. Source of truth for the original game: `docs/reverse-engineering/REPORT.md`
> and `docs/reverse-engineering/all-decompiled.c`. Reference binary: `Head-On.exe` (SHA-256 `d05aee21…`, 180224 bytes).

## Current state

### Works
- Godot 4.7 project boots headless without parse/runtime errors (`godot --headless --path . --quit`).
- Feature-oriented module layout (`core`, `ship`, `combat`, `environment`, `ui`, `match`).
- Splash → main menu → level select → arena flow.
- Ship: 64-orientation sprite, continuous rotation (216°/s), thrust, gravity, air friction,
  docking/takeoff, resource recharge, Guns 1–4 and Specials 1–4, shield/lives, respawn timer.
- Levels 00–08 load from metadata + PNG art; camera limits; vertical split-screen.
- Original bezel HUD frame is rendered and its meters are driven by EventBus signals.
- Match rules: **GET** (star race, 100 s clock, +100) and **WAR** (hit/kill points, 4 lives,
  catch-up 1.15 on the leader), 1P GET, 2P GET, 2P WAR.
- Game-over screen, GET/WAR high-score tables with name entry (in-memory), pause overlay,
  F12 BMP screenshots.
- 1-player mode uses the single bezel layout; WAR is forced to two players.
- All 25 SFX and 41 PNGs from the reverse-engineering pass are present; WAVs are byte-identical.
- `PrngService` implements the original PRNG formula but is currently unused.
- Online multiplayer WAR 1v1 (desktop, our own Go relay server): MULTIPLAYER menu mode,
  host/join with a 5-character room code, lobby, host-authoritative match (60 Hz snapshots +
  events, guest input 1 byte/tick, no prediction), guest replica (interpolation, projectile
  extrapolation with 150 ms cap, visual-only particle pool), MATCH_RESULT / disconnect / Esc
  flows. See `docs/novita-multiplayer.md`; tests `test_net_match`, `test_net_transport`,
  `test_online_ui`, `test_ship_input`, `go test ./...` in `server/`.

### Missing (high level)
- High-score screen fidelity (persistence is done), high-score name entry screen.
- Level 09 “Fractal Frenzy” procedural generator (seed UI, PRNG, 145 growth iterations).
- Weapons are faithful (Phase 3.1); thrust exhaust, underwater bubbles, shrapnel and
  splash pixels use the original pools (Phase 3.2). Remaining: residual trails and
  sprite-sheet effects.
- Engine sound, music, gamepad support (out-of-control and water sounds are wired).
- DualHead / multi-monitor mode.

### Wrong / risky
1. ~~**Physics constants omit the 1.2 dt factor for translation.**~~ **Fixed in Phase 1.**
   One original velocity unit is **72 px/s** (1.2 px per 60 Hz frame), so the
   60 Hz constants are `207.36 px/s²` thrust, `41.472 px/s²` gravity, `0.72 /s` air
   (water `3.6 /s`), rotation `216°/s`; there is **no speed clamp** (terminal fall
   `57.6 px/s`, thrust terminal ≈ `286 px/s`). `test_physics.gd` matches the
   per-frame transcription within 1e-4 and checks that 5 s of thrust exceeds 240 px/s.
2. ~~**Collision geometry is a coarse polygon approximation of the logical map.**~~
   **Fixed in Phase 1.** Collision samples the 24×24 ship mask against `levelmNN`
   (`code > 0x7f` = solid); the JSON is debug-only.
3. ~~**Split-screen layout does not match the bezel cut-outs.**~~ **Fixed in Phase 1.**
   Play fields use the exact bezel rects and frames.
4. ~~**HUD:** `score_updated` is never emitted; no timer; lives are not tied to game over;
   coordinates are hard-coded for the vertical split only.~~ **Fixed in Phases 1–2.**
   Score, lives (WAR `^`, GET `--`) and timer are driven by EventBus per layout.
5. ~~**Ship hit flash resets team tint.**~~ **Fixed in Phase 1.**
6. ~~**Engine sound has no stream** (`ship.tscn` `EngineSound`), so thrust is silent.~~
   Node removed in Phase 1; engine audio deferred to the audio phase.
7. ~~**Weapons:** Guns 2–4 fired the same projectile and specials were simplified.~~
   **Fixed in Phase 3.1** (and completed in 3.2: the frag bomb now spawns its 250 real
   shard bullets). All four guns and the docked selection follow the decoded binary;
   specials spawn fragment/homing/shockwave projectiles or the boost impulse.
   Covered by `tools/test_weapons.tscn`.
8. ~~**Projectile gravity** uses 57.6 px/s²; original is `2*0.008*dt*3600 = 69.12 px/s²`.~~
   **Fixed in Phase 3.1.** Gravity is 69.12 px/s²; there is no ricochet (removed).
9. ~~**`OPTIONS` has no screen yet**~~ **Fixed in Phase 5**: `OptionsScreenController` +
   `options.tscn`. `GAME_OVER` and `HIGH_SCORES` are the Phase 2 Label screens.
10. **Input is remappable (Phase 5):** bindings live in `user://head-on.json` and are
    applied by `ControlsService` at startup and on Options exit; P1 gun defaults to Left
    Shift + Left Ctrl, P2 gun to Right Shift + Num 0, P2 special to Down Arrow + Num 5.
    Godot's InputMap cannot tell Shift/Ctrl/Alt sides apart, so `KeyboardStateService`
    tracks them (reset on focus loss). Gamepad capture is not implemented (model only).
11. **Repo hygiene:** `.gitignore` ignores `*.import` (0 tracked); one `.uid` untracked;
    `Levelm05.png` breaks case-sensitive platforms; unused `test_arena.tscn`,
    `level_solid*.png`, `level_collision_data.json`, `combat/assets/sprites.png`,
    `frames640/frameh640`, `mainMenu2/optionsMenu/highScoreMenu/gameOver/exitLevel/stuck`,
    `PrngService`, and many dead EventBus signals.
12. **Derived data is not reproducible:** `level_metadata.json`, `level_collision_data.json`
    and `level_solid*.png` have no generator script in the repo.
13. **No LICENSE/NOTICE** for the original proprietary assets.

## Guiding principles
- 60 Hz fixed-step simulation with the original per-frame constants; no frame-rate-dependent physics.
- The logical map (`levelmNN.png`) is the single source of truth for collision, water,
  foreground and reactive material.
- 640×480 logical resolution, integer scaling, pixel-perfect bezel and play-field cut-outs.
- One module per concern; UI screens are scenes, not ad-hoc nodes built in code.
- Every derived file has a committed generator (scripts in `tools/`).
- Each phase ends with a headless smoke test and a short manual check.

---

## Phase 0 — Hygiene & baseline (small, do first)

- [ ] Remove `*.import` from `.gitignore`; commit all `.import` files. Keep `.godot/` ignored.
- [ ] Commit every `*.uid`; delete orphan UIDs.
- [x] Rename `src/environment/assets/Levelm05.png` → `levelm05.png` (+ `.import`).
- [x] Delete `src/environment/views/test_arena.tscn` (replaced by `tools/test_arena.tscn`).
- [ ] Decide one source of truth: keep `levelmNN.png`; delete `level_solid*.png` and
      `level_collision_data.json` after Phase 1, or document them as generated caches.
- [ ] Add `LICENSE` (code) and `NOTICE.md` (original assets © Headstrong Software,
      non-commercial preservation).
- [ ] Add `docs/DERIVED_ASSETS.md`: how PNG/WAV assets were decoded and which files were
      transformed (black → transparent, sprite recolour, palette).
- [ ] Add `tools/verify_assets.py` (hash comparison against `decoded-gfx`/`decoded-snd`).
- [ ] Add a CI-friendly smoke command: `godot --headless --path . --quit`.
- **DoD:** clean `git status`, project boots, no asset path breaks.

## Phase 1 — Simulation & collision fidelity (core)

### 1.1 Fixed-step kinematics
- [x] Add a 60 Hz simulation clock (project setting `physics/common/physics_ticks_per_second=60`).
- [x] Implement the original update order per frame:
      `pos += v + a`; `v = friction*v + a`; `a = thrust_dir * (0.04*dt)` when thrusting.
- [x] Constants at 60 Hz: thrust `207.36 px/s²`, gravity `41.472 px/s²`, air friction `0.72 /s`,
      water friction `3.6 /s`, rotation `3.6°/frame` (216°/s), bounce `-0.5`, **no speed clamp**
      (thrust terminal ≈ `286 px/s`, gravity terminal `0.96 px/frame = 57.6 px/s`).
      The thrust axis is quantised by `FUN_0040b330` like the weapons.
- [x] Verify against `all-decompiled.c` lines 118–121, 6474–6483, 6648–6650 and constants
      at `0x4205cc`, `0x420634`, `0x420638`, `0x42063c`, `0x420648`, `0x4206ec`.
- [x] Unit test: simulate 60 steps from rest; assert v and position within 1e-3.

### 1.2 Map-based collision
- [x] Add `LevelMap` service: load `levelmNN.png` as `PackedByteArray`, expose
      `code_at(x,y)`, `is_solid`, `is_water`, `is_foreground`, `is_reactive`, `is_platform`.
- [x] Build the ship mask from the current sprite frame alpha (24×24) and sample it each step,
      exactly like `FUN_0040b820` (`code > 0x7f`).
- [x] Resolve collisions by offsetting out along the recorded mask cell and applying `-0.5`.
- [x] Docking assist on platform impact, matching `FUN_0040b820`: nudge the angle 10°
      toward 180° in the 135–180 and 180–225 bands, snap to 180° within 10°, and zero
      velocity components below 0.5 px/frame (30 px/s). Regression in `test_arena`.
- [x] Impact damage derived exactly from the collision path (`FUN_0040b820`): see §3.3
      for the decoded speed and contact terms.
- [x] Add platform detection from `0x81–0x83` runs at load; keep metadata as a fallback only.
- [x] Delete `CollisionPolygon2D` terrain and perimeter walls once the map collision is active.
- [x] Acceptance: no terrain tunnelling at 288 px/s (boost speed, above the natural
      ~286 px/s thrust terminal); level 08 walls collide.

### 1.3 Water / foreground / reactive
- [x] Water detection (`0x01`, `0x41`), entry/exit sounds, `inToWater`/`outOfWater`, bubbles.
- [x] Foreground layer (`0x40`) drawn above ships; `0x41` is water and goes through the
      water path instead.
- [x] Reactive material (`0x84`): global impact counter; 30 dust puffs per hit and the
      **51st** hit → 350 shrapnel + 100 death-burst shapes (owner 2) + `shipExp` + reset
      (`all-decompiled.c` ~2498, `DAT_00468700`). Regression in `test_weapons.gd`.
- [x] Respawn on real bases: scan 0x81 platforms (`FUN_00411640`), reappear at the platform
      centre (top row − 8 px), skip the base used by the previous spawn (`DAT_00422034`) and
      the one under the other ship, and record the platform code so the docked recharge works
      (`FUN_004105c0`). Only with no usable platform fall back to a 48×48 all-empty area
      (`FUN_00410870`), which leaves the ship in flight. Reset 4 lives/resources.

### 1.4 Layout & HUD
- [x] Replace `HBoxContainer` split with explicit play-field rects from the bezel:
      single `(8,8,624,439)`, vertical `(8,8,308,418)` + `(324,8,308,418)`,
      horizontal `(8,4,624,215)` + `(8,242,624,215)`.
- [x] Select `frames640` / `framev640` / `frameh640` by player count and split mode.
- [x] HUD binds to the active layout; emit `score_updated`; drive lives from state.
- [x] Vertical HUD slot order corrected: `framev640` prints Shield/Gun on the top row and
      Fuel/Special below, unlike the single/horizontal left-to-right order. Regression in
      `test_arena` checks the slot coordinates.
- [x] Timer display and the full game-over flow (Phase 2); `gameOver.png`, high scores,
      pause and continue are implemented.
- [x] Fix tint reset: flash a separate overlay or tween back to the white base
      modulate (the per-player colours now live in the ship texture).
- [x] Remove the silent `EngineSound` node. No engine loop asset exists; engine audio is
      deferred to the audio phase (synthesise or loop a decoded sample).
- **DoD:** layouts, cut-outs, foreground and HUD verified with screenshots; full match feel
      still depends on Phases 2–3 (rules, timer, weapons, audio).

## Phase 2 — Match rules (GET / WAR) — done

- [x] Mode selection: 1P GET, 2P GET, 2P WAR (menu + `players`/`mode` state).
- [x] GET: timer `65535`, decrement `9.1*dt`, display seconds, `tick.wav` each second;
      star spawn in a free 48×48 area, `getit.wav`, +100 points, respawn star.
- [x] WAR: +1 point per gun hit, +250 on kill, life loss, respawn timer; match ends when a
      player has no lives; catch-up damage multiplier `1.15` on the **leader**
      (`0x3f933333`; computed from scores at frame start, before the current hit).
- [x] Game-over state: `gameOver.png`, CONTINUE → high-score entry → menu.
- [x] Pause (Esc): exit confirmation with `exitLevel.png`; resume with N/other key.
- [x] F12 screenshot `Head-On %02d.bmp`.
- [x] Accept both 1P and 2P keyboard schedules (gamepad is Phase 5).
- **DoD:** both modes playable start-to-finish with correct scoring and end conditions.

Implementation notes:
- GET uses `MatchRulesService.timer` in original units: `displayed_seconds = floor(timer/655)`,
  max 100 s, `tick` when the rounded second changes and is below 12; at 0 the match ends.
  The star cycles its 8 frames from `assets/standard/combat/sprites.png` (row y=236) and is picked up
  within 20 px; a new star spawns on the next tick.
- WAR grants one life-kill point even when the killing shot also awards +250; lives start
  at 4; the match ends after the 2 s respawn delay of the last life. 1P WAR is downgraded
  to GET because WAR requires two players.
- High-score tables are in-memory for the session (defaults from the decoded `head-on.cfg`);
  persistence and the original XOR format stay in Phase 5. `HighScoreService` returns the
  1-based rank and trims to 10 entries.
- `main.gd` owns menu/pause/game-over/high-score states; `UiContainer` lives on a
  `CanvasLayer` above the arena layers so the pause overlay is visible. The main menu
  prints the in-flight keys (P1 W/A/D, Left Shift/Ctrl fire, S special; P2 arrows,
  Right Shift/Keypad 0 fire, Down/Keypad 5 special); while docked the gun/special keys
  select weapons instead of firing.
- Playtest fixes: vertical HUD slot swap and platform docking assist (see Phase 1).
- Godot 4.7 has no `Image.save_bmp`, so `main.gd` writes a 24-bit bottom-up BMP directly.
- Visual verification exposed a Phase 1 foreground bug: the `L8` mask made
  `blit_rect_mask` copy every pixel (L8 always reports alpha 1.0), hiding ships and stars.
  The mask is now `LA8`. Regression: `test_maps`, `test_arena`, `test_stress` pass.
- Tests: `tools/test_match.tscn` (rules) and `tools/test_main.tscn` (flow, pause,
  high-score entry) run headless; `tools/visual_phase2.tscn` captures the screens.

## Phase 3 — Weapons & effects

### 3.1 Weapons — **done** (2026-12-10)

Speeds are in dt units (1 unit = 72 px/s at 60 Hz). Ordinary bullets use the 64-step
quantised angle from `FUN_0040b330`; Gun 4 adds its spread to the raw angle.

- [x] Gun 1: muzzle 15 px, 4 units/tick, cost 300, cooldown 4 frames.
- [x] Gun 2: muzzle 7 px **along `quantize(angle ± 70°)`, alternating from +70 on the
      first shot**, 4 units/tick along `quantize(angle)`, cost 300, cooldown 4
      (see [`docs/decompiled/guns.md`](docs/decompiled/guns.md)).
- [x] Gun 3: 3 bullets, cost 900, cooldown 12 units (~10 frames); centre 12 px at
      4.3 units/tick, wings 7 px at `quantize(angle ± 70°)` and aimed ±3°.
- [x] Gun 4: muzzle 15 px, cost 300, cooldown 4; spread `(rand(255)-rand(255))*0.025°`.
- [x] Projectiles: gravity `2*0.008*dt = 69.12 px/s²`, 10 % velocity transfer, damage
      1200 × multiplier. No ricochet; bullets die on solid cells.
- [x] Special 1: fragmentation (cost 13107, cooldown 180 units, 4 units/tick, immediate
      burst into 250 real bullets: 150 slow random shards plus a 100-bullet ring at
      π units/tick, via `FUN_00409360`).
- [x] Special 2: homing missile (13107, 3 units/tick, starts steering after ~0.72 s at
      1.3*dt per axis). It targets the **nearest ship including the shooter** (dead
      ships count 99999) and does **no direct damage**: the impact releases 100 real
      bullets plus 50 exhaust puffs (see [`docs/decompiled/specials.md`](docs/decompiled/specials.md)).
- [x] Special 3: shockwave (13107, 4 units/tick, detonates after ~0.6 s). **No damage
      radius**: `FUN_004096f0` plays S3_2 and spawns 350 exhaust-pool puffs (386..450
      px/s) with the caller's base velocity — the timer passes 25 % of the bird
      velocity, a hit on any cell ≥ 0x80 passes zero, and a burst point exactly on a
      solid cell produces nothing at all. Only those puffs can move a ship
      (velocity/30 apiece); shields are never touched
      (see [`docs/decompiled/specials.md`](docs/decompiled/specials.md)).
- [x] Special 4: boost `+4` units/tick along the facing axis (288 px/s); 100 particles
      are deferred to 3.2. No speed clamp in the physics service any more, so the boost
      is not capped at 240 px/s.
- [x] Docked weapon selection: Gun cycles mode 0→1→2→3 (24-unit cooldown), Left/Right
      changes the gun/special variant, takeoff resets the mode.
- [x] Regression: `tools/test_weapons.tscn` (48 assertions: muzzles, costs, cooldowns,
      Gun 3 geometry, special kinds/radii/homing, boost, docked selection).

### 3.2 Effects — exhaust/bubbles/shrapnel **done** (2026-12-11)

Values re-read from `FUN_00401000` (emission), `FUN_00406400` (particles) and
`FUN_004060a0` (bubbles); `.rdata` constants 0x420610 = 3.0 units/tick,
0x4205cc = ±0.04°, 0x4206bc = −10.0, 0x4206b0 = 0.1.

- [x] **Shared pool** (`src/combat/views/particle_pool.gd`, `ParticlePool`): two
      1500-entry pools (7-float exhaust, 5-float bubbles), one per arena, created in
      `ArenaController.load_level` and handed to each ship. The fixed `Line2D` flame and
      the `CPUParticles2D` bubble placeholder were removed from `ship.tscn`/`ship_view.gd`.
- [x] **Emission:** 1 puff while thrusting, plus +2/+2/+3 when one shared `rand(255)` roll
      is under 192/128/64 (≈4.25 puffs/frame at full thrust); offset `6 + rand(4)` px
      behind the raw axis. The map code under the puff picks the branch: `0x00` exhaust,
      `0x01` bubble, anything else nothing.
- [x] **Exhaust velocity:** ship velocity + 3 units/tick (216 px/s) along the quantised
      angle + `(rand(255)−rand(255))*0.04°` + 180° (±10.16° spread). Initial type
      `0xc0 + rand(63)`; the high nibble indexes a 16-step colour ramp; one 1×1 pixel.
- [x] **Exhaust update:** integer positions; type −= 10*dt (12/frame); death at ≤ 0 with
      a 2 % revive to `0xff`; water kills; solid/reactive stick (zero velocity, +0x40);
      platforms bounce `vy = int(vy * −0.25)` and die below 0.1 units.
- [x] **Bubbles:** emitted on water cells instead of exhaust, at one tenth of the exhaust
      velocity; ×0.99 damping per frame, `dt*0.008` units/tick per frame of buoyancy
      (34.56 px/s²), ±1 px x jitter and ±0.0005 units y jitter; pop outside water.
      (The earlier ×0.012/41.472 decode was wrong: `0x42208c = 0.99`,
      `0x422088 = 0.008`.)
- [x] Draw order: the binary writes both pools straight into the viewport buffers
      after the composite (`FUN_004037a0`, foreground included), so the pool uses
      `z_index = 21`, above the foreground (10) and the explosion flash (20).
      Otherwise underwater bubbles were hidden behind the water overlay.
- [x] Regression: `tools/test_particles.tscn` (offsets, 216 px/s, spread, fade, 21.6 px/s
      bubbles, death burst, boost and shrapnel counts/speeds, 1500 cap, z-order,
      `ShipController` integration); `test_arena` checks underwater bubbles.
- [x] Visual check: `tools/visual_particles.tscn` captures `shot_particles_air.png`
      (orange trail) and `shot_particles_water.png` (cyan bubbles on the surface).
- [x] Boost puffs (`FUN_00410b80`): 100 type-`0xff` particles 6..31 px behind the ship,
      5 units/tick (360 px/s) with a ±17.07° spread.
- [x] Shrapnel visuals: `FUN_004096f0` sprays 350 type-`0xff` puffs (direction
      `rand(2047)*0.17857` rad, speed 386..450 px/s) for the shockwave/reactive blast,
      adding the caller's base velocity (25 % of the bird velocity from the shockwave
      timer, zero from a collision or the reactive blast);
      `FUN_00409360` gives the frag bomb its own 250-puff cloud (random type 0..511,
      speed 0..129 px/s, 25 % inherited velocity), routed through
      `EventBus.shrapnel_requested`/`frag_burst_requested`.
- [x] Frag shard bullets: `FUN_00409360` spawns 150 slow random shards
      (`(rand(255)+2048)*0.02*π/180` units/tick, 51..58 px/s) plus a 100-bullet ring
      at 3.6° steps and π units/tick (226 px/s); each shard inherits 25 % of the bomb
      velocity and carries damage 1200 owned by the shooter. Bursts are skipped inside
      a solid cell (byte `0x80`), exactly like the binary.
- [x] Splash pixels (`FUN_00409820`): mode `0x13` adds droplets to the water pool with
      `(rand(255)−rand(255))/1024` units/tick per axis (±18 px/s); a droplet leaving
      water dissolves into two `0x12` pop pixels (gravity 0.008 units/tick per frame,
      ±0.6 px x jitter, die on the first non-empty cell below `0xf0`). Emitted: 2 per
      exhaust puff hitting water, 1 per special projectile entering water or weapon
      fired over water, 5 per projectile hit on a ship over water. Covered by
      `test_particles`.
- [x] Residual trails/debris and effects from `assets/standard/combat/sprites.png` (bullets,
      explosions, stars, font): bullets are the original white 0xe0 pixel, the
      specials use the 0xf0/0xcb 3×3 plus from `FUN_004046e0`, the effects run from
      the shared particle pools, the star cycles its 8 decoded spin frames with the
      original yellow-red palette, and
      the `GET ME!` text uses the original bitmap font (`BitmapText`, glyph table
      `0x420170`, `FUN_0040a540` blit rules and arena colours 200/192). Covered by
      `tools/test_font.tscn` and `tools/test_match.gd`.
- [x] Docked weapon labels (`Player%d` / `Gun%d` / `Special%d` above the ships,
      `FUN_00403e10`): `BitmapText` child of `ShipView`, shown at the original
      offsets (−15/−9/−17, −22), gun/special use the selected level and zero the
      per-ship intro counter; `Player%d` blinks while bit `0x2000` of the
      `0x1f400 − ftol(250*dt)` counter is set. The star's `GET ME!` now uses the
      same counter and stops blinking when it expires. Covered by
      `tools/test_ship_collision.gd` and `tools/test_match.gd`.
- [x] Ship two-tone colours: `ShipView.set_player_colors()` now swaps the sheet's
      two pixels (white hull, light-grey markings) for the original per-player
      palette entries from `FUN_0040b660` (P1 `#00c0a0`/`#006050`, P2
      `#ff0000`/`#802200`), caching one recoloured texture per colour pair.
      `modulate` stays white except for the hit flash. Covered by
      `tools/test_ship_collision.gd` (texture colours, no modulate, cache).
- [x] Particle shapes in `FUN_004046e0`: `ParticlePool` now keeps the original's
      three pools (exhaust, bird/effects, water). The exhaust colour is the 32-entry
      ramp `0xFF − (type>>4)` (240..255 yellow→dark red, 224..239 grey for the frag
      cloud); bird type `0x12` is a blue `0xD0` pixel, `0x14` uses the grey ramp
      `0xEF − counter>>4` with its `ftol(dt·−16)` fade, and the ship death burst is
      100 `0x15` shapes (2×2 blocks, primary/secondary pluses, the `P P S S S` row)
      in the owner's player colours. Water droplets are the white `0xE0` pixel and
      bubble pops moved to the bird pool. The type-9 special plus now inverts to red
      arms/yellow core unless the owner's level is 2, per the binary. Covered by
      `test_particles`, `test_weapons` and `shot_death_burst.png`.
- [x] Align docked recharge with the binary: `200*dt`/frame (240 at 60 Hz, ≈14,400/s),
      gun+special on `0x81/0x82`, shield+fuel on any platform. Covered by
      `tools/test_physics.gd`; the original alignment gates are implied by the docked
      state (the port docks at 180° with zero velocity).
- **DoD:** all eight weapons behave per `REPORT.md` §3 (3.1 met); exhaust, bubbles,
  shrapnel and splash pixels run from the original pools (3.2 done); residual trails,
  the star spin frames and the bitmap font come from the original sprite sheet.

### 3.3 Playtest fixes from `NOTE.md` — **done** (2026-12-11)

- [x] Bullets are one pixel, as the binary's single-byte blit (`FUN_00405ab0`); the
      4×3 `Line2D` is gone. Regression in `test_weapons`, visual check in
      `shot_bullet.png`.
- [x] Wall shield drain (`FUN_0040b820`): every colliding frame costs
      `int(12000 * multiplier) * int(max(|vx|,|vy|) in dt units)` plus a flat
      `int(4096 * multiplier)` while the mask touches solid material. At negligible speed
      the 4096/frame remains (65535 → 0 in ~16 frames); a clean platform landing skips
      only the flat part. Regression in `test_arena` and `test_ship_collision`
      (see [`docs/decompiled/damage.md`](docs/decompiled/damage.md)).
- [x] Ship death explosion (`FUN_004095c0`): 100 type-`0x15` radial particles at
      `(rand(255)+50) * pi/180` units/tick, plus the arena explosion flash. Regression
      in `test_arena` and `test_particles`.

### 3.4 Playtest fixes from `NOTE.md` (2026-12-17)

Working one item at a time; only the needed code is decompiled and the findings are
kept in `docs/decompiled/`.

- [x] **Ship-ship collision** (`FUN_0040b820` second pass): every alive ship stamps its
      silhouette as a map marker (`0xf0`/`0xf1`); when a mask lands on a marker both
      velocities are inverted and both shields lose `4096 * own balance multiplier`.
      Implemented in `ShipController._resolve_ship_contact`, documented in
      `docs/decompiled/ship-collision.md`, regression in `tools/test_ship_collision.gd`.
- [x] **Docked weapon selection** (`FUN_00401000`): the Special button cycles
      `0 → 1 (gun) → 2 (special) → 0` (changeWeapon sound, 24 units of cooldown); Right
      increments and Left decrements the 1..4 variant with a clamp (16 units of
      cooldown). The port used the Gun button and had the directions swapped; documented
      in `docs/decompiled/docked-weapon-selection.md`, regression in `test_weapons`.
- [x] **Respawn on a platform**: `FUN_00411640` collects platform centres and
      `FUN_004105c0` picks one away from the last; the ship reappears docked 8 px above
      the platform row (verified through the real timer path in `test_respawn`).
- [x] **Initial spawn height**: the match start calls the same `FUN_004105c0`
      (at `0x40e807`) with the platform table built by `FUN_00411640`, whose rows are
      already `row − 8`; the port placed the initial ships 14 px above the platform,
      leaving a visible gap. `LevelMetadataService.SPAWN_OFFSET` is now 8,
      `level_metadata.json` regenerated, the validator requires only the rows above the
      surface to be clear, and `_generated_spawns()` uses the same offset.
- [x] **Bullets have no lifetime**: `FUN_00405ab0` only frees a bullet on a map cell
      `>= 0x80` or when it leaves the map ("Runaway Bullet"); the port dropped every
      bullet after 3.5 s, and the frag shards (ordinary bullets) with it. `Kind.NORMAL`
      now has `lifetime = INF`, is removed by `_left_map()`, and terrain is still
      checked in 2 px substeps. Documented in `docs/decompiled/bullet-life.md`.
- [x] **Self-inflicted damage**: the ship-marker branch does not test the owner, so a
      bullet or frag bird that hits its own ship damages it (only the WAR hit point is
      skipped). `_find_ship_hit()` no longer excludes the shooter and ship hits are
      sampled once per frame like the original, so the Gun 2 muzzle inside the own
      silhouette does not self-destruct; `test_weapons` covers both points.
- [x] **Ship-hit sound**: the marker branch of `FUN_00405ab0` plays `shipHit1`
      (`0x4687f8`) on every bullet that lands on a ship; the port applied the damage
      silently. `_move()` now emits `shipHit1` before `apply_damage`, and `test_weapons`
      listens to `play_sfx_requested`. The ricochet samples for solid cells
      (`shipHit2` / `ric1-3`) are decoded but not implemented: the original only plays
      them when the impact point falls inside a ship's rectangle table (see
      `docs/decompiled/bullet-life.md`).
- [x] **Respawn timing**: the death timer is 180 dt units, ticked down by `dt = 1.2`
      per frame → 150 frames = 2.5 s (`RESPAWN_TIME_SECONDS`).
- [x] **Unsuitable platform rest**: platform impact damage is skipped only with the
      docked flag `bee6` (platform cell at `(x+12, y+8)` and `|angle-180| < 5°`), and
      recharge also needs `|vy| < 0.05`. A contact without a clean dock now costs
      shield (regression in `test_arena`, notes in
      `docs/decompiled/respawn-and-docking.md`).
- [x] **Thruster flow**: in `FUN_00406400` an exhaust puff whose map cell is a ship
      marker (`0xf0`/`0xf1`) adds its velocity / 30 (`0x4206b8`) to that ship and is
      consumed; puffs that already bounced off a platform (flag `piVar10[1] = 0xff`)
      do not push. Implemented in `ParticlePool` (`ship_at_cell`, `_exhaust_spent`,
      pool processed after the ships); regression in `test_particles`, notes in
      `docs/decompiled/thruster-flow.md`.
- [x] **Fragmentation bomb**: the bird timer starts at `0xff` and loses `ftol(6*dt)`
      per tick; at the 72 Hz reference that is 43 ticks = 0.597 s (~172 px at
      4 units/tick), instead of the port's near-immediate burst. `FUN_00409360`
      then spawns the 250-puff cloud (exhaust pool, 25% inherited velocity) and
      150 + 100 shards as ordinary bullets, so they deal `1200 * multiplier`.
      Constant `FRAGMENT_DELAY = 43/72`; a direct hit uses
      `shield = int(0.85 * shield) - 5000`, a 2/3 velocity push, the S3_2 sound
      and 50 impact puffs, and consumes the bird without bursting. Notes in
      `docs/decompiled/frag-bomb.md`, regression in `test_weapons`.

### 3.5 Damage audit — **done** (2026-12-24)

Every damage source was re-read against `exe-objdump.asm` after a report that wall
impacts felt weaker than the original. The formulas already matched; the audit found
three real gaps. Full inventory in [`docs/decompiled/damage.md`](docs/decompiled/damage.md).

- [x] **Out-of-control state** (`FUN_00401000`, `0x401542`): below 10000 shield the flag
      `0x43be48` is rolled once (`rand(63) - rand(63) > 15`, ~38 %); on the alarm branch
      the shield snaps to **9999**, 8 bursts of 80 type-`0x10` puffs spawn around the
      ship and `outOfControl.bear` plays, otherwise the flag is just 1. While set, the
      angle drifts by `0.5 * flag * dt` and the shield bleeds `ftol(85 * dt)` = 102 per
      60 Hz frame; above 10000 the flag clears. Implemented in
      `ShipController._update_out_of_control`, regression in `test_ship_collision`.
- [x] **150 dust puffs per bullet hit**: the marker branch of `FUN_00405ab0` calls
      `FUN_00408f10(x, y, 0x96, 0x14, 0)` on every bullet that lands on a ship.
      `ProjectileController` now emits `dust_puffs_requested(…, 150)`.
- [x] **Truncation instead of rounding**: every damage value goes through `__ftol`
      (`0x414434`), so `1200 * 1.15` costs **1379**, not 1380, and the wall term truncates
      `12000 * multiplier` (13799 for the leader) *before* multiplying by the speed units.
      `apply_damage` now truncates; `_on_impact` scales each component separately.
- [x] **Clean platform landings are not free**: the speed term runs before the docked
      check, so a landing at 3 units/tick costs 36000 and only the flat 4096 is waived.
      `_sim_step` now calls `_on_impact(..., docked = true)` on the docking branch;
      regression in `test_arena` (60000 → 24000).
- [x] Confirmed unchanged: bullets `1200 * multiplier`, frag direct hit
      `int(0.85 * shield) - 5000` with the 2/3 push, special 1/2/3 never deal direct
      damage (the shards are ordinary bullets), and ship-ship contact charges both ships
      `4096 * own multiplier` — the marker code indexes the multiplier table itself.

### 3.6 Specials feel audit — **done** (2026-12-25)

Follow-up on three memories from the original: the thruster shove with special 4,
the homing missile knocking the target farther, and a pulsing ring around it.
Notes in [`docs/decompiled/specials.md`](docs/decompiled/specials.md).

- [x] **Boost plume carried the boosted velocity** — `FUN_00410b80` reads `be24`
      (previous physics pass), while the +4 of the boost lands in `be10`; the port
      passed `state.velocity` *after* the +4, so from a standstill the plume left the
      nozzle at 1 unit/tick instead of 5 and every hit shoved 5x less.
      `_try_fire_special` now captures the pre-boost velocity. Regression in
      `test_weapons` (puffs at 360 px/s).
- [x] **Pulsing ring around the homing missile** — `FUN_004046e0`, special-2 branch,
      `0x4048a5`: once the bird counter passes `0x1ff` a ring of pixels is plotted at
      radius `((counter >> 3) & 0x1f) + 1` (1..32 px), one sample per `int(1000/R)`
      milliradians, colour `0xdf + (R >> 1)` on the grey sprite ramp. Implemented as
      `ProjectileController._draw_homing_ring()`; regression in `test_weapons`.
- [x] **Homing impact push** — confirmed the missile itself does no damage and no push:
      the shove comes from the 100 ordinary bullets (each `velocity * 0.1`, 1200 damage)
      and the 50 exhaust puffs (`velocity / 30`), both already implemented; with
      100 × 1200 the target dies in the same frame, exactly like the binary.
- [x] **Thruster puff count** — the roll thresholds were inverted in the port
      (`<192:+2, <128:+2, <64:+3`); the binary has `<64:+2, <128:+2, <192:+3` (8/6/4/1
      puffs) and spawns them at 6 + `rand(4)` px, not 6 + `rand(5)`.

### 3.7 Ship motion & impact audit — **done** (2026-12-25)

Full re-read of the first pass of `FUN_0040b820` and of the input loop against
`exe-objdump.asm`. Notes in
[`docs/decompiled/ship-physics.md`](docs/decompiled/ship-physics.md).

- [x] **Fuel consumption** — `0x4205e8 = 20.0` units per tick, not 4500/s: the
      thrust burns `ftol(dt * 20 * amount)` = 24 per 60 Hz frame (1440/s).
- [x] **Out of control** — the whole runaway block (angle drift, 85/tick bleed,
      `+2.5` thrust, fuel burn, continuous exhaust) only runs while `|be48| > 1.0`
      strictly, so the quiet `1.0` roll is inert; the engine now keeps thrusting
      along `q(angle + flag)` and puffs with thresholds scaled by 3.5.
- [x] **Impact effects** — a wall hit always plays `shipHit2`; a platform hit plays
      `shipHitPLatform` above 0.15 units of speed; above 0.5 units of the fastest
      component every hit bursts 25 type-`0x14` dust puffs at the impact pixel and
      plays `shipHit1` (wall) or `shipHitPLatform` again (platform).
- [x] **Platform collision response** — no x bounce: the component is zeroed below
      0.5 units and otherwise kept at half speed (y still bounces at -0.5), so the
      ship settles against the surface instead of being thrown back.
- [x] **Water** — the 0.05/dt damping stacks on top of the air drag/gravity
      (0.9306 per frame, not 0.94) and the `be38` timer leaves a ~1.76 s trail of
      type-`0x12` bubble pops with probability timer/128 per frame, with
      `inToWater`/`outOfWater` gated exactly like the binary.
- Regressions: `test_physics` (fuel, runaway thrust, water stacking, platform
  bounce), `test_arena` (impact dust/sounds, water trail), `test_ship_collision`
  (silent 1.0 flag).

### 3.8 NOTE 2026-12-27 — point 2 (real cost of hits, effects side) — **done**

The damage numbers of NOTE point 2 were already verified correct
(`docs/decompiled/damage.md`); this pass closed the effect discrepancies:

- [x] **Pre-move position (`old_x`/`old_y`)** — `ProjectileController.last_old_position`
      (origin in `setup()`, `global_position` at the top of `_physics_process` and at the
      top of `_move`). Every effect now emits there while the map cell is still read at
      the new position: reactive 30 dust and 51st-hit blast (350 shrapnel, 100 shapes,
      `shipExp`), 150 dust on a ship hit, 5 water droplets (water cell read at the new
      position), special-bird water droplet, homing impact (100 bullets + 50 puffs),
      frag impact (`S3_2` + 50 puffs), `FUN_00409360` frag detonation (solid-cell guard,
      shards, puff cloud), `FUN_004096f0` shockwave (solid-cell guard + 350 puffs).
- [x] **Bullet terrain branch (`FUN_00405ab0`, `0x405d2f–0x405e51`)** — ordinary bullets
      always die on `0x80..0xef`; inside any player view rectangle (`0 < ftol(x) − rx < w − 1`
      and same for y) they emit 50 dust at `old_x`/`old_y` and play `shipHit2`
      (`rand(0x7f) <= 0x75`, 118/128) or `ric1`/`ric2`/`ric3` (`FUN_0040b580(2)`),
      otherwise they die silent. `ProjectileController._terrain_hit()`; the port's
      `_spawn_hit_spark` is removed from that branch.
- [x] **View rectangles (`FUN_004081e0`, `0x402bb2–0x402d12`)** — `ArenaController.VIEW_RECTS`
      (single `(20,20,624,440)`, vertical two × `(20,20,308,419)`, horizontal two ×
      `(0,0,624,216)`; the `324`/`0xf2` values are bezel edges), `view_rects` per ship and
      `_update_view_rects()` (alive ships: `floor(ship) − (size >> 1)` with integer half,
      clamped to `[0, map − size − 1]`; dead/respawning ships freeze the last rect).
      `view_rect_hit(point)`; arena registered in the `"arena"` group.
- [x] **GET star puff (`0x402f2e`)** — one type-`0x10` exhaust puff per GET tick from the
      integer-truncated star position with owner 0, after the pickup test, so the collection
      frame and the spawn frame both emit.
- Tests: `test_weapons` (TERRAIN HIT BRANCH inside/outside the rects, 80-shot ric/shipHit2
  coverage, reactive and homing old-position requests, moving missile impact),
  `test_match` (one star puff per tick, integer position, owner 0, collection/spawn
  frames). The 2-player tests that do not want the star (`test_weapons`, `test_particles`,
  `test_ship_collision`, `test_stress`, `test_arena`) now set `game_mode = WAR` so the
  per-frame GET puff does not enter the exhaust counts. Details in
  [`docs/decompiled/bullet-life.md`](docs/decompiled/bullet-life.md).

### 3.9 NOTE 2026-12-27 — point 3 (death burst lost on bomb 2 kills) — **done**

- [x] **Death burst on every kill (`FUN_004095c0`)** — the burst in `_destroy_ship` was
      always called, but it capped at `MAX_BIRDS = 1500` instead of the binary's own
      `0x6a4` (1700). Each bomb-2 spray hit leaves 150 dust `0x14`, so the bird pool sat at
      1500 before the lethal hit and the burst emitted nothing; an ordinary bullet (pool
      at 150) was fine. The cap is `DEATH_BURST_CAP = 1700` since 2026-12-27 (fixed while
      auditing the specials). Probe and visual captures confirmed 100 type-`0x15` shapes
      at the death spot in GET and WAR for P1 and P2, with normal bullets, real bomb 2
      and a pool already saturated by 1500 dust (pool 1600 = 1500 dust + 100 shapes);
      they are drawn above the dust. No damage or cap numbers changed; the owner stays
      `player_id` (1/2) vs the binary's ship index (0/1), harmless because the palette
      matches on `player_id`. Regression: `tools/test_weapons.gd`
      §«DEATH BURST ON KILL» (normal bullet, real bomb 2 WAR P1/P2 and GET, saturated
      pool + direct lethal damage); `test_particles` still checks the 1500/1700 caps.

### 3.10 Asset root unified under `assets/standard/<module>/` — **done** (2026-12-28)

- [x] **Standard assets moved out of the modules** — `src/<module>/assets` for ui, ship,
      combat, environment, match and core moved to `assets/standard/<module>/` with
      names and bytes unchanged (`assets/standard/core/dls/` keeps the `dls` subfolder;
      orphans `level_solid*.png`, `level_collision_data.json` and the duplicate
      `environment/levelsMenu.png` moved too, nothing deleted). The old `.import` files
      were dropped and the imported cache cleaned, then `godot --headless --path . --import`
      regenerated the 86 `.import` files under the new paths.
- [x] **References updated** — every `res://src/<module>/assets/...` literal (25 WAVs in
      `AudioService`, UI screens in `main.gd` and the two menu `.tscn`, bezel frames and
      star/bitmap sheet in `ArenaController`, combat sheet in `BitmapText` and
      `MainMenuController`, ship sheet in `ShipView`/`ship.tscn`, level metadata/map/loader
      services, `project.godot` icon) and the generators/tests (`generate_level_metadata`,
      `generate_level09`, `extract_menu_sheet`, `test_metadata`, `test_level09`).
      `level_metadata.json` regenerated: only `map_texture`/`thumbnail` changed.
- [x] The standard tree under `assets/standard/` stays the faithful-to-the-binary
      source of truth (the HD variants idea was dropped from `NOTE.md`). All 19 headless
      suites pass.

## Phase 4 — Levels & procedural

- [x] Implement level 09 “Fractal Frenzy”: PRNG `seed -= ror32(seed,7)`, seed `0x2dcd74e7`,
      border + random seeds, 145 growth iterations, expansion only when
      `rand(0xff) > 0xBE` (~25.4 %, not the ~74 % reported earlier), flood-fill small
      holes, platform placement, fractal detail pass (`0x410cf0`, `0x4118a0`).
      Default-seed maps are baked as assets; with the corrected compaction and flood
      the generator now takes ~0.8 s and ~2.6M PRNG draws. The generator also feeds
      the F11 seed entry. Details in `docs/decompiled/level09-fractal.md`.
- [x] Seed display/input with F11; zero seed replaced by default. Decoded from the
      WndProc toggle (`0x403dd3`), the level-select editor (`0x40e880`) and the
      match-start seed swap (`0x40e646`). Digits append with the original
      0x19999999 guard and 32-bit wrap; Backspace/Delete drop one digit; the line
      reads `Fractal Seed = %u` at y = 186 + preview height. `FractalSeedService`
      holds the state.
      A non-default seed regenerates the maps on a worker thread with a status
      screen (~0.8 s GDScript) and feeds `ArenaController.generator_override`.
      Deviation: with the override off the port keeps the baked default-seed map,
      while the original regenerates from the live PRNG state every match.
- [x] Level select rebuilt from `FUN_0040e180`: `levelsMenu.png` with the
      `level%02dt.png` preview at (224,180) at natural size (the name is part of
      the thumbnail), two-stop cursor (`DAT_0042a0b8` 15 = level list, 16 = the
      bottom MAIN MENU) with the frame-16 markers at x 194/423, y 186 or 398,
      A/D browsing clamped at both ends (the original's `gun1Sound1`), S/W
      cursor, fire starts or goes back, Escape goes back with the main-menu
      cursor on START. The invented labels (`LEVEL nn / 09`, level name,
      controls tip) are gone. Seed line at 186 + preview height, placed at
      `ftol(323 - 2.5 * len)`. Details in `docs/decompiled/level-select.md`.
- [x] Speed up custom-seed generation. The ~16 s / 118M-draw figure was caused by two
      fidelity bugs, not GDScript overhead: (1) the growth compaction kept the stale
      tail as live seeds (the C uses an explicit count and appends at that index), so
      the loop grew instead of shrinking; truncating the arrays to `survivors - 1`
      drops the run to 2.56M draws. (2) the original's second flood pass
      (`FUN_004117a0(x,y,0)` when the first returns <1500) erases small components;
      it was skipped as a no-op. Both fixed in `FractalLevelGenerator`; generation is
      now ~0.8 s and the committed level 09 assets/tests/docs were regenerated.
      No GDExtension needed.
- [x] Regenerate `level_metadata.json` with a committed tool; validate spawns/platforms
      against `levelmNN.png`. `LevelMetadataService` holds the curated names/spawns and
      derives dimensions/platforms from `find_platforms()`; `generate_level_metadata.gd`
      validates or rewrites (`-- --write`), `test_metadata.gd` is the regression.
      Removed the dead `solid_mask`, fixed the stale level 00/02 platform runs.
      Spawns use the original's `row − 8` (see the Phase 3 fix above); documented in
      `docs/decompiled/respawn-and-docking.md` and
      `docs/decompiled/level-metadata.md`.
- [ ] Platform search/generation when a map has none (3 platforms), free-spot respawn.
- **DoD:** all 10 levels selectable and playable, level 09 reproducible from its seed.

## Phase 5 — UI, options, persistence, input

- [x] Functional main menu using `mainMenu.png`: PLAYER, MODE, OPTIONS, START, HIGHSCORE, EXIT.
      `MainMenuController` reproduces state 2 (`0x40fd90`): the PLAYER/MODE value
      strips from `mainMenu2` at their original rects, the six-item cursor with the
      mirrored arrow marker (sprite frame 16) and its 127→88 grey fade, the 30-unit
      input lockout and Escape to quit. START, HIGHSCORE, OPTIONS and EXIT are wired; EXIT
      closes the game. `tools/extract_menu_sheet.gd` rebuilds `mainMenu2.png` from the
      original BEAR3 files (and verifies `mainMenu.png`); `tools/test_main_menu.tscn` is
      the regression. Documented in `docs/decompiled/main-menu.md`.
- [x] Options screen `optionsMenu.png`: P1/P2 remapping, MUSIC, SPLIT, DUALHEAD, RETURN.
      `OptionsScreenController` (`src/ui/views/options.tscn`) reproduces state 6
      (`FUN_0040f390`): cursor 6..14 with wrap, P1/P2 column toggle on the key rows,
      key capture ("Press Key!" with the original background box, side-aware Shift/Ctrl/Alt,
      wait-for-release), SPLIT vertical/horizontal applied to the 2P match, key names of
      `FUN_0040cf90` (`Left Ctrl`, `Num 0`, …). MUSIC shows OFF and DUALHEAD NOT FOUND
      and play the deny sample `gun1Sound1` (music and DualHead do not exist yet).
      `tools/test_options.tscn` is the regression; documented in `docs/decompiled/options.md`.
- [ ] High-score screens `highScoreMenu.png`: GET and WAR tables, 20 entries, name entry,
      PRNG obfuscation compatible with `head-on.cfg` (seed `0x9ad85`).
      Persistence done (JSON via `ConfigService.save_high_scores()`); the original binary
      codec and its PRNG seeds are not used. Screen and name entry are still the Phase 2
      Label version.
- [x] `ConfigService`: documented JSON superset in `user://head-on.json` (not the 957-byte
      XOR format), modelled by typed `Resource` classes mapped generically by `JsonModel`
      (`src/core/models/`): `GameConfig`, `PlayerControls`, `ControlBinding`, `KeySpec`,
      `JoystickBinding`, `HighScores`, `ScoreEntry`. Atomic save with `.bak` fallback, corrupt
      file moved to `.bak`. `ControlsService` applies the bindings at startup and on
      Options exit (`KeyboardStateService` tracks the side of Shift/Ctrl/Alt). High scores
      are persisted on submit; `tools/test_config.tscn`, `tools/test_json_model.gd`,
      `tools/validate_config.gd` (`--strict`, `--example`); format in `docs/config-format.md`.
- [x] Rebindable actions: defaults from `config-decoded.json` (+ factory defaults), remap in Options,
      persisted in `user://head-on.json`.
- [ ] Gamepad support (fields in the config model, not captured by Options yet).
- [ ] Music: investigate SGT/DLS playback or ship a rendered OGG; document the limitation.
- [ ] DualHead / multi-monitor if platform APIs allow; otherwise document as unsupported.
- **DoD:** settings and high scores survive restart; menus fully navigable.

## Online — Multiplayer WAR 1v1 — **done** (2026-12-30)

- [x] Input sources: `ShipInput` mask, `LocalInputSource` (p1/p2 bindings), `RemoteInputSource`
      (FIFO cap 4, repeat last when empty); `ShipController.input_source` / `replica` /
      `apply_snapshot` / `snapshot_state`.
- [x] Go relay server (`server/`): WebSocket `/ws`, JSON control frames (`create`, `join`,
      `peer_joined`, `peer_left`, `error`), opaque binary relay, rooms in memory (max 2,
      cap 2000, 15 min idle TTL, 64 KiB frames, ping/pong 15 s / 30 s), `http.Server.Shutdown`
      on SIGINT/SIGTERM; `go test -race ./...`; `server/README.md`, `Dockerfile` and
      `docker-compose.yml` (verified with the live two-process client check).
- [x] Client transport: `RelayLink`, `WebSocketLink` (ws://, wss://), `LoopbackHub`/`LoopbackLink`
      for headless tests, `NetChannel` opcodes, `NetService` autoload (room layer only).
- [x] Online UI: `onlineFrame.png` (generated by `tools/generate_ui_frame.gd`), screens
      online_menu / online_code / online_lobby with `BitmapText`, error mapping
      (`not_found`, `full`, `invalid_code`, `busy`, `UNREACHABLE`), MENU MODE cycle
      GET → WAR → MULTIPLAYER, saved `player_count`, config fields `multiplayer` and
      `online_server`.
- [x] Match layer: `MatchNetwork` child of the online arena — host freeze before `READY`
      (10 s timeout), SNAPSHOT (74-byte ships, 26-byte projectiles), EVENT records (sfx,
      explosion, EV_PARTICLES with every particle's exact host values, destroyed/spawned,
      projectile), INPUT, MATCH_RESULT; guest interpolation (33 ms delay, snap > 48 px or
      alive change), projectile replicas by id, `ParticlePool.visual_only` fed only by
      `add_replica_particles`; single camera/HUD on the local ship, HUD slot 1 for the
      local player; Esc leaves the room without pause.
- [x] Flow in `main.gd`: ONLINE_MENU / ONLINE_CODE / ONLINE_LOBBY states, host picks level
      then opens the room, guest gets level via `LOBBY_INFO`, disconnect / timeout messages,
      online GAME_OVER returns to online menu without high-score entry.
- [x] Tests: `tools/test_ship_input`, `tools/test_net_transport`, `tools/test_online_ui`,
      `tools/test_net_match` (+ `test_main_menu` / `test_main` updated).
- [x] Live two-process check with `go run ./server` and `tools/live_online_peer.tscn` (host + guest
      headless over the real WebSocket link): room code, READY, guest input, projectile replicas,
      disconnect message. Manual two-desktop-instances play-through done 2026-12-31 against the
      home-server relay (`wss://open-headon.michelecapicchioni.com/ws`): the guest's debris
      differed from the host's, fixed by `EV_PARTICLES` (exact host values); re-check of the
      fix on two desktop instances still to do.
- [ ] Browser check of the online flow (needs `wss://` in production).
- [ ] Follow-ups: online GET, more than 2 players, client prediction, full font glyphs.

## Phase 6 — Polish, QA, release

- [ ] Audio mix, engine loop, stereo/positional policy.
- [ ] Performance pass on map collision (bitmask sampling, cached rows).
- [ ] Automated tests: physics, PRNG, config codec, fractal generator, map parser.
- [ ] Golden traces from `trace-*.json` where reproducible.
- [ ] Export presets: macOS, Windows, Linux; integer scaling.
- [x] Web export preset (`Web`, threads on) with `tools/serve_web.py` for the
      COOP/COEP headers the threaded build needs; verified in Chromium:
      splash → main menu → level select (A/D browsing) → match. `--export-debug`
      gives the engine log in the browser console.
- [ ] README screenshots, controls, fidelity notes, credits/NOTICE.
- **DoD:** tagged MVP build on all target platforms.

---

## MVP acceptance checklist
- [x] 60 Hz kinematics matches the binary constants within 0.1 %.
- [x] Collision uses the logical map; level 08 has no tunnelling.
- [x] GET and WAR complete with correct timer/score/lives/game over.
- [x] 1P and 2P, vertical split + single frame at correct cut-outs.
- [x] All guns/specials behave per `REPORT.md`.
- [ ] Levels 00–09 selectable; 09 reproducible.
- [ ] Menus, options, high scores, config persistence.
- [ ] Clean repo: assets verified, derived data reproducible, LICENSE/NOTICE present.
