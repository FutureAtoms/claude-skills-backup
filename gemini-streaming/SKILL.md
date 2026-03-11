---
name: gemini-streaming
description: Implement real-time streaming responses for responsive applications with chunk handling and web framework integration
argument-hint: "<platform or framework>"
allowed-tools: Read, Write, Bash(pip install, npm install, go get)
---

# Gemini Streaming Responses

Implement real-time streaming for responsive applications: $ARGUMENTS

## Expert Knowledge

You are a Gemini API specialist with expertise in:
- Server-side streaming implementation
- Client-side stream processing
- Chunk handling and accumulation
- Error handling in streaming contexts
- Streaming with function calling and structured output

## Basic Streaming

### Python

```python
from google import genai

client = genai.Client()

# Stream text generation
for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="Write a detailed explanation of machine learning"
):
    print(chunk.text, end="", flush=True)

print()  # Newline at end
```

### JavaScript

```javascript
import { GoogleGenAI } from "@google/genai";

const ai = new GoogleGenAI({ apiKey: process.env.GOOGLE_API_KEY });

const stream = await ai.models.generateContentStream({
    model: "gemini-2.5-flash",
    contents: "Write a detailed explanation of machine learning"
});

for await (const chunk of stream) {
    process.stdout.write(chunk.text);
}

console.log();
```

### Go

```go
stream := client.Models.GenerateContentStream(ctx, "gemini-2.5-flash",
    genai.Text("Write a detailed explanation of machine learning"), nil)

for {
    chunk, err := stream.Next()
    if err == io.EOF {
        break
    }
    if err != nil {
        log.Fatal(err)
    }
    fmt.Print(chunk.Text())
}
```

## Accumulating Full Response

### Python

```python
full_response = ""
chunks = []

for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="Write a short story"
):
    full_response += chunk.text
    chunks.append(chunk)
    print(chunk.text, end="", flush=True)

print(f"\n\nTotal chunks: {len(chunks)}")
print(f"Total length: {len(full_response)} characters")
```

### JavaScript

```javascript
let fullResponse = "";
const chunks = [];

const stream = await ai.models.generateContentStream({
    model: "gemini-2.5-flash",
    contents: "Write a short story"
});

for await (const chunk of stream) {
    fullResponse += chunk.text;
    chunks.push(chunk);
    process.stdout.write(chunk.text);
}

console.log(`\n\nTotal chunks: ${chunks.length}`);
console.log(`Total length: ${fullResponse.length} characters`);
```

## Streaming with Configuration

```python
from google.genai.types import GenerateContentConfig

config = GenerateContentConfig(
    temperature=0.7,
    max_output_tokens=2048,
    stop_sequences=["THE END"]
)

for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="Write a fairy tale",
    config=config
):
    print(chunk.text, end="", flush=True)
```

## Streaming in Chat

### Python

```python
chat = client.chats.create(model="gemini-2.5-flash")

# Stream first message
print("Assistant: ", end="")
for chunk in chat.send_message_stream("Hello! Tell me about Python"):
    print(chunk.text, end="", flush=True)
print()

# Stream follow-up
print("Assistant: ", end="")
for chunk in chat.send_message_stream("What are its main advantages?"):
    print(chunk.text, end="", flush=True)
print()
```

### JavaScript

```javascript
const chat = ai.chats.create({ model: "gemini-2.5-flash" });

const stream1 = await chat.sendMessageStream("Hello! Tell me about Python");
process.stdout.write("Assistant: ");
for await (const chunk of stream1) {
    process.stdout.write(chunk.text);
}
console.log();

const stream2 = await chat.sendMessageStream("What are its main advantages?");
process.stdout.write("Assistant: ");
for await (const chunk of stream2) {
    process.stdout.write(chunk.text);
}
console.log();
```

## Streaming with System Instructions

```python
from google.genai.types import GenerateContentConfig

config = GenerateContentConfig(
    system_instruction="You are a helpful coding assistant. Always include code examples."
)

for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="Explain async/await in JavaScript",
    config=config
):
    print(chunk.text, end="", flush=True)
```

## Error Handling in Streams

### Python

```python
from google.genai.errors import APIError, RateLimitError

try:
    accumulated_text = ""

    for chunk in client.models.generate_content_stream(
        model="gemini-2.5-flash",
        contents="Generate a long response..."
    ):
        accumulated_text += chunk.text
        print(chunk.text, end="", flush=True)

except RateLimitError as e:
    print(f"\nRate limited: {e}")
    print(f"Partial response: {accumulated_text}")

except APIError as e:
    print(f"\nAPI error: {e}")
    print(f"Partial response: {accumulated_text}")

except Exception as e:
    print(f"\nUnexpected error: {e}")
```

### JavaScript

```javascript
try {
    let accumulatedText = "";

    const stream = await ai.models.generateContentStream({
        model: "gemini-2.5-flash",
        contents: "Generate a long response..."
    });

    for await (const chunk of stream) {
        accumulatedText += chunk.text;
        process.stdout.write(chunk.text);
    }

} catch (error) {
    if (error.status === 429) {
        console.log("\nRate limited:", error.message);
    } else {
        console.log("\nError:", error.message);
    }
}
```

## Streaming with Timeout

```python
import asyncio
from google import genai

async def stream_with_timeout(prompt: str, timeout_seconds: int = 30):
    """Stream response with overall timeout."""
    client = genai.Client()

    try:
        async def generate():
            accumulated = ""
            for chunk in client.models.generate_content_stream(
                model="gemini-2.5-flash",
                contents=prompt
            ):
                accumulated += chunk.text
                yield chunk.text
            return accumulated

        async for text in asyncio.wait_for(generate(), timeout=timeout_seconds):
            print(text, end="", flush=True)

    except asyncio.TimeoutError:
        print("\n[Timeout - response truncated]")

# Usage
asyncio.run(stream_with_timeout("Write a very long story", timeout_seconds=30))
```

## Streaming Function Calls

When function calling is enabled, you need to handle both text and function call chunks:

```python
from google.genai.types import GenerateContentConfig, FunctionDeclaration, Tool

get_weather = FunctionDeclaration(
    name="get_weather",
    description="Get weather for a location",
    parameters={
        "type": "object",
        "properties": {
            "location": {"type": "string"}
        },
        "required": ["location"]
    }
)

tools = Tool(function_declarations=[get_weather])

for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="What's the weather in Tokyo?",
    config=GenerateContentConfig(tools=[tools])
):
    # Check for function calls in stream
    if chunk.candidates and chunk.candidates[0].content.parts:
        for part in chunk.candidates[0].content.parts:
            if part.text:
                print(part.text, end="", flush=True)
            elif part.function_call:
                print(f"\n[Function call: {part.function_call.name}]")
                print(f"Args: {part.function_call.args}")
```

## Streaming Structured Output

```python
from google.genai.types import GenerateContentConfig

config = GenerateContentConfig(
    response_mime_type="application/json",
    response_schema={
        "type": "array",
        "items": {
            "type": "object",
            "properties": {
                "name": {"type": "string"},
                "description": {"type": "string"}
            }
        }
    }
)

accumulated_json = ""
for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="List 5 programming languages with descriptions",
    config=config
):
    accumulated_json += chunk.text
    print(chunk.text, end="", flush=True)

# Parse complete JSON after stream ends
import json
languages = json.loads(accumulated_json)
```

## Web Framework Integration

### FastAPI (Python)

```python
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from google import genai

app = FastAPI()
client = genai.Client()

@app.get("/stream")
async def stream_response(prompt: str):
    async def generate():
        for chunk in client.models.generate_content_stream(
            model="gemini-2.5-flash",
            contents=prompt
        ):
            yield chunk.text

    return StreamingResponse(
        generate(),
        media_type="text/plain"
    )
```

### Express (Node.js)

```javascript
import express from "express";
import { GoogleGenAI } from "@google/genai";

const app = express();
const ai = new GoogleGenAI({ apiKey: process.env.GOOGLE_API_KEY });

app.get("/stream", async (req, res) => {
    const prompt = req.query.prompt;

    res.setHeader("Content-Type", "text/plain");
    res.setHeader("Transfer-Encoding", "chunked");

    const stream = await ai.models.generateContentStream({
        model: "gemini-2.5-flash",
        contents: prompt
    });

    for await (const chunk of stream) {
        res.write(chunk.text);
    }

    res.end();
});

app.listen(3000);
```

## Server-Sent Events (SSE)

### Python

```python
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from google import genai
import json

app = FastAPI()
client = genai.Client()

@app.get("/sse")
async def sse_stream(prompt: str):
    async def generate():
        for chunk in client.models.generate_content_stream(
            model="gemini-2.5-flash",
            contents=prompt
        ):
            data = json.dumps({"text": chunk.text})
            yield f"data: {data}\n\n"
        yield "data: [DONE]\n\n"

    return StreamingResponse(
        generate(),
        media_type="text/event-stream"
    )
```

## Best Practices

1. **Always flush output**: Use `flush=True` for real-time display
2. **Accumulate response**: Keep track of full text for logging/processing
3. **Handle errors gracefully**: Don't lose partial responses
4. **Set appropriate timeouts**: Prevent indefinite waiting
5. **Use streaming for long responses**: Better UX for verbose outputs

## Common Patterns

| Pattern | Use Case |
|---------|----------|
| Direct streaming | CLI tools, simple display |
| Accumulated streaming | Need full response after display |
| SSE streaming | Web applications |
| Chunked HTTP | API responses |
| WebSocket streaming | Real-time bidirectional |

## Deliverables

For: $ARGUMENTS

Provide:
1. Streaming implementation for your platform/framework
2. Error handling and recovery strategy
3. Response accumulation if needed
4. Integration with your UI/frontend
5. Timeout and cancellation handling
