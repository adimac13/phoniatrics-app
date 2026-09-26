LLM pipeline setup

1. Start Qdrant

docker run -d --name qdrant -p 6333:6333 -p 6334:6334 -v "$(pwd)/llm_server/qdrant/qdrant_storage:/qdrant/qdrant_storage" qdrant/qdrant

-----------------------

2. Create the Python environment

cd llm_server/python
python -m venv .venv
.venv\Scripts\Activate.ps1

Install dependencies:

pip install -r requirements.txt

-----------------------

3. Start Ollama and download the models

The model names are defined in llm_server/python/src/constants.py. Download them with:

ollama pull nomic-embed-text
ollama pull qwen3.5:9b

-----------------------

4. Prepare PDF files

Place original PDF files in:

llm_server/resources/raw

To remove pages, edit the input filename, start_page and end_page in:

llm_server/python/src/split_pdf.py

Run it from the repository root:

python llm_server/python/src/split_pdf.py

The processed PDF is saved in:

llm_server/resources/processed

-----------------------

5. Process PDFs and upload them to Qdrant

Make sure the PDFs to process are in llm_server/resources/processed, then run:

python llm_server/python/src/pdf_embedding.py

The script processes every PDF in the processed directory and uploads the embeddings to Qdrant.

-----------------------

6. Chat with the LLM

python llm_server/python/src/cmd_chat.py

=====================================================================

Server setup

1. Start the FastAPI server from the directory containing `main.py`:

cd llm_server/python/src
fastapi dev

-----------------------

2. In a second terminal, start ngrok:

ngrok http 8000

-----------------------

3. Copy the HTTPS forwarding URL printed by ngrok into `ngrokURL` in the root `.env` file. Update `.env` whenever ngrok generates a new URL.

=====================================================================