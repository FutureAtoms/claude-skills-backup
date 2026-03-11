---
name: ui-ux-icon-design
description: Design icon systems with SF Symbols, Material Symbols, custom icons, and accessibility. Use for iconography design.
argument-hint: "[icon or feature name]"
allowed-tools: Read, Glob, Grep
---

# Icon & Iconography Design

Design icons and icon system for: $ARGUMENTS

## Expert Knowledge

You are an iconography specialist with expertise in:
- SF Symbols design guidelines
- Material Symbols standards
- Custom icon design
- Icon accessibility
- Icon animation
- Scalable icon systems

## Iconography Principles

### 1. Icon System Architecture

```
┌─────────────────────────────────────────────────────┐
│                  ICON SYSTEM                        │
├─────────────────────────────────────────────────────┤
│                                                     │
│  SYSTEM ICONS (Platform provided)                  │
│  ├── SF Symbols (iOS)                              │
│  ├── Material Symbols (Android)                    │
│  └── Platform-specific actions                     │
│                                                     │
│  PRODUCT ICONS (Custom branded)                    │
│  ├── App icon                                      │
│  ├── Feature icons                                 │
│  └── Category/section icons                        │
│                                                     │
│  UI ICONS (Interface elements)                     │
│  ├── Navigation (home, back, menu)                 │
│  ├── Actions (edit, delete, share)                 │
│  ├── Status (success, error, loading)              │
│  └── Objects (file, person, settings)              │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 2. Platform Icon Systems

**SF Symbols (iOS)**:
```
6,000+ symbols available
4 rendering modes:
  - Monochrome (single color)
  - Hierarchical (depth with opacity)
  - Palette (custom multi-color)
  - Multicolor (fixed colors)

9 weights: Ultralight → Black
3 scales: Small, Medium, Large

Usage:
  Image(systemName: "heart.fill")
      .symbolRenderingMode(.hierarchical)
      .foregroundStyle(.red)
```

**Material Symbols (Android)**:
```
3,000+ symbols available
3 styles:
  - Outlined (default)
  - Rounded
  - Sharp

Variable font axes:
  - Weight: 100-700
  - Fill: 0-1
  - Grade: -25 to 200
  - Optical size: 20-48

Usage:
  Icon(
      Icons.Outlined.Favorite,
      modifier = Modifier.size(24.dp)
  )
```

### 3. Icon Sizing Standards

**iOS Sizes**:
```
┌─────────────────────────────────────┐
│ Context          │ Size            │
├─────────────────────────────────────┤
│ Tab bar          │ 25pt (30 max)   │
│ Navigation bar   │ 22pt            │
│ Toolbar          │ 22pt            │
│ List/Table cell  │ 24-29pt         │
│ Inline with text │ Match text size │
│ Action button    │ 20-28pt         │
└─────────────────────────────────────┘
```

**Android Sizes (Material)**:
```
┌─────────────────────────────────────┐
│ Context          │ Size            │
├─────────────────────────────────────┤
│ System icons     │ 24dp            │
│ Touch target     │ 48dp (with pad) │
│ App bar          │ 24dp            │
│ Bottom nav       │ 24dp            │
│ FAB icon         │ 24dp            │
│ List avatar      │ 40dp            │
│ Thumbnail        │ 56dp            │
└─────────────────────────────────────┘
```

### 4. Icon Grid & Keylines

**24dp Icon Grid**:
```
┌──────────────────────────┐
│ ┌────────────────────┐  │
│ │                    │  │ ← 2dp padding
│ │   ┌──────────┐    │  │
│ │   │          │    │  │
│ │   │  ICON    │    │  │ ← 20dp live area
│ │   │          │    │  │
│ │   └──────────┘    │  │
│ │                    │  │
│ └────────────────────┘  │
└──────────────────────────┘
      24dp total
```

**Keyline Shapes**:
```
Square:    20 × 20dp
Circle:    22dp diameter
Vertical:  20 × 22dp
Horizontal: 22 × 20dp
```

### 5. Icon Design Principles

**Visual Consistency**:
```
✓ Consistent stroke width (1.5-2pt at 24dp)
✓ Consistent corner radius (2dp)
✓ Uniform visual weight
✓ Aligned to pixel grid
✓ Same perspective/style
```

**Clarity & Recognition**:
```
✓ Simple, not complex
✓ Recognizable at small sizes
✓ Clear silhouette
✓ Minimal detail
✓ Universal meaning
```

**Optical Balance**:
```
Circle appears smaller → make slightly larger
Square appears larger → keep as is
Triangle points → extend slightly beyond frame
```

### 6. Icon States

```
┌─────────────────────────────────────────────────┐
│ State      │ Treatment                          │
├─────────────────────────────────────────────────┤
│ Default    │ 100% opacity, default color        │
│ Hover      │ 100% opacity, slightly darker      │
│ Pressed    │ 87% opacity, darker                │
│ Focused    │ 100% opacity + focus ring          │
│ Disabled   │ 38% opacity                        │
│ Selected   │ Filled variant or accent color     │
│ Active     │ Accent color + filled              │
└─────────────────────────────────────────────────┘
```

**Filled vs Outlined**:
```
Outlined: Default state, inactive
Filled:   Selected state, active

Example:
  ○ Home (unselected)
  ● Home (selected/current)
```

### 7. Icon + Text Pairing

**Alignment**:
```
[🏠] Home      ← Icon vertically centered with text
                  8-12dp spacing between icon and text

Button example:
┌─────────────────────┐
│  [+]  Add Item     │
└─────────────────────┘
   8dp gap
```

**Size Relationship**:
```
Icon size should relate to text size:
  Text 14pt → Icon 16-18dp
  Text 16pt → Icon 20-24dp
  Text 20pt → Icon 24-28dp
```

### 8. Animated Icons

**Micro-animation Types**:
```
State change:    Heart outline → filled (like)
Feedback:        Checkmark draws in (success)
Loading:         Spinner rotation
Attention:       Shake/bounce (notification)
Transition:      Morph between icons (menu ↔ close)
```

**Animation Specs**:
```
Duration:   150-300ms
Easing:     ease-out (state changes)
            spring (interactive)
Trigger:    User interaction or state change
```

**SF Symbols Animation**:
```swift
Image(systemName: "heart.fill")
    .symbolEffect(.bounce, value: isLiked)
    .symbolEffect(.pulse)
    .symbolEffect(.variableColor)
```

### 9. Custom Icon Creation

**Design Process**:
```
1. Research existing patterns
2. Start with basic shapes
3. Work on pixel grid
4. Test at target sizes
5. Ensure optical balance
6. Export in multiple sizes
```

**Export Formats**:
```
iOS:
  @1x: 24pt (24px)
  @2x: 24pt (48px)
  @3x: 24pt (72px)
  Format: PDF or SVG (vector)

Android:
  mdpi:   24dp (24px)
  hdpi:   24dp (36px)
  xhdpi:  24dp (48px)
  xxhdpi: 24dp (72px)
  xxxhdpi: 24dp (96px)
  Format: Vector drawable or PNG
```

### 10. Accessibility

**Requirements**:
```
✓ Minimum touch target: 44pt (iOS) / 48dp (Android)
✓ Accessibility label for all icons
✓ Don't rely on color alone
✓ Sufficient contrast (3:1 minimum)
✓ Meaningful labels (not "icon" or "button")
```

**Label Examples**:
```
✗ "Star icon"
✓ "Add to favorites"

✗ "Button"
✓ "Share post"

✗ "Menu"
✓ "Open navigation menu"
```

### 11. App Icon Design

**iOS App Icon**:
```
Sizes needed:
  1024×1024 (App Store)
  180×180   (iPhone @3x)
  120×120   (iPhone @2x)
  167×167   (iPad Pro)
  152×152   (iPad)
  80×80     (Spotlight @2x)
  60×60     (Settings @2x)

Rules:
  - No transparency
  - No rounded corners (system adds)
  - Simple, recognizable
  - Works at all sizes
```

**Android Adaptive Icons**:
```
Two layers:
  Foreground: 108×108dp (72dp safe zone)
  Background: 108×108dp (solid or pattern)

Masks applied by system:
  Circle, squircle, rounded square, etc.

Export:
  - Foreground PNG/vector
  - Background color/image
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Icon inventory (all icons needed)
2. Icon style guide
3. Size specifications
4. State definitions
5. Animation specifications
6. Accessibility labels
7. Custom icon designs (if needed)
8. Export specifications
