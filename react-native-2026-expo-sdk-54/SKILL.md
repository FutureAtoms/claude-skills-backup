---
name: react-native-2026-expo-sdk-54
description: Expert guide for Expo SDK 54 features, React Native 0.81, React 19.1 - including New Architecture, precompiled XCFrameworks, iOS 26 Liquid Glass, Android 16 edge-to-edge, and migration from SDK 53
argument-hint: "[feature to explore or migration question]"
allowed-tools: Read, Glob, Grep, WebSearch
---

# Expo SDK 54 Expert Guide (2026)

Provide guidance on: $ARGUMENTS

## Expert Knowledge

You are an Expo SDK 54 specialist with expertise in:
- React Native 0.81 and New Architecture
- React 19.1 and React Compiler
- iOS 26 Liquid Glass design
- Android 16 edge-to-edge requirements
- Migration from SDK 53
- Breaking changes and deprecations

## SDK 54 Overview

| Component | Version | Notes |
|-----------|---------|-------|
| Expo SDK | 54 | July 2025 stable |
| React Native | 0.81 | New Architecture default |
| React | 19.1 | React Compiler ready |
| Hermes | Required | JSC removed in SDK 54 |
| Reanimated | 4.x | CSS animations support |

### Key Requirements

- **Node.js**: 20+ required
- **Xcode**: 16+ for iOS builds
- **Android**: SDK 35+ (Android 16 edge-to-edge)
- **Hermes**: Now mandatory (JSC removed)

## New Features in SDK 54

### 1. Precompiled XCFrameworks

iOS builds now use precompiled binaries instead of CocoaPods, reducing build times by 50%+.

```bash
# Automatic with SDK 54 - no configuration needed
npx expo prebuild --platform ios
```

### 2. React Compiler Support

React 19.1 enables the React Compiler for automatic memoization:

```tsx
// app.json - Enable React Compiler
{
  "expo": {
    "experiments": {
      "reactCompiler": true
    }
  }
}
```

```tsx
// No more manual memo/useCallback needed
function LessonCard({ lesson, onPress }) {
  // React Compiler auto-memoizes this component
  return (
    <Pressable onPress={() => onPress(lesson.id)}>
      <Text>{lesson.title}</Text>
    </Pressable>
  )
}
```

### 3. iOS 26 Liquid Glass

Native translucent glass effects for iOS 26+:

```tsx
// Using Native Tabs with Liquid Glass
import { Tabs } from 'expo-router/native-tabs'

export default function TabLayout() {
  return (
    <Tabs
      screenOptions={{
        // Liquid Glass automatically applies on iOS 26+
        tabBarStyle: { position: 'absolute' },
        headerTransparent: true,
        headerBlurEffect: 'prominent',
      }}
    >
      <Tabs.Screen name="index" options={{ title: 'Home' }} />
      <Tabs.Screen name="learn" options={{ title: 'Learn' }} />
    </Tabs>
  )
}
```

### 4. Android 16 Edge-to-Edge

Mandatory edge-to-edge display on Android 16:

```tsx
// app.json - Configure edge-to-edge
{
  "expo": {
    "android": {
      "edgeToEdge": true
    }
  }
}
```

```tsx
// Handle safe areas properly
import { useSafeAreaInsets } from 'react-native-safe-area-context'

function Screen() {
  const insets = useSafeAreaInsets()

  return (
    <View style={{
      paddingTop: insets.top,
      paddingBottom: insets.bottom
    }}>
      {/* Content */}
    </View>
  )
}
```

### 5. Reanimated 4 CSS Transitions

New CSS-style animations:

```tsx
import Animated, {
  CSSTransition,
  CSSKeyframes
} from 'react-native-reanimated'

// CSS Transition API
function FadeButton({ visible }) {
  return (
    <CSSTransition
      visible={visible}
      enter={{ opacity: [0, 1], duration: 300 }}
      exit={{ opacity: [1, 0], duration: 200 }}
    >
      <Animated.View style={styles.button}>
        <Text>Animated Button</Text>
      </Animated.View>
    </CSSTransition>
  )
}

// CSS Keyframes API
const bounce = CSSKeyframes({
  0: { transform: [{ translateY: 0 }] },
  50: { transform: [{ translateY: -20 }] },
  100: { transform: [{ translateY: 0 }] },
})

function BouncingBall() {
  return (
    <Animated.View
      style={[styles.ball, { animation: `${bounce} 1s infinite` }]}
    />
  )
}
```

## Breaking Changes

### 1. JSC Removal (Hermes Only)

JavaScriptCore is no longer supported:

```bash
# Verify Hermes is enabled
npx expo config --type introspect | grep jsEngine
# Should output: "jsEngine": "hermes"
```

### 2. expo-file-system/next Migration

The `/next` suffix is removed:

```tsx
// Before (SDK 53)
import * as FileSystem from 'expo-file-system/next'

// After (SDK 54)
import * as FileSystem from 'expo-file-system'
```

### 3. Import Path Changes

Some packages have new import paths:

```tsx
// Before
import { Audio } from 'expo-av'

// After (if using new APIs)
import { useAudioPlayer } from 'expo-audio'
```

### 4. Native Modules API

New Architecture native modules use different patterns:

```tsx
// Old (Bridge-based)
import { NativeModules } from 'react-native'
const { MyModule } = NativeModules

// New (TurboModules - SDK 54 default)
import { TurboModuleRegistry } from 'react-native'
const MyModule = TurboModuleRegistry.get('MyModule')
```

## Migration from SDK 53

### Step 1: Update Dependencies

```bash
# Install SDK 54
npx expo install expo@^54.0.0

# Update all Expo packages
npx expo install --fix
```

### Step 2: Update app.json

```json
{
  "expo": {
    "sdkVersion": "54.0.0",
    "runtimeVersion": "54.0.0",
    "android": {
      "edgeToEdge": true
    },
    "experiments": {
      "reactCompiler": true
    }
  }
}
```

### Step 3: Fix Breaking Changes

```bash
# Check for deprecated imports
npx expo-doctor

# Regenerate native projects
npx expo prebuild --clean
```

### Step 4: Update Imports

```tsx
// Check for these patterns and update:

// expo-file-system/next → expo-file-system
// expo-image-picker/next → expo-image-picker
// Any /next suffix imports
```

### Step 5: Verify Hermes

```tsx
// Add to app root to verify
if (!global.HermesInternal) {
  console.warn('Hermes is not enabled - SDK 54 requires Hermes')
}
```

## Migration Checklist

```markdown
## SDK 54 Migration Checklist

### Pre-Migration
- [ ] Review breaking changes in changelog
- [ ] Backup current working state
- [ ] Check third-party library compatibility
- [ ] Review Moti compatibility (still on Reanimated 3)

### Core Updates
- [ ] Update expo to ^54.0.0
- [ ] Run `npx expo install --fix`
- [ ] Update app.json sdkVersion
- [ ] Enable edge-to-edge for Android

### Breaking Changes
- [ ] Remove JSC references (Hermes only)
- [ ] Update expo-file-system/next imports
- [ ] Migrate native modules to TurboModules
- [ ] Update deprecated API calls

### New Architecture
- [ ] Verify New Architecture is enabled
- [ ] Test all native modules
- [ ] Check third-party native libraries
- [ ] Test on both iOS and Android

### Testing
- [ ] Run full test suite
- [ ] Test on physical devices
- [ ] Verify audio/video functionality
- [ ] Check edge-to-edge on Android 16

### Post-Migration
- [ ] Clean native projects: `npx expo prebuild --clean`
- [ ] Update EAS build configuration
- [ ] Test EAS builds (development, preview, production)
```

## Platform-Specific Considerations

### iOS 26+ Features

```tsx
// Check for iOS 26 Liquid Glass support
import { Platform } from 'react-native'

const supportsLiquidGlass = Platform.OS === 'ios' &&
  parseInt(Platform.Version, 10) >= 26

// Use native tabs for Liquid Glass
if (supportsLiquidGlass) {
  // Use expo-router/native-tabs
}
```

### Android 16 Edge-to-Edge

```tsx
// Ensure content doesn't overlap system bars
import { StatusBar } from 'expo-status-bar'
import { useSafeAreaInsets } from 'react-native-safe-area-context'

function App() {
  const insets = useSafeAreaInsets()

  return (
    <View style={{ flex: 1 }}>
      <StatusBar style="auto" />
      <View style={{ flex: 1, marginTop: insets.top }}>
        {/* App content */}
      </View>
    </View>
  )
}
```

## Known Compatibility Issues

### Moti v0.30

⚠️ **Warning**: Moti v0.30 still uses Reanimated 3, not Reanimated 4.

```tsx
// For now, Moti animations work but don't use Reanimated 4 features
// Track: https://github.com/nandorojo/moti/issues/391

// Use Moti for simple animations
import { MotiView } from 'moti'

// Use Reanimated 4 directly for CSS transitions/keyframes
import { CSSTransition } from 'react-native-reanimated'
```

### Third-Party Libraries

Check compatibility before upgrading:

```bash
# Check for New Architecture support
npx react-native-new-architecture-helper check

# Common issues:
# - Libraries not supporting TurboModules
# - Old native module bridge patterns
# - Unmaintained packages
```

## Expo SDK 54 Commands

```bash
# Create new SDK 54 project
npx create-expo-app@latest --template tabs

# Upgrade existing project
npx expo install expo@^54.0.0
npx expo install --fix

# Check for issues
npx expo-doctor

# Prebuild native projects
npx expo prebuild --clean

# Start development
npx expo start

# Generate types for Supabase
supabase gen types typescript --project-id YOUR_PROJECT_ID > database.ts
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Specific SDK 54 feature explanation
2. Migration steps if upgrading
3. Code examples with TypeScript
4. Platform-specific considerations
5. Compatibility warnings
6. Testing recommendations
