---
name: typography-2026-playful-claymorphism
description: Soft, rounded typography perfect for Claymorphism design systems, language learning apps, kids apps, wellness, and gamification. Features Nunito, Quicksand, and SF Pro Rounded.
argument-hint: "[app-type] - e.g., \"language learning\", \"kids app\", \"wellness\", \"gamification\""
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit
---

# Playful Claymorphism Typography 2026

Soft, rounded, friendly typography designed for the Claymorphism design trend - perfect for Leviosa's language learning app.

## Design Philosophy

Claymorphism features:
- Soft, 3D clay-like surfaces
- Rounded corners and edges
- Playful, approachable aesthetics
- Tactile, touchable feel

Typography should match with:
- Rounded letterforms
- Friendly x-heights
- Soft terminals
- Balanced whitespace

## Featured Font Families

### Primary Rounded Sans

| Font | Style | Best For | License |
|------|-------|----------|---------|
| **Nunito** | Rounded, balanced | Primary UI | Free (Google) |
| **Quicksand** | Geometric rounded | Headings | Free (Google) |
| **Varela Round** | Friendly, simple | Buttons, labels | Free (Google) |
| **Comfortaa** | Geometric, stylish | Display text | Free (Google) |

### Premium Options

| Font | Style | Best For |
|------|-------|----------|
| SF Pro Rounded | Apple system | iOS native |
| Puffin Display | Puffy, 3D-like | Headlines |
| BR Cobane | Soft geometric | Premium apps |
| TT Norms Pro | Rounded grotesk | Modern UI |

### Complementary Options

| Font | Pairs With | Use Case |
|------|------------|----------|
| Nunito Sans | Nunito | Body alternative |
| DM Sans | Quicksand | Clean body |
| Plus Jakarta Sans | Comfortaa | Friendly body |

## Recommended Pairings

### 1. Leviosa Primary (Recommended)
```
Display: Quicksand Bold (700)
Heading: Nunito Bold (700)
Body: Nunito Regular (400)
Button: Nunito SemiBold (600)
Caption: Nunito Medium (500)
```

### 2. Soft Learning
```
Display: Comfortaa Bold (700)
Heading: Nunito Bold (700)
Body: Nunito Regular (400)
```

### 3. Playful Minimal
```
Display: Varela Round Regular (400)
Heading: Quicksand SemiBold (600)
Body: DM Sans Regular (400)
```

### 4. iOS Native Rounded
```
Heading: SF Pro Rounded Bold
Body: SF Pro Rounded Regular
Mono: SF Mono Rounded
```

## React Native Implementation

### 1. Install Dependencies

```bash
npx expo install expo-font \
  @expo-google-fonts/nunito \
  @expo-google-fonts/quicksand \
  @expo-google-fonts/varela-round \
  @expo-google-fonts/comfortaa
```

### 2. Font Loading

```typescript
// apps/mobile/app/_layout.tsx
import { useFonts } from 'expo-font';
import {
  Nunito_300Light,
  Nunito_400Regular,
  Nunito_500Medium,
  Nunito_600SemiBold,
  Nunito_700Bold,
  Nunito_800ExtraBold,
} from '@expo-google-fonts/nunito';
import {
  Quicksand_300Light,
  Quicksand_400Regular,
  Quicksand_500Medium,
  Quicksand_600SemiBold,
  Quicksand_700Bold,
} from '@expo-google-fonts/quicksand';
import { VarelaRound_400Regular } from '@expo-google-fonts/varela-round';
import {
  Comfortaa_300Light,
  Comfortaa_400Regular,
  Comfortaa_500Medium,
  Comfortaa_600SemiBold,
  Comfortaa_700Bold,
} from '@expo-google-fonts/comfortaa';
import * as SplashScreen from 'expo-splash-screen';
import { useEffect } from 'react';

SplashScreen.preventAutoHideAsync();

export default function RootLayout() {
  const [fontsLoaded] = useFonts({
    // Nunito family (primary)
    'Nunito-Light': Nunito_300Light,
    'Nunito-Regular': Nunito_400Regular,
    'Nunito-Medium': Nunito_500Medium,
    'Nunito-SemiBold': Nunito_600SemiBold,
    'Nunito-Bold': Nunito_700Bold,
    'Nunito-ExtraBold': Nunito_800ExtraBold,

    // Quicksand family (display)
    'Quicksand-Light': Quicksand_300Light,
    'Quicksand-Regular': Quicksand_400Regular,
    'Quicksand-Medium': Quicksand_500Medium,
    'Quicksand-SemiBold': Quicksand_600SemiBold,
    'Quicksand-Bold': Quicksand_700Bold,

    // Accent fonts
    'VarelaRound': VarelaRound_400Regular,
    'Comfortaa-Regular': Comfortaa_400Regular,
    'Comfortaa-Bold': Comfortaa_700Bold,
  });

  useEffect(() => {
    if (fontsLoaded) {
      SplashScreen.hideAsync();
    }
  }, [fontsLoaded]);

  if (!fontsLoaded) return null;

  return <Stack />;
}
```

## Design Tokens for Leviosa

```typescript
// packages/ui/src/tokens/typography-clay.ts
export const claymorphismTypography = {
  fonts: {
    // Display - for splash screens, hero text
    display: 'Quicksand-Bold',
    displayMedium: 'Quicksand-SemiBold',

    // Headings
    heading: 'Nunito-Bold',
    headingSemiBold: 'Nunito-SemiBold',

    // Body
    body: 'Nunito-Regular',
    bodyMedium: 'Nunito-Medium',

    // UI elements
    button: 'Nunito-SemiBold',
    label: 'Nunito-Medium',
    caption: 'Nunito-Regular',

    // Accent (optional)
    accent: 'VarelaRound',
  },

  sizes: {
    // Display - Large decorative text
    display1: {
      fontSize: 48,
      lineHeight: 56,
      letterSpacing: -0.5,
    },
    display2: {
      fontSize: 40,
      lineHeight: 48,
      letterSpacing: -0.3,
    },
    display3: {
      fontSize: 32,
      lineHeight: 40,
      letterSpacing: -0.2,
    },

    // Headings
    h1: { fontSize: 28, lineHeight: 36, letterSpacing: 0 },
    h2: { fontSize: 24, lineHeight: 32, letterSpacing: 0 },
    h3: { fontSize: 20, lineHeight: 28, letterSpacing: 0.1 },
    h4: { fontSize: 18, lineHeight: 24, letterSpacing: 0.1 },

    // Body
    bodyLarge: { fontSize: 18, lineHeight: 28, letterSpacing: 0.1 },
    body: { fontSize: 16, lineHeight: 26, letterSpacing: 0.2 },
    bodySmall: { fontSize: 14, lineHeight: 22, letterSpacing: 0.2 },

    // UI Elements
    button: { fontSize: 16, lineHeight: 20, letterSpacing: 0.3 },
    buttonSmall: { fontSize: 14, lineHeight: 18, letterSpacing: 0.3 },
    label: { fontSize: 14, lineHeight: 18, letterSpacing: 0.2 },
    caption: { fontSize: 12, lineHeight: 16, letterSpacing: 0.3 },

    // Gamification
    xpBadge: { fontSize: 14, lineHeight: 18, letterSpacing: 0.5 },
    streakCount: { fontSize: 24, lineHeight: 28, letterSpacing: 0 },
    levelIndicator: { fontSize: 12, lineHeight: 14, letterSpacing: 1 },
  },

  weights: {
    light: '300',
    regular: '400',
    medium: '500',
    semibold: '600',
    bold: '700',
    extrabold: '800',
  },
};

// Integration with Claymorphism design tokens
export const clayTypographyWithColors = {
  ...claymorphismTypography,

  // Text colors that work with clay surfaces
  colors: {
    onPink: '#8B4557',      // Text on pink clay
    onBlue: '#3D5A80',      // Text on blue clay
    onGreen: '#3D6B4F',     // Text on green clay
    onYellow: '#8B6914',    // Text on yellow clay
    onPurple: '#5B3D7A',    // Text on purple clay
    onOrange: '#8B5014',    // Text on orange clay

    // Standard colors
    primary: '#2D3748',     // Dark text
    secondary: '#4A5568',   // Medium text
    muted: '#718096',       // Light text
    inverse: '#FFFFFF',     // White text
  },
};
```

## Component Examples

### ClayText Component

```tsx
// packages/ui/src/components/ClayText.tsx
import { Text as RNText, TextStyle } from 'react-native';
import { claymorphismTypography as t } from '../tokens/typography-clay';

type ClayTextVariant =
  | 'display1' | 'display2' | 'display3'
  | 'h1' | 'h2' | 'h3' | 'h4'
  | 'bodyLarge' | 'body' | 'bodySmall'
  | 'button' | 'buttonSmall' | 'label' | 'caption'
  | 'xpBadge' | 'streakCount' | 'levelIndicator';

interface ClayTextProps {
  variant?: ClayTextVariant;
  display?: boolean;  // Use Quicksand
  accent?: boolean;   // Use VarelaRound
  color?: string;
  children: React.ReactNode;
  style?: TextStyle;
}

export function ClayText({
  variant = 'body',
  display = false,
  accent = false,
  color = '#2D3748',
  children,
  style
}: ClayTextProps) {
  const variantStyle = t.sizes[variant];

  // Determine font family
  let fontFamily = t.fonts.body;

  if (accent) {
    fontFamily = t.fonts.accent;
  } else if (display || variant.startsWith('display')) {
    fontFamily = variant === 'display1' ? t.fonts.display : t.fonts.displayMedium;
  } else if (variant.startsWith('h')) {
    fontFamily = t.fonts.heading;
  } else if (variant === 'button' || variant === 'buttonSmall') {
    fontFamily = t.fonts.button;
  } else if (variant === 'label') {
    fontFamily = t.fonts.label;
  }

  return (
    <RNText style={[variantStyle, { fontFamily, color }, style]}>
      {children}
    </RNText>
  );
}
```

### ClayButton with Typography

```tsx
// packages/ui/src/components/ClayButton.tsx
import { Pressable, StyleSheet, ViewStyle } from 'react-native';
import Animated, {
  useAnimatedStyle,
  useSharedValue,
  withSpring
} from 'react-native-reanimated';
import { ClayText } from './ClayText';
import { clayTokens } from '../tokens/clay';

interface ClayButtonProps {
  label: string;
  color?: keyof typeof clayTokens.colors;
  size?: 'small' | 'medium' | 'large';
  onPress?: () => void;
  style?: ViewStyle;
}

export function ClayButton({
  label,
  color = 'pink',
  size = 'medium',
  onPress,
  style
}: ClayButtonProps) {
  const scale = useSharedValue(1);
  const colorTokens = clayTokens.colors[color];

  const animatedStyle = useAnimatedStyle(() => ({
    transform: [{ scale: scale.value }],
  }));

  const handlePressIn = () => {
    scale.value = withSpring(0.98, { damping: 15, stiffness: 400 });
  };

  const handlePressOut = () => {
    scale.value = withSpring(1, { damping: 15, stiffness: 400 });
  };

  const sizeStyles = {
    small: { paddingVertical: 10, paddingHorizontal: 16 },
    medium: { paddingVertical: 14, paddingHorizontal: 24 },
    large: { paddingVertical: 18, paddingHorizontal: 32 },
  };

  return (
    <Pressable
      onPress={onPress}
      onPressIn={handlePressIn}
      onPressOut={handlePressOut}
    >
      <Animated.View
        style={[
          styles.button,
          sizeStyles[size],
          {
            backgroundColor: colorTokens.base,
            shadowColor: colorTokens.shadow,
          },
          animatedStyle,
          style,
        ]}
      >
        <ClayText
          variant={size === 'small' ? 'buttonSmall' : 'button'}
          color={`#${color === 'yellow' ? '8B6914' : '4A5568'}`}
        >
          {label}
        </ClayText>
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  button: {
    borderRadius: 16,
    shadowOffset: { width: 4, height: 4 },
    shadowOpacity: 1,
    shadowRadius: 8,
    elevation: 4,
  },
});
```

### XP Badge Component

```tsx
// packages/ui/src/components/XPBadge.tsx
import { View, StyleSheet } from 'react-native';
import { ClayText } from './ClayText';
import { clayTokens } from '../tokens/clay';

interface XPBadgeProps {
  xp: number;
  color?: keyof typeof clayTokens.colors;
}

export function XPBadge({ xp, color = 'yellow' }: XPBadgeProps) {
  const colorTokens = clayTokens.colors[color];

  return (
    <View style={[styles.badge, { backgroundColor: colorTokens.base }]}>
      <ClayText variant="xpBadge" color="#8B6914">
        +{xp} XP
      </ClayText>
    </View>
  );
}

const styles = StyleSheet.create({
  badge: {
    paddingVertical: 6,
    paddingHorizontal: 12,
    borderRadius: 20,
  },
});
```

## Color + Typography Pairing

```typescript
// Recommended text colors for each clay background
export const clayTextColors = {
  pink: {
    background: '#FFE5EC',
    heading: '#8B4557',
    body: '#6B3344',
    muted: '#A86B7A',
  },
  blue: {
    background: '#E0F4FF',
    heading: '#3D5A80',
    body: '#2D4A6F',
    muted: '#6B8BA8',
  },
  green: {
    background: '#E5FFE5',
    heading: '#3D6B4F',
    body: '#2D5B3F',
    muted: '#6BA87A',
  },
  yellow: {
    background: '#FFF8E0',
    heading: '#8B6914',
    body: '#6B5914',
    muted: '#A89B6B',
  },
  purple: {
    background: '#F3E5FF',
    heading: '#5B3D7A',
    body: '#4B2D6A',
    muted: '#8B6BA8',
  },
  orange: {
    background: '#FFF0E5',
    heading: '#8B5014',
    body: '#6B4014',
    muted: '#A88B6B',
  },
};
```

## Accessibility Notes

- Nunito has excellent readability at small sizes
- Rounded fonts are more approachable for learners
- Ensure sufficient contrast on pastel backgrounds
- Test with dyslexia-friendly settings enabled

## Font Sources

- **Nunito**: [Google Fonts](https://fonts.google.com/specimen/Nunito)
- **Quicksand**: [Google Fonts](https://fonts.google.com/specimen/Quicksand)
- **Varela Round**: [Google Fonts](https://fonts.google.com/specimen/Varela+Round)
- **Comfortaa**: [Google Fonts](https://fonts.google.com/specimen/Comfortaa)

## App Examples Using Rounded Typography

| App | Font Style | Use Case |
|-----|------------|----------|
| Duolingo | Custom rounded | Language learning |
| Headspace | Soft geometric | Wellness |
| Calm | Rounded sans | Meditation |
| Khan Academy | Friendly sans | Education |
| Nintendo | Custom rounded | Gaming |
