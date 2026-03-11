---
name: typography-2026-variable-fonts
description: Guide to variable fonts for responsive typography. Covers Inter Variable, Roboto Flex, and performance optimization with single font files supporting multiple weights and widths.
argument-hint: "[use-case] - e.g., \"responsive text\", \"performance\", \"animation\""
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit
---

# Variable Fonts Typography 2026

Single font files with multiple axes for weight, width, slant, and optical size. The future of responsive, performant typography.

## What Are Variable Fonts?

Variable fonts contain the entire font family in a single file with adjustable axes:
- **Weight**: 100 (Thin) to 900 (Black)
- **Width**: Condensed to Expanded
- **Slant/Italic**: Upright to Italic
- **Optical Size**: Optimized for display vs. text sizes

### Benefits

| Aspect | Traditional | Variable |
|--------|-------------|----------|
| Files | 8-16 font files | 1-2 files |
| Size | ~400-800KB total | ~150-300KB |
| Flexibility | Fixed weights | Infinite weights |
| Animation | Not possible | Smooth transitions |

## Featured Variable Fonts

### Premium Variable Fonts

| Font | Axes | Best For | License |
|------|------|----------|---------|
| **Inter Variable** | wght, ital | UI, SaaS | Free |
| **Roboto Flex** | wght, wdth, opsz, GRAD | Android, adaptable | Free (Google) |
| **Plus Jakarta Sans** | wght | Modern startups | Free |
| **Source Sans 3** | wght, ital | Multi-language | Free (Adobe) |

### Display Variable Fonts

| Font | Axes | Best For |
|------|------|----------|
| Fraunces | wght, opsz, SOFT, WONK | Editorial |
| Recursive | wght, CASL, MONO, slnt | Code + UI |
| Epilogue | wght | Modern headlines |
| Manrope | wght | Tech products |

## Variable Axes Reference

### Weight Axis (wght)
```
100 - Thin
200 - Extra Light
300 - Light
400 - Regular
500 - Medium
600 - Semi Bold
700 - Bold
800 - Extra Bold
900 - Black
```

### Width Axis (wdth)
```
75 - Condensed
100 - Normal
125 - Expanded
```

### Optical Size (opsz)
```
8-14 - Small text (more spacing, thicker strokes)
14-24 - Body text (balanced)
24-72 - Display (tighter, refined details)
```

## React Native Implementation

### 1. Using Google Fonts Variable

```bash
npx expo install expo-font @expo-google-fonts/inter
```

```typescript
// Note: Expo Google Fonts provides static weights
// For true variable fonts, download from source
import {
  Inter_100Thin,
  Inter_200ExtraLight,
  Inter_300Light,
  Inter_400Regular,
  Inter_500Medium,
  Inter_600SemiBold,
  Inter_700Bold,
  Inter_800ExtraBold,
  Inter_900Black,
} from '@expo-google-fonts/inter';

const [fontsLoaded] = useFonts({
  'Inter-Thin': Inter_100Thin,
  'Inter-ExtraLight': Inter_200ExtraLight,
  'Inter-Light': Inter_300Light,
  'Inter-Regular': Inter_400Regular,
  'Inter-Medium': Inter_500Medium,
  'Inter-SemiBold': Inter_600SemiBold,
  'Inter-Bold': Inter_700Bold,
  'Inter-ExtraBold': Inter_800ExtraBold,
  'Inter-Black': Inter_900Black,
});
```

### 2. True Variable Font Loading

Download variable font files and add to `assets/fonts/`:

```typescript
// apps/mobile/app/_layout.tsx
import { useFonts } from 'expo-font';

const [fontsLoaded] = useFonts({
  // Single variable font file
  'Inter-Variable': require('../assets/fonts/Inter-VariableFont_slnt,wght.ttf'),
  'RobotoFlex-Variable': require('../assets/fonts/RobotoFlex-VariableFont_GRAD,XTRA,YOPQ,YTAS,YTDE,YTFI,YTLC,YTUC,opsz,slnt,wdth,wght.ttf'),
});
```

### 3. Using Variable Font Weights

```typescript
// packages/ui/src/hooks/useVariableFont.ts
import { useMemo } from 'react';
import { TextStyle } from 'react-native';

interface VariableFontOptions {
  weight?: number; // 100-900
  italic?: boolean;
}

export function useVariableFont(
  fontFamily: string,
  options: VariableFontOptions = {}
): TextStyle {
  const { weight = 400, italic = false } = options;

  return useMemo(() => {
    // Map weight to closest available
    const weightMap: Record<number, string> = {
      100: 'Thin',
      200: 'ExtraLight',
      300: 'Light',
      400: 'Regular',
      500: 'Medium',
      600: 'SemiBold',
      700: 'Bold',
      800: 'ExtraBold',
      900: 'Black',
    };

    const closestWeight = Object.keys(weightMap)
      .map(Number)
      .reduce((prev, curr) =>
        Math.abs(curr - weight) < Math.abs(prev - weight) ? curr : prev
      );

    return {
      fontFamily: `${fontFamily}-${weightMap[closestWeight]}`,
      fontStyle: italic ? 'italic' : 'normal',
    };
  }, [fontFamily, weight, italic]);
}
```

## Design Tokens

```typescript
// packages/ui/src/tokens/typography-variable.ts
export const variableTypography = {
  // Font family (using Inter as example)
  fontFamily: 'Inter',

  // Weight scale with semantic names
  weights: {
    thin: 100,
    extraLight: 200,
    light: 300,
    regular: 400,
    medium: 500,
    semiBold: 600,
    bold: 700,
    extraBold: 800,
    black: 900,
  },

  // Responsive size scale
  sizes: {
    // Display - use heavier weights
    display1: {
      fontSize: 56,
      lineHeight: 64,
      letterSpacing: -1.5,
      fontWeight: 700,
    },
    display2: {
      fontSize: 44,
      lineHeight: 52,
      letterSpacing: -1,
      fontWeight: 600,
    },

    // Headings
    h1: { fontSize: 32, lineHeight: 40, letterSpacing: -0.5, fontWeight: 600 },
    h2: { fontSize: 24, lineHeight: 32, letterSpacing: -0.3, fontWeight: 600 },
    h3: { fontSize: 20, lineHeight: 28, letterSpacing: 0, fontWeight: 600 },
    h4: { fontSize: 17, lineHeight: 24, letterSpacing: 0, fontWeight: 600 },

    // Body
    bodyLarge: { fontSize: 18, lineHeight: 28, fontWeight: 400 },
    body: { fontSize: 16, lineHeight: 24, fontWeight: 400 },
    bodySmall: { fontSize: 14, lineHeight: 20, fontWeight: 400 },

    // UI
    button: { fontSize: 15, lineHeight: 20, fontWeight: 600, letterSpacing: 0.2 },
    label: { fontSize: 13, lineHeight: 16, fontWeight: 500, letterSpacing: 0.1 },
    caption: { fontSize: 12, lineHeight: 16, fontWeight: 400 },
  },

  // Optical size adjustments
  opticalSize: {
    micro: { letterSpacing: 0.5, fontWeight: 500 },  // < 12px
    small: { letterSpacing: 0.2, fontWeight: 400 },  // 12-16px
    body: { letterSpacing: 0, fontWeight: 400 },     // 16-20px
    display: { letterSpacing: -0.5, fontWeight: 400 }, // > 20px
  },
};
```

## Responsive Typography Hook

```typescript
// packages/ui/src/hooks/useResponsiveType.ts
import { useWindowDimensions } from 'react-native';
import { variableTypography } from '../tokens/typography-variable';

type TextVariant = keyof typeof variableTypography.sizes;

interface ResponsiveOptions {
  scaleWithScreen?: boolean;
  minSize?: number;
  maxSize?: number;
}

export function useResponsiveType(
  variant: TextVariant,
  options: ResponsiveOptions = {}
) {
  const { width } = useWindowDimensions();
  const { scaleWithScreen = true, minSize = 12, maxSize = 72 } = options;

  const baseStyle = variableTypography.sizes[variant];

  if (!scaleWithScreen) {
    return baseStyle;
  }

  // Scale factor based on screen width (375px = base)
  const scaleFactor = Math.min(Math.max(width / 375, 0.85), 1.3);

  const scaledSize = Math.min(
    Math.max(baseStyle.fontSize * scaleFactor, minSize),
    maxSize
  );

  return {
    ...baseStyle,
    fontSize: scaledSize,
    lineHeight: scaledSize * (baseStyle.lineHeight / baseStyle.fontSize),
  };
}
```

## Component Example

```tsx
// packages/ui/src/components/VariableText.tsx
import { Text as RNText, TextStyle } from 'react-native';
import { variableTypography as t } from '../tokens/typography-variable';

type TextVariant = keyof typeof t.sizes;

interface VariableTextProps {
  variant?: TextVariant;
  weight?: keyof typeof t.weights;
  children: React.ReactNode;
  style?: TextStyle;
}

export function VariableText({
  variant = 'body',
  weight,
  children,
  style
}: VariableTextProps) {
  const variantStyle = t.sizes[variant];

  // Use specified weight or variant's default
  const fontWeight = weight
    ? t.weights[weight]
    : variantStyle.fontWeight || t.weights.regular;

  // Map numeric weight to font family suffix
  const weightSuffix = {
    100: 'Thin',
    200: 'ExtraLight',
    300: 'Light',
    400: 'Regular',
    500: 'Medium',
    600: 'SemiBold',
    700: 'Bold',
    800: 'ExtraBold',
    900: 'Black',
  }[fontWeight as number] || 'Regular';

  return (
    <RNText
      style={[
        {
          fontFamily: `${t.fontFamily}-${weightSuffix}`,
          fontSize: variantStyle.fontSize,
          lineHeight: variantStyle.lineHeight,
          letterSpacing: variantStyle.letterSpacing || 0,
        },
        style
      ]}
    >
      {children}
    </RNText>
  );
}
```

## Animated Weight Transitions

```tsx
// packages/ui/src/components/AnimatedWeight.tsx
import Animated, {
  useAnimatedProps,
  withTiming,
  useSharedValue,
} from 'react-native-reanimated';
import { useEffect } from 'react';

// Note: True variable font animation requires native module
// This approximates with weight switching

interface AnimatedWeightTextProps {
  children: string;
  targetWeight: number;
  duration?: number;
}

export function AnimatedWeightText({
  children,
  targetWeight,
  duration = 300
}: AnimatedWeightTextProps) {
  const weight = useSharedValue(400);

  useEffect(() => {
    weight.value = withTiming(targetWeight, { duration });
  }, [targetWeight]);

  // For true animation, use react-native-skia or native modules
  // This is a simplified version

  return (
    <VariableText weight={getClosestWeight(targetWeight)}>
      {children}
    </VariableText>
  );
}

function getClosestWeight(target: number): keyof typeof variableTypography.weights {
  const weights = [100, 200, 300, 400, 500, 600, 700, 800, 900];
  const closest = weights.reduce((prev, curr) =>
    Math.abs(curr - target) < Math.abs(prev - target) ? curr : prev
  );

  const map: Record<number, keyof typeof variableTypography.weights> = {
    100: 'thin',
    200: 'extraLight',
    300: 'light',
    400: 'regular',
    500: 'medium',
    600: 'semiBold',
    700: 'bold',
    800: 'extraBold',
    900: 'black',
  };

  return map[closest];
}
```

## Performance Considerations

```typescript
// Best practices for variable fonts in React Native

// 1. Preload fonts at app start
// 2. Use font subsets for specific character ranges
// 3. Consider static fonts for unchanging weights

// Font loading with subset
const [fontsLoaded] = useFonts({
  // Latin subset only (~50KB vs ~200KB)
  'Inter-Variable': require('../assets/fonts/Inter-Variable-Latin.ttf'),
});

// 4. Cache font metrics
const fontMetricsCache = new Map<string, TextMetrics>();
```

## Font Sources

- **Inter Variable**: [rsms.me/inter](https://rsms.me/inter/)
- **Roboto Flex**: [Google Fonts](https://fonts.google.com/specimen/Roboto+Flex)
- **Source Sans 3**: [Adobe Fonts](https://fonts.adobe.com/fonts/source-sans)
- **Plus Jakarta Sans**: [Google Fonts](https://fonts.google.com/specimen/Plus+Jakarta+Sans)

## Browser/Platform Support

| Platform | Variable Font Support |
|----------|----------------------|
| iOS 11+ | Full support |
| Android 8.0+ | Full support |
| React Native | Via custom fonts |
| Expo | Via expo-font |

## Variable Font Showcase

| Font | Axes | File Size | Best For |
|------|------|-----------|----------|
| Inter | wght, slnt | ~300KB | UI, general |
| Roboto Flex | 12 axes | ~1MB | Maximum flexibility |
| Fraunces | wght, opsz, SOFT, WONK | ~400KB | Editorial |
| Recursive | wght, CASL, MONO, slnt | ~500KB | Code + design |
