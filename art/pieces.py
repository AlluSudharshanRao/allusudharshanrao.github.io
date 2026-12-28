"""Turns the pieces from art/pieces.mjs into public/objects and data/objects.json. Needs Pillow and numpy. Run from the site folder: python art/pieces.py [folder] [only these objects]

Each line below is one picture: its file, how it moves, when it starts and how long it takes, in seconds. They are drawn in this order.
The styles for the moves are in src/styles/base.css. Two kinds of picture keep only what changed since another one:
  after(a, b, covers)  the shadows and light that piece a brings, compared with picture b, without the parts its own pieces cover."""
import json, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter
R, OUT = Path(sys.argv[1] if len(sys.argv) > 1 else "art/out/pieces"), Path("public/objects"); OUT.mkdir(exist_ok=True)
after = lambda a, b, covers=(): (a, b, tuple(covers))
drop = lambda k, t, d=.6, prev=None, how="drop": [(after(f"s{k}", prev or f"s{k-1}", [f"p{k}"]), "fade", round(t + d * .5, 2), .2), (f"p{k}", how, t, d)]
plates = lambda ts: [(after(f"plate{i+1}", f"plate{i}" if i else "bare"), "fade", t, .22) for i, t in enumerate(ts)]
hop = lambda i: .1 + .17 * (i - 1)
OBJ = {
 "agents": (3.6, plates([hop(i) + .22 for i in (1, 2, 3, 4)] + [1.17, 1.62])
   + [(f"bot{i}", "hop", hop(i), .62) for i in (1, 2, 3, 4)] + [(f"blink{i}", "blink", 2.6 + .13 * (i - 1), .16) for i in (1, 2, 3, 4)]
   + [("bot5", "hop", .95, .62), ("blink5", "blink", 3.15, .16), ("paper", "slide", 1.45, .5), ("tick", "fade", 2.15, .28)]),
 "racks": (3.1, plates([.37, .59, .81]) + [(after("plate", "plate3"), "fade", 1.6, 1.05)]
   + [q for i in (1, 2, 3) for q in ((f"off{i}", "drop", .1 + .22 * (i - 1), .6), (f"on{i}", "power", 1.45 + .35 * (i - 1), .55))]),
 "platform": (3.4, plates([.55, 1.05, 1.5, 1.8]) + [(after("plate", "plate4"), "fade", 2.3, .5)]
   + [(f"box{i}", "lower", t, d) for i, t, d in ((1, .1, .8), (2, .6, .8), (3, 1.1, .75), (4, 1.4, .75), (5, 1.8, .75), (6, 2.1, .75))]),
 "gpu": (3.5, drop(1, .1, .6, "bare") + drop(2, .6, .55) + drop(3, 1., .6) + [(after("s4", "s3", ["p4"]), "fade", 2.2, .5), ("p4", "wipe", 1.6, 1.)] + drop(5, 2.6, .55)),
 "llm-serving": (3.6, drop(1, .1, .65, "bare") + [(after("on", "s1"), "power", .95, .55), (after("s2", "on", ["p2"]), "fade", 1.65, .25), ("p2", "pop", 1.5, .45),
   (after("s3", "s2", ["p3"]), "fade", 2., .25), ("p3", "pop", 1.85, .45), (after("full", "s3"), "wipe", 2.45, 1.)]),
 "search": (3.2, [(after("s9", "bare", [f"p{k}" for k in range(1, 10)]), "fade", 1., .3)] + [(f"p{k}", "deal", .1 + .09 * (k - 1), .45) for k in range(1, 10)] + [("p10", "scan", 1.3, 1.6)]),
 "network": (2.9, drop(1, .1, .6, "bare") + drop(2, .5, .6) + [(after("s7", "s2", [f"p{k}" for k in range(3, 8)]), "fade", 1.5, 1.)] + [(f"p{k}", "plug", 1.15 + .22 * (k - 3), .5) for k in range(3, 8)]),
 "pages": (3.5, drop(1, .1, .5, "bare") + [q for k in (2, 3, 4, 5) for q in drop(k, .1 + .22 * (k - 1), .5)] + [(after("ink", "p5"), "wipe", 1.65, 1.), ("p6", "drop", 2.75, .55)]),
}
def picture(obj, name):
    f = R / f"{obj}-{name}.png"
    return Image.open(R / "agents-bare.png" if name == "bare" else f).convert("RGBA")   # the bare plate is the same for all
def changed(obj, a, b, covers):
    im, blur = picture(obj, a), lambda i: np.asarray(i.convert("RGBa").filter(ImageFilter.GaussianBlur(3)), float)[..., :3]
    d = np.abs(blur(im) - blur(picture(obj, b))).max(2)
    m = np.asarray(Image.fromarray((np.clip((d - 1.2) / 3, 0, 1) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(4)), float) / 255
    for c in covers: m = m * (np.asarray(picture(obj, c).getchannel("A").filter(ImageFilter.MinFilter(9))) < 250)
    v = np.asarray(im).copy(); v[..., 3] = (v[..., 3] * m).astype("uint8"); v[v[..., 3] == 0] = 0
    return Image.fromarray(v)
def cut(job):
    """Trims a picture to what is in it, saves three sizes, and says where it goes, in percent of the object's box."""
    obj, what, whole = job; name = what if isinstance(what, str) else what[0] + "-new"
    im = picture(obj, what) if isinstance(what, str) else changed(obj, *what); W, H = im.size
    x0, y0, x1, y1 = (0, 0, W, H) if whole else im.getchannel("A").point(lambda v: 255 if v > 3 else 0).getbbox()
    x0, y0, x1, y1 = x0 // 4 * 4, y0 // 4 * 4, min(W, -(-x1 // 4) * 4), min(H, -(-y1 // 4) * 4); im = im.crop((x0, y0, x1, y1)); sizes = []
    file = "plate" if what == "bare" else f"{obj}-{name}"
    for w in (800, 1200, 1600):
        k = w / W; i = im if k == 1 else im.convert("RGBa").resize((round(im.width * k), round(im.height * k)), Image.LANCZOS).convert("RGBA")
        a = i.getchannel("A"); i = i.convert("RGB").filter(ImageFilter.UnsharpMask(.7, {800: 70, 1200: 45, 1600: 25}[w], 2)); i.putalpha(a)
        i.save(OUT / f"{file}-{w}.webp", quality={800: 82, 1200: 76, 1600: 72}[w], method=6, alpha_quality=90); sizes.append(i.width)
    return dict(file=file, at=[round(100 * x0 / W, 3), round(100 * y0 / H, 3), round(100 * im.width / W, 3)], sizes=sizes, height=im.height)
P = Path("data/objects.json"); done = json.loads(P.read_text()) if P.exists() else {}
with ThreadPoolExecutor(8) as pool:
    for obj, (end, moves) in OBJ.items():
        if len(sys.argv) > 2 and obj not in sys.argv[2:]: continue
        for f in OUT.glob(f"{obj}-*.webp"): f.unlink()
        rows = [("bare", "base", 0, 0), *moves, ("full", "still", end, .45)]
        cuts = pool.map(cut, [(obj, r[0], r[1] in ("base", "still")) for r in rows])
        done[obj] = dict(end=end, pictures=[dict(c, move=m, start=round(s, 2), takes=d) for c, (_, m, s, d) in zip(cuts, rows)])
        names = {p["file"] for p in done[obj]["pictures"]}
        print(obj, *(f"{w}: {sum((OUT / f'{n}-{w}.webp').stat().st_size for n in names) // 1024} KB" for w in (800, 1200, 1600)))
P.write_text(json.dumps(done, indent=1))
