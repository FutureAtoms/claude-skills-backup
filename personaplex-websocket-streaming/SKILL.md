---
name: personaplex-websocket-streaming
description: Design real-time WebSocket audio streaming with Opus codec and jitter buffer
argument-hint: "<streaming-requirements> (e.g., \"bidirectional audio streaming\", \"low-latency mobile implementation\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# WebSocket Streaming

Design WebSocket audio streaming for: $ARGUMENTS

## Expert Knowledge

You are a real-time streaming specialist with expertise in:
- WebSocket protocol and connection management
- Audio encoding (Opus, PCM) and streaming
- Full-duplex bidirectional communication
- Latency optimization for real-time audio
- Connection resilience and reconnection
- Mobile network considerations

## WebSocket Streaming Principles

### 1. Connection Architecture

```
┌─────────────────────────────────────────────────────────────┐
│             WEBSOCKET STREAMING ARCHITECTURE                 │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  MOBILE APP                         PERSONAPLEX SERVER       │
│  ───────────                        ─────────────────        │
│                                                              │
│  ┌─────────────┐                    ┌─────────────┐         │
│  │ Audio Input │ ─── Opus 24kHz ──► │ Mimi Encoder│         │
│  │ (Mic)       │                    │             │         │
│  └─────────────┘                    └──────┬──────┘         │
│                                            │                 │
│                                     ┌──────▼──────┐         │
│                                     │ PersonaPlex │         │
│                                     │ 7B Model    │         │
│                                     └──────┬──────┘         │
│                                            │                 │
│  ┌─────────────┐                    ┌──────▼──────┐         │
│  │ Audio Output│ ◄── Opus 24kHz ─── │ Mimi Decoder│         │
│  │ (Speaker)   │                    │             │         │
│  └─────────────┘                    └─────────────┘         │
│                                                              │
│  FULL-DUPLEX: Both directions active simultaneously         │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Audio Frame Specification

```typescript
// Audio configuration
interface AudioConfig {
  codec: 'opus';
  sampleRate: 24000;       // 24kHz
  channels: 1;             // Mono
  frameDuration: 20;       // 20ms frames
  bitrate: 48000;          // 48kbps
  samplesPerFrame: 480;    // 24000 * 0.020
}

// Audio frame structure
interface AudioFrame {
  data: Uint8Array;        // Opus-encoded audio
  sequence: number;        // Frame sequence (0-65535, wraps)
  timestamp: number;       // Capture timestamp (ms)
  direction: 'in' | 'out'; // User input or AI output
}

// Opus encoder settings
const opusConfig = {
  application: 'voip',     // Optimized for speech
  frameSize: 20,           // 20ms
  maxFrameSize: 60,        // Max 60ms
  bitrate: 48000,
  complexity: 10,          // Max quality
  signal: 'voice',
  inbandFEC: true,         // Forward error correction
  packetLossPerc: 10,      // Expected packet loss
};
```

### 3. Message Protocol

```typescript
// Binary message format (for audio)
// [1 byte type][4 bytes timestamp][2 bytes sequence][N bytes data]

const MessageTypes = {
  AUDIO_IN: 0x01,          // User audio to server
  AUDIO_OUT: 0x02,         // AI audio to client
  CONTROL: 0x10,           // Control message (JSON)
  EVENT: 0x20,             // Event message (JSON)
  ERROR: 0x30,             // Error message (JSON)
  PING: 0x40,              // Keep-alive ping
  PONG: 0x41,              // Keep-alive pong
};

// Encode binary audio message
function encodeAudioMessage(frame: AudioFrame): ArrayBuffer {
  const header = new ArrayBuffer(7);
  const view = new DataView(header);

  view.setUint8(0, MessageTypes.AUDIO_IN);
  view.setUint32(1, frame.timestamp, false);  // Big-endian
  view.setUint16(5, frame.sequence, false);

  const message = new Uint8Array(7 + frame.data.length);
  message.set(new Uint8Array(header), 0);
  message.set(frame.data, 7);

  return message.buffer;
}

// Decode binary audio message
function decodeAudioMessage(buffer: ArrayBuffer): AudioFrame {
  const view = new DataView(buffer);

  return {
    direction: view.getUint8(0) === MessageTypes.AUDIO_OUT ? 'out' : 'in',
    timestamp: view.getUint32(1, false),
    sequence: view.getUint16(5, false),
    data: new Uint8Array(buffer, 7),
  };
}

// JSON message types
interface ControlMessage {
  type: 'control';
  action: 'start' | 'pause' | 'resume' | 'stop' | 'switch_persona';
  data?: Record<string, any>;
}

interface EventMessage {
  type: 'event';
  event: string;
  data: Record<string, any>;
}

interface ErrorMessage {
  type: 'error';
  code: string;
  message: string;
  recoverable: boolean;
  retryAfter?: number;
}
```

### 4. Connection State Machine

```
┌─────────────────────────────────────────────────────────────┐
│                CONNECTION STATE MACHINE                      │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────┐                                           │
│  │ DISCONNECTED │                                           │
│  └──────┬───────┘                                           │
│         │ connect()                                          │
│         ▼                                                    │
│  ┌──────────────┐                                           │
│  │ CONNECTING   │──────────────────────┐                    │
│  └──────┬───────┘                      │                    │
│         │ onopen                        │ timeout/error      │
│         ▼                              │                    │
│  ┌──────────────┐                      │                    │
│  │AUTHENTICATING│──────────────────────┤                    │
│  └──────┬───────┘                      │                    │
│         │ auth success                  │ auth failed        │
│         ▼                              │                    │
│  ┌──────────────┐                      │                    │
│  │  CONNECTED   │                      │                    │
│  └──────┬───────┘                      │                    │
│         │ start streaming               │                    │
│         ▼                              │                    │
│  ┌──────────────┐     pause            │                    │
│  │  STREAMING   │◄────────────┐        │                    │
│  └──────┬───────┘             │        │                    │
│         │ pause()        resume()      │                    │
│         ▼                     │        │                    │
│  ┌──────────────┐             │        │                    │
│  │   PAUSED     │─────────────┘        │                    │
│  └──────┬───────┘                      │                    │
│         │ stop()/error                  │                    │
│         ▼                              │                    │
│  ┌──────────────┐                      │                    │
│  │DISCONNECTING │◄─────────────────────┘                    │
│  └──────┬───────┘                                           │
│         │ onclose                                            │
│         ▼                                                    │
│  ┌──────────────┐                                           │
│  │ DISCONNECTED │                                           │
│  └──────────────┘                                           │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 5. Client Implementation

```typescript
// React Native WebSocket client
class PersonaPlexWebSocket {
  private ws: WebSocket | null = null;
  private state: ConnectionState = 'disconnected';
  private audioEncoder: OpusEncoder;
  private audioDecoder: OpusDecoder;
  private sequenceNumber = 0;
  private reconnectAttempts = 0;
  private maxReconnectAttempts = 5;

  constructor(private config: WSConfig) {
    this.audioEncoder = new OpusEncoder(opusConfig);
    this.audioDecoder = new OpusDecoder(opusConfig);
  }

  async connect(sessionId: string, token: string): Promise<void> {
    this.state = 'connecting';

    const url = `${this.config.endpoint}?session=${sessionId}`;

    this.ws = new WebSocket(url, [], {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    });

    this.ws.binaryType = 'arraybuffer';

    this.ws.onopen = this.handleOpen.bind(this);
    this.ws.onmessage = this.handleMessage.bind(this);
    this.ws.onerror = this.handleError.bind(this);
    this.ws.onclose = this.handleClose.bind(this);
  }

  private handleOpen(): void {
    this.state = 'authenticating';
    this.reconnectAttempts = 0;
    this.startPingInterval();
  }

  private handleMessage(event: MessageEvent): void {
    if (event.data instanceof ArrayBuffer) {
      this.handleBinaryMessage(event.data);
    } else {
      this.handleJsonMessage(JSON.parse(event.data));
    }
  }

  private handleBinaryMessage(buffer: ArrayBuffer): void {
    const view = new DataView(buffer);
    const type = view.getUint8(0);

    if (type === MessageTypes.AUDIO_OUT) {
      const frame = decodeAudioMessage(buffer);
      const pcm = this.audioDecoder.decode(frame.data);
      this.config.onAudioReceived?.(pcm, frame);
    } else if (type === MessageTypes.PONG) {
      this.handlePong();
    }
  }

  private handleJsonMessage(message: any): void {
    switch (message.type) {
      case 'event':
        this.handleEvent(message);
        break;
      case 'error':
        this.handleServerError(message);
        break;
    }
  }

  private handleEvent(event: EventMessage): void {
    switch (event.event) {
      case 'session_ready':
        this.state = 'connected';
        this.config.onConnected?.();
        break;
      case 'turn_start':
        this.config.onTurnStart?.();
        break;
      case 'turn_end':
        this.config.onTurnEnd?.();
        break;
      case 'interrupt':
        this.config.onInterrupt?.();
        break;
      case 'transcript_update':
        this.config.onTranscript?.(event.data);
        break;
    }
  }

  sendAudio(pcmData: Float32Array): void {
    if (this.state !== 'streaming' || !this.ws) return;

    const opusData = this.audioEncoder.encode(pcmData);
    const frame: AudioFrame = {
      data: opusData,
      sequence: this.sequenceNumber++ % 65536,
      timestamp: Date.now(),
      direction: 'in',
    };

    const message = encodeAudioMessage(frame);
    this.ws.send(message);
  }

  sendControl(action: string, data?: any): void {
    if (!this.ws || this.state === 'disconnected') return;

    const message: ControlMessage = {
      type: 'control',
      action: action as any,
      data,
    };

    this.ws.send(JSON.stringify(message));

    if (action === 'start') {
      this.state = 'streaming';
    } else if (action === 'pause') {
      this.state = 'paused';
    } else if (action === 'resume') {
      this.state = 'streaming';
    }
  }

  private handleClose(event: CloseEvent): void {
    this.state = 'disconnected';
    this.stopPingInterval();

    if (!event.wasClean && this.reconnectAttempts < this.maxReconnectAttempts) {
      this.scheduleReconnect();
    } else {
      this.config.onDisconnected?.(event.code, event.reason);
    }
  }

  private scheduleReconnect(): void {
    const delay = Math.min(1000 * Math.pow(2, this.reconnectAttempts), 30000);
    this.reconnectAttempts++;

    this.config.onReconnecting?.(this.reconnectAttempts, delay);

    setTimeout(() => {
      this.connect(this.config.sessionId!, this.config.token!);
    }, delay);
  }

  disconnect(): void {
    this.state = 'disconnecting';
    this.ws?.close(1000, 'Client disconnect');
  }
}

interface WSConfig {
  endpoint: string;
  sessionId?: string;
  token?: string;
  onConnected?: () => void;
  onDisconnected?: (code: number, reason: string) => void;
  onReconnecting?: (attempt: number, delay: number) => void;
  onAudioReceived?: (pcm: Float32Array, frame: AudioFrame) => void;
  onTurnStart?: () => void;
  onTurnEnd?: () => void;
  onInterrupt?: () => void;
  onTranscript?: (data: any) => void;
  onError?: (error: ErrorMessage) => void;
}
```

### 6. Latency Targets

```
┌─────────────────────────────────────────────────────────────┐
│               END-TO-END LATENCY BUDGET                      │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Target: <400ms (perceptually real-time)                    │
│                                                              │
│  COMPONENT                 TARGET      MAX        NOTES      │
│  ─────────────────────────────────────────────────────────  │
│  Audio capture             20ms        30ms       1 frame    │
│  Opus encoding             5ms         10ms       HW accel   │
│  Network upload            50ms        100ms      WiFi/LTE   │
│  Server buffer             10ms        20ms       Jitter     │
│  PersonaPlex inference     170ms       250ms      Model      │
│  Network download          50ms        100ms      WiFi/LTE   │
│  Opus decoding             5ms         10ms       HW accel   │
│  Audio playback            20ms        30ms       1 frame    │
│  ─────────────────────────────────────────────────────────  │
│  TOTAL                     330ms       550ms                 │
│                                                              │
│  OPTIMIZATION PRIORITIES:                                   │
│  1. Network: Use closest server region                      │
│  2. Model: bf16 precision, TensorRT optimization            │
│  3. Audio: Hardware-accelerated codec                       │
│  4. Buffering: Minimal jitter buffer (20-40ms)             │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 7. Jitter Buffer

```typescript
// Adaptive jitter buffer for smooth playback
class JitterBuffer {
  private buffer: AudioFrame[] = [];
  private targetDelay: number;       // Target buffer size in ms
  private minDelay = 20;             // Minimum 1 frame
  private maxDelay = 100;            // Maximum 5 frames
  private lastPlayedSequence = -1;

  constructor(initialDelay = 40) {
    this.targetDelay = initialDelay;
  }

  // Add frame to buffer
  push(frame: AudioFrame): void {
    // Insert in sequence order
    const index = this.buffer.findIndex(f => f.sequence > frame.sequence);
    if (index === -1) {
      this.buffer.push(frame);
    } else {
      this.buffer.splice(index, 0, frame);
    }

    // Trim old frames
    while (this.buffer.length > 10) {
      this.buffer.shift();
    }
  }

  // Get next frame for playback
  pop(): AudioFrame | null {
    if (this.buffer.length === 0) return null;

    // Check if we have enough buffer
    const bufferMs = this.buffer.length * 20;
    if (bufferMs < this.targetDelay && this.buffer.length < 5) {
      return null; // Wait for more frames
    }

    const frame = this.buffer.shift()!;

    // Detect gaps
    if (this.lastPlayedSequence >= 0) {
      const expectedSequence = (this.lastPlayedSequence + 1) % 65536;
      if (frame.sequence !== expectedSequence) {
        // Lost frames - adjust target delay
        this.adjustDelay(true);
      }
    }

    this.lastPlayedSequence = frame.sequence;
    return frame;
  }

  // Adapt to network conditions
  private adjustDelay(increase: boolean): void {
    if (increase) {
      this.targetDelay = Math.min(this.targetDelay + 10, this.maxDelay);
    } else {
      this.targetDelay = Math.max(this.targetDelay - 5, this.minDelay);
    }
  }

  // Reset on reconnect
  reset(): void {
    this.buffer = [];
    this.lastPlayedSequence = -1;
    this.targetDelay = 40;
  }
}
```

### 8. Reconnection Strategy

```typescript
// Reconnection with session recovery
interface ReconnectionConfig {
  maxAttempts: number;
  baseDelay: number;       // ms
  maxDelay: number;        // ms
  jitter: number;          // 0-1
}

class ReconnectionManager {
  private config: ReconnectionConfig = {
    maxAttempts: 5,
    baseDelay: 1000,
    maxDelay: 30000,
    jitter: 0.3,
  };

  private attempts = 0;
  private sessionId: string | null = null;
  private lastSequence: number = 0;

  calculateDelay(): number {
    const exponential = this.config.baseDelay * Math.pow(2, this.attempts);
    const capped = Math.min(exponential, this.config.maxDelay);
    const jitter = capped * this.config.jitter * Math.random();
    return capped + jitter;
  }

  async reconnect(connect: () => Promise<void>): Promise<boolean> {
    while (this.attempts < this.config.maxAttempts) {
      const delay = this.calculateDelay();
      this.attempts++;

      console.log(`Reconnecting in ${delay}ms (attempt ${this.attempts})`);
      await sleep(delay);

      try {
        await connect();
        this.attempts = 0;
        return true;
      } catch (error) {
        console.error('Reconnection failed:', error);
      }
    }

    return false;
  }

  // Store state for session recovery
  saveState(sessionId: string, sequence: number): void {
    this.sessionId = sessionId;
    this.lastSequence = sequence;
  }

  // Get recovery info for reconnect
  getRecoveryInfo(): { sessionId: string; lastSequence: number } | null {
    if (!this.sessionId) return null;
    return {
      sessionId: this.sessionId,
      lastSequence: this.lastSequence,
    };
  }
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. WebSocket endpoint specification
2. Binary message protocol implementation
3. Audio encoding/decoding setup
4. Connection state machine
5. Client-side implementation (React Native)
6. Jitter buffer implementation
7. Reconnection strategy
8. Latency measurement and optimization
9. Error handling patterns
