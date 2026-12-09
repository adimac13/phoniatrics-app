"""Helper script to extract a selected page range from a PDF file."""

from pypdf import PdfReader, PdfWriter
from pathlib import Path

main_dir = Path("llm_server/resources")


def crop_pdf(input_path, output_path, start_page, end_page):
    """Save a range of pages from one PDF into a new PDF file.

    Args:
        input_path (Path | str): Path to the source PDF file.
        output_path (Path | str): Path where the new PDF will be saved.
        start_page (int): First page to include.
        end_page (int): Last page to include.
    """
    reader = PdfReader(str(input_path))
    writer = PdfWriter()
    
    for i in range(start_page - 1, min(end_page, len(reader.pages))):
        writer.add_page(reader.pages[i])
        
    with open(str(output_path), "wb") as f:
        writer.write(f)


if __name__ == "__main__":
    input_path = Path("nihms-221840.pdf")
    start_page = 1
    end_page = 5

    crop_pdf(main_dir / "raw" / input_path, main_dir / "processed" / (input_path.stem + f"_{start_page}_{end_page}.pdf"), start_page, end_page)