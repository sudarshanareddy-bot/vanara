"""Writes slice/levels/test_lightning.json: the small ground on which Indra's three steps are tried."""
import json, os
Y = 2.0
def water(id, **k): return {"do": "fort_water", "id": id, **k}
d = {"format": 1, "id": "test_lightning", "name": "Test lightning", "intro": "", "chapter": -1, "seed": 9, "realm": "hills", "land": {"middle": [48, 14], "half": [72, 40]}, "start": [0, 6],
 "sky": {"time": "evening", "weather": "monsoon"}, "trail": [[-6, 4, 100, 4, 3.0]], "gift": "indra", "grown": {"indra": 3}, "country": {"hills": 0.6},
 "extras": [
  {"do": "fort_ground", "id": "floor", "floors": [[-14, 0, 112, 30, Y]], "bank": 4.0},
  water("a", at=[0, 18], opens=["ga"], runs=[{"id": "a0", "way": [[-9, 14], [0, 14], [0, 21]], "y": Y}], pillars=[{"id": "pa", "at": [0, 21], "in": "a0"}], signs=[6, 27.4, 180, Y + 4]),
  water("b", at=[24, 16], opens=["gb"], runs=[{"id": "b0", "way": [[24, 7], [24, 14]], "y": Y}, {"id": "bl", "way": [[24, 14], [16, 14], [16, 20]], "from": "b0", "when": {"w": 0}, "y": Y}, {"id": "br", "way": [[24, 14], [32, 14], [32, 20]], "from": "b0", "when": {"w": 1}, "y": Y}],
        wheels=[{"id": "w", "at": [24, 18]}], pillars=[{"id": "pl", "at": [16, 20], "in": "bl"}, {"id": "pr", "at": [32, 20], "in": "br"}], signs=[24, 27.4, 180, Y + 4]),
  water("c", at=[56, 16], opens=["gc"], runs=[{"id": "c0", "way": [[56, 3], [56, 10]], "y": Y}], basins=[{"id": "pool", "at": [56, 17], "half": [8, 7], "y": Y - 1.0, "high": 0.85, "secs": 8, "from": ["c0"], "sinks_when": {"d": 0}}],
        wheels=[{"id": "d", "at": [67, 17], "says": "Turn the drain"}], pillars=[{"id": "c1", "at": [51, 20], "in": "pool"}, {"id": "c2", "at": [61, 20], "in": "pool"}, {"id": "c3", "at": [56, 14], "in": "pool"}], signs=[56, 27.4, 180, Y + 4]),
  water("e", at=[90, 18], opens=["ge"], runs=[{"id": "e0", "way": [[80, 14], [100, 14]], "when": {"x": 0}, "sinks": True, "y": Y}], wheels=[{"id": "x", "at": [80, 9]}], hearts=[{"id": "h", "at": [90, 21], "stay": 30}], signs=[90, 27.4, 180, Y + 4])],
 "pieces": [{"kind": "gate", "id": g, "at": [x, 27.8], "yaw": 180, "stay": -1} for g, x in (("ga", 6), ("gb", 24), ("gc", 56), ("ge", 90))]
   + [{"kind": "block", "id": "ra", "at": [0, 21], "wide": 5, "deep": 5, "high": 0.6, "up": 5.6, "roof": True}, {"kind": "block", "id": "re", "at": [90, 21], "wide": 7, "deep": 6, "high": 0.6, "up": 4.6, "roof": True}],
 "camps": [{"id": "wet", "at": [56, 20], "guards": [{"kind": "warrior", "at": [54, 20]}, {"kind": "warrior", "at": [59, 18]}]}],
 "tasks": [{"type": "reach", "id": "end", "title": "End", "goal": "Go on", "area": [108, 14, 4], "main": True}]}
json.dump(d, open(os.path.join(os.path.dirname(__file__), "../../../slice/levels/test_lightning.json"), "w"), indent=1)
