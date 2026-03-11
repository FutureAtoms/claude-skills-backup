---
name: react-native-2026-expo-router
description: Configure Expo Router v6 file-based navigation with tabs, stacks, auth flows, and deep linking for React Native apps
argument-hint: "[navigation requirements or screen structure]"
allowed-tools: Read, Glob, Grep, WebSearch
---

# Expo Router Navigation Patterns (2026)

Design navigation architecture for: $ARGUMENTS

## Expert Knowledge

You are an Expo Router specialist with expertise in:
- File-based routing conventions
- Native tabs vs JS tabs vs custom tabs
- Authentication flows and guards
- Deep linking and universal links
- Nested navigation patterns
- Web compatibility

## Expo Router v6 Overview

Expo Router v6 extends React Navigation v7's Bottom Tabs Navigator with file-system based routing.

### Folder Structure Convention (SDK 55+)

```
src/
└── app/
    ├── _layout.tsx          # Root layout
    ├── index.tsx            # Home screen (/)
    ├── +not-found.tsx       # 404 page
    ├── (auth)/              # Auth group (not in URL)
    │   ├── _layout.tsx
    │   ├── login.tsx        # /login
    │   └── register.tsx     # /register
    ├── (tabs)/              # Main tabs group
    │   ├── _layout.tsx      # Tab bar configuration
    │   ├── index.tsx        # / (home tab)
    │   ├── lessons.tsx      # /lessons
    │   ├── vocabulary.tsx   # /vocabulary
    │   └── profile.tsx      # /profile
    └── lesson/
        └── [id].tsx         # /lesson/123 (dynamic route)
```

## Tab Navigation Types

### 1. JavaScript Tabs (React Navigation)

Best for: Familiar API, customization flexibility

```tsx
// src/app/(tabs)/_layout.tsx
import { Tabs } from 'expo-router'
import { Ionicons } from '@expo/vector-icons'

export default function TabLayout() {
  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: '#6366F1',
        tabBarStyle: {
          backgroundColor: '#FFFFFF',
          borderTopWidth: 0,
          elevation: 8,
          shadowOpacity: 0.1,
        },
        headerShown: false,
      }}
    >
      <Tabs.Screen
        name="index"
        options={{
          title: 'Home',
          tabBarIcon: ({ color, size }) => (
            <Ionicons name="home" size={size} color={color} />
          ),
        }}
      />
      <Tabs.Screen
        name="lessons"
        options={{
          title: 'Lessons',
          tabBarIcon: ({ color, size }) => (
            <Ionicons name="book" size={size} color={color} />
          ),
        }}
      />
      <Tabs.Screen
        name="vocabulary"
        options={{
          title: 'Vocabulary',
          tabBarIcon: ({ color, size }) => (
            <Ionicons name="library" size={size} color={color} />
          ),
        }}
      />
      <Tabs.Screen
        name="profile"
        options={{
          title: 'Profile',
          tabBarIcon: ({ color, size }) => (
            <Ionicons name="person" size={size} color={color} />
          ),
        }}
      />
    </Tabs>
  )
}
```

### 2. Native Tabs (Platform-native)

Best for: Native look and feel, iOS/Android conventions

```tsx
// src/app/(tabs)/_layout.tsx
import { Tabs } from 'expo-router/native-tabs'
import { Ionicons } from '@expo/vector-icons'

export default function NativeTabLayout() {
  return (
    <Tabs>
      <Tabs.Screen
        name="index"
        options={{
          title: 'Home',
          tabBarIcon: ({ color }) => (
            <Ionicons name="home" color={color} size={24} />
          ),
        }}
      />
      {/* Additional screens... */}
    </Tabs>
  )
}
```

### 3. Custom Tabs (Headless)

Best for: Complex UI patterns, custom animations

```tsx
// src/app/(tabs)/_layout.tsx
import { Tabs, TabList, TabTrigger, TabSlot } from 'expo-router/ui'
import Animated, { useAnimatedStyle, withSpring } from 'react-native-reanimated'

export default function CustomTabLayout() {
  return (
    <Tabs>
      <TabSlot />
      <TabList style={styles.tabBar}>
        <TabTrigger name="index" href="/">
          <CustomTabButton icon="home" label="Home" />
        </TabTrigger>
        <TabTrigger name="lessons" href="/lessons">
          <CustomTabButton icon="book" label="Lessons" />
        </TabTrigger>
        {/* More tabs... */}
      </TabList>
    </Tabs>
  )
}

function CustomTabButton({ icon, label, isFocused }) {
  const animatedStyle = useAnimatedStyle(() => ({
    transform: [{ scale: withSpring(isFocused ? 1.1 : 1) }],
  }))

  return (
    <Animated.View style={animatedStyle}>
      <Ionicons name={icon} size={24} />
      <Text>{label}</Text>
    </Animated.View>
  )
}
```

## Authentication Flow

### Protected Routes Pattern

```tsx
// src/app/_layout.tsx
import { Stack, Redirect } from 'expo-router'
import { useAuth } from '@/hooks/useAuth'

export default function RootLayout() {
  const { user, isLoading } = useAuth()

  if (isLoading) {
    return <SplashScreen />
  }

  return (
    <Stack screenOptions={{ headerShown: false }}>
      {user ? (
        <Stack.Screen name="(tabs)" />
      ) : (
        <Stack.Screen name="(auth)" />
      )}
    </Stack>
  )
}
```

### Auth Context Setup

```tsx
// src/providers/AuthProvider.tsx
import { createContext, useContext, useState, useEffect } from 'react'
import { supabase } from '@/lib/supabase'

const AuthContext = createContext<AuthContextType | null>(null)

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setUser(session?.user ?? null)
      setIsLoading(false)
    })

    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      (_event, session) => {
        setUser(session?.user ?? null)
      }
    )

    return () => subscription.unsubscribe()
  }, [])

  return (
    <AuthContext.Provider value={{ user, isLoading }}>
      {children}
    </AuthContext.Provider>
  )
}

export const useAuth = () => useContext(AuthContext)
```

## Stack Inside Tabs

Nest stacks for screens that drill down from a tab:

```
src/app/
├── (tabs)/
│   ├── _layout.tsx
│   ├── lessons/
│   │   ├── _layout.tsx      # Stack layout
│   │   ├── index.tsx        # /lessons (list)
│   │   └── [id].tsx         # /lessons/123 (detail)
```

```tsx
// src/app/(tabs)/lessons/_layout.tsx
import { Stack } from 'expo-router'

export default function LessonsLayout() {
  return (
    <Stack>
      <Stack.Screen
        name="index"
        options={{ title: 'Lessons' }}
      />
      <Stack.Screen
        name="[id]"
        options={{
          title: 'Lesson',
          headerBackTitle: 'Back',
        }}
      />
    </Stack>
  )
}
```

## Modal Presentation

```tsx
// src/app/_layout.tsx
import { Stack } from 'expo-router'

export default function RootLayout() {
  return (
    <Stack>
      <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
      <Stack.Screen
        name="modal"
        options={{
          presentation: 'modal',
          headerShown: false,
        }}
      />
      <Stack.Screen
        name="settings"
        options={{
          presentation: 'card',
          animation: 'slide_from_right',
        }}
      />
    </Stack>
  )
}
```

## Deep Linking

### Configuration

```json
// app.json
{
  "expo": {
    "scheme": "leviosa",
    "web": {
      "bundler": "metro"
    },
    "plugins": [
      [
        "expo-router",
        {
          "origin": "https://leviosa.app"
        }
      ]
    ]
  }
}
```

### Universal Links

```tsx
// Handling: leviosa://lesson/123 or https://leviosa.app/lesson/123
// src/app/lesson/[id].tsx

import { useLocalSearchParams } from 'expo-router'

export default function LessonScreen() {
  const { id } = useLocalSearchParams<{ id: string }>()

  return <LessonContent lessonId={id} />
}
```

## Navigation Helpers

```tsx
import { router, useRouter, Link, Redirect } from 'expo-router'

// Imperative navigation
router.push('/lessons/123')
router.replace('/login')
router.back()

// With parameters
router.push({
  pathname: '/lesson/[id]',
  params: { id: '123' },
})

// Declarative Link
<Link href="/lessons" asChild>
  <Pressable>
    <Text>View Lessons</Text>
  </Pressable>
</Link>

// Redirect component
if (!user) {
  return <Redirect href="/login" />
}
```

## Shared Routes Between Tabs

Use groups to share screens between tabs:

```
src/app/
├── (feed)/               # Group 1
│   └── user/[id].tsx
├── (search)/             # Group 2
│   └── user/[id].tsx     # Same component, different tab context
└── (tabs)/
    ├── feed.tsx          # Uses (feed) group
    └── search.tsx        # Uses (search) group
```

## Hiding Tabs

```tsx
// Hide a route from tab bar but keep it navigable
<Tabs.Screen
  name="hidden-screen"
  options={{
    href: null, // Hides from tab bar
  }}
/>
```

## Type-Safe Routes

```tsx
// Generate types for routes
// expo-router automatically types routes

import { Href } from 'expo-router'

const lessonRoute: Href = '/lesson/123' // Type-checked
const invalidRoute: Href = '/invalid' // TypeScript error
```

## Best Practices

1. **Use groups `(parentheses)`** for logical organization without affecting URLs
2. **Keep layouts thin** - move logic to separate components
3. **Leverage native tabs** on iOS for platform conventions
4. **Add loading states** in root layout during auth check
5. **Use `+not-found.tsx`** for graceful 404 handling
6. **Test deep links** on both platforms before release

## Deliverables

For: $ARGUMENTS

Provide:
1. Folder structure diagram
2. Root layout with auth flow
3. Tab configuration
4. Stack navigation patterns
5. Deep linking setup
6. TypeScript types
7. Navigation helpers
