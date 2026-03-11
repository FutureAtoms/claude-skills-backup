---
name: ui-ux-ai-feedback-visualization
description: Design AI-powered feedback displays including pronunciation scoring, grammar corrections, progress visualization, and gamification UI patterns
argument-hint: "[feature or screen to design]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# AI Feedback Visualization

Design AI-powered feedback displays for: $ARGUMENTS

## Expert Knowledge

You are an AI feedback visualization specialist with expertise in:
- Learning feedback and assessment display
- Pronunciation scoring visualization
- Grammar correction interfaces
- Progress and achievement displays
- Gamification UI patterns
- Real-time feedback animation
- Educational UX psychology
- Language learning assessment standards (CEFR, ACTFL)

## AI Feedback Design Principles

### 1. Feedback Types & Hierarchy

**Feedback Categories**:
```
┌─────────────────────────────────────────────────────┐
│              AI FEEDBACK HIERARCHY                  │
├─────────────────────────────────────────────────────┤
│                                                     │
│  IMMEDIATE (Real-time)                              │
│  ├── Pronunciation accuracy                         │
│  ├── Grammar correctness                            │
│  └── Vocabulary usage                               │
│                                                     │
│  SUMMARY (Post-exercise)                            │
│  ├── Overall score                                  │
│  ├── Strengths identified                           │
│  └── Areas for improvement                          │
│                                                     │
│  PROGRESSIVE (Over time)                            │
│  ├── Skill progression                              │
│  ├── Learning streaks                               │
│  └── Mastery levels                                 │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Feedback Timing**:
```typescript
interface FeedbackTiming {
  immediate: boolean;     // Show during/after action
  delayed: number;        // Delay in ms (500-2000)
  persistent: boolean;    // Stays visible
  dismissible: boolean;   // User can dismiss
}

// Recommended timings
const timings = {
  pronunciation: { immediate: true, delayed: 0 },
  grammar: { immediate: true, delayed: 500 },
  exercise: { immediate: false, delayed: 1000 },
  summary: { immediate: false, delayed: 0 }
};
```

### 2. Pronunciation Feedback

**Score Display**:
```
High Score (85-100%):
┌─────────────────────────────────────┐
│                                     │
│            🎯 92%                   │
│         Excellent!                  │
│                                     │
│     ┌───────────────────┐           │
│     │ "Hola, ¿cómo estás?"│         │
│     │  ●●●● ●●●● ●●●● ●●○│         │
│     │  Ho-la  có-mo es-tás         │
│     └───────────────────┘           │
│                                     │
│  Your 'r' sound is improving! 🌟    │
│                                     │
│  [Hear Native] [Try Again] [Next]   │
└─────────────────────────────────────┘

Score Breakdown:
├── Accuracy: 95%
├── Fluency: 90%
├── Intonation: 88%
└── Rhythm: 92%
```

**Phoneme-Level Feedback**:
```
Word Breakdown:
┌─────────────────────────────────────┐
│  "Gracias"                          │
│                                     │
│   G  r  a  c  i  a  s              │
│   ●  ○  ●  ●  ●  ●  ●              │
│   ↑                                 │
│   Tap 'r' to practice               │
│                                     │
│   Your pronunciation:               │
│   [▶ Play your audio]               │
│                                     │
│   Native pronunciation:             │
│   [▶ Play native audio]             │
└─────────────────────────────────────┘

Legend:
● = Correct (green)
◐ = Partially correct (yellow)
○ = Needs work (red outline)
```

**Waveform Comparison**:
```
Side-by-Side Comparison:
┌─────────────────────────────────────┐
│  Native:                            │
│  ▁▂▃▅▇█▇▅▃▂▁▂▃▅▇█▇▅▃▂▁            │
│        0:00 ──●─────── 0:02         │
│                                     │
│  Your recording:                    │
│  ▁▂▃▆▇█▇▅▃▂▁▂▃▄▆█▇▅▃▂▁            │
│        0:00 ──●─────── 0:02         │
│                                     │
│  Difference highlighted:            │
│  ────────────●●●●●────────         │
│             ↑                       │
│         Stress timing               │
└─────────────────────────────────────┘
```

### 3. Grammar Correction Display

**Inline Corrections**:
```
Original with Corrections:
┌─────────────────────────────────────┐
│  "Yo [tiene→tengo] un gato que      │
│   [es→está] muy feliz hoy."         │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ tiene → tengo               │    │
│  │                             │    │
│  │ "Tener" conjugates as      │    │
│  │ "tengo" for "yo" (I)       │    │
│  │                             │    │
│  │ [Learn More] [Got It]       │    │
│  └─────────────────────────────┘    │
└─────────────────────────────────────┘

Visual Encoding:
├── Red underline: Error
├── Green: Correction
├── Yellow: Suggestion (style)
├── Blue: Alternative option
└── Tap: Expand explanation
```

**Correction Cards**:
```
Grammar Correction Card:
┌─────────────────────────────────────┐
│  ❌ → ✓                            │
│                                     │
│  "Yo tiene"  →  "Yo tengo"         │
│                                     │
│  📚 Verb Conjugation                │
│                                     │
│  The verb "tener" must agree with   │
│  the subject. For "yo," use "tengo" │
│                                     │
│  Examples:                          │
│  • Yo tengo hambre                  │
│  • Tú tienes razón                  │
│  • Él tiene tiempo                  │
│                                     │
│  [Practice This]  [Continue]        │
└─────────────────────────────────────┘
```

### 4. Score Displays

**Circular Score**:
```
        ╭──────────╮
       ╱            ╲
      │    ┌───┐    │
      │    │ 87│    │      Ring colors:
      │    │ % │    │      ● Green: 80-100%
      │    └───┘    │      ● Yellow: 60-79%
       ╲   Great!  ╱       ● Red: 0-59%
        ╰──────────╯

Implementation:
- Animated fill on reveal
- Gradient for score level
- Center text: Score + label
- Duration: 800ms ease-out
```

**Score Breakdown Bar**:
```
┌─────────────────────────────────────┐
│  Your Performance                   │
│                                     │
│  Accuracy   ████████████░░░░ 85%   │
│  Fluency    ██████████░░░░░░ 72%   │
│  Grammar    ████████████████ 98%   │
│  Vocabulary ██████████████░░ 88%   │
│                                     │
│  ───────────────────────────        │
│  Overall    ████████████████ 86%   │
└─────────────────────────────────────┘

Animation:
- Stagger bars: 100ms delay each
- Fill animation: 500ms ease-out
- Show percentage after fill
```

**Star Rating**:
```
Performance Rating:
┌─────────────────────────────────────┐
│                                     │
│         ★ ★ ★ ★ ☆                  │
│           4 / 5                     │
│                                     │
│    "Great job! One more star       │
│     requires 90% accuracy"          │
│                                     │
└─────────────────────────────────────┘

Thresholds:
★☆☆☆☆ = 0-39%
★★☆☆☆ = 40-59%
★★★☆☆ = 60-79%
★★★★☆ = 80-89%
★★★★★ = 90-100%
```

### 5. Progress Visualization

**XP and Leveling**:
```
┌─────────────────────────────────────┐
│  Level 12 🔥                        │
│  ━━━━━━━━━━━━━━━━●━━━━ 720/1000 XP │
│                                     │
│  +50 XP earned!                     │
│                                     │
│  ┌───────────────────────────┐      │
│  │ 🎯 Accuracy Bonus    +10  │      │
│  │ 🔥 Streak Bonus      +15  │      │
│  │ ⭐ First Try Bonus   +25  │      │
│  └───────────────────────────┘      │
└─────────────────────────────────────┘
```

**Streak Counter**:
```
┌─────────────────────────────────────┐
│                                     │
│            🔥 7                     │
│         Day Streak!                 │
│                                     │
│  M  T  W  T  F  S  S               │
│  ●  ●  ●  ●  ●  ●  ●               │
│                                     │
│  "Keep going! 3 more days to       │
│   unlock the Weekly Warrior badge" │
└─────────────────────────────────────┘
```

**Skill Mastery**:
```
Skill Progress:
┌─────────────────────────────────────┐
│  Basic Greetings                    │
│  ████████████████████ Mastered! 🏆 │
│                                     │
│  Numbers 1-100                      │
│  ████████████████░░░░ Level 4/5    │
│                                     │
│  Past Tense Verbs                   │
│  ████████░░░░░░░░░░░░ Level 2/5    │
│                                     │
│  Subjunctive Mood                   │
│  ░░░░░░░░░░░░░░░░░░░░ Locked 🔒    │
└─────────────────────────────────────┘
```

### 6. Achievement & Reward Feedback

**Achievement Unlock**:
```
┌─────────────────────────────────────┐
│           ✨                        │
│      Achievement Unlocked!          │
│           ✨                        │
│                                     │
│         ┌─────────┐                 │
│         │   🎤    │                 │
│         │         │                 │
│         │ Bronze  │                 │
│         └─────────┘                 │
│                                     │
│      "Voice Champion"               │
│                                     │
│   Complete 10 voice exercises       │
│                                     │
│   +100 XP  🎁 Reward Available      │
│                                     │
│        [Claim]  [Later]             │
└─────────────────────────────────────┘

Animation:
- Scale up from 0.5
- Particle effects around badge
- Haptic feedback
- Celebration sound (optional)
```

**Daily Goal Completion**:
```
┌─────────────────────────────────────┐
│              🎉                     │
│       Daily Goal Complete!          │
│                                     │
│     ┌─────────────────────────┐     │
│     │                         │     │
│     │     15 / 15 minutes     │     │
│     │     ━━━━━━━━━━━━━━━     │     │
│     │                         │     │
│     └─────────────────────────┘     │
│                                     │
│  You've practiced 7 days in a row! │
│                                     │
│        [Share]  [Continue]          │
└─────────────────────────────────────┘
```

### 7. Error Feedback

**Constructive Error Display**:
```
Error with Encouragement:
┌─────────────────────────────────────┐
│  Not quite, but you're close! 💪    │
│                                     │
│  Your answer: "Yo soy cansado"      │
│  Correct:     "Yo estoy cansado"    │
│                                     │
│  💡 Tip: Use "estar" for temporary  │
│     states like being tired.        │
│                                     │
│  [See Rule]  [Try Again]  [Skip]    │
└─────────────────────────────────────┘

Tone Guidelines:
├── Never say "Wrong" or "Incorrect"
├── Use "Not quite" or "Almost"
├── Always provide explanation
├── Offer path to improvement
└── Maintain encouraging tone
```

**Mistake Pattern Recognition**:
```
┌─────────────────────────────────────┐
│  📊 We've noticed a pattern         │
│                                     │
│  You often mix up "ser" and "estar" │
│  This is very common! Here's why:   │
│                                     │
│  SER (permanent): "Soy alto"        │
│  ESTAR (temporary): "Estoy feliz"   │
│                                     │
│  [Start Focused Practice]           │
└─────────────────────────────────────┘
```

### 8. CEFR Level Indicators

**Level Badge**:
```
┌─────────────────────────────────────┐
│  Current Level                      │
│                                     │
│        ┌──────────┐                 │
│        │    B1    │                 │
│        │          │                 │
│        │Intermediate│               │
│        └──────────┘                 │
│                                     │
│  Progress to B2:                    │
│  ████████░░░░░░░░░░░░ 45%          │
│                                     │
│  Est. time: 3 months                │
└─────────────────────────────────────┘

CEFR Colors:
├── A1: Light green
├── A2: Green
├── B1: Light blue
├── B2: Blue
├── C1: Purple
└── C2: Gold
```

### 9. Platform-Specific Guidelines

**iOS Guidelines**:
```
iOS Feedback Patterns:
├── SF Symbols for achievement icons
├── Haptic feedback on score reveal
├── SF Pro Rounded for playful numbers
├── Spring animations for celebrations
├── Support Dynamic Type
└── Liquid Glass card backgrounds

Haptics:
├── Score reveal: .impact(style: .medium)
├── Achievement: .notification(type: .success)
├── Error: .notification(type: .warning)
└── Streak: .impact(style: .light) sequence
```

**Android Guidelines**:
```
Android Feedback Patterns:
├── Material icons and shapes
├── Confetti animation library
├── Material motion for transitions
├── Dynamic theming for achievements
├── Lottie for celebrations
└── Edge-to-edge feedback cards

Animations:
├── ObjectAnimator for score fill
├── MotionLayout for complex transitions
├── SharedElement for level ups
└── Spring physics for bouncy elements
```

### 10. Accessibility

**Feedback Accessibility**:
```
Screen Reader:
├── Announce scores clearly ("Score: 87 percent, Great job!")
├── Describe achievements in full
├── Read error explanations
├── Provide correction context
└── Progress updates at intervals

Visual:
├── Don't rely only on color for status
├── Use icons + color + text
├── High contrast score displays
├── Support increased text sizes
└── Clear visual hierarchy

Motion:
├── Reduce celebration animations
├── Option to disable confetti
├── Instant score reveal option
└── Static alternatives available
```

## Performance Guidelines

### Animation Performance
- Score animations: 60fps, GPU accelerated
- Particle effects: Limit to 50 particles
- Use native driver for React Native
- Lazy load celebration assets

### Rendering
- Pre-render score components
- Cache achievement assets
- Debounce rapid feedback updates
- Optimize re-renders with React.memo

## Deliverables

For: $ARGUMENTS

Provide:
1. **Score Display Design**: Circular, bar, star variants
2. **Pronunciation Feedback UI**: Phoneme display, waveforms
3. **Grammar Correction Display**: Inline and card formats
4. **Progress Visualization**: XP, streaks, skill mastery
5. **Achievement System**: Unlock animations, badges
6. **Error Feedback**: Constructive error messaging
7. **Animation Specifications**: Timing, easing, effects
8. **Platform Specifics**: iOS haptics, Android motion
9. **Accessibility Checklist**: Screen reader, visual, motor
10. **Implementation Notes**: Component structure, state
