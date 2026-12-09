from openai import OpenAI
from dotenv import load_dotenv
import os
import json
from pathlib import Path

# Load configuration
load_dotenv()

# Create AI client
client = OpenAI(
    base_url=os.getenv("BASE_URL"),
    api_key=os.getenv("API_KEY")
)

MEMORY_FILE = Path("conversation_memory.json")

# Load or initialize memory
if MEMORY_FILE.exists():
    with open(MEMORY_FILE, "r") as f:
        data = json.load(f)
        messages = data.get("messages", [
            {"role": "system", "content": "You are a helpful assistant. Remember details the user shares."}
        ])
    print(f"Loaded {len(messages) - 1} messages from memory.")
else:
    messages = [
        {"role": "system", "content": "You are a helpful assistant. Remember details the user shares."}
    ]

print("=" * 50)
print(" AI Assistant with Persistent Memory")
print("=" * 50)
print("Commands: 'quit' to exit, 'clear' to reset, 'show' to see history\n")

def save_memory():
    """Save conversation to file"""
    with open(MEMORY_FILE, "w") as f:
        json.dump({"messages": messages}, f, indent=2)

while True:
    user_input = input("You: ").strip()

    if user_input.lower() == "quit":
        save_memory()
        print("\nAI: Goodbye! Memory saved.")
        break
    elif user_input.lower() == "clear":
        messages = [messages[0]]  # Keep system message
        save_memory()
        print("AI: Memory cleared.\n")
        continue
    elif user_input.lower() == "show":
        print("\n--- Conversation History ---")
        for i, msg in enumerate(messages):
            role = msg["role"].upper()
            content = msg["content"][:100] + "..." if len(msg["content"]) > 100 else msg["content"]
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

    # Save after each exchange
    save_memory()

    print(f"\nAI: {ai_response}\n")