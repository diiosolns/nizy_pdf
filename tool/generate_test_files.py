"""Writes the PDFs in test/fixtures. Needs reportlab and pypdf.

    python3 tool/generate_test_files.py
"""

import io
from pathlib import Path

from pypdf import PdfReader, PdfWriter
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


FOLDER.mkdir(exist_ok=True)
(FOLDER / "three-pages.pdf").write_bytes(pages(3, "Page"))
locked = PdfWriter(clone_from=PdfReader(io.BytesIO(pages(2, "Secret"))))
locked.encrypt("siri", algorithm="AES-256")
with (FOLDER / "locked.pdf").open("wb") as file:
    locked.write(file)
