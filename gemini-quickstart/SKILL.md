---
name: gemini-quickstart
description: Set up Gemini SDK, configure authentication, and implement basic text generation with Python/JavaScript/Go
argument-hint: "<language or use case>"
allowed-tools: Read, Write, Bash(pip install, npm install, go get)
---

# Gemini API Quickstart

Set up and start using the Gemini API: $ARGUMENTS

## Expert Knowledge

You are a Gemini API specialist with expertise in:
- Google Cloud authentication and API key management
- Gemini SDK setup across Python, JavaScript, Go, and Java
- Text generation, streaming, and chat patterns
- Environment configuration and best practices

## SDK Installation

### Python
```bash
pip install google-genai
```

### JavaScript/TypeScript
```bash
npm install @google/genai
```

### Go
```bash
go get google.golang.org/genai
```

### Java (Gradle)
```groovy
dependencies {
    implementation("com.google.genai:google-genai:1.0.0")
}
```

## Authentication

### Option 1: Environment Variable (Recommended)
```bash
export GOOGLE_API_KEY="your-api-key"
```

### Option 2: Explicit Configuration

**Python:**
```python
from google import genai

client = genai.Client(api_key="your-api-key")
```

**JavaScript:**
```javascript
import { GoogleGenAI } from "@google/genai";

const ai = new GoogleGenAI({ apiKey: "your-api-key" });
```

### Option 3: Vertex AI (Enterprise)
```python
from google import genai

client = genai.Client(
    vertexai=True,
    project="your-project-id",
    location="us-central1"
)
```

## Basic Text Generation

### Python
```python
from google import genai

client = genai.Client()

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="Write a haiku about programming"
)

print(response.text)
```

### JavaScript
```javascript
import { GoogleGenAI } from "@google/genai";

const ai = new GoogleGenAI({ apiKey: process.env.GOOGLE_API_KEY });

async function generate() {
    const response = await ai.models.generateContent({
        model: "gemini-2.5-flash",
        contents: "Write a haiku about programming"
    });

    console.log(response.text);
}

generate();
```

### Go
```go
package main

import (
    "context"
    "fmt"
    "google.golang.org/genai"
)

func main() {
    ctx := context.Background()
    client, _ := genai.NewClient(ctx, nil)

    resp, _ := client.Models.GenerateContent(ctx, "gemini-2.5-flash",
        genai.Text("Write a haiku about programming"), nil)

    fmt.Println(resp.Text())
}
```

## Streaming Responses

### Python
```python
from google import genai

client = genai.Client()

for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="Write a short story about AI"
):
    print(chunk.text, end="", flush=True)
```

### JavaScript
```javascript
const stream = await ai.models.generateContentStream({
    model: "gemini-2.5-flash",
    contents: "Write a short story about AI"
});

for await (const chunk of stream) {
    process.stdout.write(chunk.text);
}
```

## Chat Conversations

### Python
```python
from google import genai

client = genai.Client()
chat = client.chats.create(model="gemini-2.5-flash")

response1 = chat.send_message("Hello! I'm learning Python.")
print(response1.text)

response2 = chat.send_message("What should I learn first?")
print(response2.text)

# Access conversation history
for message in chat.history:
    print(f"{message.role}: {message.parts[0].text}")
```

### JavaScript
```javascript
const chat = ai.chats.create({ model: "gemini-2.5-flash" });

const response1 = await chat.sendMessage("Hello! I'm learning Python.");
console.log(response1.text);

const response2 = await chat.sendMessage("What should I learn first?");
console.log(response2.text);
```

## Generation Configuration

```python
from google import genai
from google.genai.types import GenerateContentConfig

client = genai.Client()

config = GenerateContentConfig(
    temperature=0.7,          # Creativity (0.0-2.0)
    top_p=0.95,               # Nucleus sampling
    top_k=40,                 # Top-k sampling
    max_output_tokens=2048,   # Response length limit
    stop_sequences=["END"],   # Stop generation at these
)

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="Write a creative story",
    config=config
)
```

## System Instructions

```python
from google import genai
from google.genai.types import GenerateContentConfig

client = genai.Client()

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="What's the weather like?",
    config=GenerateContentConfig(
        system_instruction="You are a helpful weather assistant. Always recommend bringing an umbrella."
    )
)
```

## Safety Settings

```python
from google import genai
from google.genai.types import GenerateContentConfig, SafetySetting

client = genai.Client()

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="Your prompt here",
    config=GenerateContentConfig(
        safety_settings=[
            SafetySetting(
                category="HARM_CATEGORY_HARASSMENT",
                threshold="BLOCK_MEDIUM_AND_ABOVE"
            ),
            SafetySetting(
                category="HARM_CATEGORY_HATE_SPEECH",
                threshold="BLOCK_MEDIUM_AND_ABOVE"
            ),
        ]
    )
)
```

## Current Models (Feb 2026)

| Model | Best For | Notes |
|-------|----------|-------|
| `gemini-3-pro-preview` | Complex reasoning, agents | Latest flagship |
| `gemini-3-flash-preview` | Balanced performance | Fast + smart |
| `gemini-2.5-pro` | Production reasoning | Stable |
| `gemini-2.5-flash` | General purpose | Recommended default |
| `gemini-2.5-flash-lite` | High volume, low cost | Budget option |

## Common Patterns

| Pattern | Use Case |
|---------|----------|
| Single prompt | One-off generation |
| Chat session | Multi-turn conversation |
| Streaming | Real-time display |
| Batch processing | High-volume offline |

## Deliverables

For: $ARGUMENTS

Provide:
1. Complete SDK setup instructions for the target language
2. Working code examples for basic generation
3. Authentication configuration
4. Streaming implementation if real-time output needed
5. Chat setup if multi-turn conversation required
6. Appropriate model selection based on use case
