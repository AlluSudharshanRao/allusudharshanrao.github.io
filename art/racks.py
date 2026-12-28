"""Fits the racks to the page's colors and cuts them to size into public/racks. Needs Pillow and numpy. Run from the site folder."""
import numpy as np
from PIL import Image, ImageFilter
for tone, bg in (("dark", (19, 16, 18)), ("light", (250, 248, 245))):   # --bg in src/styles/base.css
    a = np.asarray(Image.open(f"art/out/racks-{tone}.png").convert("RGB")).astype(float); b = np.array(bg, float)
    # Empty space becomes exactly the page's color, so the picture has no edge.
    far = np.median(a[60:260, -500:-60].reshape(-1, 3), 0)
    o = b + np.clip(a - far, 0, 255) * (1 - b / 255) if tone == "dark" else b * np.clip(a / far, 0, 1.02)
    im = Image.fromarray(np.clip(o, 0, 255).round().astype("uint8")); im = im.crop((0, 0, int(im.width * .66), im.height))   # the right third is empty
    for w in (2112, 1267, 900):
        im.resize((w, round(im.height * w / im.width)), Image.LANCZOS).filter(ImageFilter.UnsharpMask(.7, 60, 1)).save(f"public/racks/{tone}-{w}.webp", quality=80, method=6)
