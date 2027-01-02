#!/usr/bin/env python3
## Takes pieces out of a character's .glb that hang on no joint ("neutral_bone"): Angada's file of 2 January held the nine signs of his gada, floating beside him. tools/strip_loose.py slice/characters/angada.glb
import json, struct, sys
import numpy as np

KIND = {5123: "<u2", 5121: "u1"}
for f in sys.argv[1:]:
    b = open(f, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    j, rest = json.loads(b[20:20 + n]), b[20 + n:]
    data = rest[8:]
    loose = [i for i, x in enumerate(j["skins"][0]["joints"]) if j["nodes"][x]["name"] == "neutral_bone"]
    gone = 0
    for m in j["meshes"]:
        keep = []
        for p in m["primitives"]:
            if "JOINTS_0" in p["attributes"]:
                a = j["accessors"][p["attributes"]["JOINTS_0"]]
                v = j["bufferViews"][a["bufferView"]]
                at = v.get("byteOffset", 0) + a.get("byteOffset", 0)
                assert not v.get("byteStride"), "packed otherwise"
                q = np.frombuffer(data, KIND[a["componentType"]], 4 * a["count"], at).reshape(-1, 4)
                if loose and (q[:, 0] == loose[0]).all():
                    gone += 1
                    continue
            keep.append(p)
        m["primitives"] = keep
    if gone:
        s = json.dumps(j, separators=(",", ":")).encode()
        s += b" " * (-len(s) % 4)
        open(f, "wb").write(b[:8] + struct.pack("<I", 20 + len(s) + len(rest)) + struct.pack("<I", len(s)) + b"JSON" + s + rest)
    print(f"{f}: {gone} loose pieces taken out")
