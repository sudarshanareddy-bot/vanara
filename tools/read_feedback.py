"""Turns feedback folders or zips from the game (docs/FEEDBACK.md) into one list.
    python3 tools/read_feedback.py feedback/ "Vanara feedback anna 2026-12-26.zip" > feedback.md
"""
import json, os, sys, zipfile

notes = []
for src in sys.argv[1:]:
    if zipfile.is_zipfile(src):
        z = zipfile.ZipFile(src)
        found = [(n, z.read(n)) for n in z.namelist() if n.endswith(".json")]
    else:
        found = [(n, open(os.path.join(src, n), "rb").read()) for n in sorted(os.listdir(src)) if n.startswith("note_") and n.endswith(".json")]
    for name, raw in found:
        try:
            n = json.loads(raw.decode("utf-8-sig"))
        except ValueError:
            print("could not read", name, "in", src, file=sys.stderr)
            continue
        n["source"] = src
        notes.append(n)

seen, order = set(), {"Broken": 0, "Bad": 1, "Idea": 2, "Good": 3}
print("# Feedback: %d notes from %s\n" % (len(notes), ", ".join(sorted({n.get("player") or "no name" for n in notes})) or "nobody"))
for area in sorted({n.get("area") or "No area" for n in notes}):
    print("## %s\n" % area)
    for n in sorted((n for n in notes if (n.get("area") or "No area") == area), key=lambda n: (order.get(n.get("verdict"), 9), n.get("level", ""))):
        key = (n.get("player"), n.get("id"))
        if key in seen:
            continue
        seen.add(key)
        at = n.get("pin") or n.get("place") or [0, 0, 0]
        print("- **%s** %s, %s at (%.0f, %.0f)%s. %s _(%s, %s, %s fps, %s)_" % (n.get("verdict"), n.get("player") or "no name", n.get("level_name"), at[0], at[2],
              ", doing: " + n["objective"] if n.get("objective") else "", (n.get("says") or n.get("words") or "No words.") + (" [at: %s]" % n["thing"] if n.get("thing") else "") + (" [camera wanted: %s]" % json.dumps(n["camera_wanted"]) if n.get("camera_wanted") else ""), n.get("version"), n.get("graphics_card"), n.get("frames_per_second"), n.get("picture")))
    print()
