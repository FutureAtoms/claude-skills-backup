---
name: ui-ux-gesture-interaction-design
description: Design gesture-based interactions including swipe, drag, pinch, edge gestures, and platform-specific patterns
argument-hint: "<screen or feature needing gesture design>"
allowed-tools: Read, Glob, Grep
---

# Gesture Interaction Design

Design gesture-based interactions for: $ARGUMENTS

## Expert Knowledge

You are a gesture interaction design specialist with expertise in:
- Touch gesture patterns and physics
- Swipe, pinch, and drag interactions
- Gesture discoverability
- Platform gesture conventions
- Gesture conflict resolution
- Custom gesture design
- Accessibility alternatives for gestures
- React Native gesture handling

## Gesture Design Principles

### 1. Core Gesture Vocabulary

**Standard Gestures**:
```
┌─────────────────────────────────────────────────────┐
│               GESTURE VOCABULARY                    │
├─────────────────────────────────────────────────────┤
│                                                     │
│  TAP          Single touch, quick release          │
│  ●→○          Primary action, selection            │
│                                                     │
│  DOUBLE TAP   Two quick taps                       │
│  ●●→○         Zoom, quick action                   │
│                                                     │
│  LONG PRESS   Touch and hold (>500ms)              │
│  ●━━━→○       Context menu, drag start             │
│                                                     │
│  SWIPE        Quick directional movement           │
│  ●────→       Navigate, dismiss, reveal actions    │
│                                                     │
│  PAN/DRAG     Touch, move, release                 │
│  ●~~~~→       Move items, scroll, reorder          │
│                                                     │
│  PINCH        Two fingers, move together/apart     │
│  ←●  ●→       Zoom in/out                          │
│                                                     │
│  ROTATE       Two fingers, circular motion         │
│  ↻●  ●↺       Rotate content                       │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Gesture Parameters**:
```typescript
interface GestureConfig {
  // Tap
  tap: {
    maxDuration: 300,      // ms
    maxMovement: 10,       // dp
  };

  // Long Press
  longPress: {
    minDuration: 500,      // ms
    maxMovement: 10,       // dp
  };

  // Swipe
  swipe: {
    minVelocity: 500,      // dp/s
    minDistance: 50,       // dp
    maxDuration: 300,      // ms
  };

  // Pan
  pan: {
    minDistance: 10,       // dp before activating
    activeOffsetX: 20,     // dp horizontal threshold
    activeOffsetY: 20,     // dp vertical threshold
  };
}
```

### 2. Swipe Interactions

**Swipe-to-Reveal Actions**:
```
Default State:
┌─────────────────────────────────────┐
│  📚 Spanish Basics          ●●●○○  │
│     15 min • Beginner              │
└─────────────────────────────────────┘

Swipe Left (Actions):
┌──────────────────────────┬──────────┐
│  📚 Spanish Basics       │ 🗑️ Delete│
│     15 min • Beginner    │          │
└──────────────────────────┴──────────┘

Swipe Right (Primary Action):
┌──────────┬──────────────────────────┐
│ ✓ Done   │  📚 Spanish Basics       │
│          │     15 min • Beginner    │
└──────────┴──────────────────────────┘

Full Swipe (Destructive):
┌─────────────────────────────────────┐
│         🗑️ Delete                   │
│    ← Swipe completes action →       │
└─────────────────────────────────────┘
```

**Swipe Action Specifications**:
```typescript
interface SwipeAction {
  direction: 'left' | 'right';
  type: 'primary' | 'secondary' | 'destructive';
  icon: string;
  label: string;
  color: string;
  threshold: number;       // % of width to trigger
  fullSwipe: boolean;      // Execute on full swipe
  haptic: HapticType;
}

const swipeConfig = {
  // Partial swipe reveals actions
  partialSwipeThreshold: 0.25,  // 25% of width

  // Full swipe triggers action
  fullSwipeThreshold: 0.75,    // 75% of width

  // Visual feedback
  maxRevealWidth: 80,          // dp per action
  snapBackDuration: 200,       // ms

  // Haptics
  revealHaptic: 'light',
  triggerHaptic: 'medium',
};
```

**Swipe-to-Dismiss**:
```
Modal/Card Dismiss:
┌─────────────────────────────────────┐
│  ─────                              │ ← Drag handle
│                                     │
│  Lesson Complete!                   │
│                                     │
│  [Content...]                       │
│                                     │
└─────────────────────────────────────┘
      ↓ Swipe down to dismiss

Physics:
├── Velocity-based: Fast swipe = dismiss
├── Position-based: >50% = dismiss
├── Snap back if not enough
└── Fade out during swipe
```

### 3. Drag Interactions

**Drag to Reorder**:
```
Before:                     During Drag:
┌───────────────────┐      ┌───────────────────┐
│ ≡ Item 1          │      │ ≡ Item 1          │
├───────────────────┤      ├───────────────────┤
│ ≡ Item 2          │      │     [Gap]         │ ← Drop zone
├───────────────────┤      ├───────────────────┤
│ ≡ Item 3          │  ←   │ ≡ Item 3          │
├───────────────────┤      ├───────────────────┤
│ ≡ Item 4          │      │ ≡ Item 4          │
└───────────────────┘      └───────────────────┘
                                    ↑
                           ┌───────────────────┐
                           │ ≡ Item 2          │ Dragging
                           └───────────────────┘
                           (elevated, scaled 1.05)
```

**Drag Specifications**:
```typescript
interface DragConfig {
  // Activation
  activationDelay: 150,      // ms long press to start
  activationDistance: 10,    // dp movement to start

  // Visual feedback
  draggedItemScale: 1.05,
  draggedItemShadow: 'lg',
  draggedItemOpacity: 0.95,
  placeholderOpacity: 0.5,

  // Drop zone
  dropZoneHeight: 'auto',    // Match item height
  insertionIndicator: 'line', // 'line' | 'gap'

  // Haptics
  pickUpHaptic: 'medium',
  moveHaptic: 'light',
  dropHaptic: 'medium',
}
```

**Drag and Drop Between Areas**:
```
┌─────────────────────────────────────┐
│ Available Words                     │
│ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐    │
│ │hablo│ │como │ │tengo│ │ veo │    │
│ └─────┘ └─────┘ └─────┘ └─────┘    │
├─────────────────────────────────────┤
│ Build Sentence:                     │
│ ┌─────────────────────────────┐     │
│ │ Drop words here...          │     │
│ └─────────────────────────────┘     │
└─────────────────────────────────────┘
```

### 4. Pinch & Zoom

**Pinch-to-Zoom**:
```
Image Zoom:
┌─────────────────────────────────────┐
│                                     │
│     ┌───────────────────┐           │
│     │                   │           │
│     │    [Image]        │  ←─── Pinch out
│     │                   │        to zoom in
│     └───────────────────┘           │
│                                     │
│     Double tap to reset            │
└─────────────────────────────────────┘

Specifications:
├── Min scale: 1.0 (original)
├── Max scale: 3.0-5.0
├── Bounce at limits
├── Double-tap: Toggle 1x ↔ 2x
├── Pan when zoomed
└── Pinch gesture recognizer priority
```

### 5. Edge Gestures

**Edge Swipe Patterns**:
```
Left Edge → Navigate Back:
┌─────────────────────────────────────┐
│                                     │
│←                                    │
│←  [Previous screen peeks in]       │
│←                                    │
│                                     │
└─────────────────────────────────────┘

Right Edge → Drawer/Panel:
┌─────────────────────────────────────┐
│                                     │
│                                    →│
│           [Panel slides in]        →│
│                                    →│
│                                     │
└─────────────────────────────────────┘
```

**Edge Gesture Conflicts**:
```typescript
// Handle conflicts with system gestures
const edgeGestureConfig = {
  // iOS: 20pt edge zone for system back
  ios: {
    edgeZone: 20,
    avoidSystemGesture: true,
  },

  // Android: Predictive back gesture
  android: {
    predictiveBackEnabled: true,
    edgeSwipeWidth: 24,  // dp
  },

  // Custom edge gestures
  custom: {
    minEdgeDistance: 30,  // dp from edge
    requiresLongSwipe: true,
  },
};
```

### 6. Gesture Discoverability

**Onboarding Hints**:
```
First-Time Hint:
┌─────────────────────────────────────┐
│  📚 Spanish Basics          ●●●○○  │
│     15 min • Beginner              │
│                                     │
│     ←  Swipe for more actions       │
│         [Hand animation →]          │
│                                     │
└─────────────────────────────────────┘

Coach Mark:
┌─────────────────────────────────────┐
│              ┌─────────────────┐    │
│              │ Drag to reorder │    │
│              │ your lessons    │    │
│              └────────┬────────┘    │
│                       ▼             │
│  ≡ Spanish Basics                   │
│                                     │
│  [Got it]                           │
└─────────────────────────────────────┘
```

**Gesture Discovery Timing**:
```typescript
const discoverabilityConfig = {
  // Show hint after
  showHintAfter: {
    firstTimeDelay: 2000,     // ms after screen loads
    idleTime: 5000,           // ms of no interaction
    failedAttempts: 2,        // Failed tap instead of swipe
  },

  // Hide hint after
  hideHintAfter: {
    successfulUse: 1,         // Times gesture used
    explicitDismiss: true,
    timeout: 5000,            // ms
  },

  // Persistence
  rememberDismissal: true,
  maxShowCount: 3,
};
```

### 7. Visual Feedback

**Gesture Feedback**:
```
Touch Down:
├── Highlight/opacity change
├── Scale down (0.98)
├── Haptic feedback

During Gesture:
├── Element follows finger
├── Resistance at boundaries
├── Preview of action result

Gesture Complete:
├── Snap to final position
├── Completion haptic
├── Animation to settled state

Gesture Cancelled:
├── Snap back to origin
├── Cancel animation (fast)
├── No completion haptic
```

**Resistance & Rubber-banding**:
```typescript
// Rubber-band effect at boundaries
const rubberBand = (offset: number, limit: number) => {
  const resistance = 0.55;
  if (offset > limit) {
    return limit + Math.pow(offset - limit, resistance);
  }
  if (offset < -limit) {
    return -limit - Math.pow(-offset - limit, resistance);
  }
  return offset;
};

// Spring physics for snap back
const springConfig = {
  damping: 15,
  stiffness: 150,
  mass: 1,
};
```

### 8. Platform-Specific Gestures

**iOS Gestures**:
```
iOS-Specific:
├── Edge swipe back (system)
├── Force Touch / Haptic Touch (legacy)
├── Shake to undo
├── Three-finger pinch (copy/paste)
├── Two-finger scroll in text
└── Home indicator swipe (avoid)

UIGestureRecognizer:
├── UITapGestureRecognizer
├── UILongPressGestureRecognizer
├── UISwipeGestureRecognizer
├── UIPanGestureRecognizer
├── UIPinchGestureRecognizer
├── UIRotationGestureRecognizer
└── UIScreenEdgePanGestureRecognizer
```

**Android Gestures**:
```
Android-Specific:
├── Predictive back gesture (Android 13+)
├── Edge swipe navigation
├── Three-button vs gesture navigation
├── Split-screen drag
├── Notification shade pull
└── Back button (legacy)

GestureDetector:
├── onDown, onShowPress, onSingleTapUp
├── onScroll, onFling
├── onLongPress
├── onDoubleTap

MotionLayout for gesture-driven animations
```

### 9. Gesture Conflicts & Priority

**Handling Conflicts**:
```typescript
// Gesture priority system
interface GesturePriority {
  gesture: string;
  priority: number;  // Higher = wins
  canCoexist: string[];  // Gestures that can run simultaneously
}

const gesturePriorities = [
  { gesture: 'systemBack', priority: 100, canCoexist: [] },
  { gesture: 'pinchZoom', priority: 80, canCoexist: ['pan'] },
  { gesture: 'swipeAction', priority: 60, canCoexist: [] },
  { gesture: 'scroll', priority: 50, canCoexist: ['tap'] },
  { gesture: 'tap', priority: 40, canCoexist: ['scroll'] },
];

// Simultaneous recognition
const simultaneousGestures = {
  pinchAndPan: true,     // Zoom and move
  tapAndLongPress: false, // Mutually exclusive
  scrollAndSwipe: false,  // Determine by direction
};
```

**Directional Locking**:
```
Horizontal vs Vertical:
├── Detect initial direction (first 10dp)
├── Lock to that axis
├── Prevent accidental scroll during swipe
├── Allow gesture switch on cancel

const directionLock = {
  threshold: 10,           // dp
  lockAfterThreshold: true,
  releaseOnEnd: true,
};
```

### 10. Accessibility Alternatives

**Gesture Alternatives**:
```
Every Gesture Must Have Alternative:

Swipe Actions:
├── Long press → Context menu
├── Edit mode with buttons
└── Accessibility actions

Drag & Drop:
├── Move buttons (up/down arrows)
├── Edit menu with move option
└── VoiceOver rotor actions

Pinch to Zoom:
├── Zoom buttons (+/-)
├── Accessibility zoom
└── Double-tap zoom

Edge Swipe:
├── Back button always visible
├── Close button on modals
└── Navigation via VoiceOver
```

**Accessibility Implementation**:
```typescript
// Always provide alternatives
<SwipeableRow
  accessibilityActions={[
    { name: 'delete', label: 'Delete item' },
    { name: 'markDone', label: 'Mark as complete' },
  ]}
  onAccessibilityAction={(event) => {
    switch (event.nativeEvent.actionName) {
      case 'delete': handleDelete(); break;
      case 'markDone': handleComplete(); break;
    }
  }}
>
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Gesture Inventory**: All gestures needed
2. **Swipe Interactions**: Actions, thresholds, physics
3. **Drag Interactions**: Reorder, drop zones
4. **Pinch/Zoom**: Scale limits, behaviors
5. **Edge Gestures**: Platform-safe implementations
6. **Discoverability**: Hints, timing, coach marks
7. **Visual Feedback**: States, animations, haptics
8. **Platform Specifics**: iOS and Android patterns
9. **Conflict Resolution**: Priority, directional lock
10. **Accessibility**: Alternatives for every gesture
