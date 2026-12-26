#!/usr/bin/env bash
set -euo pipefail

# Stage 01 local offline foundation verifier (macOS portable Bash 3.2+).
# Requires JDK 21, Gradle 8.11.1, python3 (stdlib only), and explicit WITCHERY_JAR.

ARTIFACT_ONLY=0

usage() {
  cat <<'EOF'
Usage:
  WITCHERY_JAR=/absolute/path/to/witchery-0.5.43+mc1.21.1.jar ./scripts/verify-foundation.sh [--artifact-only]

Options:
  --artifact-only  Diagnostic mode: run fail-closed dependency checks, JAR/metadata
                   inspection, and two-build SHA-256 comparison without running tests.
                   Output is explicitly labeled INCOMPLETE (not a full pass).
  -h, --help       Show this help text.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --artifact-only)
      ARTIFACT_ONLY=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'FAIL: unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

if [ -n "${JAVA_HOME:-}" ]; then
  export PATH="$JAVA_HOME/bin:$PATH"
fi

GRADLE_BIN="${GRADLE_BIN:-gradle}"

# 1. Validate required inputs and toolchain (fail-closed, no path leakage)
if [ -z "${WITCHERY_JAR:-}" ]; then
  printf 'FAIL: WITCHERY_JAR environment variable is mandatory.\n' >&2
  exit 1
fi
if [ ! -f "$WITCHERY_JAR" ]; then
  printf 'FAIL: WITCHERY_JAR does not point to a readable regular file.\n' >&2
  exit 1
fi

if ! command -v java >/dev/null 2>&1; then
  printf 'FAIL: java not found on PATH (JDK 21 required).\n' >&2
  exit 1
fi
if ! command -v "$GRADLE_BIN" >/dev/null 2>&1; then
  printf 'FAIL: gradle not found on PATH (Gradle 8.11.1 required).\n' >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  printf 'FAIL: python3 not found on PATH.\n' >&2
  exit 1
fi

JAVA_VER_LINE="$(java -version 2>&1 | head -n 1)"
case "$JAVA_VER_LINE" in
  *'version "21.'*|*'version "21"'*|*'openjdk 21.'*|*'openjdk 21'*)
    ;;
  *)
    printf 'FAIL: JDK 21 required; detected: %s\n' "$JAVA_VER_LINE" >&2
    exit 1
    ;;
esac

GRADLE_VER_LINE="$("$GRADLE_BIN" --version 2>&1 | grep -m 1 '^Gradle ' || true)"
if [ "$GRADLE_VER_LINE" != "Gradle 8.11.1" ]; then
  printf 'FAIL: Gradle 8.11.1 required; detected: %s\n' "${GRADLE_VER_LINE:-unknown}" >&2
  exit 1
fi

printf 'PASS: toolchain check (JDK 21, Gradle 8.11.1, python3)\n'

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/sa01-verify.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

run_gradle() {
  local log_file="$1"
  shift
  local rc=0
  "$GRADLE_BIN" --offline --no-daemon --max-workers=2 -Dorg.gradle.jvmargs=-Xmx1536m "$@" >"$log_file" 2>&1 || rc=$?
  return "$rc"
}

# 2. Fail-closed check: missing -PwitcheryJar property
MISSING_LOG="$TMP_DIR/missing-prop.log"
if run_gradle "$MISSING_LOG" help; then
  printf 'FAIL: build unexpectedly succeeded without -PwitcheryJar.\n' >&2
  exit 1
fi
if ! grep -q 'Missing required -PwitcheryJar=' "$MISSING_LOG"; then
  printf 'FAIL: missing -PwitcheryJar failed for unexpected reason.\n' >&2
  exit 1
fi
printf 'PASS: fail-closed check (missing -PwitcheryJar rejected)\n'

# 3. Fail-closed check: wrong dependency JAR rejected for SHA-256 mismatch
WRONG_JAR="$TMP_DIR/wrong-dependency.jar"
python3 - "$WRONG_JAR" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w") as zf:
    zf.writestr("META-INF/MANIFEST.MF", "Manifest-Version: 1.0\n")
PY

WRONG_LOG="$TMP_DIR/wrong-dep.log"
if run_gradle "$WRONG_LOG" "-PwitcheryJar=$WRONG_JAR" help; then
  printf 'FAIL: build unexpectedly succeeded with wrong Witchery JAR.\n' >&2
  exit 1
fi
if ! grep -q 'Witchery JAR SHA-256 mismatch' "$WRONG_LOG"; then
  printf 'FAIL: wrong Witchery JAR failed for unexpected reason.\n' >&2
  exit 1
fi
printf 'PASS: fail-closed check (wrong dependency rejected for SHA-256 mismatch)\n'

# 4. Clean build #1 (+ mandatory tests on default path)
BUILD1_LOG="$TMP_DIR/build1.log"
if [ "$ARTIFACT_ONLY" -eq 1 ]; then
  printf 'WARN: --artifact-only diagnostic mode active; skipping test compilation and execution.\n'
  if ! run_gradle "$BUILD1_LOG" "-PwitcheryJar=$WITCHERY_JAR" clean jar; then
    printf 'FAIL: clean jar build #1 failed.\n' >&2
    exit 1
  fi
  printf 'PASS: clean jar build #1 succeeded (diagnostic --artifact-only)\n'
else
  if ! run_gradle "$BUILD1_LOG" "-PwitcheryJar=$WITCHERY_JAR" clean build; then
    if grep -q 'Task :compileTestJava FAILED' "$BUILD1_LOG"; then
      printf 'FAIL: clean build failed at :compileTestJava (expected until Stage 01 domain API exists).\n' >&2
    elif grep -q 'Task :test FAILED' "$BUILD1_LOG"; then
      printf 'FAIL: clean build failed at :test.\n' >&2
    else
      printf 'FAIL: clean build #1 failed.\n' >&2
    fi
    exit 1
  fi

  if grep -Eq '^> Task :test (NO-SOURCE|SKIPPED)' "$BUILD1_LOG"; then
    printf 'FAIL: :test task was NO-SOURCE or SKIPPED (real JUnit test results required).\n' >&2
    exit 1
  fi

  python3 - "$REPO_ROOT/build/test-results/test" <<'PY'
import glob, os, sys
import xml.etree.ElementTree as ET

results_dir = sys.argv[1]
xml_files = sorted(glob.glob(os.path.join(results_dir, "TEST-*.xml")))
if not xml_files:
    sys.stderr.write("FAIL: no JUnit XML test results found.\n")
    sys.exit(1)

total = failures = errors = skipped = 0
for path in xml_files:
    root = ET.parse(path).getroot()
    total += int(root.attrib.get("tests", "0"))
    failures += int(root.attrib.get("failures", "0"))
    errors += int(root.attrib.get("errors", "0"))
    skipped += int(root.attrib.get("skipped", "0"))

if total <= 0:
    sys.stderr.write("FAIL: JUnit reported 0 tests executed.\n")
    sys.exit(1)
if failures != 0 or errors != 0 or skipped != 0:
    sys.stderr.write(
        f"FAIL: JUnit results unhealthy (tests={total}, failures={failures}, errors={errors}, skipped={skipped}).\n"
    )
    sys.exit(1)

print(f"PASS: clean build #1 + JUnit tests ({total} passed, 0 failed, 0 errors, 0 skipped)")
PY
fi

OUTPUT_JAR_NAME="sanguine_ascension-0.1.0-dev.jar"
OUTPUT_JAR_PATH="$REPO_ROOT/build/libs/$OUTPUT_JAR_NAME"
if [ ! -f "$OUTPUT_JAR_PATH" ]; then
  printf 'FAIL: expected output JAR not found: %s\n' "$OUTPUT_JAR_NAME" >&2
  exit 1
fi

# 5. Inspect JAR: no embedded deps/QA probes, no client symbols in common code, exact BOTH metadata
python3 - "$OUTPUT_JAR_PATH" <<'PY'
import hashlib, re, struct, sys, zipfile

jar_path = sys.argv[1]

def fail(msg):
    sys.stderr.write(f"FAIL: {msg}\n")
    sys.exit(1)

def parse_toml_subset(text):
    """Minimal stdlib-only TOML parser for neoforge.mods.toml (no tomllib required)."""
    data = {}
    current = data
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("[[") and line.endswith("]]"):
            table_key = line[2:-2].strip()
            current = {}
            data.setdefault(table_key, []).append(current)
            continue
        if line.startswith("[") and line.endswith("]"):
            table_key = line[1:-1].strip()
            current = data.setdefault(table_key, {})
            continue
        if "=" not in line:
            fail(f"malformed TOML line in neoforge.mods.toml: {line}")
        k, v = line.split("=", 1)
        k = k.strip()
        v = v.strip()
        if len(v) >= 2 and ((v[0] == '"' and v[-1] == '"') or (v[0] == "'" and v[-1] == "'")):
            v = v[1:-1]
        current[k] = v
    return data

def extract_utf8_constants(class_bytes):
    """Extract all CONSTANT_Utf8 strings from a Java classfile (Java 21 compatible)."""
    if len(class_bytes) < 10 or class_bytes[:4] != b"\xca\xfe\xba\xbe":
        fail("invalid classfile magic")
    cp_count = struct.unpack(">H", class_bytes[8:10])[0]
    pos = 10
    strings = []
    idx = 1
    while idx < cp_count:
        tag = class_bytes[pos]
        pos += 1
        if tag == 1:  # Utf8
            length = struct.unpack(">H", class_bytes[pos:pos + 2])[0]
            pos += 2
            strings.append(class_bytes[pos:pos + length].decode("utf-8", errors="replace"))
            pos += length
        elif tag in (3, 4, 9, 10, 11, 12, 17, 18):
            pos += 4
        elif tag in (5, 6):
            pos += 8
            idx += 1  # Long/Double consume two CP slots
        elif tag in (7, 8, 16, 19, 20):
            pos += 2
        elif tag == 15:
            pos += 3
        else:
            fail(f"unsupported constant pool tag {tag}")
        idx += 1
    return strings

ALLOWED_PREFIXES = (
    "META-INF/",
    "dev/",
    "assets/sanguine_ascension/",
    "data/sanguine_ascension/",
)
FORBIDDEN_PATH_TOKENS = ("probe", "qa", "test", "fixture", "mock", "nativeread")
FORBIDDEN_CLIENT_SYMBOLS = (
    "net/minecraft/client/",
    "net/neoforged/neoforge/client/",
    "net/neoforged/fml/event/lifecycle/FMLClientSetupEvent",
    "com/mojang/blaze3d/",
    "org/lwjgl/",
    "dev/sanguine/ascension/client/",
)

with zipfile.ZipFile(jar_path, "r") as zf:
    infos = zf.infolist()
    names = [i.filename for i in infos]

    # Check archive entries: no embedded deps, no QA probes, reproducible timestamps
    class_entries = []
    for info in infos:
        name = info.filename
        if info.date_time != (1980, 2, 1, 0, 0, 0):
            fail(f"non-reproducible archive timestamp on entry {name}")
        if name.endswith("/"):
            continue
        lower = name.lower()
        if lower.endswith((".jar", ".zip")) or lower.startswith(("meta-inf/jarjar/", "meta-inf/jars/")):
            fail(f"embedded archive/dependency found in JAR: {name}")
        if not (name == "pack.mcmeta" or name.startswith(ALLOWED_PREFIXES)):
            fail(f"unexpected top-level entry in JAR: {name}")
        if name.endswith(".class"):
            if not name.startswith("dev/sanguine/ascension/"):
                fail(f"embedded third-party class found in JAR: {name}")
            class_entries.append(name)
        camel_split = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", name).lower()
        parts = [p for p in re.split(r"[/._$-]+", camel_split) if p]
        for token in FORBIDDEN_PATH_TOKENS:
            if token in parts:
                fail(f"QA/probe/test artifact found in JAR: {name}")

    if not class_entries:
        fail("no compiled classes found in JAR")

    # Check common classes for forbidden client symbols
    common_checked = 0
    for cls in class_entries:
        if cls.startswith("dev/sanguine/ascension/client/"):
            continue
        common_checked += 1
        utf8s = extract_utf8_constants(zf.read(cls))
        for sym in utf8s:
            for forbidden in FORBIDDEN_CLIENT_SYMBOLS:
                if forbidden in sym:
                    fail(f"client symbol '{forbidden}' referenced from common class {cls}")

    if common_checked == 0:
        fail("no common classes found in JAR")

    # Validate resolved META-INF/neoforge.mods.toml
    if "META-INF/neoforge.mods.toml" not in names:
        fail("META-INF/neoforge.mods.toml missing from JAR")
    mods_toml_raw = zf.read("META-INF/neoforge.mods.toml").decode("utf-8")
    if "${" in mods_toml_raw:
        fail("unresolved placeholder found in META-INF/neoforge.mods.toml")

    parsed = parse_toml_subset(mods_toml_raw)
    expected_top = {
        "modLoader": "javafml",
        "loaderVersion": "[4,)",
        "license": "All Rights Reserved",
    }
    for k, v in expected_top.items():
        if parsed.get(k) != v:
            fail(f"neoforge.mods.toml {k} mismatch: expected '{v}', got '{parsed.get(k)}'")

    mods = parsed.get("mods", [])
    if len(mods) != 1:
        fail(f"expected exactly 1 [[mods]] entry, got {len(mods)}")
    expected_mod = {
        "modId": "sanguine_ascension",
        "version": "0.1.0-dev",
        "displayName": "Sanguine Ascension",
    }
    for k, v in expected_mod.items():
        if mods[0].get(k) != v:
            fail(f"[[mods]] {k} mismatch: expected '{v}', got '{mods[0].get(k)}'")

    deps = parsed.get("dependencies.sanguine_ascension", [])
    expected_deps = {
        "neoforge": {"type": "required", "versionRange": "[21.1.268]", "ordering": "NONE", "side": "BOTH"},
        "minecraft": {"type": "required", "versionRange": "[1.21.1]", "ordering": "NONE", "side": "BOTH"},
        "witchery": {"type": "required", "versionRange": "[0.5.43+mc1.21.1]", "ordering": "AFTER", "side": "BOTH"},
    }
    if len(deps) != len(expected_deps):
        fail(f"expected {len(expected_deps)} dependencies, got {len(deps)}")
    seen = set()
    for dep in deps:
        mid = dep.get("modId")
        if mid not in expected_deps or mid in seen:
            fail(f"unexpected or duplicate dependency modId: {mid}")
        seen.add(mid)
        for k, v in expected_deps[mid].items():
            if dep.get(k) != v:
                fail(f"dependency '{mid}' {k} mismatch: expected '{v}', got '{dep.get(k)}'")

    # Validate MANIFEST.MF
    if "META-INF/MANIFEST.MF" not in names:
        fail("META-INF/MANIFEST.MF missing from JAR")
    manifest = zf.read("META-INF/MANIFEST.MF").decode("utf-8")
    for req_line in (
        "Specification-Title: sanguine_ascension",
        "Specification-Version: 1",
        "Implementation-Title: Sanguine Ascension",
        "Implementation-Version: 0.1.0-dev",
    ):
        if req_line not in manifest:
            fail(f"MANIFEST.MF missing expected attribute: {req_line}")

print(f"PASS: JAR inspection (no embedded deps/QA probes, {common_checked} common class(es) clean of client symbols, exact BOTH metadata verified)")
PY

SHA1="$(python3 - "$OUTPUT_JAR_PATH" <<'PY'
import hashlib, sys
h = hashlib.sha256()
with open(sys.argv[1], "rb") as f:
    for chunk in iter(lambda: f.read(65536), b""):
        h.update(chunk)
print(h.hexdigest())
PY
)"

# 6. Clean build #2 and SHA-256 reproducibility comparison
BUILD2_LOG="$TMP_DIR/build2.log"
if ! run_gradle "$BUILD2_LOG" "-PwitcheryJar=$WITCHERY_JAR" clean jar; then
  printf 'FAIL: clean jar build #2 failed.\n' >&2
  exit 1
fi

if [ ! -f "$OUTPUT_JAR_PATH" ]; then
  printf 'FAIL: output JAR missing after clean build #2: %s\n' "$OUTPUT_JAR_NAME" >&2
  exit 1
fi

SHA2="$(python3 - "$OUTPUT_JAR_PATH" <<'PY'
import hashlib, sys
h = hashlib.sha256()
with open(sys.argv[1], "rb") as f:
    for chunk in iter(lambda: f.read(65536), b""):
        h.update(chunk)
print(h.hexdigest())
PY
)"

if [ "$SHA1" != "$SHA2" ]; then
  printf 'FAIL: non-reproducible JAR SHA-256 across two clean builds (%s != %s).\n' "$SHA1" "$SHA2" >&2
  exit 1
fi

printf 'PASS: reproducible clean builds (%s sha256=%s)\n' "$OUTPUT_JAR_NAME" "$SHA1"

if [ "$ARTIFACT_ONLY" -eq 1 ]; then
  printf 'STATUS: INCOMPLETE (diagnostic --artifact-only; tests skipped — not a full verification pass)\n'
else
  printf 'STATUS: COMPLETE (full Stage 01 local verification passed)\n'
fi
