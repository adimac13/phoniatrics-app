import asyncio
import os
import secrets
from pathlib import Path
from dotenv import load_dotenv
from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel, Field
from llm_pipeline import LLMPipeline

load_dotenv(Path(__file__).resolve().parents[3] / ".env")

SECRET_KEY = os.getenv("SECRET_KEY", "")
MAX_QUEUE = 10
MAX_IN_FLIGHT = MAX_QUEUE + 1

app = FastAPI()
chat = LLMPipeline()

llm_lock = asyncio.Lock()
in_flight = 0

class ChatRequest(BaseModel):
    prompt: str = Field(..., min_length=1, max_length=1000)

class ChatResponse(BaseModel):
    response: str

@app.post("/chat", response_model=ChatResponse)
async def chat_endpoint(
    payload: ChatRequest,
    x_origin_secret: str | None = Header(default=None),
):
    if not SECRET_KEY or not secrets.compare_digest(x_origin_secret or "", SECRET_KEY):
        raise HTTPException(status_code=403, detail="Forbidden")

    global in_flight
    if in_flight >= MAX_IN_FLIGHT:
        raise HTTPException(
            status_code=429,
            detail="Server is busy. Please try again shortly.",
        )

    in_flight += 1
    try:
        async with llm_lock:
            output = await asyncio.to_thread(chat.ask, payload.prompt)
            return ChatResponse(response=output)
    except Exception as e:
        print(f"LLM error: {e}")
        raise HTTPException(status_code=500, detail="Internal server error")
    finally:
        in_flight -= 1
