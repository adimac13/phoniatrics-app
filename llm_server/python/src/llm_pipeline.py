from qdrant_client import QdrantClient
import ollama
from constants import QDRANT_URL, COLLECTION_NAME, EMBED_MODEL, CHAT_MODEL, TOP_K

class LLMPipeline:
    def __init__(self):
        self.qdrant_client = QdrantClient(url=QDRANT_URL)

    def embed(self, text):
        prompt = f"search_document: {text}"
        return ollama.embeddings(model=EMBED_MODEL, prompt=prompt)["embedding"]

    def search(self, question):
        vector = self.embed(question)
        return self.qdrant_client.query_points(
            collection_name=COLLECTION_NAME,
            query=vector,
            limit=TOP_K,
        )

    def build_prompt(self, question, results):
        context_blocks = [r.payload['text'] for r in results.points]
        context = "\n\n---\n\n".join(context_blocks)
        return f"""Clinical Knowledge & Reference Notes:
            {context}

            Patient Question:
            {question}"""

    def ask(self, question):
        results = self.search(question)
        prompt = self.build_prompt(question, results)

        system_prompt = """You are an experienced phoniatrist talking directly to a patient.
            Rules:
            1. Tone & Length: Keep replies short (2-4 sentences) and easy to understand. Avoid complex medical jargon.
            2. Natural Voice: Never say "based on the context", "according to the text", or mention reference notes.
            3. Grounding: Use only facts from the reference notes. Do not invent medical details.
            4. Fallback: If the notes don't cover the issue, tell the patient simply that this requires an in-person voice exam to check properly. If the question is not about voice, throat, or speech, briefly mention it is outside your field."""

        response = ollama.chat(
            model=CHAT_MODEL,
            messages=[
                {
                    "role": "system",
                    "content": system_prompt
                },
                {"role": "user", "content": prompt},
            ],
            think = False,
        )
        answer = response["message"]["content"]
        return answer
