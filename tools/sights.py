#!/usr/bin/env python3
"""How often does the picture go over to another view in a level? At most three times (Reddy, 1 Jan: "max 2/3 per level").
  python3 tools/sights.py all | <level id or name> ...      a robot plays every part and each change is counted; names a level with more than 3
  JOBS=2 LIMIT=600; --read: no new runs, only the last logs (/tmp/sights/<id>.log); --long: every change, one line each
Story scenes, where nobody plays, are counted apart. There and back again is one change; so is a flight with the picture behind him. Where the player himself asks to look out over a rail, nothing is counted. A boss's coming is one, however many cuts it has."""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOGS, MOST = os.environ.get("LOGS", "/tmp/sights"), 3
ROBOT = {"rw_river_sails": "part=own file=river_tests only=play", "rw_sleeping_asura": "part=own file=asura_tests", "rw_c2_25_cave": "part=golden", "rw_c2_26_sun": "part=golden", "rw_c2_27_maya": "part=golden", "rw_far_shore": "part=play", "rw_road_2": "part=road"}


def levels():
    src = open(ROOT + "/slice/chapters.gd").read()
    return [(n, re.findall(r'"([^"]+)"', p)) for n, p in re.findall(r'"name": "([^"]+)", "parts": \[([^\]]+)\]', src)]


def run(part):
    with open(f"{LOGS}/{part}.log", "w") as f:
        try:
            subprocess.run(["godot", "--headless", "--fixed-fps", "60", "--", "--slice-tests", "sights", *ROBOT.get(part, "part=honest").split(), "level=" + part, "--blocky", "old-world"], cwd=ROOT, stdout=f, stderr=subprocess.STDOUT, timeout=int(os.environ.get("LIMIT", 600)))
        except subprocess.TimeoutExpired:
            f.write("\nSIGHT stopped: out of time\n")


def read(part):
    """Changes, scenes, how the robot ended."""
    try:
        text = open(f"{LOGS}/{part}.log", errors="replace").read()
    except FileNotFoundError:
        return [], 0, "not run"
    stays = {}
    for k, v in re.findall(r"(-?\d+):(\d+)", (re.findall(r"SIGHT stays (.*)", text) or [""])[-1]):
        stays[int(k)] = int(v)
    home = max(stays, key=stays.get) if stays else 45  # the level's own view: where he plays longest
    flies = part in ("rw_hanumans_leap", "rw_serpent_towers", "rw_road_1", "rw_fire_grove_1", "rw_home_2")  # he flies there
    rows, last, usual = [], "", None
    for l in re.findall(r"SIGHT ((?:start|view|cut) .*)", text):
        _, _, _, yaw, _, tilt, _, _, *why = l.split(" ")
        why = " ".join(why)
        yaw, tilt = int(yaw), int(tilt)
        at_home = abs((yaw - home + 180) % 360 - 180) <= 20
        if at_home and (usual is None or not why):
            usual = tilt
        if "own-camera" not in why and not (at_home and abs(tilt - (usual or tilt)) <= 22) and not l.startswith("start") and not ("boss-comes" in why and "boss-comes" in last):
            rows.append((l, why or "turned"))
        last = why
        if len(rows) > 1 and rows[-1][0] == l:
            a, b = rows[-2], rows[-1]
            secs = int(l.split(" ")[1]) - int(a[0].split(" ")[1])
            if a[1] == b[1] and b[1] in ("shot", "area:0") and (l.startswith("view") and flies or secs <= 2):  # the picture flies on behind him: one view
                rows.pop()
    end = "BROKEN SCRIPT" if "Parse Error" in text else "stopped" if "SIGHT stopped" in text else "won" if re.search(r"SLICE TESTS: PASS", text) else "robot not through"
    return rows, len(re.findall(r"SIGHT scene", text)), end


def main():
    args = sys.argv[1:]
    if not args or "--help" in args:
        return print(__doc__)
    want = [a for a in args if not a.startswith("--") and a != "all"]
    todo = [(n, [p for p in ps if not want or p in want or n in want]) for n, ps in levels()]
    todo = [(n, ps) for n, ps in todo if ps]
    os.makedirs(LOGS, exist_ok=True)
    if "--read" not in args:
        with ThreadPoolExecutor(int(os.environ.get("JOBS", 2))) as ex:
            list(ex.map(run, [p for _, ps in todo for p in ps]))
    bad = 0
    for n, ps in todo:
        got = [(p, *read(p)) for p in ps]
        rows = [r for g in got for r in g[1]]
        tally = {}
        for _, why in rows:
            tally[why] = tally.get(why, 0) + 1
        bad += len(rows) > MOST
        ends = sorted({g[3] for g in got})
        print(f"{'FAIL' if len(rows) > MOST else 'pass'} {n}: {len(rows)} changes of view, {sum(g[2] for g in got)} scenes ({', '.join(ends)})" + "".join(f"; {k} x{v}" if v > 1 else f"; {k}" for k, v in tally.items()))
        if "--long" in args:
            print("\n".join("    " + p + " " + r[0] for p, rs, _, _ in got for r in rs))
    sys.exit(1 if bad else 0)


main()
