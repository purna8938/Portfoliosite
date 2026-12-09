from openai import OpenAI
from dotenv import load_dotenv
import os

# Load configuration
load_dotenv()

# Create AI client
client = OpenAI(
    base_url=os.getenv("BASE_URL"),
    api_key=os.getenv("API_KEY")
)

print("=" * 50)
print(" AI Assistant with Conversation Memory")
print("=" * 50)
print("Commands: 'quit' to exit, 'clear' to reset memory, 'show' to see history\n")

# Conversation history - this IS the memory
messages = [
    {"role": "system", "content": "You are a helpful assistant. Remember details the user shares."}
]

while True:
    user_input = input("You: ").strip()

    if user_input.lower() == "quit":
        print("\nAI: Goodbye!")
        break
    elif user_input.lower() == "clear":
        messages = [messages[0]]  # Keep system message only
        print("AI: Memory cleared.\n")
        continue
    elif user_input.lower() == "show":
        print("\n--- Conversation History ---")
        for i, msg in enumerate(messages):
            role = msg["role"].upper()
            content = msg["content"][:80] + "..." if len(msg["content"]) > 80 else msg["content"]
            print(f"  {i}. [{role}] {content}")
        print()
        continue

    # Add user message to memory
    messages.append({"role": "user", "content": user_input})

    # Get response (sends FULL history each time)
    response = client.chat.completions.create(
        model=os.getenv("MODEL"),
        messages=messages
    )

    ai_response = response.choices[0].message.content

    # Add AI response to memory
    messages.append({"role": "assistant", "content": ai_response})

    print(f"\nAI: {ai_response}\n")