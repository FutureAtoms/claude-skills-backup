---
name: react-native-2026-expo-best-practices
description: Comprehensive best practices for Expo SDK 54 in 2026 - project structure, performance, security, testing, accessibility, and production readiness
argument-hint: "[specific area or general guidance]"
allowed-tools: Read, Glob, Grep, WebSearch
---

# Expo Best Practices (SDK 54 / 2026)

Provide guidance on: $ARGUMENTS

## Expert Knowledge

You are an Expo best practices expert with expertise in:
- Modern project structure and architecture
- Performance optimization for React Native
- Security best practices
- Testing strategies
- Accessibility compliance
- Production readiness

## Project Structure (2026 Conventions)

### Recommended Monorepo Structure

```
my-app/
├── apps/
│   └── mobile/                    # Expo app
│       ├── app/                   # Expo Router screens
│       │   ├── (auth)/            # Auth screens group
│       │   ├── (tabs)/            # Tab screens group
│       │   ├── _layout.tsx        # Root layout
│       │   └── +not-found.tsx     # 404 screen
│       ├── components/            # App-specific components
│       ├── hooks/                 # App-specific hooks
│       ├── providers/             # Context providers
│       ├── stores/                # Zustand stores
│       ├── constants/             # App constants
│       ├── assets/                # Images, fonts
│       ├── app.json               # Expo config
│       ├── eas.json               # EAS config
│       └── package.json
├── packages/
│   ├── ui/                        # Shared UI components
│   ├── core/                      # Business logic, types
│   ├── data/                      # API clients, React Query
│   └── utils/                     # Shared utilities
├── turbo.json                     # Turborepo config
├── tsconfig.base.json             # Base TypeScript config
└── package.json                   # Root package.json
```

### File Naming Conventions

```
# Components: PascalCase
components/LessonCard.tsx
components/VoiceRecorder/index.tsx
components/VoiceRecorder/WaveformDisplay.tsx

# Hooks: camelCase with 'use' prefix
hooks/useAuth.ts
hooks/useLessons.ts

# Stores: camelCase with 'Store' suffix
stores/authStore.ts
stores/lessonStore.ts

# Types: PascalCase with '.types.ts' suffix
types/lesson.types.ts
types/user.types.ts

# Constants: SCREAMING_SNAKE_CASE in files
constants/api.ts    # export const API_BASE_URL = '...'
constants/theme.ts  # export const COLORS = {...}
```

## Performance Best Practices

### React Compiler (SDK 54)

Enable automatic memoization:

```json
// app.json
{
  "expo": {
    "experiments": {
      "reactCompiler": true
    }
  }
}
```

```tsx
// With React Compiler, no need for manual memo/useCallback
function LessonCard({ lesson, onPress }) {
  // React Compiler auto-memoizes this
  return (
    <Pressable onPress={() => onPress(lesson.id)}>
      <Text>{lesson.title}</Text>
    </Pressable>
  )
}
```

### Image Optimization

```tsx
// Use expo-image for best performance
import { Image } from 'expo-image'

function OptimizedImage({ source }) {
  return (
    <Image
      source={source}
      style={styles.image}
      contentFit="cover"
      placeholder={blurhash}
      transition={200}
      cachePolicy="memory-disk"
    />
  )
}
```

### List Optimization

```tsx
// Use FlashList for long lists
import { FlashList } from '@shopify/flash-list'

function LessonList({ lessons }) {
  return (
    <FlashList
      data={lessons}
      renderItem={({ item }) => <LessonCard lesson={item} />}
      estimatedItemSize={100}
      keyExtractor={(item) => item.id}
    />
  )
}

// For shorter lists, use FlatList with optimization
import { FlatList } from 'react-native'

function ShortList({ items }) {
  return (
    <FlatList
      data={items}
      renderItem={renderItem}
      removeClippedSubviews={true}
      maxToRenderPerBatch={10}
      windowSize={5}
      initialNumToRender={10}
      getItemLayout={getItemLayout} // If fixed height
    />
  )
}
```

### Bundle Optimization

```tsx
// Lazy load heavy components
import { lazy, Suspense } from 'react'

const HeavyChart = lazy(() => import('./HeavyChart'))

function Dashboard() {
  return (
    <Suspense fallback={<ChartSkeleton />}>
      <HeavyChart />
    </Suspense>
  )
}
```

```bash
# Analyze bundle size
npx expo export --dump-sourcemap
npx source-map-explorer ./dist/bundles/ios.js
```

### Hermes Optimization

```tsx
// Hermes is required in SDK 54
// Verify it's working:
if (!global.HermesInternal) {
  console.warn('Hermes is not enabled')
}

// Use Hermes-friendly patterns:
// ✅ Arrow functions
const handlePress = () => {}

// ✅ Destructuring
const { id, title } = lesson

// ✅ Template literals
const message = `Hello, ${name}`
```

## Security Best Practices

### Secure Storage

```tsx
import * as SecureStore from 'expo-secure-store'

// Store sensitive data
async function storeToken(token: string) {
  await SecureStore.setItemAsync('auth_token', token, {
    keychainAccessible: SecureStore.WHEN_UNLOCKED,
  })
}

// Retrieve sensitive data
async function getToken() {
  return await SecureStore.getItemAsync('auth_token')
}

// Clear on logout
async function clearSecureData() {
  await SecureStore.deleteItemAsync('auth_token')
  await SecureStore.deleteItemAsync('refresh_token')
}
```

### Environment Variables

```tsx
// Never commit secrets
// Use EAS Secrets for builds

// .env (local development only)
EXPO_PUBLIC_API_URL=https://api.example.com

// eas.json (reference EAS Secrets)
{
  "build": {
    "production": {
      "env": {
        "SUPABASE_KEY": "@supabase-key" // EAS Secret
      }
    }
  }
}
```

```bash
# Create EAS secrets
eas secret:create --name SUPABASE_KEY --value "..."
```

### Input Validation

```tsx
import { z } from 'zod'

// Validate all user input
const EmailSchema = z.string().email()
const PasswordSchema = z.string().min(8).max(100)

function validateEmail(email: string) {
  const result = EmailSchema.safeParse(email)
  if (!result.success) {
    throw new Error('Invalid email format')
  }
  return result.data
}

// Sanitize before display
function sanitizeDisplayText(text: string) {
  return text
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .slice(0, 1000) // Limit length
}
```

### Network Security

```tsx
// Always use HTTPS
const API_URL = 'https://api.example.com' // Never http://

// Implement request timeout
const fetchWithTimeout = async (url: string, options = {}, timeout = 10000) => {
  const controller = new AbortController()
  const timeoutId = setTimeout(() => controller.abort(), timeout)

  try {
    const response = await fetch(url, {
      ...options,
      signal: controller.signal,
    })
    clearTimeout(timeoutId)
    return response
  } catch (error) {
    clearTimeout(timeoutId)
    throw error
  }
}

// Certificate pinning for sensitive apps
// Configure in app.json or native code
```

## Testing Strategy

### Unit Testing

```tsx
// Jest + React Native Testing Library
import { render, fireEvent } from '@testing-library/react-native'
import { LessonCard } from './LessonCard'

describe('LessonCard', () => {
  const mockLesson = {
    id: '1',
    title: 'Spanish Basics',
    progress: 0.5,
  }

  it('renders lesson title', () => {
    const { getByText } = render(<LessonCard lesson={mockLesson} />)
    expect(getByText('Spanish Basics')).toBeTruthy()
  })

  it('calls onPress with lesson id', () => {
    const onPress = jest.fn()
    const { getByRole } = render(
      <LessonCard lesson={mockLesson} onPress={onPress} />
    )
    fireEvent.press(getByRole('button'))
    expect(onPress).toHaveBeenCalledWith('1')
  })
})
```

### Component Testing

```tsx
// Test with providers
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { render } from '@testing-library/react-native'

function renderWithProviders(component: React.ReactElement) {
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: { retry: false },
    },
  })

  return render(
    <QueryClientProvider client={queryClient}>
      {component}
    </QueryClientProvider>
  )
}
```

### E2E Testing (Maestro)

```yaml
# .maestro/login-flow.yaml
appId: com.leviosa.app
---
- launchApp
- tapOn: "Get Started"
- inputText:
    id: "email-input"
    text: "test@example.com"
- inputText:
    id: "password-input"
    text: "password123"
- tapOn: "Sign In"
- assertVisible: "Welcome back"
```

```bash
# Run Maestro tests
maestro test .maestro/login-flow.yaml

# Run all tests
maestro test .maestro/
```

### Jest Configuration

```js
// jest.config.js
module.exports = {
  preset: 'jest-expo',
  setupFilesAfterEnv: ['./jest.setup.js'],
  transformIgnorePatterns: [
    'node_modules/(?!((jest-)?react-native|@react-native(-community)?)|expo(nent)?|@expo(nent)?/.*|@expo-google-fonts/.*|react-navigation|@react-navigation/.*|@unimodules/.*|unimodules|sentry-expo|native-base|react-native-svg)',
  ],
  moduleNameMapper: {
    '^@/(.*)$': '<rootDir>/src/$1',
  },
  collectCoverageFrom: [
    'src/**/*.{ts,tsx}',
    '!src/**/*.d.ts',
    '!src/**/*.stories.tsx',
  ],
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 70,
      lines: 70,
      statements: 70,
    },
  },
}
```

## Accessibility Checklist

### Screen Reader Support

```tsx
import { AccessibilityInfo, View, Text, Pressable } from 'react-native'

function AccessibleButton({ onPress, label, hint }) {
  return (
    <Pressable
      onPress={onPress}
      accessible={true}
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint={hint}
      accessibilityState={{ disabled: false }}
    >
      <Text>{label}</Text>
    </Pressable>
  )
}

// Check if screen reader is active
const [isScreenReaderEnabled, setIsScreenReaderEnabled] = useState(false)

useEffect(() => {
  AccessibilityInfo.isScreenReaderEnabled().then(setIsScreenReaderEnabled)
  const subscription = AccessibilityInfo.addEventListener(
    'screenReaderChanged',
    setIsScreenReaderEnabled
  )
  return () => subscription.remove()
}, [])
```

### Focus Management

```tsx
import { useRef } from 'react'
import { AccessibilityInfo, findNodeHandle } from 'react-native'

function Modal({ isVisible, children }) {
  const firstFocusableRef = useRef(null)

  useEffect(() => {
    if (isVisible && firstFocusableRef.current) {
      // Move focus to modal
      const handle = findNodeHandle(firstFocusableRef.current)
      if (handle) {
        AccessibilityInfo.setAccessibilityFocus(handle)
      }
    }
  }, [isVisible])

  return (
    <View>
      <Pressable ref={firstFocusableRef} accessibilityRole="button">
        <Text>Close</Text>
      </Pressable>
      {children}
    </View>
  )
}
```

### Accessibility Props Reference

```tsx
// Essential accessibility props
<View
  accessible={true}                    // Group children
  accessibilityRole="button"           // Semantic role
  accessibilityLabel="Play lesson"     // Screen reader text
  accessibilityHint="Starts the audio" // Additional context
  accessibilityState={{
    disabled: false,
    selected: true,
    checked: 'mixed',
    expanded: false,
    busy: false,
  }}
  accessibilityValue={{
    min: 0,
    max: 100,
    now: 50,
    text: '50%',
  }}
  accessibilityLiveRegion="polite"     // Dynamic updates
  accessibilityActions={[              // Custom actions
    { name: 'activate', label: 'Play' }
  ]}
  onAccessibilityAction={(event) => {
    if (event.nativeEvent.actionName === 'activate') {
      playLesson()
    }
  }}
/>
```

### Accessibility Audit

```bash
# Install axe DevTools for React Native
npm install @axe-core/react-native

# Run accessibility audit in development
# Add to your app root:
if (__DEV__) {
  require('@axe-core/react-native').default()
}
```

## Production Readiness Checklist

### Pre-Launch

```markdown
## Production Readiness Checklist

### Performance
- [ ] Bundle size under 10MB (initial JS)
- [ ] App starts in < 3 seconds (cold start)
- [ ] No memory leaks (test with long sessions)
- [ ] Images optimized (WebP, blurhash placeholders)
- [ ] Lists use FlashList for large datasets

### Security
- [ ] Secrets in EAS Secrets, not .env
- [ ] SecureStore for tokens
- [ ] Input validation with Zod
- [ ] HTTPS only, no HTTP
- [ ] Certificate pinning (if required)

### Quality
- [ ] Unit test coverage > 70%
- [ ] E2E tests for critical flows
- [ ] No console.log/warn in production
- [ ] Error boundary wrapping app
- [ ] Crash reporting configured (Sentry)

### Accessibility
- [ ] VoiceOver/TalkBack tested
- [ ] Minimum touch target 44x44pt
- [ ] Color contrast ratios met
- [ ] Reduced motion supported
- [ ] Focus management for modals

### App Store
- [ ] Screenshots for all sizes
- [ ] App description ready
- [ ] Privacy policy URL
- [ ] Age rating determined
- [ ] Release notes prepared

### Monitoring
- [ ] Analytics configured
- [ ] Error tracking (Sentry)
- [ ] Performance monitoring
- [ ] Update analytics (EAS)
```

### Error Handling

```tsx
// Global error boundary
class ErrorBoundary extends React.Component {
  state = { hasError: false, error: null }

  static getDerivedStateFromError(error) {
    return { hasError: true, error }
  }

  componentDidCatch(error, errorInfo) {
    // Report to Sentry
    Sentry.captureException(error, { extra: errorInfo })
  }

  render() {
    if (this.state.hasError) {
      return <ErrorFallback error={this.state.error} />
    }
    return this.props.children
  }
}

// Wrap your app
function App() {
  return (
    <ErrorBoundary>
      <AppContent />
    </ErrorBoundary>
  )
}
```

### Crash Reporting

```tsx
// Configure Sentry
import * as Sentry from '@sentry/react-native'

Sentry.init({
  dsn: process.env.EXPO_PUBLIC_SENTRY_DSN,
  environment: process.env.EXPO_PUBLIC_APP_ENV,
  tracesSampleRate: 0.2,
  beforeSend(event) {
    // Filter sensitive data
    if (event.user) {
      delete event.user.email
    }
    return event
  },
})

// Capture errors
try {
  await riskyOperation()
} catch (error) {
  Sentry.captureException(error, {
    tags: { feature: 'voice-lesson' },
    extra: { lessonId },
  })
}
```

## Configuration Files

### TypeScript Configuration

```json
// tsconfig.json
{
  "extends": "expo/tsconfig.base",
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "baseUrl": ".",
    "paths": {
      "@/*": ["src/*"]
    }
  },
  "include": ["**/*.ts", "**/*.tsx"]
}
```

### ESLint Configuration

```js
// .eslintrc.js
module.exports = {
  extends: ['expo', 'prettier'],
  plugins: ['react-hooks'],
  rules: {
    'react-hooks/rules-of-hooks': 'error',
    'react-hooks/exhaustive-deps': 'warn',
    'no-console': ['warn', { allow: ['warn', 'error'] }],
  },
}
```

### Prettier Configuration

```json
// .prettierrc
{
  "semi": false,
  "singleQuote": true,
  "trailingComma": "es5",
  "tabWidth": 2,
  "printWidth": 80
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Specific best practice recommendations
2. Code examples following conventions
3. Configuration files if needed
4. Testing approach
5. Security considerations
6. Production readiness notes
