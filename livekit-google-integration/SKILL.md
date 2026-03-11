---
name: livekit-google-integration
description: Integrate Google AI services with LiveKit including Gemini LLM, Gemini Live, Cloud STT, and TTS
argument-hint: "<Google AI requirements>"
allowed-tools: Read, Write, Bash(pip install, npm install), Glob, Grep, WebSearch
---

# LiveKit Google Integration

Google AI services for voice agents: $ARGUMENTS

## Expert Knowledge

You are a LiveKit Google integration specialist with expertise in:
- Gemini LLM integration
- Gemini Live (realtime audio)
- Google Cloud Speech-to-Text
- Google Cloud Text-to-Speech
- Authentication and configuration

## Google AI Services

| Service | Use Case | Type |
|---------|----------|------|
| Gemini LLM | Chat, reasoning | Pipeline LLM |
| Gemini Live | Voice-to-voice | Realtime model |
| Cloud STT (Chirp) | Transcription | STT plugin |
| Cloud TTS | Speech synthesis | TTS plugin |

## Installation

```bash
# Core agents with Google support
uv add "livekit-agents[google]~=1.3"
uv add "livekit-plugins-noise-cancellation~=0.2"
```

## Authentication

### API Key (Recommended for Gemini)

```bash
# .env.local
GOOGLE_API_KEY=your-gemini-api-key
```

### Service Account (For Cloud Services)

```bash
# .env.local
GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json
```

## Gemini LLM (Pipeline Mode)

### Basic Setup

```python
from livekit.agents import Agent, AgentSession, RtcSession
from livekit.plugins import silero

class GeminiAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a helpful voice assistant
            powered by Google Gemini. Be conversational and helpful."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=GeminiAgent(),
        stt="deepgram/nova-3",
        llm="google/gemini-2.5-flash",  # Gemini LLM
        tts="cartesia/sonic",
        vad=silero.VAD.load(),
    )
```

### Gemini Models

```python
# Available Gemini models
llm_models = [
    "google/gemini-2.5-flash",      # Fast, balanced
    "google/gemini-2.5-pro",        # Most capable
    "google/gemini-2.0-flash",      # Previous gen
]

# With temperature
from livekit.plugins.google import LLM as GeminiLLM

llm = GeminiLLM(
    model="gemini-2.5-flash",
    temperature=0.7,
    max_output_tokens=1024,
)
```

## Gemini Live (Realtime)

### Basic Setup

```python
from livekit.agents import Agent, AgentSession, RtcSession
from livekit.plugins import noise_cancellation
from livekit.plugins.google import realtime

class GeminiLiveAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a real-time voice assistant
            using Gemini's native audio capabilities.
            Speak naturally and conversationally."""
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="Puck",
        temperature=0.7,
    )

    await session.start(
        agent=GeminiLiveAgent(),
        realtime_model=model,
        noise_cancellation=noise_cancellation.BVC(),
    )
```

### Gemini Live Voices

```python
# Available Gemini voices
voices = [
    "Aoede",    # Warm, expressive
    "Charon",   # Deep, authoritative
    "Fenrir",   # Friendly, clear
    "Kore",     # Professional, precise
    "Puck",     # Energetic, youthful
]

model = realtime.RealtimeModel(
    voice="Aoede",  # Select voice
    temperature=0.7,
)
```

### With Vision

```python
from livekit.agents import RoomOptions

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="Puck",
        temperature=0.7,
    )

    await session.start(
        agent=VisionAgent(),
        realtime_model=model,
        room_options=RoomOptions(
            video_input=True,  # Enable video for Gemini
        ),
    )
```

## Google Cloud STT

### Chirp Model

```python
from livekit.plugins.google import STT as GoogleSTT

stt = GoogleSTT(
    model="chirp",
    language="en-US",
    sample_rate=16000,
)

await session.start(
    agent=MyAgent(),
    stt=stt,
    llm="google/gemini-2.5-flash",
    tts="cartesia/sonic",
)
```

### Multilingual

```python
stt = GoogleSTT(
    model="chirp",
    language="es-ES",  # Spanish
    # Or multiple languages
    alternative_language_codes=["en-US", "fr-FR"],
)
```

## Google Cloud TTS

### Basic Setup

```python
from livekit.plugins.google import TTS as GoogleTTS

tts = GoogleTTS(
    voice="en-US-Neural2-F",
    language="en-US",
    speaking_rate=1.0,
    pitch=0.0,
)

await session.start(
    agent=MyAgent(),
    stt="deepgram/nova-3",
    llm="google/gemini-2.5-flash",
    tts=tts,
)
```

### Voice Types

```python
# Neural2 - Best quality
tts = GoogleTTS(voice="en-US-Neural2-F")

# Studio - Professional
tts = GoogleTTS(voice="en-US-Studio-O")

# Wavenet - High quality
tts = GoogleTTS(voice="en-US-Wavenet-A")

# Standard - Basic
tts = GoogleTTS(voice="en-US-Standard-A")
```

### Voice Parameters

```python
tts = GoogleTTS(
    voice="en-US-Neural2-F",
    language="en-US",
    speaking_rate=1.1,   # Speed: 0.25 to 4.0
    pitch=2.0,           # Pitch: -20.0 to 20.0
    volume_gain_db=0.0,  # Volume: -96.0 to 16.0
)
```

## Full Pipeline with Google

```python
from livekit.agents import Agent, AgentSession, RtcSession
from livekit.plugins import silero
from livekit.plugins.google import STT as GoogleSTT, TTS as GoogleTTS, LLM as GeminiLLM

class GooglePipelineAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="Helpful voice assistant using all Google services."
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    # Google Cloud STT
    stt = GoogleSTT(
        model="chirp",
        language="en-US",
    )

    # Gemini LLM
    llm = GeminiLLM(
        model="gemini-2.5-flash",
        temperature=0.7,
    )

    # Google Cloud TTS
    tts = GoogleTTS(
        voice="en-US-Neural2-F",
        speaking_rate=1.0,
    )

    await session.start(
        agent=GooglePipelineAgent(),
        stt=stt,
        llm=llm,
        tts=tts,
        vad=silero.VAD.load(),
    )
```

## Function Calling

```python
from livekit.agents import Agent, function_tool, RunContext

class GeminiFunctionAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You have access to tools.
            Use them to help users with their requests."""
        )

    @function_tool()
    async def get_weather(
        self,
        context: RunContext,
        location: str
    ) -> str:
        """Get current weather for a location."""
        # Gemini supports function calling
        weather = await fetch_weather(location)
        return f"Weather in {location}: {weather}"

    @function_tool()
    async def search_web(
        self,
        context: RunContext,
        query: str
    ) -> str:
        """Search the web for information."""
        results = await search(query)
        return results

@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=GeminiFunctionAgent(),
        stt="deepgram/nova-3",
        llm="google/gemini-2.5-flash",  # Supports tools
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

# Google Gemini (API Key)
GOOGLE_API_KEY=your-gemini-api-key

# Google Cloud (Service Account)
GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json
```

## Complete Example

```python
import logging
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.agents import RoomOptions, function_tool, RunContext
from livekit.plugins import silero, noise_cancellation
from livekit.plugins.google import realtime

load_dotenv(dotenv_path=".env.local")
logging.basicConfig(level=logging.INFO)

class GeminiAssistant(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a helpful AI assistant powered by
            Google Gemini. You can:
            - Have natural voice conversations
            - See through the user's camera (if enabled)
            - Answer questions on any topic
            - Help with tasks and provide information

            Be friendly, helpful, and conversational."""
        )

    async def on_enter(self):
        await self.session.generate_reply(
            "Hi! I'm your Gemini-powered assistant. How can I help?"
        )

    @function_tool()
    async def describe_surroundings(self, context: RunContext) -> str:
        """Describe what you see in the user's camera."""
        return await context.session.generate_response(
            "Describe what you currently see in detail."
        )

    @function_tool()
    async def read_visible_text(self, context: RunContext) -> str:
        """Read any text visible in the camera."""
        return await context.session.generate_response(
            "Read all visible text exactly as written."
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    model = realtime.RealtimeModel(
        voice="Aoede",
        temperature=0.7,
    )

    await session.start(
        agent=GeminiAssistant(),
        realtime_model=model,
        noise_cancellation=noise_cancellation.BVC(),
        room_options=RoomOptions(
            video_input=True,
        ),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

## Best Practices

1. **Use Gemini Live for voice**: Native audio is better
2. **API key for Gemini**: Simpler than service account
3. **Vision with Gemini Live**: Native video support
4. **Cloud STT for accuracy**: Chirp is high quality
5. **Test voice options**: Find the right persona

## Deliverables

For: $ARGUMENTS

Provide:
1. Google service selection
2. Authentication setup
3. Model configuration
4. Voice/language settings
5. Vision integration if needed
6. Complete agent implementation
