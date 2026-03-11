---
name: gemini-structured-output
description: Generate structured JSON responses with schemas, Pydantic models, and Zod validation
argument-hint: "<data structure or schema>"
allowed-tools: Read, Write, Bash(pip install, npm install, go get)
---

# Gemini Structured Output

Generate structured JSON responses with schemas: $ARGUMENTS

## Expert Knowledge

You are a Gemini API specialist with expertise in:
- JSON schema definition and validation
- Pydantic model integration (Python)
- Zod schema integration (JavaScript/TypeScript)
- Streaming structured output
- Enum constraints and nested objects

## Basic JSON Mode

### Python
```python
from google import genai
from google.genai.types import GenerateContentConfig

client = genai.Client()

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="List 3 famous scientists with their birth year and field",
    config=GenerateContentConfig(
        response_mime_type="application/json"
    )
)

import json
data = json.loads(response.text)
print(data)
```

### JavaScript
```javascript
const response = await ai.models.generateContent({
    model: "gemini-2.5-flash",
    contents: "List 3 famous scientists with their birth year and field",
    generationConfig: {
        responseMimeType: "application/json"
    }
});

const data = JSON.parse(response.text);
console.log(data);
```

## JSON Schema Definition

### Python with Schema

```python
from google.genai.types import GenerateContentConfig, Schema

# Define schema
scientist_schema = Schema(
    type="array",
    items=Schema(
        type="object",
        properties={
            "name": Schema(type="string", description="Full name"),
            "birth_year": Schema(type="integer", description="Year of birth"),
            "field": Schema(
                type="string",
                enum=["physics", "chemistry", "biology", "mathematics", "astronomy"]
            ),
            "notable_work": Schema(type="string", description="Most famous contribution")
        },
        required=["name", "birth_year", "field"]
    )
)

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="List 3 famous scientists",
    config=GenerateContentConfig(
        response_mime_type="application/json",
        response_schema=scientist_schema
    )
)

data = json.loads(response.text)
for scientist in data:
    print(f"{scientist['name']} ({scientist['birth_year']}): {scientist['field']}")
```

### JavaScript with Schema

```javascript
const scientistSchema = {
    type: "array",
    items: {
        type: "object",
        properties: {
            name: { type: "string", description: "Full name" },
            birthYear: { type: "integer", description: "Year of birth" },
            field: {
                type: "string",
                enum: ["physics", "chemistry", "biology", "mathematics", "astronomy"]
            },
            notableWork: { type: "string", description: "Most famous contribution" }
        },
        required: ["name", "birthYear", "field"]
    }
};

const response = await ai.models.generateContent({
    model: "gemini-2.5-flash",
    contents: "List 3 famous scientists",
    generationConfig: {
        responseMimeType: "application/json",
        responseSchema: scientistSchema
    }
});
```

## Pydantic Integration (Python)

```python
from google import genai
from google.genai.types import GenerateContentConfig
from pydantic import BaseModel, Field
from typing import List, Optional
from enum import Enum

class ScientificField(str, Enum):
    PHYSICS = "physics"
    CHEMISTRY = "chemistry"
    BIOLOGY = "biology"
    MATHEMATICS = "mathematics"
    ASTRONOMY = "astronomy"

class Scientist(BaseModel):
    name: str = Field(description="Full name of the scientist")
    birth_year: int = Field(description="Year of birth")
    death_year: Optional[int] = Field(None, description="Year of death, if applicable")
    field: ScientificField = Field(description="Primary field of study")
    notable_work: str = Field(description="Most famous contribution")
    awards: List[str] = Field(default_factory=list, description="List of awards")

class ScientistList(BaseModel):
    scientists: List[Scientist]
    total_count: int

client = genai.Client()

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="List 5 Nobel Prize winning physicists",
    config=GenerateContentConfig(
        response_mime_type="application/json",
        response_schema=ScientistList  # Pass Pydantic model directly
    )
)

# Parse response into Pydantic model
result = ScientistList.model_validate_json(response.text)
for scientist in result.scientists:
    print(f"{scientist.name}: {scientist.notable_work}")
    print(f"  Awards: {', '.join(scientist.awards)}")
```

## Zod Integration (TypeScript)

```typescript
import { GoogleGenAI } from "@google/genai";
import { z } from "zod";
import { zodToJsonSchema } from "zod-to-json-schema";

const ScientistSchema = z.object({
    name: z.string().describe("Full name of the scientist"),
    birthYear: z.number().int().describe("Year of birth"),
    deathYear: z.number().int().optional().describe("Year of death"),
    field: z.enum(["physics", "chemistry", "biology", "mathematics", "astronomy"]),
    notableWork: z.string().describe("Most famous contribution"),
    awards: z.array(z.string()).default([])
});

const ScientistListSchema = z.object({
    scientists: z.array(ScientistSchema),
    totalCount: z.number().int()
});

type ScientistList = z.infer<typeof ScientistListSchema>;

const ai = new GoogleGenAI({ apiKey: process.env.GOOGLE_API_KEY });

const response = await ai.models.generateContent({
    model: "gemini-2.5-flash",
    contents: "List 5 Nobel Prize winning physicists",
    generationConfig: {
        responseMimeType: "application/json",
        responseSchema: zodToJsonSchema(ScientistListSchema)
    }
});

const result: ScientistList = ScientistListSchema.parse(JSON.parse(response.text));
```

## Complex Nested Schemas

```python
from pydantic import BaseModel, Field
from typing import List, Optional, Dict
from datetime import date

class Address(BaseModel):
    street: str
    city: str
    country: str
    postal_code: Optional[str] = None

class ContactInfo(BaseModel):
    email: Optional[str] = None
    phone: Optional[str] = None
    address: Optional[Address] = None

class Education(BaseModel):
    institution: str
    degree: str
    field: str
    year: int

class Person(BaseModel):
    id: str = Field(description="Unique identifier")
    name: str
    birth_date: str = Field(description="ISO format date")
    contact: ContactInfo
    education: List[Education]
    skills: Dict[str, int] = Field(description="Skill name to proficiency 1-10")
    active: bool = True

class PeopleResponse(BaseModel):
    people: List[Person]
    page: int
    total_pages: int

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="Generate 3 fictional employee profiles",
    config=GenerateContentConfig(
        response_mime_type="application/json",
        response_schema=PeopleResponse
    )
)
```

## Streaming Structured Output

```python
# Stream JSON array elements
config = GenerateContentConfig(
    response_mime_type="application/json",
    response_schema={
        "type": "array",
        "items": {
            "type": "object",
            "properties": {
                "title": {"type": "string"},
                "summary": {"type": "string"}
            }
        }
    }
)

full_response = ""
for chunk in client.models.generate_content_stream(
    model="gemini-2.5-flash",
    contents="List 10 book recommendations with summaries",
    config=config
):
    full_response += chunk.text
    print(chunk.text, end="", flush=True)

# Parse complete JSON
books = json.loads(full_response)
```

## Enum Constraints

```python
from enum import Enum

class Priority(str, Enum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    CRITICAL = "critical"

class Status(str, Enum):
    TODO = "todo"
    IN_PROGRESS = "in_progress"
    DONE = "done"
    BLOCKED = "blocked"

class Task(BaseModel):
    title: str
    description: str
    priority: Priority
    status: Status
    estimated_hours: float = Field(ge=0, le=100)

# Gemini will only output valid enum values
```

## Schema with Validation Rules

```python
from pydantic import BaseModel, Field, validator
from typing import List

class Product(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    price: float = Field(gt=0, description="Price in USD")
    quantity: int = Field(ge=0, le=10000)
    categories: List[str] = Field(min_items=1, max_items=5)
    rating: float = Field(ge=0, le=5)

    @validator('categories')
    def lowercase_categories(cls, v):
        return [c.lower() for c in v]

# Note: While Pydantic validation runs post-response,
# including constraints in Field() helps Gemini generate valid data
```

## Extract from Unstructured Text

```python
class ExtractedInfo(BaseModel):
    company_name: Optional[str] = None
    revenue: Optional[float] = Field(None, description="Annual revenue in millions USD")
    employees: Optional[int] = None
    founded_year: Optional[int] = None
    headquarters: Optional[str] = None
    products: List[str] = Field(default_factory=list)

unstructured_text = """
Apple Inc. was founded in 1976 and is headquartered in Cupertino, California.
The company reported revenue of $394 billion in 2023 and employs approximately
164,000 people worldwide. Their main products include iPhone, iPad, Mac, and
Apple Watch.
"""

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=f"Extract company information from this text:\n\n{unstructured_text}",
    config=GenerateContentConfig(
        response_mime_type="application/json",
        response_schema=ExtractedInfo
    )
)

info = ExtractedInfo.model_validate_json(response.text)
print(f"{info.company_name}: ${info.revenue}B revenue, {info.employees} employees")
```

## Common Schema Patterns

### Classification

```python
class Classification(BaseModel):
    category: str = Field(description="Primary category")
    confidence: float = Field(ge=0, le=1)
    subcategories: List[str] = Field(default_factory=list)
```

### Sentiment Analysis

```python
class Sentiment(BaseModel):
    overall: str = Field(description="positive, negative, or neutral")
    score: float = Field(ge=-1, le=1)
    aspects: Dict[str, str] = Field(description="Aspect to sentiment mapping")
```

### Entity Extraction

```python
class Entity(BaseModel):
    text: str
    type: str = Field(description="PERSON, ORG, LOCATION, DATE, etc.")
    start_index: int
    end_index: int

class Entities(BaseModel):
    entities: List[Entity]
```

### Q&A Response

```python
class QAResponse(BaseModel):
    answer: str
    confidence: float = Field(ge=0, le=1)
    sources: List[str] = Field(default_factory=list)
    follow_up_questions: List[str] = Field(default_factory=list)
```

## Best Practices

1. **Include descriptions**: Help model understand each field
2. **Use enums for categories**: Constrain to valid values
3. **Make optional fields explicit**: Use `Optional` or `None` defaults
4. **Validate post-response**: Use Pydantic/Zod validation
5. **Keep schemas focused**: Don't over-complicate

## Deliverables

For: $ARGUMENTS

Provide:
1. Schema definition matching your data structure
2. Pydantic/Zod model if using Python/TypeScript
3. Generation configuration with schema
4. Response parsing and validation code
5. Error handling for invalid responses
