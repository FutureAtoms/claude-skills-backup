---
name: typography-2026-luxury-editorial
description: High-contrast serif typography for fashion, lifestyle, and premium editorial brands. Features Playfair Display, Cormorant, Didot, and Canela with elegant pairings.
argument-hint: "[brand-type] - e.g., \"fashion magazine\", \"lifestyle brand\", \"luxury product\""
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit
---

# Luxury Editorial Typography 2026

Sophisticated serif typography inspired by Vogue, Dior, Apple editorial, and premium lifestyle brands.

## Featured Font Families

### Display Serifs (Headlines)

| Font | Style | Best For | License |
|------|-------|----------|---------|
| **Playfair Display** | High contrast, elegant | Fashion headlines | Free (Google) |
| **Cormorant** | Light, refined | Lifestyle brands | Free (Google) |
| **Bodoni Moda** | Classic Didone | Luxury products | Free (Google) |
| **DM Serif Display** | Modern Didone | Editorial headers | Free (Google) |

### Premium Options (Commercial)

| Font | Style | Best For |
|------|-------|----------|
| Canela | Soft contrast | Minimalist luxury |
| Freight Display | Classic elegance | Publishing |
| Sang Bleu | Contemporary serif | Fashion tech |
| Domaine Display | Sharp, modern | Premium apps |

### Complementary Sans Serifs

| Font | Pairs With | Style |
|------|------------|-------|
| Lato | Playfair | Warm, readable |
| Open Sans | Cormorant | Neutral, clear |
| Proxima Nova | Didot | Modern geometric |
| Maison Neue | Canela | Swiss minimalist |

## Recommended Pairings

### 1. Classic Fashion Editorial (Vogue-style)
```
Headlines: Playfair Display Bold (700)
Subheads: Playfair Display Regular (400)
Body: Lato Regular (400)
Accent: Lato Light (300)
```

### 2. Minimalist Luxury (Apple-editorial style)
```
Headlines: Cormorant Garamond Medium (500)
Body: Open Sans Light (300)
Caption: Open Sans Regular (400)
```

### 3. High Fashion (Dior-style)
```
Headlines: Bodoni Moda Bold (700)
Display: Bodoni Moda Regular (400)
Body: Proxima Nova Light (300)
```

### 4. Modern Premium (Contemporary)
```
Headlines: DM Serif Display Regular (400)
Body: DM Sans Regular (400)
Caption: DM Sans Light (300)
```

## React Native Implementation

### 1. Install Dependencies

```bash
npx expo install expo-font \
  @expo-google-fonts/playfair-display \
  @expo-google-fonts/cormorant-garamond \
  @expo-google-fonts/bodoni-moda \
  @expo-google-fonts/dm-serif-display \
  @expo-google-fonts/lato \
  @expo-google-fonts/open-sans
```

### 2. Font Loading

```typescript
// apps/mobile/app/_layout.tsx
import { useFonts } from 'expo-font';
import {
  PlayfairDisplay_400Regular,
  PlayfairDisplay_500Medium,
  PlayfairDisplay_700Bold,
  PlayfairDisplay_400Regular_Italic,
} from '@expo-google-fonts/playfair-display';
import {
  CormorantGaramond_300Light,
  CormorantGaramond_400Regular,
  CormorantGaramond_500Medium,
  CormorantGaramond_600SemiBold,
} from '@expo-google-fonts/cormorant-garamond';
import {
  Lato_300Light,
  Lato_400Regular,
  Lato_700Bold,
} from '@expo-google-fonts/lato';

export default function RootLayout() {
  const [fontsLoaded] = useFonts({
    // Display Serifs
    'Playfair-Regular': PlayfairDisplay_400Regular,
    'Playfair-Medium': PlayfairDisplay_500Medium,
    'Playfair-Bold': PlayfairDisplay_700Bold,
    'Playfair-Italic': PlayfairDisplay_400Regular_Italic,

    // Cormorant
    'Cormorant-Light': CormorantGaramond_300Light,
    'Cormorant-Regular': CormorantGaramond_400Regular,
    'Cormorant-Medium': CormorantGaramond_500Medium,
    'Cormorant-SemiBold': CormorantGaramond_600SemiBold,

    // Body Sans
    'Lato-Light': Lato_300Light,
    'Lato-Regular': Lato_400Regular,
    'Lato-Bold': Lato_700Bold,
  });

  // ... splash screen handling
}
```

## Design Tokens

```typescript
// packages/ui/src/tokens/typography-luxury.ts
export const luxuryEditorialTypography = {
  fonts: {
    display: 'Playfair-Bold',
    heading: 'Playfair-Medium',
    headingItalic: 'Playfair-Italic',
    subhead: 'Cormorant-Medium',
    body: 'Lato-Regular',
    bodyLight: 'Lato-Light',
    caption: 'Lato-Regular',
  },

  sizes: {
    // Display - Large editorial headlines
    display1: { fontSize: 72, lineHeight: 80, letterSpacing: -2 },
    display2: { fontSize: 56, lineHeight: 64, letterSpacing: -1.5 },
    display3: { fontSize: 44, lineHeight: 52, letterSpacing: -1 },

    // Headings
    h1: { fontSize: 36, lineHeight: 44, letterSpacing: -0.5 },
    h2: { fontSize: 28, lineHeight: 36, letterSpacing: 0 },
    h3: { fontSize: 22, lineHeight: 28, letterSpacing: 0.2 },
    h4: { fontSize: 18, lineHeight: 24, letterSpacing: 0.3 },

    // Body
    bodyLarge: { fontSize: 18, lineHeight: 30, letterSpacing: 0.2 },
    body: { fontSize: 16, lineHeight: 28, letterSpacing: 0.2 },
    bodySmall: { fontSize: 14, lineHeight: 24, letterSpacing: 0.3 },

    // Editorial specific
    pullQuote: { fontSize: 28, lineHeight: 40, letterSpacing: 0.5 },
    byline: { fontSize: 12, lineHeight: 16, letterSpacing: 1.5, textTransform: 'uppercase' },
    caption: { fontSize: 11, lineHeight: 16, letterSpacing: 0.5 },
  },

  // Editorial-specific features
  features: {
    dropCap: {
      fontSize: 64,
      lineHeight: 52,
      marginRight: 8,
      fontFamily: 'Playfair-Bold',
    },
    smallCaps: {
      letterSpacing: 2,
      textTransform: 'uppercase',
      fontSize: 12,
    },
  },
};
```

## Component Examples

### Editorial Text Component

```tsx
// packages/ui/src/components/EditorialText.tsx
import { Text as RNText, TextStyle } from 'react-native';
import { luxuryEditorialTypography as t } from '../tokens/typography-luxury';

type EditorialVariant =
  | 'display1' | 'display2' | 'display3'
  | 'h1' | 'h2' | 'h3' | 'h4'
  | 'bodyLarge' | 'body' | 'bodySmall'
  | 'pullQuote' | 'byline' | 'caption';

interface EditorialTextProps {
  variant?: EditorialVariant;
  serif?: boolean;
  italic?: boolean;
  light?: boolean;
  children: React.ReactNode;
  style?: TextStyle;
}

export function EditorialText({
  variant = 'body',
  serif = false,
  italic = false,
  light = false,
  children,
  style
}: EditorialTextProps) {
  const isHeading = variant.startsWith('display') || variant.startsWith('h');

  let fontFamily = light ? t.fonts.bodyLight : t.fonts.body;

  if (isHeading || serif) {
    fontFamily = italic
      ? t.fonts.headingItalic
      : variant.startsWith('display')
        ? t.fonts.display
        : t.fonts.heading;
  }

  return (
    <RNText style={[t.sizes[variant], { fontFamily }, style]}>
      {children}
    </RNText>
  );
}
```

### Pull Quote Component

```tsx
// packages/ui/src/components/PullQuote.tsx
import { View, StyleSheet } from 'react-native';
import { EditorialText } from './EditorialText';

interface PullQuoteProps {
  quote: string;
  attribution?: string;
}

export function PullQuote({ quote, attribution }: PullQuoteProps) {
  return (
    <View style={styles.container}>
      <EditorialText variant="pullQuote" italic>
        "{quote}"
      </EditorialText>
      {attribution && (
        <EditorialText variant="byline" style={styles.attribution}>
          — {attribution}
        </EditorialText>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    paddingVertical: 32,
    paddingHorizontal: 24,
    borderLeftWidth: 2,
    borderLeftColor: '#1a1a1a',
  },
  attribution: {
    marginTop: 16,
  },
});
```

## Color Recommendations

Luxury editorial typography works best with:

```typescript
export const luxuryColors = {
  // Primary text
  heading: '#0a0a0a',    // Near black
  body: '#2a2a2a',       // Soft black
  caption: '#6a6a6a',    // Gray

  // Backgrounds
  cream: '#FEFDFB',      // Warm white
  paper: '#F8F6F3',      // Off-white
  charcoal: '#1a1a1a',   // Dark mode

  // Accents
  gold: '#C9A961',       // Luxury accent
  burgundy: '#722F37',   // Editorial accent
};
```

## Accessibility Considerations

- Playfair Display: Use 18px+ for body text due to high contrast
- Ensure sufficient line height (1.6-1.75) for serifs
- Pair with highly readable sans-serif for body copy
- Test thin weights at small sizes

## Font Sources

- **Playfair Display**: [Google Fonts](https://fonts.google.com/specimen/Playfair+Display)
- **Cormorant Garamond**: [Google Fonts](https://fonts.google.com/specimen/Cormorant+Garamond)
- **Bodoni Moda**: [Google Fonts](https://fonts.google.com/specimen/Bodoni+Moda)
- **Canela** (commercial): [Commercial Type](https://commercialtype.com/catalog/canela)

## Brand Examples

| Brand | Primary | Body | Style |
|-------|---------|------|-------|
| Vogue | Custom Didot | Helvetica | High contrast |
| Apple (editorial) | SF Pro Display | SF Pro | Minimal |
| The New Yorker | Custom serif | Adobe Caslon | Classic |
| Aesop | Suisse Works | Suisse Int'l | Swiss luxury |
