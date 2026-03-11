---
name: react-native-2026-expo-dev-workflow
description: Development workflow for Expo SDK 54 - React Native DevTools, development builds, debugging, hot reload, dev tools plugins, and performance profiling
argument-hint: "[debugging issue or workflow question]"
allowed-tools: Read, Glob, Grep, WebSearch, Bash
---

# Expo Development Workflow (SDK 54)

Help with: $ARGUMENTS

## Expert Knowledge

You are an Expo development workflow specialist with expertise in:
- Development builds (expo-dev-client)
- React Native DevTools
- Debugging native and JS code
- Hot reload and fast refresh
- Performance profiling
- Dev tools plugins

## Development Build Setup

### Why Development Builds?

Development builds include native debugging capabilities not available in Expo Go:

| Feature | Expo Go | Dev Build |
|---------|---------|-----------|
| Custom native modules | ❌ | ✅ |
| Native debugging | ❌ | ✅ |
| Fast refresh | ✅ | ✅ |
| DevTools plugins | Limited | ✅ |
| Production-like testing | ❌ | ✅ |

### Create Development Build

```bash
# Install expo-dev-client
npx expo install expo-dev-client

# Build locally (requires Xcode/Android Studio)
npx expo run:ios
npx expo run:android

# Or build with EAS (recommended)
eas build --profile development --platform ios
eas build --profile development --platform android
```

### eas.json Development Profile

```json
{
  "build": {
    "development": {
      "developmentClient": true,
      "distribution": "internal",
      "ios": {
        "simulator": true
      },
      "android": {
        "buildType": "apk"
      }
    },
    "development-device": {
      "developmentClient": true,
      "distribution": "internal",
      "ios": {
        "simulator": false
      }
    }
  }
}
```

## React Native DevTools

### Opening DevTools

```bash
# Start dev server
npx expo start

# Press 'j' in terminal to open DevTools
# Or use the browser-based launcher
```

### DevTools Panels

#### 1. Console Panel

```tsx
// All console methods work
console.log('Debug message')
console.warn('Warning message')
console.error('Error message')
console.table({ name: 'Leviosa', version: '1.0' })
console.group('API Calls')
console.log('Fetching lessons...')
console.groupEnd()
```

#### 2. Sources Panel

Set breakpoints directly in DevTools:

```tsx
// Add 'debugger' statement for programmatic breakpoints
function processLesson(lesson) {
  debugger // Execution pauses here
  return lesson.activities.map(processActivity)
}
```

#### 3. Network Panel

Monitor all network requests:

```tsx
// All fetch/axios requests appear in Network panel
const response = await fetch('https://api.example.com/lessons')
// Shows: URL, status, timing, headers, response body
```

#### 4. Memory Panel

Profile memory usage:

```tsx
// Take heap snapshots to find memory leaks
// Compare snapshots before/after operations
// Track retained objects
```

### DevTools Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `j` | Open DevTools |
| `r` | Reload app |
| `m` | Toggle menu |
| `shift+m` | More tools |
| `o` | Open in editor |
| `?` | Show all shortcuts |

## Dev Tools Plugins

### Installing Plugins

```bash
# React Query plugin
npx expo install @dev-plugins/react-query

# React Navigation plugin
npx expo install @dev-plugins/react-navigation

# Async Storage plugin
npx expo install @dev-plugins/async-storage
```

### React Query Plugin

```tsx
// app/_layout.tsx
import { useReactQueryDevTools } from '@dev-plugins/react-query'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'

const queryClient = new QueryClient()

export default function RootLayout() {
  useReactQueryDevTools(queryClient)

  return (
    <QueryClientProvider client={queryClient}>
      {/* App content */}
    </QueryClientProvider>
  )
}
```

### Zustand Plugin (Custom)

```tsx
// plugins/zustand-devtools.ts
import { useEffect } from 'react'
import { useStore } from '@/stores/useStore'

export function useZustandDevTools() {
  const state = useStore()

  useEffect(() => {
    if (__DEV__) {
      console.log('[Zustand] State updated:', state)
    }
  }, [state])
}
```

## Debugging Strategies

### JavaScript Debugging

```tsx
// 1. Console debugging
console.log('Variable value:', someVar)

// 2. Debugger statement
debugger

// 3. Error boundaries
class ErrorBoundary extends React.Component {
  static getDerivedStateFromError(error) {
    console.error('React error:', error)
    return { hasError: true }
  }

  componentDidCatch(error, info) {
    console.error('Error details:', error, info)
  }
}

// 4. React DevTools Profiler
// Wrap components to profile render times
```

### Native Logging

#### iOS (Xcode Console)

```bash
# Open iOS logs in Xcode
npx expo run:ios

# Or use Console.app for device logs
# Filter by your app's bundle identifier
```

#### Android (Logcat)

```bash
# View Android logs
adb logcat | grep -E "(ReactNative|Expo)"

# Or use Android Studio Logcat
npx expo run:android
```

### Debugging Native Crashes

```bash
# iOS symbolicated crash logs
# 1. Build with debug symbols
npx expo run:ios --configuration Debug

# 2. Crash logs appear in Xcode Organizer

# Android crash analysis
adb logcat -b crash

# Native stack traces
npx expo run:android
# Check Android Studio's "Run" panel
```

## Hot Reload Best Practices

### Fast Refresh Rules

```tsx
// ✅ Fast Refresh works well with:
// - Function components
// - Hooks
// - Named exports

export function LessonCard({ lesson }) {
  const [expanded, setExpanded] = useState(false)
  return <Card>{/* ... */}</Card>
}

// ⚠️ Fast Refresh may not work with:
// - Class components (state lost)
// - Anonymous exports
// - Files with side effects

// ❌ Avoid
export default function() { } // Anonymous

// ✅ Better
export default function LessonCard() { }
```

### Preserving State

```tsx
// Add this comment to preserve state during Fast Refresh
// @refresh reset

// Or use key to force reset
function LessonPlayer({ lessonId }) {
  return <Player key={lessonId} />
}
```

### Debugging Fast Refresh Issues

```tsx
// Check if Fast Refresh is working
if (__DEV__) {
  // @ts-ignore
  if (module.hot) {
    module.hot.accept()
  }
}

// Force full reload if needed
import { DevSettings } from 'react-native'
DevSettings.reload()
```

## Performance Profiling

### React Profiler

```tsx
import { Profiler } from 'react'

function onRenderCallback(
  id, // Component ID
  phase, // "mount" | "update"
  actualDuration, // Time spent rendering
  baseDuration, // Estimated time without memoization
  startTime, // When React started rendering
  commitTime, // When React committed
) {
  if (__DEV__ && actualDuration > 16) {
    console.warn(`Slow render: ${id} took ${actualDuration}ms`)
  }
}

function App() {
  return (
    <Profiler id="LessonList" onRender={onRenderCallback}>
      <LessonList />
    </Profiler>
  )
}
```

### Performance Monitor

```tsx
// Enable in-app performance monitor
import { DevSettings } from 'react-native'

if (__DEV__) {
  DevSettings.addMenuItem('Show Performance', () => {
    // Toggle performance overlay
    require('react-native').PerfMonitor?.toggle()
  })
}
```

### Flipper (Alternative)

```bash
# Install Flipper for advanced debugging
# https://fbflipper.com/

# Flipper plugins:
# - Network inspector
# - React DevTools
# - Hermes debugger
# - Layout inspector
# - Native logs
```

## Environment Configuration

### Development Environment

```tsx
// .env.development
EXPO_PUBLIC_API_URL=http://localhost:3000
EXPO_PUBLIC_DEBUG=true

// Access in code
const apiUrl = process.env.EXPO_PUBLIC_API_URL
const isDebug = process.env.EXPO_PUBLIC_DEBUG === 'true'
```

### Conditional Debug Code

```tsx
// Only include in development
if (__DEV__) {
  // Development-only imports
  require('./devtools/setup')

  // Debug logging
  console.log('Development mode active')

  // Mock services
  if (process.env.EXPO_PUBLIC_MOCK_API === 'true') {
    setupMockApi()
  }
}
```

### Build-Time Debugging

```tsx
// app.config.js
export default ({ config }) => {
  const isDev = process.env.APP_ENV === 'development'

  return {
    ...config,
    extra: {
      enableDevTools: isDev,
      logLevel: isDev ? 'debug' : 'error',
    },
  }
}
```

## Common Issues & Solutions

### Metro Bundler Issues

```bash
# Clear Metro cache
npx expo start --clear

# Reset all caches
rm -rf node_modules
rm -rf .expo
npm install
npx expo start --clear
```

### Native Build Issues

```bash
# iOS: Clean and rebuild
cd ios && pod deintegrate && pod install && cd ..
npx expo run:ios --device

# Android: Clean build
cd android && ./gradlew clean && cd ..
npx expo run:android
```

### Debugger Connection Issues

```bash
# Ensure same network
# Check firewall settings
# Try USB connection for devices

# Reset packager
npx expo start --clear

# Specific port
npx expo start --port 8082
```

## Development Commands Reference

```bash
# Start development server
npx expo start                    # Default
npx expo start --clear           # Clear cache
npx expo start --dev-client      # Require dev build
npx expo start --tunnel          # Use ngrok tunnel
npx expo start --lan             # Use LAN IP
npx expo start --localhost       # Localhost only

# Run on specific platform
npx expo run:ios                 # iOS simulator
npx expo run:ios --device        # iOS device
npx expo run:android             # Android emulator
npx expo run:android --device    # Android device

# Build development client
eas build --profile development --platform ios
eas build --profile development --platform android

# Debugging commands
npx expo doctor                  # Check for issues
npx expo config --type introspect  # View full config
npx react-native info            # System info
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Specific debugging approach
2. DevTools configuration
3. Performance analysis strategy
4. Code examples
5. Troubleshooting steps
6. Best practices for the scenario
