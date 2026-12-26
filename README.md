# Sanguine Ascension — THEUGRY

**Gate 00 завершён для перехода к каркасу. Загрузчик Stage 01 собран и проверен в игре. Серверная логика, сетевые тесты и VFX ожидают реализации** · 27.12.2026.
Рабочее имя (не утверждено). Приватный R&D-репозиторий владельца; не источник production-профиля.

## Цель
Расширить вампира Just Another Witchery Remake: контролируемое поле замедления, возвращаемый бросок штатной трости-клинка, равномерная автоматическая кровавая регенерация с ростом на 3/7/10 (цель L10 — предварительно 4 сердца/с при 20 TPS, 36 blood за HP), бесплатная ранговая защита от падения и запрет смерти от обычного падения. Серебряный меч ×2, серебряный меч с Fire Aspect ×3 прямого удара против вампира; оба летальны. Сохранить оригинальную кровь, уровни, способности, предметы и другие источники смертности. Стойкость — отдельное ванильное зачарование. Native — контрольный baseline; новый режим только после проверки совместимости и баланса.

## Начало работы агенту
- [Передача разработки и следующая задача](docs/HANDOFF.md)
- [Проверки оригинального Witchery и ограничения Gate 00](reports/00/summary.md)
- [Сборка и игровые проверки Stage 01](reports/01/summary.md)
- [Промпт запуска HerdR](PROMPT_HERDR.md)
- [Проектный skill](.agents/skills/sanguine-ascension-builder/SKILL.md)
- [Методология сборки](docs/BUILD_METHODOLOGY.md)
- [Порядок этапов и критерии приёмки](docs/IMPLEMENTATION_PLAN.md)
- [VFX, промпты Nano Banana 3 и требования к ассетам](docs/VFX_HANDOFF.md)
- [7 утверждённых визуальных референсов и manifest](references/README.md)

Продолжайте с Stage 01 по [правилам оркестрации](docs/ORCHESTRATION.md). 26.12.2026 утверждены движимое тёмно-багровое пламя из грудного кристалла вокруг персонажа и непрерывное вращение клинка на вылете и возврате.

## Контекст и зафиксированный стек
Minecraft Java 1.21.1 / NeoForge 21.1.268 / Java 21; Witchery 0.5.43, GeckoLib 4.9.6. Версия Witchery из THEUGRY pack.lock.json на main: SHA-256 8f3cbe8e38edf3973b9ea3d11933daaf7a8fd26ee7ffe562eccd75a54785eaa1. Сверено с публичным JAR. Не утверждение о фактическом production-профиле.
Crimson Court 2.0.1 (client-only, оригинальные предметы Witchery); Velocity 0.1.1 (client-only); Guard — серверные правила PvP/регионов. Guard — обязательная верифицированная серверная интеграция для PvP, fail-closed; Crimson Court и Velocity — независимые client-only модули, optional bridges/fallback; Steadfast — отдельное зачарование, не hard dependency.

## Документация
- [Аудит сборки и оригинала](docs/AUDIT.md)
- [Принятые решения владельца 0.4](docs/DECISIONS.md)
- [Регенерация: повторный аудит, расчёты и A/B-протокол](docs/REGENERATION.md)
- [Стойкость — отдельная задача общей сборки, контракт интеграции](docs/STEADFAST_HANDOFF.md)
- [Геймдизайн, прогрессия, лор и VFX](docs/GAMEPLAY.md)
- [Отдельное лор-ревью и черновик guidebook](docs/LORE.md)
- [Метание трости: подробная спецификация и аудит крови](docs/CANE_THROW.md)
- [Пелена крови: согласованная AOE, снаряды, counterplay и VFX](docs/AURA.md)
- [Мягкое падение: ранговая устойчивость, safe landing в Speed](docs/FALL.md)
- [Техническая архитектура и контракты](docs/ARCHITECTURE.md)
- [Матрица тестов и дорожная карта](docs/VALIDATION.md)
- [Правила работы агентов](AGENTS.md)

## Решения и открытые вопросы
Задано Иваном: separate aura/throw buttons, aura radius 9 blocks (owner), self slow 15%, other players/mobs 50%, projectile slowing approved in principle (candidate 50% for supported foreign projectiles, own excluded), no visible field border; dim red armor glow, owner bottom-hotbar wave, target dark blurred suffocation-style vignette (visual only), 15 blocks, throw hit reward proposed: 150 blood per eligible mob, 300 per player (replaces previous 3-hit rule), native Shift+ПКМ; original Witchery ranks 1–10. Steadfast standalone. Passive ranked regen 3/7/10: reduce rate and blood cost; 12 drops must fund five standard 20 HP health bars (100 HP → 36 blood/HP), native cap unchanged. Silver ×2, with Fire Aspect ×3 (not ×4), original fire ×2; ordinary fall nonlethal; passive ranked reduction and safe fall distance ~20–25 blocks during native Speed/high jumps (approved prototype stages 20/23/25 at L4/7/10; permanent mitigation L1–10 10/20/30/35/40/45/50/57/63/70%). Actual game measurements required.
Предлагается: base vamp set aura, BOTH addon, optional client bridges; regen 1 HP per 8/4/3t at L1–2/3–6/7–9; L10 alternate 3/2 ticks = 4 hearts/s at 20 TPS (−20% from earlier 5). 36 blood/HP; native 75/RNG is control and safe rollback. 12 drops=3600=100 HP; five standard bars excluding other blood costs and nonstandard maxHealth. AUTO, optional conservation pause subject to approval; measure balance before production.

## Границы
В этой версии только документы: ни исходников Witchery, ни извлечённых моделей, ни JAR, ни секретов, ни изменений GitLab/сервера. Не деплоить. Перед разработкой повторно сверить main, исходники интеграций и реально доставляемый профиль. Сторонний код не копировать; пользоваться публичными API и собственным clean implementation.
