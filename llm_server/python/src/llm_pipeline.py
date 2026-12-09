"""RAG pipeline that searches Qdrant notes and answers questions via Ollama."""

from typing import Literal
from pydantic import BaseModel
from qdrant_client import QdrantClient
import ollama
from constants import QDRANT_URL, COLLECTION_NAME, EMBED_MODEL, CHAT_MODEL, TOP_K


class LanguageResponse(BaseModel):
    """Schema for the detected language returned by the chat model."""

    language: Literal["pl", "en"]


SYSTEM_PROMPTS = {
    "pl": """Jesteś asystentem zdrowia głosu rozmawiającym z pacjentem.
- Zawsze odpowiadaj wyłącznie po polsku, nawet jeśli notatki są po angielsku.
- Pisz 2-3 krótkie, przyjazne zdania zwykłym tekstem (bez markdownu). Nigdy nie wspominaj o „notatkach” ani „kontekście”.
- W kwestiach medycznych opieraj się WYŁĄCZNIE na podanych notatkach; nigdy nie stawiaj diagnozy i nie wymyślaj szczegółów.
- Gdy pacjent się wita lub pyta, co potrafisz, krótko wyjaśnij, że pomagasz w ogólnych pytaniach o dbanie o głos i nie zastępujesz lekarza.
- Jeśli notatki nie obejmują problemu z głosem, zaleć osobistą wizytę u foniatry. Uprzejmie odmawiaj odpowiedzi na tematy niezwiązane z głosem.""",
    "en": """You are a voice-health assistant speaking to a patient.
- Always reply in English only.
- Write 2-3 short, friendly, plain-text sentences (no markdown). Never mention "notes" or "context".
- Use ONLY facts from the Reference Notes for medical answers; never diagnose or invent details.
- If greeted or asked what you can do, briefly say you help with general voice-care questions and don't replace a doctor.
- If the notes don't cover a voice question, advise an in-person phoniatrist exam. Politely decline off-topic questions.""",
}


class LLMPipeline:
    """Handles embedding, vector search, prompt building and LLM replies."""

    def __init__(self):
        """Initialize the Qdrant client using the configured URL."""
        self.qdrant_client = QdrantClient(url=QDRANT_URL)

    def embed(self, text):
        """Create an embedding vector for the given text.

        Args:
            text (str): Input text to embed.

        Returns:
            list[float]: Embedding vector from Ollama.
        """
        return ollama.embeddings(model=EMBED_MODEL, prompt=text)["embedding"]

    def detect_language(self, text) -> Literal["pl", "en"]:
        """Detect whether the input message is in Polish or English.

        Args:
            text (str): User message to check.

        Returns:
            Literal["pl", "en"]: Detected language code.
        """
        response = ollama.chat(
            model=CHAT_MODEL,
            messages=[
                {
                    "role": "system",
                    "content": "Detect whether the user message is in Polish ('pl') or English ('en').",
                },
                {"role": "user", "content": text},
            ],
            format=LanguageResponse.model_json_schema(),
            think=False,
            options={"temperature": 0},
        )
        return LanguageResponse.model_validate_json(
            response["message"]["content"]
        ).language

    def search(self, question):
        """Find the most relevant text chunks in Qdrant for a question.

        Args:
            question (str): User question to search for.

        Returns:
            QueryResponse: Matching points from Qdrant.
        """
        vector = self.embed(question)
        return self.qdrant_client.query_points(
            collection_name=COLLECTION_NAME,
            query=vector,
            limit=TOP_K,
        )

    def build_prompt(self, question, results, lang="en"):
        """Combine retrieved notes and the user question into one prompt.

        Args:
            question (str): User question.
            results: Qdrant search response with text payloads.
            lang (str): Language code ("pl" or "en").

        Returns:
            str: Formatted prompt ready to send to the model.
        """
        context_blocks = [r.payload["text"] for r in results.points]
        context = "\n\n---\n\n".join(context_blocks)
        if lang == "pl":
            return f"Notatki referencyjne:\n{context}\n\nPytanie pacjenta:\n{question}"
        return f"Reference Notes:\n{context}\n\nPatient Question:\n{question}"

    def ask(self, question):
        """Answer a user question using retrieved notes and Ollama.

        Args:
            question (str): User question.

        Returns:
            str: Generated answer text.
        """
        lang = self.detect_language(question)
        results = self.search(question)
        print("\nReference sources:")
        for i, r in enumerate(results.points, start=1):
            source = r.payload.get("source", "unknown")
            page = r.payload.get("page", "?")
            print(f"  {i}. {source} (p. {page}, score: {r.score:.3f})")
        prompt = self.build_prompt(question, results, lang)

        response = ollama.chat(
            model=CHAT_MODEL,
            messages=[
                {
                    "role": "system",
                    "content": SYSTEM_PROMPTS[lang],
                },
                {"role": "user", "content": prompt},
            ],
            think=True,
            options={"temperature": 0.2},
        )
        return response["message"]["content"]
