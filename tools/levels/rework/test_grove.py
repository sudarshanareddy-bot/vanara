"""Test ground for Sita's ashoka grove on the land.  python3 tools/levels/rework/test_grove.py"""
from kit import *
write({"id": "test_grove", "name": "Test: the ashoka grove", "intro": "", "chapter": -1, "seed": 4, "realm": "garden",
    "land": {"middle": [0, 0], "half": [60, 60]}, "land_look": {"water": "none"}, "sky": {"time": "night", "weather": "clear"}, "trail": [[0, -33, 0, -8, 1.3], [0, 8, 0, 20, 1.2], [8, 0, 10, 1, 1.0]], "start": [0, -24],
    "extras": [{"do": "ashoka_grove", "id": "grove", "at": [0, 0], "room": 37}],
    "epilogue": {"at": [0, 0], "cast": {"sita": {"look": "sita", "at": [1.5, 0, -1.9], "face": [0, 0, -6]}}, "shots": [{"secs": 2, "from": [5, 1.7, -12], "at": [0, 2.2, 0], "fov": 46}]},
    "tasks": [{"type": "reach", "id": "end", "title": "The end", "goal": "Go on", "area": [0, 20, 3], "main": True}]})
