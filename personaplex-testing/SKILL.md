---
name: personaplex-testing
description: Design testing strategy for PersonaPlex with unit, integration, E2E, and performance tests
argument-hint: "<testing-scope> (e.g., \"WebSocket integration tests\", \"E2E conversation tests\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Testing

Design testing strategy for PersonaPlex integration: $ARGUMENTS

## Expert Knowledge

You are a testing specialist with expertise in:
- Real-time audio system testing
- WebSocket protocol testing
- Load and performance testing
- End-to-end conversation testing
- Mock service design
- CI/CD test automation

## Testing Principles

### 1. Test Pyramid

```
┌─────────────────────────────────────────────────────────────┐
│                      TEST PYRAMID                            │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│                         ▲                                    │
│                        /│\                                   │
│                       / │ \                                  │
│                      /  │  \   E2E Tests (10%)              │
│                     /   │   \  - Full conversation flows    │
│                    /    │    \ - Real PersonaPlex server    │
│                   /─────┼─────\                              │
│                  /      │      \  Integration Tests (20%)   │
│                 /       │       \ - WebSocket protocol      │
│                /        │        \- API endpoints           │
│               /─────────┼─────────\- Session management     │
│              /          │          \                         │
│             /           │           \ Unit Tests (70%)      │
│            /            │            \- Audio encoding      │
│           /             │             \- Message parsing    │
│          /              │              \- State machines    │
│         ────────────────┴────────────────                   │
│                                                              │
│  COVERAGE TARGETS:                                          │
│  - Unit tests: 90%+ line coverage                           │
│  - Integration tests: Critical paths                        │
│  - E2E tests: Happy paths + key error scenarios             │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Unit Tests

```typescript
// Audio encoding/decoding tests
describe('AudioCodec', () => {
  describe('OpusEncoder', () => {
    it('should encode PCM to Opus at 24kHz', () => {
      const encoder = new OpusEncoder({ sampleRate: 24000 });
      const pcm = generateSineWave(440, 0.02); // 20ms of 440Hz
      const opus = encoder.encode(pcm);

      expect(opus).toBeInstanceOf(Uint8Array);
      expect(opus.length).toBeGreaterThan(0);
      expect(opus.length).toBeLessThan(pcm.length * 4); // Compression
    });

    it('should handle silent audio', () => {
      const encoder = new OpusEncoder({ sampleRate: 24000 });
      const silence = new Float32Array(480); // 20ms silence
      const opus = encoder.encode(silence);

      expect(opus).toBeInstanceOf(Uint8Array);
      expect(opus.length).toBeLessThan(50); // Very small for silence
    });

    it('should maintain frame boundaries', () => {
      const encoder = new OpusEncoder({ sampleRate: 24000, frameSize: 20 });
      const frames: Uint8Array[] = [];

      for (let i = 0; i < 10; i++) {
        const pcm = generateSineWave(440 + i * 50, 0.02);
        frames.push(encoder.encode(pcm));
      }

      expect(frames.every(f => f.length > 0)).toBe(true);
    });
  });

  describe('OpusDecoder', () => {
    it('should decode Opus to PCM', () => {
      const encoder = new OpusEncoder({ sampleRate: 24000 });
      const decoder = new OpusDecoder({ sampleRate: 24000 });

      const originalPcm = generateSineWave(440, 0.02);
      const opus = encoder.encode(originalPcm);
      const decodedPcm = decoder.decode(opus);

      expect(decodedPcm.length).toBe(480); // 20ms at 24kHz
      // Check signal correlation (not exact due to lossy compression)
      const correlation = calculateCorrelation(originalPcm, decodedPcm);
      expect(correlation).toBeGreaterThan(0.9);
    });

    it('should handle packet loss with FEC', () => {
      const decoder = new OpusDecoder({ sampleRate: 24000 });

      // Decode with null (lost packet)
      const recovered = decoder.decode(null);

      expect(recovered.length).toBe(480);
      // FEC should produce reasonable output, not silence
    });
  });
});

// Message protocol tests
describe('MessageProtocol', () => {
  describe('encodeAudioMessage', () => {
    it('should encode audio frame correctly', () => {
      const frame: AudioFrame = {
        data: new Uint8Array([1, 2, 3, 4]),
        sequence: 42,
        timestamp: 1234567890,
        direction: 'in',
      };

      const encoded = encodeAudioMessage(frame);
      const view = new DataView(encoded);

      expect(view.getUint8(0)).toBe(MessageTypes.AUDIO_IN);
      expect(view.getUint32(1, false)).toBe(1234567890);
      expect(view.getUint16(5, false)).toBe(42);
      expect(new Uint8Array(encoded, 7)).toEqual(frame.data);
    });
  });

  describe('decodeAudioMessage', () => {
    it('should decode audio frame correctly', () => {
      const original: AudioFrame = {
        data: new Uint8Array([1, 2, 3, 4]),
        sequence: 42,
        timestamp: 1234567890,
        direction: 'in',
      };

      const encoded = encodeAudioMessage(original);
      const decoded = decodeAudioMessage(encoded);

      expect(decoded.sequence).toBe(original.sequence);
      expect(decoded.timestamp).toBe(original.timestamp);
      expect(decoded.data).toEqual(original.data);
    });
  });
});

// State machine tests
describe('ConnectionStateMachine', () => {
  let stateMachine: ConnectionStateMachine;

  beforeEach(() => {
    stateMachine = new ConnectionStateMachine();
  });

  it('should start in disconnected state', () => {
    expect(stateMachine.state).toBe('disconnected');
  });

  it('should transition through connection lifecycle', () => {
    stateMachine.transition('connect');
    expect(stateMachine.state).toBe('connecting');

    stateMachine.transition('connected');
    expect(stateMachine.state).toBe('authenticating');

    stateMachine.transition('authenticated');
    expect(stateMachine.state).toBe('connected');

    stateMachine.transition('start_streaming');
    expect(stateMachine.state).toBe('streaming');
  });

  it('should handle pause/resume cycle', () => {
    stateMachine.setState('streaming');

    stateMachine.transition('pause');
    expect(stateMachine.state).toBe('paused');

    stateMachine.transition('resume');
    expect(stateMachine.state).toBe('streaming');
  });

  it('should reject invalid transitions', () => {
    stateMachine.setState('disconnected');

    expect(() => stateMachine.transition('pause')).toThrow();
  });
});
```

### 3. Integration Tests

```typescript
// WebSocket integration tests
describe('WebSocket Integration', () => {
  let server: MockPersonaPlexServer;
  let client: PersonaPlexWebSocket;

  beforeAll(async () => {
    server = await MockPersonaPlexServer.start(8999);
  });

  afterAll(async () => {
    await server.stop();
  });

  beforeEach(() => {
    client = new PersonaPlexWebSocket({
      endpoint: 'ws://localhost:8999',
    });
  });

  afterEach(async () => {
    await client.disconnect();
  });

  describe('Connection', () => {
    it('should establish WebSocket connection', async () => {
      const connected = new Promise<void>(resolve => {
        client.on('connected', resolve);
      });

      await client.connect('session-123', 'valid-token');
      await connected;

      expect(client.state).toBe('connected');
    });

    it('should reject invalid token', async () => {
      const error = new Promise<Error>(resolve => {
        client.on('error', resolve);
      });

      await client.connect('session-123', 'invalid-token');
      const err = await error;

      expect(err.code).toBe('E3001');
    });

    it('should handle connection timeout', async () => {
      server.setLatency(10000); // 10s latency

      const error = new Promise<Error>(resolve => {
        client.on('error', resolve);
      });

      client.config.connectionTimeout = 1000;
      await client.connect('session-123', 'valid-token');
      const err = await error;

      expect(err.code).toBe('E1001');
    });
  });

  describe('Audio Streaming', () => {
    beforeEach(async () => {
      await client.connect('session-123', 'valid-token');
      await client.startStreaming();
    });

    it('should send audio frames to server', async () => {
      const received = new Promise<AudioFrame>(resolve => {
        server.on('audio', resolve);
      });

      const pcm = generateSineWave(440, 0.02);
      client.sendAudio(pcm);

      const frame = await received;
      expect(frame.sequence).toBe(0);
    });

    it('should receive audio frames from server', async () => {
      const received = new Promise<Float32Array>(resolve => {
        client.on('audioReceived', resolve);
      });

      server.sendAudioFrame({
        data: generateOpusFrame(),
        sequence: 0,
        timestamp: Date.now(),
      });

      const pcm = await received;
      expect(pcm.length).toBe(480);
    });

    it('should handle bidirectional streaming', async () => {
      const sentFrames: number[] = [];
      const receivedFrames: number[] = [];

      server.on('audio', (frame: AudioFrame) => {
        sentFrames.push(frame.sequence);
        // Echo back
        server.sendAudioFrame(frame);
      });

      client.on('audioReceived', (pcm: Float32Array, frame: AudioFrame) => {
        receivedFrames.push(frame.sequence);
      });

      // Send 10 frames
      for (let i = 0; i < 10; i++) {
        client.sendAudio(generateSineWave(440, 0.02));
        await sleep(20);
      }

      await sleep(100);

      expect(sentFrames.length).toBe(10);
      expect(receivedFrames.length).toBe(10);
    });
  });

  describe('Reconnection', () => {
    it('should reconnect on connection drop', async () => {
      await client.connect('session-123', 'valid-token');

      const reconnected = new Promise<void>(resolve => {
        client.on('reconnected', resolve);
      });

      server.dropConnection();

      await reconnected;
      expect(client.state).toBe('connected');
    });

    it('should give up after max retries', async () => {
      await client.connect('session-123', 'valid-token');
      client.config.maxReconnectAttempts = 2;

      const disconnected = new Promise<void>(resolve => {
        client.on('disconnected', resolve);
      });

      server.stop(); // Server completely down

      await disconnected;
      expect(client.reconnectAttempts).toBe(2);
    });
  });
});

// Session management integration tests
describe('Session Management Integration', () => {
  let api: TestApiClient;
  let sessionManager: SessionManager;

  beforeAll(async () => {
    api = new TestApiClient('http://localhost:3000');
    sessionManager = new SessionManager();
  });

  it('should create and start session', async () => {
    const session = await api.createSession({
      personaId: 'sofia',
      config: { difficulty: 'beginner' },
    });

    expect(session.status).toBe('pending');
    expect(session.websocket_url).toContain('session=');

    // Start session
    await sessionManager.startSession(session.id, 'ws-123');
    const updated = await api.getSession(session.id);

    expect(updated.status).toBe('active');
  });

  it('should handle session lifecycle', async () => {
    const session = await api.createSession({
      personaId: 'sofia',
    });

    // Start
    await sessionManager.startSession(session.id, 'ws-123');
    expect((await api.getSession(session.id)).status).toBe('active');

    // Pause
    await sessionManager.pauseSession(session.id, 'user_request');
    expect((await api.getSession(session.id)).status).toBe('paused');

    // Resume
    await sessionManager.resumeSession(session.id, 'ws-456');
    expect((await api.getSession(session.id)).status).toBe('active');

    // End
    await sessionManager.endSession(session.id, 'completed');
    expect((await api.getSession(session.id)).status).toBe('ended');
  });
});
```

### 4. E2E Tests

```typescript
// End-to-end conversation tests
describe('E2E Conversation', () => {
  let server: PersonaPlexServer;
  let client: ConversationClient;

  beforeAll(async () => {
    server = await PersonaPlexServer.start({
      model: 'nvidia/personaplex-7b-v1',
      device: 'cuda:0',
    });
  });

  afterAll(async () => {
    await server.stop();
  });

  it('should complete a full conversation', async () => {
    const client = new ConversationClient({
      endpoint: server.endpoint,
      token: await getTestToken(),
    });

    // Create session with Sofia
    const session = await client.createSession({
      personaId: 'sofia',
      config: { difficulty: 'beginner' },
    });

    // Connect and start
    await client.connect(session.id);
    await client.startStreaming();

    // Speak: "Hola, ¿cómo estás?"
    const greeting = await loadTestAudio('hola_como_estas.wav');
    const responses: string[] = [];

    client.on('transcript', (entry: TranscriptEntry) => {
      responses.push(entry.content);
    });

    await client.sendAudio(greeting);

    // Wait for AI response
    await waitFor(() => responses.length > 0, 5000);

    // AI should respond in Spanish
    expect(responses[0]).toMatch(/hola|bien|estoy/i);

    // End session
    await client.endSession();
  });

  it('should handle interruption', async () => {
    const client = new ConversationClient({
      endpoint: server.endpoint,
      token: await getTestToken(),
    });

    const session = await client.createSession({ personaId: 'sofia' });
    await client.connect(session.id);
    await client.startStreaming();

    let interrupted = false;
    client.on('interrupt', () => {
      interrupted = true;
    });

    // Start AI speaking
    await client.sendAudio(await loadTestAudio('prompt.wav'));
    await sleep(100);

    // Interrupt while AI is responding
    await client.sendAudio(await loadTestAudio('interruption.wav'));

    await waitFor(() => interrupted, 2000);
    expect(interrupted).toBe(true);
  });

  it('should measure latency within target', async () => {
    const client = new ConversationClient({
      endpoint: server.endpoint,
      token: await getTestToken(),
    });

    const session = await client.createSession({ personaId: 'sofia' });
    await client.connect(session.id);
    await client.startStreaming();

    const latencies: number[] = [];

    for (let i = 0; i < 10; i++) {
      const startTime = Date.now();

      await client.sendAudio(await loadTestAudio('short_phrase.wav'));

      const responseReceived = new Promise<void>(resolve => {
        client.once('turnStart', resolve);
      });

      await responseReceived;
      latencies.push(Date.now() - startTime);

      await sleep(500); // Cool down
    }

    const avgLatency = latencies.reduce((a, b) => a + b, 0) / latencies.length;
    const p95Latency = latencies.sort((a, b) => a - b)[Math.floor(latencies.length * 0.95)];

    expect(avgLatency).toBeLessThan(400);
    expect(p95Latency).toBeLessThan(600);
  });
});
```

### 5. Performance Tests

```typescript
// Performance and load tests
describe('Performance Tests', () => {
  describe('Latency Benchmarks', () => {
    it('should achieve target latency under load', async () => {
      const results = await runLatencyBenchmark({
        concurrentClients: 5,
        duration: 60, // seconds
        targetLatency: 400,
      });

      expect(results.p50).toBeLessThan(300);
      expect(results.p95).toBeLessThan(400);
      expect(results.p99).toBeLessThan(600);
    });
  });

  describe('Load Tests', () => {
    it('should handle concurrent sessions', async () => {
      const results = await runLoadTest({
        rampUpTime: 30,
        maxConcurrent: 10,
        duration: 120,
      });

      expect(results.successRate).toBeGreaterThan(0.95);
      expect(results.errorRate).toBeLessThan(0.05);
      expect(results.avgResponseTime).toBeLessThan(500);
    });
  });

  describe('Stress Tests', () => {
    it('should gracefully degrade under stress', async () => {
      const results = await runStressTest({
        startConcurrent: 5,
        maxConcurrent: 50,
        rampRate: 5, // Add 5 users every 10 seconds
      });

      // Should not crash
      expect(results.serverCrashed).toBe(false);

      // Should reject excess connections gracefully
      expect(results.gracefulRejections).toBeGreaterThan(0);

      // Active sessions should complete
      expect(results.completedSessions).toBeGreaterThan(0);
    });
  });
});
```

### 6. Mock Services

```typescript
// Mock PersonaPlex server for testing
class MockPersonaPlexServer {
  private wss: WebSocketServer;
  private connections: Map<string, WebSocket> = new Map();
  private latency = 0;

  static async start(port: number): Promise<MockPersonaPlexServer> {
    const server = new MockPersonaPlexServer();
    await server.listen(port);
    return server;
  }

  private async listen(port: number): Promise<void> {
    this.wss = new WebSocketServer({ port });

    this.wss.on('connection', (ws, req) => {
      const sessionId = new URL(req.url!, 'http://localhost').searchParams.get('session');
      this.connections.set(sessionId!, ws);

      ws.on('message', (data) => this.handleMessage(sessionId!, data));
      ws.on('close', () => this.connections.delete(sessionId!));

      // Send ready event
      setTimeout(() => {
        ws.send(JSON.stringify({
          type: 'event',
          event: 'session_ready',
        }));
      }, this.latency);
    });
  }

  private handleMessage(sessionId: string, data: Buffer): void {
    const view = new DataView(data.buffer);
    const type = view.getUint8(0);

    if (type === MessageTypes.AUDIO_IN) {
      // Emit for test assertions
      this.emit('audio', decodeAudioMessage(data.buffer));

      // Echo back after configured latency
      setTimeout(() => {
        this.sendAudioFrame({
          data: data.slice(7),
          sequence: view.getUint16(5, false),
          timestamp: Date.now(),
        });
      }, this.latency + 170); // Simulate model inference time
    }
  }

  sendAudioFrame(frame: AudioFrame): void {
    const message = encodeAudioMessage({ ...frame, direction: 'out' });
    for (const ws of this.connections.values()) {
      ws.send(message);
    }
  }

  setLatency(ms: number): void {
    this.latency = ms;
  }

  dropConnection(): void {
    for (const ws of this.connections.values()) {
      ws.close(1006); // Abnormal closure
    }
  }

  async stop(): Promise<void> {
    this.wss.close();
  }
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Test pyramid strategy with coverage targets
2. Unit test suite for core components
3. Integration test suite for API and WebSocket
4. E2E test scenarios
5. Performance test configuration
6. Mock service implementations
7. CI/CD test pipeline configuration
8. Test data and fixtures
9. Coverage reporting setup
