# Phoniatrics LLM Server (Python)

Python backend for the voice-care chat assistant. It uses Retrieval-Augmented Generation (RAG) with Qdrant for vector search, Ollama for embeddings and text generation and FastAPI to serve chat requests.

## Source Files

All source files live in `src/`:

- `constants.py` — Configuration values for text chunking, Qdrant URL/collection name and Ollama models.
- `split_pdf.py` — Helper script to extract selected page ranges from raw PDFs in `llm_server/resources/raw` into `llm_server/resources/processed`.
- `pdf_embedding.py` — Extracts text from processed PDFs, splits it into overlapping chunks, generates embeddings via Ollama and uploads them to Qdrant.
- `llm_pipeline.py` — `LLMPipeline` class handling language detection (Polish/English), vector search in Qdrant, prompt construction and answer generation.
- `cmd_chat.py` — Interactive terminal script for testing `LLMPipeline` locally.
- `main.py` — FastAPI server exposing `POST /chat` with shared-secret authentication and basic request queueing.

## Requirements

- Python 3.11+
- Docker (for running Qdrant)
- Ollama with the models configured in `src/constants.py`:
  - Embeddings: `qwen3-embedding:4b`
  - Chat: `SpeakLeash/bielik-minitron-7B-v3.0-instruct:Q5_K_M`

## Setup

1. Start Qdrant from the repository root:

```bash
docker run -d --name qdrant -p 6333:6333 -p 6334:6334 -v "$(pwd)/llm_server/qdrant/qdrant_storage:/qdrant/qdrant_storage" qdrant/qdrant
```

2. Create a virtual environment and install dependencies:

```bash
cd llm_server/python
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

3. Pull the required Ollama models:

```bash
ollama pull qwen3-embedding:4b
ollama pull SpeakLeash/bielik-minitron-7B-v3.0-instruct:Q5_K_M
```

4. Configure `.env` in the repository root (see `.env.example`):

```env
SECRET_KEY=your_origin_secret_here
```

## Indexing PDFs

Place source PDFs in `llm_server/resources/processed` (or trim pages first with `src/split_pdf.py`), then run from the repository root:

```bash
python llm_server/python/src/pdf_embedding.py
```

## Running the Server

Start the FastAPI server from `llm_server/python/src`:

```bash
cd llm_server/python/src
fastapi dev
```

For quick local testing without HTTP, run the CLI chat:

```bash
python llm_server/python/src/cmd_chat.py
```

## API

### `POST /chat`

- **Header**: `x-origin-secret: <SECRET_KEY>`
- **Request body**:

```json
{
  "prompt": "How can I take care of my voice?"
}
```

- **Response (`200 OK`)**:

```json
{
  "response": "..."
}
```

- **Error codes**: `403` (invalid or missing secret), `429` (request queue full), `500` (internal LLM error).
