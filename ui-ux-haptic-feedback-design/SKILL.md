---
name: ui-ux-haptic-feedback-design
description: Design haptic feedback patterns for mobile interactions including iOS Taptic Engine and Android vibration
argument-hint: "<app or interaction needing haptic design>"
allowed-tools: Read, Glob, Grep
---

# Haptic Feedback Design

Design haptic feedback patterns for: $ARGUMENTS

## Expert Knowledge

You are a haptic feedback specialist with expertise in:
- Haptic feedback psychology and perception
- iOS Taptic Engine and Core Haptics
- Android VibrationEffect and haptic constants
- Contextual haptic design
- Accessibility considerations for haptics
- Performance optimization
- Haptic patterns for mobile interactions

## Haptic Design Principles

### 1. Haptic Feedback Philosophy

**When to Use Haptics**:
```
┌─────────────────────────────────────────────────────┐
│              HAPTIC USAGE GUIDELINES                │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ✓ USE HAPTICS FOR:                                │
│  ├── Confirming user actions (tap, toggle)         │
│  ├── Success/error feedback                        │
│  ├── Selection changes (picker, slider)            │
│  ├── Reaching boundaries (scroll end)              │
│  ├── Mode changes (edit mode, recording)           │
│  └── Gamification (achievements, streaks)          │
│                                                     │
│  ✗ AVOID HAPTICS FOR:                              │
│  ├── Every single tap                              │
│  ├── Continuous feedback (unless intentional)      │
│  ├── Background events                             │
│  ├── Frequent/repetitive actions                   │
│  └── Without user control to disable               │
│                                                     │
│  RULE: Haptics should enhance, not annoy          │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Haptic Categories**:
```typescript
type HapticCategory =
  | 'selection'       // User made a choice
  | 'impact'          // Collision/tap feedback
  | 'notification'    // Alert the user
  | 'success'         // Positive outcome
  | 'warning'         // Caution
  | 'error'           // Negative outcome
  | 'texture'         // Continuous/scrolling
  | 'custom';         // Complex patterns

interface HapticConfig {
  category: HapticCategory;
  intensity: 'light' | 'medium' | 'heavy';
  sharpness?: number;  // 0-1, iOS only
  duration?: number;   // ms, for custom
  pattern?: number[];  // Custom pattern
}
```

### 2. Standard Haptic Types

**iOS Haptic Types**:
```
UIImpactFeedbackGenerator:
┌─────────────────────────────────────┐
│  Light   │ ·      │ Subtle tap      │
│  Medium  │ ··     │ Standard tap    │
│  Heavy   │ ···    │ Strong thud     │
│  Soft    │ ~      │ Gentle bounce   │
│  Rigid   │ |      │ Sharp click     │
└─────────────────────────────────────┘

UISelectionFeedbackGenerator:
┌─────────────────────────────────────┐
│  Selection │ ·    │ Picker change   │
└─────────────────────────────────────┘

UINotificationFeedbackGenerator:
┌─────────────────────────────────────┐
│  Success │ ·-·   │ Task completed   │
│  Warning │ ·-·-  │ Caution needed   │
│  Error   │ ·-·-· │ Something wrong  │
└─────────────────────────────────────┘
```

**Android Haptic Types**:
```
VibrationEffect (Android 8+):
┌─────────────────────────────────────┐
│  EFFECT_CLICK      │ Standard click │
│  EFFECT_DOUBLE_CLICK│ Double tap    │
│  EFFECT_TICK       │ Subtle tick    │
│  EFFECT_HEAVY_CLICK│ Strong click   │
└─────────────────────────────────────┘

HapticFeedbackConstants:
┌─────────────────────────────────────┐
│  LONG_PRESS        │ Long press     │
│  VIRTUAL_KEY       │ Keyboard tap   │
│  KEYBOARD_TAP      │ Typing         │
│  CLOCK_TICK        │ Picker tick    │
│  CONFIRM           │ Confirmation   │
│  REJECT            │ Rejection      │
└─────────────────────────────────────┘
```

### 3. Haptic Mapping for UI Actions

**Action-to-Haptic Mapping**:
```typescript
const hapticMapping = {
  // Buttons and taps
  button_tap: {
    ios: { type: 'impact', style: 'light' },
    android: { type: 'EFFECT_CLICK' },
  },
  primary_button: {
    ios: { type: 'impact', style: 'medium' },
    android: { type: 'EFFECT_CLICK' },
  },

  // Toggles
  toggle_on: {
    ios: { type: 'impact', style: 'medium' },
    android: { type: 'EFFECT_CLICK' },
  },
  toggle_off: {
    ios: { type: 'impact', style: 'light' },
    android: { type: 'EFFECT_TICK' },
  },

  // Selection
  picker_change: {
    ios: { type: 'selection' },
    android: { type: 'CLOCK_TICK' },
  },
  slider_tick: {
    ios: { type: 'selection' },
    android: { type: 'EFFECT_TICK' },
  },

  // Notifications
  success: {
    ios: { type: 'notification', style: 'success' },
    android: { type: 'CONFIRM' },
  },
  error: {
    ios: { type: 'notification', style: 'error' },
    android: { type: 'REJECT' },
  },
  warning: {
    ios: { type: 'notification', style: 'warning' },
    android: { type: 'EFFECT_DOUBLE_CLICK' },
  },

  // Gestures
  long_press: {
    ios: { type: 'impact', style: 'medium' },
    android: { type: 'LONG_PRESS' },
  },
  swipe_action: {
    ios: { type: 'impact', style: 'light' },
    android: { type: 'EFFECT_TICK' },
  },
  drag_start: {
    ios: { type: 'impact', style: 'medium' },
    android: { type: 'EFFECT_HEAVY_CLICK' },
  },
  drag_drop: {
    ios: { type: 'impact', style: 'heavy' },
    android: { type: 'EFFECT_HEAVY_CLICK' },
  },

  // Boundaries
  scroll_bounce: {
    ios: { type: 'impact', style: 'soft' },
    android: { type: 'EFFECT_TICK' },
  },
  limit_reached: {
    ios: { type: 'notification', style: 'warning' },
    android: { type: 'EFFECT_DOUBLE_CLICK' },
  },
};
```

### 4. Language Learning Specific Haptics

**Learning App Haptics**:
```typescript
const learningHaptics = {
  // Flashcards
  card_flip: {
    ios: { type: 'impact', style: 'light' },
    android: { type: 'EFFECT_TICK' },
  },
  card_swipe_correct: {
    ios: { type: 'notification', style: 'success' },
    android: { type: 'CONFIRM' },
  },
  card_swipe_incorrect: {
    ios: { type: 'notification', style: 'error' },
    android: { type: 'REJECT' },
  },

  // Voice recording
  recording_start: {
    ios: { type: 'impact', style: 'medium' },
    android: { type: 'EFFECT_HEAVY_CLICK' },
  },
  recording_stop: {
    ios: { type: 'impact', style: 'rigid' },
    android: { type: 'EFFECT_CLICK' },
  },

  // Pronunciation feedback
  pronunciation_excellent: {
    ios: { type: 'notification', style: 'success' },
    android: { type: 'CONFIRM' },
  },
  pronunciation_good: {
    ios: { type: 'impact', style: 'light' },
    android: { type: 'EFFECT_TICK' },
  },
  pronunciation_needs_work: {
    ios: { type: 'impact', style: 'soft' },
    android: { type: 'EFFECT_TICK' },
  },

  // Progress
  lesson_complete: {
    ios: { type: 'notification', style: 'success' },
    android: { type: 'CONFIRM' },
    // Plus custom celebration pattern
  },
  streak_milestone: {
    ios: { type: 'notification', style: 'success' },
    android: { type: 'CONFIRM' },
  },
  level_up: {
    ios: 'custom_celebration',  // See custom patterns
    android: 'custom_celebration',
  },
  achievement_unlock: {
    ios: 'custom_achievement',
    android: 'custom_achievement',
  },

  // XP gain
  xp_earned: {
    ios: { type: 'impact', style: 'light' },
    android: { type: 'EFFECT_TICK' },
  },
};
```

### 5. Custom Haptic Patterns

**iOS Core Haptics**:
```swift
// Custom celebration pattern
let celebrationPattern: CHHapticPattern = {
  let events = [
    // Initial burst
    CHHapticEvent(
      eventType: .hapticTransient,
      parameters: [
        CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5),
      ],
      relativeTime: 0
    ),
    // Smaller follow-up
    CHHapticEvent(
      eventType: .hapticTransient,
      parameters: [
        CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.7),
      ],
      relativeTime: 0.1
    ),
    // Final tap
    CHHapticEvent(
      eventType: .hapticTransient,
      parameters: [
        CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.7),
        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5),
      ],
      relativeTime: 0.2
    ),
  ]
  return try! CHHapticPattern(events: events, parameters: [])
}()
```

**Android Custom Vibration**:
```kotlin
// Custom celebration pattern
val celebrationPattern = VibrationEffect.createWaveform(
  longArrayOf(0, 50, 50, 30, 30, 20),  // timings
  intArrayOf(0, 255, 0, 180, 0, 100),   // amplitudes
  -1  // no repeat
)

// Predefined patterns
object HapticPatterns {
  val celebration = longArrayOf(0, 50, 50, 30, 30, 20)
  val achievement = longArrayOf(0, 100, 50, 100)
  val error = longArrayOf(0, 30, 50, 30, 50, 30)
  val heartbeat = longArrayOf(0, 100, 200, 100)
}
```

### 6. Haptic Timing & Coordination

**Synchronization**:
```
RULE: Haptics must be synchronous with visual feedback

Timeline:
0ms    Touch begins
5ms    Haptic fires (iOS)
10ms   Haptic fires (Android)
16ms   Visual update (next frame)

Good:   Haptic + Visual together
Bad:    Haptic delayed from visual
Worse:  Haptic before visual
```

**Coordinating with Animations**:
```typescript
// Trigger haptic at key animation points
const animatedCardFlip = () => {
  // Start animation
  Animated.timing(rotateY, {
    toValue: 1,
    duration: 300,
    useNativeDriver: true,
  }).start();

  // Haptic at midpoint (when card is edge-on)
  setTimeout(() => {
    Haptics.impact(Haptics.ImpactFeedbackStyle.Light);
  }, 150);
};

// Haptic at animation completion
const onAnimationComplete = () => {
  Haptics.notification(Haptics.NotificationFeedbackType.Success);
};
```

### 7. Performance Considerations

**Haptic Performance**:
```typescript
const hapticPerformance = {
  // Preparation
  prepareHaptics: true,           // Pre-warm haptic engine
  preparationTimeout: 1000,       // ms before releasing

  // Throttling
  minInterval: 50,                // ms between haptics
  batchIdentical: true,           // Don't repeat same haptic rapidly

  // Conditions
  respectLowPowerMode: true,      // Skip in low power
  checkHapticSupport: true,       // Verify device capability

  // Cleanup
  releaseOnBackground: true,      // Free resources when backgrounded
};

// iOS preparation
class HapticManager {
  private impactGenerator: UIImpactFeedbackGenerator?

  func prepare() {
    impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    impactGenerator?.prepare()  // Pre-warm
  }

  func impact() {
    impactGenerator?.impactOccurred()
    impactGenerator?.prepare()  // Prepare for next
  }
}
```

### 8. User Control & Settings

**Haptic Settings**:
```
Settings Screen:
┌─────────────────────────────────────┐
│  Sound & Haptics                    │
├─────────────────────────────────────┤
│                                     │
│  HAPTIC FEEDBACK                    │
│  ┌─────────────────────────────────┐│
│  │ Haptic Feedback             [●] ││
│  │ Feel taps and responses         ││
│  ├─────────────────────────────────┤│
│  │ Keyboard Haptics            [●] ││
│  │ Feel typing feedback            ││
│  └─────────────────────────────────┘│
│                                     │
│  INTENSITY                          │
│  ┌─────────────────────────────────┐│
│  │ Light ○━━━━━━━●━━━━━○ Strong   ││
│  └─────────────────────────────────┘│
│                                     │
│  Note: Some devices may not support │
│  all haptic features.               │
│                                     │
└─────────────────────────────────────┘
```

**Settings Implementation**:
```typescript
interface HapticSettings {
  enabled: boolean;
  intensity: 'light' | 'medium' | 'strong';
  keyboardHaptics: boolean;
  systemRespect: boolean;  // Follow system haptic setting
}

const defaultHapticSettings: HapticSettings = {
  enabled: true,
  intensity: 'medium',
  keyboardHaptics: true,
  systemRespect: true,
};

// Check before triggering
const triggerHaptic = (type: HapticType) => {
  if (!settings.haptics.enabled) return;
  if (settings.haptics.systemRespect && !systemHapticsEnabled()) return;

  const intensity = mapIntensity(settings.haptics.intensity);
  Haptics.trigger(type, intensity);
};
```

### 9. Accessibility

**Haptic Accessibility**:
```
Considerations:
├── Never use haptics as ONLY feedback
├── Always pair with visual indication
├── Provide option to disable
├── Respect system accessibility settings
├── Consider users with sensory differences

Implementation:
├── Check UIAccessibility.isReduceMotionEnabled
├── Check system haptic preferences
├── Provide adequate visual feedback
└── Don't overwhelm with frequent haptics
```

### 10. Platform Implementation

**React Native Implementation**:
```typescript
import * as Haptics from 'expo-haptics';
// or
import ReactNativeHapticFeedback from 'react-native-haptic-feedback';

// Expo Haptics
Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);
Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
Haptics.selectionAsync();

// react-native-haptic-feedback
const options = {
  enableVibrateFallback: true,
  ignoreAndroidSystemSettings: false,
};

ReactNativeHapticFeedback.trigger('impactMedium', options);
ReactNativeHapticFeedback.trigger('notificationSuccess', options);
ReactNativeHapticFeedback.trigger('selection', options);

// Custom hook
const useHaptic = () => {
  const settings = useSettings();

  return useCallback((type: HapticType) => {
    if (!settings.haptics.enabled) return;
    Haptics.trigger(type);
  }, [settings.haptics.enabled]);
};
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Haptic Strategy**: When and where to use haptics
2. **Action Mapping**: Haptic type for each interaction
3. **Custom Patterns**: Celebration, achievement, error patterns
4. **Learning-Specific**: Flashcard, recording, feedback haptics
5. **Timing Specs**: Synchronization with animations
6. **Performance Config**: Preparation, throttling, cleanup
7. **User Settings**: Haptic preferences UI
8. **Accessibility**: Fallbacks and considerations
9. **Platform Code**: iOS and Android implementations
10. **Testing Guide**: How to verify haptic quality
