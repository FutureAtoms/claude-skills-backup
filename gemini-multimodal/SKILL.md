---
name: gemini-multimodal
description: Process images, video, audio, and PDFs with Gemini - file upload, analysis, object detection, and transcription
argument-hint: "<media type or processing task>"
allowed-tools: Read, Write, Bash(pip install, npm install, go get)
---

# Gemini Multimodal Processing

Process images, video, audio, and PDFs with Gemini: $ARGUMENTS

## Expert Knowledge

You are a Gemini API specialist with expertise in:
- Image analysis, object detection, and segmentation
- Video understanding and temporal analysis
- Audio transcription and analysis
- PDF document processing
- Token calculation for multimodal inputs
- File API for large media files

## Image Input

### Inline Image (Base64)

```python
from google import genai
from google.genai.types import Part
import base64

client = genai.Client()

# From file
with open("image.jpg", "rb") as f:
    image_data = base64.standard_b64encode(f.read()).decode("utf-8")

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(text="What's in this image?"),
        Part(inline_data={"mime_type": "image/jpeg", "data": image_data})
    ]
)

print(response.text)
```

### From URL

```python
from google.genai.types import Part

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(text="Describe this image"),
        Part(file_data={
            "uri": "https://example.com/image.jpg",
            "mime_type": "image/jpeg"
        })
    ]
)
```

### Using File API (Recommended for large files)

```python
# Upload file
uploaded_file = client.files.upload(file="large_image.jpg")

# Wait for processing
import time
while uploaded_file.state == "PROCESSING":
    time.sleep(1)
    uploaded_file = client.files.get(name=uploaded_file.name)

# Use in request
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(text="Analyze this image in detail"),
        Part(file_data={"uri": uploaded_file.uri, "mime_type": uploaded_file.mime_type})
    ]
)
```

### JavaScript Image Input

```javascript
import { GoogleGenAI } from "@google/genai";
import * as fs from "fs";

const ai = new GoogleGenAI({ apiKey: process.env.GOOGLE_API_KEY });

// From base64
const imageData = fs.readFileSync("image.jpg").toString("base64");

const response = await ai.models.generateContent({
    model: "gemini-2.5-flash",
    contents: [
        { text: "What's in this image?" },
        { inlineData: { mimeType: "image/jpeg", data: imageData } }
    ]
});

console.log(response.text);
```

## Object Detection & Bounding Boxes

```python
from google.genai.types import GenerateContentConfig

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(text="Detect all objects in this image. Return bounding boxes in format [ymin, xmin, ymax, xmax] normalized to 0-1000."),
        Part(inline_data={"mime_type": "image/jpeg", "data": image_data})
    ],
    config=GenerateContentConfig(
        response_mime_type="application/json",
        response_schema={
            "type": "array",
            "items": {
                "type": "object",
                "properties": {
                    "object": {"type": "string"},
                    "box": {
                        "type": "array",
                        "items": {"type": "integer"},
                        "minItems": 4,
                        "maxItems": 4
                    }
                },
                "required": ["object", "box"]
            }
        }
    )
)

import json
objects = json.loads(response.text)
for obj in objects:
    print(f"{obj['object']}: {obj['box']}")
```

## Image Segmentation (Gemini 3)

```python
# Request segmentation masks
response = client.models.generate_content(
    model="gemini-3-flash-preview",
    contents=[
        Part(text="Segment all people in this image. Return masks as base64 PNG."),
        Part(inline_data={"mime_type": "image/jpeg", "data": image_data})
    ]
)

# Response includes segmentation masks
```

## Video Processing

### Upload and Analyze

```python
# Upload video
video_file = client.files.upload(file="video.mp4")

# Wait for processing
import time
while video_file.state == "PROCESSING":
    time.sleep(5)
    video_file = client.files.get(name=video_file.name)

if video_file.state == "FAILED":
    raise Exception("Video processing failed")

# Analyze
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(file_data={"uri": video_file.uri, "mime_type": video_file.mime_type}),
        Part(text="Summarize what happens in this video")
    ]
)

print(response.text)
```

### Video with Timestamps

```python
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(file_data={"uri": video_file.uri, "mime_type": "video/mp4"}),
        Part(text="List all key events with timestamps in MM:SS format")
    ]
)

# Response will include timestamps like "0:15 - Person enters room"
```

### Temporal Analysis

```python
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(file_data={"uri": video_file.uri, "mime_type": "video/mp4"}),
        Part(text="What changes between the beginning and end of the video?")
    ]
)
```

## Audio Input

### Transcription

```python
# Upload audio
audio_file = client.files.upload(file="audio.mp3")

# Wait for processing
while audio_file.state == "PROCESSING":
    time.sleep(2)
    audio_file = client.files.get(name=audio_file.name)

# Transcribe
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(file_data={"uri": audio_file.uri, "mime_type": audio_file.mime_type}),
        Part(text="Transcribe this audio")
    ]
)

print(response.text)
```

### Audio Analysis

```python
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(file_data={"uri": audio_file.uri, "mime_type": "audio/mp3"}),
        Part(text="Describe the mood and key topics discussed in this audio")
    ]
)
```

### Inline Audio

```python
with open("short_audio.wav", "rb") as f:
    audio_data = base64.standard_b64encode(f.read()).decode("utf-8")

response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(inline_data={"mime_type": "audio/wav", "data": audio_data}),
        Part(text="What is being said?")
    ]
)
```

## PDF Processing

### Upload and Analyze

```python
# Upload PDF
pdf_file = client.files.upload(file="document.pdf")

# Wait for processing
while pdf_file.state == "PROCESSING":
    time.sleep(2)
    pdf_file = client.files.get(name=pdf_file.name)

# Analyze
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(file_data={"uri": pdf_file.uri, "mime_type": "application/pdf"}),
        Part(text="Summarize the key points in this document")
    ]
)
```

### Extract Structured Data from PDF

```python
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(file_data={"uri": pdf_file.uri, "mime_type": "application/pdf"}),
        Part(text="Extract all tables from this PDF as JSON")
    ],
    config=GenerateContentConfig(
        response_mime_type="application/json"
    )
)
```

## Supported Formats

### Images
| Format | MIME Type | Max Size |
|--------|-----------|----------|
| JPEG | image/jpeg | 20MB |
| PNG | image/png | 20MB |
| WebP | image/webp | 20MB |
| GIF | image/gif | 20MB |
| HEIC | image/heic | 20MB |

### Video
| Format | MIME Type | Max Duration |
|--------|-----------|--------------|
| MP4 | video/mp4 | 1 hour |
| MOV | video/quicktime | 1 hour |
| AVI | video/x-msvideo | 1 hour |
| WebM | video/webm | 1 hour |
| MKV | video/x-matroska | 1 hour |

### Audio
| Format | MIME Type | Max Duration |
|--------|-----------|--------------|
| MP3 | audio/mp3 | 9.5 hours |
| WAV | audio/wav | 9.5 hours |
| FLAC | audio/flac | 9.5 hours |
| OGG | audio/ogg | 9.5 hours |
| AAC | audio/aac | 9.5 hours |

### Documents
| Format | MIME Type | Max Pages |
|--------|-----------|-----------|
| PDF | application/pdf | 3600 pages |

## Token Calculation

| Media Type | Token Cost |
|------------|------------|
| Image | ~258 tokens per image |
| Video | ~258 tokens per second |
| Audio | ~25 tokens per second |
| PDF | ~258 tokens per page |

### Estimate Tokens

```python
def estimate_multimodal_tokens(images=0, video_seconds=0, audio_seconds=0, pdf_pages=0):
    return (
        images * 258 +
        video_seconds * 258 +
        audio_seconds * 25 +
        pdf_pages * 258
    )

# Example: 5 images + 30 sec video + 60 sec audio
tokens = estimate_multimodal_tokens(images=5, video_seconds=30, audio_seconds=60)
print(f"Estimated tokens: {tokens}")  # ~10,530 tokens
```

## Multiple Media Items

```python
# Combine multiple images
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(text="Compare these two images:"),
        Part(inline_data={"mime_type": "image/jpeg", "data": image1_data}),
        Part(inline_data={"mime_type": "image/jpeg", "data": image2_data}),
        Part(text="What are the main differences?")
    ]
)

# Image + Audio
response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents=[
        Part(text="Does the audio match what's shown in the image?"),
        Part(inline_data={"mime_type": "image/jpeg", "data": image_data}),
        Part(file_data={"uri": audio_file.uri, "mime_type": "audio/mp3"})
    ]
)
```

## File Management

```python
# List uploaded files
files = client.files.list()
for file in files:
    print(f"{file.name}: {file.state}")

# Delete file
client.files.delete(name=uploaded_file.name)
```

## Best Practices

1. **Use File API for large files**: Files > 5MB should use the File API
2. **Check processing state**: Wait for ACTIVE state before using
3. **Clean up files**: Delete files when no longer needed
4. **Batch similar media**: Group related images/videos in one request
5. **Consider tokens**: Multimodal input can be token-intensive

## Common Patterns

| Pattern | Use Case |
|---------|----------|
| Image Q&A | Product analysis, scene understanding |
| Video summarization | Meeting notes, content review |
| Audio transcription | Interviews, podcasts |
| PDF extraction | Document processing, data extraction |
| Multi-image comparison | Before/after, product comparison |
| Video + Audio sync | Accessibility, content verification |

## Deliverables

For: $ARGUMENTS

Provide:
1. Appropriate media input method (inline vs File API)
2. Processing and state management code
3. Response parsing for your specific task
4. Token estimation for your media
5. File cleanup procedures
