# Оркестрация HerdR — Sanguine Ascension

**Стартуем с Astra 6.3 High** как координатора/ведущего архитектора, если этот профиль доступен локально в HerdR. Причина: gameplay hooks Witchery, lifetime/escrow трости, server-authority, смерть/absorption, отдельный VFX client pipeline — задачи с несколькими зависимостями и высокими рисками регрессии. Не просить модель генерировать весь аддон за один проход. Если Astra 6.3 High недоступна, назвать фактически доступный сильный эквивалент и сообщить замену владельцу. Никаких выдуманных CLI, model IDs или путей checkout. 

## Матрица ролей
| Роль | Модель предпочтительно | Ответственность |
|---|---|---|
| Координатор | Astra 6.3 High | Ведёт stage board, документы, hook evidence, принимает решения, code review, интеграцию; не пишет всё самостоятельно |
| Core worker | Astra High / сильный Codex | Native Witchery/GUARD/NeoForge адаптеры, сложные hooks, серверный pipeline, escrow, проверяемые тесты |
| QA/build worker | Gemini Neon (AntiGravity) | Reproduce baseline, local dedicated + clients, CI/run, profile lock, игровые измерения, независимая QA, сборка и артефакты |
| VFX worker | Astra High (либо сильный graphics worker) | Реализация approved D11 refs в существующих Crimson Court и Velocity renderer contracts; shader/masks/animation, никакой новой модели |
| Review worker | Отличный от автора критического кода (Neon/Codex по доступности) | Spec/security/compat review, Guard permission/escrow invariants, тесты; лор/арт при необходимости как узкий ticket |

Один ответственный на stage. Какая модель действительно есть — проверить в локальном HerdR перед распределением. Использовать skill .agents/skills/sanguine-ascension-builder/SKILL.md, AGENTS.md и Common. Не раскрывать чужие credentials/профили. Добавлять workers только по независимому scope; не запускать массовую генерацию.

## Порядок исполнения с gate
1. Оркестратор принимает PROMPT_HERDR.md, читает DECISIONS, AUDIT, BUILD_METHODOLOGY, IMPLEMENTATION_PLAN, VALIDATION, соответствующие feature docs, VFX_HANDOFF и references manifest. D11 = актуальный визуальный контракт: body-attached dark flame from ruby и blade transverse continuous spin обе стороны.
2. **Первый запуск — только Stage 00.** Coordinator назначает Neon worker read-only проверку текущих GitLab theugry/common/studio через авторизованный MCP, реального pack.lock, runtime профиль/версии/side/mod IDs, native Witchery mechanics + blood registry + actual silver item + Guard. Core worker параллельно исследует допустимые hooks без правки проекта, если независимая среда. Не подменять live baseline старым статическим JAR-аудитом. Командный цикл: получено -> проверено -> gate passed/blocked. При недоступности MCP или runtime — BLOCKED и отчет что требуется; не выдавать выдуманный результат.
3. Далее Stage 01: приватный worktree/branch, зафиксированный build, test-first isolated feature flags. При наличии разрешения на private development после Gate00 — stages 02/03/05/06 в порядке зависимостей (05 escrow до совместимости 04 с cane). Projectiles 04 after living aura 03, unsupported fallback. Stage 07 VFX после авторитетных состояний; концепты/рефы приняты, новую генерацию не делать без нужды. Stage 08 combined test, Stage 09 private RC. Stage 10 только отдельным согласованием production + Common release gates.
4. На каждый ticket coordinator отдаёт worker: stage ID/task, decision IDs, exact repo/commit/lock, relevant full specs, authorized paths, disjoint worktree, required test cases & evidence, forbidden changes, acceptance. Worker возвращает branch SHA, changes, RED/GREEN/full suite, actual logs/metrics, screenshots/video, unknowns, rollback. Reviewer independent, coordinator merges only after review. Review scope: spec compliance, duplication/native lifecycle, permissions, server/client separation, TPS/FPS, escrow.
5. User-facing status: этап, state (NOT STARTED / IN PROGRESS / BLOCKED / VERIFIED), elapsed, конкретные результаты, оставшиеся риски. Не объявлять разработку законченной до реального test evidence. Если требуется решение владельца (изменение baseline, scope, API/license, release) — остановить соответствующую ветку, продолжить независимую. Не спросить разрешение заново на каждую безопасную read-only проверку, не обойти обязательный gate. No direct production changes / SSH / public publishing.

## Gate00 достаточный пакет
- Reproducible actual heads/hash/config, Common rules + official/current runtime entrypoint, core deps, authorized access.
- Native baseline: rank/blood, regen cost/cadence, cane native functions, damage exceptions/absorption, Speed/fall, actual silver IDs and merged blood data, Guard/PvP, live dedicated 2 clients or clearly marked blocker.
- Map of verified API/event ordering/side/availability; exact names from source/JAR and evidence, no fabricated.
- Reports template in BUILD_METHODOLOGY documented. After passing, lock tested baseline and next ticket Stage01.
 
## Output gate
Do not deploy or edit shared theugry/common/studio even if build succeeds. User-owned private repo only; if public dependency requires a license check, verify first. All seven refs are internal approved guidance, source models stay in authorized source repositories. 
