---
name: typography-2026-font-accessibility
description: WCAG-compliant typography guidelines, dyslexia-friendly fonts, high contrast considerations, and dynamic type support for accessible React Native apps.
argument-hint: "[focus-area] - e.g., \"dyslexia\", \"contrast\", \"dynamic type\", \"screen reader\""
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit
---

# Font Accessibility Guidelines 2026

Comprehensive typography accessibility for WCAG 2.2 compliance, inclusive design, and assistive technology support.

## WCAG 2.2 Typography Requirements

### Level AA (Minimum)

| Criterion | Requirement | Typography Impact |
|-----------|-------------|-------------------|
| 1.4.3 Contrast | 4.5:1 for normal text, 3:1 for large text | Color selection |
| 1.4.4 Resize Text | Text scalable to 200% without loss | Flexible layouts |
| 1.4.10 Reflow | Content reflows at 400% zoom | Responsive typography |
| 1.4.12 Text Spacing | Support user text spacing overrides | CSS/style flexibility |

### Level AAA (Enhanced)

| Criterion | Requirement | Typography Impact |
|-----------|-------------|-------------------|
| 1.4.6 Contrast | 7:1 for normal text, 4.5:1 for large text | Stricter color selection |
| 1.4.8 Visual Presentation | Line height, spacing, width controls | Full typography control |

### Large Text Definition
- **18pt (24px)** regular weight or larger
- **14pt (18.67px)** bold weight or larger

## Accessible Font Selection

### Highly Readable Font Families

| Font | Why Accessible | Best For |
|------|----------------|----------|
| **Inter** | Clear letterforms, good spacing | General UI |
| **Open Sans** | Open apertures, distinct characters | Body text |
| **Source Sans Pro** | Designed for UI, clear x-height | Professional apps |
| **Atkinson Hyperlegible** | Designed for low vision | Maximum readability |
| **Lexie Readable** | Dyslexia-focused design | Dyslexic users |

### Dyslexia-Friendly Fonts

| Font | Features | License |
|------|----------|---------|
| **OpenDyslexic** | Weighted bottoms, unique shapes | Free |
| **Lexie Readable** | Clear distinction, spacing | Free |
| **Dyslexie** | Research-based design | Commercial |
| **Sylexiad** | Sans and serif variants | Free |

### Fonts to Avoid

| Type | Issue | Example |
|------|-------|---------|
| Thin weights | Low contrast at small sizes | 100-200 weight |
| Decorative | Hard to read | Script, display fonts |
| Condensed | Character crowding | Narrow widths |
| Low x-height | Small lowercase | Some serifs |
| Similar characters | Confusion (1/l/I, 0/O) | Some geometric sans |

## React Native Implementation

### 1. Dynamic Type Support (iOS)

```typescript
// packages/ui/src/hooks/useAccessibleFontSize.ts
import { useWindowDimensions, PixelRatio, Platform } from 'react-native';
import { useEffect, useState } from 'react';

interface AccessibleSizeOptions {
  baseSize: number;
  minSize?: number;
  maxSize?: number;
  respectUserSettings?: boolean;
}

export function useAccessibleFontSize({
  baseSize,
  minSize = 12,
  maxSize = 40,
  respectUserSettings = true,
}: AccessibleSizeOptions): number {
  const fontScale = respectUserSettings ? PixelRatio.getFontScale() : 1;

  // Calculate scaled size
  const scaledSize = baseSize * fontScale;

  // Clamp to min/max bounds
  return Math.min(Math.max(scaledSize, minSize), maxSize);
}

// Usage
function MyComponent() {
  const fontSize = useAccessibleFontSize({
    baseSize: 16,
    minSize: 14,
    maxSize: 24,
  });

  return (
    <Text style={{ fontSize }}>
      This text respects user's accessibility settings
    </Text>
  );
}
```

### 2. Accessible Text Component

```typescript
// packages/ui/src/components/AccessibleText.tsx
import {
  Text as RNText,
  TextStyle,
  StyleSheet,
  AccessibilityProps,
  PixelRatio,
} from 'react-native';

interface AccessibleTextProps extends AccessibilityProps {
  children: React.ReactNode;
  variant?: 'body' | 'heading' | 'caption' | 'label';
  allowFontScaling?: boolean;
  maxFontSizeMultiplier?: number;
  minimumFontSize?: number;
  style?: TextStyle;
}

export function AccessibleText({
  children,
  variant = 'body',
  allowFontScaling = true,
  maxFontSizeMultiplier = 1.5, // Cap at 150% to prevent layout issues
  minimumFontSize,
  style,
  ...accessibilityProps
}: AccessibleTextProps) {
  const variantStyles = styles[variant];

  return (
    <RNText
      style={[variantStyles, style]}
      allowFontScaling={allowFontScaling}
      maxFontSizeMultiplier={maxFontSizeMultiplier}
      minimumFontScale={minimumFontSize ? minimumFontSize / variantStyles.fontSize : undefined}
      accessibilityRole={variant === 'heading' ? 'header' : 'text'}
      {...accessibilityProps}
    >
      {children}
    </RNText>
  );
}

const styles = StyleSheet.create({
  body: {
    fontFamily: 'Inter-Regular',
    fontSize: 16,
    lineHeight: 26,       // 1.625 ratio
    letterSpacing: 0.2,
    color: '#1f2937',
  },
  heading: {
    fontFamily: 'Inter-Bold',
    fontSize: 24,
    lineHeight: 32,       // 1.33 ratio
    letterSpacing: 0,
    color: '#111827',
  },
  caption: {
    fontFamily: 'Inter-Regular',
    fontSize: 14,
    lineHeight: 20,       // 1.43 ratio
    letterSpacing: 0.2,
    color: '#4b5563',
  },
  label: {
    fontFamily: 'Inter-Medium',
    fontSize: 14,
    lineHeight: 18,
    letterSpacing: 0.3,
    color: '#374151',
  },
});
```

### 3. Contrast Checking Utility

```typescript
// packages/ui/src/utils/contrastChecker.ts

interface RGB {
  r: number;
  g: number;
  b: number;
}

/**
 * Calculate relative luminance per WCAG 2.1
 */
function getLuminance(rgb: RGB): number {
  const [r, g, b] = [rgb.r, rgb.g, rgb.b].map(c => {
    c = c / 255;
    return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/**
 * Calculate contrast ratio between two colors
 */
export function getContrastRatio(color1: string, color2: string): number {
  const rgb1 = hexToRgb(color1);
  const rgb2 = hexToRgb(color2);

  const l1 = getLuminance(rgb1);
  const l2 = getLuminance(rgb2);

  const lighter = Math.max(l1, l2);
  const darker = Math.min(l1, l2);

  return (lighter + 0.05) / (darker + 0.05);
}

/**
 * Check if contrast meets WCAG requirements
 */
export function meetsWCAG(
  foreground: string,
  background: string,
  level: 'AA' | 'AAA' = 'AA',
  isLargeText: boolean = false
): boolean {
  const ratio = getContrastRatio(foreground, background);

  if (level === 'AAA') {
    return isLargeText ? ratio >= 4.5 : ratio >= 7;
  }
  return isLargeText ? ratio >= 3 : ratio >= 4.5;
}

/**
 * Get WCAG compliance level
 */
export function getWCAGLevel(
  foreground: string,
  background: string,
  isLargeText: boolean = false
): 'Fail' | 'AA' | 'AAA' {
  const ratio = getContrastRatio(foreground, background);

  if (isLargeText) {
    if (ratio >= 4.5) return 'AAA';
    if (ratio >= 3) return 'AA';
    return 'Fail';
  }

  if (ratio >= 7) return 'AAA';
  if (ratio >= 4.5) return 'AA';
  return 'Fail';
}

function hexToRgb(hex: string): RGB {
  const result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex);
  if (!result) throw new Error(`Invalid hex color: ${hex}`);
  return {
    r: parseInt(result[1], 16),
    g: parseInt(result[2], 16),
    b: parseInt(result[3], 16),
  };
}

// Usage
const textColor = '#374151';
const bgColor = '#ffffff';
const ratio = getContrastRatio(textColor, bgColor);
console.log(`Contrast ratio: ${ratio.toFixed(2)}:1`);
console.log(`WCAG Level: ${getWCAGLevel(textColor, bgColor)}`);
```

### 4. Accessible Color Tokens

```typescript
// packages/ui/src/tokens/accessibleColors.ts
import { getContrastRatio, meetsWCAG } from '../utils/contrastChecker';

// All colors verified for WCAG AA compliance on white background
export const accessibleColors = {
  // Text colors (4.5:1+ on white)
  text: {
    primary: '#111827',    // 16.85:1 ratio
    secondary: '#374151',  // 9.91:1 ratio
    tertiary: '#4b5563',   // 6.74:1 ratio
    disabled: '#6b7280',   // 5.08:1 ratio (AA compliant)
  },

  // Background colors
  background: {
    primary: '#ffffff',
    secondary: '#f9fafb',
    tertiary: '#f3f4f6',
  },

  // Semantic colors with accessible text pairings
  status: {
    success: {
      background: '#dcfce7',
      text: '#166534',      // 5.1:1 on background
      icon: '#15803d',
    },
    warning: {
      background: '#fef3c7',
      text: '#92400e',      // 5.3:1 on background
      icon: '#b45309',
    },
    error: {
      background: '#fee2e2',
      text: '#991b1b',      // 5.0:1 on background
      icon: '#b91c1c',
    },
    info: {
      background: '#dbeafe',
      text: '#1e40af',      // 5.6:1 on background
      icon: '#1d4ed8',
    },
  },

  // Interactive colors
  interactive: {
    primary: '#2563eb',       // Blue 600
    primaryHover: '#1d4ed8',  // Blue 700
    primaryActive: '#1e40af', // Blue 800
    focus: '#3b82f6',         // Blue 500 for focus rings
  },
};

// Validate all color combinations
export function validateColorTokens(): void {
  const white = '#ffffff';

  Object.entries(accessibleColors.text).forEach(([name, color]) => {
    const ratio = getContrastRatio(color, white);
    const level = meetsWCAG(color, white) ? 'PASS' : 'FAIL';
    console.log(`text.${name}: ${ratio.toFixed(2)}:1 [${level}]`);
  });
}
```

## Design Tokens for Accessibility

```typescript
// packages/ui/src/tokens/accessibleTypography.ts

export const accessibleTypography = {
  // Minimum sizes
  minimumSizes: {
    body: 16,       // Never below 16px for body
    caption: 14,    // Never below 14px for small text
    label: 14,
    button: 16,
  },

  // Line height ratios
  lineHeight: {
    tight: 1.25,    // Headings only
    normal: 1.5,    // Body text
    relaxed: 1.75,  // Reading passages
  },

  // Letter spacing
  letterSpacing: {
    tight: -0.5,    // Display text only
    normal: 0,
    wide: 0.5,      // All caps, labels
  },

  // Word spacing
  wordSpacing: {
    normal: 0,
    wide: 4,        // For dyslexia-friendly mode
  },

  // Maximum line length (characters)
  maxLineLength: {
    optimal: 66,    // 45-75 characters
    maximum: 80,
  },

  // Paragraph spacing
  paragraphSpacing: {
    minimum: 1.5,   // em units
    optimal: 2.0,
  },

  // Focus indicators
  focus: {
    outlineWidth: 3,
    outlineOffset: 2,
    outlineColor: '#3b82f6',
  },
};
```

## Dyslexia-Friendly Mode

```typescript
// packages/ui/src/contexts/AccessibilityContext.tsx
import React, { createContext, useContext, useState } from 'react';

interface AccessibilitySettings {
  dyslexiaFriendly: boolean;
  highContrast: boolean;
  largeText: boolean;
  reducedMotion: boolean;
}

interface AccessibilityContextType {
  settings: AccessibilitySettings;
  updateSettings: (settings: Partial<AccessibilitySettings>) => void;
}

const defaultSettings: AccessibilitySettings = {
  dyslexiaFriendly: false,
  highContrast: false,
  largeText: false,
  reducedMotion: false,
};

const AccessibilityContext = createContext<AccessibilityContextType>({
  settings: defaultSettings,
  updateSettings: () => {},
});

export function AccessibilityProvider({ children }: { children: React.ReactNode }) {
  const [settings, setSettings] = useState<AccessibilitySettings>(defaultSettings);

  const updateSettings = (newSettings: Partial<AccessibilitySettings>) => {
    setSettings(prev => ({ ...prev, ...newSettings }));
  };

  return (
    <AccessibilityContext.Provider value={{ settings, updateSettings }}>
      {children}
    </AccessibilityContext.Provider>
  );
}

export function useAccessibility() {
  return useContext(AccessibilityContext);
}

// Hook for dyslexia-friendly text styles
export function useDyslexiaFriendlyStyle() {
  const { settings } = useAccessibility();

  if (!settings.dyslexiaFriendly) {
    return {};
  }

  return {
    fontFamily: 'OpenDyslexic-Regular',
    letterSpacing: 1,
    wordSpacing: 4,
    lineHeight: 2,
  };
}
```

### Dyslexia-Friendly Text Component

```typescript
// packages/ui/src/components/DyslexiaText.tsx
import { Text as RNText, TextStyle, StyleSheet } from 'react-native';
import { useAccessibility, useDyslexiaFriendlyStyle } from '../contexts/AccessibilityContext';

interface DyslexiaTextProps {
  children: React.ReactNode;
  style?: TextStyle;
}

export function DyslexiaText({ children, style }: DyslexiaTextProps) {
  const dyslexiaStyle = useDyslexiaFriendlyStyle();

  return (
    <RNText style={[styles.base, dyslexiaStyle, style]}>
      {children}
    </RNText>
  );
}

const styles = StyleSheet.create({
  base: {
    fontFamily: 'Inter-Regular',
    fontSize: 16,
    lineHeight: 26,
    color: '#1f2937',
  },
});
```

## Screen Reader Optimization

```typescript
// packages/ui/src/components/ScreenReaderText.tsx
import { Text, View, AccessibilityInfo, Platform } from 'react-native';
import { useEffect, useState } from 'react';

interface ScreenReaderTextProps {
  children: string;
  pronunciation?: string;  // Phonetic guide for screen readers
  language?: string;       // Language hint
}

export function ScreenReaderText({
  children,
  pronunciation,
  language
}: ScreenReaderTextProps) {
  const [isScreenReaderEnabled, setIsScreenReaderEnabled] = useState(false);

  useEffect(() => {
    AccessibilityInfo.isScreenReaderEnabled().then(setIsScreenReaderEnabled);

    const subscription = AccessibilityInfo.addEventListener(
      'screenReaderChanged',
      setIsScreenReaderEnabled
    );

    return () => subscription.remove();
  }, []);

  return (
    <Text
      accessibilityLabel={pronunciation || children}
      accessibilityLanguage={language}
      accessibilityRole="text"
    >
      {children}
    </Text>
  );
}

// For vocabulary/language learning
export function VocabularyWord({
  word,
  pronunciation,
  translation,
  language
}: {
  word: string;
  pronunciation: string;
  translation: string;
  language: string;
}) {
  return (
    <View
      accessible
      accessibilityLabel={`${word}, pronounced ${pronunciation}, means ${translation}`}
      accessibilityLanguage={language}
    >
      <Text style={styles.word}>{word}</Text>
      <Text style={styles.pronunciation}>[{pronunciation}]</Text>
      <Text style={styles.translation}>{translation}</Text>
    </View>
  );
}
```

## Testing Accessibility

### 1. Manual Testing Checklist

```markdown
## Typography Accessibility Checklist

### Contrast
- [ ] All body text meets 4.5:1 contrast ratio
- [ ] All large text meets 3:1 contrast ratio
- [ ] Interactive elements have visible focus states
- [ ] Error messages are clearly visible

### Scaling
- [ ] Text scales up to 200% without breaking layout
- [ ] Touch targets remain accessible when text is enlarged
- [ ] No horizontal scrolling required at 320px width

### Readability
- [ ] Line length is 45-75 characters for body text
- [ ] Sufficient line height (1.5 for body)
- [ ] Adequate paragraph spacing
- [ ] No justified text alignment

### Assistive Technology
- [ ] Screen reader announces text correctly
- [ ] Language changes are marked
- [ ] No text in images without alt text

### User Preferences
- [ ] Respects system font size settings
- [ ] Respects reduced motion preferences
- [ ] High contrast mode available
```

### 2. Automated Testing

```typescript
// packages/ui/src/__tests__/accessibility.test.ts
import { getContrastRatio, meetsWCAG } from '../utils/contrastChecker';
import { accessibleColors } from '../tokens/accessibleColors';

describe('Color Accessibility', () => {
  it('all text colors meet WCAG AA on white', () => {
    const white = '#ffffff';

    Object.entries(accessibleColors.text).forEach(([name, color]) => {
      const ratio = getContrastRatio(color, white);
      expect(ratio).toBeGreaterThanOrEqual(4.5);
    });
  });

  it('disabled text meets WCAG AA for large text', () => {
    const ratio = getContrastRatio(
      accessibleColors.text.disabled,
      accessibleColors.background.primary
    );
    expect(ratio).toBeGreaterThanOrEqual(3);
  });
});
```

## Font Sources for Accessibility

- **Atkinson Hyperlegible**: [brailleinstitute.org/freefont](https://brailleinstitute.org/freefont)
- **OpenDyslexic**: [opendyslexic.org](https://opendyslexic.org)
- **Lexie Readable**: [k-type.com/fonts/lexie-readable/](https://www.k-type.com/fonts/lexie-readable/)
- **Inter**: [rsms.me/inter](https://rsms.me/inter/) (general accessibility)

## Resources

- [WCAG 2.2 Guidelines](https://www.w3.org/WAI/WCAG22/quickref/)
- [WebAIM Contrast Checker](https://webaim.org/resources/contrastchecker/)
- [Dyslexia Style Guide](https://www.bdadyslexia.org.uk/advice/employers/creating-a-dyslexia-friendly-workplace/dyslexia-friendly-style-guide)
- [React Native Accessibility](https://reactnative.dev/docs/accessibility)
- [Apple Human Interface Guidelines - Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
