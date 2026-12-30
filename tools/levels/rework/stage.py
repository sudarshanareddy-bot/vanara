"""Short words for the pictures of a scene (slice/theatre/scene.gd), for the levels of chapter 7."""


def sh(frm, at, says=None, to=None, fov=38, secs=None, **k):
    """One picture. says: "Name: words"; the name in small letters is also whose mouth moves. do: {id: {...}}."""
    q = {"from": frm, "at": at, "fov": fov, **k}
    if to:
        q["to"] = to
    if says:
        n, w = says.split(": ", 1)
        q["says"] = [n, w]
        q.setdefault("speaker", n.lower())
        if k.get("off"):  # he is heard, not seen: off = whose face the picture is about
            q["speaker"], q["heads"] = "", [q.pop("off")]
        secs = secs or round(2.2 + len(w) * 0.062, 1)
    q["secs"] = secs or 3.0
    return q


def scene(id_, title, goal, at, cast, shots, set_=None, r=8, turn=0, **k):
    t = {"type": "scene", "id": id_, "title": title, "goal": goal, "area": [at[0], at[1], r], "entry": list(at), "at": list(at), "turn": turn, "cast": cast, "shots": shots, "main": True, **k}
    if set_:
        t["set"] = set_
    return t


def place(who, x, z, face=None, up=0, **k):
    """Where somebody stands at the beginning of a picture (a cut)."""
    q = {"from": [x, up, z], **k}
    if face is not None:
        q["face"] = face
    if "clip" in k:
        q["blend"] = 0
    return {who: q}
