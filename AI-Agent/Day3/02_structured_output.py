from openai import OpenAI
from dotenv import load_dotenv
import os
import json

load_dotenv()

client = OpenAI(
    base_url=os.getenv("BASE_URL"),
    api_key=os.getenv("API_KEY")
)

# ============================================================
# STRUCTURED OUTPUT - Force JSON format
# ============================================================

SYSTEM_PROMPT = """You are a task planner. Break down user goals into structured JSON plans.

Always respond with valid JSON only. No extra text.

Schema:
{
  "goal": "user's high-level goal",
  "steps": [
    {"step": 1, "action": "specific action", "tool": "tool_name_or_null", "reasoning": "why this step"}
  ],
  "estimated_time_minutes": number,
  "risks": ["risk1", "risk2"]
}"""

messages = [
    {"role": "system", "content": SYSTEM_PROMPT},
    {"role": "user", "content": "I want to build a personal website with a blog"},
    {"role": "assistant", "content": """{
  "goal": "Build a personal website with a blog",
  "steps": [
    {"step": 1, "action": "Choose tech stack (static site generator vs CMS)", "tool": null, "reasoning": "Foundation for all other decisions"},
    {"step": 2, "action": "Set up repository and hosting", "tool": "github_pages", "reasoning": "Free, reliable hosting for static sites"},
    {"step": 3, "action": "Create basic site structure (home, about, blog index)", "tool": null, "reasoning": "Core pages needed before content"},
    {"step": 4, "action": "Add blog post template with frontmatter", "tool": null, "reasoning": "Standardized format for writing posts"},
    {"step": 5, "action": "Write and publish first 3 blog posts", "tool": null, "reasoning": "Content makes the site useful immediately"},
    {"step": 6, "action": "Add analytics and SEO basics", "tool": "google_analytics", "reasoning": "Track visitors and improve discoverability"}
  ],
  "estimated_time_minutes": 180,
  "risks": ["Scope creep adding too many features", "Design paralysis on styling choices"]
}"""},
    {"role": "user", "content": "I want to learn Spanish in 3 months"}
]

print("=" * 60)
print(" STRUCTURED OUTPUT - JSON Response Demo")
print("=" * 60)
print("System prompt forces JSON output. Try your own goals!\n")

while True:
    user_input = input("Your goal: ").strip()
    if user_input.lower() in ("quit", "exit"):
        print("Goodbye!")
        break

    messages.append({"role": "user", "content": user_input})
    response = client.chat.completions.create(
        model=os.getenv("MODEL"),
        messages=messages,
        temperature=0.3  # Lower = more consistent JSON
    )
    ai_response = response.choices[0].message.content
    messages.append({"role": "assistant", "content": ai_response})

    # Try to parse and pretty-print
    try:
        parsed = json.loads(ai_response)
        print(f"\nAI (parsed JSON):\n{json.dumps(parsed, indent=2)}\n")
    except json.JSONDecodeError:
        print(f"\nAI (raw - not valid JSON):\n{ai_response}\n")