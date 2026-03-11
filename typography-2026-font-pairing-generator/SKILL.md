---
name: typography-2026-font-pairing-generator
description: AI-assisted font pairing recommendations based on brand personality, industry, and target audience. Provides 3-5 curated pairings with implementation tokens.
argument-hint: "[brand-description] - e.g., \"fintech startup\", \"kids education app\", \"luxury fashion\""
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit
---

# Font Pairing Generator 2026

AI-assisted typography recommendations based on your brand's personality, industry, and audience.

## How to Use This Skill

Provide context about your project:
- **Industry/Sector**: fintech, education, healthcare, fashion, etc.
- **Brand Personality**: modern, playful, luxurious, professional, etc.
- **Target Audience**: age range, demographics, use case
- **Design Style**: minimalist, bold, editorial, claymorphism, etc.

Example: `/typography-2026:font-pairing-generator playful language learning app for young adults with claymorphism design`

---

## Pairing Decision Framework

### Step 1: Identify Brand Archetype

| Archetype | Keywords | Font Style Direction |
|-----------|----------|----------------------|
| **Innovator** | tech, startup, cutting-edge | Geometric sans, clean |
| **Sage** | education, professional, trusted | Humanist sans, readable |
| **Creator** | design, artistic, expressive | Display, unique character |
| **Caregiver** | healthcare, wellness, supportive | Rounded, warm humanist |
| **Explorer** | travel, adventure, freedom | Bold sans, dynamic |
| **Ruler** | luxury, premium, authority | High-contrast serif |
| **Jester** | fun, playful, entertaining | Rounded, friendly |
| **Everyman** | accessible, universal, reliable | Neutral sans |

### Step 2: Match Contrast Principles

```
Heading ←→ Body pairing should have:
- Contrast in style (serif + sans, geometric + humanist)
- Similarity in era (both modern, or both classic)
- Compatible x-heights
- Similar or complementary weights available
```

### Step 3: Consider Technical Requirements

- Language support needed
- Variable font preference
- Commercial vs. free license
- Bundle size constraints

---

## Curated Pairing Collections

### Collection 1: Modern Tech Startups

#### Pairing A: "Clean Innovation"
```yaml
heading: Geist Bold
body: Geist Regular
mono: Geist Mono
personality: Sharp, technical, Vercel-inspired
best_for: Developer tools, SaaS platforms
license: Free (Vercel)
```

#### Pairing B: "Friendly Fintech"
```yaml
heading: Satoshi Bold
body: Satoshi Regular
mono: JetBrains Mono
personality: Modern, approachable, trustworthy
best_for: Fintech, AI products, dashboards
license: Free (Fontshare)
```

#### Pairing C: "Universal SaaS"
```yaml
heading: Inter Display Semi-Bold
body: Inter Regular
mono: Fira Code
personality: Versatile, readable, professional
best_for: Any SaaS, web apps, cross-platform
license: Free
```

---

### Collection 2: Education & Learning

#### Pairing A: "Playful Learning" (Recommended for Leviosa)
```yaml
heading: Quicksand Bold
body: Nunito Regular
accent: Nunito SemiBold
personality: Soft, friendly, approachable
best_for: Language learning, kids education, gamified apps
license: Free (Google Fonts)
tokens:
  display: Quicksand-Bold
  heading: Nunito-Bold
  body: Nunito-Regular
  caption: Nunito-Medium
```

#### Pairing B: "Academic Warmth"
```yaml
heading: Lora Bold
body: Source Sans Pro Regular
personality: Warm, scholarly, readable
best_for: Educational content, research platforms
license: Free (Google Fonts)
```

#### Pairing C: "Modern Education"
```yaml
heading: Poppins SemiBold
body: Open Sans Regular
personality: Clean, contemporary, accessible
best_for: EdTech platforms, online courses
license: Free (Google Fonts)
```

---

### Collection 3: Healthcare & Wellness

#### Pairing A: "Calm & Clear"
```yaml
heading: Source Sans Pro SemiBold
body: Source Sans Pro Regular
personality: Professional, trustworthy, calm
best_for: Healthcare apps, medical platforms
license: Free (Adobe/Google)
```

#### Pairing B: "Wellness Soft"
```yaml
heading: Nunito Bold
body: Open Sans Regular
personality: Approachable, calming, friendly
best_for: Mental health, wellness, meditation
license: Free (Google Fonts)
```

---

### Collection 4: Premium & Luxury

#### Pairing A: "Editorial Elegance"
```yaml
heading: Playfair Display Bold
body: Lato Regular
personality: Sophisticated, editorial, classic
best_for: Fashion, lifestyle, luxury brands
license: Free (Google Fonts)
```

#### Pairing B: "Minimalist Luxury"
```yaml
heading: Cormorant Garamond Medium
body: Montserrat Light
personality: Refined, understated, premium
best_for: High-end products, art galleries
license: Free (Google Fonts)
```

---

### Collection 5: Bold Brands & Gaming

#### Pairing A: "Impact Player"
```yaml
heading: Monument Extended Bold
body: Inter Regular
personality: Bold, statement, attention-grabbing
best_for: Gaming, Web3, bold tech brands
license: Commercial (Pangram Pangram)
```

#### Pairing B: "Free Bold Alternative"
```yaml
heading: Bebas Neue
body: Space Grotesk Regular
personality: Condensed, impactful, modern
best_for: Gaming, sports, entertainment
license: Free (Google Fonts)
```

---

## Implementation Templates

### Template: Typography Token System

```typescript
// packages/ui/src/tokens/typography.ts

// Replace with your selected pairing
export const typography = {
  // Font families
  fonts: {
    display: 'Quicksand-Bold',      // Large headlines
    heading: 'Nunito-Bold',         // Section headings
    subheading: 'Nunito-SemiBold',  // Subheadings
    body: 'Nunito-Regular',         // Body text
    bodyMedium: 'Nunito-Medium',    // Emphasized body
    caption: 'Nunito-Regular',      // Captions, labels
    mono: 'JetBrainsMono-Regular',  // Code, data
  },

  // Size scale
  sizes: {
    display1: { fontSize: 48, lineHeight: 56 },
    display2: { fontSize: 36, lineHeight: 44 },
    h1: { fontSize: 28, lineHeight: 36 },
    h2: { fontSize: 24, lineHeight: 32 },
    h3: { fontSize: 20, lineHeight: 28 },
    h4: { fontSize: 18, lineHeight: 24 },
    body: { fontSize: 16, lineHeight: 26 },
    bodySmall: { fontSize: 14, lineHeight: 22 },
    caption: { fontSize: 12, lineHeight: 18 },
  },

  // Letter spacing
  tracking: {
    tight: -0.5,
    normal: 0,
    wide: 0.5,
    wider: 1.0,
  },
};
```

### Template: Font Loading Setup

```typescript
// apps/mobile/app/_layout.tsx
import { useFonts } from 'expo-font';
import {
  Quicksand_400Regular,
  Quicksand_500Medium,
  Quicksand_600SemiBold,
  Quicksand_700Bold,
} from '@expo-google-fonts/quicksand';
import {
  Nunito_400Regular,
  Nunito_500Medium,
  Nunito_600SemiBold,
  Nunito_700Bold,
} from '@expo-google-fonts/nunito';

export default function RootLayout() {
  const [fontsLoaded] = useFonts({
    // Quicksand for display
    'Quicksand-Regular': Quicksand_400Regular,
    'Quicksand-Medium': Quicksand_500Medium,
    'Quicksand-SemiBold': Quicksand_600SemiBold,
    'Quicksand-Bold': Quicksand_700Bold,

    // Nunito for body
    'Nunito-Regular': Nunito_400Regular,
    'Nunito-Medium': Nunito_500Medium,
    'Nunito-SemiBold': Nunito_600SemiBold,
    'Nunito-Bold': Nunito_700Bold,
  });

  // ...
}
```

### Template: Text Component

```typescript
// packages/ui/src/components/Text.tsx
import { Text as RNText, TextStyle } from 'react-native';
import { typography } from '../tokens/typography';

type TextVariant = keyof typeof typography.sizes;

interface TextProps {
  variant?: TextVariant;
  weight?: 'regular' | 'medium' | 'semibold' | 'bold';
  children: React.ReactNode;
  style?: TextStyle;
}

export function Text({
  variant = 'body',
  weight = 'regular',
  children,
  style
}: TextProps) {
  const sizeStyle = typography.sizes[variant];

  const fontFamily = {
    regular: typography.fonts.body,
    medium: typography.fonts.bodyMedium,
    semibold: typography.fonts.subheading,
    bold: typography.fonts.heading,
  }[weight];

  return (
    <RNText style={[sizeStyle, { fontFamily }, style]}>
      {children}
    </RNText>
  );
}
```

---

## Quick Reference: Pairing by Use Case

| Use Case | Recommended Pairing | Style |
|----------|---------------------|-------|
| Language Learning | Quicksand + Nunito | Playful, friendly |
| SaaS Dashboard | Inter + Inter | Clean, versatile |
| Developer Tool | Geist + Geist Mono | Technical, sharp |
| Health App | Source Sans + Source Sans | Clear, trustworthy |
| Fashion Editorial | Playfair + Lato | Elegant, refined |
| Kids Education | Nunito + Nunito | Rounded, approachable |
| Financial Services | Inter + Source Serif | Professional, serious |
| Gaming | Bebas Neue + Space Grotesk | Bold, energetic |
| Meditation | Nunito + Open Sans | Calm, soft |
| E-commerce | Montserrat + Open Sans | Modern, clear |

---

## Custom Pairing Request

To generate a custom pairing, provide:

```yaml
brand_name: "Your Brand"
industry: "e.g., fintech, education, healthcare"
personality_keywords:
  - "e.g., modern"
  - "friendly"
  - "professional"
target_audience: "e.g., young professionals, students, seniors"
design_style: "e.g., minimalist, playful, corporate"
must_have:
  - "e.g., variable font support"
  - "free license"
  - "CJK support"
```

The generator will output:
1. 3-5 pairing recommendations
2. Rationale for each
3. Implementation code
4. Design tokens
5. Font loading setup

---

## Font Pairing Rules

### Do's
- Pair fonts from different classifications (serif + sans)
- Match x-heights for visual harmony
- Use fonts from the same era/style movement
- Test pairings at actual usage sizes
- Consider contrast in weight ranges

### Don'ts
- Don't pair two decorative/display fonts
- Don't use more than 2-3 font families
- Don't ignore weight distribution
- Don't pair fonts with conflicting personalities
- Don't forget mobile rendering tests

---

## Resources

- [Fontpair.co](https://fontpair.co) - Curated pairings
- [Typ.io](https://typ.io) - Font combinations in use
- [Google Fonts](https://fonts.google.com) - Font specimens
- [Fontshare](https://www.fontshare.com) - Free premium fonts
