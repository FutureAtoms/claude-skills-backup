---
name: gemini-thinking
description: Enable and configure reasoning mode for complex tasks with thinking levels and token budgets
argument-hint: "<reasoning task or complexity level>"
allowed-tools: Read, Write, Bash(pip install, npm install, go get)
---

# Gemini Thinking Mode

Enable and configure reasoning mode for complex tasks: $ARGUMENTS

## Expert Knowledge

You are a Gemini API specialist with expertise in:
- Thinking mode configuration (levels vs budgets)
- Token management for reasoning
- Thought summary extraction
- Use case optimization for thinking mode

## Thinking Mode Overview

Thinking mode enables Gemini to "think through" complex problems before responding, improving accuracy on reasoning-intensive tasks.

| Model Family | Configuration | Values |
|--------------|---------------|--------|
| Gemini 3 | `thinkingLevel` | minimal, low, medium, high |
| Gemini 2.5 | `thinkingBudget` | 0 - 32768 tokens |

## Gemini 3: Thinking Levels

### Python

```python
from google import genai
from google.genai.types import GenerateContentConfig, ThinkingConfig

client = genai.Client()

# Enable thinking with level
response = client.models.generate_content(
    model="gemini-3-flash-preview",
    contents="Solve this logic puzzle: Three friends have different colored houses...",
    config=GenerateContentConfig(
        thinking_config=ThinkingConfig(
            thinking_level="high"  # minimal, low, medium, high
        )
    )
)

print(response.text)
```

### JavaScript

```javascript
const response = await ai.models.generateContent({
    model: "gemini-3-flash-preview",
    contents: "Solve this logic puzzle...",
    generationConfig: {
        thinkingConfig: {
            thinkingLevel: "high"
        }
    }
});
```

### Thinking Level Guidelines

| Level | Use Case | Token Impact |
|-------|----------|--------------|
| `minimal` | Simple reasoning, quick responses | Low |
| `low` | Basic problem-solving | Medium-Low |
| `medium` | Multi-step reasoning | Medium |
| `high` | Complex logic, math, puzzles | High |

## Gemini 2.5: Thinking Budget

### Python

```python
from google import genai
from google.genai.types import GenerateContentConfig, ThinkingConfig

client = genai.Client()

# Set specific token budget for thinking
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="Prove that the square root of 2 is irrational",
    config=GenerateContentConfig(
        thinking_config=ThinkingConfig(
            thinking_budget=8192  # 0 to 32768 tokens
        )
    )
)

print(response.text)
```

### JavaScript

```javascript
const response = await ai.models.generateContent({
    model: "gemini-2.5-flash",
    contents: "Prove that the square root of 2 is irrational",
    generationConfig: {
        thinkingConfig: {
            thinkingBudget: 8192
        }
    }
});
```

### Budget Guidelines

| Budget | Use Case |
|--------|----------|
| 0 | Disable thinking (fast, simple responses) |
| 1024 | Light reasoning |
| 4096 | Moderate complexity |
| 8192 | Complex problems |
| 16384 | Very complex reasoning |
| 32768 | Maximum reasoning depth |

## Accessing Thought Summaries

Gemini can provide summaries of its reasoning process:

### Python

```python
from google.genai.types import GenerateContentConfig, ThinkingConfig

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="What is the optimal strategy for the Monty Hall problem?",
    config=GenerateContentConfig(
        thinking_config=ThinkingConfig(
            thinking_budget=4096,
            include_thoughts=True  # Request thought summary
        )
    )
)

# Access the response
print("Answer:", response.text)

# Access thought summary if available
if response.candidates[0].thinking_metadata:
    thought_summary = response.candidates[0].thinking_metadata.thought_summary
    print("\nReasoning process:", thought_summary)
```

### JavaScript

```javascript
const response = await ai.models.generateContent({
    model: "gemini-2.5-flash",
    contents: "Explain the Monty Hall problem",
    generationConfig: {
        thinkingConfig: {
            thinkingBudget: 4096,
            includeThoughts: true
        }
    }
});

console.log("Answer:", response.text);

if (response.candidates[0].thinkingMetadata?.thoughtSummary) {
    console.log("Reasoning:", response.candidates[0].thinkingMetadata.thoughtSummary);
}
```

## Token Counting with Thinking

```python
# Count tokens including thinking
token_count = client.models.count_tokens(
    model="gemini-2.5-flash",
    contents="Complex math problem here...",
    config=GenerateContentConfig(
        thinking_config=ThinkingConfig(thinking_budget=8192)
    )
)

print(f"Input tokens: {token_count.total_tokens}")

# After response, check actual thinking tokens used
response = client.models.generate_content(...)
usage = response.usage_metadata
print(f"Thinking tokens used: {usage.thinking_tokens}")
print(f"Output tokens: {usage.candidates_token_count}")
print(f"Total tokens: {usage.total_token_count}")
```

## Thinking with Streaming

```python
config = GenerateContentConfig(
    thinking_config=ThinkingConfig(
        thinking_budget=4096,
        include_thoughts=True
    )
)

thinking_complete = False
for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="Solve this step by step...",
    config=config
):
    # Thinking happens before visible output starts
    if chunk.candidates[0].thinking_metadata and not thinking_complete:
        print("[Thinking...]")
        thinking_complete = True

    if chunk.text:
        print(chunk.text, end="", flush=True)
```

## Thinking with Function Calling

```python
from google.genai.types import FunctionDeclaration, Tool

calculate = FunctionDeclaration(
    name="calculate",
    description="Perform mathematical calculations",
    parameters={
        "type": "object",
        "properties": {
            "expression": {"type": "string"}
        },
        "required": ["expression"]
    }
)

# Thinking helps with deciding which functions to call
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="Calculate compound interest on $1000 at 5% for 10 years, compounded monthly",
    config=GenerateContentConfig(
        tools=[Tool(function_declarations=[calculate])],
        thinking_config=ThinkingConfig(thinking_budget=2048)
    )
)
```

## Use Case Recommendations

### Enable Thinking For:

| Task Type | Recommended Level/Budget |
|-----------|-------------------------|
| Math proofs | high / 16384+ |
| Logic puzzles | high / 8192+ |
| Code debugging | medium / 4096 |
| Multi-step analysis | medium / 4096 |
| Strategic planning | high / 8192 |
| Scientific reasoning | high / 8192 |

### Disable Thinking For:

| Task Type | Reason |
|-----------|--------|
| Simple Q&A | Unnecessary overhead |
| Text generation | Creative tasks don't need reasoning |
| Classification | Direct pattern matching |
| Translation | Linguistic, not logical |
| Summarization | Extraction, not reasoning |

## Dynamic Thinking Budget

```python
def select_thinking_budget(task_type: str, complexity: str = "medium") -> int:
    """Select appropriate thinking budget based on task."""

    base_budgets = {
        "math": 8192,
        "logic": 8192,
        "code": 4096,
        "analysis": 4096,
        "planning": 4096,
        "simple": 0,
        "creative": 0
    }

    multipliers = {
        "low": 0.5,
        "medium": 1.0,
        "high": 2.0
    }

    base = base_budgets.get(task_type, 2048)
    multiplier = multipliers.get(complexity, 1.0)

    return min(int(base * multiplier), 32768)

# Usage
budget = select_thinking_budget("math", "high")  # 16384
```

## Cost Considerations

| Aspect | Impact |
|--------|--------|
| Thinking tokens | Billed as output tokens |
| Higher budgets | More tokens consumed |
| Unused budget | Not charged |
| Thought summaries | Additional output tokens |

### Cost Optimization

```python
# Start with lower budget, increase if needed
def iterative_reasoning(prompt: str, max_attempts: int = 3):
    budgets = [2048, 8192, 32768]

    for budget in budgets[:max_attempts]:
        response = client.models.generate_content(
            model="gemini-2.5-flash",
            contents=prompt,
            config=GenerateContentConfig(
                thinking_config=ThinkingConfig(thinking_budget=budget)
            )
        )

        # Check if response is satisfactory
        if is_valid_response(response):
            return response

    return response  # Return last attempt
```

## Common Patterns

| Pattern | Configuration |
|---------|---------------|
| Quick reasoning | `thinkingLevel: "low"` or `thinkingBudget: 1024` |
| Balanced | `thinkingLevel: "medium"` or `thinkingBudget: 4096` |
| Deep analysis | `thinkingLevel: "high"` or `thinkingBudget: 16384` |
| Maximum depth | `thinkingBudget: 32768` |
| Disabled | `thinkingBudget: 0` |

## Deliverables

For: $ARGUMENTS

Provide:
1. Appropriate thinking configuration for your task
2. Token budget or level selection rationale
3. Code to access thought summaries if needed
4. Cost optimization strategy
5. Fallback handling for complex reasoning
