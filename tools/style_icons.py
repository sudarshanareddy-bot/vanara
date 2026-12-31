"""Draws the icons of the moves (page "Your way") into slice/ui/icons, in the golden style of the others."""
import math, os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../slice/ui/icons")
src = open(OUT + "/bow.svg").read()
HEAD = src[:src.index("</defs>") + 7]
INK = "#1d120c"
def rot(p, a): return "".join(p).replace("<g>", f'<g transform="rotate({a} 64 64)">')
def g(t, body): return f'<g transform="{t}">{body}</g>'
MACE = '<rect x="59" y="58" width="10" height="56" rx="3" fill="url(#g)"/><path d="M55 111h18l-4 8a6 6 0 0 1-10 0z" fill="url(#g)"/><path d="M52 58h24l-4 9H56z" fill="url(#g)"/><path d="M64 10C43 11 35 24 35 36c0 14 12 24 29 24s29-10 29-24C93 24 85 11 64 10z" fill="url(#g)"/><path d="M50 14c-9 14-7 32 4 43M78 14c9 14 7 32-4 43M37 34c16 6 38 6 54 0" fill="none" style="stroke:#5e350c" stroke-width="2.4"/>'
def line(d, col="#ffd98a", w=6): return f'<path d="{d}" fill="none" stroke-width="{w+5}"/><path d="{d}" fill="none" style="stroke:{col}" stroke-width="{w}"/>'
def arrow(x0, y0, x1, y1, w=5):
    a = math.degrees(math.atan2(y1 - y0, x1 - x0)); n = math.hypot(x1 - x0, y1 - y0)
    return g(f"translate({x0} {y0}) rotate({a:.1f})", line(f"M4 0H{n-14:.0f}", "#d9a765", w) + f'<path d="M{n-20:.0f} -11L{n:.0f} 0L{n-20:.0f} 11z" fill="url(#s)"/><path d="M8 0L-3 -9H9L19 0L9 9H-3z" fill="#fff4dc"/>')
def star(x, y, r, r2, k, fill, a=0):
    p = [(x + (r if i % 2 == 0 else r2) * math.cos(math.radians(a + i * 180 / k)), y + (r if i % 2 == 0 else r2) * math.sin(math.radians(a + i * 180 / k))) for i in range(2 * k)]
    return '<path d="M' + "L".join(f"{q[0]:.1f} {q[1]:.1f}" for q in p) + f'z" fill="{fill}"/>'
sweep = '<path d="M10 74A56 56 0 0 1 92 14L97 3L121 25L90 36L93 26A44 44 0 0 0 10 74z" fill="url(#m)"/>'
flame = '<path d="M66 4c6 22 38 36 38 74 0 26-18 44-40 44S24 104 24 80c0-18 10-28 16-42 6 6 9 12 10 20C60 44 68 26 66 4z" fill="url(#m)"/><path d="M66 56c4 14 18 22 18 40 0 14-9 22-20 22s-20-8-20-21c0-10 6-15 9-23 4 3 6 6 7 10 4-8 7-16 6-28z" fill="#ffe98a"/>'
ears = '<path d="M46 26C26 8 -2 20 2 52c3 24 20 38 38 30z" fill="url(#g)"/><path d="M82 26c20-18 48-6 44 26-3 24-20 38-38 30z" fill="url(#g)"/>'
elephant = ears + '<path d="M64 14c-22 0-32 16-30 36 1 14 9 22 15 28 5 6 5 16 5 26 0 14 8 20 18 20 11 0 17-8 15-18l-9 1c1 5-2 7-5 7-4 0-5-3-5-9 0-10 1-20 6-27 6-7 14-14 15-28 2-20-3-36-25-36z" fill="#e6ab4a"/><path d="M50 72c-4 8-14 14-24 13 4 9 24 10 32-2zM78 72c4 8 14 14 24 13-4 9-24 10-32-2z" fill="#fff4dc"/><circle cx="48" cy="50" r="4.5" fill="#1d120c"/><circle cx="80" cy="50" r="4.5" fill="#1d120c"/><path d="M56 88h15M57 99h13" fill="none" style="stroke:#8a5312" stroke-width="3"/>'
kick = star(100, 44, 30, 13, 8, "url(#m)", 10) + '<path d="M2 82L66 42l12 24L14 116z" fill="#c98b57"/><path d="M0 78l22-14 16 34-24 22z" fill="#b3261a"/><path d="M22 64l16 34" fill="none" style="stroke:#ffd98a" stroke-width="5"/><path d="M62 38C58 28 56 18 60 11c5-7 14-5 17 4l19 50c4 11-3 19-13 17-8-2-10-8-12-15z" fill="#c98b57"/><path d="M55 48l10-7 13 24-10 7z" fill="url(#g)"/>' + line("M54 104h34M70 119h30", "#ffd98a", 4)
def orb(x, y, r, a): return f'<g transform="translate({x} {y}) rotate({a})"><path d="M0 {-r}C{-r*1.6:.0f} {-r} {-r*2.6:.0f} -3 {-r*4:.0f} 0C{-r*2.6:.0f} 3 {-r*1.6:.0f} {r} 0 {r}z" fill="url(#m)"/><circle r="{r}" fill="#ffd84a"/><circle r="{r*.5:.1f}" fill="#fff8d8" stroke="none"/></g>'
petal = '<path d="M64 64C56 45.1 58.4 23.5 64 10C69.6 23.5 72 45.1 64 64z" fill="url(#m)" opacity=".85" transform="rotate(%d 64 64)"/>'
lotus = '<path d="M64 88C46 84 36 72 34 58c10 0 16 4 20 9 0-10 4-18 10-25 6 7 10 15 10 25 4-5 10-9 20-9-2 14-12 26-30 30z" fill="#ffd98a"/><path d="M64 88c-8-6-11-14-10-21M64 88c8-6 11-14 10-21" fill="none"/>'
inward = "".join(f'<g transform="rotate({a} 64 64)"><path d="M57 6h14v18h11L64 44L46 24h11z" fill="url(#m)"/></g>' for a in range(0, 360, 60))
ICONS = {
 "move_whirl": g("rotate(42 64 64) translate(64 64) scale(.74) translate(-64 -64)", MACE) + sweep + g("rotate(180 64 64)", sweep),
 "move_answer": star(64, 58, 62, 34, 9, "url(#m)", 5) + star(64, 58, 38, 22, 9, "#fff2c4", 25) + g("rotate(38 64 64) translate(64 68) scale(.86) translate(-64 -64)", MACE),
 "move_elephant": elephant,
 "move_flame": flame,
 "move_escape": g("translate(64 78) scale(.72) translate(-64 -64)", MACE) + line("M18 62C24 26 104 26 110 62", "#ffd98a", 4) + star(18, 66, 18, 7, 4, "#ffe98a", 0) + star(110, 66, 18, 7, 4, "#ffe98a", 0) + star(64, 20, 20, 8, 4, "#ffe98a", 0),
 "move_three": arrow(26, 112, 22, 6, 5) + arrow(34, 114, 88, 18, 5) + arrow(40, 122, 124, 74, 5),
 "move_kick": kick,
 "move_rain": arrow(34, 6, 20, 84, 5) + arrow(76, 14, 62, 104, 5) + arrow(116, 2, 102, 80, 5) + line("M6 104h28M38 122h46M88 100h30", "#ffd98a", 4),
 "move_lights": orb(108, 30, 13, -28) + orb(114, 70, 13, 4) + orb(92, 106, 13, 34),
 "move_gather": inward + '<circle cx="64" cy="64" r="15" fill="#fff2c4"/>',
 "stillness": '<circle cx="64" cy="64" r="56" fill="#0c2b2a"/><circle cx="64" cy="64" r="56" fill="none" style="stroke:#ffc24a" stroke-width="6"/>' + "".join(petal % a for a in range(0, 360, 30)) + '<circle cx="64" cy="64" r="38" fill="#0c2b2a"/>' + g("translate(64 64) scale(.86) translate(-64 -66)", lotus),
}
stone = open(OUT + "/namestone.svg").read() # the same stone without the name of Rama, for the chapters before 8
at = stone.index('<g fill="none" style="stroke:#b3180f"')
open(OUT + "/silentstone.svg", "w").write(stone[:at] + g("translate(65 62) scale(.62) translate(-64 -60)", lotus) + stone[stone.index("</g>", at) + 4:])
for k, body in ICONS.items():
    open(f"{OUT}/{k}.svg", "w").write(HEAD + f'<g stroke="{INK}" stroke-width="2.6" stroke-linejoin="round" stroke-linecap="round">{body}</g></svg>')
