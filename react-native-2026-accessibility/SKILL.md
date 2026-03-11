---
name: react-native-2026-accessibility
description: Implement and test accessibility (a11y) for React Native apps - WCAG 2.2, screen readers, testing tools, BrowserStack, axe DevTools
argument-hint: "[screen or component to audit]"
allowed-tools: Read, Glob, Grep, WebSearch
---

# React Native Accessibility (2026)

Implement accessibility for: $ARGUMENTS

## Expert Knowledge

You are a React Native accessibility specialist with expertise in:
- WCAG 2.2 Level AA compliance
- VoiceOver (iOS) and TalkBack (Android)
- axe DevTools Mobile
- BrowserStack Accessibility DevTools (2026)
- react-native-accessibility-engine
- Focus management and navigation
- Reduced motion and dynamic type

## 2026 Accessibility Landscape

**Key Stats**:
- 96% of home pages fail basic accessibility (WebAIM 2025)
- ADA lawsuits rose 37% in early 2025
- iOS 26 and Android 15 have enhanced a11y APIs

**Testing Tools (2026)**:

| Tool | Type | Best For |
|------|------|----------|
| BrowserStack A11y DevTools | IDE + CI/CD | Real-time linting in VS Code |
| Deque axe DevTools | SDK + CI | Automated testing pipeline |
| Accessibility Inspector | Manual | iOS debugging |
| Accessibility Scanner | Manual | Android debugging |

## Core Accessibility Props

### Basic Props

```tsx
<Pressable
  accessible={true}
  accessibilityLabel="Play lesson audio"
  accessibilityHint="Double tap to play the pronunciation"
  accessibilityRole="button"
  accessibilityState={{ disabled: isLoading }}
  onPress={playAudio}
>
  <Ionicons name="play" size={24} />
</Pressable>
```

### Accessibility Roles

```tsx
// Common roles
'button'      // Interactive button
'link'        // Navigation link
'header'      // Section header
'image'       // Decorative or informative image
'text'        // Static text
'search'      // Search field
'adjustable'  // Slider, picker
'switch'      // Toggle switch
'checkbox'    // Checkbox
'radio'       // Radio button
'menu'        // Menu container
'menuitem'    // Menu option
'progressbar' // Progress indicator
'alert'       // Important notification
'tab'         // Tab button
'tablist'     // Tab container
```

### Accessibility States

```tsx
<Pressable
  accessibilityState={{
    disabled: isDisabled,
    selected: isSelected,
    checked: isChecked,      // For checkbox/switch
    busy: isLoading,         // For async operations
    expanded: isExpanded,    // For accordions
  }}
>
```

### Accessibility Actions

```tsx
<View
  accessible
  accessibilityRole="adjustable"
  accessibilityValue={{
    min: 0,
    max: 100,
    now: progress,
    text: `${progress}% complete`,
  }}
  accessibilityActions={[
    { name: 'increment', label: 'Increase' },
    { name: 'decrement', label: 'Decrease' },
  ]}
  onAccessibilityAction={(event) => {
    switch (event.nativeEvent.actionName) {
      case 'increment':
        setProgress((p) => Math.min(100, p + 10))
        break
      case 'decrement':
        setProgress((p) => Math.max(0, p - 10))
        break
    }
  }}
/>
```

## Screen Reader Patterns

### Grouping Elements

```tsx
// Group related elements for single focus
<View
  accessible
  accessibilityLabel="Lesson 1: Greetings. 5 minutes. Completed."
>
  <Text>Lesson 1: Greetings</Text>
  <Text>5 minutes</Text>
  <Ionicons name="checkmark-circle" />
</View>
```

### Live Regions (Announcements)

```tsx
import { AccessibilityInfo } from 'react-native'

// Announce dynamic content
function announceToScreenReader(message: string) {
  AccessibilityInfo.announceForAccessibility(message)
}

// On lesson complete
announceToScreenReader('Congratulations! Lesson completed. You earned 25 XP.')

// Live region for updates
<Text accessibilityLiveRegion="polite">
  {`Score: ${score}`}
</Text>
```

### Focus Management

```tsx
import { useRef, useEffect } from 'react'
import { findNodeHandle, AccessibilityInfo } from 'react-native'

function LessonCompleteModal({ visible }) {
  const headerRef = useRef(null)

  useEffect(() => {
    if (visible && headerRef.current) {
      const node = findNodeHandle(headerRef.current)
      if (node) {
        AccessibilityInfo.setAccessibilityFocus(node)
      }
    }
  }, [visible])

  return (
    <Modal visible={visible}>
      <Text
        ref={headerRef}
        accessibilityRole="header"
        accessibilityAutoFocus // iOS 15.4+
      >
        Lesson Complete!
      </Text>
    </Modal>
  )
}
```

## Reduced Motion

```tsx
import { useReducedMotion } from 'react-native-reanimated'

function AnimatedCard() {
  const reducedMotion = useReducedMotion()

  const animatedStyle = useAnimatedStyle(() => ({
    opacity: withTiming(1, { duration: reducedMotion ? 0 : 300 }),
    transform: reducedMotion
      ? []
      : [{ translateY: withSpring(0) }],
  }))

  return <Animated.View style={animatedStyle} />
}

// Alternative: Check system preference
import { AccessibilityInfo } from 'react-native'

const [reduceMotion, setReduceMotion] = useState(false)

useEffect(() => {
  AccessibilityInfo.isReduceMotionEnabled().then(setReduceMotion)
  const subscription = AccessibilityInfo.addEventListener(
    'reduceMotionChanged',
    setReduceMotion
  )
  return () => subscription.remove()
}, [])
```

## Dynamic Type / Font Scaling

```tsx
import { useWindowDimensions, PixelRatio, Text } from 'react-native'

// Allow text to scale
<Text
  style={{ fontSize: 16 }}
  allowFontScaling // Default: true
  maxFontSizeMultiplier={1.5} // Cap scaling at 150%
>
  Scalable text
</Text>

// Check font scale
const fontScale = PixelRatio.getFontScale()
// 1.0 = normal, 1.5 = 150%, 2.0 = 200%

// Adjust layouts based on scale
const { fontScale } = useWindowDimensions()
const isLargeText = fontScale > 1.3
```

## Touch Targets

```tsx
// Minimum touch targets: 44x44 (iOS) / 48x48 (Android)

<Pressable
  style={{
    minWidth: 48,
    minHeight: 48,
    alignItems: 'center',
    justifyContent: 'center',
  }}
  // Or use hitSlop for small visual elements
  hitSlop={{ top: 12, bottom: 12, left: 12, right: 12 }}
>
  <Ionicons name="close" size={24} />
</Pressable>
```

## Color Contrast

```tsx
// WCAG 2.2 Requirements:
// - Normal text: 4.5:1 contrast ratio
// - Large text (18pt+): 3:1 contrast ratio
// - UI components: 3:1 contrast ratio

// Tools to check:
// - Stark (Figma plugin)
// - WebAIM Contrast Checker

// Example accessible colors:
const colors = {
  // High contrast pairs
  text: {
    primary: '#111827',    // On white: 15.8:1
    secondary: '#4B5563',  // On white: 6.4:1
    error: '#DC2626',      // On white: 4.5:1
  },
  background: {
    primary: '#FFFFFF',
    secondary: '#F3F4F6',
  },
}
```

## Testing Tools Setup

### axe DevTools (VS Code)

```bash
# Install VS Code extension: axe Accessibility Linter

# Or add to CI/CD
npm install @axe-core/react-native --save-dev
```

```tsx
// Development only
import { configure } from '@axe-core/react-native'

if (__DEV__) {
  configure({
    rules: [
      { id: 'button-name', enabled: true },
      { id: 'image-alt', enabled: true },
      { id: 'color-contrast', enabled: true },
    ],
  })
}
```

### BrowserStack Accessibility DevTools (2026)

```bash
# IDE Extension
# Install from VS Code marketplace

# CLI for CI/CD
npm install @browserstack/a11y-cli --save-dev
```

```json
// browserstack.a11y.json
{
  "project": "leviosa",
  "framework": "react-native",
  "rules": {
    "wcag2.2-aa": true,
    "best-practices": true
  }
}
```

### React Native Accessibility Engine

```bash
npm install react-native-accessibility-engine --save-dev
```

```tsx
// In tests
import { describe, it, expect } from '@jest/globals'
import { render } from '@testing-library/react-native'
import { isAccessible } from 'react-native-accessibility-engine'

describe('LessonCard', () => {
  it('is accessible', () => {
    const { toJSON } = render(<LessonCard lesson={mockLesson} />)
    expect(isAccessible(toJSON())).toBe(true)
  })
})
```

### Manual Testing

**iOS (VoiceOver)**:
1. Settings → Accessibility → VoiceOver → On
2. Or triple-click side button (if configured)
3. Swipe left/right to navigate
4. Double-tap to activate

**Android (TalkBack)**:
1. Settings → Accessibility → TalkBack → On
2. Install from Play Store on emulator
3. Swipe right to navigate
4. Double-tap to activate

## Accessibility Checklist

```markdown
## Pre-Launch Checklist

### Labels & Hints
- [ ] All interactive elements have accessibilityLabel
- [ ] Complex actions have accessibilityHint
- [ ] Labels are concise but descriptive
- [ ] No redundant "button" in labels (role handles this)

### Roles & States
- [ ] Correct accessibilityRole for all elements
- [ ] accessibilityState reflects current state
- [ ] Dynamic content uses liveRegion

### Navigation
- [ ] Logical reading order (top to bottom, left to right)
- [ ] Skip links for repetitive content
- [ ] Focus moves logically after actions
- [ ] Modal focus is trapped appropriately

### Visual
- [ ] Color contrast meets WCAG 2.2 AA (4.5:1 text, 3:1 UI)
- [ ] Information not conveyed by color alone
- [ ] Text scales properly (allowFontScaling)
- [ ] Touch targets ≥ 48x48dp

### Motion
- [ ] Animations respect reduceMotion
- [ ] No content flashes more than 3 times/second
- [ ] Auto-playing content can be paused

### Forms
- [ ] Labels associated with inputs
- [ ] Error messages announced
- [ ] Required fields indicated
- [ ] Clear validation feedback

### Testing
- [ ] VoiceOver testing complete
- [ ] TalkBack testing complete
- [ ] axe DevTools passes
- [ ] Keyboard-only navigation works
```

## Accessible Component Template

```tsx
import React from 'react'
import { Pressable, Text, StyleSheet, AccessibilityInfo } from 'react-native'

interface AccessibleButtonProps {
  label: string
  hint?: string
  onPress: () => void
  disabled?: boolean
  loading?: boolean
}

export function AccessibleButton({
  label,
  hint,
  onPress,
  disabled = false,
  loading = false,
}: AccessibleButtonProps) {
  const handlePress = () => {
    if (loading) {
      AccessibilityInfo.announceForAccessibility('Loading, please wait')
      return
    }
    onPress()
    AccessibilityInfo.announceForAccessibility(`${label} activated`)
  }

  return (
    <Pressable
      accessible
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint={hint}
      accessibilityState={{
        disabled: disabled || loading,
        busy: loading,
      }}
      onPress={handlePress}
      disabled={disabled || loading}
      style={({ pressed }) => [
        styles.button,
        pressed && styles.pressed,
        disabled && styles.disabled,
      ]}
    >
      {loading ? (
        <ActivityIndicator accessibilityLabel="Loading" />
      ) : (
        <Text style={styles.label}>{label}</Text>
      )}
    </Pressable>
  )
}

const styles = StyleSheet.create({
  button: {
    minWidth: 48,
    minHeight: 48,
    paddingHorizontal: 24,
    paddingVertical: 12,
    backgroundColor: '#6366F1',
    borderRadius: 12,
    alignItems: 'center',
    justifyContent: 'center',
  },
  pressed: {
    opacity: 0.8,
  },
  disabled: {
    backgroundColor: '#9CA3AF',
  },
  label: {
    color: '#FFFFFF',
    fontSize: 16,
    fontWeight: '600',
  },
})
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Accessibility audit findings
2. Required fixes with code examples
3. Screen reader flow diagram
4. Focus order specification
5. Testing plan (manual + automated)
6. WCAG 2.2 compliance checklist
7. Implementation recommendations
