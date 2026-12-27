"""Writes made-up PDFs for the screenshots to build/screenshot-files.

Needs reportlab.
"""

from pathlib import Path

from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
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

FOLDER.mkdir(parents=True, exist_ok=True)
for title, count, color in FILES:
    pdf = canvas.Canvas(str(FOLDER / f"{title}.pdf"), pagesize=A4, invariant=1)
    for number in range(1, count + 1):
        pdf.setFillColor(HexColor(color))
        pdf.rect(0, HEIGHT - 120, WIDTH, 120, stroke=0, fill=1)
        pdf.setFillColor(HexColor("#FFFFFF"))
        pdf.setFont("Helvetica-Bold", 34)
        pdf.drawString(56, HEIGHT - 75, title if number == 1 else f"Part {number}")
        pdf.setFillColor(HexColor("#94A3B8"))
        y = HEIGHT - 170
        for line in range(26):
            if line % 9 == 0:
                pdf.rect(56, y, 180, 12, stroke=0, fill=1)
            else:
                pdf.rect(56, y, 420 + (line * 37) % 63, 6, stroke=0, fill=1)
            y -= 22
        pdf.showPage()
    pdf.save()
