---
name: ui-ux-audio-performance-design
description: Design audio recording and playback optimization for mobile apps including latency reduction, codec selection, streaming patterns, and real-time visualization
argument-hint: "[audio feature or component to optimize]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# Audio Performance Design

Design audio recording and playback optimization for: $ARGUMENTS

## Expert Knowledge

You are an audio performance specialist with expertise in:
- Mobile audio recording and playback optimization
- Real-time audio processing and visualization
- Audio latency reduction techniques
- Audio codec selection and compression
- Streaming audio patterns
- Background audio handling
- iOS Core Audio and Android AudioTrack
- React Native audio libraries

## Audio Performance Principles

### 1. Latency Targets

**Audio Latency Requirements**:
```
┌─────────────────────────────────────────────────────┐
│              AUDIO LATENCY TARGETS                  │
├─────────────────────────────────────────────────────┤
│                                                     │
│  RECORDING                                          │
│  ├── Microphone to app: <20ms                      │
│  ├── Recording indicator: <100ms                   │
│  ├── Waveform visualization: <50ms                 │
│  └── Real-time transcription: <500ms               │
│                                                     │
│  PLAYBACK                                           │
│  ├── Tap to play: <50ms                            │
│  ├── Streaming start: <300ms                       │
│  ├── Seek response: <100ms                         │
│  └── Stop response: <50ms                          │
│                                                     │
│  PROCESSING                                         │
│  ├── Local analysis: <1 second                     │
│  ├── Server round-trip: <2 seconds                 │
│  └── Pronunciation feedback: <3 seconds            │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 2. Audio Recording Optimization

**Recording Configuration**:
```typescript
interface AudioRecordingConfig {
  // Sample rate (Hz)
  sampleRate: 44100 | 48000;  // 44.1kHz for speech

  // Bit depth
  bitDepth: 16;  // CD quality, good for speech

  // Channels
  channels: 1;  // Mono for speech (saves bandwidth)

  // Codec
  codec: 'aac' | 'opus' | 'wav';  // AAC for iOS, Opus for compression

  // Quality
  quality: 'low' | 'medium' | 'high';  // Medium for speech

  // Buffer size
  bufferSize: 1024 | 2048 | 4096;  // Smaller = lower latency
}

// Recommended for language learning
const speechRecordingConfig: AudioRecordingConfig = {
  sampleRate: 44100,
  bitDepth: 16,
  channels: 1,
  codec: 'aac',  // or 'opus' for web
  quality: 'medium',
  bufferSize: 2048,
};
```

**Buffer Management**:
```
Buffer Size Trade-offs:
├── Smaller buffer (1024 samples):
│   ├── Lower latency (~23ms at 44.1kHz)
│   ├── Higher CPU usage
│   └── Risk of audio glitches
│
├── Larger buffer (4096 samples):
│   ├── Higher latency (~93ms at 44.1kHz)
│   ├── Lower CPU usage
│   └── More stable playback
│
└── Recommended (2048 samples):
    ├── Balanced latency (~46ms)
    ├── Reasonable CPU usage
    └── Good stability

Formula: Latency = Buffer Size / Sample Rate
```

**Real-time Metering**:
```typescript
// Audio level metering for waveform
interface AudioMeter {
  level: number;       // 0-1 normalized
  peak: number;        // Peak level
  rms: number;         // RMS level (average)
  frequency: number;   // Dominant frequency
}

// Update frequency
const METER_UPDATE_RATE = 60;  // 60fps for smooth waveform

// Efficient metering (native module)
class AudioMeterModule {
  startMetering(callback: (meter: AudioMeter) => void) {
    // Process on native thread
    // Send updates at METER_UPDATE_RATE
  }
}
```

### 3. Audio Playback Optimization

**Playback Strategies**:
```typescript
// Pre-loading for instant playback
const preloadAudio = async (urls: string[]) => {
  const sounds = await Promise.all(
    urls.map(url => Sound.preload(url))
  );
  return sounds;
};

// Streaming for long audio
const streamAudio = (url: string) => {
  const player = new StreamingPlayer({
    url,
    bufferSize: 30,  // 30 seconds buffer
    preloadTime: 5,  // Start playing after 5s buffered
  });
  return player;
};

// Priority queue for playback
const playbackQueue = new AudioQueue({
  maxConcurrent: 2,
  priorityLevels: ['immediate', 'high', 'normal'],
});
```

**Gapless Playback**:
```
For Sequential Audio (lessons):
├── Pre-buffer next track while playing
├── Use crossfade for transitions
├── Maintain audio session
└── Handle interruptions gracefully

Implementation:
1. Current track at 80% → Start buffering next
2. Current track at 95% → Next track ready
3. Current track ends → Immediate switch
4. Crossfade duration: 50-100ms
```

### 4. Audio Compression & Formats

**Codec Selection**:
```
Codec Comparison:
┌──────────┬──────────┬──────────┬──────────┬──────────┐
│ Codec    │ Quality  │ Size     │ Latency  │ Support  │
├──────────┼──────────┼──────────┼──────────┼──────────┤
│ AAC      │ Excellent│ Medium   │ Low      │ iOS/And  │
│ Opus     │ Excellent│ Small    │ Very Low │ Web/And  │
│ MP3      │ Good     │ Medium   │ Low      │ Universal│
│ WAV      │ Perfect  │ Large    │ Zero     │ Universal│
│ FLAC     │ Perfect  │ Med-Lg   │ Low      │ Limited  │
└──────────┴──────────┴──────────┴──────────┴──────────┘

Recommendations:
├── Recording: WAV (local) → AAC (upload)
├── Playback: AAC or MP3 for compatibility
├── Real-time: Opus for low latency
└── Storage: AAC at 128kbps for speech
```

**Compression Strategy**:
```typescript
interface CompressionConfig {
  codec: 'aac' | 'opus' | 'mp3';
  bitrate: number;      // kbps
  sampleRate: number;   // Hz
  channels: number;
}

// Speech optimization
const speechCompression: CompressionConfig = {
  codec: 'aac',
  bitrate: 64,          // 64kbps sufficient for speech
  sampleRate: 44100,
  channels: 1,
};

// Music/quality audio
const qualityCompression: CompressionConfig = {
  codec: 'aac',
  bitrate: 192,
  sampleRate: 48000,
  channels: 2,
};
```

### 5. Memory Management

**Audio Memory Guidelines**:
```
Memory Budget:
├── Audio cache: 50-100MB max
├── Recording buffer: 10MB max
├── Playback buffer: 5MB per track
└── Waveform data: 1MB per minute

Cleanup Strategies:
├── Release audio players when not visible
├── Clear cache on memory warning
├── Limit simultaneous audio objects
├── Use weak references where possible
└── Compress waveform data for display
```

**Resource Lifecycle**:
```typescript
// Audio resource management
class AudioResourceManager {
  private players = new Map<string, AudioPlayer>();
  private maxPlayers = 5;

  async getPlayer(id: string): Promise<AudioPlayer> {
    if (this.players.has(id)) {
      return this.players.get(id)!;
    }

    // Evict LRU if at capacity
    if (this.players.size >= this.maxPlayers) {
      this.evictLRU();
    }

    const player = await AudioPlayer.create(id);
    this.players.set(id, player);
    return player;
  }

  releaseAll() {
    this.players.forEach(player => player.release());
    this.players.clear();
  }
}
```

### 6. Background Audio Handling

**iOS Audio Session**:
```typescript
// iOS Audio Session configuration
const configureAudioSession = async () => {
  await AudioSession.setCategory({
    category: 'PlayAndRecord',
    options: [
      'AllowBluetooth',
      'DefaultToSpeaker',
      'AllowAirPlay',
    ],
    mode: 'SpokenAudio',  // Optimized for speech
  });

  await AudioSession.setActive(true);
};

// Handle interruptions
AudioSession.addListener('interruption', (event) => {
  if (event.type === 'began') {
    pausePlayback();
  } else if (event.type === 'ended') {
    if (event.shouldResume) {
      resumePlayback();
    }
  }
});
```

**Android Audio Focus**:
```typescript
// Android Audio Focus
const requestAudioFocus = async () => {
  const result = await AudioFocus.request({
    usage: 'USAGE_MEDIA',
    contentType: 'CONTENT_TYPE_SPEECH',
    focusGain: 'AUDIOFOCUS_GAIN',
  });

  return result === 'AUDIOFOCUS_REQUEST_GRANTED';
};

// Handle focus changes
AudioFocus.addListener('focusChange', (focusChange) => {
  switch (focusChange) {
    case 'AUDIOFOCUS_LOSS':
      pauseAndRelease();
      break;
    case 'AUDIOFOCUS_LOSS_TRANSIENT':
      pausePlayback();
      break;
    case 'AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK':
      lowerVolume();
      break;
    case 'AUDIOFOCUS_GAIN':
      resumePlayback();
      break;
  }
});
```

### 7. Waveform Visualization Performance

**Efficient Waveform Rendering**:
```typescript
// Downsample audio for visualization
const generateWaveformData = (
  audioBuffer: AudioBuffer,
  targetSamples: number = 100
): number[] => {
  const rawData = audioBuffer.getChannelData(0);
  const blockSize = Math.floor(rawData.length / targetSamples);
  const filteredData: number[] = [];

  for (let i = 0; i < targetSamples; i++) {
    const blockStart = blockSize * i;
    let sum = 0;

    for (let j = 0; j < blockSize; j++) {
      sum += Math.abs(rawData[blockStart + j]);
    }

    filteredData.push(sum / blockSize);
  }

  return normalizeData(filteredData);
};

// Render with canvas/SVG for performance
// Update at 60fps during recording
// Static render for playback
```

**Real-time Waveform**:
```
Recording Waveform:
├── Sample window: 50-100 bars
├── Update rate: 60fps
├── Use native metering module
├── Animate with native driver
└── Interpolate between samples

Playback Waveform:
├── Pre-generate on load
├── Cache waveform data
├── Progress overlay animation
├── Touch-to-seek interaction
└── Lazy load for long audio
```

### 8. Network Optimization

**Audio Upload Strategy**:
```typescript
interface AudioUploadConfig {
  compression: CompressionConfig;
  chunkSize: number;        // For chunked upload
  retryCount: number;
  timeout: number;
  backgroundUpload: boolean;
}

const uploadRecording = async (
  audioPath: string,
  config: AudioUploadConfig
) => {
  // 1. Compress if needed
  const compressedPath = await compressAudio(audioPath, config.compression);

  // 2. Get file size
  const fileSize = await getFileSize(compressedPath);

  // 3. Choose upload method
  if (fileSize > 5 * 1024 * 1024) {  // > 5MB
    return chunkedUpload(compressedPath, config);
  } else {
    return simpleUpload(compressedPath, config);
  }
};
```

**Streaming Download**:
```typescript
// Progressive audio loading
const streamAudioFile = async (url: string) => {
  const player = new StreamingAudioPlayer({
    url,
    bufferTarget: 10,        // 10 seconds ahead
    rebufferTarget: 3,       // Rebuffer at 3 seconds
    maxBufferLength: 60,     // Max 60 seconds buffer
    enableAdaptiveBitrate: true,
  });

  player.on('buffering', (percent) => {
    updateBufferUI(percent);
  });

  player.on('ready', () => {
    player.play();
  });

  return player;
};
```

### 9. Platform-Specific Guidelines

**iOS Audio Optimization**:
```
iOS Best Practices:
├── Use AVAudioEngine for low latency
├── Configure audio session properly
├── Handle route changes (headphones)
├── Support AirPlay and Bluetooth
├── Use hardware codecs when possible
├── Handle Siri interruptions
└── Test with AirPods

Performance Tips:
├── Prefer hardware decoding
├── Use kAudioFormatMPEG4AAC
├── Set proper I/O buffer duration
├── Handle audio route changes
└── Test on older devices (iPhone 8)
```

**Android Audio Optimization**:
```
Android Best Practices:
├── Use AudioTrack for low latency
├── Use MediaPlayer for streaming
├── Request audio focus correctly
├── Handle noisy intent (headphones)
├── Support Bluetooth audio
├── Use ExoPlayer for complex playback
└── Test on various manufacturers

Performance Tips:
├── Use performance mode on AudioTrack
├── Prefer AAC/Opus codecs
├── Set appropriate buffer size
├── Use OpenSL ES for lowest latency
└── Test on low-end devices
```

### 10. Error Handling

**Audio Error Recovery**:
```typescript
// Comprehensive error handling
const handleAudioError = (error: AudioError) => {
  switch (error.code) {
    case 'PERMISSION_DENIED':
      showPermissionPrompt();
      break;

    case 'DEVICE_NOT_AVAILABLE':
      // Microphone in use or disconnected
      showRetryDialog('Microphone unavailable');
      break;

    case 'FORMAT_NOT_SUPPORTED':
      // Try fallback format
      retryWithFallbackFormat();
      break;

    case 'INSUFFICIENT_STORAGE':
      showStorageWarning();
      break;

    case 'NETWORK_ERROR':
      // For streaming/upload
      retryWithExponentialBackoff();
      break;

    case 'INTERRUPTED':
      // Phone call, etc.
      saveStateAndPause();
      break;

    default:
      logError(error);
      showGenericError();
  }
};
```

### 11. Testing & Monitoring

**Audio Performance Testing**:
```
Test Scenarios:
├── Recording with background apps
├── Playback during phone calls
├── Bluetooth headphone switching
├── Low memory conditions
├── Poor network (streaming)
├── Device rotation during recording
├── App backgrounding
└── System volume changes

Metrics to Monitor:
├── Recording start latency
├── Playback start latency
├── Buffer underruns
├── Audio glitches/dropouts
├── Memory usage during recording
├── Upload success rate
└── Compression time
```

## Performance Checklist

```
Before Release:
□ Test on low-end devices
□ Verify latency targets
□ Test Bluetooth audio
□ Test background audio
□ Verify memory cleanup
□ Test interruption handling
□ Validate compression quality
□ Check waveform performance
□ Test upload reliability
□ Profile CPU during recording
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Latency Targets**: Recording, playback, processing goals
2. **Recording Configuration**: Sample rate, codec, buffer settings
3. **Playback Strategy**: Preloading, streaming, queuing
4. **Compression Settings**: Codec selection, bitrate optimization
5. **Memory Management**: Cache limits, cleanup strategies
6. **Background Handling**: Audio session, focus management
7. **Waveform Performance**: Rendering optimization
8. **Network Strategy**: Upload/download optimization
9. **Platform Specifics**: iOS and Android configurations
10. **Error Recovery**: Comprehensive error handling
