"""Cuts the renders in art/out to the sizes screens need, sharpened at each size, into public/stack. Needs Pillow. Run from the site folder."""
from pathlib import Path
from PIL import Image, ImageFilter
for i, name in enumerate(["gpu", "llm-serving", "search", "platform", "agents"]):
    if not Path(f"art/out/plate-{i}.png").exists(): continue   # only the ones just rendered
    full = Image.open(f"art/out/plate-{i}.png").convert("RGBa")   # color multiplied by alpha, so the edges stay clean
    for w in (400, 520, 800, 1040, 1280):
        a = full.resize((w, w // 2), Image.LANCZOS).convert("RGBA")
        b = a.convert("RGB").filter(ImageFilter.UnsharpMask(.6, 70 if w < 700 else 45, 0)); b.putalpha(a.getchannel("A"))
        b.save(f"public/stack/{name}-{w}.webp", quality=88, method=6, alpha_quality=95)
