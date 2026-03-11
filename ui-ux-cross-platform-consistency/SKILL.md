---
name: ui-ux-cross-platform-consistency
description: Design consistent cross-platform experiences for iOS and Android with shared tokens and adaptive components. Use for multi-platform design.
argument-hint: "[feature or component name]"
allowed-tools: Read, Glob, Grep
---

# Cross-Platform Consistency Design

Design consistent cross-platform experiences for: $ARGUMENTS

## Expert Knowledge

You are a cross-platform design specialist with expertise in:
- iOS and Android platform guidelines harmonization
- Shared design token systems
- Platform-adaptive component design
- Consistent UX across different platforms
- React Native cross-platform patterns
- Design system scalability
- Multi-platform testing strategies
- Brand consistency across touchpoints

## Cross-Platform Design Principles

### 1. Platform Philosophy

**Design Approach**:
```
┌─────────────────────────────────────────────────────┐
│         CROSS-PLATFORM DESIGN SPECTRUM              │
├─────────────────────────────────────────────────────┤
│                                                     │
│  IDENTICAL ←─────────────────────────→ NATIVE      │
│                                                     │
│  Same UI         Adaptive UI       Platform-native │
│  everywhere      core + native     components      │
│                  details                           │
│                                                     │
│  ✗ Feels         ✓ RECOMMENDED      ✗ High        │
│    foreign         Balanced           maintenance  │
│                    approach                        │
│                                                     │
└─────────────────────────────────────────────────────┘

Recommended Approach: Adaptive UI
├── Consistent brand and UX
├── Platform-native interactions
├── Shared design tokens
└── Adaptive components
```

### 2. Shared Design Tokens

**Token Structure**:
```typescript
// Shared tokens (platform-agnostic)
const tokens = {
  colors: {
    // Brand colors - identical across platforms
    brand: {
      primary: '#6366F1',
      secondary: '#8B5CF6',
      accent: '#F59E0B',
    },
    // Semantic colors - platform may influence
    semantic: {
      success: '#10B981',
      warning: '#F59E0B',
      error: '#EF4444',
      info: '#3B82F6',
    },
  },

  typography: {
    // Scale is shared, font family adapts
    scale: {
      xs: 12,
      sm: 14,
      base: 16,
      lg: 18,
      xl: 20,
      '2xl': 24,
      '3xl': 30,
    },
  },

  spacing: {
    // Consistent spacing scale
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
    '2xl': 48,
  },

  radii: {
    sm: 4,
    md: 8,
    lg: 12,
    xl: 16,
    full: 9999,
  },
};

// Platform-specific overrides
const platformTokens = {
  ios: {
    typography: {
      fontFamily: {
        regular: 'SF Pro Text',
        medium: 'SF Pro Text Medium',
        bold: 'SF Pro Text Bold',
      },
    },
    touchTarget: 44,  // pts
  },
  android: {
    typography: {
      fontFamily: {
        regular: 'Roboto',
        medium: 'Roboto Medium',
        bold: 'Roboto Bold',
      },
    },
    touchTarget: 48,  // dp
  },
};
```

### 3. Component Mapping

**Platform Component Mapping**:
```
┌─────────────────────────────────────────────────────┐
│           COMPONENT PLATFORM MAPPING                │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Shared Component    iOS              Android       │
│  ────────────────────────────────────────────────  │
│  Button              UIButton         Material Btn  │
│  Navigation          UINavigationBar  TopAppBar     │
│  Tab Bar             UITabBar         Bottom Nav    │
│  List                UITableView      RecyclerView  │
│  Switch              UISwitch         Switch        │
│  Dialog              Alert Controller Dialog        │
│  Action Sheet        Action Sheet     Bottom Sheet  │
│  Date Picker         UIDatePicker     DatePicker    │
│  Segmented           Segmented Ctrl   Tabs          │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Adaptive Component Pattern**:
```typescript
// Button component with platform adaptations
interface ButtonProps {
  variant: 'filled' | 'outlined' | 'text';
  size: 'sm' | 'md' | 'lg';
  label: string;
  onPress: () => void;
}

const Button: React.FC<ButtonProps> = (props) => {
  const styles = useButtonStyles(props);

  return (
    <Pressable
      style={styles.container}
      android_ripple={{ color: styles.rippleColor }}  // Android only
      onPress={props.onPress}
    >
      {({ pressed }) => (
        <View style={[
          styles.inner,
          pressed && Platform.OS === 'ios' && styles.pressed  // iOS only
        ]}>
          <Text style={styles.label}>{props.label}</Text>
        </View>
      )}
    </Pressable>
  );
};
```

### 4. Navigation Patterns

**Tab Navigation**:
```
iOS (Bottom Tab Bar):
┌─────────────────────────────────────────────┐
│  Content Area                               │
│                                             │
│                                             │
├─────────────────────────────────────────────┤
│  🏠    📚    🎤    👤                        │
│ Home  Learn  Chat Profile                   │
└─────────────────────────────────────────────┘

Android (Bottom Navigation):
┌─────────────────────────────────────────────┐
│  Content Area                               │
│                                             │
│                                             │
├─────────────────────────────────────────────┤
│   🏠      📚       🎤       👤              │
│  Home   Learn    Chat    Profile            │
│         (with Material ripple)              │
└─────────────────────────────────────────────┘

Consistent Behaviors:
├── Same tab order
├── Same icons
├── Same labels
├── Platform-specific animations
└── Platform-specific visual feedback
```

**Stack Navigation**:
```
iOS Navigation:
┌─────────────────────────────────────┐
│ < Back     Title        [Action]   │
├─────────────────────────────────────┤
│                                     │
│  Content                            │
│  (Swipe from left edge to go back) │
│                                     │
└─────────────────────────────────────┘

Android Navigation:
┌─────────────────────────────────────┐
│ [←]  Title                [Action] │
├─────────────────────────────────────┤
│                                     │
│  Content                            │
│  (System back button/gesture)       │
│                                     │
└─────────────────────────────────────┘

Shared Behaviors:
├── Same screen flow
├── Same content structure
├── Platform-specific header style
├── Platform-specific back behavior
└── Consistent transition direction
```

### 5. Interaction Patterns

**Touch Feedback**:
```
iOS Touch Feedback:
├── Highlight: Opacity reduction (0.7)
├── Scale: Slight scale down (0.98)
├── Haptics: UIFeedbackGenerator
└── Animation: Spring physics

Android Touch Feedback:
├── Ripple: Material ripple effect
├── Elevation: Shadow change
├── Haptics: HapticFeedbackConstants
└── Animation: Material motion

Implementation:
// Shared
const touchableStyle = {
  pressedOpacity: Platform.select({
    ios: 0.7,
    android: 1,  // Ripple handles feedback
  }),
};

// Platform-specific props
const platformProps = Platform.select({
  ios: {},
  android: {
    android_ripple: {
      color: 'rgba(0, 0, 0, 0.12)',
      borderless: false,
    },
  },
});
```

### 6. Typography Adaptation

**Font Mapping**:
```
┌─────────────────────────────────────────────────────┐
│              TYPOGRAPHY MAPPING                     │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Semantic       iOS              Android           │
│  ──────────────────────────────────────────────    │
│  Display        SF Pro Display   Roboto           │
│  Body           SF Pro Text      Roboto           │
│  Mono           SF Mono          Roboto Mono      │
│                                                     │
│  Weight Mapping:                                   │
│  ──────────────────────────────────────────────    │
│  400 (Regular)  SF Pro Regular   Roboto Regular   │
│  500 (Medium)   SF Pro Medium    Roboto Medium    │
│  600 (Semibold) SF Pro Semibold  Roboto Medium    │
│  700 (Bold)     SF Pro Bold      Roboto Bold      │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 7. Modal & Dialog Patterns

**Action Sheets vs Bottom Sheets**:
```
iOS Action Sheet:
┌─────────────────────────────────────┐
│                                     │
│  [Dimmed background]               │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ Share Progress               │    │
│  ├─────────────────────────────┤    │
│  │ Copy Link                   │    │
│  ├─────────────────────────────┤    │
│  │ More Options                │    │
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ Cancel                      │    │
│  └─────────────────────────────┘    │
└─────────────────────────────────────┘

Android Bottom Sheet:
┌─────────────────────────────────────┐
│                                     │
│  [Dimmed background]               │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ ─────                       │ ← Drag handle
│  │                             │    │
│  │ 📤 Share Progress           │    │
│  │ 🔗 Copy Link                │    │
│  │ ⚙️ More Options             │    │
│  │                             │    │
│  └─────────────────────────────┘    │
└─────────────────────────────────────┘

Shared Behaviors:
├── Same options available
├── Same order
├── Platform-native presentation
└── Dismiss on outside tap
```

### 8. Testing Strategy

**Cross-Platform Testing Matrix**:
```
┌─────────────────────────────────────────────────────┐
│  Device           OS Version      Screen Size      │
├─────────────────────────────────────────────────────┤
│  iPhone SE        iOS 26          Small            │
│  iPhone 15        iOS 26          Medium           │
│  iPhone 15 Max    iOS 26          Large            │
│  iPad Pro         iPadOS 26       Tablet           │
├─────────────────────────────────────────────────────┤
│  Pixel 6a         Android 15      Small            │
│  Pixel 8          Android 15      Medium           │
│  Samsung S24 Ultra Android 15     Large            │
│  Samsung Tab S9   Android 15      Tablet           │
└─────────────────────────────────────────────────────┘

Test Categories:
├── Visual consistency
├── Interaction patterns
├── Accessibility
├── Performance
├── Navigation flows
└── Platform-specific features
```

## Consistency Checklist

```
Before Release:
□ Design tokens synced across platforms
□ All components tested on both platforms
□ Navigation flows identical
□ Touch targets meet platform minimums
□ Typography scales properly
□ Icons render correctly
□ Accessibility tested on both
□ Dark mode consistent
□ Error states consistent
□ Loading states consistent
□ Empty states consistent
□ Animations feel natural on each platform
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Token System**: Shared and platform-specific tokens
2. **Component Mapping**: Platform adaptations for each component
3. **Navigation Patterns**: Consistent navigation with platform feel
4. **Interaction Specs**: Touch feedback, gestures per platform
5. **Typography System**: Font mapping and scales
6. **Icon Strategy**: Icon selection and mapping
7. **Modal Patterns**: Action sheets, dialogs, bottom sheets
8. **Testing Strategy**: Cross-platform test matrix
9. **Documentation**: Design system documentation structure
10. **Consistency Checklist**: QA checklist for releases
