"""Test ground for side goals (slice/side.gd).  python3 tools/levels/rework/test_side.py"""
from kit import *
write({"id": "test_side", "name": "Test: side goals", "intro": "", "chapter": -1, "seed": 4, "realm": "hills",
    "land": {"middle": [0, 20], "half": [60, 60]}, "land_look": {"water": "none"}, "trail": [[0, -10, 0, 60, 1.6]], "start": [0, -6],
    "tasks": [
        {"type": "fight", "id": "thieves", "title": "The Bell Thieves", "goal": "Drive off the bell thieves", "area": [-22, 14, 8], "entry": [-22, 14], "clear": [[-22, 14, 9]],
         "guards": [{"kind": "scout", "at": [-23, 15]}, {"kind": "scout", "at": [-21, 16]}, {"kind": "warrior", "at": [-22, 12]}],
         "side": {"offer": [-8, 12], "asks": "Somebody is hammering at bronze over there.", "reward": "all your health back", "heals": 1.0}},
        {"type": "reach", "id": "ledge", "title": "The Quiet Ledge", "goal": "Sit a while on the ledge", "area": [-14, 36, 2.5], "entry": [-14, 36],
         "side": {"offer": [-6, 34], "reward": "one petal of health, for good, and banyan balm", "gives": {"petals": 1}, "bag": {"balm": 2}}},
        {"type": "reach", "id": "end", "title": "The end", "goal": "Go on up the road", "area": [0, 56, 3], "main": True}]})
