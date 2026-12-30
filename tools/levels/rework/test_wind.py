"""A bare field to try chapter 4's wind on (rw_test_wind); never part of the journey."""
import json, os
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "..", "slice", "levels", "rw_test_wind.json")
d = {"format": 1, "id": "rw_test_wind", "name": "Test wind", "chapter": -1, "seed": 7, "realm": "hills", "land": {"middle": [0, 30], "half": [40, 50]}, "start": [0, 0],
     "trail": [[0, 0, 0, 20, 7], [0, 20, 0, 60, 7]], "gift": "vayu", "grown": {"vayu": 1},
     "extras": [{"do": "wind", "id": "wind", "grows": []}],
     "tasks": [{"type": "reach", "id": "top", "title": "The end", "goal": "Go to the end", "area": [0, 70, 3], "main": True}]}
json.dump(d, open(OUT, "w"), indent=1)
