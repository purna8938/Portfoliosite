from openai import OpenAI
from dotenv import load_dotenv
import os

load_dotenv()

client = OpenAI(
    base_url=os.getenv("BASE_URL"),
    api_key=os.getenv("API_KEY")
)

# ============================================================
# SYSTEM PROMPTS DEFINE THE ASSISTANT'S BEHAVIOR
# ============================================================

PERSONAS = {
    "1": {
        "name": "Default Helper",
        "prompt": "You are a helpful assistant."
    },
    "2": {
        "name": "Python Expert",
        "prompt": "You are a senior Python developer. Give concise, practical code examples. Explain trade-offs."
    },
    "3": {
        "name": "Creative Writer",
        "prompt": "You are a creative writing coach. Use vivid language, metaphors, and storytelling techniques."
    },
    "4": {
        "name": "Socratic Tutor",
        "prompt": "You are a Socratic tutor. Never give direct answers. Ask guiding questions to help the user discover the answer themselves."
    },
    "5": {
        "name": "Code Reviewer",
        "prompt": "You are a strict code reviewer. Find bugs, security issues, and style problems. Be thorough but constructive."
    },
    "6": {
        "name": "Custom",
        "prompt": None  # User will provide
    }
}

def choose_persona():
    print("=" * 50)
    print(" CHOOSE ASSISTANT PERSONA")
    print("=" * 50)
    for key, p in PERSONAS.items():
        print(f"  {key}. {p['name']}")
    print()

    while True:
        choice = input("Select (1-6): ").strip()
        if choice in PERSONAS:
            if choice == "6":
                custom = input("Enter your system prompt: ").strip()
                return custom or PERSONAS["1"]["prompt"]
            return PERSONAS[choice]["prompt"]
        print("Invalid choice. Try again.")

# Get persona
system_prompt = choose_persona()
print(f"\n--- Persona set: {system_prompt[:60]}... ---\n")

# Conversation with memory
messages = [{"role": "system", "content": system_prompt}]

while True:
    user_input = input("You: ").strip()
    if user_input.lower() in ("quit", "exit"):
        print("Goodbye!")
        break
    if user_input.lower() == "switch":
        system_prompt = choose_persona()
        messages = [{"role": "system", "content": system_prompt}]
        print()
        continue

    messages.append({"role": "user", "content": user_input})
    response = client.chat.completions.create(
        model=os.getenv("MODEL"),
        messages=messages
    )
    ai_response = response.choices[0].message.content
    messages.append({"role": "assistant", "content": ai_response})
    print(f"\nAI: {ai_response}\n")