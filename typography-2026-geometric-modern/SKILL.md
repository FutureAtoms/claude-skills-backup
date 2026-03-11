---
name: typography-2026-geometric-modern
description: Bold geometric sans-serif typography for modern brands, streaming services, and tech products. Features Futura, Montserrat, Poppins, and Proxima Nova.
argument-hint: "[brand-type] - e.g., \"streaming app\", \"brand identity\", \"marketing site\""
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit
---

# Geometric Modern Typography 2026

Bold, geometric sans-serifs that dominate modern branding - from Netflix to Spotify to Adobe.

## Design Philosophy

Geometric fonts feature:
- Perfect circles and straight lines
- Uniform stroke widths
- Mathematical proportions
- Modern, confident appearance
- Strong visual impact

## Featured Font Families

### Classic Geometric

| Font | Style | Best For | License |
|------|-------|----------|---------|
| **Futura** | Original geometric | Luxury branding | Commercial |
| **Proxima Nova** | Versatile geometric | Enterprise SaaS | Commercial |
| **Century Gothic** | Elegant geometric | Corporate | Commercial |
| **Avenir** | Humanist geometric | Premium apps | Commercial |

### Free Geometric Alternatives

| Font | Similar To | Best For | License |
|------|------------|----------|---------|
| **Montserrat** | Gotham | Bold headlines | Free (Google) |
| **Poppins** | Futura | Friendly modern | Free (Google) |
| **Nunito Sans** | Proxima Nova | UI text | Free (Google) |
| **Manrope** | Circular | Tech products | Free (Google) |

### Display Geometric

| Font | Style | Best For |
|------|-------|----------|
| Raleway | Elegant thin | Fashion tech |
| Josefin Sans | Art deco | Creative brands |
| Comfortaa | Rounded geometric | Playful brands |
| Exo 2 | Futuristic | Gaming, tech |

## Recommended Pairings

### 1. Bold Brand (Netflix/Spotify style)
```
Headlines: Montserrat Black (900)
Subheads: Montserrat Bold (700)
Body: Montserrat Regular (400)
Caption: Montserrat Medium (500)
```

### 2. Friendly Modern (Airbnb style)
```
Headlines: Poppins SemiBold (600)
Subheads: Poppins Medium (500)
Body: Poppins Regular (400)
Serif Accent: Lora Regular (for emphasis)
```

### 3. Professional Tech
```
Headlines: Manrope Bold (700)
Body: Manrope Regular (400)
Mono: JetBrains Mono
```

### 4. Elegant Geometric
```
Headlines: Raleway SemiBold (600)
Body: Raleway Regular (400)
Serif Accent: Merriweather
```

## React Native Implementation

### 1. Install Dependencies

```bash
npx expo install expo-font \
  @expo-google-fonts/montserrat \
  @expo-google-fonts/poppins \
  @expo-google-fonts/manrope \
  @expo-google-fonts/raleway
```

### 2. Font Loading

```typescript
// apps/mobile/app/_layout.tsx
import { useFonts } from 'expo-font';
import {
  Montserrat_300Light,
  Montserrat_400Regular,
  Montserrat_500Medium,
  Montserrat_600SemiBold,
  Montserrat_700Bold,
  Montserrat_800ExtraBold,
  Montserrat_900Black,
} from '@expo-google-fonts/montserrat';
import {
  Poppins_300Light,
  Poppins_400Regular,
  Poppins_500Medium,
  Poppins_600SemiBold,
  Poppins_700Bold,
} from '@expo-google-fonts/poppins';
import {
  Manrope_400Regular,
  Manrope_500Medium,
  Manrope_600SemiBold,
  Manrope_700Bold,
  Manrope_800ExtraBold,
} from '@expo-google-fonts/manrope';

export default function RootLayout() {
  const [fontsLoaded] = useFonts({
    // Montserrat family
    'Montserrat-Light': Montserrat_300Light,
    'Montserrat-Regular': Montserrat_400Regular,
    'Montserrat-Medium': Montserrat_500Medium,
    'Montserrat-SemiBold': Montserrat_600SemiBold,
    'Montserrat-Bold': Montserrat_700Bold,
    'Montserrat-ExtraBold': Montserrat_800ExtraBold,
    'Montserrat-Black': Montserrat_900Black,

    // Poppins family
    'Poppins-Light': Poppins_300Light,
    'Poppins-Regular': Poppins_400Regular,
    'Poppins-Medium': Poppins_500Medium,
    'Poppins-SemiBold': Poppins_600SemiBold,
    'Poppins-Bold': Poppins_700Bold,

    // Manrope family
    'Manrope-Regular': Manrope_400Regular,
    'Manrope-Medium': Manrope_500Medium,
    'Manrope-SemiBold': Manrope_600SemiBold,
    'Manrope-Bold': Manrope_700Bold,
    'Manrope-ExtraBold': Manrope_800ExtraBold,
  });

  // ... splash screen handling
}
```

## Design Tokens

```typescript
// packages/ui/src/tokens/typography-geometric.ts
export const geometricTypography = {
  fonts: {
    // Display - Heavy impact
    display: 'Montserrat-Black',
    displayBold: 'Montserrat-ExtraBold',

    // Headings
    heading: 'Montserrat-Bold',
    headingSemiBold: 'Montserrat-SemiBold',

    // Body
    body: 'Poppins-Regular',
    bodyMedium: 'Poppins-Medium',
    bodyLight: 'Poppins-Light',

    // UI elements
    button: 'Poppins-SemiBold',
    label: 'Montserrat-Medium',
    caption: 'Poppins-Regular',

    // Alternative (Manrope)
    alt: 'Manrope-Regular',
    altBold: 'Manrope-Bold',
  },

  sizes: {
    // Display - Maximum impact
    display1: {
      fontSize: 64,
      lineHeight: 72,
      letterSpacing: -2,
    },
    display2: {
      fontSize: 48,
      lineHeight: 56,
      letterSpacing: -1.5,
    },
    display3: {
      fontSize: 40,
      lineHeight: 48,
      letterSpacing: -1,
    },

    // Headings - Bold and clear
    h1: { fontSize: 32, lineHeight: 40, letterSpacing: -0.5 },
    h2: { fontSize: 24, lineHeight: 32, letterSpacing: -0.3 },
    h3: { fontSize: 20, lineHeight: 28, letterSpacing: 0 },
    h4: { fontSize: 18, lineHeight: 24, letterSpacing: 0 },
    h5: { fontSize: 16, lineHeight: 22, letterSpacing: 0.1 },

    // Body
    bodyLarge: { fontSize: 18, lineHeight: 28, letterSpacing: 0.1 },
    body: { fontSize: 16, lineHeight: 26, letterSpacing: 0.2 },
    bodySmall: { fontSize: 14, lineHeight: 22, letterSpacing: 0.2 },

    // UI Elements
    button: { fontSize: 16, lineHeight: 20, letterSpacing: 0.5 },
    buttonSmall: { fontSize: 14, lineHeight: 18, letterSpacing: 0.4 },
    label: { fontSize: 12, lineHeight: 16, letterSpacing: 0.8, textTransform: 'uppercase' },
    caption: { fontSize: 12, lineHeight: 18, letterSpacing: 0.2 },

    // Badge/Tag
    tag: { fontSize: 11, lineHeight: 14, letterSpacing: 0.5 },
  },

  weights: {
    light: '300',
    regular: '400',
    medium: '500',
    semibold: '600',
    bold: '700',
    extrabold: '800',
    black: '900',
  },
};
```

## Component Examples

### Geometric Text Component

```tsx
// packages/ui/src/components/GeometricText.tsx
import { Text as RNText, TextStyle } from 'react-native';
import { geometricTypography as t } from '../tokens/typography-geometric';

type GeometricVariant =
  | 'display1' | 'display2' | 'display3'
  | 'h1' | 'h2' | 'h3' | 'h4' | 'h5'
  | 'bodyLarge' | 'body' | 'bodySmall'
  | 'button' | 'buttonSmall' | 'label' | 'caption' | 'tag';

interface GeometricTextProps {
  variant?: GeometricVariant;
  weight?: keyof typeof t.weights;
  color?: string;
  uppercase?: boolean;
  children: React.ReactNode;
  style?: TextStyle;
}

export function GeometricText({
  variant = 'body',
  weight,
  color = '#1a1a1a',
  uppercase = false,
  children,
  style
}: GeometricTextProps) {
  const variantStyle = t.sizes[variant];
  const isDisplay = variant.startsWith('display');
  const isHeading = variant.startsWith('h') || isDisplay;
  const isLabel = variant === 'label' || variant === 'tag';

  // Determine font family based on variant
  let fontFamily: string;

  if (isDisplay) {
    fontFamily = variant === 'display1' ? t.fonts.display : t.fonts.displayBold;
  } else if (isHeading) {
    fontFamily = t.fonts.heading;
  } else if (variant.includes('button')) {
    fontFamily = t.fonts.button;
  } else if (isLabel) {
    fontFamily = t.fonts.label;
  } else {
    fontFamily = weight === 'medium' ? t.fonts.bodyMedium : t.fonts.body;
  }

  return (
    <RNText
      style={[
        variantStyle,
        {
          fontFamily,
          color,
          textTransform: uppercase || isLabel ? 'uppercase' : 'none',
        },
        style
      ]}
    >
      {children}
    </RNText>
  );
}
```

### Hero Section Component

```tsx
// packages/ui/src/components/HeroSection.tsx
import { View, StyleSheet, ImageBackground } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { GeometricText } from './GeometricText';

interface HeroSectionProps {
  title: string;
  subtitle?: string;
  backgroundImage?: string;
  ctaLabel?: string;
  onCtaPress?: () => void;
}

export function HeroSection({
  title,
  subtitle,
  backgroundImage,
  ctaLabel,
  onCtaPress
}: HeroSectionProps) {
  const content = (
    <View style={styles.content}>
      <GeometricText variant="display1" color="#FFFFFF">
        {title}
      </GeometricText>
      {subtitle && (
        <GeometricText
          variant="bodyLarge"
          color="rgba(255,255,255,0.9)"
          style={styles.subtitle}
        >
          {subtitle}
        </GeometricText>
      )}
      {ctaLabel && (
        <View style={styles.cta}>
          <GeometricText variant="button" color="#FFFFFF" uppercase>
            {ctaLabel}
          </GeometricText>
        </View>
      )}
    </View>
  );

  if (backgroundImage) {
    return (
      <ImageBackground source={{ uri: backgroundImage }} style={styles.hero}>
        <LinearGradient
          colors={['transparent', 'rgba(0,0,0,0.8)']}
          style={styles.gradient}
        >
          {content}
        </LinearGradient>
      </ImageBackground>
    );
  }

  return (
    <LinearGradient
      colors={['#6366F1', '#8B5CF6', '#A855F7']}
      style={styles.hero}
    >
      {content}
    </LinearGradient>
  );
}

const styles = StyleSheet.create({
  hero: {
    minHeight: 400,
    justifyContent: 'flex-end',
  },
  gradient: {
    flex: 1,
    justifyContent: 'flex-end',
    padding: 24,
  },
  content: {
    padding: 24,
  },
  subtitle: {
    marginTop: 16,
  },
  cta: {
    marginTop: 24,
    backgroundColor: 'rgba(255,255,255,0.2)',
    paddingVertical: 16,
    paddingHorizontal: 32,
    borderRadius: 8,
    alignSelf: 'flex-start',
  },
});
```

### Feature Card Component

```tsx
// packages/ui/src/components/FeatureCard.tsx
import { View, StyleSheet, Pressable } from 'react-native';
import { GeometricText } from './GeometricText';

interface FeatureCardProps {
  title: string;
  description: string;
  tag?: string;
  onPress?: () => void;
}

export function FeatureCard({ title, description, tag, onPress }: FeatureCardProps) {
  return (
    <Pressable onPress={onPress} style={styles.card}>
      {tag && (
        <View style={styles.tagContainer}>
          <GeometricText variant="tag" color="#6366F1">
            {tag}
          </GeometricText>
        </View>
      )}
      <GeometricText variant="h3" style={styles.title}>
        {title}
      </GeometricText>
      <GeometricText variant="body" color="#64748B">
        {description}
      </GeometricText>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: '#FFFFFF',
    borderRadius: 16,
    padding: 24,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.1,
    shadowRadius: 12,
    elevation: 4,
  },
  tagContainer: {
    backgroundColor: '#EEF2FF',
    paddingVertical: 6,
    paddingHorizontal: 12,
    borderRadius: 6,
    alignSelf: 'flex-start',
    marginBottom: 16,
  },
  title: {
    marginBottom: 8,
  },
});
```

## Color Recommendations

Geometric fonts work best with bold colors:

```typescript
export const geometricColors = {
  // Primary
  black: '#0a0a0a',
  white: '#ffffff',

  // Brand colors
  primary: '#6366F1',    // Indigo
  secondary: '#EC4899',  // Pink
  accent: '#F59E0B',     // Amber

  // Gradients
  gradients: {
    primary: ['#6366F1', '#8B5CF6'],
    sunset: ['#F472B6', '#FB923C'],
    ocean: ['#06B6D4', '#3B82F6'],
  },

  // Text
  textPrimary: '#0a0a0a',
  textSecondary: '#64748B',
  textMuted: '#94A3B8',
};
```

## Accessibility Notes

- Geometric fonts can appear less readable at small sizes
- Use regular weight (400) minimum for body text
- Extra-tight letter spacing may reduce readability
- Test uppercase text for legibility

## Font Sources

- **Montserrat**: [Google Fonts](https://fonts.google.com/specimen/Montserrat)
- **Poppins**: [Google Fonts](https://fonts.google.com/specimen/Poppins)
- **Manrope**: [Google Fonts](https://fonts.google.com/specimen/Manrope)
- **Raleway**: [Google Fonts](https://fonts.google.com/specimen/Raleway)
- **Proxima Nova** (commercial): [fonts.com](https://www.fonts.com/font/mark-simonson-studio/proxima-nova)
- **Futura** (commercial): [URW](https://www.urwtype.com/en/fonts/futura/)

## Brand Examples

| Brand | Font | Style |
|-------|------|-------|
| Netflix | Netflix Sans (custom) | Bold geometric |
| Spotify | Circular | Rounded geometric |
| Adobe | Adobe Clean | Modern geometric |
| Airbnb | Cereal | Friendly geometric |
| Discord | Ginto / gg sans | Playful geometric |
