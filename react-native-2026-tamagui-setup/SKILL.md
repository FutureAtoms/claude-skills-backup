---
name: react-native-2026-tamagui-setup
description: Set up and configure Tamagui with Expo for React Native - theme configuration, compiler optimization, and component patterns
argument-hint: "[project name or configuration requirements]"
allowed-tools: Read, Glob, Grep, WebSearch, Bash
---

# Tamagui Setup with Expo (2026)

Configure Tamagui for: $ARGUMENTS

## Expert Knowledge

You are a Tamagui specialist with expertise in:
- Tamagui compiler optimizations
- Theme configuration and tokens
- Expo integration
- Web + Native shared code
- Performance tuning

## Installation

```bash
# Core Tamagui packages
npx expo install tamagui @tamagui/config @tamagui/babel-plugin

# Required for animations
npx expo install react-native-reanimated

# Required for web
npx expo install react-native-web
```

## Configuration

### babel.config.js

```js
module.exports = function (api) {
  api.cache(true)
  return {
    presets: ['babel-preset-expo'],
    plugins: [
      [
        '@tamagui/babel-plugin',
        {
          components: ['tamagui'],
          config: './tamagui.config.ts',
          logTimings: true,
          disableExtraction: process.env.NODE_ENV === 'development',
        },
      ],
      'react-native-reanimated/plugin',
    ],
  }
}
```

### tamagui.config.ts

```typescript
import { createTamagui } from 'tamagui'
import { createInterFont } from '@tamagui/font-inter'
import { shorthands } from '@tamagui/shorthands'
import { themes, tokens } from '@tamagui/themes'
import { createMedia } from '@tamagui/react-native-media-driver'

const headingFont = createInterFont({
  size: {
    1: 12,
    2: 14,
    3: 16,
    4: 18,
    5: 20,
    6: 24,
    7: 28,
    8: 32,
    9: 40,
    10: 48,
  },
  weight: {
    4: '400',
    6: '600',
    7: '700',
  },
  letterSpacing: {
    4: 0,
    5: -0.5,
    6: -1,
  },
})

const bodyFont = createInterFont({
  size: {
    1: 12,
    2: 14,
    3: 16,
    4: 18,
    5: 20,
  },
  weight: {
    1: '400',
    2: '500',
    3: '600',
  },
})

// Custom tokens
const customTokens = {
  ...tokens,
  color: {
    ...tokens.color,
    // Brand colors
    primary: '#6366F1',
    primaryLight: '#818CF8',
    primaryDark: '#4F46E5',
    // Semantic
    success: '#10B981',
    warning: '#F59E0B',
    error: '#EF4444',
  },
  space: {
    ...tokens.space,
    // Custom spacing
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
  },
  radius: {
    ...tokens.radius,
    sm: 4,
    md: 8,
    lg: 12,
    xl: 16,
    full: 9999,
  },
}

// Custom themes
const lightTheme = {
  background: '#FFFFFF',
  backgroundHover: '#F9FAFB',
  backgroundPress: '#F3F4F6',
  backgroundFocus: '#F9FAFB',
  color: '#111827',
  colorHover: '#1F2937',
  colorPress: '#374151',
  borderColor: '#E5E7EB',
  primary: '#6366F1',
  primaryHover: '#4F46E5',
}

const darkTheme = {
  background: '#0F172A',
  backgroundHover: '#1E293B',
  backgroundPress: '#334155',
  backgroundFocus: '#1E293B',
  color: '#F9FAFB',
  colorHover: '#F3F4F6',
  colorPress: '#E5E7EB',
  borderColor: '#334155',
  primary: '#818CF8',
  primaryHover: '#A5B4FC',
}

const media = createMedia({
  xs: { maxWidth: 660 },
  sm: { maxWidth: 800 },
  md: { maxWidth: 1020 },
  lg: { maxWidth: 1280 },
  xl: { maxWidth: 1420 },
  xxl: { maxWidth: 1600 },
  gtXs: { minWidth: 660 + 1 },
  gtSm: { minWidth: 800 + 1 },
  gtMd: { minWidth: 1020 + 1 },
  gtLg: { minWidth: 1280 + 1 },
  short: { maxHeight: 820 },
  tall: { minHeight: 820 },
  hoverNone: { hover: 'none' },
  pointerCoarse: { pointer: 'coarse' },
})

const config = createTamagui({
  defaultFont: 'body',
  shouldAddPrefersColorThemes: true,
  themeClassNameOnRoot: true,
  shorthands,
  fonts: {
    heading: headingFont,
    body: bodyFont,
  },
  tokens: customTokens,
  themes: {
    ...themes,
    light: {
      ...themes.light,
      ...lightTheme,
    },
    dark: {
      ...themes.dark,
      ...darkTheme,
    },
  },
  media,
})

export type AppConfig = typeof config

declare module 'tamagui' {
  interface TamaguiCustomConfig extends AppConfig {}
}

export default config
```

### App Setup

```tsx
// src/app/_layout.tsx
import { useEffect } from 'react'
import { useColorScheme } from 'react-native'
import { useFonts } from 'expo-font'
import { SplashScreen, Stack } from 'expo-router'
import { TamaguiProvider, Theme } from 'tamagui'
import config from '../tamagui.config'

SplashScreen.preventAutoHideAsync()

export default function RootLayout() {
  const colorScheme = useColorScheme()

  const [loaded] = useFonts({
    Inter: require('@tamagui/font-inter/otf/Inter-Medium.otf'),
    InterBold: require('@tamagui/font-inter/otf/Inter-Bold.otf'),
  })

  useEffect(() => {
    if (loaded) {
      SplashScreen.hideAsync()
    }
  }, [loaded])

  if (!loaded) {
    return null
  }

  return (
    <TamaguiProvider config={config} defaultTheme={colorScheme ?? 'light'}>
      <Theme name={colorScheme ?? 'light'}>
        <Stack />
      </Theme>
    </TamaguiProvider>
  )
}
```

## Component Patterns

### Basic Components

```tsx
import { Button, H1, Paragraph, XStack, YStack, Card } from 'tamagui'

function LessonCard({ title, description, onPress }) {
  return (
    <Card
      elevate
      size="$4"
      bordered
      animation="bouncy"
      scale={0.9}
      hoverStyle={{ scale: 0.925 }}
      pressStyle={{ scale: 0.875 }}
      onPress={onPress}
    >
      <Card.Header padded>
        <H1 size="$5">{title}</H1>
        <Paragraph theme="alt2">{description}</Paragraph>
      </Card.Header>
      <Card.Footer padded>
        <XStack flex={1} />
        <Button borderRadius="$10" onPress={onPress}>
          Start
        </Button>
      </Card.Footer>
    </Card>
  )
}
```

### Styled Components

```tsx
import { styled, View, Text, GetProps } from 'tamagui'

const StyledCard = styled(View, {
  name: 'StyledCard',
  backgroundColor: '$background',
  borderRadius: '$lg',
  padding: '$md',
  borderWidth: 1,
  borderColor: '$borderColor',

  variants: {
    elevated: {
      true: {
        shadowColor: '$shadowColor',
        shadowOffset: { width: 0, height: 2 },
        shadowOpacity: 0.1,
        shadowRadius: 4,
        elevation: 3,
      },
    },
    size: {
      sm: {
        padding: '$sm',
      },
      md: {
        padding: '$md',
      },
      lg: {
        padding: '$lg',
      },
    },
  } as const,

  defaultVariants: {
    elevated: false,
    size: 'md',
  },
})

type StyledCardProps = GetProps<typeof StyledCard>

export function MyCard({ children, ...props }: StyledCardProps) {
  return <StyledCard {...props}>{children}</StyledCard>
}
```

### Theme Switching

```tsx
import { useThemeSetting, Button, XStack } from 'tamagui'
import { Moon, Sun } from '@tamagui/lucide-icons'

function ThemeToggle() {
  const { current, toggle } = useThemeSetting()

  return (
    <Button
      size="$3"
      circular
      icon={current === 'dark' ? Sun : Moon}
      onPress={toggle}
    />
  )
}
```

### Responsive Design

```tsx
import { YStack, Text } from 'tamagui'

function ResponsiveLayout() {
  return (
    <YStack
      padding="$4"
      // Responsive padding
      $sm={{ padding: '$2' }}
      $gtMd={{ padding: '$6' }}
    >
      <Text
        fontSize="$6"
        // Responsive font size
        $sm={{ fontSize: '$4' }}
        $gtMd={{ fontSize: '$8' }}
      >
        Responsive Text
      </Text>
    </YStack>
  )
}
```

### Animations

```tsx
import { YStack, styled } from 'tamagui'

const AnimatedCard = styled(YStack, {
  animation: 'bouncy',
  enterStyle: {
    opacity: 0,
    scale: 0.9,
    y: 10,
  },
  exitStyle: {
    opacity: 0,
    scale: 0.95,
    y: 5,
  },
})

// Usage
<AnimatedCard>
  <Text>Animated content</Text>
</AnimatedCard>
```

## Performance Optimization

### Compiler Settings

```js
// babel.config.js
{
  plugins: [
    [
      '@tamagui/babel-plugin',
      {
        components: ['tamagui'],
        config: './tamagui.config.ts',
        // Enable extraction in production
        disableExtraction: process.env.NODE_ENV === 'development',
        // Log compilation times
        logTimings: true,
        // Exclude certain components from optimization
        exclude: /node_modules/,
      },
    ],
  ],
}
```

### Bundle Analysis

```bash
# Check bundle size impact
npx expo export --platform web
npx source-map-explorer dist/_expo/static/js/**/*.js
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Installation commands
2. Configuration files
3. Theme customization
4. Component examples
5. Responsive patterns
6. Animation setup
7. Performance tips
