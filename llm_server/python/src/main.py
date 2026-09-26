from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from llm_pipeline import LLMPipeline

app = FastAPI()
chat = LLMPipeline()

class ChatRequest(BaseModel):
    prompt: str

class ChatResponse(BaseModel):
    response: str

@app.post("/chat", response_model=ChatResponse)
def chat_endpoint(payload: ChatRequest):
    try:
        output = chat.ask(payload.prompt)
        return ChatResponse(response=output)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))