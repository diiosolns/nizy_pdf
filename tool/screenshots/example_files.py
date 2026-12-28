"""Writes made-up PDFs for the screenshots to build/screenshot-files.

Needs reportlab and pillow.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageOps
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.lib.utils import simpleSplit
from reportlab.pdfgen import canvas

FOLDER = Path(__file__).parents[2] / "build" / "screenshot-files"
WIDTH, HEIGHT = A4
FILES = [
    ("School fees 2027", 2, "#2563EB"),
    ("Business plan 2027", 12, "#0F766E"),
    ("Tenancy agreement", 9, "#7C3AED"),
    ("Mwongozo wa mtumiaji", 14, "#B45309"),
    ("Katiba ya kikundi", 6, "#B91C1C"),
]

OUTLINE = ["Summary", "The market", "Customers", "Operations", "Suppliers", "Staff"]
HEADINGS = ["Summary", "What we need", "Next steps"]
TEXT = [
    "The shop opened in 2021 and serves about 300 customers a week. Sales grew "
    "every year, mostly from school supplies and printing. This plan explains how "
    "a second shop near the bus station would pay for itself in two years.",
    "The second shop needs a printer, shelves and stock for three months. Rent is "
    "paid every six months. Two people run the shop, and one of them also serves "
    "customers who order by phone.",
    "Agree the rent before the end of March, order the printer in April and open "
    "in May, before the schools start the new term. Count the sales every week and "
    "compare them with this plan.",
]
PICTURE = Image.linear_gradient("L").rotate(90).resize((480, 130))
PICTURE = ImageOps.colorize(PICTURE, "#0EA5E9", "#FDE68A", mid="#34D399")

FOLDER.mkdir(parents=True, exist_ok=True)
for title, count, color in FILES:
    pdf = canvas.Canvas(str(FOLDER / f"{title}.pdf"), pagesize=A4, invariant=1)
    for number in range(1, count + 1):
        pdf.bookmarkPage(f"part{number}")
        pdf.addOutlineEntry(OUTLINE[(number - 1) % len(OUTLINE)], f"part{number}", number % 3 != 1)
        pdf.setFillColor(HexColor(color))
        pdf.rect(0, HEIGHT - 120, WIDTH, 120, stroke=0, fill=1)
        pdf.setFillColor(HexColor("#FFFFFF"))
        pdf.setFont("Helvetica-Bold", 34)
        pdf.drawString(56, HEIGHT - 75, title if number == 1 else f"Part {number}")
        pdf.setFillColor(HexColor("#1E293B"))
        y = HEIGHT - 170
        for index, paragraph in enumerate(TEXT):
            pdf.setFont("Helvetica-Bold", 16)
            pdf.drawString(56, y, HEADINGS[index])
            y -= 24
            pdf.setFont("Helvetica", 13)
            for line in simpleSplit(paragraph, "Helvetica", 13, WIDTH - 112):
                pdf.drawString(56, y, line)
                y -= 19
            y -= 16
            if index == 0:
                # A picture, to see what low light does to it.
                pdf.drawInlineImage(PICTURE, 56, y - 130, WIDTH - 112, 130)
                y -= 164
        pdf.showPage()
    pdf.save()

# Drawn hills with camera grain, so that they compress like photos.
PHOTOS = [("#F97316", "#FEF3C7"), ("#0EA5E9", "#E0F2FE"), ("#7C3AED", "#FBCFE8")]
for number, (sky, haze) in enumerate(PHOTOS, 1):
    photo = ImageOps.colorize(Image.linear_gradient("L").resize((2400, 1800)), sky, haze)
    draw = ImageDraw.Draw(photo)
    draw.ellipse((300 * number, 300, 300 * number + 320, 620), fill="#FFFBEB")
    draw.polygon([(0, 1200), (700, 700), (1300, 1250), (1900, 800), (2400, 1300), (2400, 1800), (0, 1800)], fill="#14532D")
    draw.polygon([(0, 1500), (900, 1200), (2400, 1600), (2400, 1800), (0, 1800)], fill="#166534")
    grain = Image.effect_noise(photo.size, 24).convert("RGB")
    Image.blend(photo, grain, 0.12).save(FOLDER / f"photo-{number}.jpg", quality=92)

pdf = canvas.Canvas(str(FOLDER / "Safari photos.pdf"), pagesize=A4, invariant=1)
for number in range(1, len(PHOTOS) + 1):
    pdf.drawImage(str(FOLDER / f"photo-{number}.jpg"), 40, 240, WIDTH - 80, (WIDTH - 80) * 0.75)
    pdf.showPage()
pdf.save()
