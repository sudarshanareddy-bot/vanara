"""Writes the level files of the main story. See kit.py."""
import glob, importlib, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

KEEP = []  # levels that are now worked on by hand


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
