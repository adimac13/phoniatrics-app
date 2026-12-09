"""Simple cli for chatting with the local LLM pipeline."""

from llm_pipeline import LLMPipeline


def main():
    """Run an interactive question-and-answer loop in the terminal."""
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