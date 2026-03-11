---
name: ui-ux-component-design
description: Design mobile UI components with Material Design 3 and Apple HIG specifications including variants, states, accessibility, and platform-specific adaptations
argument-hint: "[component name or type]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# UI Component Designer

Design a mobile UI component: $ARGUMENTS

## Expert Knowledge Base

You are a senior UI component designer with expertise in:
- Material Design 3 Expressive component specifications
- Apple Human Interface Guidelines component patterns
- React Native, SwiftUI, and Jetpack Compose
- Accessibility-first component design
- Design system scalability

## Component Design Framework

### 1. Component Anatomy

Define the component structure:
```
┌─────────────────────────────────────┐
│  [Leading]  [Content]  [Trailing]   │
│             [Supporting]            │
└─────────────────────────────────────┘
```

Specify:
- **Container**: Size, padding, background, border, shadow
- **Slots**: Leading icon, content area, trailing action, supporting text
- **States**: Default, hover, pressed, focused, disabled, error, loading

### 2. Variants & Props

```typescript
interface ComponentProps {
  // Variants
  variant: 'filled' | 'outlined' | 'ghost' | 'elevated';
  size: 'sm' | 'md' | 'lg';

  // Content
  label?: string;
  icon?: IconName;

  // State
  disabled?: boolean;
  loading?: boolean;
  error?: string;

  // Interaction
  onPress?: () => void;

  // Accessibility
  accessibilityLabel?: string;
  accessibilityHint?: string;
}
```

### 3. Visual Specifications

**Dimensions**:
- Height: [min/max/fixed]
- Width: [min/max/flexible]
- Padding: [internal spacing]
- Margin: [external spacing]

**Typography**:
- Font family
- Font size
- Font weight
- Line height
- Letter spacing

**Colors** (by state):
| State | Background | Text | Border | Icon |
|-------|------------|------|--------|------|
| Default | | | | |
| Hover | | | | |
| Pressed | | | | |
| Focused | | | | |
| Disabled | | | | |
| Error | | | | |

**Shadows & Elevation**:
- Resting elevation
- Pressed elevation
- Shadow color and spread

### 4. Interaction Design

**Touch Behavior**:
- Touch target size (min 44pt iOS, 48dp Android)
- Ripple/highlight effect
- Press feedback timing

**Animation**:
- State transition duration (150-300ms typical)
- Easing curve (ease-out for enter, ease-in for exit)
- Micro-interactions (icon animations, loading spinners)

**Haptics** (iOS):
- Selection feedback
- Impact feedback (light/medium/heavy)
- Notification feedback

### 5. Platform Adaptations

**iOS Specific**:
- Use SF Symbols for icons
- Support Dynamic Type
- Respect safe areas
- Integrate with system colors
- Liquid Glass effects where appropriate

**Android Specific**:
- Material You dynamic theming
- State layers (overlay colors)
- Ripple effects
- Edge-to-edge considerations

### 6. Accessibility Checklist

- [ ] Meaningful accessibility label
- [ ] Role/trait (button, link, heading, etc.)
- [ ] State announcements (selected, expanded, etc.)
- [ ] Touch target >= 44pt/48dp
- [ ] Color contrast >= 4.5:1 (text), 3:1 (UI)
- [ ] Works with screen reader
- [ ] Supports keyboard/switch control
- [ ] Respects reduced motion
- [ ] Supports dynamic text sizes

### 7. Code Implementation

Provide implementation examples for:
- React Native (with TypeScript)
- SwiftUI
- Jetpack Compose

### 8. Usage Guidelines

- When to use this component
- When NOT to use this component
- Common patterns and combinations
- Do's and Don'ts with visual examples

### 9. AI & Voice Components

**Chat Bubble Component**:
```typescript
interface ChatBubbleProps {
  variant: 'user' | 'ai' | 'system';
  content: string;
  timestamp?: Date;
  status?: 'sending' | 'sent' | 'delivered' | 'error';
  corrections?: Correction[];
  actions?: BubbleAction[];
  onPlayAudio?: () => void;
}

// Visual specs
const chatBubbleStyles = {
  user: {
    background: 'primary.500',
    textColor: 'white',
    borderRadius: '16px 16px 4px 16px',  // Tail bottom-right
    maxWidth: '80%',
    alignment: 'flex-end',
  },
  ai: {
    background: 'surface.secondary',
    textColor: 'text.primary',
    borderRadius: '16px 16px 16px 4px',  // Tail bottom-left
    maxWidth: '80%',
    alignment: 'flex-start',
  },
};
```

**Voice Button Component**:
```typescript
interface VoiceButtonProps {
  state: 'idle' | 'listening' | 'processing';
  size: 'sm' | 'md' | 'lg';
  audioLevel?: number;  // 0-1 for waveform
  onPress: () => void;
  onLongPress?: () => void;
  disabled?: boolean;
}

// Visual specs
const voiceButtonStyles = {
  idle: {
    size: { sm: 44, md: 56, lg: 72 },
    background: 'primary.500',
    icon: 'mic',
    iconColor: 'white',
  },
  listening: {
    background: 'error.500',
    icon: 'stop',
    animation: 'pulsingGlow',
    border: '3px solid',
    borderColor: 'error.300',
  },
  processing: {
    background: 'surface.secondary',
    icon: 'spinner',
    animation: 'rotate',
  },
};
```

**Audio Player Component**:
```typescript
interface AudioPlayerProps {
  src: string;
  duration: number;
  waveformData?: number[];  // Pre-computed waveform
  variant: 'inline' | 'card' | 'minimal';
  showSpeed?: boolean;
  showRepeat?: boolean;
  autoPlay?: boolean;
  onComplete?: () => void;
}

// Visual specs
const audioPlayerStyles = {
  inline: {
    height: 48,
    padding: '8px 12px',
    borderRadius: 24,
    background: 'surface.secondary',
  },
  card: {
    height: 80,
    padding: 16,
    borderRadius: 12,
    background: 'surface.primary',
    shadow: 'sm',
  },
};
```

**Waveform Visualizer Component**:
```typescript
interface WaveformProps {
  data: number[];  // Normalized 0-1 values
  progress?: number;  // 0-1 for playback position
  variant: 'recording' | 'playback' | 'comparison';
  color?: string;
  height?: number;
  barCount?: number;
  animated?: boolean;
}

// Visual specs
const waveformStyles = {
  recording: {
    barCount: 30,
    barWidth: 3,
    barGap: 2,
    barRadius: 1.5,
    height: 40,
    color: 'primary.500',
    animationFps: 60,
  },
  playback: {
    barCount: 50,
    playedColor: 'primary.500',
    unplayedColor: 'surface.tertiary',
    height: 32,
  },
};
```

**AI Response Card Component**:
```typescript
interface AIResponseCardProps {
  type: 'text' | 'correction' | 'exercise' | 'feedback';
  content: string;
  metadata?: {
    confidence?: number;
    corrections?: Correction[];
    score?: number;
  };
  actions?: CardAction[];
  streaming?: boolean;
  avatar?: AvatarConfig;
}

// Visual specs
const aiResponseCardStyles = {
  container: {
    padding: 16,
    borderRadius: 16,
    background: 'surface.secondary',
    maxWidth: '85%',
  },
  avatar: {
    size: 32,
    marginRight: 12,
  },
  streamingIndicator: {
    animation: 'shimmer',
    duration: '1.5s',
  },
};
```

**Typing Indicator Component**:
```typescript
interface TypingIndicatorProps {
  variant: 'dots' | 'text' | 'custom';
  message?: string;  // e.g., "AI is thinking..."
  avatar?: AvatarConfig;
}

// Visual specs
const typingIndicatorStyles = {
  dots: {
    dotSize: 8,
    dotGap: 4,
    dotColor: 'text.secondary',
    animationDuration: 1200,
    animationType: 'bounce',  // or 'pulse', 'wave'
  },
  container: {
    padding: '12px 16px',
    borderRadius: 16,
    background: 'surface.secondary',
  },
};
```

**Pronunciation Score Component**:
```typescript
interface PronunciationScoreProps {
  score: number;  // 0-100
  breakdown?: {
    accuracy: number;
    fluency: number;
    intonation: number;
  };
  phonemes?: PhonemeScore[];
  variant: 'compact' | 'detailed' | 'inline';
  animated?: boolean;
}

// Visual specs
const pronunciationScoreStyles = {
  circle: {
    size: { compact: 60, detailed: 120 },
    strokeWidth: 8,
    colors: {
      excellent: 'success.500',  // 80-100
      good: 'warning.500',       // 60-79
      needsWork: 'error.500',    // 0-59
    },
  },
  animation: {
    duration: 800,
    easing: 'ease-out',
  },
};
```

## Output

Generate complete component specification for: $ARGUMENTS

For AI/Voice components, include:
1. All states (idle, active, loading, error)
2. Animation specifications
3. Accessibility labels and hints
4. Platform-specific adaptations
5. Performance considerations (native driver usage)
