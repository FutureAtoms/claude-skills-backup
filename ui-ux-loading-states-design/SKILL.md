---
name: ui-ux-loading-states-design
description: Design loading, empty, and error states for mobile apps including skeleton screens, progress indicators, shimmer effects, pull-to-refresh, button loading states, and platform-specific implementations for iOS and Android
argument-hint: "[screen or component to design loading states for]"
allowed-tools: Read, Glob, Grep
---

# Loading & Empty States Design

Design loading, empty, and error states for: $ARGUMENTS

## Expert Knowledge

You are a loading states design specialist with expertise in:
- Skeleton screen design patterns
- Progress indicator selection
- Empty state messaging and illustration
- Error state recovery flows
- Perceived performance optimization
- React Native loading implementations
- iOS and Android loading patterns

## Loading States Design Principles

### 1. Loading State Hierarchy

**When to Show What**:
```
┌─────────────────────────────────────────────────────┐
│              LOADING STATE TIMING                   │
├─────────────────────────────────────────────────────┤
│                                                     │
│  0-100ms:    No indicator (feels instant)          │
│  100ms-1s:   Subtle indicator (spinner, pulse)     │
│  1s-10s:     Skeleton screen or progress           │
│  10s+:       Progress bar with cancel option       │
│  Timeout:    Error state with retry                │
│                                                     │
│  Rule: Never show spinner for <300ms               │
│        (causes flicker, worse than nothing)        │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Loading State Types**:
```typescript
type LoadingStateType =
  | 'spinner'           // Simple rotation indicator
  | 'skeleton'          // Content placeholder shapes
  | 'shimmer'           // Animated gradient overlay
  | 'progress_bar'      // Determinate progress
  | 'progress_circle'   // Circular determinate
  | 'pull_refresh'      // Pull-to-refresh indicator
  | 'inline'            // Small inline indicator
  | 'fullscreen'        // Blocking full-screen loader
  | 'button'            // Loading state in button
  | 'partial';          // Part of screen loading

interface LoadingConfig {
  type: LoadingStateType;
  delay: number;          // ms before showing
  minDuration: number;    // Minimum display time
  message?: string;
  cancelable: boolean;
  progress?: number;      // 0-100 for determinate
}
```

### 2. Skeleton Screen Design

**Skeleton Anatomy**:
```
Content Card Skeleton:
┌─────────────────────────────────────┐
│  ┌────┐  ████████████████          │
│  │    │  ████████████              │
│  │    │                            │
│  └────┘  ██████████████████████    │
│          ████████████████          │
│                                     │
│  ████████  ████████  ████████      │
└─────────────────────────────────────┘

List Item Skeleton:
┌─────────────────────────────────────┐
│  ○  ████████████████  ████         │
│     ██████████████                  │
├─────────────────────────────────────┤
│  ○  ████████████████  ████         │
│     ██████████████                  │
├─────────────────────────────────────┤
│  ○  ████████████████  ████         │
│     ██████████████                  │
└─────────────────────────────────────┘
```

**Skeleton Specifications**:
```typescript
const skeletonStyles = {
  // Shape colors
  colors: {
    light: {
      base: '#E0E0E0',
      highlight: '#F5F5F5',
    },
    dark: {
      base: '#2A2A2A',
      highlight: '#3A3A3A',
    },
  },

  // Shape properties
  shapes: {
    text: { height: 16, borderRadius: 4 },
    title: { height: 24, borderRadius: 4 },
    avatar: { size: 40, borderRadius: 20 },
    thumbnail: { size: 80, borderRadius: 8 },
    button: { height: 44, borderRadius: 8 },
  },

  // Animation
  shimmer: {
    duration: 1500,      // ms
    direction: 'ltr',    // left to right
    angle: -20,          // degrees
  },
};
```

**Shimmer Animation**:
```
Shimmer Effect:
┌─────────────────────────────────────┐
│  ████████████████████████████████  │
│     ↑                               │
│  Gradient sweeps left to right      │
│  Duration: 1.5s, Loop: infinite     │
│                                     │
│  Gradient: transparent → white →    │
│            transparent (10% opacity)│
└─────────────────────────────────────┘

React Native Implementation:
- Use react-native-skeleton-placeholder
- Or LinearGradient with Animated translateX
- Native driver for 60fps
```

### 3. Progress Indicators

**Indeterminate (Unknown Duration)**:
```
Spinner:
┌─────────────────────────────────────┐
│                                     │
│              ◠                      │
│            ◜   ◝                    │
│           (  ●  )   Rotating        │
│            ◟   ◞    360°/1s         │
│              ◡                      │
│                                     │
│         Loading...                  │
└─────────────────────────────────────┘

Specs:
├── Size: 24dp (small), 40dp (medium), 56dp (large)
├── Stroke: 3dp
├── Color: Primary brand color
├── Animation: 1s rotation, ease-in-out
└── Label: Optional, below spinner
```

**Determinate (Known Progress)**:
```
Progress Bar:
┌─────────────────────────────────────┐
│                                     │
│  Uploading photo...                 │
│  ████████████████░░░░░░░░░  67%    │
│                                     │
│  [Cancel]                           │
└─────────────────────────────────────┘

Specs:
├── Height: 4dp (thin), 8dp (standard)
├── Border radius: Half of height
├── Track color: Surface/secondary
├── Fill color: Primary
├── Animation: Smooth fill (300ms ease-out)
└── Show percentage for uploads/downloads
```

**Circular Progress**:
```
        ╭──────────╮
       ╱     67%    ╲
      │   Uploading  │
      │              │
       ╲            ╱
        ╰──────────╯
     [████████░░░░░░]
        ← Ring fills clockwise

Specs:
├── Stroke width: 4-8dp
├── Start position: 12 o'clock
├── Direction: Clockwise
├── Background: Track color at 20% opacity
└── Center: Percentage or icon
```

### 4. Empty States

**Empty State Anatomy**:
```
┌─────────────────────────────────────┐
│                                     │
│         [Illustration]              │
│            📭                       │
│                                     │
│        No messages yet              │
│                                     │
│   Start a conversation with your    │
│   AI tutor to practice speaking     │
│                                     │
│  ┌─────────────────────────────┐    │
│  │   Start Conversation        │    │
│  └─────────────────────────────┘    │
│                                     │
└─────────────────────────────────────┘

Components:
├── Illustration: 120-200dp, centered
├── Title: Bold, 20-24sp
├── Description: Regular, 14-16sp, secondary color
├── CTA: Primary button (optional)
└── Max width: 280dp for text
```

**Empty State Types**:
```typescript
type EmptyStateType =
  | 'first_use'      // No data yet, guide user
  | 'no_results'     // Search/filter returned nothing
  | 'cleared'        // User cleared all items
  | 'completed'      // All tasks done
  | 'error'          // Failed to load
  | 'offline'        // No connection
  | 'permission';    // Need permission to show

const emptyStateMessages = {
  first_use: {
    title: "No lessons yet",
    description: "Start your first lesson to begin learning",
    cta: "Start Learning",
    illustration: "empty_lessons",
  },
  no_results: {
    title: "No results found",
    description: "Try adjusting your search or filters",
    cta: "Clear Filters",
    illustration: "search_empty",
  },
  completed: {
    title: "All done! 🎉",
    description: "You've completed all your reviews for today",
    cta: "Practice More",
    illustration: "celebration",
  },
};
```

### 5. Error States

**Error State Design**:
```
Inline Error:
┌─────────────────────────────────────┐
│  ⚠️ Couldn't load vocabulary        │
│     [Tap to retry]                  │
└─────────────────────────────────────┘

Card Error:
┌─────────────────────────────────────┐
│                                     │
│              ⚠️                     │
│                                     │
│      Something went wrong           │
│                                     │
│   We couldn't load your lessons.    │
│   Please check your connection.     │
│                                     │
│  [Retry]           [Go Back]        │
│                                     │
└─────────────────────────────────────┘

Full Screen Error:
┌─────────────────────────────────────┐
│                                     │
│         [Error Illustration]        │
│              😵                     │
│                                     │
│         Oops! Something             │
│         went wrong                  │
│                                     │
│   Error code: 500                   │
│                                     │
│   ┌─────────────────────────────┐   │
│   │      Try Again              │   │
│   └─────────────────────────────┘   │
│                                     │
│         Contact Support             │
│                                     │
└─────────────────────────────────────┘
```

**Error Recovery Patterns**:
```typescript
interface ErrorState {
  type: 'network' | 'server' | 'auth' | 'validation' | 'unknown';
  message: string;
  recoveryActions: {
    primary: { label: string; action: () => void };
    secondary?: { label: string; action: () => void };
  };
  retryable: boolean;
  showErrorCode: boolean;
}

const errorPatterns = {
  network: {
    message: "No internet connection",
    recovery: ["Check connection", "Retry"],
    retryable: true,
  },
  server: {
    message: "Server error",
    recovery: ["Retry", "Contact support"],
    retryable: true,
  },
  auth: {
    message: "Session expired",
    recovery: ["Sign in again"],
    retryable: false,
  },
};
```

### 6. Pull-to-Refresh

**Pull-to-Refresh States**:
```
Pulling:
┌─────────────────────────────────────┐
│           ↓ Pull to refresh         │
│  ─────────────────────────────────  │
│                                     │
│  [Content]                          │

Threshold Reached:
┌─────────────────────────────────────┐
│           ↑ Release to refresh      │
│  ─────────────────────────────────  │
│                                     │
│  [Content]                          │

Refreshing:
┌─────────────────────────────────────┐
│              ◠                      │
│            Refreshing...            │
│  ─────────────────────────────────  │
│                                     │
│  [Content]                          │
```

**Specifications**:
```typescript
const pullToRefreshConfig = {
  triggerThreshold: 80,     // dp to trigger
  maxPullDistance: 120,     // dp max stretch
  indicatorSize: 40,        // dp
  snapBackDuration: 300,    // ms
  refreshDuration: 'auto',  // or fixed ms
};
```

### 7. Button Loading States

**Loading Button**:
```
Default:          Loading:           Success:
┌───────────┐    ┌───────────┐     ┌───────────┐
│  Submit   │ →  │    ◠     │  →  │    ✓     │
└───────────┘    └───────────┘     └───────────┘

Specs:
├── Replace text with spinner (same size)
├── Disable button during loading
├── Maintain button width (no layout shift)
├── Optional: Success state (1s) before reset
└── Spinner: 20dp, white or contrasting
```

**Implementation**:
```typescript
interface LoadingButtonProps {
  label: string;
  loading: boolean;
  success?: boolean;
  disabled?: boolean;
  onPress: () => void;
}

// Prevent double-tap during loading
// Show success checkmark briefly
// Maintain minimum loading time (300ms)
```

### 8. Platform-Specific Patterns

**iOS Loading Patterns**:
```
iOS Guidelines:
├── UIActivityIndicatorView for spinners
├── Use .large or .medium style
├── System gray color by default
├── ProgressView for determinate
├── Pull-to-refresh built into ScrollView
├── Skeleton via redacted(reason: .placeholder)
└── Avoid blocking full-screen loaders

SwiftUI:
 ProgressView()
  .progressViewStyle(.circular)

 ProgressView(value: 0.5)
  .progressViewStyle(.linear)
```

**Android Loading Patterns**:
```
Android Guidelines:
├── CircularProgressIndicator (Material 3)
├── LinearProgressIndicator for progress
├── Use proper indeterminate vs determinate
├── SwipeRefreshLayout for pull-to-refresh
├── ShimmerFrameLayout for skeletons
├── ContentLoadingProgressBar (avoids flicker)
└── Snackbar for background loading feedback

Jetpack Compose:
CircularProgressIndicator()

LinearProgressIndicator(
  progress = 0.5f
)
```

### 9. Accessibility

**Loading State Accessibility**:
```
Screen Reader:
├── Announce "Loading" when spinner appears
├── Announce "Loading complete" when done
├── Progress: "50 percent complete"
├── Error: Full error message + actions
└── Empty: Descriptive state + available actions

Implementation:
// iOS
accessibilityLabel = "Loading content"
accessibilityValue = "50%"  // For progress
UIAccessibility.post(notification: .announcement,
                     argument: "Loading complete")

// Android
contentDescription = "Loading content"
stateDescription = "50 percent"
announceForAccessibility("Loading complete")
```

### 10. Performance Guidelines

**Loading Performance**:
```
Optimization:
├── Delay spinner by 300ms (avoid flicker)
├── Minimum display: 500ms (avoid flash)
├── Use native driver for animations
├── Skeleton: Pre-render, lazy mount
├── Cache loading indicators
└── Avoid layout shifts during transitions

React Native:
const MIN_LOADING_TIME = 500;
const LOADING_DELAY = 300;

// Show skeleton after delay, keep for minimum time
useEffect(() => {
  const timeout = setTimeout(() => {
    setShowSkeleton(true);
  }, LOADING_DELAY);
  return () => clearTimeout(timeout);
}, []);
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Loading State Inventory**: All loading scenarios needed
2. **Skeleton Designs**: Shapes matching content layout
3. **Progress Indicators**: Spinner/bar specifications
4. **Empty States**: All empty scenarios with copy
5. **Error States**: Error types with recovery flows
6. **Pull-to-Refresh**: Configuration and behavior
7. **Button States**: Loading states for actions
8. **Platform Specs**: iOS and Android implementations
9. **Accessibility**: Screen reader announcements
10. **Timing Config**: Delays, durations, thresholds
