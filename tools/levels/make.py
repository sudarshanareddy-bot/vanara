"""Writes the level files of the main story. See kit.py."""
import glob, importlib, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

# changed by hand since: writing them again would bring back the old order of the gods' gifts
KEEP = ["c1_06_border", "c1_08_duel", "c1_16_directions", "c2_19_cursed", "c2_20_asura", "c2_25_cave", "c2_26_golden", "c2_28_guardian", "c3_34_camp", "c3_37_boats", "c3_39_seizer", "c4_53_quarry", "c4_54_plan", "c5_71_vajra", "c5_76_rally", "c5_78_kumbha", "c5_79_narantaka", "c5_85_falsesita", "c5_87_mahaparshva", "c5_90_final", "c6_94_raiders", "c6_95_laststand"]


def main():
    only = sys.argv[1:]
    for f in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), "ch*.py"))):
        importlib.import_module(os.path.basename(f)[:-3])
    path = os.path.join(kit.ROOT, "stories", "cards.json")
    book = json.load(open(path))
    for f in kit.LEVELS:
        l = f()
        if l.id not in KEEP and (not only or any(l.id.startswith(o) for o in only)):
            l.write()
            print(l.id, len(l.d["tasks"]), "steps")
        for k, c in l.cards.items():
            if k not in book["order"]:
                book["order"].append(k)
            book["cards"][k] = c
    kit.dump(path, book)


main()
