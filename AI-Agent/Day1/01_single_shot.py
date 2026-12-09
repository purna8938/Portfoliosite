from openai import OpenAI

from dotenv import load_dotenv

import os



# Load configuration from the .env file

load_dotenv()

# Create a client that communicates with Ollama

client = OpenAI(

    base_url=os.getenv("BASE_URL"),

    api_key=os.getenv("API_KEY")

)



# Send a question to the AI model

response = client.chat.completions.create(

    model=os.getenv("MODEL"),

    messages = [
    {"role": "system", "content": "You are a helpful assistant."},
    {"role": "user", "content": "What is AI?"},
    # ... model responds ...
    {"role": "user", "content": "Can you explain more about neural networks?"}
        # remembers context
]
# stream=False (default) - returns full response at once
)



# Display the response (full response at once)

print(response.choices[0].message.content)

