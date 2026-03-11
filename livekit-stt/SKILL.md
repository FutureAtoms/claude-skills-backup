---
name: livekit-stt
description: Configure Speech-to-Text models for LiveKit agents with Deepgram, AssemblyAI, Whisper, and other providers
argument-hint: "<STT requirements or language>"
allowed-tools: Read, Write, Bash(pip install, npm install), Glob, Grep, WebSearch
---

# LiveKit Speech-to-Text (STT)

Configure speech recognition for voice agents: $ARGUMENTS

## Expert Knowledge

You are a LiveKit STT specialist with expertise in:
- STT model selection and comparison
- Multilingual transcription
- Streaming vs batch processing
- Custom vocabulary and keywords
- Latency optimization

## STT Overview

| Provider | Latency | Languages | Best For |
|----------|---------|-----------|----------|
| Deepgram Nova-3 | Ultra-low | 8+ | Production voice AI |
| Deepgram Nova-2 | Low | 33+ | Multilingual |
| AssemblyAI | Low | 6+ | Accuracy |
| Whisper | Medium | 99+ | Accuracy, offline |
| Cartesia Ink | Low | 100+ | Multilingual |
| ElevenLabs Scribe | Low | 41+ | Quality |

## LiveKit Inference Models

Use shorthand strings for built-in models:

```python
# Deepgram
stt="deepgram/nova-3"           # Latest, fastest
stt="deepgram/nova-3:en"        # English only
stt="deepgram/nova-3:multi"     # Multilingual auto-detect
stt="deepgram/nova-2"           # 33 languages
stt="deepgram/flux"             # English, ultra-fast

# AssemblyAI
stt="assemblyai/universal-streaming:en"
stt="assemblyai/universal-streaming-multilingual"

# Cartesia
stt="cartesia/ink-whisper"      # 100 languages

# ElevenLabs
stt="elevenlabs/scribe-v2-realtime"  # 41 languages

# Auto-select based on language
stt="auto:es"   # Spanish
stt="auto:fr"   # French
stt="auto:ja"   # Japanese
stt="auto:zh"   # Chinese
```

## Plugin-Based Configuration

### Deepgram Plugin

```python
from livekit.plugins.deepgram import STT as DeepgramSTT

stt = DeepgramSTT(
    model="nova-3",
    language="en-US",

    # Boost recognition of specific words
    keywords=["LiveKit", "WebRTC", "AI"],
    keyword_boost=1.5,

    # Smart formatting
    smart_format=True,
    punctuate=True,

    # Endpointing for turn detection
    endpointing=True,
    endpointing_ms=500,

    # Diarization (speaker separation)
    diarize=False,
)

# Use in session
await session.start(
    agent=MyAgent(),
    stt=stt,
    llm="openai/gpt-4o-mini",
    tts="cartesia/sonic",
)
```

### AssemblyAI Plugin

```python
from livekit.plugins.assemblyai import STT as AssemblyAISTT

stt = AssemblyAISTT(
    model="universal",
    language="en",

    # Custom vocabulary
    word_boost=["LiveKit", "WebRTC"],
    boost_param="high",

    # Formatting
    format_text=True,
    punctuate=True,
)
```

### Whisper Plugin

```python
from livekit.plugins.openai import STT as WhisperSTT

stt = WhisperSTT(
    model="whisper-1",
    language="en",

    # Prompt to guide transcription
    prompt="This is a conversation about technology.",
)

# For local Whisper (faster-whisper)
from livekit.plugins.faster_whisper import STT as FasterWhisperSTT

stt = FasterWhisperSTT(
    model="base",  # tiny, base, small, medium, large
    language="en",
    device="cuda",  # or "cpu"
)
```

### Google Cloud STT

```python
from livekit.plugins.google import STT as GoogleSTT

stt = GoogleSTT(
    model="chirp",  # Latest model
    language="en-US",
    sample_rate=16000,
)
```

### Azure Speech

```python
from livekit.plugins.azure import STT as AzureSTT

stt = AzureSTT(
    language="en-US",
    recognition_language="en-US",
    endpoint_id=None,  # Optional custom model
)
```

## Language Detection

```python
# Use multilingual model with auto-detection
stt = DeepgramSTT(
    model="nova-3",
    language="multi",  # Auto-detect language
)

# Or use auto shorthand
await session.start(
    agent=MyAgent(),
    stt="deepgram/nova-3:multi",
    llm="openai/gpt-4o",
    tts="cartesia/sonic",
)
```

## Streaming vs Batch

### Streaming (Real-time)

```python
# Default behavior - streams partial transcripts
stt = DeepgramSTT(
    model="nova-3",
    interim_results=True,  # Get partial transcripts
)

@session.on("user_speech_interim")
def on_interim(transcript: str):
    print(f"Partial: {transcript}")

@session.on("user_speech_final")
def on_final(transcript: str):
    print(f"Final: {transcript}")
```

### Batch (After Speech Ends)

```python
# For non-streaming models (like Whisper)
from livekit.agents.stt import StreamAdapter
from livekit.plugins import silero

# Wrap non-streaming STT with VAD
vad = silero.VAD.load()
whisper_stt = WhisperSTT(model="whisper-1")
streaming_stt = StreamAdapter(stt=whisper_stt, vad=vad)

await session.start(
    agent=MyAgent(),
    stt=streaming_stt,
    llm="openai/gpt-4o-mini",
    tts="cartesia/sonic",
)
```

## Standalone Usage

```python
from livekit.agents.stt import SpeechEvent

# Use STT independently
stt = DeepgramSTT(model="nova-3")

async def transcribe_audio(audio_frames):
    stream = stt.stream()

    # Push audio frames
    for frame in audio_frames:
        stream.push_frame(frame)

    # Signal end of audio
    stream.end_input()

    # Consume results
    async for event in stream:
        if event.type == SpeechEvent.Type.FINAL_TRANSCRIPT:
            print(f"Transcript: {event.transcript}")
```

## Custom Parameters

```python
from livekit.agents.stt import STT
from livekit.inference import STT as InferenceSTT

# Access advanced parameters
stt = InferenceSTT(
    model="deepgram/nova-3",
    language="en",
    custom_vocab=["LiveKit", "WebRTC", "SFU"],
)
```

## Model Comparison

### Deepgram Nova-3 vs Nova-2

| Feature | Nova-3 | Nova-2 |
|---------|--------|--------|
| Languages | 8 | 33 |
| Latency | ~150ms | ~250ms |
| Accuracy | Higher | High |
| Best for | English | Multilingual |

### Streaming Support

| Provider | Streaming | Interim Results |
|----------|-----------|-----------------|
| Deepgram | Yes | Yes |
| AssemblyAI | Yes | Yes |
| Whisper | No | No |
| Google Chirp | Yes | Yes |
| Azure | Yes | Yes |

## Endpointing Configuration

```python
# Configure when speech "ends"
stt = DeepgramSTT(
    model="nova-3",
    endpointing=True,
    endpointing_ms=500,  # 500ms silence = end
)

# Use STT endpointing for turn detection
await session.start(
    agent=MyAgent(),
    stt=stt,
    llm="openai/gpt-4o-mini",
    tts="cartesia/sonic",
    turn_detection="stt",  # Use STT's endpointing
)
```

## Error Handling

```python
from livekit.agents.stt import SpeechEvent

@session.on("stt_error")
def on_stt_error(error):
    print(f"STT Error: {error}")
    # Could switch to backup provider

# Fallback configuration
async def get_stt():
    try:
        return DeepgramSTT(model="nova-3")
    except Exception:
        print("Falling back to Whisper")
        return WhisperSTT(model="whisper-1")
```

## Environment Variables

```bash
# Deepgram
DEEPGRAM_API_KEY=your-key

# AssemblyAI
ASSEMBLYAI_API_KEY=your-key

# OpenAI (Whisper)
OPENAI_API_KEY=your-key

# Google Cloud
GOOGLE_APPLICATION_CREDENTIALS=/path/to/credentials.json

# Azure
AZURE_SPEECH_KEY=your-key
AZURE_SPEECH_REGION=eastus
```

## Complete Example

```python
import logging
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.plugins import silero
from livekit.plugins.deepgram import STT as DeepgramSTT

load_dotenv()
logging.basicConfig(level=logging.INFO)

class TranscriptionAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="You are a helpful assistant."
        )

@RtcSession.factory
async def create_session(session: AgentSession):
    # Configure STT with custom settings
    stt = DeepgramSTT(
        model="nova-3",
        language="en-US",
        keywords=["LiveKit", "agent", "voice AI"],
        smart_format=True,
        punctuate=True,
    )

    @session.on("user_speech_started")
    def on_speech_start():
        logging.info("User started speaking")

    @session.on("user_speech_ended")
    def on_speech_end(transcript: str):
        logging.info(f"User said: {transcript}")

    await session.start(
        agent=TranscriptionAgent(),
        stt=stt,
        llm="openai/gpt-4o-mini",
        tts="cartesia/sonic",
        vad=silero.VAD.load(),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

## Best Practices

1. **Match language to model**: Use specific language models when possible
2. **Use keywords**: Boost recognition of domain-specific terms
3. **Enable smart formatting**: Better punctuation and capitalization
4. **Consider latency**: Nova-3 for speed, Nova-2 for languages
5. **Test with real audio**: Accuracy varies with audio quality

## Deliverables

For: $ARGUMENTS

Provide:
1. STT model selection
2. Language configuration
3. Keyword/vocabulary setup
4. Streaming configuration
5. Error handling
6. Integration code
