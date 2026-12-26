# Build Guide — Sanguine Ascension

Stage 01 offline, reproducible Gradle build configuration for the `sanguine_ascension` BOTH-side NeoForge addon (`0.1.0-dev`).

## Pinned Toolchain & Dependencies

| Component | Version / Pin |
|---|---|
| Gradle | `8.11.1` (use system/CI Gradle; wrapper binaries are not committed) |
| Java | `21` (`JavaLanguageVersion.of(21)`, `--release 21`, UTF-8) |
| Minecraft | `1.21.1` |
| NeoForge | `21.1.268` |
| ModDevGradle | `net.neoforged.moddev` `2.0.123` |
| JUnit | `org.junit.jupiter:junit-jupiter:5.11.4` |
| Witchery (`compileOnly`) | `0.5.43+mc1.21.1`, SHA-256 `8f3cbe8e38edf3973b9ea3d11933daaf7a8fd26ee7ffe562eccd75a54785eaa1` |

## Fail-Closed Witchery Dependency

The Witchery JAR is **not** committed to this repository and is **not** downloaded at build time.
Provide the local JAR explicitly via `-PwitcheryJar=...`:

- Missing `-PwitcheryJar` fails configuration immediately.
- A non-existent or non-file path fails configuration immediately.
- Any SHA-256 mismatch against `8f3cbe8e38edf3973b9ea3d11933daaf7a8fd26ee7ffe562eccd75a54785eaa1` fails configuration immediately.

## Reproducible Offline Build Command

Ensure the Gradle cache (`GRADLE_USER_HOME`) already contains NeoForge `21.1.268`, ModDevGradle `2.0.123`, and JUnit `5.11.4`, then run:

```bash
gradle --offline --no-daemon \
  -PwitcheryJar=/absolute/path/to/witchery-0.5.43+mc1.21.1.jar \
  clean test jar
```

To verify fail-closed behavior in CI or locally:

```bash
# Expected to fail: missing -PwitcheryJar
gradle --offline --no-daemon help

# Expected to fail: wrong SHA-256
gradle --offline --no-daemon -PwitcheryJar=/absolute/path/to/wrong.jar help
```

## Deterministic Artifact & Clean Tree Guarantees

- Output archive: `build/libs/sanguine_ascension-0.1.0-dev.jar`.
- All archive tasks enforce `preserveFileTimestamps = false` and `reproducibleFileOrder = true`; manifest attributes exclude timestamps and machine-specific values.
- Generated outputs, Gradle caches, IDE files, logs, local run directories (`run/`, `runs/`), and `*.jar` files are excluded via `.gitignore`.
- No absolute local paths, credentials, or binary artifacts may be committed to tracked files.

## Local Foundation Verification Script

Run the portable offline verifier (`scripts/verify-foundation.sh`) with JDK 21, Gradle `8.11.1`, `python3`, and an explicit `WITCHERY_JAR` path:

```bash
WITCHERY_JAR=/absolute/path/to/witchery-0.5.43+mc1.21.1.jar \
  ./scripts/verify-foundation.sh
```

The default path verifies:
- fail-closed rejection when `-PwitcheryJar` is omitted or has a mismatched SHA-256;
- a clean offline build (`--max-workers=2 -Dorg.gradle.jvmargs=-Xmx1536m --no-daemon`) with mandatory JUnit test results (`NO-SOURCE` fails);
- JAR hygiene (no embedded dependencies or QA probes, no client symbols in common classes, exact resolved `BOTH` metadata);
- identical output JAR SHA-256 across two clean builds.

When domain code is not yet implemented and `:compileTestJava` is intentionally failing, run the diagnostic artifact check (explicitly reported as `INCOMPLETE`):

```bash
WITCHERY_JAR=/absolute/path/to/witchery-0.5.43+mc1.21.1.jar \
  ./scripts/verify-foundation.sh --artifact-only
```
