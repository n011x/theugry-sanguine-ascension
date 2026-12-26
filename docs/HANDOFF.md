# Передача разработки (Handoff) — Sanguine Ascension

**Дата снимка:** 27.12.2026  
**Репозиторий:** `n011x/theugry-sanguine-ascension` (приватный R&D, не production)  
**Текущая ветка:** `rnd/sa01-foundation` (база `b71280fd1779579fc125baa6a2842c6e09740e8c`; локальные изменения без коммита — git, коммиты и публикацию ведёт только владелец)  
**Текущий статус:**
- **Gate 00:** **PASS только для приватного Stage 01** (выключенный каркас, флаги off). Этапы 02–07 ограничены незакрытыми проверками; этапы 08–10 и релиз не одобрены.
- **Stage 01:** **В работе (не завершён)**. Сборка, fail-closed проверка Witchery, локальный CI-скрипт и загрузчик (`common` + `Dist.CLIENT`) проверены и приняты на уровне подзадачи загрузчика. Серверный домен `dev.sanguine.ascension.core`, SERVER-конфиг, C2S-пакеты, очистка жизненного цикла и исполнение JUnit-тестов **ещё не завершены** (реализация на Codex была отложена из-за квоты).

---

## 1. Точка входа в репозиторий и порядок чтения

Начинать работу с корня репозитория строго в следующем порядке:

1. [README.md](../README.md) — общий статус, цель и ссылки.
2. **Этот документ** (`docs/HANDOFF.md`) — актуальная точка продолжения, точный API следующей задачи и границы ответственности.
3. Сводки проверок:
   - [reports/00/summary.md](../reports/00/summary.md) — результаты Gate 00 (нативный Witchery, пробы, ограничения).
   - [reports/01/summary.md](../reports/01/summary.md) — результаты Stage 01 (каркас, загрузчик, CI, остаток).
4. Правила и методология:
   - [AGENTS.md](../AGENTS.md)
   - [.agents/skills/sanguine-ascension-builder/SKILL.md](../.agents/skills/sanguine-ascension-builder/SKILL.md)
   - [docs/DECISIONS.md](DECISIONS.md) (D01–D11 — приоритет над ранними предложениями)
   - [docs/AUDIT.md](AUDIT.md)
   - [docs/BUILD_METHODOLOGY.md](BUILD_METHODOLOGY.md)
   - [docs/IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md)
   - [docs/ORCHESTRATION.md](ORCHESTRATION.md)
   - [docs/BUILD.md](BUILD.md)
5. По мере перехода к конкретному этапу — полные профильные спецификации: [ARCHITECTURE.md](ARCHITECTURE.md), [VALIDATION.md](VALIDATION.md), [FALL.md](FALL.md), [AURA.md](AURA.md), [CANE_THROW.md](CANE_THROW.md), [REGENERATION.md](REGENERATION.md), [STEADFAST_HANDOFF.md](STEADFAST_HANDOFF.md), [VFX_HANDOFF.md](VFX_HANDOFF.md), [references/README.md](../references/README.md).

---

## 2. Критически важные разграничения (не путать)

1. **Пробы baseline (Gate 00) ≠ аддон Sanguine Ascension.**  
   В Gate 00 использовались временные внешние QA-модули `probe`/`probe2` (`-Dsa.qa=true`, вне репозитория аддона) для снятия трассы событий, реестра крови, нативного питья и скриншотов HUD. В аддоне `sanguine_ascension-0.1.0-dev.jar` **нет** QA-проб, миксинов, слушателей событий и игровых изменений.
2. **Принятый загрузчик ≠ завершённый Stage 01.**  
   Независимая проверка Neon подтвердила **только подзадачу загрузчика** (`SanguineAscension` + `SanguineAscensionClient`, холодный dedicated, full-клиент и bare-клиент, 0 WARN/ERROR от аддона). Полный Stage 01 **не закрыт**, пока не реализованы `core`, валидируемый SERVER-конфиг, версионированные C2S-намерения, очистка на logout/stop и не пройдён полный CI с тестами.
3. **Красный compile ≠ поведенческий RED.**  
   Сейчас `./scripts/verify-foundation.sh` падает на `:compileTestJava` (21 JUnit-тест написан, 0 скомпилировано и 0 исполнено), потому что классы `dev.sanguine.ascension.core` ещё не созданы. **Ошибка компиляции отсутствующих типов не является поведенческим RED.** Настоящий RED — это компилируемые скелеты типов, на которых JUnit-проверки падают по утверждениям поведения, после чего пишется реализация до GREEN. Режим `--artifact-only` является диагностическим (`STATUS: INCOMPLETE`) и не даёт допуска к закрытию этапа.

---

## 3. Зафиксированные версии и контрольные суммы

| Компонент | Версия / пин | SHA-256 / примечание |
|---|---|---|
| Minecraft | `1.21.1` | Точный диапазон `[1.21.1]` |
| NeoForge | `21.1.268` | Точный диапазон `[21.1.268]`, FML `4.0.45`, EventBus `8.0.5` |
| Java / Gradle | Java `21` (`--release 21`) / Gradle `8.11.1` | Offline, `--no-daemon`; wrapper-бинарники не коммитятся |
| ModDevGradle | `net.neoforged.moddev` `2.0.123` | Локальный кэш |
| JUnit Jupiter | `5.11.4` | `junit-platform-launcher` |
| Witchery (`compileOnly`) | `0.5.43+mc1.21.1` | `8f3cbe8e38edf3973b9ea3d11933daaf7a8fd26ee7ffe562eccd75a54785eaa1` (`BOTH`, `AFTER`) |
| Артефакт Stage 01 (загрузчик) | `sanguine_ascension-0.1.0-dev.jar` | `c4ad77eb95c0bfa71ec08754fe2cd812efdb1ca016cb54713d9f9a27f65bb49e` (детерминированный) |
| Guard (из Gate 00) | `4.13.1` | `3b2ade11b9c6814d54adf11b16f488a557c6905c4cef97b17da781c6c9308356` (в Stage 01 не подключается) |
| Crimson Court / Velocity (client-only) | `2.0.1` (`crimsoncourt-2.0.0.jar`) / `0.1.1` | Опциональные клиентские моды; не hard dependency |
| GeckoLib / ParCool / NeoVitae | `4.9.6` / `4.0.2.0` / `1.1.55` | Зафиксированы в Gate 00 |

---

## 4. Утверждённые решения D01–D11 и визуальные референсы (без нового дизайна)

Никакого нового дизайна, механик или визуальных концепций не вводить; действующий контракт зафиксирован в [docs/DECISIONS.md](DECISIONS.md), [docs/VFX_HANDOFF.md](VFX_HANDOFF.md) и [references/README.md](../references/README.md):

- **D01:** Steadfast — отдельное ванильное зачарование, не часть этого аддона.
- **D02 / D04:** нативный Witchery остаётся единственным источником истины по рангам 0–10, способностям, пулам крови, трости, броне, голоду и солнцу. Регенерация (Stage 06): цель 12 капель (`3600`) на 5 полос по 20 HP (`36 blood/HP`), детерминированные пороги 3/7/10 (кандидаты 8/4/3 тика, L10 — 3/2 тика = 4 сердца/с при 20 TPS), атомарное изменение только порога и списания лечения, без двойного лечения и с откатом на нативный `75/RNG`.
- **D03:** смертность Witchery сохраняется; серебро `×2`, серебро + Fire Aspect `×3` прямой удар (не `×4`), нативное горение `×2` отдельно; обычное падение нелетально. **Серебро сейчас отложено владельцем** до определения штатного предмета.
- **D05:** бросок трости (Stage 05) — 15 блоков, одно подтверждённое прямое попадание (`+150` моб / `+300` игрок, кап `600`), нативное Shift+ПКМ и ближний kill-harvest сохранены, без двойного начисления и без возвратного удара; escrow при полном инвентаре/смерти/перезаходе/краше. Обычного зомби нет в нативном реестре (кандидат — throw-only тег после согласования); скелет без крови.
- **D06–D10:** аура (Stage 03–04) — ранг 7, полный штатный сет, `R9`, 6 с / 25 с КД / 0.5 капли (`150`), владелец `−15%`, допустимые цели `−50%`, без видимой границы/купола/круга; снаряды (`−50%` чужие / свои исключены — кандидаты). Мягкое падение (Stage 02) — постоянное снижение `10/20/30/35/40/45/50/57/63/70%` (L1–L10), нелетальное обычное падение, безопасная высота в активном нативном Speed `20/23/25` блоков (L4/7/10, только превышение).
- **D11 (26.12.2026) — 7 утверждённых визуальных/motion референсов** (только внутренний референс в `references/`, **не** готовые игровые ассеты и **не** разрешение на публикацию):
  - `references/aura/armor-crimson-aura.webp` — движимое тёмно-багровое магическое пламя из нагрудного кристалла, окутывает тело и следует позе/движению (без реального огня и без видимой границы R9).
  - `references/aura/caster-hud-dungeon.webp`, `references/aura/caster-hud-forest.webp` — нижняя тёмно-красная волна HUD владельца.
  - `references/aura/target-vignette.webp` — тёмная размытая виньетка цели (только визуал, без механики удушения).
  - `references/healing/heart-pulse.webp` — отдельный пульс фактически восстановленных сердец.
  - `references/throw/cane-throw-storyboard.webp`, `references/throw/cane-throw-motion.mp4` — непрерывное вращение клинка end-over-end на вылете и возврате, включая разворот и плавный catch (аудио из видео не используется).

---

## 5. Незакрытые, отложенные и непроверенные области

| Область | Статус и влияние |
|---|---|
| **Квота Codex** | Ограничение квоты приостановило реализацию `dev.sanguine.ascension.core` и сетевой/конфиг-обвязки Stage 01. Тесты уже написаны Neon и ждут реализации. |
| **OpenPAC в общем smoke** | `pack.py smoke` (`build_guard(probe=True)`) падает с 29 ошибками компиляции (устаревшие импорты `xaero.pac`, `Zones.config`). OpenPAC нет в составе и **нельзя добавлять в baseline**. Не блокирует приватный Stage 01, но блокирует общий smoke и Guard-интеграцию (Stage 03/08/09). |
| **Серебро (D03)** | Отложено владельцем. В дампе `minecraft:item` (14 085 строк) нет ID с `silver`+`sword`, теги `c:ingots/silver` и `c:swords/silver` отсутствуют (`modernfoundry:sword` отключён флагом `forceIntegrationMaterials=false`). Новый меч не изобретать; блокирует часть Stage 02. |
| **Один клиент на стенде** | Владелец ограничил локальные прогоны на 8 ГиБ RAM одним клиентом (совместный запуск двух клиентов ранее давал тайм-аут и отставание до 220 тиков). Клиенты Stage 01 запускались последовательно. Блокирует PvP, 2-клиентный Guard и мультиплеерную проверку ауры (Stage 03/08). |
| **VFX (Stage 07)** | Не начат. Реализация отложена до готовности авторитетных серверных состояний (Stage 03–06). |
| **Непроверенные кейсы Gate 00** | Питьё из пустой (`cane=0`) и раскрытой (`unsheeted=1b`) трости; реальный прыжок со Speed и прерывание Speed в воздухе; полная матрица смертности (`H=0.5/1/9/20`, absorption, `FIRE_RESISTANCE`, ParCool, NeoVitae); варианты регенерации B/C/D, дробный дефицит HP, низкий TPS; запуск через пользовательский лаунчер (сейчас проверялся прямой dev classpath NeoForge). |
| **Расхождения каркаса Stage 01** | Зафиксированы независимым ревью Neon (`inspect01`): (1) `gradle.properties` содержит широкие неиспользуемые диапазоны версий (`[1.21.1,1.22)` и т.д.), тогда как `neoforge.mods.toml` и `verify-foundation.sh` требуют точных пинов; (2) `mod_group_id=tech.theugry.sanguineascension` расходится с Java-пакетом `dev.sanguine.ascension`. Выровнять до закрытия Stage 01. |

---

## 6. Распределение ролей и когда вызывать Neon

- **Владелец / Координатор (Astra High):** держит план этапов, решения, git-операции (коммиты, слияния, публикация), запускает локальные стенды при ограничениях песочницы, принимает вердикты QA и открывает следующие этапы.
- **Core-исполнитель (Codex при доступной квоте, либо Astra High / равноценный coding-воркер):** реализует домен `dev.sanguine.ascension.core`, валидацию SERVER-конфига, версионированные C2S-пакеты, main-thread обработчик и очистку жизненного цикла, а также устраняет расхождения в `gradle.properties`.
- **QA / Build / Независимый ревьюер (Gemini Neon / AntiGravity):** **не** автор критического серверного кода. Вызывать Neon:
  1. **После реализации и wiring Stage 01** — для независимого ревью кода, проверки прохождения всех JUnit-тестов (включая расширение тестов на конфиг/пакеты/спам/logout/stop), полного `scripts/verify-foundation.sh` (без `--artifact-only`) и повторного анализа логов dark-launch (dedicated + full + bare).
  2. **На следующих этапах (02–09)** — для воспроизведения игровых сценариев на локальном стенде, независимого ревью спецификаций/безопасности/совместимости, замеров MSPT/TPS и сборки доказательств в `reports/<stage>/`.

---

## 7. Точный контракт следующей задачи (Stage 01 · `dev.sanguine.ascension.core`)

### 7.1. Обязательный API (чистая Java 21, без зависимостей от NeoForge и Witchery)

Пакет: `dev.sanguine.ascension.core`. Создать ровно 3 доменных файла под существующий набор из 21 JUnit-теста (`src/test/java/dev/sanguine/ascension/core/{IntentTest,ServerPolicyTest,IntentGateTest}.java`):

1. `src/main/java/dev/sanguine/ascension/core/Intent.java`:
   - `public enum Intent { AURA, THROW }`
   - `public int wire()` — возвращает `0` для `AURA`, `1` для `THROW`.
   - `public static Intent decode(int wire)` — возвращает `AURA` для `0`, `THROW` для `1`; для любого другого `int` бросает `IllegalArgumentException`.

2. `src/main/java/dev/sanguine/ascension/core/IntentGate.java`:
   - `public final class IntentGate` с публичным конструктором без аргументов (`public IntentGate()`).
   - `public boolean admit(UUID sender, long tick)`:
     - пропускает первое валидное намерение игрока за серверный тик на данного отправителя **совместно по обоим видам `Intent`**;
     - отклоняет (`false`) `null` sender, отрицательный `tick` (`tick < 0`), дублирующий тик (`tick == lastTick`) и обратный тик (`tick < lastTick`);
     - при отказе **не** записывает и **не** перезаписывает сохранённую метку времени (избегать переполнения при сравнении `long`, включая `0L` и `Long.MAX_VALUE`);
     - разрешает последующие строго возрастающие тики.
   - `public void logout(UUID sender)` — очищает состояние отправителя (безопасно и идемпотентно при `null` или неизвестном UUID).
   - `public void clear()` — полностью очищает карту состояний (для остановки/сброса сервера).

3. `src/main/java/dev/sanguine/ascension/core/ServerPolicy.java`:
   - `public record ServerPolicy(boolean aura, boolean caneThrow)`
   - компактный конструктор **обязан** отклонять любые неподдерживаемые `true` (`aura || caneThrow`) исключением `IllegalArgumentException` (Stage 01 всегда fail-closed, ни одна фича не реализована).
   - `public static ServerPolicy disabled()` — возвращает `new ServerPolicy(false, false)`.
   - `public boolean allows(Intent intent)` — в Stage 01 всегда возвращает `false` (для `null` никогда не возвращает `true`), без мутации состояния и побочных эффектов.

**Инвариант порядка проверок:** `IntentGate.admit(authenticatedSenderUuid, serverTick)` выполняется **до** `ServerPolicy.allows(intent)`, и состояние хранится только для аутентифицированных онлайн-отправителей.

### 7.2. Пошаговый порядок выполнения и точные команды

1. **Поведенческий RED (сначала скелеты, затем тесты):**
   Создать компилируемые скелеты `Intent`, `IntentGate`, `ServerPolicy` (возвращающие заглушки без реализации) и выполнить:
   ```bash
   gradle --offline --no-daemon --max-workers=2 -Dorg.gradle.jvmargs=-Xmx1536m \
     -PwitcheryJar=/absolute/path/to/witchery-0.5.43+mc1.21.1.jar \
     test
   ```
   Зафиксировать падение именно по JUnit-утверждениям (а не `:compileTestJava`).

2. **Реализация и GREEN:**
   Реализовать полный контракт `Intent`, `IntentGate`, `ServerPolicy` и повторить команду `test` выше до 100% прохождения всех 21 тестов (0 failures, 0 errors, 0 skipped).

3. **Полный локальный CI (без `--artifact-only`):**
   ```bash
   WITCHERY_JAR=/absolute/path/to/witchery-0.5.43+mc1.21.1.jar \
     ./scripts/verify-foundation.sh
   ```
   Ожидаемый результат: код возврата `0`, fail-closed проверки пройдены, JUnit XML подтверждён (`tests > 0`, `failures == 0`, `errors == 0`, `skipped == 0`), инспекция JAR без клиентских символов и проб пройдена, две чистые сборки дали идентичный SHA-256.  
   *(Диагностический режим `./scripts/verify-foundation.sh --artifact-only` использовать только для проверки упаковки; он всегда печатает `STATUS: INCOMPLETE`.)*

4. **Завершение каркаса Stage 01 (следующий тикет после `core`):**
   - Подключить `ServerPolicy` к валидируемому `SERVER`-конфигу (fail-closed при попытке включить флаги).
   - Зарегистрировать минимальный версионированный C2S-пакет намерений (`aura` / `throw`, без клиентского состояния/целей/урона), исполнять обработчик на main thread с `IntentGate.admit(...)` до `ServerPolicy.allows(...)`.
   - Подключить очистку `IntentGate.logout(...)` на `PlayerLoggedOutEvent` и `IntentGate.clear()` на остановку сервера.
   - Устранить расхождения в `gradle.properties` (точные диапазоны версий и согласование `mod_group_id` с пакетом `dev.sanguine.ascension`).
   - Прогнать последовательный dark-launch smoke на локальном стенде (`prepare` → `server` → `client` → выход → `bare` → выход → `stop` сервера), затем передать ветку на независимое ревью Neon и приёмку координатору.
