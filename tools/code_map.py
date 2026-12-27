#!/usr/bin/env python3
"""Writes docs/CODE-MAP.md: one line for every code file of the game, taken from
the first ## comment at its top. Run it from the project folder after adding,
renaming or removing a file:  python3 tools/code_map.py"""
import glob
import os
import re

ROOTS = ["slice"]
WIDTH = 110


def says(path):
    words = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            if line.startswith("##"):
                words.append(line[2:].strip())
            elif words:
                break
    text = " ".join(words)
    first = re.split(r"(?<=[.]) ", text)[0] if text else "(no description at its top)"
    return first if len(first) <= WIDTH else first[:WIDTH].rsplit(" ", 1)[0] + " ..."


def main():
    out = ["# Code map",
           "",
           "Made by `python3 tools/code_map.py`; do not edit by hand. Number = size in KB.",
           "Search it (`grep -i rain docs/CODE-MAP.md`) instead of reading it whole.",
           "Over 25 KB: never open the file whole; `grep -n '^func' <file>`, then read only those lines."]
    for root in ROOTS:
        files = sorted(glob.glob(root + "/**/*.gd", recursive=True), key=lambda p: (os.path.dirname(p), p))
        folder = None
        for path in files:
            here = os.path.dirname(path)
            if here != folder:
                folder = here
                out += ["", "## " + here]
            size = max(1, round(os.path.getsize(path) / 1000))
            out.append(f"- `{os.path.basename(path)}` {size}: {says(path)}")
    with open("docs/CODE-MAP.md", "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")


if __name__ == "__main__":
    main()
