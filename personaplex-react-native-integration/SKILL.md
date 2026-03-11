---
name: personaplex-react-native-integration
description: Integrate PersonaPlex into React Native mobile apps with native audio and WebSocket
argument-hint: "<integration-scope> (e.g., \"full conversation UI\", \"audio streaming module\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# React Native Integration

Integrate PersonaPlex into React Native app: $ARGUMENTS

## Expert Knowledge

You are a React Native integration specialist with expertise in:
- Native module development for audio
- WebSocket handling in React Native
- State management for real-time apps
- Performance optimization for mobile
- Cross-platform audio APIs
- Accessibility for voice interfaces

## Integration Principles

### 1. Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│            REACT NATIVE INTEGRATION ARCHITECTURE             │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  REACT NATIVE APP                                           │
│  ─────────────────                                          │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │                    UI LAYER                          │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐ │   │
│  │  │FullDuplex   │  │PersonaSelect│  │Transcript   │ │   │
│  │  │Conversation │  │             │  │Overlay      │ │   │
│  │  └──────┬──────┘  └─────────────┘  └─────────────┘ │   │
│  └─────────┼────────────────────────────────────────────┘   │
│            │                                                 │
│  ┌─────────▼────────────────────────────────────────────┐   │
│  │                 STATE MANAGEMENT                      │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  │   │
│  │  │Session      │  │Audio        │  │Transcript   │  │   │
│  │  │Store        │  │Store        │  │Store        │  │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘  │   │
│  └──────────────────────────┬───────────────────────────┘   │
│                             │                                │
│  ┌──────────────────────────▼───────────────────────────┐   │
│  │                 SERVICE LAYER                         │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  │   │
│  │  │PersonaPlex  │  │Audio        │  │API          │  │   │
│  │  │Client       │  │Manager      │  │Client       │  │   │
│  │  └──────┬──────┘  └──────┬──────┘  └─────────────┘  │   │
│  └─────────┼────────────────┼───────────────────────────┘   │
│            │                │                                │
│  ┌─────────▼────────────────▼───────────────────────────┐   │
│  │                 NATIVE LAYER                          │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  │   │
│  │  │WebSocket    │  │Audio        │  │Opus         │  │   │
│  │  │(Native)     │  │(Native)     │  │Codec        │  │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘  │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Project Structure

```
src/
├── components/
│   └── personaplex/
│       ├── FullDuplexConversation.tsx
│       ├── DualWaveform.tsx
│       ├── PersonaAvatar.tsx
│       ├── PersonaSelector.tsx
│       ├── InterruptionIndicator.tsx
│       ├── BackchannelBadge.tsx
│       ├── SessionControls.tsx
│       └── TranscriptOverlay.tsx
├── services/
│   ├── personaplex/
│   │   ├── PersonaPlexClient.ts
│   │   ├── AudioManager.ts
│   │   ├── SessionManager.ts
│   │   └── types.ts
│   └── api/
│       └── personaplex.ts
├── stores/
│   ├── sessionStore.ts
│   ├── audioStore.ts
│   └── transcriptStore.ts
├── hooks/
│   ├── usePersonaPlex.ts
│   ├── useAudioStream.ts
│   ├── useSession.ts
│   └── useTranscript.ts
└── native/
    ├── ios/
    │   └── AudioModule.swift
    └── android/
        └── AudioModule.kt
```

### 3. Main Hook Implementation

```typescript
// usePersonaPlex.ts
import { useState, useEffect, useCallback, useRef } from 'react';
import { PersonaPlexClient } from '../services/personaplex/PersonaPlexClient';
import { useSessionStore } from '../stores/sessionStore';
import { useAudioStore } from '../stores/audioStore';
import { useTranscriptStore } from '../stores/transcriptStore';

interface UsePersonaPlexOptions {
  personaId: string;
  difficulty?: 'beginner' | 'intermediate' | 'advanced';
  topic?: string;
  onError?: (error: Error) => void;
}

interface UsePersonaPlexReturn {
  // State
  isConnected: boolean;
  isStreaming: boolean;
  isPaused: boolean;
  isSpeaking: boolean;         // User is speaking
  isAISpeaking: boolean;       // AI is speaking

  // Audio
  userWaveform: number[];
  aiWaveform: number[];

  // Transcript
  transcript: TranscriptEntry[];

  // Actions
  connect: () => Promise<void>;
  disconnect: () => void;
  startStreaming: () => void;
  pause: () => void;
  resume: () => void;
  switchPersona: (personaId: string) => Promise<void>;
}

export function usePersonaPlex(options: UsePersonaPlexOptions): UsePersonaPlexReturn {
  const { personaId, difficulty = 'intermediate', topic, onError } = options;

  // Stores
  const sessionStore = useSessionStore();
  const audioStore = useAudioStore();
  const transcriptStore = useTranscriptStore();

  // Local state
  const [isConnected, setIsConnected] = useState(false);
  const [isStreaming, setIsStreaming] = useState(false);
  const [isPaused, setIsPaused] = useState(false);
  const [isSpeaking, setIsSpeaking] = useState(false);
  const [isAISpeaking, setIsAISpeaking] = useState(false);

  // Refs
  const clientRef = useRef<PersonaPlexClient | null>(null);

  // Initialize client
  useEffect(() => {
    clientRef.current = new PersonaPlexClient({
      onConnected: () => setIsConnected(true),
      onDisconnected: () => {
        setIsConnected(false);
        setIsStreaming(false);
      },
      onAudioReceived: (pcm, frame) => {
        audioStore.addAIAudioFrame(pcm);
      },
      onTurnStart: () => setIsAISpeaking(true),
      onTurnEnd: () => setIsAISpeaking(false),
      onInterrupt: () => setIsAISpeaking(false),
      onTranscript: (entry) => {
        transcriptStore.addEntry(entry);
      },
      onError: (error) => {
        onError?.(error);
      },
    });

    return () => {
      clientRef.current?.disconnect();
    };
  }, []);

  // Connect to session
  const connect = useCallback(async () => {
    try {
      // Create session via API
      const session = await sessionStore.createSession({
        personaId,
        config: { difficulty, topic },
      });

      // Connect WebSocket
      await clientRef.current?.connect(session.id, sessionStore.token);
    } catch (error) {
      onError?.(error as Error);
    }
  }, [personaId, difficulty, topic]);

  // Start streaming
  const startStreaming = useCallback(() => {
    clientRef.current?.startStreaming();
    setIsStreaming(true);
    setIsPaused(false);

    // Start audio capture
    audioStore.startCapture((pcm) => {
      clientRef.current?.sendAudio(pcm);
      setIsSpeaking(detectSpeech(pcm));
    });
  }, []);

  // Pause
  const pause = useCallback(() => {
    clientRef.current?.pause();
    audioStore.stopCapture();
    setIsStreaming(false);
    setIsPaused(true);
  }, []);

  // Resume
  const resume = useCallback(() => {
    clientRef.current?.resume();
    setIsStreaming(true);
    setIsPaused(false);

    audioStore.startCapture((pcm) => {
      clientRef.current?.sendAudio(pcm);
      setIsSpeaking(detectSpeech(pcm));
    });
  }, []);

  // Disconnect
  const disconnect = useCallback(() => {
    clientRef.current?.disconnect();
    audioStore.stopCapture();
    setIsConnected(false);
    setIsStreaming(false);
  }, []);

  // Switch persona
  const switchPersona = useCallback(async (newPersonaId: string) => {
    await clientRef.current?.switchPersona(newPersonaId);
  }, []);

  return {
    isConnected,
    isStreaming,
    isPaused,
    isSpeaking,
    isAISpeaking,
    userWaveform: audioStore.userWaveform,
    aiWaveform: audioStore.aiWaveform,
    transcript: transcriptStore.entries,
    connect,
    disconnect,
    startStreaming,
    pause,
    resume,
    switchPersona,
  };
}
```

### 4. Main Component

```tsx
// FullDuplexConversation.tsx
import React, { useEffect } from 'react';
import {
  View,
  StyleSheet,
  SafeAreaView,
  StatusBar,
} from 'react-native';
import { usePersonaPlex } from '../../hooks/usePersonaPlex';
import { DualWaveform } from './DualWaveform';
import { PersonaAvatar } from './PersonaAvatar';
import { SessionControls } from './SessionControls';
import { TranscriptOverlay } from './TranscriptOverlay';
import { InterruptionIndicator } from './InterruptionIndicator';
import { BackchannelBadge } from './BackchannelBadge';

interface FullDuplexConversationProps {
  personaId: string;
  personaName: string;
  personaAvatar: string;
  difficulty?: 'beginner' | 'intermediate' | 'advanced';
  topic?: string;
  onEnd?: (summary: SessionSummary) => void;
}

export function FullDuplexConversation({
  personaId,
  personaName,
  personaAvatar,
  difficulty,
  topic,
  onEnd,
}: FullDuplexConversationProps) {
  const {
    isConnected,
    isStreaming,
    isPaused,
    isSpeaking,
    isAISpeaking,
    userWaveform,
    aiWaveform,
    transcript,
    connect,
    disconnect,
    startStreaming,
    pause,
    resume,
  } = usePersonaPlex({
    personaId,
    difficulty,
    topic,
    onError: (error) => {
      console.error('PersonaPlex error:', error);
      // Show error toast
    },
  });

  // Auto-connect on mount
  useEffect(() => {
    connect();
    return () => disconnect();
  }, []);

  // Handle end session
  const handleEnd = async () => {
    const summary = await disconnect();
    onEnd?.(summary);
  };

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="light-content" />

      {/* AI Avatar */}
      <View style={styles.avatarSection}>
        <PersonaAvatar
          uri={personaAvatar}
          name={personaName}
          isSpeaking={isAISpeaking}
          size={120}
        />
        <BackchannelBadge visible={isAISpeaking && !isSpeaking} />
      </View>

      {/* Dual Waveform */}
      <View style={styles.waveformSection}>
        <DualWaveform
          userSamples={userWaveform}
          aiSamples={aiWaveform}
          isUserActive={isSpeaking}
          isAIActive={isAISpeaking}
        />
        <InterruptionIndicator
          visible={isSpeaking && isAISpeaking}
        />
      </View>

      {/* Transcript Overlay */}
      <TranscriptOverlay
        entries={transcript}
        visible={transcript.length > 0}
      />

      {/* Controls */}
      <View style={styles.controlsSection}>
        <SessionControls
          isStreaming={isStreaming}
          isPaused={isPaused}
          isConnected={isConnected}
          onStart={startStreaming}
          onPause={pause}
          onResume={resume}
          onEnd={handleEnd}
        />
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#1a1a2e',
  },
  avatarSection: {
    flex: 2,
    justifyContent: 'center',
    alignItems: 'center',
  },
  waveformSection: {
    flex: 1,
    justifyContent: 'center',
    paddingHorizontal: 20,
  },
  controlsSection: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingBottom: 40,
  },
});
```

### 5. Dual Waveform Component

```tsx
// DualWaveform.tsx
import React, { useMemo } from 'react';
import { View, StyleSheet } from 'react-native';
import Animated, {
  useAnimatedStyle,
  withTiming,
  interpolate,
} from 'react-native-reanimated';

interface DualWaveformProps {
  userSamples: number[];
  aiSamples: number[];
  isUserActive: boolean;
  isAIActive: boolean;
}

export function DualWaveform({
  userSamples,
  aiSamples,
  isUserActive,
  isAIActive,
}: DualWaveformProps) {
  // Downsample for rendering
  const userBars = useMemo(
    () => downsample(userSamples, 32),
    [userSamples]
  );
  const aiBars = useMemo(
    () => downsample(aiSamples, 32),
    [aiSamples]
  );

  return (
    <View style={styles.container}>
      {/* AI Waveform (top, pointing down) */}
      <View style={styles.waveformContainer}>
        <Waveform
          samples={aiBars}
          color="#6366f1"
          direction="down"
          isActive={isAIActive}
        />
      </View>

      {/* Divider */}
      <View style={styles.divider} />

      {/* User Waveform (bottom, pointing up) */}
      <View style={styles.waveformContainer}>
        <Waveform
          samples={userBars}
          color="#22c55e"
          direction="up"
          isActive={isUserActive}
        />
      </View>
    </View>
  );
}

interface WaveformProps {
  samples: number[];
  color: string;
  direction: 'up' | 'down';
  isActive: boolean;
}

function Waveform({ samples, color, direction, isActive }: WaveformProps) {
  return (
    <View
      style={[
        styles.waveform,
        direction === 'down' && styles.waveformDown,
      ]}
    >
      {samples.map((sample, index) => (
        <WaveformBar
          key={index}
          height={sample}
          color={color}
          isActive={isActive}
          direction={direction}
        />
      ))}
    </View>
  );
}

interface WaveformBarProps {
  height: number;
  color: string;
  isActive: boolean;
  direction: 'up' | 'down';
}

function WaveformBar({ height, color, isActive, direction }: WaveformBarProps) {
  const animatedStyle = useAnimatedStyle(() => {
    const scale = withTiming(isActive ? height : 0.1, { duration: 50 });

    return {
      transform: [
        { scaleY: interpolate(scale, [0, 1], [0.1, 1]) },
      ],
    };
  });

  return (
    <Animated.View
      style={[
        styles.bar,
        { backgroundColor: color },
        direction === 'down' && styles.barDown,
        animatedStyle,
      ]}
    />
  );
}

const styles = StyleSheet.create({
  container: {
    height: 200,
    justifyContent: 'center',
  },
  waveformContainer: {
    height: 80,
    justifyContent: 'flex-end',
  },
  waveform: {
    flexDirection: 'row',
    alignItems: 'flex-end',
    justifyContent: 'center',
    gap: 2,
    height: '100%',
  },
  waveformDown: {
    alignItems: 'flex-start',
    transform: [{ scaleY: -1 }],
  },
  divider: {
    height: 2,
    backgroundColor: 'rgba(255,255,255,0.2)',
    marginVertical: 10,
  },
  bar: {
    width: 6,
    height: 60,
    borderRadius: 3,
  },
  barDown: {
    transformOrigin: 'top',
  },
});

function downsample(samples: number[], targetLength: number): number[] {
  if (samples.length <= targetLength) {
    return [...samples, ...Array(targetLength - samples.length).fill(0)];
  }

  const result: number[] = [];
  const chunkSize = Math.floor(samples.length / targetLength);

  for (let i = 0; i < targetLength; i++) {
    const start = i * chunkSize;
    const chunk = samples.slice(start, start + chunkSize);
    const avg = chunk.reduce((a, b) => a + b, 0) / chunk.length;
    result.push(avg);
  }

  return result;
}
```

### 6. Session Controls Component

```tsx
// SessionControls.tsx
import React from 'react';
import { View, TouchableOpacity, Text, StyleSheet } from 'react-native';
import Animated, {
  useAnimatedStyle,
  withRepeat,
  withSequence,
  withTiming,
} from 'react-native-reanimated';
import { Mic, MicOff, Phone, Pause, Play } from 'lucide-react-native';

interface SessionControlsProps {
  isStreaming: boolean;
  isPaused: boolean;
  isConnected: boolean;
  onStart: () => void;
  onPause: () => void;
  onResume: () => void;
  onEnd: () => void;
}

export function SessionControls({
  isStreaming,
  isPaused,
  isConnected,
  onStart,
  onPause,
  onResume,
  onEnd,
}: SessionControlsProps) {
  // Pulsing animation for main button when streaming
  const pulseStyle = useAnimatedStyle(() => {
    if (!isStreaming) return {};

    return {
      transform: [
        {
          scale: withRepeat(
            withSequence(
              withTiming(1.05, { duration: 500 }),
              withTiming(1, { duration: 500 })
            ),
            -1,
            true
          ),
        },
      ],
    };
  });

  const renderMainButton = () => {
    if (!isConnected) {
      return (
        <TouchableOpacity
          style={[styles.mainButton, styles.connectingButton]}
          disabled
        >
          <Text style={styles.buttonText}>Connecting...</Text>
        </TouchableOpacity>
      );
    }

    if (!isStreaming && !isPaused) {
      return (
        <TouchableOpacity
          style={[styles.mainButton, styles.startButton]}
          onPress={onStart}
        >
          <Mic size={32} color="#fff" />
          <Text style={styles.buttonText}>Start Talking</Text>
        </TouchableOpacity>
      );
    }

    if (isStreaming) {
      return (
        <Animated.View style={[styles.mainButton, styles.activeButton, pulseStyle]}>
          <TouchableOpacity
            style={styles.buttonInner}
            onPress={onPause}
          >
            <Pause size={32} color="#fff" />
            <Text style={styles.buttonText}>Listening...</Text>
          </TouchableOpacity>
        </Animated.View>
      );
    }

    if (isPaused) {
      return (
        <TouchableOpacity
          style={[styles.mainButton, styles.pausedButton]}
          onPress={onResume}
        >
          <Play size={32} color="#fff" />
          <Text style={styles.buttonText}>Resume</Text>
        </TouchableOpacity>
      );
    }
  };

  return (
    <View style={styles.container}>
      {renderMainButton()}

      {(isStreaming || isPaused) && (
        <TouchableOpacity
          style={styles.endButton}
          onPress={onEnd}
        >
          <Phone size={24} color="#fff" style={{ transform: [{ rotate: '135deg' }] }} />
        </TouchableOpacity>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 20,
  },
  mainButton: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 16,
    paddingHorizontal: 32,
    borderRadius: 50,
    gap: 12,
  },
  buttonInner: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  connectingButton: {
    backgroundColor: '#6b7280',
  },
  startButton: {
    backgroundColor: '#22c55e',
  },
  activeButton: {
    backgroundColor: '#6366f1',
  },
  pausedButton: {
    backgroundColor: '#f59e0b',
  },
  buttonText: {
    color: '#fff',
    fontSize: 18,
    fontWeight: '600',
  },
  endButton: {
    width: 56,
    height: 56,
    borderRadius: 28,
    backgroundColor: '#ef4444',
    justifyContent: 'center',
    alignItems: 'center',
  },
});
```

### 7. Accessibility Considerations

```typescript
// Accessibility for voice conversations
const accessibilityConfig = {
  // Screen reader announcements
  announcements: {
    sessionStarted: 'Conversation started with {personaName}',
    aiSpeaking: '{personaName} is speaking',
    aiFinished: '{personaName} finished speaking. Your turn.',
    interrupted: 'You interrupted {personaName}',
    sessionEnded: 'Conversation ended. Duration: {duration}',
    correction: 'Correction: {original} should be {corrected}',
  },

  // Haptic feedback
  haptics: {
    turnStart: 'light',        // When AI starts speaking
    turnEnd: 'medium',         // When it's user's turn
    interrupt: 'heavy',        // When user interrupts
    correction: 'success',     // When correction is shown
  },

  // Voice over hints
  hints: {
    startButton: 'Double tap to start conversation',
    pauseButton: 'Double tap to pause conversation',
    endButton: 'Double tap to end conversation',
  },
};

// Accessible waveform (provides haptic feedback instead of visual)
function AccessibleWaveform({ samples, isActive }: WaveformProps) {
  const prevIntensity = useRef(0);

  useEffect(() => {
    if (!isActive) return;

    const intensity = samples.reduce((a, b) => a + b, 0) / samples.length;

    // Provide haptic feedback for intensity changes
    if (Math.abs(intensity - prevIntensity.current) > 0.2) {
      Haptics.impactAsync(
        intensity > 0.5
          ? Haptics.ImpactFeedbackStyle.Heavy
          : Haptics.ImpactFeedbackStyle.Light
      );
    }

    prevIntensity.current = intensity;
  }, [samples, isActive]);

  return (
    <View
      accessible
      accessibilityLabel={
        isActive
          ? `Speaking intensity: ${Math.round(samples[0] * 100)}%`
          : 'Silent'
      }
    >
      {/* Visual waveform */}
    </View>
  );
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Project structure and file organization
2. Main hook implementation (usePersonaPlex)
3. Core components (FullDuplexConversation, DualWaveform, etc.)
4. State management setup
5. Native module integration (audio capture)
6. WebSocket client implementation
7. Error handling and recovery
8. Accessibility implementation
9. Performance optimization techniques
