# VFX handoff и Nano Banana 3 prompts

Scope 26.12.2026: owner approved seven submitted references, six WebP + one MP4. [Manifest and direct refs](../references/README.md) are authoritative for art direction D11; original game models, actual gameplay HUD and runtime verification still authoritative for geometry and logic. These are visual references, not finished shaders/models/textures/sounds. No visible field geometry, no new armor/cane, no landing/fall asset.

## Approved production direction (D11)
- Observer: [armor reference](../references/aura/armor-crimson-aura.webp) — flowing animated dark crimson magical flame from chest crystal, tightly wraps character's shoulders, arms and cloak hem, follows active body/model pose and movement; subtle red emissive pulse at crystal. No real fire or damage, stationary zone, circle/dome/visible boundary. This supersedes prior minimal glow-only direction. Avoid overly bright opaque flames and huge particle clouds.
- Caster: [dungeon](../references/aura/caster-hud-dungeon.webp) and [forest](../references/aura/caster-hud-forest.webp) are two compatible views of one lower-screen wave profile, not two distinct abilities. Smooth fade/pulse, HUD drawn above. Target: [vignette](../references/aura/target-vignette.webp) darkness/blur visual-only, center sharp.
- Healing: [heart pulse](../references/healing/heart-pulse.webp) reference, actual healed hearts only, preserve current native HUD including special hearts; do not hardcode generated 9×9/grid or written color/timing values without actual native asset+UI check. 
- Cane: [storyboard](../references/throw/cane-throw-storyboard.webp), [motion video](../references/throw/cane-throw-motion.mp4) are motion references. Continuous transverse-axis end-over-end rotation outbound AND returning, including reversal, align to hand at catch. Keep current original model, trail tightly attached; no extra damage/stack or visual duplication. Reference video has audio stream; not an approved SFX/music asset and do not extract/use it for game.
- Earlier generation prompts below are historical and optional for further technical mask extraction (never supersede D11). In old prompts, 'no flames' means no ordinary fire/flash, not the approved magical dark flame on the armor. User accepted the visual outputs; 04 masks and 07 optional projectile timing images not required before engineering.

## Outputs to request (only if needed for developer)
- Use approved refs first; do not regenerate them. Generate/reconstruct clean technical masks only if useful. Do not make production assets from composited sheets.
- Generate at native screenshot aspect ratio 16:9, high resolution, same scene/hud; keep master clean. Technical grayscale masks are references; actual shader masks should be reconstructed with proper alpha/luma, low-band smooth gradients and independent strength parameters. Inspect actual file metadata and alpha before using; if no alpha, clean verified luma mask or reconstruct, do not treat checkerboard as transparent. Never blindly copy model-generated UI icons or game textures. 
- Existing approved assets: actual model/sheet used only as authorized reference, no duplication. Preserve wide/slim geometry and approved ruby emission. Emissive render supports third person; use explicit owner-active versus foreign affected roles (different scores). Render own bottom wave behind hotbar, target dark blurred edges, actual effective foreign slow drives intensity, no real oxygen/HP mechanic; nonstrobe and fade .2–.4s candidate. Shader off/reduced/static, no second FOV, central zone and HUD sharp. Native blood/HP and heal events only; pulse overlay separate, no fake fill or hearts.
- Cane: 15 blocks outbound server; contact or range returns, continuous end-over-end spin exact original unsheathed model outbound and returning incl. turnaround; no return hit. Use existing optional model provider after verified API; reference is motion only. Confirm world/camera scale and animation timings in game, no server visual classes.
- Projectile lane: invisibility of aura enforced; visual cue from actual movement, not field geometry. Separate candidate extra wisps from owner approved required VFX; no new VFX by default.
- Production artifact manifest: asset ID/use, reference file/path provenance/rights, version/hash, author/owner approval, shader/texture/render format and alpha mode, dimensions, import namespace, behavior parameter, fallback static, before/after screenshot, perf impact, QA result.
- Link to references/README.md for local path convention; seven user-provided approved originals already uploaded; additional outputs require permission. Never include unapproved generated reference as production asset. Runtime rendering remains pending.

## Prompts (English, copy independently)

### 01 — Свечение брони
Референс ID: `armor-aura`

```text
Attach the approved Crimson Court vampire armor reference (front, three-quarter, back). Do not redesign any geometry, silhouette, cloak, metal, leather, ruby or colors. Create a high-quality Minecraft 1.21 in-engine VFX reference sheet, same exact armor and camera in four sequential states: inactive, faint deep-crimson emissive activation, steady restrained dark-red glow from selected existing seams and ruby details, soft fade-out. Nighttime neutral stone courtyard, realistic Minecraft voxel materials, no cinematic postprocessing, no oversaturation. Glow must emanate only from the armor; no ground ring, no visible radius, no sphere, no dome, no circular particles, no beams, no magic glyphs, no additional armor. Keep the armor recognizable and readable. Output a 16:9 comparison, four separate equal panels without text. This is an emissive material and timing reference, not a new armor design.
```

### 02 — Первый вид: владелец ауры
Референс ID: `caster-hud`

```text
Use an actual Minecraft 1.21.1 first-person gameplay screenshot of THEUGRY as the base. Preserve the world, camera, existing hand/item, native HUD, hotbar, HP, blood icons and crosshair exactly. Visualize Blood Veil as a very subtle, translucent, dark garnet-red wave rising from the bottom screen edge BEHIND the hotbar, irregular soft asymmetrical flowing wisps fading into clean space well below the crosshair. It feels like controlled blood magic, not flames or liquid splatter. Keep upper 75% of the view unchanged and the hotbar and hearts fully readable, no colored wash or vignette for caster, no weapon or camera redesign, no extra printed UI. Produce three matched 16:9 frames: fade-in, steady soft wave, fade-out; same pixels in untouched regions; no text, no ring, no visible field.
```

### 03 — Первый вид: цель ауры
Референс ID: `target-vignette`

```text
Use an actual Minecraft 1.21.1 first-person gameplay screenshot of THEUGRY. Keep the exact camera, block geometry, crosshair, items, hotbar, health, blood/food and all UI sharp. Create a restrained dark charcoal-burgundy peripheral vignette with gentle softness/blur at the corners, a subtle tightening sensation like breathlessness, and a wide clear central aperture. The effect is supernatural pressure, not injury or horror gore. Show three matched intensity frames: entering, steady at 50% slow, fading after leaving. Put HUD above the effect, no actual suffocation icons, no red damage overlay, no tunnel blackout, no FOV zoom, no radial speed lines, no ring or visible aura boundary, no invented game UI. Same 16:9 composition and unobscured center.
```

### 04 — Маски для шейдера / texture study
Референс ID: `vfx-masks`

```text
Create two independent technical VFX texture references for a Minecraft screen-space shader, exported as separate images, not a gameplay screenshot. A: soft grayscale irregular low wave gradient restricted to the bottom quarter of the frame, smooth top fade, subtle layered wisps with continuous tonal variation, black elsewhere. B: grayscale feathered edge vignette mask, dark corners to clear center; reserve the central 60% as fully clear; smoothly curved gradients, subtle asymmetry, no hard boundary. Both 16:9, single-channel luma concept, clean flat unlit 2D, no text, icons, frame, checkerboard, baked scene, sparks, flames, circular geometry, banding or hard steps. If alpha can be exported, use real transparent alpha with clean edges; otherwise use a solid black background for controlled grayscale luma reconstruction and state no alpha is present. The developer will rebuild shader uniforms for intensity, fade and pulse; this is a mask reference, not a baked screen overlay. Generate A and B separately.
```

### 05 — Кровавая регенерация / HUD hearts
Референс ID: `healing-hearts`

```text
Use the actual existing THEUGRY Minecraft HUD and vanilla-style pixel heart grid as a scale reference. Render a technical motion-style sheet showing a single already-filled heart with a subtle deep-red emissive contour, becoming bright blood-crimson during a real healing pulse then fading back to the existing heart. Four sequential stages at identical native pixel scale, each separately aligned on a clean transparent or solid black background; sharp Minecraft pixel-grid contours, restrained red light, no additional hearts, no golden absorption hearts, no HP meter redesign, no text, no particle burst, no blood splashes, no flame. Preserve distinctions between full, half, empty, absorption, poison/wither and hardcore hearts; focus on overlay only, not replacements. Design for gentle non-strobing pulse. Include a separate 16:9 HUD mockup illustrating the pulse without obscuring any UI.
```

### 06 — Метание клинка-трости
Референс ID: `cane-throw`

```text
Attach the approved THEUGRY vampire cane sword reference and approved vampire armor reference as strict design anchors. Preserve exactly the original open blade/cane geometry, ruby emissive, proportions, color and voxel details. Create a six-frame Minecraft 1.21 in-game combat animation reference sheet, third-person side/three-quarter fixed camera, same dark courtyard and character. Frames: ready with unsheathed cane sword, compact natural release from hand, the same physical blade spinning edge-on in a controlled forward arc at medium range, contact or max-range end, same blade returning fast along its path without another hit, catch in owner's hand. Make spin readable using restrained dark-red/steel afterimage attached to the blade only; no cloned projectile, no blade shape changes, no laser blade, no oversized magic trail, no aura ring, no explosions, no extra hit on return. Preserve exact avatar pose logic and Minecraft block scale; no cinematic camera jumps. Six equal 16:9 panels without captions, production motion reference, not finished 3D or sprite assets.
```

### 07 — Снаряд внутри невидимой ауры (опционально)
Референс ID: `projectile-slow`

```text
Create matched three-panel high-quality Minecraft 1.21 gameplay VFX timing reference with same fixed side-on camera, approved Crimson Court vampire armor glowing faint dark crimson only. Show a normal arrow entering the invisible Blood Veil region; next frame it has traveled a visibly shorter distance over the same time; final frame it resumes its normal flight after leaving. Arrow retains its vanilla shape, trajectory and collision; no barrier, forcefield, ground circle, sphere, time-stop bubbles, deflection, bullet trail lasers or new magic. No visible field geometry or markers; use the arrow pose and position and consistent background to communicate slowing. No extra damage or projectile copies in any individual panel. Keep the caster's armor dimly emissive. This is a reference for movement timing, not a shader or change to gameplay. No text; developer verifies physical trajectories separately.
```
