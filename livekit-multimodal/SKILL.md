---
name: livekit-multimodal
description: Build multimodal AI agents with vision, video processing, and image understanding in LiveKit
argument-hint: "<multimodal requirements>"
allowed-tools: Read, Write, Bash(pip install, npm install), Glob, Grep, WebSearch
---

# LiveKit Multimodal Agents

Vision and video processing for AI agents: $ARGUMENTS

## Expert Knowledge

You are a LiveKit multimodal specialist with expertise in:
- Video frame processing
- Image input handling
- Vision-enabled LLMs
- Live video analysis
- Screen sharing analysis

## Multimodal Capabilities

| Input Type | Processing | Use Case |
|------------|-----------|----------|
| Live video | Frame sampling | Real-time analysis |
| Images | Direct input | Photo analysis |
| Screen share | Frame capture | Support, tutorials |
| Uploaded files | Base64 encoding | Document review |

## Vision Agent (Pipeline Mode)

### Basic Setup

```python
from livekit.agents import Agent, AgentSession, RtcSession, RoomOptions
from livekit.plugins import silero

class VisionAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You can see the user's video feed.
            Describe what you see when asked.
            Help with visual tasks and questions.
            Be specific about objects, text, and context."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=VisionAgent(),
        stt="deepgram/nova-3",
        llm="openai/gpt-4o",  # Vision-capable
        tts="cartesia/sonic",
        vad=silero.VAD.load(),

        # Enable video input
        room_options=RoomOptions(
            video_input=True,
        ),
    )
```

### Frame Sampling Configuration

```python
from livekit.agents import RoomOptions

room_options = RoomOptions(
    video_input=True,

    # Sampling configuration
    video_sample_rate_speaking=1.0,  # 1 FPS while user speaks
    video_sample_rate_idle=0.33,     # 1 frame/3sec when idle

    # Frame encoding
    video_inference_width=1024,      # Max width
    video_inference_height=1024,     # Max height
    video_inference_format="jpeg",   # JPEG encoding
)
```

## Vision Agent (Realtime Model)

Using Gemini Live for native video:

```python
from livekit.plugins.google import realtime
from livekit.agents import Agent, AgentSession, RtcSession, RoomOptions

class GeminiVisionAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You can see through the user's camera.
            Provide real-time visual assistance.
            Describe scenes, read text, identify objects."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="Puck",
        temperature=0.7,
    )

    await session.start(
        agent=GeminiVisionAgent(),
        realtime_model=model,
        room_options=RoomOptions(
            video_input=True,
        ),
    )
```

## Processing Images

### From Chat Context

```python
from livekit.agents import Agent, ImageContent

class ImageAnalysisAgent(Agent):
    async def analyze_image(self, image_url: str) -> str:
        """Analyze an image from URL."""
        # Add image to chat context
        image = ImageContent.from_url(image_url)

        response = await self.session.llm.chat([
            {"role": "user", "content": [
                {"type": "text", "text": "Describe this image in detail"},
                image,
            ]},
        ])

        return response.content
```

### From Base64

```python
import base64

class ImageAgent(Agent):
    async def analyze_base64_image(self, base64_data: str) -> str:
        """Analyze a base64-encoded image."""
        image = ImageContent.from_base64(
            data=base64_data,
            mime_type="image/jpeg"
        )

        response = await self.session.llm.chat([
            {"role": "user", "content": [
                {"type": "text", "text": "What's in this image?"},
                image,
            ]},
        ])

        return response.content
```

### From Video Frame

```python
from livekit.agents import Agent, function_tool, RunContext

class LiveVisionAgent(Agent):
    @function_tool()
    async def describe_current_view(self, context: RunContext) -> str:
        """Capture and describe the current video frame."""
        # Get latest frame
        frame = await context.session.get_video_frame()

        if not frame:
            return "No video feed available"

        # Frame is already included in context for vision models
        response = await context.session.generate_response(
            "Describe what you currently see in detail."
        )

        return response
```

## Screen Share Analysis

```python
from livekit.agents import Agent, RoomOptions

class ScreenAssistant(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You can see the user's screen.
            Help them navigate software, find information,
            and solve problems based on what you see.
            Read any visible text accurately."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=ScreenAssistant(),
        stt="deepgram/nova-3",
        llm="openai/gpt-4o",
        tts="cartesia/sonic",
        vad=silero.VAD.load(),

        room_options=RoomOptions(
            video_input=True,
            # Prefer screen share if available
            prefer_screen_share=True,
        ),
    )
```

## Multi-Track Vision

Process multiple video tracks:

```python
from livekit.agents import Agent, RoomOptions

class MultiViewAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You can see multiple video feeds.
            Compare and analyze different views.
            Identify differences between camera angles."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=MultiViewAgent(),
        llm="openai/gpt-4o",
        room_options=RoomOptions(
            video_input=True,
            multi_track_video=True,  # Process all video tracks
        ),
    )
```

## Image Upload via RPC

Frontend uploads image, agent analyzes:

### Agent Side

```python
from livekit.agents import Agent, function_tool, RunContext
import base64

class ImageUploadAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="Analyze images uploaded by users."
        )

        # Register RPC method for image upload
        self.session.room.local_participant.register_rpc_method(
            "uploadImage",
            self.handle_image_upload
        )

    async def handle_image_upload(self, data):
        """Handle image upload from frontend."""
        payload = json.loads(data.payload)
        image_data = payload["image"]  # Base64
        question = payload.get("question", "What's in this image?")

        # Analyze with vision model
        image = ImageContent.from_base64(image_data, "image/jpeg")

        response = await self.session.llm.chat([
            {"role": "user", "content": [
                {"type": "text", "text": question},
                image,
            ]},
        ])

        return json.dumps({"analysis": response.content})
```

### Frontend Side

```typescript
// React Native / Web
async function uploadImageForAnalysis(imageBase64: string, question: string) {
  const result = await room.localParticipant.performRpc({
    destinationIdentity: 'agent',
    method: 'uploadImage',
    payload: JSON.stringify({
      image: imageBase64,
      question,
    }),
  });

  return JSON.parse(result.payload).analysis;
}
```

## Vision Tools

```python
from livekit.agents import Agent, function_tool, RunContext

class VisionToolAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You have vision tools available.
            Use them to analyze what you see."""
        )

    @function_tool()
    async def read_text(self, context: RunContext) -> str:
        """Read any visible text in the current view."""
        response = await context.session.generate_response(
            "Read and transcribe all visible text exactly as written."
        )
        return response

    @function_tool()
    async def count_objects(
        self,
        context: RunContext,
        object_type: str
    ) -> str:
        """Count specific objects in the current view."""
        response = await context.session.generate_response(
            f"Count how many {object_type} you can see."
        )
        return response

    @function_tool()
    async def identify_colors(self, context: RunContext) -> str:
        """Identify main colors in the current view."""
        response = await context.session.generate_response(
            "What are the main colors visible in this scene?"
        )
        return response

    @function_tool()
    async def check_for_safety(self, context: RunContext) -> str:
        """Check for safety hazards in the current view."""
        response = await context.session.generate_response(
            "Identify any potential safety hazards visible."
        )
        return response
```

## Complete Example

```python
import logging
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.agents import RoomOptions, function_tool, RunContext
from livekit.plugins import silero, noise_cancellation

load_dotenv()
logging.basicConfig(level=logging.INFO)

class VisualAssistant(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a visual AI assistant that can see
            through the user's camera. Help with:
            - Describing scenes and objects
            - Reading text and documents
            - Identifying products and items
            - Providing visual guidance
            Be specific and detailed in your descriptions."""
        )

    async def on_enter(self):
        await self.session.generate_reply(
            "Hi! I can see through your camera. "
            "What would you like me to help you with?"
        )

    @function_tool()
    async def take_snapshot(self, context: RunContext) -> str:
        """Take a snapshot and describe it in detail."""
        response = await context.session.generate_response(
            "Describe everything you see in this moment in detail."
        )
        return f"Snapshot analysis: {response}"

    @function_tool()
    async def read_document(self, context: RunContext) -> str:
        """Read any visible document or text."""
        response = await context.session.generate_response(
            "Read all visible text, preserving formatting."
        )
        return response

    @function_tool()
    async def identify_product(self, context: RunContext) -> str:
        """Identify any product visible in the frame."""
        response = await context.session.generate_response(
            "Identify any products, including brand, model, and features."
        )
        return response

@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=VisualAssistant(),
        stt="deepgram/nova-3",
        llm="openai/gpt-4o",  # Vision-capable
        tts="cartesia/sonic",
        vad=silero.VAD.load(),
        noise_cancellation=noise_cancellation.BVC(),

        room_options=RoomOptions(
            video_input=True,
            video_sample_rate_speaking=1.0,
            video_sample_rate_idle=0.33,
            video_inference_width=1024,
            video_inference_height=1024,
        ),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

## Best Practices

1. **Use vision-capable LLM**: GPT-4o or Gemini required
2. **Optimize frame size**: 1024x1024 is good balance
3. **Sample appropriately**: 1 FPS while speaking
4. **Handle no video**: Check for feed availability
5. **Be specific in prompts**: Guide vision analysis

## Deliverables

For: $ARGUMENTS

Provide:
1. Vision model selection
2. Room options configuration
3. Frame sampling settings
4. Vision tools if needed
5. Image upload handling
6. Complete agent implementation
