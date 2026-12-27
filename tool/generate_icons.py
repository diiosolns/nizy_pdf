"""Draws the Android legacy icons, iOS icons, iOS launch image and store icon.

The shape matches branding/logo.svg, the Android vector drawables and
lib/core/widgets/nizy_logo.dart. Change all of them together.

Run from the repository root: python3 tool/generate_icons.py (needs Pillow).
"""

import json
from pathlib import Path

from PIL import Image, ImageDraw

BLUE, WHITE, RED = (37, 99, 235), (255, 255, 255), (239, 68, 68)
SCALE = 4  # Drawn larger, then reduced, for smooth edges.


def draw(size: int, radius: float) -> Image.Image:
    """Returns the logo at size x size. Radius is a percentage; 0 fills the square."""
    big = size * SCALE
    unit = big / 100
    image = Image.new("RGBA", (big, big), BLUE + (0,))
    pen = ImageDraw.Draw(image)
    pen.rounded_rectangle((0, 0, big - 1, big - 1), radius * unit, fill=BLUE)

    points = [(32, 72), (32, 30), (68, 72), (68, 49)]
    half = 5.5
    for start, end in zip(points, points[1:]):
        pen.line([(x * unit, y * unit) for x, y in (start, end)], WHITE, round(2 * half * unit))
    for x, y in points:
        pen.ellipse([v * unit for v in (x - half, y - half, x + half, y + half)], fill=WHITE)
    pen.ellipse([v * unit for v in (60, 23, 76, 39)], fill=RED)
    return image.resize((size, size), Image.Resampling.LANCZOS)


def main() -> None:
    res = Path("android/app/src/main/res")
    for density, size in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
        draw(size, 24).save(res / f"mipmap-{density}/ic_launcher.png")

    assets = Path("ios/Runner/Assets.xcassets")
    icons = assets / "AppIcon.appiconset"
    for entry in json.loads((icons / "Contents.json").read_text())["images"]:
        size = round(float(entry["size"].split("x")[0]) * int(entry["scale"][0]))
        # Apple rounds the corners itself and rejects icons with transparency.
        draw(size, 0).convert("RGB").save(icons / entry["filename"])

    for scale, suffix in ((1, ""), (2, "@2x"), (3, "@3x")):
        draw(96 * scale, 24).save(assets / f"LaunchImage.imageset/LaunchImage{suffix}.png")

    draw(512, 0).convert("RGB").save("branding/play-store-icon-512.png")


if __name__ == "__main__":
    main()
