#!/usr/bin/env python3
"""Renders the Play Store feature graphic (1024x500) in DE and EN.

Uses the app's own palette (lib/src/style/palette.dart), fonts
(assets/fonts) and icon (data/icon), so it matches the screenshots.

    python3 tool/gen_feature_graphic.py
    -> docs/store/feature_graphic_de.png, docs/store/feature_graphic_en.png
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
W, H = 1024, 500
PARCHMENT_LIGHT = (248, 240, 221)
PARCHMENT_DARK = (233, 218, 184)
INK = (43, 33, 24)
INK_FADED = (92, 74, 48)
GOLD = (169, 128, 42)

TEXTS = {
    "de": {
        "subtitle": "Bibelverse spielend lernen",
        "words": ["Denn", "Gott", "Welt", "Liebe", "Glaube", "Hoffnung",
                  "Leben", "Licht", "Wort", "Gnade", "Frieden", "Segen"],
    },
    "en": {
        "subtitle": "Learn Bible verses by playing",
        "words": ["For", "God", "world", "love", "faith", "hope",
                  "life", "light", "Word", "grace", "peace", "bless"],
    },
}


def font(name, size):
    return ImageFont.truetype(str(ROOT / "assets/fonts" / name), size)


def background():
    img = Image.new("RGB", (W, H))
    px = img.load()
    cx, cy = W * 0.62, H * 0.5
    maxd = (W ** 2 + H ** 2) ** 0.5 / 1.6
    for y in range(H):
        for x in range(W):
            t = min(1.0, ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5 / maxd)
            px[x, y] = tuple(round(a + (b - a) * t)
                             for a, b in zip(PARCHMENT_LIGHT, PARCHMENT_DARK))
    return img


def render(lang):
    cfg = TEXTS[lang]
    img = background()

    # Faded "flying" words drifting across the right half.
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    rnd = random.Random(7)
    # Kept out of the title/subtitle band (y ~120-320 right of the icon)
    # and away from the edges so nothing is clipped or hidden.
    slots = [(560, 45), (850, 75), (700, 100), (960, 40), (590, 395),
             (800, 425), (940, 360), (470, 455), (690, 465), (430, 40),
             (930, 465), (480, 375)]
    for word, (x, y) in zip(cfg["words"], slots):
        f = font("SourceSerif4-SemiBold.ttf", rnd.randint(22, 34))
        d.text((x, y), word, font=f, fill=INK_FADED + (rnd.randint(45, 85),),
               anchor="mm")
    img.paste(layer, (0, 0), layer)

    # Icon with a soft shadow.
    icon = Image.open(ROOT / "data/icon/Icon_Flying_Words_512.png").convert(
        "RGBA").resize((330, 330), Image.LANCZOS)
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    alpha = icon.split()[3].point(lambda a: a * 0.35)
    shadow.paste((60, 40, 20, 255), (72, 98), alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(10))
    img.paste(shadow, (0, 0), shadow)
    img.paste(icon, (60, 85), icon)

    d = ImageDraw.Draw(img)
    title = font("CormorantGaramond-Bold.ttf", 104)
    sub = font("SourceSerif4-Regular.ttf", 36)
    tx = 420
    d.text((tx, 215), "Flying Words", font=title, fill=INK, anchor="ls")
    d.line((tx + 4, 245, tx + 470, 245), fill=GOLD, width=3)
    d.text((tx + 2, 300), cfg["subtitle"], font=sub, fill=INK_FADED,
           anchor="ls")

    out = ROOT / f"docs/store/feature_graphic_{lang}.png"
    img.save(out, optimize=True)
    print("wrote", out.relative_to(ROOT))


if __name__ == "__main__":
    for lang in TEXTS:
        render(lang)
