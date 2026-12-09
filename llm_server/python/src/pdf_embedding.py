"""Script to extract text from PDF files, embed chunks and save them in Qdrant."""

from qdrant_client import QdrantClient
from pypdf import PdfReader
from qdrant_client.models import Distance, VectorParams, PointStruct
from constants import CHUNK_SIZE, COLLECTION_NAME, QDRANT_URL, CHUNK_OVERLAP, EMBED_MODEL, EMBED_DIM
import ollama
from pathlib import Path
import uuid

qdrant_client = QdrantClient(url=QDRANT_URL)


def extract_text(file):
    """Read text from each non-empty page of a PDF file.

    Args:
        file (Path | str): Path to the PDF file.

    Yields:
        tuple[int, str]: Page number (starting at 1) and stripped page text.
    """
    reader = PdfReader(str(file))
    text = ""
    for page_num, page in enumerate(reader.pages, start = 1):
        text = page.extract_text() or ""
        new_text = text.strip()
        if new_text:
            yield page_num, new_text


def divide_to_chunks(text):
    """Split text into overlapping word chunks.

    Args:
        text (str): Input text to split.

    Yields:
        str: Text chunks of up to CHUNK_SIZE words with CHUNK_OVERLAP overlap.
    """
    words = text.split()
    if not words:
        return
    start = 0
    while start < len(words):
        end = start + CHUNK_SIZE
        yield " ".join(words[start : end])
        if end >= len(words):
            return
        start = end - CHUNK_OVERLAP


def get_embedding(text):
    """Generate an embedding vector for a text chunk using Ollama.

    Args:
        text (str): Text chunk to embed.

    Returns:
        list[float]: Embedding vector.
    """
    prompt = f"{text}"
    response = ollama.embeddings(model = EMBED_MODEL, prompt = prompt)
    return response["embedding"]


def process_text(file):
    """Extract, chunk, embed, and upload all text from one PDF file to Qdrant.

    Args:
        file (Path): Path to the PDF file to index.
    """
    if not qdrant_client.collection_exists(collection_name=COLLECTION_NAME):
        qdrant_client.create_collection(collection_name=COLLECTION_NAME, vectors_config=VectorParams(size = EMBED_DIM, distance=Distance.COSINE))

    points = []

    for page_num, page_text in extract_text(file):
        for chunk_idx, chunk in enumerate(divide_to_chunks(page_text)):
            vector = get_embedding(chunk)
            points.append(
                PointStruct(
                    id = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"{file.name}_{page_num}_{chunk_idx}")),
                    vector = vector,
                    payload={
                        "source" : file.name,
                        "page" : page_num,
                        "text" : chunk
                    }

                )
            )

    if points:
        qdrant_client.upsert(collection_name = COLLECTION_NAME, points = points)


if __name__ == "__main__":
    pdf_dir = Path('llm_server/resources/processed')
    pdf_files = list(pdf_dir.glob('*.pdf'))

    for pdf in pdf_files:
        print(f"Processing {pdf.name}...")
        process_text(pdf)