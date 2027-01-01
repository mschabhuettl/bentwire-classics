#!/usr/bin/env bash
# Checks of the pack that need no original file (CI runs this).
#
#   BENTWIRE_BIN=<dir with bentwired and bentwire> ./check.sh
#
# 1. Structure: pack.toml, CONTENTS.md, CHARACTERS.md, sources.sh, the README gallery and
#    the .bwc files agree; every .bwc is a well-formed character archive.
# 2. Sounds: every FLAC file passes `flac -t` without a warning.
# 3. Links: every relative link and picture in the Markdown files exists.
# 4. bentwire: the released daemon lists every character with its label and loads each one
#    without a warning (bentwired --headless on a private session bus).
# 5. Play: every character shows, plays each animation of its character.toml (and each
#    group of an Office 97 actor), says a sentence (in a word balloon unless its file turns
#    that off), opens its menu and takes the answer to a question, on the headless
#    daemon's fake clock. The animations listed in loops.txt (those that never end, and
#    those that can run very long by chance) are stopped after about 60 fake seconds, as
#    is a group; any other animation has to end within 1800, and one listed as never
#    ending must not.
#    Before that, loops.txt has to be what loops.sh makes of the .bwc files, and the
#    README has to give its two counts.
# Needs python3 (3.11 or later), flac, unzip, dbus-run-session, busctl and the bentwire
# binaries.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
bin=${BENTWIRE_BIN:-}
if [ -n "$bin" ]; then
  bin=$(cd "$bin" && pwd)
else
  bin=$(dirname "$(command -v bentwired || true)")
fi
if [ ! -x "$bin/bentwired" ] || [ ! -x "$bin/bentwire" ]; then
  echo "error: bentwired and bentwire not found (set BENTWIRE_BIN or put them on PATH)" >&2
  exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf "${tmp:?}"' EXIT

echo "1. structure"
python3 -I - "$here" <<'PY'
import hashlib, re, sys, tomllib, zipfile
from pathlib import Path

here = Path(sys.argv[1])
errors = []
err = errors.append

pack = tomllib.loads((here / "pack.toml").read_text())
for key in ("name", "licence", "provenance"):
    if not isinstance(pack.get(key), str) or not pack[key]:
        err(f"pack.toml: {key} missing")
unknown = set(pack) - {"name", "licence", "provenance", "description", "products", "labels"}
if unknown:
    err(f"pack.toml: unknown keys {sorted(unknown)}")

ids = sorted(p.stem for p in here.glob("*.bwc"))
for i in pack.get("labels", {}):
    if i not in ids:
        err(f"pack.toml: labels.{i} has no {i}.bwc")
for i, label in pack.get("labels", {}).items():
    if set(label) - {"name", "product"}:
        err(f"pack.toml: labels.{i} has unknown keys")
    if "product" in label and label["product"] not in pack.get("products", []):
        err(f"pack.toml: product of {i} is not in products")

# CONTENTS.md: id, source file name and size of every character.
contents = {}
for m in re.finditer(r"^\| ([a-z0-9-]+) \| `([^`]+)` \| (\d+) \|$", (here / "CONTENTS.md").read_text(), re.M):
    contents[m[1]] = (m[2], int(m[3]))
if sorted(contents) != ids:
    err(f"CONTENTS.md and the .bwc files differ: {sorted(set(contents) ^ set(ids))}")

# sources.sh: (file name, first 16 hex digits of the SHA-256) of every source.
sources = set()
for m in re.finditer(r"^char ([0-9a-f]{64}) (.+)$", (here / "sources.sh").read_text(), re.M):
    sources.add((m[2], m[1][:16]))
if len(sources) != len(ids):
    err(f"sources.sh lists {len(sources)} characters, the pack has {len(ids)}")

seen = set()
for i in ids:
    path = here / f"{i}.bwc"
    if i in contents and contents[i][1] != path.stat().st_size:
        err(f"{i}: CONTENTS.md says {contents[i][1]} bytes, the file has {path.stat().st_size}")
    try:
        z = zipfile.ZipFile(path)
        bad = z.testzip()
        if bad:
            err(f"{i}: CRC error in {bad}")
        names = set(z.namelist())
        for info in z.infolist():
            n = info.filename
            if n.startswith("/") or ".." in n.split("/") or "\\" in n:
                err(f"{i}: unsafe entry name {n!r}")
            if n.endswith((".png", ".flac", ".wav")) and info.compress_type != zipfile.ZIP_STORED:
                err(f"{i}: {n} is not stored")
            if info.flag_bits & 1:
                err(f"{i}: {n} is encrypted")
        m = tomllib.loads(z.read("character.toml").decode("utf-8"))
    except Exception as e:  # noqa: BLE001
        err(f"{i}: {e}")
        continue
    if m.get("format") != 1 or m.get("family") not in ("agent", "office97"):
        err(f"{i}: format or family")
    src = m.get("source", {})
    key = (src.get("file"), src.get("sha256_16"))
    if key not in sources:
        err(f"{i}: source {key} is not in sources.sh")
    if key in seen:
        err(f"{i}: source {key} converted twice")
    seen.add(key)
    if i in contents and contents[i][0] != src.get("file"):
        err(f"{i}: CONTENTS.md names {contents[i][0]}, the manifest {src.get('file')}")
    files = [s["file"] for s in m["sheets"]]
    files += [f for s in m["sheets"] for f in s.get("hidpi", {}).values()]
    files += list(m.get("sounds", {}).values())
    if "icon" in m:
        files.append(m["icon"]["file"])
    for f in files:
        if f not in names:
            err(f"{i}: {f} is named in the manifest but not in the archive")
    extra = names - set(files) - {"character.toml"}
    if extra:
        err(f"{i}: files the manifest does not name: {sorted(extra)[:3]}")
    sounds = set(m.get("sounds", {}))
    anims = {a["name"].lower() for a in m["animations"]}
    if len(anims) != len(m["animations"]):
        err(f"{i}: animation names are not unique")
    for a in m["animations"]:
        for f in a["frames"]:
            if "sound" in f and f["sound"] not in sounds:
                err(f"{i}: {a['name']} uses the unknown sound {f['sound']}")
    for state, members in m.get("states", {}).items():
        for a in members:
            if a.lower() not in anims:
                err(f"{i}: state {state} names the unknown animation {a}")

# Balloon theme: every picture theme.toml names exists.
theme_dir = here / "balloon-themes" / "office"
theme = tomllib.loads((theme_dir / "theme.toml").read_text())
pictures = set()
def walk(v):
    if isinstance(v, dict):
        for x in v.values():
            walk(x)
    elif isinstance(v, str) and v.endswith(".png"):
        pictures.add(v)
walk(theme)
have = {p.name for p in theme_dir.glob("*.png")}
if not pictures or pictures - have:
    err(f"balloon-themes/office: theme.toml names missing pictures: {sorted(pictures - have)}")

# README gallery: one picture per character, and a table cell for each.
gallery = sorted(p.stem for p in (here / "gallery").glob("*.png"))
if gallery != ids:
    err(f"gallery/ and the .bwc files differ: {sorted(set(gallery) ^ set(ids))}")
readme = (here / "README.md").read_text()
cells = sorted(re.findall(r'<img src="gallery/([a-z0-9-]+)\.png"', readme))
if cells != ids:
    err(f"README gallery table and the .bwc files differ: {sorted(set(cells) ^ set(ids))}")
for n in set(re.findall(r"(?<![\d.])(\d+) (?:Microsoft Agent and Office Assistant )?characters\b", readme)):
    if int(n) != len(ids):
        err(f"README says {n} characters, the pack has {len(ids)}")

for e in errors:
    print("  FAIL", e)
print(f"  {len(ids)} characters, {len(errors)} errors")
sys.exit(1 if errors else 0)
PY
"$here/characters.sh" --check
echo "  CHARACTERS.md is current"

echo "2. sounds"
mkdir "$tmp/sounds"
for f in "$here"/*.bwc; do
  id=$(basename "$f" .bwc)
  unzip -q "$f" 'sounds/*' -d "$tmp/sounds/$id" 2>/dev/null || true # a character without sounds
done
n=$(find "$tmp/sounds" -name '*.flac' | wc -l)
want=$(python3 -I -c 'import sys, zipfile; print(sum(n.startswith("sounds/") and n.endswith(".flac") for f in sys.argv[1:] for n in zipfile.ZipFile(f).namelist()))' "$here"/*.bwc)
[ "$n" -gt 0 ] && [ "$n" = "$want" ] || { echo "  FAIL $n of $want FLAC files unpacked"; exit 1; }
find "$tmp/sounds" -name '*.flac' -print0 | xargs -0 -r -n 200 flac --test --totally-silent --warnings-as-errors
echo "  $n FLAC files pass flac --test without a warning"

echo "3. links"
python3 -I - "$here" <<'PY'
import re, sys
from pathlib import Path

here = Path(sys.argv[1])
bad = 0
for md in sorted(here.glob("*.md")):
    text = md.read_text()
    targets = re.findall(r"\]\(([^)\s]+)\)", text) + re.findall(r'(?:src|href)="([^"]+)"', text)
    anchors = {re.sub(r"[^a-z0-9 -]", "", h.lower()).replace(" ", "-") for h in re.findall(r"^#+ (.+)$", text, re.M)}
    for t in targets:
        if re.match(r"[a-z]+:", t):
            continue
        if t.startswith("#"):
            ok = t[1:] in anchors
        else:
            ok = (here / t.split("#")[0]).exists()
        if not ok:
            print(f"  FAIL {md.name}: {t}")
            bad += 1
print(f"  {bad} broken links")
sys.exit(1 if bad else 0)
PY

echo "4. bentwire"
mkdir -p "$tmp/root/characters" "$tmp/home" "$tmp/run"
chmod 700 "$tmp/run"
ln -s "$here" "$tmp/root/characters/classics"
cat > "$tmp/load.sh" <<'SH'
set -euo pipefail
"$BIN/bentwired" --headless --characters "$ROOT" > "$LOG" 2>&1 &
pid=$!
for _ in $(seq 300); do "$BIN/bentwire" status > /dev/null 2>&1 && break; sleep 0.2; done
"$BIN/bentwire" characters > "$LIST"
cut -f1 "$LIST" | while read -r id; do
  "$BIN/bentwire" select "$id"
  "$BIN/bentwire" show --fast > /dev/null
  [ "$("$BIN/bentwire" status | sed -n 's/^character=//p')" = "$id" ] || { echo "  FAIL $id is not selected"; exit 1; }
done
"$BIN/bentwire" quit
wait "$pid"
SH
env -i PATH="$PATH" HOME="$tmp/home" XDG_RUNTIME_DIR="$tmp/run" XDG_DATA_DIRS="$tmp/none" \
  LANG=C.UTF-8 BIN="$bin" ROOT="$tmp/root" LOG="$tmp/daemon.log" LIST="$tmp/list.tsv" \
  dbus-run-session -- bash "$tmp/load.sh" || { cat "$tmp/daemon.log"; exit 1; }
want=$(find "$here" -maxdepth 1 -name '*.bwc' | wc -l)
got=$(wc -l < "$tmp/list.tsv")
dup=$(cut -f2 "$tmp/list.tsv" | sort | uniq -d | wc -l)
warn=$(grep -c -v ' INFO ' "$tmp/daemon.log" || true)
echo "  $got of $want characters listed, $dup duplicate labels, $warn warnings in the daemon log"
if [ "$got" != "$want" ] || [ "$dup" != 0 ] || [ "$warn" != 0 ]; then
  grep -v ' INFO ' "$tmp/daemon.log" || true
  exit 1
fi
echo "5. play"
"$here/loops.sh" --check
echo "  loops.txt is current"
never=$(grep -c -v -e '^#' -e 'long$' "$here/loops.txt" || true)
long=$(grep -c 'long$' "$here/loops.txt" || true)
for s in "the $never that never end" "^- $never animations are endless loops" "and $long that can run very long" "every run. $long of them go on"; do
  grep -q -e "$s" "$here/README.md" || { echo "  FAIL README.md does not say: $s"; exit 1; }
done
echo "  README.md gives its counts: $never and $long"
cat > "$tmp/play.sh" <<'SH'
set -euo pipefail
"$BIN/bentwired" --headless --seed 1 --characters "$ROOT" > "$LOG" 2>&1 &
pid=$!
for _ in $(seq 300); do "$BIN/bentwire" status > /dev/null 2>&1 && break; sleep 0.2; done
rc=0
python3 -I -u "$PLAY" "$BIN" "$LIST" "$HERE" "$HERE/loops.txt" || rc=$?
timeout 30 "$BIN/bentwire" quit || kill "$pid"
wait "$pid" || rc=1
exit "$rc"
SH
cat > "$tmp/play.py" <<'PY'
import json, subprocess, sys, time, tomllib, zipfile
from pathlib import Path

cli = str(Path(sys.argv[1]) / "bentwire")
ids = [line.split("\t")[0] for line in Path(sys.argv[2]).read_text().splitlines()]
pack = Path(sys.argv[3])
STEP, CAP = 10_000, 60_000  # fake milliseconds per step, and before a listed animation or a group is stopped
LONG = 1_800_000  # fake milliseconds within which every other animation has to end
# loops.txt: (id, animation) -> True if it never ends, False if it can run long by chance
loops = {}
for line in Path(sys.argv[4]).read_text().splitlines():
    f = line.split("\t")
    if not line or line.startswith("#"):
        continue
    if len(f) not in (2, 3) or f[2:] not in ([], ["long"]) or tuple(f[:2]) in loops:
        sys.exit(f"  FAIL loops.txt: bad or repeated line: {line}")
    loops[tuple(f[:2])] = len(f) == 2
REAL = 120  # real seconds one request may take


def run(*cmd):
    return subprocess.run(cmd, check=True, capture_output=True, text=True, timeout=60).stdout


def test(*args):
    """Call the daemon's test interface; the reply comes as JSON."""
    return run("busctl", "--user", "--json=short", "call", "org.bentwire.Agent", "/org/bentwire/Test",
               "org.bentwire.Test1", *args)


def advance(ms=STEP):
    test("Advance", "u", str(ms))


def snapshot():
    return json.loads(json.loads(test("Snapshot"))["data"][0])


def click(button, x, y):
    for kind in "press", "release":
        test("Pointer", "suii", kind, str(button), str(x), str(y))


def steps(p, each=None):
    """Advance the fake clock in half seconds until the client p is over.

    Gives up after 100 fake seconds, but not before 20 real ones: the client may start slowly.
    """
    t0, n = time.monotonic(), 0
    while n < 200 or time.monotonic() - t0 < 20:
        n += 1
        try:
            return p.wait(timeout=0.02)
        except subprocess.TimeoutExpired:
            advance(500)
            if each and each():
                return None
    p.kill()
    return None


def talk(i, balloon):
    """Say a sentence, open the menu, ask a question: the faults found, as a list."""
    faults, text, seen = [], "Hello, this is a test.", []
    p = subprocess.Popen([cli, "say", text, "--wait"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    rc = steps(p, lambda: seen.append(" ".join(snapshot()["agent_balloon_lines"] or [])))
    if rc != 0:
        faults.append("say: not over after 100 fake seconds" if rc is None else f"say: exit {rc}")
    elif balloon and text not in seen:
        faults.append("say: the sentence was never whole in a word balloon")
    elif not balloon and any(seen):
        faults.append("say: a word balloon, and the file turns it off")
    # The menu opens on a right click on the shape; try points of the picture until one hits.
    box = next((f["opaque"] for f in snapshot()["surfaces"] if f["kind"] == "character"), None)
    menu = None
    for k in range(25 if box else 0):
        click(2, box["x"] + box["w"] * (2 * (k % 5) + 1) // 10, box["y"] + box["h"] * (2 * (k // 5) + 1) // 10)
        menu = snapshot()["menu"]
        if menu:
            break
    if not menu or not any("label" in item for item in menu):
        faults.append("menu: none opened on a right click")
    else:
        test("Key", "s", "Escape")
        if snapshot()["menu"]:
            faults.append("menu: still open after Escape")
    p = subprocess.Popen([cli, "ask", "Coffee or tea?", "--button", "Coffee", "--button", "Tea"],
                         stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
    found, theme = [], []

    def buttons():
        q = snapshot()["office_balloon"]
        found[:] = q["buttons"] if q else []
        theme[:] = [(q.get("theme") or {}).get("id")] if q else []
        return len(found) == 2

    steps(p, buttons)
    if [b["caption"] for b in found] != ["Coffee", "Tea"]:
        p.kill()
        faults.append("ask: no balloon with the two buttons")
    else:
        # Test1.Snapshot names the theme since bentwire 0.20.0.
        if theme != ["office"]:
            faults.append(f"ask: the balloon is drawn with theme {theme[0]!r}, not with the one of the pack")
        r = found[1]["rect"]
        click(1, r["x"] + r["w"] // 2, r["y"] + r["h"] // 2)
        rc, out = steps(p), p.stdout.read().strip()
        if rc != 0 or out != "button:2":
            faults.append(f"ask: exit {rc}, answer {out!r} after a click on the second button")
    return faults


def request(*args, cap=CAP):
    """Run a waiting request on the fake clock; an animation is stopped after cap.

    The cap counts from the start of the client, so on a slow machine a stop can come
    early, before the request has started: it is repeated every cap.
    """
    p = subprocess.Popen([cli, *args, "--wait"], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    t, t0 = 0, time.monotonic()
    while True:
        try:
            p.wait(timeout=0.02)
            break
        except subprocess.TimeoutExpired:
            pass
        if time.monotonic() - t0 > REAL:
            p.kill()
            sys.exit(f"  FAIL {' '.join(args)}: not over after {REAL} s")
        if t >= cap and args[0] == "play":
            run(cli, "stop")
            t = 0
        advance()
        t += STEP
    return p.returncode, p.stderr.read().strip()


errors = ended = stopped = animations = groups = talked = balloons = 0
t0 = time.time()
for i in ids:
    with zipfile.ZipFile(pack / f"{i}.bwc") as z:
        m = tomllib.loads(z.read("character.toml").decode())
    own = [a["name"] for a in m["animations"]]
    lower = {n.lower() for n in own}
    # bentwire lists the animations of the manifest, then the groups of an Office 97 actor.
    extra = [g for g in m.get("states", {}) if g.lower() not in lower] if m["family"] == "office97" else []
    run(cli, "select", i)
    names = run(cli, "animations").splitlines()
    if names[:len(own)] != own or sorted(names[len(own):]) != sorted(extra):
        errors += 1
        print(f"  FAIL {i}: bentwire lists other animations than character.toml")
        continue
    animations += len(own)
    groups += len(names) - len(own)
    before = ended
    for n in sorted({n for j, n in loops if j == i} - set(own)):
        errors += 1
        print(f"  FAIL {i}: loops.txt names {n}, which character.toml does not have")
    for args in [("show",)] + [("play", n) for n in names]:
        # Only an animation of the manifest that is not listed has to end by itself.
        must_end = args[0] == "play" and args[1] in own and (i, args[1]) not in loops
        rc, err = request(*args, cap=LONG if must_end else CAP)
        if rc == 0 and args[0] == "play" and loops.get((i, args[1])):
            errors += 1
            print(f"  FAIL {i}: {args[1]} ends, and loops.txt says it never does")
        elif rc == 0:
            ended += 1
        elif rc == 3 and must_end:
            errors += 1
            print(f"  FAIL {i}: {args[1]} does not end within {LONG // 1000} fake seconds and is not in loops.txt ({err})")
        elif rc == 3 and args[0] == "play":
            stopped += 1
        else:
            errors += 1
            print(f"  FAIL {i}: {' '.join(args)}: exit {rc} {err}")
    if ended - before < 2:  # show and at least one animation
        errors += 1
        print(f"  FAIL {i}: no animation ran to its end")
    balloon = m.get("balloon", {}).get("enabled") is not False
    faults = talk(i, balloon)
    errors += len(faults)
    for fault in faults:
        print(f"  FAIL {i}: {fault}")
    talked += not faults
    balloons += balloon
for j in sorted({j for j, n in loops} - set(ids)):
    errors += 1
    print(f"  FAIL loops.txt names the character {j}, which the pack does not have")
print(f"  {len(ids)} characters, {animations} animations and {groups} groups: {ended} requests ended, "
      f"{stopped} stopped; {talked} say a sentence ({balloons} in a word balloon), open their menu and "
      f"take an answer; {errors} errors ({time.time() - t0:.0f} s)")
sys.exit(1 if errors else 0)
PY
env -i PATH="$PATH" HOME="$tmp/home" XDG_RUNTIME_DIR="$tmp/run" XDG_DATA_DIRS="$tmp/none" \
  LANG=C.UTF-8 BIN="$bin" ROOT="$tmp/root" LOG="$tmp/play.log" LIST="$tmp/list.tsv" PLAY="$tmp/play.py" HERE="$here" \
  dbus-run-session -- bash "$tmp/play.sh" || { grep -v ' INFO ' "$tmp/play.log" || true; exit 1; }
warn=$(grep -c -v ' INFO ' "$tmp/play.log" || true)
echo "  $warn warnings in the daemon log"
if [ "$warn" != 0 ]; then
  grep -v ' INFO ' "$tmp/play.log"
  exit 1
fi
echo "all checks passed"
