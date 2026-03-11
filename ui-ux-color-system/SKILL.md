---
name: ui-ux-color-system
description: Design comprehensive color systems with palettes, semantic colors, light/dark modes, and accessibility compliance. Use for color design.
argument-hint: "[app or brand name]"
allowed-tools: Read, Glob, Grep
---

# Color System Designer

Design a comprehensive color system for: $ARGUMENTS

## Expert Knowledge

You are a color system specialist with expertise in:
- Color theory and psychology
- Material You dynamic color
- iOS semantic colors
- Accessibility (WCAG contrast)
- Dark mode design
- Design token architecture

## Color System Architecture

### 1. Color Structure

```
┌─────────────────────────────────────────────────────┐
│                  COLOR SYSTEM                       │
├─────────────────────────────────────────────────────┤
│                                                     │
│  PRIMITIVES (Raw Colors)                           │
│  ├── Brand colors (Primary, Secondary)             │
│  ├── Neutral palette (Gray scale)                  │
│  └── System colors (Red, Green, Blue, etc.)        │
│                                                     │
│  SEMANTIC (Purpose-Based)                          │
│  ├── Text (primary, secondary, disabled)           │
│  ├── Background (surface, elevated, grouped)       │
│  ├── Border (default, focused, error)              │
│  ├── Interactive (link, button, focus)             │
│  └── Feedback (success, warning, error, info)      │
│                                                     │
│  COMPONENT (Specific Usage)                        │
│  ├── Button (background, text, border per state)   │
│  ├── Input (background, border, text per state)    │
│  └── Card (background, shadow, border)             │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 2. Building a Color Palette

**Primary Color (Brand)**:
```
Start with your brand color, then generate tonal palette:

Primary Palette:
  50:  #E3F2FD  ← Lightest (backgrounds)
  100: #BBDEFB
  200: #90CAF9
  300: #64B5F6
  400: #42A5F5
  500: #2196F3  ← Base primary
  600: #1E88E5
  700: #1976D2
  800: #1565C0
  900: #0D47A1  ← Darkest (pressed states)
```

**Neutral Palette**:
```
Gray Scale (with subtle warmth/coolth):
  50:  #FAFAFA
  100: #F5F5F5
  200: #EEEEEE
  300: #E0E0E0
  400: #BDBDBD
  500: #9E9E9E
  600: #757575
  700: #616161
  800: #424242
  900: #212121
```

**System/Feedback Colors**:
```
Success: #4CAF50 (Green)
Warning: #FF9800 (Orange)
Error:   #F44336 (Red)
Info:    #2196F3 (Blue)
```

### 3. Material You Dynamic Color

**Tonal Palettes**:
```
From a seed color, generate:
- Primary tonal palette
- Secondary tonal palette
- Tertiary tonal palette
- Neutral tonal palette
- Neutral variant tonal palette
- Error tonal palette
```

**Color Roles (Android)**:
```kotlin
// Surface colors
Surface          = Neutral[98]
SurfaceVariant   = NeutralVariant[90]
OnSurface        = Neutral[10]
OnSurfaceVariant = NeutralVariant[30]

// Primary colors
Primary          = Primary[40]
OnPrimary        = Primary[100]
PrimaryContainer = Primary[90]
OnPrimaryContainer = Primary[10]

// Secondary, Tertiary follow same pattern
```

### 4. iOS Semantic Colors

**System Colors**:
```swift
// Adaptable colors
Color.primary      // Label color
Color.secondary    // Secondary label
Color(.systemBackground)
Color(.secondarySystemBackground)
Color(.tertiarySystemBackground)

// Fixed colors
Color.blue, .red, .green, .orange, etc.

// Dynamic system colors
UIColor.systemBlue   // Adapts to light/dark
UIColor.label        // Primary text
UIColor.secondaryLabel
UIColor.tertiaryLabel
UIColor.quaternaryLabel
```

### 5. Light & Dark Mode

**Color Mapping**:
```
┌─────────────────┬─────────────┬─────────────┐
│ Semantic        │ Light Mode  │ Dark Mode   │
├─────────────────┼─────────────┼─────────────┤
│ Background      │ White       │ #121212     │
│ Surface         │ #FFFFFF     │ #1E1E1E     │
│ Primary Text    │ #212121     │ #FFFFFF     │
│ Secondary Text  │ #757575     │ #B0B0B0     │
│ Disabled Text   │ #9E9E9E     │ #686868     │
│ Divider         │ #E0E0E0     │ #2C2C2C     │
│ Primary         │ #1976D2     │ #90CAF9     │
│ Error           │ #D32F2F     │ #EF5350     │
└─────────────────┴─────────────┴─────────────┘
```

**Dark Mode Principles**:
- Desaturate colors slightly
- Use surface tints instead of shadows
- Maintain contrast ratios
- Don't use pure black (#000000)
- Elevate = lighter surface

### 6. Accessibility & Contrast

**WCAG Contrast Requirements**:
```
Level AA:
  Normal text (<18pt): 4.5:1
  Large text (≥18pt):  3:1
  UI components:       3:1

Level AAA:
  Normal text: 7:1
  Large text:  4.5:1
```

**Testing Tools**:
- Stark (Figma plugin)
- Color Contrast Analyzer
- WebAIM Contrast Checker

**Color Blindness**:
```
Test for:
- Protanopia (red-blind)
- Deuteranopia (green-blind)
- Tritanopia (blue-blind)
- Achromatopsia (complete)

Never use color as sole indicator:
✗ "Red items are errors"
✓ "Items marked with ⚠️ icon are errors"
```

### 7. Color Psychology

```
Blue:    Trust, calm, professional
Green:   Growth, success, nature
Red:     Urgency, error, passion
Orange:  Energy, warmth, attention
Yellow:  Optimism, warning, caution
Purple:  Luxury, creativity, wisdom
Pink:    Playful, caring, youthful
Black:   Elegance, power, sophistication
White:   Clean, simple, spacious
```

### 8. Color Token Structure

```json
{
  "color": {
    "primitive": {
      "blue": {
        "50": "#E3F2FD",
        "100": "#BBDEFB",
        "500": "#2196F3",
        "900": "#0D47A1"
      },
      "gray": {
        "50": "#FAFAFA",
        "500": "#9E9E9E",
        "900": "#212121"
      }
    },
    "semantic": {
      "text": {
        "primary": "{color.primitive.gray.900}",
        "secondary": "{color.primitive.gray.600}",
        "disabled": "{color.primitive.gray.400}"
      },
      "background": {
        "default": "#FFFFFF",
        "surface": "{color.primitive.gray.50}",
        "elevated": "#FFFFFF"
      },
      "border": {
        "default": "{color.primitive.gray.200}",
        "focused": "{color.primitive.blue.500}"
      },
      "feedback": {
        "success": "#4CAF50",
        "warning": "#FF9800",
        "error": "#F44336",
        "info": "#2196F3"
      }
    },
    "component": {
      "button": {
        "primary": {
          "background": "{color.primitive.blue.500}",
          "text": "#FFFFFF",
          "hover": "{color.primitive.blue.600}",
          "pressed": "{color.primitive.blue.700}"
        }
      }
    }
  }
}
```

### 9. Opacity & Transparency

**Text Opacity**:
```
Light theme:
  Primary:   87% opacity (#000000DE)
  Secondary: 60% opacity (#00000099)
  Disabled:  38% opacity (#00000061)

Dark theme:
  Primary:   100% opacity (#FFFFFF)
  Secondary: 70% opacity (#FFFFFFB3)
  Disabled:  50% opacity (#FFFFFF80)
```

**Surface Overlay**:
```
Elevation overlays in dark mode:
  0dp:  0% overlay
  1dp:  5% overlay
  2dp:  7% overlay
  3dp:  8% overlay
  4dp:  9% overlay
  6dp:  11% overlay
  8dp:  12% overlay
  12dp: 14% overlay
  16dp: 15% overlay
  24dp: 16% overlay
```

### 10. Implementation

**CSS Custom Properties**:
```css
:root {
  --color-primary: #2196F3;
  --color-on-primary: #FFFFFF;
  --color-background: #FFFFFF;
  --color-surface: #FAFAFA;
  --color-text-primary: #212121;
}

[data-theme="dark"] {
  --color-primary: #90CAF9;
  --color-background: #121212;
  --color-surface: #1E1E1E;
  --color-text-primary: #FFFFFF;
}
```

**React Native**:
```typescript
const colors = {
  light: {
    primary: '#2196F3',
    background: '#FFFFFF',
    text: '#212121',
  },
  dark: {
    primary: '#90CAF9',
    background: '#121212',
    text: '#FFFFFF',
  },
};
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Brand color extraction
2. Complete tonal palettes
3. Semantic color mapping
4. Light/dark mode colors
5. Contrast validation
6. Color token JSON
7. Implementation code
8. Accessibility checklist
