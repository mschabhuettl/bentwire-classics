#!/usr/bin/env bash
# The animations that check.sh stops instead of waiting for their end, read from the .bwc
# files, as the list in loops.txt.
#
#   ./loops.sh          write loops.txt
#   ./loops.sh --check  fail if loops.txt is not what the .bwc files give
#
# An animation that never ends and is not in loops.txt as such may be one that a
# conversion has broken, so it is only written with ./loops.sh --accept-new-endless
# (without a loops.txt there is nothing to compare with, and everything is written).
#
# Needs python3 (3.11 or later).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
case "$#:${1:-}" in 0: | 1:--check | 1:--accept-new-endless) ;; *) echo "usage: $0 [--check | --accept-new-endless]" >&2; exit 2 ;; esac
python3 -I - "$here" "${1:-}" <<'PY'
import random, sys, tomllib, zipfile
from pathlib import Path

here, check = Path(sys.argv[1]), sys.argv[2] == "--check"
PLAYS, LIMIT, MANY = 10_000, 600_000, 10  # simulated plays, milliseconds, plays over the limit

HEADER = """\
# Animations that check.sh stops after about 60 seconds of the fake clock instead of
# waiting for their end. One per line: character id, a tab, animation name. Written by
# loops.sh from the frames of the .bwc files.
#
# Without a third field: no path through the frames reaches the end, so the animation
# repeats until it is stopped. Such an animation must not end by itself in the check.
#
# With "long": the end is reachable, but the random branches can keep the animation
# running for a very long time or for ever. Of 10000 plays simulated with the branch
# probabilities of the frames (random numbers seeded with the id and the name), more
# than 10 ran longer than 600 seconds. The check does not say whether these end.
"""


def step(agent, frame, i, below):
    """The next frame in normal play (bentwire's character-format, 7.2 and 7.3).

    Agent: one draw for the frame, the percentages add up. Office 97: one draw for each
    branch, out of 32768. A branch on the time of day or the host is not taken here.
    """
    branches = frame.get("branch", [])
    if agent:
        r = below(100)
        for to, p in branches:
            if r < p:
                return to
            r -= p
    else:
        for b in branches:
            if len(b) == 2 and (b[1] >= 32768 or (b[1] > 0 and below(32768) < b[1])):
                return b[0]
    return i + 1


def can_end(agent, frames):
    """Does any path from the first frame lead past the last one?"""
    seen, todo = set(), [0]
    while todo:
        i = todo.pop()
        if i >= len(frames):
            return True
        if i in seen:
            continue
        seen.add(i)
        branches = frames[i].get("branch", [])
        if agent:
            todo += [to for to, p in branches if p > 0]
            if sum(p for _, p in branches) < 100:
                todo.append(i + 1)
        else:
            for b in branches:
                if len(b) == 3 or b[1] > 0:  # a conditional branch counts as possible
                    todo.append(b[0])
                if len(b) == 2 and b[1] >= 32768:
                    break
            else:
                todo.append(i + 1)
    return False


never, long = [], []
for bwc in sorted(here.glob("*.bwc")):
    with zipfile.ZipFile(bwc) as z:
        m = tomllib.loads(z.read("character.toml").decode())
    agent = m["family"] == "agent"
    for a in m["animations"]:
        frames = a["frames"]
        if not can_end(agent, frames):
            never.append(f"{bwc.stem}\t{a['name']}\n")
        elif any("branch" in f for f in frames):
            below, over = random.Random(f"{bwc.stem}/{a['name']}").randrange, 0
            for _ in range(PLAYS):
                i = t = 0
                while i < len(frames) and t <= LIMIT:
                    t += frames[i]["ms"] or 1  # a loop of frames without duration still passes
                    i = step(agent, frames[i], i, below)
                over += t > LIMIT
                if over > MANY:
                    break
            if over > MANY:
                long.append(f"{bwc.stem}\t{a['name']}\tlong\n")
text = HEADER + "".join(never + long)
path = here / "loops.txt"
old = path.read_text() if path.exists() else None
if check:
    if old != text:
        sys.exit("error: loops.txt is not current; run ./loops.sh")
else:
    new = [] if old is None else [n for n in never if n not in old.splitlines(keepends=True)]
    if new and sys.argv[2] != "--accept-new-endless":
        sys.stdout.write("".join(new))
        sys.exit(f"error: {len(new)} animations never end and are not in loops.txt as such; if that "
                 "is what the originals say, run ./loops.sh --accept-new-endless")
    path.write_text(text)
PY
