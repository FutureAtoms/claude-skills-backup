---
name: livekit-realtime-models
description: Integrate OpenAI Realtime API and Gemini Live for native audio AI agents with LiveKit
argument-hint: "<realtime model use case>"
allowed-tools: Read, Write, Bash(pip install, npm install), Glob, Grep, WebSearch
---

# LiveKit Realtime Models

Build native audio AI agents with realtime models: $ARGUMENTS

## Expert Knowledge

You are a LiveKit realtime model specialist with expertise in:
- OpenAI Realtime API integration
- Google Gemini Live integration
- Native audio-to-audio models
- Voice customization
- Multimodal input (audio + vision)

## Realtime vs Pipeline

| Feature | Realtime Model | Voice Pipeline |
|---------|----------------|----------------|
| Architecture | Single model | STT → LLM → TTS |
| Latency | Lower | Higher |
| Customization | Limited | High flexibility |
| Voice options | Model-native | Any TTS provider |
| Cost | Usually higher | Can optimize |

## OpenAI Realtime API

### Installation

```bash
uv add "livekit-agents[openai]~=1.3"
uv add "livekit-plugins-noise-cancellation~=0.2"
```

### Basic Implementation

```python
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.plugins import noise_cancellation
from livekit.plugins.openai import realtime

load_dotenv(dotenv_path=".env.local")

class RealtimeAssistant(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a helpful voice assistant.
            Speak naturally and conversationally.
            Keep responses concise."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="alloy",  # Voice selection
        temperature=0.8,
        modalities=["audio", "text"],
    )

    await session.start(
        agent=RealtimeAssistant(),
        realtime_model=model,
        noise_cancellation=noise_cancellation.BVC(),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

### OpenAI Voice Options

```python
# Available voices
voices = [
    "alloy",     # Neutral, balanced
    "echo",      # Warm, conversational
    "fable",     # British, storytelling
    "onyx",      # Deep, authoritative
    "nova",      # Friendly, upbeat
    "shimmer",   # Clear, professional
]

model = realtime.RealtimeModel(
    voice="nova",
    temperature=0.7,
    modalities=["audio", "text"],
)
```

### OpenAI Realtime Configuration

```python
model = realtime.RealtimeModel(
    model="gpt-4o-realtime-preview",  # Model version
    voice="alloy",
    temperature=0.8,

    # Response format
    modalities=["audio", "text"],  # or just ["audio"]

    # Turn detection
    turn_detection=realtime.ServerVAD(
        threshold=0.5,
        prefix_padding_ms=300,
        silence_duration_ms=500,
    ),

    # Audio settings
    input_audio_format="pcm16",
    output_audio_format="pcm16",
)
```

## Google Gemini Live

### Installation

```bash
uv add "livekit-agents[google]~=1.3"
uv add "livekit-plugins-noise-cancellation~=0.2"
```

### Basic Implementation

```python
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.plugins import noise_cancellation
from livekit.plugins.google import realtime

load_dotenv(dotenv_path=".env.local")

class GeminiAssistant(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a helpful voice assistant
            powered by Gemini. Be natural and conversational."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="Puck",  # Gemini voice
        temperature=0.7,
    )

    await session.start(
        agent=GeminiAssistant(),
        realtime_model=model,
        noise_cancellation=noise_cancellation.BVC(),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

### Gemini Voice Options

```python
# Gemini 2.5 Flash voices
voices = [
    "Aoede",    # Warm, expressive
    "Charon",   # Deep, authoritative
    "Fenrir",   # Friendly, clear
    "Kore",     # Professional, precise
    "Puck",     # Energetic, youthful
]

model = realtime.RealtimeModel(
    voice="Aoede",
    temperature=0.7,
)
```

### Gemini with Video Input

```python
from livekit.agents import RoomOptions

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="Puck",
        temperature=0.7,
    )

    await session.start(
        agent=VisionAssistant(),
        realtime_model=model,
        noise_cancellation=noise_cancellation.BVC(),
        room_options=RoomOptions(
            video_input=True,  # Enable video processing
        ),
    )

class VisionAssistant(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You can see the user's video feed.
            Describe what you see when asked.
            Help with visual tasks and questions."""
        )
```

## Tool Calling with Realtime Models

### OpenAI Realtime Tools

```python
from livekit.agents import function_tool, RunContext

class ToolAssistant(Agent):
    def __init__(self):
        super().__init__(
            instructions="You have access to weather and time tools."
        )

    @function_tool()
    async def get_weather(self, context: RunContext, location: str) -> str:
        """Get current weather for a location."""
        # Call weather API
        return f"The weather in {location} is sunny, 72°F"

    @function_tool()
    async def get_time(self, context: RunContext, timezone: str) -> str:
        """Get current time in a timezone."""
        from datetime import datetime
        import pytz
        tz = pytz.timezone(timezone)
        return datetime.now(tz).strftime("%I:%M %p")

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="alloy",
        temperature=0.7,
    )

    await session.start(
        agent=ToolAssistant(),
        realtime_model=model,
    )
```

### Gemini Function Calling

```python
from livekit.agents import function_tool
from livekit.plugins.google import realtime

class GeminiToolAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="Help users with their questions using available tools."
        )

    @function_tool()
    async def search_knowledge(self, context: RunContext, query: str) -> str:
        """Search the knowledge base for information."""
        # Implement search logic
        return f"Found information about: {query}"

    @function_tool()
    async def book_appointment(
        self,
        context: RunContext,
        date: str,
        time: str,
        service: str
    ) -> str:
        """Book an appointment."""
        return f"Booked {service} for {date} at {time}"
```

## Session Events

```python
@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(voice="alloy")

    @session.on("realtime_model_message")
    def on_message(message):
        print(f"Model message: {message}")

    @session.on("realtime_model_audio")
    def on_audio(audio_data):
        print(f"Audio chunk: {len(audio_data)} bytes")

    @session.on("realtime_model_transcript")
    def on_transcript(text: str, is_final: bool):
        if is_final:
            print(f"Transcript: {text}")

    await session.start(
        agent=RealtimeAssistant(),
        realtime_model=model,
    )
```

## Handling Errors

```python
@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(voice="alloy")

    @session.on("realtime_model_error")
    def on_error(error):
        print(f"Realtime error: {error}")
        # Could fall back to pipeline mode

    try:
        await session.start(
            agent=RealtimeAssistant(),
            realtime_model=model,
        )
    except Exception as e:
        print(f"Failed to start realtime: {e}")
        # Fall back to pipeline
        await session.start(
            agent=RealtimeAssistant(),
            stt="deepgram/nova-3",
            llm="openai/gpt-4o-mini",
            tts="cartesia/sonic",
        )
```

## Switching Between Models

```python
class HybridAssistant(Agent):
    def __init__(self, use_realtime: bool = True):
        self.use_realtime = use_realtime
        super().__init__(
            instructions="Helpful voice assistant."
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    use_realtime = os.environ.get("USE_REALTIME", "true") == "true"

    if use_realtime:
        model = realtime.RealtimeModel(voice="alloy")
        await session.start(
            agent=HybridAssistant(use_realtime=True),
            realtime_model=model,
        )
    else:
        await session.start(
            agent=HybridAssistant(use_realtime=False),
            stt="deepgram/nova-3",
            llm="openai/gpt-4o-mini",
            tts="cartesia/sonic",
        )
```

## Environment Setup

```bash
# .env.local

# LiveKit
LIVEKIT_URL=wss://your-project.livekit.cloud
LIVEKIT_API_KEY=your-api-key
LIVEKIT_API_SECRET=your-api-secret

# OpenAI Realtime
OPENAI_API_KEY=your-openai-key

# Google Gemini
GOOGLE_API_KEY=your-google-key
```

## Complete Example

```python
import logging
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer, function_tool, RunContext
from livekit.plugins import noise_cancellation
from livekit.plugins.openai import realtime

load_dotenv(dotenv_path=".env.local")
logging.basicConfig(level=logging.INFO)

class CustomerServiceAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a customer service representative.
            - Be helpful and professional
            - Ask for order numbers when needed
            - Offer to transfer to a human if you can't help"""
        )

    async def on_enter(self):
        await self.session.generate_reply(
            "Hello! Thank you for calling. How can I assist you today?"
        )

    @function_tool()
    async def lookup_order(self, context: RunContext, order_id: str) -> str:
        """Look up an order by ID."""
        # Simulate order lookup
        return f"Order {order_id}: Shipped on Jan 15, arriving Jan 20"

    @function_tool()
    async def transfer_to_human(self, context: RunContext, reason: str) -> str:
        """Transfer the call to a human agent."""
        return f"Transferring to human agent. Reason: {reason}"

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="nova",
        temperature=0.7,
        modalities=["audio", "text"],
    )

    @session.on("realtime_model_error")
    def on_error(error):
        logging.error(f"Realtime error: {error}")

    await session.start(
        agent=CustomerServiceAgent(),
        realtime_model=model,
        noise_cancellation=noise_cancellation.BVC(),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

## Best Practices

1. **Use noise cancellation**: Improves audio quality for realtime models
2. **Handle errors gracefully**: Fall back to pipeline if needed
3. **Keep instructions concise**: Faster responses
4. **Test voice selection**: Different voices suit different use cases
5. **Monitor latency**: Realtime should be < 500ms

## Deliverables

For: $ARGUMENTS

Provide:
1. Model selection (OpenAI/Gemini)
2. Voice configuration
3. Tool definitions if needed
4. Session setup
5. Error handling
6. Environment configuration
