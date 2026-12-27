"""Writes the PDFs in test/fixtures. Needs reportlab, pypdf and pillow.

    python3 tool/generate_test_files.py
"""

import io
from pathlib import Path

from PIL import Image
from pypdf import PdfReader, PdfWriter
from pypdf.constants import UserAccessPermissions
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas

FOLDER = Path(__file__).parent.parent / "test" / "fixtures"


def pages(count: int, title: str) -> bytes:
    data = io.BytesIO()
    pdf = canvas.Canvas(data, pagesize=A4, invariant=1)
    for number in range(1, count + 1):
        pdf.setFont("Helvetica-Bold", 40)
        pdf.drawString(72, 740, f"{title} {number}")
        pdf.setFillColorRGB(0.9, 0.2, 0.2)
        pdf.rect(72, 600, 300, 80, fill=1)
        pdf.setFillColorRGB(0, 0, 0)
        pdf.showPage()
    pdf.save()
    return data.getvalue()


def handbook() -> bytes:
    """Six pages of text with an outline and links."""
    data = io.BytesIO()
    pdf = canvas.Canvas(data, pagesize=A4, invariant=1)
    links = [
        ("Go to chapter 3", None),
        ("Visit the website", "https://example.com/a?b=c"),
        ("Run a script", "javascript:alert(1)"),
    ]
    for number in range(1, 7):
        pdf.bookmarkPage(f"chapter{number}")
        pdf.addOutlineEntry(f"Chapter {number}", f"chapter{number}", 0)
        pdf.setFont("Helvetica-Bold", 30)
        pdf.drawString(72, 740, f"Chapter {number}")
        pdf.setFont("Helvetica", 16)
        pdf.drawString(72, 690, "The Harvest begins after the long")
        pdf.drawString(72, 668, "rains. Every harvest is counted.")
        if number == 1:
            for index, (text, address) in enumerate(links):
                y = 600 - 60 * index
                pdf.drawString(72, y, text)
                area = (60, y - 15, 400, y + 30)
                if address is None:
                    pdf.linkAbsolute("", "chapter3", area)
                else:
                    pdf.linkURL(address, area)
        if number == 2:
            pdf.bookmarkHorizontal("section", 0, 300)
            pdf.addOutlineEntry("Lower section", "section", 1)
            pdf.drawString(72, 280, "Lower section")
        pdf.showPage()
    pdf.save()
    return data.getvalue()


def scan() -> bytes:
    """Two pages that are one picture each, without text."""
    data = io.BytesIO()
    pdf = canvas.Canvas(data, pagesize=A4, invariant=1)
    for _ in range(2):
        # A white picture with a dark bar, as inline data.
        pixels = bytes(255 if y not in (3, 4) else 40 for y in range(20) for _ in range(14))
        pdf.drawInlineImage(Image.frombytes("L", (14, 20), pixels), 0, 0, *A4)
        pdf.showPage()
    pdf.save()
    return data.getvalue()


FOLDER.mkdir(exist_ok=True)
(FOLDER / "three-pages.pdf").write_bytes(pages(3, "Page"))
locked = PdfWriter(clone_from=PdfReader(io.BytesIO(pages(2, "Secret"))))
locked.encrypt("siri", algorithm="AES-256")
with (FOLDER / "locked.pdf").open("wb") as file:
    locked.write(file)
(FOLDER / "handbook.pdf").write_bytes(handbook())
(FOLDER / "scan.pdf").write_bytes(scan())
# Opens without a password, but the author allows neither copying nor printing.
restricted = PdfWriter(clone_from=PdfReader(io.BytesIO(handbook())))
restricted.encrypt(
    "",
    "owner",
    permissions_flag=UserAccessPermissions(0),
    algorithm="AES-256",
)
with (FOLDER / "restricted.pdf").open("wb") as file:
    restricted.write(file)
