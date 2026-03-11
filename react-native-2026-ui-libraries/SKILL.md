---
name: react-native-2026-ui-libraries
description: Compare and select the best React Native UI libraries for 2026 - Tamagui, NativeWind, Gluestack, React Native Paper, and more
argument-hint: "[your app requirements or use case]"
allowed-tools: Read, Glob, Grep, WebSearch
---

# React Native UI Libraries Comparison (2026)

Compare and select UI libraries for: $ARGUMENTS

## Expert Knowledge

You are a React Native UI architecture specialist with expertise in:
- Tamagui compiler optimizations
- NativeWind v4 compile-time CSS
- Gluestack UI v3 accessibility patterns
- React Native Paper Material Design
- Shopify Restyle theming systems
- Performance benchmarking and optimization

## Top UI Libraries for 2026

### 1. Tamagui

**Best for**: Performance-critical apps, web+mobile shared codebase

```bash
# Installation
npx expo install tamagui @tamagui/config
```

**Key Features**:
- Optimizing compiler (flattens component trees)
- Extracts styles to CSS on web
- Within 10% of vanilla React Native performance
- ~24KB bundle size
- Full TypeScript support

**When to Use**:
- Performance is top priority
- Sharing code between web and mobile
- Need advanced theming
- Complex UI with many components

**Trade-offs**:
- Steeper learning curve
- Documentation can be challenging
- ~75k weekly downloads (smaller community)

```typescript
// Example: Tamagui Button
import { Button, styled } from 'tamagui'

const CustomButton = styled(Button, {
  backgroundColor: '$primary',
  borderRadius: '$lg',

  variants: {
    size: {
      small: { padding: '$2' },
      large: { padding: '$4' },
    },
  },
})
```

---

### 2. NativeWind v4

**Best for**: Tailwind developers, rapid prototyping

```bash
# Installation
npx expo install nativewind tailwindcss
```

**Key Features**:
- Compile-time optimization (no runtime cost)
- Full Tailwind CSS syntax
- ~403k weekly downloads
- Excellent VS Code IntelliSense
- Works with any component library

**When to Use**:
- Team knows Tailwind CSS
- Fast iteration needed
- Want web-familiar syntax
- Combining with headless components

```tsx
// Example: NativeWind Component
import { View, Text, Pressable } from 'react-native'

export function Card({ title, onPress }) {
  return (
    <Pressable
      className="bg-white dark:bg-gray-800 rounded-2xl p-4 shadow-lg active:scale-95"
      onPress={onPress}
    >
      <Text className="text-lg font-semibold text-gray-900 dark:text-white">
        {title}
      </Text>
    </Pressable>
  )
}
```

---

### 3. Gluestack UI v3

**Best for**: Accessibility-first apps, design system creation

```bash
# Installation
npx gluestack-ui init
```

**Key Features**:
- 30+ accessible components
- Built on NativeWind engine
- Unstyled/headless option
- Expo SDK 54/55 optimized
- Copy-paste component patterns

**When to Use**:
- Accessibility is critical
- Need pre-built components
- Want customizable base
- Enterprise applications

```tsx
// Example: Gluestack Button
import { Button, ButtonText, ButtonSpinner } from '@gluestack-ui/themed'

<Button size="lg" variant="solid" action="primary">
  <ButtonText>Continue</ButtonText>
</Button>
```

---

### 4. React Native Paper

**Best for**: Material Design apps, stable production apps

```bash
# Installation
npx expo install react-native-paper react-native-safe-area-context
```

**Key Features**:
- Full Material Design 3 implementation
- ~337k weekly downloads
- Maintained by Callstack
- Excellent documentation
- Stable and battle-tested

**When to Use**:
- Need Material Design
- Want stable, well-documented library
- Building Android-first app
- Enterprise/professional apps

```tsx
// Example: Paper Card
import { Card, Title, Paragraph, Button } from 'react-native-paper'

<Card mode="elevated">
  <Card.Cover source={{ uri: 'https://...' }} />
  <Card.Content>
    <Title>Lesson Complete</Title>
    <Paragraph>You earned 25 XP!</Paragraph>
  </Card.Content>
  <Card.Actions>
    <Button>Continue</Button>
  </Card.Actions>
</Card>
```

---

### 5. UI Kitten

**Best for**: Eva Design System, theming flexibility

```bash
# Installation
npm install @ui-kitten/components @eva-design/eva
```

**Key Features**:
- 20+ customizable components
- Built-in dark/light themes
- Eva Design System integration
- Good documentation

**When to Use**:
- Want elegant pre-built themes
- Need quick setup
- Prefer non-Material design
- Smaller projects

---

### 6. Shopify Restyle

**Best for**: Enterprise design systems, custom theming

```bash
# Installation
npm install @shopify/restyle
```

**Key Features**:
- Type-safe styling
- Theme-first approach
- Lightweight runtime
- No compiler required

**When to Use**:
- Building enterprise design system
- Need strict TypeScript theming
- Want minimal dependencies
- Custom component library

```tsx
// Example: Restyle Theme
const theme = createTheme({
  colors: {
    primary: '#6366F1',
    background: '#FFFFFF',
  },
  spacing: {
    s: 8,
    m: 16,
    l: 24,
  },
})

const Box = createBox<Theme>()
const Text = createText<Theme>()

<Box backgroundColor="primary" padding="m" borderRadius={12}>
  <Text variant="body">Hello World</Text>
</Box>
```

---

## Decision Matrix

| Criteria | Tamagui | NativeWind | Gluestack | Paper | Restyle |
|----------|---------|------------|-----------|-------|---------|
| Performance | 10/10 | 9/10 | 8/10 | 7/10 | 8/10 |
| Accessibility | 7/10 | 6/10 | 10/10 | 8/10 | 6/10 |
| Learning Curve | 6/10 | 9/10 | 8/10 | 9/10 | 7/10 |
| Documentation | 6/10 | 8/10 | 8/10 | 10/10 | 7/10 |
| Community | 6/10 | 9/10 | 7/10 | 9/10 | 7/10 |
| Web Support | 10/10 | 8/10 | 8/10 | 5/10 | 6/10 |
| Bundle Size | 10/10 | 9/10 | 7/10 | 6/10 | 10/10 |

## Quick Selection Guide

```
Need Material Design?
├── Yes → React Native Paper
└── No ↓

Performance critical (compiler optimization)?
├── Yes → Tamagui
└── No ↓

Team knows Tailwind CSS?
├── Yes → NativeWind v4
└── No ↓

Accessibility is top priority?
├── Yes → Gluestack UI v3
└── No ↓

Building enterprise design system?
├── Yes → Shopify Restyle
└── No → NativeWind or Gluestack
```

## Libraries NOT Recommended for React Native

| Library | Why Not |
|---------|---------|
| MUI (Material UI) | Web-optimized, limited native |
| Ant Design | Little React Native support |
| Chakra UI | Web-focused, no mobile |
| Tailwind UI | Web components only |
| Semantic UI React | Not RN compatible |

## Combination Patterns

### Pattern 1: NativeWind + Headless Components
```tsx
// Use NativeWind for styling + react-native-aria for accessibility
import { useButton } from '@react-native-aria/button'

function AccessibleButton({ label, onPress }) {
  const { buttonProps } = useButton({ onPress })
  return (
    <Pressable
      {...buttonProps}
      className="bg-blue-500 px-4 py-2 rounded-lg active:bg-blue-600"
    >
      <Text className="text-white font-medium">{label}</Text>
    </Pressable>
  )
}
```

### Pattern 2: Tamagui + Custom Design Tokens
```tsx
// tamagui.config.ts
import { createTamagui } from 'tamagui'

const config = createTamagui({
  tokens: {
    color: {
      primary: '#6366F1',
      secondary: '#EC4899',
    },
    space: {
      sm: 8,
      md: 16,
      lg: 24,
    },
  },
  themes: {
    light: { background: '#FFFFFF' },
    dark: { background: '#0F172A' },
  },
})
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended library with justification
2. Installation and setup steps
3. Theme configuration example
4. Sample component implementations
5. Migration path (if applicable)
6. Performance considerations
7. Accessibility checklist
