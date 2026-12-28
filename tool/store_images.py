"""Draws the Google Play feature graphic and removes the transparency channel,
which both stores refuse, from the screenshots.

Run after tool/screenshots/store_test.dart, from the repository root:
python3 tool/store_images.py FONT_FOLDER (needs Pillow). FONT_FOLDER holds
Roboto and is bin/cache/artifacts/material_fonts in the Flutter SDK.
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SCALE = 2  # Drawn larger, then reduced, for smooth edges.
NAVY, SLATE, BLUE, RED = "#0F172A", "#CBD5E1", "#2563EB", "#EF4444"
TEXTS = {
    "en-US": ["Read PDFs.", "Merge, split, compress.", "All on your phone."],
    "sw": ["Soma PDF.", "Unganisha, gawanya, punguza.", "Yote kwenye simu yako."],
}


def page(width: int, height: int, accent: str) -> Image.Image:
    """A sheet of paper with a heading, a picture and lines."""
    image = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    pen = ImageDraw.Draw(image)
    pen.rounded_rectangle((0, 0, width - 1, height - 1), width // 14, fill="#FFFFFF")
    edge = width // 9
    pen.rounded_rectangle((edge, edge, width * 0.62, edge * 1.7), edge // 3, fill=accent)
    pen.rounded_rectangle((edge, edge * 2.5, width - edge, edge * 5.3), edge // 4, fill="#DBEAFE")
    y = edge * 6.1
    for part in (1, 0.92, 1, 0.55):
        right = edge + (width - 2 * edge) * part
        pen.rounded_rectangle((edge, y, right, y + edge * 0.36), edge // 6, fill=SLATE)
        y += edge * 0.95
    return image


def feature(texts: list[str], fonts: Path) -> Image.Image:
    size = (1024 * SCALE, 500 * SCALE)
    left, right = Image.new("RGB", (1, 1), "#1D4ED8"), Image.new("RGB", (1, 1), NAVY)
    fade = Image.linear_gradient("L").rotate(90).resize(size)
    image = Image.composite(left.resize(size), right.resize(size), fade)
    for angle, x, y, accent in ((-9, 800, 262, RED), (7, 700, 250, BLUE)):
        sheet = page(230 * SCALE, 320 * SCALE, accent)
        sheet = sheet.rotate(angle, expand=True, resample=Image.Resampling.BICUBIC)
        image.paste(sheet, (x * SCALE - sheet.width // 2, y * SCALE - sheet.height // 2), sheet)
    pen = ImageDraw.Draw(image)
    title = ImageFont.truetype(fonts / "Roboto-Bold.ttf", 76 * SCALE)
    pen.text((72 * SCALE, 118 * SCALE), "Nizy PDF", "#FFFFFF", title)
    line = ImageFont.truetype(fonts / "Roboto-Regular.ttf", 34 * SCALE)
    for number, text in enumerate(texts):
        pen.text((74 * SCALE, (232 + 48 * number) * SCALE), text, "#E2E8F0", line)
    return image.resize((1024, 500), Image.Resampling.LANCZOS)


def main() -> None:
    fonts = Path(sys.argv[1])
    for language, texts in TEXTS.items():
        feature(texts, fonts).save(f"store/google-play/{language}/images/featureGraphic.png")
    for file in Path("store").rglob("[0-9]_*.png"):
        with Image.open(file) as image:
            image.convert("RGB").save(file, optimize=True)


if __name__ == "__main__":
    main()
