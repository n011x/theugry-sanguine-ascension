# Validation and execution gates

## Gate 0 — reproduce original
- Isolated NeoForge 21.1.268/MC 1.21.1 Java21 dedicated server + clients, lock exact JAR hashes. Verify actual runtime profile/repo commits/config before build. No production.
- Confirm ability/affliction APIs by compiling read-only spike; baseline L1–10 unlocks, blood caps, speed, bat, armor bonuses, native HUD. Examine actual merged wooden/silver/boss tags; sources of effects from installed mods; Guard API and source context, ParCool movement and NeoVitae transfusion.
- Record repeatable baseline heal HP/sec and blood/sec at each level/varied TPS, hunger, damage/other healing, cane capacity/proc on kill vs hit, drinking duration and stack components. Baseline death tests below. 
- Check current localization, guidebook, controls, client-only jars, license. Review lore/approved concept; obtain user sign-off of healing policy+numbers, enchant formula, gates/mortality. No code until critical issues resolved.

## Matrix
| Area | Minimum scenarios | Required outcome |
|---|---|---|
| Rank | 0–10, level-up/down, cure, relog, respawn | Existing progression/abilities remain; exact gates, no orphaned state |
| Keys | PC/Mac, all modifiers, remap, key held, repeated packets, existing Witchery/ParCool | Three separate mappings, one server-validated action, no conflict |
| Aura | caster/target enter/leave, item removed, transformations, disconnection, mixed rank, overlapping 10 aura owners | Equal effective base slow including caster; max overlap; clean removal; no immortal aura |
| Regions | launch protected/unprotected; crossing spawn/private/farm/PVE/duel/arena; target inside/outside; owner/member | All Guard policies honored by effect/attack/return; no bypass via delayed hit |
| Resist | Slowness potion/arrow/mob; aura; combined haste+slow; armour swaps; other adapter; unsupported mods; sprint/sneak, terrain, ParCool | Reduces negative amount only; no accidental buff, no permanent modifier, no disabled physical obstacle |
| Cane | miss, protected/zero-damage hit, legitimate 1/2/3 hits, killing blow, hit mobs, repeated cast, original melee | Exactly one drop per three valid distinct player-hit casts, 600 ceiling; native kill/potion/drink unaffected |
| Throw recovery | full inv, swap/drop/offhand/container, disconnect, death keepInventory off/on, dimension, unloaded chunk, shutdown/crash every FSM state, duplicate/reordered packet | Exactly one original stack, at most one reward, cooldown not bypassable; no lost/duplicated item |
| Regen | 3/7/10 on/off, 0/74/75/300 blood, max HP, death/cure, hunger, external heals, NeoVitae, combat on/off | One heal path, correct cost on actual healing; documented baseline vs changed cadence; no healing exploit |
| HUD/VFX | original hearts/absorption/poison/wither/frozen/hardcore; GUI scale; Sodium/Iris with/without shader; Velocity NORMAL/REDUCED/STATIC; both body skins, cane forms | Original HUD truthful; no stacking effects, no incorrect fullscreen blur; approved style; dedicated server starts without client libs |
| Fall | L1–10, heights, Feather Falling, ParCool roll, bat/jump boost, water, void | Monotonic rank mitigation, no costs, no double reduction; other damage unchanged |
| Death baseline | normal melee/projectile, cactus/explosion, starvation, drowning/freezing, lethal fall, fire/lava, Fire Aspect direct vs burn, Fire Resistance active, sunlight each tier with/without blood, sun-safe dimension/pendant, grenade, exact wooden tag/stake, silver, boss, void and admin command | Record actual outcomes/config/tag/last damage, blood and status; no unapproved mortality changes |
| Load | 1/10/50 simulated players or target concurrency, many overlapping fields and casts, high latency, disconnect/rejoin, TPS stress | Compare baseline and addon MSPT/FPS/packets, thresholds set from measurements; no chunk loads or global scans; budget pass |
| Compatibility | existing armor stats, Crimson Court 2.0.1 model and cloth, Velocity 0.1.1 speeding effect, Witchery Forbidden Magic, NeoVitae, ParCool, Sodium/Iris, launcher profile | No regressions; feature missing optional visual bridge gracefully degrades |

## Implementation sequence (no implementation yet)
0. Run Gate 0 audit, produce evidence matrix and signed design decisions (owner).
1. Adapter spike: Witchery level/events/data, Guard action permissions, client sync, config and dedicated boot. Build/CI only.
2. Fall passive + baseline-only mortality diagnostics; tests, no changes to original lethality.
3. Slow resistance + aura authority, region compatibility, input mapping; client Velocity bridge/visual test.
4. Cane FSM + persistence + collision/attack/blood integration; test dupe/recovery before visuals, then Crimson Court model rotation.
5. Healing policy and tier scheduler once balance decision approved; original event gating and real heal proof. HEART HUD/accessibility.
6. PvP/PvE multiplayer playtests with non-vampires and other magic disciplines, tune against actual DPS/TTK and blood economy, not isolated stats; lore+guide, final UI and assets.
7. Packaging: project-native naming, deterministic JAR, dependency/side declarations; per Common release pin schema, checks/keys/run.sh and checks/profiles/run.py as applicable, CI parity, smoke /controls, launcher profile signature, SHA-256, monotonic release sequence from CURRENT channel. BOTH addon requires game server deploy gate. No production mutation without explicit owner approval and zvenir tooling. 
8. Rollback: disable affected feature flags, reconcile all escrow, backup world/playerdata+profile, restore signed previous profile and JAR set with infra team; validate client/server version pair, no player blood/item loss. 
Trace entry per test: environment/version/seed+config, case, expected/actual, screenshots/video if UI, relevant logs, outcome, unresolved edge. Status values Draft/Approved/Implemented/Verified; do not turn a proposal into a checkmark.
