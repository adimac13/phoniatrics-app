from qdrant_client import QdrantClient
from pypdf import PdfReader
from qdrant_client.models import Distance, VectorParams, PointStruct
from constants import CHUNK_SIZE, COLLECTION_NAME, QDRANT_URL, CHUNK_OVERLAP, EMBED_MODEL, EMBED_DIM
import ollama
from pathlib import Path
import uuid

qdrant_client = QdrantClient(url=QDRANT_URL)

def extract_text(file):
    reader = PdfReader(str(file))
    text = ""
    for page_num, page in enumerate(reader.pages, start = 1):
        text = page.extract_text() or ""
        new_text = text.strip()
        if new_text:
            yield page_num, new_text

def divide_to_chunks(text):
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
    prompt = f"search_document: {text}"
    response = ollama.embeddings(model = EMBED_MODEL, prompt = prompt)
    return response["embedding"]

def process_text(file):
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