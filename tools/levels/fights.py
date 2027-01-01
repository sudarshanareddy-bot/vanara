"""More fights, lamps and keys for the finished levels, all in one place (Reddy, 31 December: "place checkpoints and
difficult enemies along the way, with some collectibles that unlock the next areas").

    python3 tools/levels/fights.py            writes them into slice/levels/*.json (all levels below)
    python3 tools/levels/fights.py rw_two_doors

RUN IT AGAIN after a level's own recipe was run: the recipe does not know what stands here. It may run any number of
times: what it added before is taken out first. A step of the level itself with the same id is replaced by the one here. Levels are named by file; positions are [x, z] as in every level file.
A line's "before" is the step of the level that now waits for it. A key is a step of its own after the fight.
Chapters 1 to 4 (Reddy, 31 December): hunters, trappers and outlaws, not rakshasas: fighters with weapons only, no
sorcerers or ghouls, and words that fit human hunters ("leader", "camp"). Rakshasas from chapter 5 on."""
import json, os, re, sys
import kit

WAVES = {}

DIR = os.path.join(kit.ROOT, "levels")


def g(kind, x, z, *looks, **k):
    return {"kind": kind, "at": [x, z], **({"looks": list(looks)} if looks else {}), **k}


def fight(id, title, goal, at, before, guards, r=9, how=None, **k):
    return {"type": "fight", "id": id, "title": title, "goal": goal, "area": [*at, r], "entry": k.pop("entry", list(at)), "main": True, "before": before, "guards": guards,
            "clear": [[*at, r]], **({"how": [h if isinstance(h, dict) else {"say": h} for h in how]} if how else {}), **k}


def key(id, title, goal, at, before, opens, says, r=4):
    """The captain's key: it stands where he fell. `opens`: words for the list on the screen."""
    return {"type": "marks", "id": id, "title": title, "goal": goal, "what": "bronze_key", "marks": [list(at)], "hold": 0.5, "verb": "Take the key", "area": [*at, r], "entry": list(at),
            "main": True, "before": before, "clear": [[*at, 2.5]], "done": {"title": opens, "lore": says},
            "how": [{"say": "Go to the bronze key their leader dropped"}, {"say": "Hold [s_interact]  Take the key"}]}


def champ(id, file, title, goal, at, before, lore, ring=10.5, wake=9.0, **k):
    """A sub boss: a named foe with moves of his own (tools/levels/bosses.py, "sub bosses"; slice/tasks/champion.gd)."""
    return {"type": "champion", "id": id, "title": title, "goal": goal, "area": [*at, 8], "entry": k.pop("entry", list(at)), "main": True, "before": before, "clear": [[*at, ring + 1]],
            "boss": {"file": file, "at": list(at), "ring": ring, "wake": wake, "burnt": 0, "lamp": k.pop("lamp", ""), **k.pop("boss", {})}, "done": {"title": k.pop("won", ""), "lore": lore}, **k}


def camp(id, title, goal, at, r, before, guards, captives, drum, reinforce, hides=(), entry=None, done="", lore="", **k):
    """A real camp (step "sneak", slice/mission.gd): lookouts, several ways in, somebody to free. Unseen from the trees and bushes, or the drum
    first, or the open fight, while the drum calls a wave every 16 s until its skin is cut. captives: (x, z, yaw, says[, who, answer]).
    guards: dicts with "name", "kind", "at" and "looks" or "beat", "lookout"."""
    return {"type": "sneak", "id": id, "title": title, "goal": goal, "area": [*at, r], "entry": list(entry or at), "main": True, "before": before, "guards": guards, "hides": [list(h) for h in hides],
            "drum": list(drum), "reinforce": reinforce, "wave_every": 16, "patrol_after": 7, "shout": 9, "cry": 1.7, "at_once": 3, "fury": 2.0, "fury_from": 5, "fury_over": 14, "weakens_boss": False, "clear": [[*at, 7]],
            "captives": [{"at": [c[0], c[1]], "yaw": c[2], "says": c[3], **({"who": c[4], "answer": c[5]} if len(c) > 5 else {})} for c in captives], "done": {"title": done, "lore": lore}, **k}


PARRY = "[s_parry]  Parry their leader's three blows, one after the other. When he falls, the others falter"


def put(level, add):
    path = os.path.join(DIR, level + ".json")
    was = open(path).read()
    d = json.loads(was)
    spaced = json.dumps(d, ensure_ascii=False, indent=1)  # some recipes write their file like this: it keeps its shape, so that branches still merge
    end = [e for e in ("", "\n") if spaced + e == was]
    new = add.get("steps", [])
    ids = {t["id"] for t in new}
    if "mix" in add:
        d["mix"] = add["mix"]
    for t in [t for t in d["tasks"] if isinstance(t, dict) and t["id"] in ids]:  # what was added before goes
        d["tasks"].remove(t)
        for o in d["tasks"]:
            if isinstance(o, dict) and o.get("after") == t["id"]:
                o["after"] = t.get("after", "")
                if not o["after"]:
                    del o["after"]
    by = {t["id"]: t for t in d["tasks"] if isinstance(t, dict)}
    for t in new:
        t = dict(t)
        if t["before"] == "":  # after everything else: it closes the level
            del t["before"]
            last = [q for q in d["tasks"] if isinstance(q, dict) and q.get("main")][-1]
            t["kicker"] = last.get("kicker", "")
            t["after"] = last["id"]
            d["tasks"].append(t)
            by[t["id"]] = t
            continue
        o = by[t.pop("before")]
        kick = o.get("kicker") or next((q["kicker"] for q in by.values() if q.get("kicker")), "")
        if kick:
            t["kicker"] = kick
        if o.get("after"):
            t["after"] = o["after"]
        o["after"] = t["id"]
        d["tasks"].insert(d["tasks"].index(o), t)
        by[t["id"]] = t
    for old, new_ in add.get("facts", {}).items():  # whatever waited for the one waits for the other now: extras, views, people
        for what in ("extras", "views", "folk", "allies"):
            for q in d.get(what, []):
                if isinstance(q, dict) and "when" in q:
                    q["when"] = [new_ if f == old else f for f in q["when"]]
    for what in ("lamps", "pieces", "limits", "mounts", "climbs", "extras", "views"):
        if what in add:
            ids_ = {q["id"] for q in add[what] if "id" in q}
            d[what] = [q for q in d.get(what, []) if q.get("by") != "fights" and q.get("id") not in ids_] + [{**q, "by": "fights"} for q in add[what]]
    for id, more in add.get("change", {}).items():  # keys of a step, a piece or an extra that is there already
        for q in d["tasks"] + d.get("pieces", []) + d.get("extras", []):
            if isinstance(q, dict) and q.get("id") == id:
                q.update(more)
    for (l, id), (few, kinds, says, heal) in WAVES.items():
        for q in d["tasks"] if l == level else []:
            if isinstance(q, dict) and q["id"] == id:
                e = q.get("entry") or q["area"]
                spots = sorted((v.get("at") or v["beat"][0] for v in q["guards"]), key=lambda a: -((a[0] - e[0]) ** 2 + (a[1] - e[1]) ** 2))
                q["more"] = [[few, [[kind, *spots[i % len(spots)]] if i < len(spots) else [kind, spots[i % len(spots)][0] + 1.3, spots[i % len(spots)][1] + 1.0] for i, kind in enumerate(kinds.split())], says, heal]]
    for id, lines in add.get("waves", {}).items():  # more waves of a step that is there already: [[how few left, [[kind, x, z]...], says, share of health given back], ...]
        for q in d["tasks"]:
            if isinstance(q, dict) and q["id"] == id:
                q["more"] = [w for w in q.get("more", []) if w not in lines] + lines
    if end:
        open(path, "w").write(json.dumps(d, ensure_ascii=False, indent=1) + end[0])
    else:
        kit.dump(path, d)
    print(level, "+", ", ".join(ids) or "-", "| lamps", len(d.get("lamps", [])))


def people(level, cast):
    """Who stands where, for those named here: {"who": [{"when", "at", "yaw", ...}]} takes the place of their lines in the story."""
    path = os.path.join(kit.ROOT, "stories", level + ".json")
    was = open(path).read()
    d = json.loads(was)
    if all(d.get("cast", {}).get(who) == lines for who, lines in cast.items()):
        return
    d.setdefault("cast", {}).update(cast)
    if json.dumps(json.loads(was), ensure_ascii=False, indent=1) == was.rstrip("\n"):
        open(path, "w").write(json.dumps(d, ensure_ascii=False, indent=1) + ("\n" if was.endswith("\n") else ""))
    else:
        kit.dump(path, d)


def call(step, level, who, words):
    """The leader's own reason, in the story file (it goes in as text, so that the file keeps its shape)."""
    path = os.path.join(kit.ROOT, "stories", level + ".json")
    was = open(path).read()
    d = json.loads(was)
    bark = {"id": "b_" + step, "when": ["entered:" + step, "!done:" + step], "who": who, "says": words, "now": True}
    if bark in d.get("barks", []):
        return
    old = [b for b in d.get("barks", []) if b["id"] == bark["id"]]
    text = json.dumps(bark, ensure_ascii=False)
    if old:
        sys.exit(f"{level}: take the old line {bark['id']} out of {path} first")
    if d.get("barks"):
        new = was.replace('"barks": [', '"barks": [\n  ' + text + ",", 1)
    elif '"barks"' in was:
        new = re.sub(r'"barks": \[\s*\]', lambda _: '"barks": [' + text + "]", was, count=1)
    else:
        new = was.replace("{", '{\n "barks": [' + text + "],", 1)
    assert bark in json.loads(new)["barks"], level
    open(path, "w").write(new)


if __name__ == "__main__":
    from fights_list import CALLS, LEVELS, WAVES
    LEVELS.setdefault("rw_sleeping_asura", {})
    for l, a in LEVELS.items():
        if len(sys.argv) < 2 or l in sys.argv[1:]:
            put(l, a)
            if "cast" in a:
                people(l, a["cast"])
    for step, (l, who, words) in CALLS.items():
        if len(sys.argv) < 2 or l in sys.argv[1:]:
            call(step, l, who, words)
