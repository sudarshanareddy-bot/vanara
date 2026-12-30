"""A bare field to try chapter 4's wind on (rw_test_wind); never part of the journey."""
import json, os
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "..", "slice", "levels", "rw_test_wind.json")
d = {"format": 1, "id": "rw_test_wind", "name": "Test wind", "chapter": -1, "seed": 7, "realm": "hills", "land_look": {"water": "none"}, "land": {"middle": [0, 50], "half": [40, 70]}, "start": [0, 0],
     "trail": [[0, 0, 0, 110, 6]], "gift": "vayu", "grown": {"vayu": 1},
     "climbs": [{"way": [[0, -10, 4, 14], [0, 120, 4, 14]], "bank": 4}],
     "extras": [
         {"do": "wind", "id": "wind", "grows": []},
         {"do": "chasm", "id": "cuts", "cuts": [{"a": [-26, z], "b": [26, z], "wide": 11, "floor": -4, "end": -6} for z in (30, 58, 88)]},
         {"do": "windfall", "id": "log_a", "how": "tip", "at": [0, 23.6], "to": [0, 36.2], "thick": 0.75},
         {"do": "wind_wheel", "id": "wheel_b", "at": [6, 49], "yaw": 205},
         {"do": "drawbridge", "id": "bridge_b", "at": [0, 51.8], "to": [0, 64.2], "by": "wheel_b"},
         {"do": "wind_wheel", "id": "wheel_c", "at": [7, 79], "yaw": 205},
         {"do": "windfall", "id": "log_c", "how": "sling", "at": [0, 81.8], "to": [0, 94.2], "by": "wheel_c", "thick": 0.75},
         {"do": "bears", "id": "bears", "at": [0, 14], "many": 6, "path": [[0, 14], [0, 23.0], [0, 37.2], [0, 51.2], [0, 65], [0, 81.0], [0, 95.2], [0, 105]],
          "gaps": {"1": "log_a", "3": "bridge_b", "5": "log_c"}}],
     "tasks": [{"type": "reach", "id": "top", "title": "The end", "goal": "Go to the end", "area": [0, 112, 3], "main": True}]}
json.dump(d, open(OUT, "w"), indent=1)
