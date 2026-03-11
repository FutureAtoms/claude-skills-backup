---
name: ui-ux-animation-motion
description: Design motion and animations for mobile apps including timing, easing curves, micro-interactions, transitions, AI typing indicators, waveforms, and performance-optimized React Native implementations
argument-hint: "[screen or component to design animations for]"
allowed-tools: Read, Glob, Grep
---

# Animation & Motion Design

Design motion and animations for: $ARGUMENTS

## Expert Knowledge

You are a motion design specialist with expertise in:
- Disney's 12 Principles of Animation
- Material Design motion system
- iOS animation guidelines
- Lottie and Rive animations
- Performance-optimized motion
- Accessibility (reduced motion)

## Motion Design Principles

### 1. Purpose-Driven Motion

Every animation must serve one of these purposes:

**Feedback**: Confirms user actions
```
- Button press → ripple/scale
- Toggle → state change
- Pull to refresh → indicator
```

**Orientation**: Shows spatial relationships
```
- Navigation → slide direction
- Hierarchy → parent/child relationship
- Context → where element came from
```

**Guidance**: Directs attention
```
- Onboarding → highlighting features
- Errors → shake/pulse
- New content → subtle entrance
```

**Delight**: Creates emotional connection
```
- Success → celebration
- Achievement → reward animation
- Brand moments → personality
```

### 2. Timing & Duration

**Duration Guidelines**:
| Animation Type | Duration | Notes |
|----------------|----------|-------|
| Micro-interaction | 100-200ms | Button press, toggles |
| State change | 200-300ms | Expanding cards, tabs |
| Screen transition | 300-500ms | Navigation |
| Complex animation | 500-800ms | Onboarding, celebrations |

**Rules**:
- Faster for small elements
- Slower for larger elements
- Never exceed 1 second for UI
- Mobile slightly faster than desktop

### 3. Easing Curves

**Standard Curves**:
```
Linear       ────────────  Only for color/opacity
Ease-Out     ╭────────     Entering elements (decelerate)
Ease-In      ────────╮     Exiting elements (accelerate)
Ease-In-Out  ╭──────╮      Moving elements
Spring       ~~~────       Interactive/playful
```

**Platform Specifics**:

iOS:
```swift
.easeIn       // Acceleration
.easeOut      // Deceleration
.easeInOut    // Both
.spring()     // Natural bounce
.interactiveSpring() // Gesture-driven
```

Android Material:
```kotlin
EmphasizedEasing      // Important transitions
EmphasizedAccelerate  // Exit emphasis
EmphasizedDecelerate  // Enter emphasis
StandardEasing        // Most transitions
LinearEasing          // Color/opacity only
```

### 4. Animation Types

#### Micro-interactions
```
Button States:
- Idle → Pressed: Scale 0.95, 100ms
- Pressed → Released: Scale 1.0, 150ms
- Add ripple effect (Android)
- Add highlight state (iOS)

Toggle/Switch:
- Thumb translation: 200ms ease-out
- Track color: 150ms linear
- Add haptic feedback

Loading Indicators:
- Continuous: Spinning, pulsing
- Determinate: Progress bar fill
- Skeleton: Shimmer effect
```

#### Transitions
```
Navigation:
- Push: Slide from right, 300ms
- Pop: Slide to right, 300ms
- Modal: Slide from bottom, 350ms
- Fade: Crossfade, 200ms

Shared Element:
- Match geometry between screens
- Maintain continuity
- Hero animations
```

#### Content Animations
```
List Items:
- Stagger entrance: 50ms delay each
- Fade + slide up: 200ms
- Max 5-7 items animated

Cards:
- Expand: Scale from tap point
- Collapse: Reverse with acceleration
- Maintain spatial context
```

### 5. Choreography

**Sequencing**:
```
1. Primary action first
2. Secondary elements follow
3. Stagger: 30-50ms between elements
4. Max total duration: 500-700ms
```

**Grouping**:
- Related elements move together
- Containers move before content
- Content animates within container

### 6. Performance Optimization

**GPU-Accelerated Properties** (prefer these):
```css
transform: translate(), scale(), rotate()
opacity
```

**CPU-Heavy Properties** (avoid animating):
```css
width, height
margin, padding
border-radius (if changing)
box-shadow
```

**Best Practices**:
- Use `will-change` sparingly
- Animate at 60fps (16.67ms per frame)
- Use `requestAnimationFrame`
- Test on low-end devices
- Prefer CSS/native over JS animations

### 7. Accessibility

**Reduced Motion**:
```css
@media (prefers-reduced-motion: reduce) {
  /* Disable or simplify animations */
  * {
    animation-duration: 0.01ms !important;
    transition-duration: 0.01ms !important;
  }
}
```

iOS:
```swift
if UIAccessibility.isReduceMotionEnabled {
    // Use fades instead of movement
}
```

Android:
```kotlin
val reduceMotion = Settings.Global.getFloat(
    contentResolver,
    Settings.Global.ANIMATOR_DURATION_SCALE
) == 0f
```

**Guidelines**:
- Replace movement with fades
- Reduce distances
- Eliminate parallax
- Keep essential feedback

### 8. Animation Specifications

**Spec Template**:
```
Animation: [Name]
Trigger: [User action or event]
Elements: [What moves]

Keyframes:
  0%:   { opacity: 0, transform: translateY(20px) }
  100%: { opacity: 1, transform: translateY(0) }

Duration: 200ms
Easing: ease-out
Delay: 0ms

Reduced Motion Alternative:
  Simple fade, 100ms

Notes:
  [Any special considerations]
```

### 9. Tools & Implementation

**Design Tools**:
- Figma Smart Animate
- Principle
- After Effects → Lottie
- Rive

**Development**:
- React Native Reanimated
- SwiftUI animations
- Jetpack Compose animations
- Framer Motion (web)
- Lottie (cross-platform)

### 10. AI & Conversational Animations

**AI Typing Indicators**:
```
Bouncing Dots:
●  ●  ●  →  ●  •  ●  →  ●  ●  •  →  •  ●  ●

Animation Spec:
- 3 dots, 8dp each, 4dp gap
- Bounce height: 6dp
- Duration: 1.2s total loop
- Easing: ease-in-out
- Stagger: 200ms between dots

Implementation:
const bounce = withRepeat(
  withSequence(
    withTiming(-6, { duration: 300 }),
    withTiming(0, { duration: 300 })
  ),
  -1,
  false
);
```

**Streaming Text Reveal**:
```
Character-by-Character:
- Speed: 15-25ms per character
- No easing (linear reveal)
- Cursor blink: 500ms on/off

Word-by-Word:
- Speed: 50-80ms per word
- Fade in: 100ms, opacity 0→1
- Slide up: 4dp translateY
- Stagger: Natural word boundaries

Chunk-Based (Token Streaming):
- Render as chunks arrive
- Smooth append (no layout shift)
- Buffer partial words
```

**Waveform Animations**:
```
Recording Waveform:
┌─────────────────────────────────────┐
│  ▁▂▃▅▇█▇▅▃▂▁▂▃▅▇█▇▅▃▂▁            │
└─────────────────────────────────────┘

Animation Spec:
- 20-40 bars, responsive to audio level
- Update rate: 60fps
- Smoothing: Interpolate between samples
- Height range: 4dp min, 40dp max
- Gradient: Primary color, lighter at peaks

Playback Waveform Progress:
- Pre-rendered static waveform
- Progress fill: Left to right
- Playhead: 4dp circle, moves with time
- Scrub interaction: Haptic feedback
```

**Voice Recording Button**:
```
Idle → Recording Transition:
- Scale: 1.0 → 1.1 (200ms, spring)
- Color: Primary → Red
- Border: Add pulsing glow effect
- Inner icon: Mic → Stop

Pulsing Glow:
- Opacity: 0.3 → 0.6 → 0.3
- Scale: 1.0 → 1.2 → 1.0
- Duration: 1.5s loop
- Easing: ease-in-out
```

**AI Response Card Entrance**:
```
Message Bubble Entrance:
- Opacity: 0 → 1 (200ms)
- TranslateY: 20dp → 0 (300ms)
- Scale: 0.95 → 1.0 (200ms)
- Easing: ease-out

Avatar Animation:
- Slight bounce on new message
- Scale: 1.0 → 1.05 → 1.0 (200ms)
```

### 11. Native Driver Patterns (React Native)

**Always Use Native Driver For**:
```javascript
// ✅ GOOD - Native driver supported
Animated.timing(opacity, {
  toValue: 1,
  duration: 300,
  useNativeDriver: true,  // CRITICAL
}).start();

Animated.spring(translateY, {
  toValue: 0,
  useNativeDriver: true,
}).start();

// Native driver supports:
// - transform (translateX, translateY, scale, rotate)
// - opacity

// ❌ BAD - Cannot use native driver
// - width, height (use scale instead)
// - margin, padding
// - backgroundColor (use opacity overlay)
```

**Reanimated 3 Patterns**:
```typescript
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withSpring,
  withTiming,
  Easing,
} from 'react-native-reanimated';

// Typing indicator with worklets
const TypingIndicator = () => {
  const dot1Y = useSharedValue(0);
  const dot2Y = useSharedValue(0);
  const dot3Y = useSharedValue(0);

  useEffect(() => {
    const bounce = (sv: SharedValue<number>, delay: number) => {
      sv.value = withDelay(
        delay,
        withRepeat(
          withSequence(
            withTiming(-6, { duration: 300 }),
            withTiming(0, { duration: 300 })
          ),
          -1
        )
      );
    };
    bounce(dot1Y, 0);
    bounce(dot2Y, 200);
    bounce(dot3Y, 400);
  }, []);

  // ... animated styles
};
```

**Performance Targets**:
```
60fps Requirements:
├── All animations on UI thread (native driver)
├── No JS thread blocking during animation
├── Avoid layout recalculation
├── Use transform instead of layout props
└── Test on low-end devices

Measurement:
├── Use Flipper/Perf Monitor
├── Target: <16.67ms per frame
├── No dropped frames during scroll
└── Smooth gesture following
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Animation inventory (all animations needed)
2. Timing specifications
3. Easing curves
4. Storyboards/keyframes
5. Reduced motion alternatives
6. Implementation notes
7. Performance considerations
8. **AI animation specs** (typing indicators, streaming text, waveforms)
9. **Native driver implementation patterns**
10. **React Native Reanimated code examples**
