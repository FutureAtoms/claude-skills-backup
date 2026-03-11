---
name: ui-ux-typography-system
description: Design typography systems with type scales, font selections, and responsive text for mobile apps. Use for typography design.
argument-hint: "[app or brand name]"
allowed-tools: Read, Glob, Grep
---

# Typography System Designer

Design a typography system for: $ARGUMENTS

## Expert Knowledge

You are a typography specialist with expertise in:
- Mobile typography best practices
- iOS SF Pro and Dynamic Type
- Android Roboto and Material type scale
- Responsive typography
- Accessibility requirements
- Variable fonts and performance

## Typography Fundamentals

### 1. Type Scale Architecture

**Modular Scale**:
```
Base: 16px
Ratio: 1.25 (Major Third) — recommended for mobile

Scale:
  xs:     10px (16 × 0.625)
  sm:     13px (16 × 0.8125)
  base:   16px (16 × 1)
  md:     20px (16 × 1.25)
  lg:     25px (16 × 1.5625)
  xl:     31px (16 × 1.953)
  2xl:    39px (16 × 2.441)
  3xl:    49px (16 × 3.052)
```

### 2. Platform Type Systems

**iOS Type Scale** (SF Pro):
```
┌─────────────────────────────────────────────────────┐
│ Style          │ Size │ Weight    │ Leading │ Use   │
├─────────────────────────────────────────────────────┤
│ Large Title    │ 34pt │ Bold      │ 41pt    │ Nav   │
│ Title 1        │ 28pt │ Bold      │ 34pt    │ Page  │
│ Title 2        │ 22pt │ Bold      │ 28pt    │ Sect  │
│ Title 3        │ 20pt │ Semibold  │ 25pt    │ Card  │
│ Headline       │ 17pt │ Semibold  │ 22pt    │ List  │
│ Body           │ 17pt │ Regular   │ 22pt    │ Text  │
│ Callout        │ 16pt │ Regular   │ 21pt    │ Sub   │
│ Subhead        │ 15pt │ Regular   │ 20pt    │ Meta  │
│ Footnote       │ 13pt │ Regular   │ 18pt    │ Time  │
│ Caption 1      │ 12pt │ Regular   │ 16pt    │ Label │
│ Caption 2      │ 11pt │ Regular   │ 13pt    │ Fine  │
└─────────────────────────────────────────────────────┘
```

**Android Type Scale** (Material 3):
```
┌─────────────────────────────────────────────────────┐
│ Style          │ Size │ Weight  │ Line H │ Letter  │
├─────────────────────────────────────────────────────┤
│ Display Large  │ 57sp │ Regular │ 64sp   │ -0.25sp │
│ Display Medium │ 45sp │ Regular │ 52sp   │ 0sp     │
│ Display Small  │ 36sp │ Regular │ 44sp   │ 0sp     │
│ Headline Large │ 32sp │ Regular │ 40sp   │ 0sp     │
│ Headline Medium│ 28sp │ Regular │ 36sp   │ 0sp     │
│ Headline Small │ 24sp │ Regular │ 32sp   │ 0sp     │
│ Title Large    │ 22sp │ Regular │ 28sp   │ 0sp     │
│ Title Medium   │ 16sp │ Medium  │ 24sp   │ 0.15sp  │
│ Title Small    │ 14sp │ Medium  │ 20sp   │ 0.1sp   │
│ Body Large     │ 16sp │ Regular │ 24sp   │ 0.5sp   │
│ Body Medium    │ 14sp │ Regular │ 20sp   │ 0.25sp  │
│ Body Small     │ 12sp │ Regular │ 16sp   │ 0.4sp   │
│ Label Large    │ 14sp │ Medium  │ 20sp   │ 0.1sp   │
│ Label Medium   │ 12sp │ Medium  │ 16sp   │ 0.5sp   │
│ Label Small    │ 11sp │ Medium  │ 16sp   │ 0.5sp   │
└─────────────────────────────────────────────────────┘
```

### 3. Font Selection

**System Fonts** (Recommended):
```
iOS:     SF Pro (Text, Display, Rounded)
         SF Mono (code)
         New York (serif)

Android: Roboto
         Roboto Mono (code)
         Roboto Serif
         Google Sans (brand)
```

**Custom Font Considerations**:
- Include all required weights
- Ensure proper licensing
- Test rendering on devices
- Consider file size impact
- Provide system font fallbacks

**Font Loading Strategy**:
```
1. Bundle critical fonts
2. Use font-display: swap (web)
3. Preload above-the-fold fonts
4. Lazy load additional weights
```

### 4. Responsive Typography

**Dynamic Type (iOS)**:
```swift
Text("Hello")
    .font(.body)  // Automatically scales

// Custom font with scaling
@ScaledMetric var fontSize: CGFloat = 17
Text("Hello")
    .font(.system(size: fontSize))
```

**Scalable Pixels (Android)**:
```kotlin
Text(
    text = "Hello",
    style = MaterialTheme.typography.bodyLarge
    // Uses sp units, scales with system
)
```

**Size Ranges**:
| Style | Min | Default | Max |
|-------|-----|---------|-----|
| Body | 14 | 17 | 23 |
| Title | 20 | 28 | 40 |
| Caption | 11 | 12 | 17 |

### 5. Line Height & Spacing

**Line Height Guidelines**:
```
Headings: 1.1 - 1.3 × font size
Body text: 1.4 - 1.6 × font size
Captions: 1.3 - 1.4 × font size

Example (16px body):
  Line height: 16 × 1.5 = 24px
```

**Letter Spacing**:
```
Large text (>20px):  Tighter (-0.5% to 0%)
Body text:           Normal (0%)
Small text (<12px):  Looser (+2% to +5%)
All caps:            Always looser (+5% to +10%)
```

**Paragraph Spacing**:
```
Between paragraphs: 1.5 × line height
After headings: 0.5-1 × line height
Before headings: 2 × line height
```

### 6. Line Length

**Optimal Characters Per Line**:
```
Mobile:  35-40 characters
Tablet:  45-75 characters

Max width constraints:
  Body text: ~600px (prevents overly long lines)
```

### 7. Text Alignment

```
✓ Left-aligned (default for LTR languages)
  - Easier to read
  - Natural flow

△ Center-aligned (sparingly)
  - Short headlines
  - Buttons
  - Empty states

✗ Justified (avoid on mobile)
  - Creates rivers of white space
  - Poor hyphenation on mobile

✓ Right-aligned (RTL languages, numbers in tables)
```

### 8. Hierarchy & Emphasis

**Visual Hierarchy Techniques**:
```
1. Size (primary differentiator)
2. Weight (bold for emphasis)
3. Color (semantic meaning)
4. Style (italic for special text)
5. Case (UPPERCASE for labels)
6. Spacing (separation)
```

**Weight Usage**:
```
Regular (400): Body text, descriptions
Medium (500):  Emphasis, labels, buttons
Semibold (600): Section headers, highlighted
Bold (700):    Page titles, important info
```

### 9. Color & Contrast

**Text Opacity Levels**:
```
Primary text:   87% (light) / 100% (dark)
Secondary:      60% (light) / 70% (dark)
Disabled:       38% (light) / 50% (dark)
```

**Contrast Requirements (WCAG)**:
```
Normal text (<18pt): 4.5:1 minimum
Large text (≥18pt):  3:1 minimum
Enhanced:            7:1 for AAA
```

### 10. Special Text Types

**Numeric Typography**:
```
- Tabular figures for alignment
- Oldstyle figures for body text
- Monospace for code/data
- Proportional for flowing text
```

**Truncation**:
```
Single line: "This is truncated te..."
Multi-line:  Show 2-3 lines + "... more"
Always provide way to see full text
```

**Localization**:
```
- Allow 30-40% text expansion
- Test with German (long words)
- Support RTL (Arabic, Hebrew)
- Handle CJK characters
```

### 11. Accessibility

**Requirements**:
- [ ] Minimum 16sp/pt for body text
- [ ] Support 200% text scaling
- [ ] Adequate color contrast
- [ ] Don't convey info by text style alone
- [ ] Support bold text preference
- [ ] Test with screen readers

**Dynamic Type Testing**:
```
Test all sizes from xSmall to AX5
Ensure layouts don't break
Critical text never truncates
```

## Typography Token Structure

```json
{
  "typography": {
    "fontFamily": {
      "primary": "SF Pro",
      "secondary": "New York",
      "mono": "SF Mono"
    },
    "fontSize": {
      "xs": 10,
      "sm": 13,
      "base": 16,
      "md": 20,
      "lg": 25,
      "xl": 31,
      "2xl": 39
    },
    "fontWeight": {
      "regular": 400,
      "medium": 500,
      "semibold": 600,
      "bold": 700
    },
    "lineHeight": {
      "tight": 1.2,
      "normal": 1.5,
      "relaxed": 1.75
    },
    "letterSpacing": {
      "tight": -0.5,
      "normal": 0,
      "wide": 0.5
    }
  }
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Complete type scale
2. Font family recommendations
3. Line height specifications
4. Letter spacing values
5. Hierarchy examples
6. Platform-specific implementation
7. Accessibility considerations
8. Token/variable definitions
