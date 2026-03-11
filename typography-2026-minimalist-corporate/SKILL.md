---
name: typography-2026-minimalist-corporate
description: Clean, professional typography for enterprise apps, corporate websites, and B2B products. Features Helvetica Now, Neue Montreal, and SF Pro.
argument-hint: "[product-type] - e.g., \"enterprise dashboard\", \"corporate site\", \"B2B app\""
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit
---

# Minimalist Corporate Typography 2026

Professional, clean typography used by Apple, Google, IBM, Airbnb, and enterprise products.

## Featured Font Families

### Premium Neo-Grotesque

| Font | Style | Best For | License |
|------|-------|----------|---------|
| **Helvetica Now** | Classic refined | Premium corporate | Commercial |
| **Neue Montreal** | Modern grotesk | Premium apps | Commercial |
| **SF Pro** | System default | Apple ecosystem | Apple only |
| **Neue Haas Grotesk** | Original Helvetica | Heritage brands | Commercial |

### Free Alternatives

| Font | Similar To | Best For | License |
|------|------------|----------|---------|
| **Inter** | SF Pro | Cross-platform | Free |
| **Aileron** | Helvetica | Corporate | Free |
| **Work Sans** | Gothic | Friendly corporate | Free (Google) |
| **Archivo** | Helvetica | Data-heavy | Free (Google) |

## Recommended Pairings

### 1. Apple-style (Premium)
```
Heading: SF Pro Display Semibold (600)
Body: SF Pro Text Regular (400)
Mono: SF Mono
```

### 2. Enterprise Modern
```
Heading: Inter Display Semi-Bold (600)
Body: Inter Regular (400)
Accent: Inter Medium (500)
```

### 3. Corporate Classic
```
Heading: Work Sans SemiBold (600)
Body: Work Sans Regular (400)
Serif Accent: Libre Baskerville
```

### 4. Data Platform
```
Heading: Archivo SemiBold (600)
Body: Archivo Regular (400)
Mono: IBM Plex Mono
```

## React Native Implementation

### 1. Install Dependencies

```bash
npx expo install expo-font \
  @expo-google-fonts/inter \
  @expo-google-fonts/work-sans \
  @expo-google-fonts/archivo
```

### 2. Font Loading

```typescript
// apps/mobile/app/_layout.tsx
import { useFonts } from 'expo-font';
import {
  Inter_300Light,
  Inter_400Regular,
  Inter_500Medium,
  Inter_600SemiBold,
  Inter_700Bold,
} from '@expo-google-fonts/inter';
import {
  WorkSans_300Light,
  WorkSans_400Regular,
  WorkSans_500Medium,
  WorkSans_600SemiBold,
  WorkSans_700Bold,
} from '@expo-google-fonts/work-sans';

export default function RootLayout() {
  const [fontsLoaded] = useFonts({
    // Inter family
    'Inter-Light': Inter_300Light,
    'Inter-Regular': Inter_400Regular,
    'Inter-Medium': Inter_500Medium,
    'Inter-SemiBold': Inter_600SemiBold,
    'Inter-Bold': Inter_700Bold,

    // Work Sans family
    'WorkSans-Light': WorkSans_300Light,
    'WorkSans-Regular': WorkSans_400Regular,
    'WorkSans-Medium': WorkSans_500Medium,
    'WorkSans-SemiBold': WorkSans_600SemiBold,
    'WorkSans-Bold': WorkSans_700Bold,
  });

  // ... splash screen handling
}
```

### 3. System Font Fallback

```typescript
// Use system fonts for best native feel
import { Platform } from 'react-native';

const systemFont = Platform.select({
  ios: 'System', // Uses SF Pro
  android: 'Roboto',
  default: 'System',
});

// Or explicitly use SF Pro on iOS
const sfPro = Platform.select({
  ios: {
    regular: 'SFProText-Regular',
    medium: 'SFProText-Medium',
    semibold: 'SFProText-Semibold',
    bold: 'SFProText-Bold',
    display: 'SFProDisplay-Regular',
  },
  android: {
    regular: 'Inter-Regular',
    medium: 'Inter-Medium',
    semibold: 'Inter-SemiBold',
    bold: 'Inter-Bold',
    display: 'Inter-Regular',
  },
});
```

## Design Tokens

```typescript
// packages/ui/src/tokens/typography-corporate.ts
import { Platform } from 'react-native';

export const corporateTypography = {
  fonts: {
    // Platform-aware font families
    heading: Platform.select({
      ios: 'System',
      android: 'Inter-SemiBold',
      default: 'Inter-SemiBold',
    }),
    body: Platform.select({
      ios: 'System',
      android: 'Inter-Regular',
      default: 'Inter-Regular',
    }),
    mono: Platform.select({
      ios: 'Menlo',
      android: 'monospace',
      default: 'monospace',
    }),
  },

  sizes: {
    // Headings - tighter spacing for corporate feel
    h1: { fontSize: 32, lineHeight: 40, letterSpacing: -0.5, fontWeight: '600' },
    h2: { fontSize: 24, lineHeight: 32, letterSpacing: -0.3, fontWeight: '600' },
    h3: { fontSize: 20, lineHeight: 28, letterSpacing: -0.2, fontWeight: '600' },
    h4: { fontSize: 17, lineHeight: 24, letterSpacing: 0, fontWeight: '600' },
    h5: { fontSize: 15, lineHeight: 20, letterSpacing: 0, fontWeight: '600' },

    // Body
    bodyLarge: { fontSize: 17, lineHeight: 26, letterSpacing: 0 },
    body: { fontSize: 15, lineHeight: 22, letterSpacing: 0 },
    bodySmall: { fontSize: 13, lineHeight: 18, letterSpacing: 0.1 },

    // UI Elements
    button: { fontSize: 15, lineHeight: 20, letterSpacing: 0.2, fontWeight: '600' },
    label: { fontSize: 13, lineHeight: 16, letterSpacing: 0.3, fontWeight: '500' },
    caption: { fontSize: 11, lineHeight: 14, letterSpacing: 0.2 },

    // Data/Tables
    tableHeader: { fontSize: 12, lineHeight: 16, letterSpacing: 0.5, fontWeight: '600' },
    tableCell: { fontSize: 13, lineHeight: 18, letterSpacing: 0 },
  },

  weights: {
    light: '300',
    regular: '400',
    medium: '500',
    semibold: '600',
    bold: '700',
  },
};
```

## Component Examples

### Corporate Text Component

```tsx
// packages/ui/src/components/CorporateText.tsx
import { Text as RNText, TextStyle, Platform } from 'react-native';
import { corporateTypography as t } from '../tokens/typography-corporate';

type CorporateVariant =
  | 'h1' | 'h2' | 'h3' | 'h4' | 'h5'
  | 'bodyLarge' | 'body' | 'bodySmall'
  | 'button' | 'label' | 'caption'
  | 'tableHeader' | 'tableCell';

interface CorporateTextProps {
  variant?: CorporateVariant;
  weight?: 'light' | 'regular' | 'medium' | 'semibold' | 'bold';
  color?: string;
  children: React.ReactNode;
  style?: TextStyle;
}

export function CorporateText({
  variant = 'body',
  weight,
  color = '#1a1a1a',
  children,
  style
}: CorporateTextProps) {
  const variantStyle = t.sizes[variant];

  const fontWeight = weight
    ? t.weights[weight]
    : variantStyle.fontWeight || t.weights.regular;

  return (
    <RNText
      style={[
        variantStyle,
        {
          color,
          fontWeight: fontWeight as TextStyle['fontWeight'],
        },
        style
      ]}
    >
      {children}
    </RNText>
  );
}
```

### Data Table Header

```tsx
// packages/ui/src/components/TableHeader.tsx
import { View, StyleSheet } from 'react-native';
import { CorporateText } from './CorporateText';

interface TableHeaderProps {
  columns: { key: string; label: string; width?: number }[];
}

export function TableHeader({ columns }: TableHeaderProps) {
  return (
    <View style={styles.header}>
      {columns.map((col) => (
        <View key={col.key} style={[styles.cell, col.width && { width: col.width }]}>
          <CorporateText
            variant="tableHeader"
            color="#6b7280"
            style={{ textTransform: 'uppercase' }}
          >
            {col.label}
          </CorporateText>
        </View>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  header: {
    flexDirection: 'row',
    paddingVertical: 12,
    paddingHorizontal: 16,
    backgroundColor: '#f9fafb',
    borderBottomWidth: 1,
    borderBottomColor: '#e5e7eb',
  },
  cell: {
    flex: 1,
  },
});
```

## Color Recommendations

```typescript
export const corporateColors = {
  // Text hierarchy
  primary: '#111827',    // Headings
  secondary: '#374151',  // Body
  tertiary: '#6b7280',   // Captions
  muted: '#9ca3af',      // Disabled

  // Backgrounds
  white: '#ffffff',
  gray50: '#f9fafb',
  gray100: '#f3f4f6',

  // Accent (use sparingly)
  blue: '#2563eb',
  green: '#059669',
  red: '#dc2626',
};
```

## iOS/Android Consistency

For perfect cross-platform consistency:

```typescript
// packages/ui/src/tokens/typography-unified.ts
export const unifiedTypography = {
  // Always use custom fonts for consistency
  fonts: {
    light: 'Inter-Light',
    regular: 'Inter-Regular',
    medium: 'Inter-Medium',
    semibold: 'Inter-SemiBold',
    bold: 'Inter-Bold',
  },

  // Consistent sizing
  sizes: {
    // ... same as above
  },
};
```

## Accessibility Notes

- Inter has excellent legibility at all sizes
- Minimum touch target: 44x44px
- Minimum text size: 13px for body
- Ensure 4.5:1 contrast ratio minimum

## Font Sources

- **Inter**: [rsms.me/inter](https://rsms.me/inter/)
- **Work Sans**: [Google Fonts](https://fonts.google.com/specimen/Work+Sans)
- **Archivo**: [Google Fonts](https://fonts.google.com/specimen/Archivo)
- **Helvetica Now** (commercial): [Monotype](https://www.monotype.com/fonts/helvetica-now)
- **Neue Montreal** (commercial): [Pangram Pangram](https://pangrampangram.com/products/neue-montreal)

## Brand Examples

| Brand | Primary | Style |
|-------|---------|-------|
| Apple | SF Pro | System, clean |
| Google | Google Sans / Roboto | Geometric |
| IBM | IBM Plex | Industrial |
| Airbnb | Cereal / Circular | Friendly |
| Microsoft | Segoe UI | Humanist |
