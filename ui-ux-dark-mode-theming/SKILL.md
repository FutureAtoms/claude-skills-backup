---
name: ui-ux-dark-mode-theming
description: Design dark mode and theming systems including color tokens, theme switching, image adaptation, and platform-specific implementations
argument-hint: "<app or component needing theming>"
allowed-tools: Read, Glob, Grep
---

# Dark Mode & Theming Design

Design dark mode and theming system for: $ARGUMENTS

## Expert Knowledge

You are a dark mode specialist with expertise in:
- Color token architecture for themes
- Dark mode color adaptation
- Image and icon theming
- System preference integration
- Theme switching animations
- Accessibility in dark mode
- iOS and Android theming APIs
- React Native theme implementation

## Dark Mode Design Principles

### 1. Theme Architecture

**Theme Token Structure**:
```typescript
interface ThemeTokens {
  colors: {
    // Background layers (surfaces)
    background: {
      primary: string;      // Main background
      secondary: string;    // Cards, elevated surfaces
      tertiary: string;     // Subtle backgrounds
      elevated: string;     // Modals, sheets
    };

    // Text colors
    text: {
      primary: string;      // Main text
      secondary: string;    // Supporting text
      tertiary: string;     // Disabled, hints
      inverse: string;      // Text on primary color
    };

    // Brand colors
    brand: {
      primary: string;
      primaryDark: string;  // Darker variant
      primaryLight: string; // Lighter variant
    };

    // Semantic colors
    semantic: {
      success: string;
      warning: string;
      error: string;
      info: string;
    };

    // Surface/border
    border: {
      default: string;
      strong: string;
      subtle: string;
    };

    // Interactive states
    state: {
      hover: string;
      pressed: string;
      focused: string;
      disabled: string;
    };
  };

  // Shadows change in dark mode
  shadows: {
    sm: ShadowValue;
    md: ShadowValue;
    lg: ShadowValue;
  };
}
```

**Light vs Dark Tokens**:
```
┌─────────────────────────────────────────────────────┐
│              COLOR TOKEN MAPPING                    │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Token              Light          Dark            │
│  ─────────────────────────────────────────────────  │
│  background.primary  #FFFFFF       #121212         │
│  background.secondary #F5F5F5      #1E1E1E         │
│  background.elevated  #FFFFFF      #2C2C2C         │
│                                                     │
│  text.primary        #212121       #FFFFFF         │
│  text.secondary      #757575       #B3B3B3         │
│  text.tertiary       #9E9E9E       #666666         │
│                                                     │
│  brand.primary       #6366F1       #818CF8         │
│  (slightly lighter in dark mode for contrast)      │
│                                                     │
│  border.default      #E0E0E0       #333333         │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 2. Dark Mode Color Strategy

**Elevation in Dark Mode**:
```
LIGHT MODE: Use shadows for elevation
┌─────────────┐
│ Card        │  ← Shadow creates depth
│ (white)     │
└─────────────┘

DARK MODE: Use lighter surfaces for elevation
┌─────────────┐
│ Card        │  ← Lighter color = higher elevation
│ (#1E1E1E)   │     (NO shadows - they don't work)
└─────────────┘
on #121212 background

Elevation Scale (Dark Mode):
Level 0:  #121212 (base)
Level 1:  #1E1E1E (cards)
Level 2:  #252525 (dialogs)
Level 3:  #2C2C2C (menus)
Level 4:  #333333 (modals)
```

**Color Adaptation Rules**:
```typescript
const darkModeRules = {
  // Reduce saturation slightly
  saturation: 0.9,  // 90% of original

  // Adjust lightness for readability
  primaryColors: {
    lighten: 10,    // Make primary colors lighter
  },

  // Text contrast
  textContrast: {
    primary: 15,    // 15:1 contrast ratio
    secondary: 7,   // 7:1 contrast ratio
    tertiary: 4.5,  // 4.5:1 minimum
  },

  // Never use pure black or white
  avoidPureBlack: true,   // Use #121212 instead of #000000
  avoidPureWhite: true,   // Use #FAFAFA instead of #FFFFFF

  // Shadows
  shadows: {
    useInDarkMode: false, // Elevation via color instead
    ambient: true,        // Subtle ambient shadow OK
  },
};
```

### 3. Theme Switching

**Theme Settings UI**:
```
Appearance Settings:
┌─────────────────────────────────────┐
│  Appearance                         │
├─────────────────────────────────────┤
│                                     │
│  Theme                              │
│                                     │
│  ┌──────────┐ ┌──────────┐ ┌──────┐│
│  │    ☀️    │ │    🌙    │ │  ⚙️  ││
│  │  Light   │ │   Dark   │ │System││
│  │          │ │    ✓     │ │      ││
│  └──────────┘ └──────────┘ └──────┘│
│                                     │
│  Schedule                           │
│  ┌─────────────────────────────────┐│
│  │ Automatic                   [●] ││
│  │ Follow system setting           ││
│  └─────────────────────────────────┘│
│  ┌─────────────────────────────────┐│
│  │ Custom Schedule             [ ] ││
│  │ Light 7:00 AM - Dark 7:00 PM   ││
│  └─────────────────────────────────┘│
│                                     │
└─────────────────────────────────────┘
```

**Theme State Machine**:
```typescript
type ThemeMode = 'light' | 'dark' | 'system';

interface ThemeState {
  mode: ThemeMode;
  resolved: 'light' | 'dark';  // Actual theme in use
  systemPreference: 'light' | 'dark';
  schedule?: {
    enabled: boolean;
    lightStart: string;  // "07:00"
    darkStart: string;   // "19:00"
  };
}

const resolveTheme = (state: ThemeState): 'light' | 'dark' => {
  switch (state.mode) {
    case 'light':
      return 'light';
    case 'dark':
      return 'dark';
    case 'system':
      return state.systemPreference;
  }
};
```

### 4. Image & Icon Adaptation

**Image Handling in Dark Mode**:
```
Strategy 1: Separate Assets
┌─────────────────────────────────────┐
│  illustration_light.png             │
│  illustration_dark.png              │
│                                     │
│  Use: Asset catalog variants        │
└─────────────────────────────────────┘

Strategy 2: Adaptive Backgrounds
┌─────────────────────────────────────┐
│  Image with transparency +          │
│  themed background color            │
└─────────────────────────────────────┘

Strategy 3: Filter/Overlay
┌─────────────────────────────────────┐
│  Apply dark overlay (10-20%)        │
│  Reduce brightness                  │
│  Adjust contrast                    │
└─────────────────────────────────────┘

Photos:
├── Don't invert photos
├── Slightly reduce brightness (-5%)
├── Add subtle vignette (optional)
└── Maintain color accuracy
```

**Icon Theming**:
```typescript
// Icon color mapping
const iconColors = {
  light: {
    primary: '#212121',
    secondary: '#757575',
    brand: '#6366F1',
  },
  dark: {
    primary: '#FFFFFF',
    secondary: '#B3B3B3',
    brand: '#818CF8',
  },
};

// SF Symbols (iOS) - automatic adaptation
// Material Icons - use tint color

// For custom icons:
const ThemedIcon = ({ name, color = 'primary' }) => {
  const theme = useTheme();
  const iconColor = theme.colors.icon[color];

  return <Icon name={name} color={iconColor} />;
};
```

### 5. Component Theming

**Card Component**:
```
Light Mode:
┌─────────────────────────────────────┐
│                                     │
│  Card Title                         │
│  Card description text here         │
│                                     │
│  Background: #FFFFFF                │
│  Shadow: 0 2px 8px rgba(0,0,0,0.1) │
│  Border: none                       │
└─────────────────────────────────────┘

Dark Mode:
┌─────────────────────────────────────┐
│                                     │
│  Card Title                         │
│  Card description text here         │
│                                     │
│  Background: #1E1E1E                │
│  Shadow: none (or very subtle)      │
│  Border: 1px #333333 (optional)    │
└─────────────────────────────────────┘
```

**Button Theming**:
```typescript
const buttonStyles = {
  filled: {
    light: {
      background: colors.brand.primary,
      text: '#FFFFFF',
    },
    dark: {
      background: colors.brand.primary,  // Keep brand color
      text: '#FFFFFF',
    },
  },

  outlined: {
    light: {
      background: 'transparent',
      border: colors.brand.primary,
      text: colors.brand.primary,
    },
    dark: {
      background: 'transparent',
      border: colors.brand.primaryLight,  // Lighter for visibility
      text: colors.brand.primaryLight,
    },
  },

  ghost: {
    light: {
      background: 'transparent',
      text: colors.brand.primary,
    },
    dark: {
      background: 'transparent',
      text: colors.brand.primaryLight,
    },
  },
};
```

### 6. Animation & Transitions

**Theme Switch Animation**:
```typescript
// Option 1: Fade transition
const themeTransition = {
  type: 'fade',
  duration: 200,
  easing: 'ease-out',
};

// Option 2: Cross-fade (smoother)
const crossFadeTransition = {
  type: 'crossFade',
  duration: 300,
};

// Option 3: Instant (for performance)
const instantSwitch = {
  type: 'none',
  duration: 0,
};

// Implementation
const switchTheme = async (newTheme: ThemeMode) => {
  // Animate out
  await fadeOut(200);

  // Update theme
  setTheme(newTheme);

  // Animate in
  await fadeIn(200);
};
```

### 7. Platform Implementation

**iOS Implementation**:
```swift
// SwiftUI
@Environment(\.colorScheme) var colorScheme

var body: some View {
  Text("Hello")
    .foregroundColor(colorScheme == .dark ? .white : .black)
}

// Respect system setting
UIView.appearance().overrideUserInterfaceStyle = .unspecified

// Force dark
UIView.appearance().overrideUserInterfaceStyle = .dark

// Asset Catalog
// Add "Any, Dark" appearance variants

// Dynamic colors
let backgroundColor = UIColor { traitCollection in
  return traitCollection.userInterfaceStyle == .dark
    ? UIColor(hex: "#1E1E1E")
    : UIColor(hex: "#FFFFFF")
}
```

**Android Implementation**:
```kotlin
// Jetpack Compose
val colors = if (isSystemInDarkTheme()) {
  darkColors(
    primary = Color(0xFF818CF8),
    background = Color(0xFF121212),
    surface = Color(0xFF1E1E1E),
  )
} else {
  lightColors(
    primary = Color(0xFF6366F1),
    background = Color(0xFFFFFFFF),
    surface = Color(0xFFF5F5F5),
  )
}

MaterialTheme(colors = colors) {
  // App content
}

// XML resources
// values/colors.xml (light)
// values-night/colors.xml (dark)

// AppCompat
AppCompatDelegate.setDefaultNightMode(
  AppCompatDelegate.MODE_NIGHT_FOLLOW_SYSTEM
)
```

**React Native Implementation**:
```typescript
import { useColorScheme } from 'react-native';

const App = () => {
  const colorScheme = useColorScheme();  // 'light' | 'dark'

  const theme = colorScheme === 'dark' ? darkTheme : lightTheme;

  return (
    <ThemeProvider theme={theme}>
      <NavigationContainer theme={navTheme}>
        <AppContent />
      </NavigationContainer>
    </ThemeProvider>
  );
};

// Listen for changes
import { Appearance } from 'react-native';

Appearance.addChangeListener(({ colorScheme }) => {
  // Update theme
});
```

### 8. Testing Dark Mode

**Testing Checklist**:
```
Visual Testing:
□ All text meets contrast requirements
□ Images look appropriate
□ Icons are visible
□ Borders are visible but subtle
□ Focus states are visible
□ Error states are distinguishable
□ Charts/graphs are readable
□ Shadows replaced with elevation
□ Brand colors adjusted appropriately
□ No pure black (#000000) backgrounds

Functional Testing:
□ System preference detection works
□ Manual toggle works
□ Setting persists across sessions
□ Transition animation smooth
□ No flash of wrong theme on load
□ Schedule feature works (if applicable)

Accessibility Testing:
□ WCAG contrast ratios met
□ Screen reader announces correctly
□ High contrast mode compatible
□ Reduced transparency respected
```

### 9. Accessibility Considerations

**Dark Mode Accessibility**:
```
Contrast Requirements:
├── Normal text: 4.5:1 minimum
├── Large text: 3:1 minimum
├── UI components: 3:1 minimum
├── Focus indicators: 3:1 minimum
└── Recommend: 7:1 for body text

Common Issues:
├── Low contrast text on dark surfaces
├── Colored text that doesn't adapt
├── Icons that become invisible
├── Borders that disappear
└── Status colors that don't distinguish

Solutions:
├── Test with contrast checker
├── Use semantic color tokens
├── Test with vision impairments
├── Provide high contrast option
└── Don't rely on color alone
```

### 10. Theme Persistence

**Storage Strategy**:
```typescript
interface ThemeStorage {
  // Local storage
  key: 'user_theme_preference';
  default: 'system';

  // Sync across devices (optional)
  cloudSync: boolean;

  // Initial load
  loadStrategy: 'async' | 'blocking';

  // Flash prevention
  preventFlash: {
    enabled: true;
    method: 'css_variable' | 'inline_style' | 'ssr';
  };
}

// Prevent flash of wrong theme
// In HTML head:
<script>
  const theme = localStorage.getItem('theme') || 'system';
  const resolved = theme === 'system'
    ? (window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light')
    : theme;
  document.documentElement.setAttribute('data-theme', resolved);
</script>
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Token Architecture**: Light and dark color tokens
2. **Color Strategy**: Adaptation rules, elevation colors
3. **Theme Settings**: UI, modes, scheduling
4. **Image Handling**: Adaptation strategies
5. **Icon Theming**: Color mapping, adaptation
6. **Component Themes**: Card, button, input examples
7. **Transition Animation**: Switch animation specs
8. **Platform Code**: iOS, Android, React Native
9. **Testing Checklist**: Visual, functional, accessibility
10. **Persistence**: Storage, flash prevention
