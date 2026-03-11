---
name: personaplex-performance
description: Optimize PersonaPlex latency, throughput, and resource utilization
argument-hint: "<optimization-target> (e.g., \"reduce inference latency\", \"optimize for mobile\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Performance

Optimize PersonaPlex performance for: $ARGUMENTS

## Expert Knowledge

You are a performance optimization specialist with expertise in:
- Real-time audio system optimization
- GPU inference optimization
- Network latency reduction
- Memory management for ML workloads
- Profiling and benchmarking
- Client-side performance tuning

## Performance Principles

### 1. Latency Budget

```
┌─────────────────────────────────────────────────────────────┐
│                    LATENCY BUDGET                            │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  TOTAL TARGET: <400ms (perceptually real-time)              │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │        USER DEVICE         │       NETWORK          │   │
│  ├─────────────────────────────┼──────────────────────┤   │
│  │  Audio Capture    20ms     │  Upload      50ms     │   │
│  │  Opus Encode      5ms      │                       │   │
│  │                            │                       │   │
│  │  SUBTOTAL:       25ms      │  SUBTOTAL:   50ms     │   │
│  └─────────────────────────────┴──────────────────────┘   │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │              PERSONAPLEX SERVER                      │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │  Server Buffer          10ms                        │   │
│  │  Mimi Encode            15ms                        │   │
│  │  Model Inference        170ms  ◄── LARGEST         │   │
│  │  Mimi Decode            15ms                        │   │
│  │                                                      │   │
│  │  SUBTOTAL:             210ms                        │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │       NETWORK          │        USER DEVICE         │   │
│  ├────────────────────────┼────────────────────────────┤   │
│  │  Download    50ms      │  Opus Decode     5ms      │   │
│  │                        │  Audio Playback  20ms     │   │
│  │                        │                           │   │
│  │  SUBTOTAL:   50ms      │  SUBTOTAL:      25ms      │   │
│  └────────────────────────┴────────────────────────────┘   │
│                                                              │
│  TOTAL:  25 + 50 + 210 + 50 + 25 = 360ms                   │
│  BUFFER: 40ms for variance                                  │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Server-Side Optimizations

```python
# GPU optimization configuration
class PersonaPlexOptimization:
    """Server-side performance optimizations."""

    @staticmethod
    def configure_model(model, config):
        """Apply optimizations to the model."""

        # 1. Mixed precision (bf16)
        if config.precision == 'bf16':
            model = model.to(torch.bfloat16)

        # 2. CUDA optimizations
        torch.backends.cuda.matmul.allow_tf32 = True
        torch.backends.cudnn.allow_tf32 = True
        torch.backends.cudnn.benchmark = True

        # 3. Compile model (PyTorch 2.0+)
        if config.compile:
            model = torch.compile(
                model,
                mode='reduce-overhead',
                fullgraph=True
            )

        # 4. Enable CUDA graphs for inference
        if config.cuda_graphs:
            model = enable_cuda_graphs(model)

        return model

    @staticmethod
    def configure_audio_pipeline(config):
        """Optimize Mimi audio codec."""

        return {
            # Use streaming mode
            'streaming': True,

            # Minimize buffer sizes
            'encoder_buffer_frames': 1,
            'decoder_buffer_frames': 1,

            # Enable hardware acceleration
            'use_cuda_encoder': True,
            'use_cuda_decoder': True,

            # Optimize for latency over throughput
            'latency_mode': True,
        }

    @staticmethod
    def configure_inference(config):
        """Optimize inference settings."""

        return {
            # Batch size (1 for lowest latency)
            'batch_size': 1,

            # KV cache configuration
            'kv_cache_dtype': 'fp16',
            'max_kv_cache_length': 4096,

            # Speculative decoding (if supported)
            'speculative_decoding': config.speculative,
            'draft_model': config.draft_model,

            # Attention optimization
            'flash_attention': True,
            'attention_backend': 'flash_attention_2',
        }
```

### 3. Memory Optimization

```typescript
// Memory management strategies
interface MemoryOptimizationConfig {
  // GPU memory
  gpu: {
    maxVRAM: number;            // Maximum VRAM usage (GB)
    reservedVRAM: number;       // Reserve for system (GB)
    kvCacheLimit: number;       // KV cache limit (tokens)
    enableOffload: boolean;     // CPU offload when needed
  };

  // CPU memory
  cpu: {
    maxRAM: number;             // Maximum RAM usage (GB)
    audioBufferPool: number;    // Pre-allocated audio buffers
    sessionContextLimit: number; // Max context per session
  };

  // Cleanup
  cleanup: {
    sessionTimeout: number;     // Release session memory after (ms)
    gcInterval: number;         // Garbage collection interval
    kvCacheEviction: 'lru' | 'fifo';
  };
}

const memoryConfig: MemoryOptimizationConfig = {
  gpu: {
    maxVRAM: 38,               // Leave 2GB for system
    reservedVRAM: 2,
    kvCacheLimit: 4096,
    enableOffload: true,
  },
  cpu: {
    maxRAM: 32,
    audioBufferPool: 100,       // Pre-allocate 100 buffers
    sessionContextLimit: 2048,
  },
  cleanup: {
    sessionTimeout: 300000,     // 5 minutes
    gcInterval: 60000,          // 1 minute
    kvCacheEviction: 'lru',
  },
};

// Memory-efficient session management
class MemoryEfficientSessionManager {
  private audioBufferPool: AudioBuffer[];
  private activeContexts: Map<string, SessionContext>;

  constructor(config: MemoryOptimizationConfig) {
    // Pre-allocate audio buffer pool
    this.audioBufferPool = Array(config.cpu.audioBufferPool)
      .fill(null)
      .map(() => new AudioBuffer(480)); // 20ms at 24kHz
  }

  acquireBuffer(): AudioBuffer {
    return this.audioBufferPool.pop() || new AudioBuffer(480);
  }

  releaseBuffer(buffer: AudioBuffer): void {
    buffer.clear();
    if (this.audioBufferPool.length < 100) {
      this.audioBufferPool.push(buffer);
    }
  }

  // Limit context size per session
  updateContext(sessionId: string, entry: ContextEntry): void {
    const context = this.activeContexts.get(sessionId);
    if (!context) return;

    context.entries.push(entry);

    // Evict old entries if over limit
    while (context.tokenCount > memoryConfig.cpu.sessionContextLimit) {
      const removed = context.entries.shift();
      context.tokenCount -= removed.tokens;
    }
  }
}
```

### 4. Network Optimization

```typescript
// Network optimization configuration
interface NetworkOptimizationConfig {
  // WebSocket
  websocket: {
    compression: boolean;        // Per-message compression
    maxFrameSize: number;        // Max WebSocket frame size
    pingInterval: number;        // Keep-alive interval
    binaryType: 'arraybuffer';   // Use ArrayBuffer for audio
  };

  // Audio streaming
  audio: {
    frameDuration: 20;           // 20ms frames (optimal)
    jitterBuffer: number;        // Adaptive: 20-100ms
    fecEnabled: boolean;         // Forward error correction
    redundancy: number;          // Packet redundancy (1-3)
  };

  // Connection
  connection: {
    timeout: number;             // Connection timeout
    reconnectDelay: number;      // Initial reconnect delay
    maxReconnectDelay: number;   // Max reconnect delay
    edgeServer: boolean;         // Use nearest edge server
  };
}

const networkConfig: NetworkOptimizationConfig = {
  websocket: {
    compression: false,          // Don't compress audio (already compressed)
    maxFrameSize: 2048,          // Small frames for low latency
    pingInterval: 10000,         // 10s keep-alive
    binaryType: 'arraybuffer',
  },
  audio: {
    frameDuration: 20,
    jitterBuffer: 40,            // Start at 40ms
    fecEnabled: true,
    redundancy: 2,               // Send each packet twice
  },
  connection: {
    timeout: 5000,
    reconnectDelay: 1000,
    maxReconnectDelay: 30000,
    edgeServer: true,
  },
};

// Adaptive jitter buffer
class AdaptiveJitterBuffer {
  private targetDelay: number;
  private history: number[] = [];

  constructor(initialDelay = 40) {
    this.targetDelay = initialDelay;
  }

  // Adapt based on network conditions
  adapt(metrics: NetworkMetrics): void {
    const { jitter, packetLoss } = metrics;

    // Increase buffer if high jitter or loss
    if (jitter > 20 || packetLoss > 0.02) {
      this.targetDelay = Math.min(this.targetDelay + 10, 100);
    }
    // Decrease buffer if stable
    else if (jitter < 10 && packetLoss < 0.01) {
      this.targetDelay = Math.max(this.targetDelay - 5, 20);
    }
  }

  getTargetDelay(): number {
    return this.targetDelay;
  }
}
```

### 5. Client-Side Optimization

```typescript
// React Native performance optimizations
const clientOptimizations = {
  // Audio capture optimization
  audioCapture: {
    // Use native module for audio capture
    useNativeModule: true,

    // Audio session configuration (iOS)
    iosAudioSession: {
      category: 'playAndRecord',
      mode: 'voiceChat',
      options: ['allowBluetooth', 'defaultToSpeaker'],
    },

    // Audio configuration (Android)
    androidAudioConfig: {
      source: 'VOICE_COMMUNICATION',
      encoding: 'PCM_FLOAT',
      channelConfig: 'MONO',
      sampleRate: 24000,
    },

    // Processing
    enableAEC: true,              // Acoustic echo cancellation
    enableNS: true,               // Noise suppression
    enableAGC: true,              // Automatic gain control
  },

  // UI performance
  ui: {
    // Waveform rendering
    waveformFPS: 30,              // 30 FPS for waveform
    waveformSamples: 64,          // Downsample for rendering

    // Reduce re-renders
    useMemo: true,
    useCallback: true,

    // Offload to native
    useNativeDriver: true,        // For animations
  },

  // Memory
  memory: {
    // Audio buffer limits
    maxBufferedFrames: 50,        // 1 second

    // Transcript limits
    maxTranscriptEntries: 100,

    // Image caching
    avatarCacheSize: 10,
  },
};

// Native audio module (TypeScript interface)
interface NativeAudioModule {
  // Initialize with configuration
  initialize(config: AudioConfig): Promise<void>;

  // Start capture with callback
  startCapture(onFrame: (pcm: Float32Array) => void): Promise<void>;

  // Stop capture
  stopCapture(): Promise<void>;

  // Play audio
  playAudio(pcm: Float32Array): Promise<void>;

  // Get audio metrics
  getMetrics(): Promise<AudioMetrics>;
}

// Optimized waveform component
const OptimizedWaveform = React.memo(({ samples }: { samples: number[] }) => {
  // Downsample for rendering
  const downsampled = useMemo(() => {
    return downsample(samples, 64);
  }, [samples]);

  // Use native driver for animations
  const animatedValues = useRef(
    downsampled.map(() => new Animated.Value(0))
  ).current;

  useEffect(() => {
    Animated.parallel(
      downsampled.map((sample, i) =>
        Animated.timing(animatedValues[i], {
          toValue: sample,
          duration: 50,
          useNativeDriver: true,
        })
      )
    ).start();
  }, [downsampled]);

  return (
    <View style={styles.waveform}>
      {animatedValues.map((value, i) => (
        <Animated.View
          key={i}
          style={[
            styles.bar,
            { transform: [{ scaleY: value }] },
          ]}
        />
      ))}
    </View>
  );
});
```

### 6. Profiling and Monitoring

```typescript
// Performance monitoring
interface PerformanceMetrics {
  // Latency metrics
  latency: {
    e2e: number;            // End-to-end latency
    inference: number;      // Model inference time
    network: number;        // Network round-trip
    audio: number;          // Audio processing
  };

  // Throughput metrics
  throughput: {
    framesPerSecond: number;
    tokensPerSecond: number;
    sessionsActive: number;
  };

  // Resource metrics
  resources: {
    gpuUtilization: number;
    gpuMemory: number;
    cpuUtilization: number;
    ramUsage: number;
  };

  // Quality metrics
  quality: {
    turnTakingSuccess: number;
    interruptionHandling: number;
    audioQuality: number;
  };
}

// Performance profiler
class PerformanceProfiler {
  private metrics: Map<string, number[]> = new Map();

  // Measure latency
  measureLatency(name: string): () => void {
    const start = performance.now();
    return () => {
      const duration = performance.now() - start;
      this.record(name, duration);
    };
  }

  // Record metric
  record(name: string, value: number): void {
    if (!this.metrics.has(name)) {
      this.metrics.set(name, []);
    }
    const values = this.metrics.get(name)!;
    values.push(value);

    // Keep last 1000 samples
    if (values.length > 1000) {
      values.shift();
    }
  }

  // Get statistics
  getStats(name: string): MetricStats {
    const values = this.metrics.get(name) || [];
    if (values.length === 0) {
      return { p50: 0, p95: 0, p99: 0, avg: 0, min: 0, max: 0 };
    }

    const sorted = [...values].sort((a, b) => a - b);
    return {
      p50: sorted[Math.floor(sorted.length * 0.5)],
      p95: sorted[Math.floor(sorted.length * 0.95)],
      p99: sorted[Math.floor(sorted.length * 0.99)],
      avg: values.reduce((a, b) => a + b, 0) / values.length,
      min: sorted[0],
      max: sorted[sorted.length - 1],
    };
  }

  // Export metrics for monitoring
  exportMetrics(): PerformanceMetrics {
    return {
      latency: {
        e2e: this.getStats('e2e_latency').p50,
        inference: this.getStats('inference_latency').p50,
        network: this.getStats('network_latency').p50,
        audio: this.getStats('audio_latency').p50,
      },
      throughput: {
        framesPerSecond: this.getStats('fps').avg,
        tokensPerSecond: this.getStats('tps').avg,
        sessionsActive: this.getStats('sessions').avg,
      },
      resources: {
        gpuUtilization: this.getStats('gpu_util').avg,
        gpuMemory: this.getStats('gpu_mem').avg,
        cpuUtilization: this.getStats('cpu_util').avg,
        ramUsage: this.getStats('ram').avg,
      },
      quality: {
        turnTakingSuccess: this.getStats('turn_success').avg,
        interruptionHandling: this.getStats('interrupt_success').avg,
        audioQuality: this.getStats('audio_quality').avg,
      },
    };
  }
}
```

### 7. Performance Targets

```
┌─────────────────────────────────────────────────────────────┐
│                   PERFORMANCE TARGETS                        │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  METRIC                    TARGET      ACCEPTABLE   ALERT   │
│  ─────────────────────────────────────────────────────────  │
│  E2E Latency (P50)         <350ms      <400ms      >500ms  │
│  E2E Latency (P95)         <500ms      <600ms      >800ms  │
│  Inference Time            <200ms      <250ms      >300ms  │
│  Turn-Taking Success       >94%        >90%        <85%    │
│  Interruption Handling     >90%        >85%        <80%    │
│  GPU Utilization           <85%        <90%        >95%    │
│  GPU Memory                <90%        <95%        >98%    │
│  Session Completion        >95%        >90%        <85%    │
│  Error Rate                <1%         <2%         >5%     │
│  Packet Loss               <2%         <5%         >10%    │
│                                                              │
│  BENCHMARK: FullDuplexBench                                 │
│  - Run after each deployment                                │
│  - Alert if targets not met                                 │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Latency budget breakdown
2. Server-side optimization configuration
3. Memory optimization strategy
4. Network optimization settings
5. Client-side performance patterns
6. Profiling implementation
7. Monitoring dashboard metrics
8. Performance test configuration
9. Alerting thresholds
