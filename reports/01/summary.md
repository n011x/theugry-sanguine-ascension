# Stage 01 · сводка сборки, загрузчика и CI

**Дата:** 26–27.12.2026  
**Ветка:** `rnd/sa01-foundation` (от `b71280fd1779579fc125baa6a2842c6e09740e8c`, локальные изменения без коммита)  
**Статус этапа:** **В РАБОТЕ (не закрыт)**.  
- Подзадача **сборки, fail-closed проверки Witchery и загрузчика (`common` + `Dist.CLIENT`)** — **PASS** (независимая проверка Neon).  
- Этап **Stage 01 в целом** — **НЕ ЗАВЕРШЁН** (отсутствует реализация `dev.sanguine.ascension.core`, SERVER-конфиг, C2S-пакеты, очистка жизненного цикла и исполнение JUnit-тестов). К слиянию, выпуску и этапам 02+ допуска нет.

---

## 1. Конфигурация и пины Stage 01

| Параметр | Зафиксированное значение |
|---|---|
| Mod ID / версия / сторона | `sanguine_ascension` / `0.1.0-dev` / `BOTH` |
| Minecraft / NeoForge | `[1.21.1]` / `[21.1.268]` |
| Java / Gradle / ModDevGradle | Java `21` (`--release 21`, UTF-8) / Gradle `8.11.1` (offline, `--no-daemon`) / `net.neoforged.moddev` `2.0.123` |
| Witchery (`compileOnly` + `testCompileOnly`) | `[0.5.43+mc1.21.1]` (`AFTER`, `BOTH`), обязательный `-PwitcheryJar=...` с проверкой SHA-256 `8f3cbe8e38edf3973b9ea3d11933daaf7a8fd26ee7ffe562eccd75a54785eaa1` |
| JUnit Jupiter | `5.11.4` (`junit-platform-launcher`) |
| Собранный артефакт (только загрузчик) | `sanguine_ascension-0.1.0-dev.jar`, SHA-256 `c4ad77eb95c0bfa71ec08754fe2cd812efdb1ca016cb54713d9f9a27f65bb49e` |

---

## 2. Пройденные проверки (фактические значения)

| Проверка | Результат | Фактические значения и доказательства |
|---|---|---|
| **Fail-closed сборка (нет `-PwitcheryJar`)** | **PASS** | `exit 1`, конфигурация отклонена с `Missing required -PwitcheryJar=`. |
| **Fail-closed сборка (чужой JAR)** | **PASS** | `exit 1`, тестовый JAR (`geckolib-neoforge-1.21.1-4.9.6.jar`) отклонён по `Witchery JAR SHA-256 mismatch`. |
| **Детерминированность артефакта** | **PASS** | Две чистые сборки (`6s` и `5s`) дали идентичный SHA-256 `c4ad77eb95c0bfa71ec08754fe2cd812efdb1ca016cb54713d9f9a27f65bb49e`, метки времени zip `1980-02-01 00:00:00`. |
| **Гигиена JAR и изоляция сторон** | **PASS** | В JAR ровно 2 `.class` файла (`SanguineAscension`, `SanguineAscensionClient`), `MANIFEST.MF`, `neoforge.mods.toml`. 0 встроенных зависимостей/QA-проб; анализ constant pool подтвердил **0** клиентских символов в `SanguineAscension.class`. |
| **Холодный старт dedicated-сервера** | **PASS (загрузчик)** | `69` модов (`68 + SA`, без клиентских JAR), `Done (31.101s)!`, loopback `127.0.0.1:26479`, маркер `common=1`, `client=0`, `0` WARN/ERROR/FATAL от `sanguine_ascension`, `0` упоминаний QA-проб, чистый `stop` (сохранены все 11 измерений, `exit 0`). |
| **Full-клиент (с Crimson Court `2.0.1` и Velocity `0.1.1`)** | **PASS (загрузчик)** | `92` мода (`91 + SA`), вход на сервер, маркеры `common=1`, `client=1`, `424` достижения, `0` WARN/ERROR от `sanguine_ascension`; замеры игрока `Health=20.0f`, `movement_speed=0.10000000149011612`. |
| **Bare-клиент (без Crimson Court и Velocity)** | **PASS (загрузчик)** | `90` модов (`полный профиль без двух визуальных модов`), вход на сервер, маркеры `common=1`, `client=1`, `424` достижения, `0` WARN/ERROR от `sanguine_ascension`; замеры игрока `Health=20.0f`, `movement_speed=0.10000000149011612`. |
| **Локальный CI `--artifact-only`** | **DIAGNOSTIC (`INCOMPLETE`)** | `./scripts/verify-foundation.sh --artifact-only` завершился `exit 0` и явно вывел `STATUS: INCOMPLETE (diagnostic --artifact-only; tests skipped — not a full verification pass)`. Не считать полным проходом CI. |
| **Полный локальный CI (по умолчанию)** | **FAIL (ожидаемый red compile)** | `./scripts/verify-foundation.sh` завершился `exit 1` на `:compileTestJava`. **21 JUnit-тест написан** (`IntentTest`, `ServerPolicyTest`, `IntentGateTest`), **0 скомпилировано, 0 исполнено**. Это **red compile**, а не поведенческий RED. |

Примечания к логам runtime-дыма (независимый diff Neon против baseline Gate 00):
- На сервере 2 дополнительных `SocketException: Connection reset` вызваны принудительным завершением клиентов (`SIGINT`) после замеров; 1 предсуществующая ошибка `RuntimeDistCleaner` относится к `witchery_forbidden_magic`.
- На клиентах `WARN`/`ERROR` совпадают с фоновым шумом baseline (Distant Horizons, Xaero, `pride`, переключение аудиоустройства macOS, тайминги JEI); регрессий от `sanguine_ascension` нет.
- Никаких конфигов или сохранённых данных аддон на данном этапе не создаёт; геймплей полностью выключен.

---

## 3. Что осталось до закрытия Stage 01

1. **Реализация `dev.sanguine.ascension.core` (отложено из-за квоты Codex):**
   - `Intent` (`AURA`/`THROW`, `wire()`, `decode(int)` с `IllegalArgumentException`),
   - `IntentGate` (`admit(UUID, long)`, `logout(UUID)`, `clear()`),
   - `ServerPolicy` (`record(boolean aura, boolean caneThrow)`, `disabled()`, `allows(Intent)`, fail-closed на любые `true`).
   - Пройти цикл: компилируемые заглушки (**поведенческий RED** на 21 JUnit-тесте) → реализация (**GREEN**).
2. **Сетевая и конфиг-обвязка Stage 01:**
   - Валидируемый `SERVER`-конфиг (fail-closed при попытке включить фичи Stage 02+).
   - Минимальные версионированные C2S-намерения (`aura` / `throw`) с обработкой на main thread, проверкой `IntentGate.admit(...)` **до** `ServerPolicy.allows(...)` и очисткой на `PlayerLoggedOutEvent` и остановке сервера.
   - Реальные тесты спама пакетов, невалидных/неаутентифицированных намерений и перезапуска.
3. **Устранение расхождений каркаса (замечания независимого ревью Neon):**
   - Выровнять `gradle.properties`: убрать широкие неиспользуемые диапазоны версий (`[1.21.1,1.22)`, `[21.1.0,22)`, `[0.5.43,0.5.44)`) в пользу точных пинов из `neoforge.mods.toml`, и согласовать `mod_group_id` (`tech.theugry.sanguineascension`) с Java-пакетом `dev.sanguine.ascension`.
4. **Финальная приёмка Stage 01:**
   - Зелёный `./scripts/verify-foundation.sh` (без `--artifact-only`).
   - Повторный последовательный dark-launch smoke (`server` → `client` → `bare`) и независимое ревью Neon.

---

## 4. Ограничения и откат

- **Ограничения текущего прогона:** один клиент за раз (последовательный запуск с файловой блокировкой), прямой dev classpath NeoForge (лаунчер не проверялся), отсутствие тестов серебра и PvP, открытая проблема OpenPAC в общем smoke.
- **Откат локального стенда:** остановить тестовый сервер/клиент и удалить `sanguine_ascension-0.1.0-dev.jar` из каталогов модов тестовых клонов; конфигов и данных мира аддон не создавал. Исходные профили Gate 00 и общие репозитории не изменялись.
