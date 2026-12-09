from openai import OpenAI
from dotenv import load_dotenv
import os
import json
import datetime
import random

load_dotenv()

client = OpenAI(
    base_url=os.getenv("BASE_URL"),
    api_key=os.getenv("API_KEY")
)

# ============================================================
# TOOL CALLING - The key to AGENTS (not just chatbots)
# ============================================================

# Define available tools
TOOLS = [
    {
        "type": "function",
        "function": {
            "name": "get_current_time",
            "description": "Get the current date and time",
            "parameters": {"type": "object", "properties": {}}
        }
    },
    {
        "type": "function",
        "function": {
            "name": "calculate",
            "description": "Perform basic math calculations",
            "parameters": {
                "type": "object",
                "properties": {
                    "expression": {"type": "string", "description": "Math expression like '2 + 3 * 4'"}
                },
                "required": ["expression"]
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "get_weather",
            "description": "Get weather for a location (simulated)",
            "parameters": {
                "type": "object",
                "properties": {
                    "location": {"type": "string", "description": "City name"}
                },
                "required": ["location"]
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "save_note",
            "description": "Save a note to memory",
            "parameters": {
                "type": "object",
                "properties": {
                    "title": {"type": "string"},
                    "content": {"type": "string"}
                },
                "required": ["title", "content"]
            }
        }
    }
]

# Tool implementations
def get_current_time():
    return {"time": datetime.datetime.now().isoformat()}

def calculate(expression):
    try:
        # Safe eval for basic math
        allowed = set("0123456789+-*/(). ")
        if all(c in allowed for c in expression):
            result = eval(expression)
            return {"result": result}
        return {"error": "Invalid characters in expression"}
    except Exception as e:
        return {"error": str(e)}

def get_weather(location):
    # Simulated - in real use, call a weather API
    conditions = ["sunny", "cloudy", "rainy", "partly cloudy"]
    temp = random.randint(10, 30)
    return {
        "location": location,
        "temperature_c": temp,
        "condition": random.choice(conditions),
        "note": "Simulated data - not real weather"
    }

def save_note(title, content):
    # In a real app, save to file/database
    return {"saved": True, "title": title, "note_id": random.randint(1000, 9999)}

TOOL_FUNCTIONS = {
    "get_current_time": get_current_time,
    "calculate": calculate,
    "get_weather": get_weather,
    "save_note": save_note
}

SYSTEM_PROMPT = """You are an assistant with tools. Use them when needed.

Available tools:
- get_current_time: Check the time
- calculate: Do math
- get_weather: Check weather (simulated)
- save_note: Save notes

Decide when to use tools vs answer directly."""

messages = [{"role": "system", "content": SYSTEM_PROMPT}]

print("=" * 60)
print(" TOOL CALLING - Agent with Tools")
print("=" * 60)
print("Try: 'What time is it?', 'Calculate 15 * 23', 'Weather in Tokyo', 'Save note: meeting at 3pm'")
print("Type 'quit' to exit\n")

while True:
    user_input = input("You: ").strip()
    if user_input.lower() in ("quit", "exit"):
        print("Goodbye!")
        break

    messages.append({"role": "user", "content": user_input})

    # First call - model decides whether to use tools
    response = client.chat.completions.create(
        model=os.getenv("MODEL"),
        messages=messages,
        tools=TOOLS,
        tool_choice="auto"
    )

    msg = response.choices[0].message

    # If model wants to call tools
    if msg.tool_calls:
        messages.append(msg)  # Add assistant's tool call request

        for tool_call in msg.tool_calls:
            func_name = tool_call.function.name
            func_args = json.loads(tool_call.function.arguments)

            print(f"  [Calling {func_name}({func_args})...]")

            # Execute the tool
            if func_name in TOOL_FUNCTIONS:
                result = TOOL_FUNCTIONS[func_name](**func_args)
            else:
                result = {"error": f"Unknown tool: {func_name}"}

            # Send tool result back
            messages.append({
                "role": "tool",
                "tool_call_id": tool_call.id,
                "content": json.dumps(result)
            })

        # Second call - model responds with tool results
        response = client.chat.completions.create(
            model=os.getenv("MODEL"),
            messages=messages
        )
        ai_response = response.choices[0].message.content
    else:
        ai_response = msg.content

    messages.append({"role": "assistant", "content": ai_response})
    print(f"\nAI: {ai_response}\n")