from llm_pipeline import LLMPipeline

def main():
    llm = LLMPipeline()
    while True:
        question = input("Question: ").strip()
        if question.lower() in ("exit"):
            break
        if not question:
            continue
        answer = llm.ask(question)
        print(f"\nAnswer:\n{answer}\n")

if __name__ == "__main__":
    main()