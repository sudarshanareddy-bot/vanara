"""strip.py <start of the picture names> <out> [width]: joins the pictures of a scene to sheets <out>.jpg, <out>_2.jpg ..., number of the picture and second written on each."""
import glob, sys
from PIL import Image, ImageDraw
pre, out, w = sys.argv[1], sys.argv[2], int(sys.argv[3])
files = sorted(f for f in glob.glob(pre + "[0-9]*.jpg") if f[len(pre):-4].count("_") == 1)
cols = 1440 // w
h = w // 2
per = cols * (1440 // h)
print(out, len(files), "pictures,", -(-len(files) // per), "sheets")
for n in range(0, len(files), per):
    some = files[n:n + per]
    sheet = Image.new("RGB", (cols * w, -(-len(some) // cols) * h))
    for i, f in enumerate(some):
        p = Image.open(f)
        W = p.width
        p = p.crop((0, int(W * 0.039), W, int(W * 0.539))).resize((w, h), Image.LANCZOS)
        shot, t = f[len(pre):-4].split("_")
        d = ImageDraw.Draw(p)
        d.rectangle((0, 0, 50, 11), fill=(0, 0, 0))
        d.text((2, 0), "%s %.1f" % (int(shot), int(t) / 100), fill=(255, 255, 0))
        sheet.paste(p, (i % cols * w, i // cols * h))
    sheet.save(out + ("" if n == 0 else "_%d" % (n // per + 1)) + ".jpg", quality=85)
