# Validation and execution gates

## Gate 0 — reproduce original
- Isolated NeoForge 21.1.268/MC 1.21.1 Java21 dedicated server + clients, lock exact JAR hashes. Verify actual runtime profile/repo commits/config before build. No production.
- Confirm ability/affliction APIs by compiling read-only spike; baseline L1–10 unlocks, blood caps, speed, bat, armor bonuses, native HUD. Examine actual merged wooden/silver/boss tags; sources of effects from installed mods; Guard API and source context, ParCool movement and NeoVitae transfusion.
- Record reproducible actual baseline heal HP/sec, blood/sec, tick intervals and HP/Blood timeline at L1–10/varied TPS, hunger, other damage/heals, NeoVitae; see REGENERATION.md. Record same cases for any experimental alternative with all unrelated conditions identical. Capture in-game HUD video + tick CSV, don't claim model as runtime.
- Check current localization, guidebook, controls, client-only jars, license. Owner confirmed external enchant, native-first regen decision, silver sword ×2 lethal, fall-only nonlethal. Obtain approval of remaining numbers, actual enchant acquisition weight/slot and candidate healing changes after test evidence.

## Matrix
| Area | Minimum scenarios | Required outcome |
|---|---|---|
| Rank | 0–10, level-up/down, cure, relog, respawn | Existing progression/abilities remain; exact gates, no orphaned state |
| Keys | PC/Mac, modifiers, remap, key held, repeat packets, Witchery, ParCool | Two separate bindings; conditional third ONLY if alternate healing approved, no conflicts |
| Aura | caster/target enter/leave, item removed, transformations, disconnection, mixed rank, overlapping 10 aura owners | Equal effective base slow including caster; max overlap; clean removal; no immortal aura |
| Regions | launch protected/unprotected; crossing spawn/private/farm/PVE/duel/arena; target inside/outside; owner/member | All Guard policies honored by effect/attack/return; no bypass via delayed hit |
| External Steadfast | ordinary enchanting table and enchanted books/anvil, Witchery absent, addon absent, Slowness potion/arrow/mob, aura, combined haste/slow, armour swap, other adapters, ParCool | Standard independent acquisition; reduces supported negative contribution once, no accidental buff, no permanent modifier |
| Cane | miss, protected/zero-damage hit, legitimate 1/2/3 hits, killing blow, hit mobs, repeated cast, original melee | Exactly one drop per three valid distinct player-hit casts, 600 ceiling; native kill/potion/drink unaffected |
| Throw recovery | full inv, swap/drop/offhand/container, disconnect, death keepInventory off/on, dimension, unloaded chunk, shutdown/crash every FSM state, duplicate/reordered packet | Exactly one original stack, at most one reward, cooldown not bypassable; no lost/duplicated item |
| Regen | native L1/3/7/10 and full range, 0/74/75/300/1425 blood, max HP, death/cure, hunger, other heal, NeoVitae, combat, lower TPS; optional A/B same conditions | baseline unaffected, one heal path; report measured cadence/cost/total, health/blood cap, repeatable distribution; no healing exploit |
| HUD/VFX | original hearts/absorption/poison/wither/frozen/hardcore; GUI scale; Sodium/Iris with/without shader; Velocity NORMAL/REDUCED/STATIC; both body skins, cane forms | Original HUD truthful; no stacking effects, no incorrect fullscreen blur; approved style; dedicated server starts without client libs |
| Fall | L1–10 heights, Feather Falling, ParCool roll, water, FIRE_RESISTANCE active/inactive, simultaneous damage, 1HP, void/admin | ordinary fall never kills vampire, minimum 1HP relative to actual fall-only damage; monotone mitigation, no costs or double reduction; other damage unchanged |
| Death baseline | normal melee/projectile, cactus/explosion, starvation, drowning/freezing, fire/lava, Fire Aspect direct and burn, Fire Resistance, sunlight, pendant/sun-safe, grenades, original wooden/stake tags, boss/void/admin | record actual sources, tags, HP/blood status and preserve unchanged; only silver and fall approved for scoped change |
| Silver sword | direct hit genuine approved silver sword vs ordinary sword, vampire vs human, armor/shield/absorption, lethal threshold, silver held while projectile/other attack, Fire Aspect mixed fire, guarded targets | ×2 exactly once for direct silver sword hit vs same hit stage; silver melee can kill vampire, other targets/sources unaffected; no region/armor bypass |
| Load | 1/10/50 simulated players or target concurrency, many overlapping fields and casts, high latency, disconnect/rejoin, TPS stress | Compare baseline and addon MSPT/FPS/packets, thresholds set from measurements; no chunk loads or global scans; budget pass |
| Compatibility | existing armor stats, Crimson Court 2.0.1 model and cloth, Velocity 0.1.1 speeding effect, Witchery Forbidden Magic, NeoVitae, ParCool, Sodium/Iris, launcher profile | No regressions; feature missing optional visual bridge gracefully degrades |

## Implementation sequence (no implementation yet)
0. Run Gate 0 audit, produce evidence matrix and signed design decisions (owner).
1. Adapter spike: Witchery level/events/data, Guard action permissions, client sync, config and dedicated boot. Build/CI only.
2. Reproduce original mortality first; implement only approved fall passive/nonlethal and silver sword ×2 lethal using verified minimal hooks; gated tests before release, no other lethality change.
3. Aura authority + optional external Steadfast integration; standalone enchant is tracked outside this addon. Region/inputs + Velocity bridge.
4. Cane FSM + persistence + collision/attack/blood integration; test dupe/recovery before visuals, then Crimson Court model rotation.
5. Native healing observation and accurate HEART HUD. A/B native vs alternatives in isolated environment. Only if measured benefit and owner consent, implement exclusive healing control/tier scheduler; otherwise keep native untouched.
6. PvP/PvE multiplayer playtests with non-vampires and other magic disciplines, tune against actual DPS/TTK and blood economy, not isolated stats; lore+guide, final UI and assets.
7. Packaging: project-native naming, deterministic JAR, dependency/side declarations; per Common release pin schema, checks/keys/run.sh and checks/profiles/run.py as applicable, CI parity, smoke /controls, launcher profile signature, SHA-256, monotonic release sequence from CURRENT channel. BOTH addon requires game server deploy gate. No production mutation without explicit owner approval and zvenir tooling. 
8. Rollback: disable affected feature flags, reconcile all escrow, backup world/playerdata+profile, restore signed previous profile and JAR set with infra team; validate client/server version pair, no player blood/item loss. 
Trace entry per test: environment/version/seed+config, case, expected/actual, screenshots/video if UI, relevant logs, outcome, unresolved edge. Status values Draft/Approved/Implemented/Verified; do not turn a proposal into a checkmark.
