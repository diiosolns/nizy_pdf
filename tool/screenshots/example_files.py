"""Writes made-up PDFs for the screenshots to build/screenshot-files.

Needs reportlab and pillow.
"""

from pathlib import Path

from PIL import Image, ImageOps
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
