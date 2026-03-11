---
name: personaplex-voice-embed
description: Customize voice embeddings for PersonaPlex personas with extraction and quality verification
argument-hint: "<voice-task> (e.g., \"extract embedding from sofia_voice.wav\", \"customize NATF2 preset\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Voice Embed

Customize voice embeddings for PersonaPlex persona: $ARGUMENTS

## Expert Knowledge

You are a voice embedding specialist with expertise in:
- Voice cloning and embedding extraction
- Speaker verification and voice quality
- Audio preprocessing and normalization
- Embedding storage and retrieval
- Voice similarity matching
- Ethical voice cloning practices

## Voice Embedding Principles

### 1. Voice Embedding Overview

```
┌─────────────────────────────────────────────────────────────┐
│               VOICE EMBEDDING PIPELINE                       │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  SOURCE AUDIO                      EMBEDDING                 │
│  ─────────────                     ─────────                 │
│                                                              │
│  ┌───────────┐     ┌──────────┐    ┌──────────┐            │
│  │ Reference │────►│ Feature  │───►│ Speaker  │            │
│  │ Audio     │     │ Extract  │    │ Encoder  │            │
│  │ (30s-5m)  │     │ (Mel)    │    │          │            │
│  └───────────┘     └──────────┘    └────┬─────┘            │
│                                         │                    │
│                                   ┌─────▼─────┐             │
│                                   │ Embedding │             │
│                                   │ Vector    │             │
│                                   │ (256-dim) │             │
│                                   └───────────┘             │
│                                                              │
│  REQUIREMENTS:                                               │
│  - Clean audio (minimal background noise)                   │
│  - Single speaker                                           │
│  - 30 seconds minimum, 5 minutes optimal                    │
│  - Consistent speaking style                                │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Audio Requirements

```typescript
interface VoiceAudioRequirements {
  // File format
  format: 'wav' | 'mp3' | 'flac' | 'ogg';
  sampleRate: 16000 | 24000 | 44100 | 48000;  // 24kHz preferred
  channels: 1;  // Mono required
  bitDepth: 16 | 24;

  // Duration
  minDuration: 30;      // seconds
  optimalDuration: 300; // 5 minutes
  maxDuration: 600;     // 10 minutes

  // Quality
  maxBackgroundNoise: -40;  // dB
  minSpeechClarity: 0.8;    // 0-1 score
  minSNR: 20;               // Signal-to-noise ratio

  // Content
  singleSpeaker: true;
  speechType: 'natural' | 'read' | 'spontaneous';
  recommendedContent: [
    'Read a passage at natural pace',
    'Include varied intonation',
    'Cover range of phonemes',
    'Include questions and statements',
  ];
}
```

### 3. Embedding Extraction Process

```python
import torch
from personaplex.voice import VoiceEmbedder

# Initialize embedder
embedder = VoiceEmbedder(device='cuda')

# Load and preprocess audio
audio = embedder.load_audio('reference_voice.wav')
audio = embedder.preprocess(audio,
    normalize=True,
    remove_silence=True,
    denoise=True
)

# Extract embedding
embedding = embedder.extract_embedding(audio)

# Save embedding
torch.save(embedding, 'voice_embedding.pt')

# Verify embedding quality
quality_metrics = embedder.verify_quality(embedding)
print(f"Embedding quality: {quality_metrics}")
# Output: {'consistency': 0.92, 'distinctiveness': 0.87, 'naturalness': 0.94}
```

### 4. Voice Embedding Schema

```typescript
interface VoiceEmbedding {
  id: string;
  personaId: string;

  // Storage
  embeddingPath: string;     // Path to .pt file
  referenceAudioPath: string; // Original audio for verification

  // Metadata
  extractedAt: Date;
  extractorVersion: string;
  embeddingDimension: number;

  // Quality metrics
  quality: {
    consistency: number;     // 0-1, how consistent the voice is
    distinctiveness: number; // 0-1, how unique the voice is
    naturalness: number;     // 0-1, how natural it sounds
    snr: number;             // Signal-to-noise ratio
  };

  // Source info
  source: {
    type: 'preset' | 'uploaded' | 'generated';
    duration: number;        // seconds of reference audio
    speakerConsent: boolean;
    consentDocPath?: string;
  };
}
```

### 5. Voice Preset Customization

```typescript
// Modify preset voice characteristics
interface VoiceModification {
  basePreset: string;           // 'NATF2'

  // Pitch adjustment (-1.0 to 1.0)
  pitchShift: number;           // 0 = no change

  // Speaking rate (0.5 to 2.0)
  speedFactor: number;          // 1.0 = normal

  // Energy/emphasis (0.5 to 2.0)
  energyFactor: number;         // 1.0 = normal

  // Voice quality adjustments
  breathiness: number;          // 0-1
  hoarseness: number;           // 0-1
  nasality: number;             // 0-1

  // Accent strength (for multilingual)
  accentStrength: number;       // 0-1
}

// Apply modifications
async function customizeVoice(
  modification: VoiceModification
): Promise<VoiceEmbedding> {
  const baseEmbedding = await loadPresetEmbedding(modification.basePreset);
  const modifiedEmbedding = await applyModifications(baseEmbedding, modification);
  return saveEmbedding(modifiedEmbedding);
}
```

### 6. Voice Upload API

```typescript
// Upload custom voice embedding
interface VoiceUploadRequest {
  personaId: string;
  audioFile: File;            // Reference audio
  speakerConsent: boolean;
  consentDocument?: File;

  // Optional preprocessing
  preprocessing?: {
    denoise: boolean;
    normalize: boolean;
    trimSilence: boolean;
  };
}

// API endpoint
app.post('/api/v1/personas/:id/voice', async (req, res) => {
  const { personaId } = req.params;
  const { audioFile, speakerConsent, preprocessing } = req.body;

  // Validate consent
  if (!speakerConsent) {
    return res.status(400).json({
      error: 'Speaker consent required for voice cloning'
    });
  }

  // Validate audio
  const validation = await validateAudio(audioFile);
  if (!validation.valid) {
    return res.status(400).json({
      error: 'Audio validation failed',
      details: validation.errors
    });
  }

  // Process and extract embedding
  const audio = await preprocessAudio(audioFile, preprocessing);
  const embedding = await extractEmbedding(audio);

  // Store embedding
  const storagePath = await storeEmbedding(personaId, embedding);
  const referenceAudioPath = await storeReferenceAudio(personaId, audioFile);

  // Update persona
  await updatePersonaVoice(personaId, {
    embeddingPath: storagePath,
    referenceAudioPath,
    quality: await assessQuality(embedding),
  });

  return res.json({
    success: true,
    quality: embedding.quality
  });
});
```

### 7. Voice Quality Verification

```typescript
interface VoiceQualityCheck {
  // Input audio checks
  inputChecks: {
    duration: { passed: boolean; value: number; min: number };
    sampleRate: { passed: boolean; value: number; required: number };
    channels: { passed: boolean; value: number; required: number };
    noise: { passed: boolean; value: number; max: number };
    speechRatio: { passed: boolean; value: number; min: number };
  };

  // Embedding quality checks
  embeddingChecks: {
    consistency: { passed: boolean; value: number; min: number };
    distinctiveness: { passed: boolean; value: number; min: number };
    naturalness: { passed: boolean; value: number; min: number };
  };

  // Overall result
  overallPassed: boolean;
  recommendations: string[];
}

async function verifyVoiceQuality(
  audioPath: string
): Promise<VoiceQualityCheck> {
  // Implementation
}
```

### 8. Storage Structure

```
storage/
└── voice-embeddings/
    └── {persona_id}/
        ├── embedding.pt           # PyTorch tensor
        ├── embedding_metadata.json
        ├── reference_audio.wav    # Original reference
        ├── reference_audio_processed.wav
        └── consent/
            └── consent_form.pdf   # If uploaded
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Voice embedding extraction script/commands
2. Audio validation implementation
3. Quality assessment metrics and thresholds
4. Storage and retrieval API
5. Voice modification parameters
6. Testing procedure for voice quality
7. Consent management workflow
8. Troubleshooting guide for common issues
