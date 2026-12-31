class_name EventBusController
extends Node

## EventBus: Central event broker facilitating decoupled inter-module communication.

# --- Game Lifecycle Events ---
signal game_started(mode: int)
signal game_paused(is_paused: bool)
signal game_over(winner_id: int)
signal match_finished(result: Dictionary)

# --- Ship Lifecycle & State Events ---
signal ship_spawned(player_id: int, position: Vector2)
signal ship_docked(player_id: int, is_docked: bool)
signal ship_shield_changed(player_id: int, current: int, max_val: int)
signal ship_fuel_changed(player_id: int, current: int, max_val: int)
signal ship_ammo_changed(player_id: int, weapon_slot: int, current: int)
signal ship_destroyed(player_id: int, killer_id: int)
signal player_eliminated(player_id: int)

# --- Combat Events ---
signal projectile_fired(player_id: int, weapon_id: int, origin: Vector2, velocity: Vector2)
signal damage_applied(target_id: int, attacker_id: int, damage_amount: int)
signal explosion_occurred(position: Vector2, radius: float)
## Radial shrapnel puffs for an explosion (FUN_004096f0): 350 for the shockwave
## and reactive-material blast. base_velocity is the caller's third/fourth
## argument: the shockwave timer passes 25 % of the bird velocity, while a
## collision and the reactive-material blast pass zero.
signal shrapnel_requested(position: Vector2, count: int, base_velocity: Vector2)
## Fragmentation bomb puff cloud (FUN_00409360): different from FUN_004096f0
## because each puff also inherits 25 % of the bomb velocity.
signal frag_burst_requested(position: Vector2, base_velocity: Vector2)
## Impact puffs of a special bird that dies on a ship or solid (FUN_00408f10
## type 0x10): 50 for the fragmentation bomb. owner_id is the shooter, stored
## in the bird record like the original's owner field.
signal hit_puffs_requested(position: Vector2, count: int, owner_id: int)
## Dust puffs in the bird pool (FUN_00408f10 type 0x14): 30 on every bullet
## that hits reactive 0x84 material.
signal dust_puffs_requested(position: Vector2, count: int)
## Ship-style debris shapes (FUN_004095c0): the reactive 0x84 blast releases
## 100 of them with owner 2.
signal shape_burst_requested(position: Vector2, velocity: Vector2, owner_id: int)
## Water splash droplets (FUN_00409820 mode 0x13).
signal splash_requested(position: Vector2, count: int)
## Boost special 4 plume (FUN_00410b80): 100 exhaust puffs behind the ship,
## emitted with the velocity left by the previous physics pass.
signal boost_requested(position: Vector2, ship_velocity: Vector2,
		angle_degrees: float, owner_id: int)

# --- Match & Environment Events ---
signal level_loaded(level_id: int)
signal star_spawned(position: Vector2)
signal star_collected(player_id: int, points: int)
signal score_updated(player_id: int, new_score: int)
signal timer_updated(seconds: int, visible: bool)

# --- Audio Events ---
signal play_sfx_requested(sfx_name: String, position: Vector2)
