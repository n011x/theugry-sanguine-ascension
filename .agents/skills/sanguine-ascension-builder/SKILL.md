---
name: sanguine-ascension-builder
description: Use when developing, reviewing, testing or debugging the Sanguine Ascension Witchery addon in THEUGRY, including native blood/healing hooks, cane escrow, aura movement and projectiles, fall damage, optional render bridges, or staging/build handoff.
---

# Sanguine Ascension builder

**Principle:** extend native Witchery; do not create a second vampire system. Treat every approved number as a prototype contract to test, not proof of a working feature. Gate 00 before implementation. Locate the project root containing AGENTS.md and docs; otherwise stop.

## Read in this order

1. [AGENTS](../../../AGENTS.md), [DECISIONS](../../../docs/DECISIONS.md), [AUDIT](../../../docs/AUDIT.md).
2. [Build method](../../../docs/BUILD_METHODOLOGY.md), [implementation plan](../../../docs/IMPLEMENTATION_PLAN.md), [architecture](../../../docs/ARCHITECTURE.md), [validation matrix](../../../docs/VALIDATION.md).
3. Feature spec(s) for assigned task: [aura](../../../docs/AURA.md), [fall](../../../docs/FALL.md), [cane](../../../docs/CANE_THROW.md), [regeneration](../../../docs/REGENERATION.md), [external enchant](../../../docs/STEADFAST_HANDOFF.md), [VFX](../../../docs/VFX_HANDOFF.md) and [asset manifest](../../../references/README.md). Read the full relevant spec, not only summaries. [Gameplay/lore](../../../docs/GAMEPLAY.md) and [LORE](../../../docs/LORE.md) for narrative/UI. Resolve conflicting docs with DECISIONS, record unresolved candidate status.

## Quick reference: prototype invariants

| Domain | Contract and first proof |
|---|---|
| Stack | actual Gate 00 lock + runtime. Prior MC 1.21.1 / NeoForge 21.1.268 / Java21 / Witchery 0.5.43. Check SHA, Common, Guard; do not infer actual deployed version. |
| Ownership | Native holds ranks 0–10, abilities, blood pools, cane stack, healing event, armor and configs. Server receives key intent; computes state/damage/targets; only sends visuals. Red test then green, independent QA. |
| Fall | always on, no cost. L1..10 10/20/30/35/40/45/50/57/63/70% approved prototype. Active native Speed L4/7/10 safe 20/23/25, only excess (L10 30 blocks = 5 excess when native safe distance ≤25 and ordinary fall), verify continuity. Ordinary HP loss cap max(0,H−1), no actual heal. Pre before absorption: don't blindly cap to H−1 there; verify locked pipeline, defer only early fall-specific clamp if needed. Real fire/silver/void/boss/admin separate. |
| Aura | rank7/full original set; R9 3D; 6s/25s/0.5 drop; self −15%, other permitted players/mobs −50%, LOS/Guard/max overlap. Self not immune. No visible field. Foreign projectiles −50% candidate, own exempt only from own aura proposed; tested allowlist, no per-tick decay, collision/lifetime/escrow safe, unsupported unaffected. |
| Cane | range 15 outbound, original item/charge and native drink, one legal direct HP-damaging hit; mob +150, player +300, cap600, commit once on settle, no return hit/double native harvest; full inventory/death/relog/crash escrow. |
| Regen | 3600=12 drops, 100HP total by 36/HP; target 8/4/3t then L10 3/2t 4 hearts/s. No second heal call, change native heal-only threshold/debit atomically, no changing global 75/hunger/sun; native75/RNG fallback, compare A/B/C/D. |
| Silver | verified genuine direct sword ID ×2, Fire Aspect ×3 total direct (not ×4/+ ×2), native burn ×2 separately; measure TTK and other effects. |
| Visuals | existing Crimson Court armor/cane, no geometry copy or replacement. Observer subdued red armor glow; caster dark-red wave behind hotbar; foreign dark blur vignette, no real suffocation; heart overlay actual applied healing, no new FOV. No field ring/dome/circle; reject any image with visible boundary. Independent optional Velocity/Crimson Court client bridges. Steadfast standalone not bundled. |

## Complete one ticket
- Lock inputs: feature + D-ID, branch/worktree, allowed paths, pinned hashes, verified hook evidence; if missing -> baseline spike/blocked, not production implementation.
- Write behavioral RED test and record result; implement the smallest scoped change; GREEN plus full suite, dedicated and actual event tests, compatibility gates. Feature flag, safe rollback, escrow reconciliation.
- Return report: stage, changed paths, approved-vs-candidate values, exact environment and hook order, expected vs observed, commands and RED/GREEN/full suite, logs/metrics/screenshots, rollback, blockers, next gate. Put evidence in reports/<stage>/ (redact secrets/PII). Independent QA and coordinator sign-off before merge; owner separately authorizes production/Common infra.
- Assets: reference ≠ production. Record provenance/rights/owner approval, file format/dimensions/alpha, import/shader method, visual variants and before/after screenshots. Keep native models unchanged; if render adapter cannot safely use authorized provider, validated fallback or block. Actual screen UI above effect, shader off/reduced/static, no new armor/item IDs.

## Common mistakes
- “The demo works” without exact profile/tests → mark unverified; no deploy.
- “Immortality can handle fall” → FIRE_RESISTANCE edge and real absorption ordering; only fall-only floor, never generic resurrection.
- “Self immunity” → 15% self movement slow, own projectile exemption only a proposed policy; never ignore foreign permitted effects.
- “Nice-looking aura ring” → reject; outside appearance only subdued armor emission, no geometry. Do not convert generated screenshot into gameplay texture or copy source model.
- “Use quick broad mixin/duplicate blood” → narrow vetted hook or block. No hard client dependency on server. No inferred registry IDs, unapproved GitLab edits, upstream code/assets or direct SSH.
