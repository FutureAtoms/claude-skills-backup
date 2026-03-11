---
name: ui-ux-language-learning-patterns
description: Design language learning interfaces including flashcards, SRS, gamification, progress tracking, and exercise types for vocabulary, grammar, and conversation
argument-hint: "[learning feature or exercise type]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# Language Learning UI Patterns

Design language learning interfaces for: $ARGUMENTS

## Expert Knowledge

You are a language learning UX specialist with expertise in:
- Spaced repetition system (SRS) design
- Flashcard and vocabulary UI patterns
- Exercise and quiz design
- Gamification and motivation systems
- Progress tracking and visualization
- Educational psychology and UX
- CEFR and ACTFL assessment frameworks
- Mobile learning (mLearning) best practices

## Language Learning Design Principles

### 1. Core Learning Mechanics

**Learning Loop**:
```
┌─────────────────────────────────────────────────────┐
│              LANGUAGE LEARNING LOOP                 │
├─────────────────────────────────────────────────────┤
│                                                     │
│  INTRODUCE ──► PRACTICE ──► REVIEW ──► REINFORCE   │
│      │            │           │            │        │
│      ▼            ▼           ▼            ▼        │
│   [New       [Active      [Spaced     [Real-world  │
│   Content]   Exercise]   Repetition]  Application] │
│                                                     │
│  Each step has unique UI requirements              │
└─────────────────────────────────────────────────────┘
```

**Content Types**:
```typescript
type LearningContent =
  | 'vocabulary'        // Words and phrases
  | 'grammar'           // Grammar rules
  | 'pronunciation'     // Sound and speech
  | 'listening'         // Comprehension
  | 'reading'           // Text comprehension
  | 'writing'           // Text production
  | 'conversation';     // Interactive dialogue

interface ContentItem {
  type: LearningContent;
  difficulty: 'beginner' | 'intermediate' | 'advanced';
  targetLanguage: string;
  nativeLanguage: string;
  media?: 'text' | 'audio' | 'image' | 'video';
}
```

### 2. Flashcard Design

**Basic Flashcard**:
```
Front (Question):
┌─────────────────────────────────────┐
│                                     │
│              🇪🇸                    │
│                                     │
│           "Hola"                    │
│                                     │
│         [🔊 Tap to hear]            │
│                                     │
│                                     │
│         [Tap to flip]               │
└─────────────────────────────────────┘

Back (Answer):
┌─────────────────────────────────────┐
│                                     │
│              🇺🇸                    │
│                                     │
│           "Hello"                   │
│                                     │
│     A common greeting used         │
│     throughout the day              │
│                                     │
│  ┌──────┐ ┌──────┐ ┌──────┐       │
│  │ Hard │ │ Good │ │ Easy │       │
│  │  1m  │ │ 10m  │ │  4d  │       │
│  └──────┘ └──────┘ └──────┘       │
└─────────────────────────────────────┘
```

**Enhanced Flashcard**:
```
┌─────────────────────────────────────┐
│  Vocabulary    ★★★☆☆  Level 3      │
├─────────────────────────────────────┤
│                                     │
│              📚                     │
│                                     │
│         "biblioteca"                │
│         /bi.blio.ˈte.ka/           │
│         [🔊]                        │
│                                     │
│  ┌─────────────────────────────┐    │
│  │      [Image: Library]       │    │
│  └─────────────────────────────┘    │
│                                     │
│  Example:                           │
│  "Voy a la biblioteca"             │
│  [🔊 Hear sentence]                 │
│                                     │
├─────────────────────────────────────┤
│  How well did you know this?        │
│                                     │
│  [Again] [Hard] [Good] [Easy]      │
│   <1min   <10m   1 day   4 days    │
└─────────────────────────────────────┘
```

**Swipe-Based Cards**:
```
Gesture Interactions:
├── Swipe Right: Know it (Easy)
├── Swipe Left: Don't know (Hard)
├── Swipe Up: Skip
├── Tap: Flip card
├── Long Press: More options
└── Double Tap: Play audio

Visual Feedback:
├── Right swipe: Green highlight
├── Left swipe: Red highlight
├── Card physics: Spring animation
└── Stack preview: Next 2-3 cards visible
```

### 3. Exercise Types

**Multiple Choice**:
```
┌─────────────────────────────────────┐
│  Translate this word:               │
│                                     │
│           "Perro" 🔊                │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ A)  Cat                     │    │
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ B)  Dog           ← Correct │    │
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ C)  Bird                    │    │
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ D)  Fish                    │    │
│  └─────────────────────────────┘    │
│                                     │
│  Progress: ●●●●○○○○○○  4/10        │
└─────────────────────────────────────┘
```

**Fill in the Blank**:
```
┌─────────────────────────────────────┐
│  Complete the sentence:             │
│                                     │
│  "Yo _______ español"               │
│                                     │
│  (I speak Spanish)                  │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ h a b l o                   │    │
│  └─────────────────────────────┘    │
│                                     │
│  Word Bank:                         │
│  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐  │
│  │hablo│ │ como│ │tengo│ │ veo │  │
│  └─────┘ └─────┘ └─────┘ └─────┘  │
│                                     │
│  [Check Answer]                     │
└─────────────────────────────────────┘
```

**Matching Exercise**:
```
┌─────────────────────────────────────┐
│  Match the pairs:                   │
│                                     │
│  Spanish        English             │
│  ┌───────┐      ┌───────┐          │
│  │ Gato  │─────→│ Cat   │ ✓        │
│  └───────┘      └───────┘          │
│  ┌───────┐      ┌───────┐          │
│  │ Perro │  ?   │ House │          │
│  └───────┘      └───────┘          │
│  ┌───────┐      ┌───────┐          │
│  │ Casa  │      │ Dog   │          │
│  └───────┘      └───────┘          │
│                                     │
│  Drag to match or tap both         │
│                                     │
│  Matched: 1/3                       │
└─────────────────────────────────────┘
```

**Sentence Building**:
```
┌─────────────────────────────────────┐
│  Build the sentence:                │
│                                     │
│  "I like to eat apples"             │
│                                     │
│  Your answer:                       │
│  ┌─────────────────────────────┐    │
│  │ Me │gusta│comer│manzanas│   │    │
│  └─────────────────────────────┘    │
│                                     │
│  Available words:                   │
│  ┌──────┐ ┌─────┐ ┌───────┐        │
│  │  el  │ │ una │ │ como  │        │
│  └──────┘ └─────┘ └───────┘        │
│                                     │
│  Tap words to add, tap again to    │
│  remove                             │
│                                     │
│  [Check]              [Clear]       │
└─────────────────────────────────────┘
```

**Listening Exercise**:
```
┌─────────────────────────────────────┐
│  What did you hear?                 │
│                                     │
│         ┌───────────────┐           │
│         │    🔊         │           │
│         │  ▶ Play       │           │
│         │               │           │
│         │  0:00 / 0:03  │           │
│         └───────────────┘           │
│                                     │
│  Type what you heard:               │
│  ┌─────────────────────────────┐    │
│  │ Buenos días                 │    │
│  └─────────────────────────────┘    │
│                                     │
│  [🎤 Speak Instead]  [Check]       │
└─────────────────────────────────────┘
```

### 4. Spaced Repetition UI

**SRS Intervals**:
```
Learning Stages:
┌─────────────────────────────────────┐
│  NEW → LEARNING → REVIEW → MATURE  │
│   │        │          │        │    │
│   ▼        ▼          ▼        ▼    │
│  First   1-10min    1-21     30+   │
│  seen    intervals   days    days   │
└─────────────────────────────────────┘

Visual Representation:
├── New: Blue badge
├── Learning: Yellow badge
├── Review: Green badge
├── Mature: Gold badge
├── Overdue: Red badge
```

**Daily Review Screen**:
```
┌─────────────────────────────────────┐
│  Today's Review                     │
│                                     │
│  ┌─────────────────────────────┐    │
│  │  📚 45 cards to review      │    │
│  │                             │    │
│  │  🔵 New: 10                 │    │
│  │  🟡 Learning: 15            │    │
│  │  🟢 Review: 20              │    │
│  │                             │    │
│  │  Est. time: 12 minutes      │    │
│  └─────────────────────────────┘    │
│                                     │
│  [Start Review]                     │
│                                     │
│  Or pick a category:               │
│  ┌──────────┐ ┌──────────┐         │
│  │Vocabulary│ │ Grammar  │         │
│  │   32     │ │    13    │         │
│  └──────────┘ └──────────┘         │
└─────────────────────────────────────┘
```

### 5. Gamification Elements

**XP and Levels**:
```
┌─────────────────────────────────────┐
│  Level 12 - Intermediate            │
│  ━━━━━━━━━━━━━━━━━●━━ 2,450/3,000 XP│
│                                     │
│  +25 XP ✓ Lesson completed          │
│  +10 XP ✓ Perfect score bonus       │
│  +15 XP ✓ Streak bonus              │
│                                     │
│  550 XP to Level 13                 │
│  Unlock: Advanced Grammar           │
└─────────────────────────────────────┘
```

**Streaks**:
```
┌─────────────────────────────────────┐
│              🔥 14                  │
│           Day Streak!               │
│                                     │
│  This Week:                         │
│  M   T   W   T   F   S   S         │
│  🔥  🔥  🔥  🔥  🔥  🔥  ○          │
│                                     │
│  Practice today to keep your        │
│  streak alive!                      │
│                                     │
│  [Start Today's Lesson]             │
│                                     │
│  🛡️ Streak Freeze: 2 available     │
└─────────────────────────────────────┘
```

**Achievements**:
```
┌─────────────────────────────────────┐
│  Achievements                       │
│                                     │
│  ┌─────────┐ ┌─────────┐ ┌───────┐ │
│  │   🏆    │ │   📚    │ │  🗣️  │ │
│  │ 7 Day  │ │ 100     │ │ First │ │
│  │ Streak │ │ Words   │ │ Convo │ │
│  │   ✓    │ │  85%    │ │   ✓   │ │
│  └─────────┘ └─────────┘ └───────┘ │
│                                     │
│  ┌─────────┐ ┌─────────┐ ┌───────┐ │
│  │   🎯    │ │   🌟    │ │  🔒  │ │
│  │ Perfect │ │ Level   │ │ ???  │ │
│  │ Lesson │ │   10    │ │       │ │
│  │  20%   │ │   ✓     │ │Locked │ │
│  └─────────┘ └─────────┘ └───────┘ │
└─────────────────────────────────────┘
```

**Leaderboards**:
```
┌─────────────────────────────────────┐
│  Weekly Leaderboard                 │
│                                     │
│  🥇 Maria G.        4,520 XP       │
│  🥈 John D.         3,890 XP       │
│  🥉 Sarah L.        3,650 XP       │
│  ─────────────────────────────      │
│  42. You           1,240 XP  ↑3    │
│  ─────────────────────────────      │
│  43. Mike P.       1,180 XP        │
│  44. Ana R.        1,150 XP        │
│                                     │
│  [Invite Friends]  [View Full]     │
└─────────────────────────────────────┘
```

### 6. Progress Tracking

**Skill Tree**:
```
┌─────────────────────────────────────┐
│  Spanish Skill Tree                 │
│                                     │
│        [Basics 1] ✓                │
│            │                        │
│      ┌─────┴─────┐                 │
│  [Phrases] ✓  [Food] ✓             │
│      │           │                  │
│      └─────┬─────┘                 │
│            │                        │
│       [Travel] ●                   │
│            │                        │
│      ┌─────┴─────┐                 │
│  [Family] ○  [Work] 🔒             │
│                                     │
│  ✓ Complete  ● In Progress         │
│  ○ Available  🔒 Locked            │
└─────────────────────────────────────┘
```

**Progress Dashboard**:
```
┌─────────────────────────────────────┐
│  Your Progress                      │
│                                     │
│  ┌─────────────────────────────┐    │
│  │  Words Learned               │    │
│  │  ━━━━━━━━━━━━━━━━░░░ 847    │    │
│  │  Goal: 1,000                 │    │
│  └─────────────────────────────┘    │
│                                     │
│  ┌─────────────────────────────┐    │
│  │  This Week          +127    │    │
│  │  ▁▂▃▅▇█▇▅▃               │    │
│  │  M T W T F S S              │    │
│  └─────────────────────────────┘    │
│                                     │
│  Skills:                            │
│  Speaking  ████████░░ 80%          │
│  Listening ███████░░░ 70%          │
│  Reading   █████████░ 90%          │
│  Writing   ██████░░░░ 60%          │
└─────────────────────────────────────┘
```

### 7. Lesson Structure

**Lesson Overview**:
```
┌─────────────────────────────────────┐
│  Lesson: At the Restaurant          │
│                                     │
│  ⏱️ ~15 minutes  📝 12 exercises    │
│                                     │
│  What you'll learn:                 │
│  ✓ Order food and drinks           │
│  ✓ Ask for the check               │
│  ✓ Common restaurant phrases       │
│                                     │
│  New vocabulary: 8 words           │
│  New phrases: 5 expressions        │
│                                     │
│  [Start Lesson]                     │
│                                     │
│  Already know this? [Test Out]     │
└─────────────────────────────────────┘
```

**Lesson Progress**:
```
During Lesson:
┌─────────────────────────────────────┐
│  At the Restaurant                  │
│  ●●●●●●●○○○○○  7/12                │
├─────────────────────────────────────┤
│                                     │
│  [Exercise Content]                 │
│                                     │
├─────────────────────────────────────┤
│  [←]  [Continue]  [→]              │
└─────────────────────────────────────┘
```

### 8. Platform-Specific Guidelines

**iOS Guidelines**:
```
iOS Language Learning:
├── Haptic feedback on correct/incorrect
├── SF Symbols for badges and icons
├── Quick actions for daily review
├── Widget for streak and progress
├── Siri Shortcuts integration
├── Focus mode awareness
└── Notification scheduling

Gestures:
├── Swipe cards like iOS native
├── Force Touch for audio preview
├── Shake to undo last answer
└── Long press for word details
```

**Android Guidelines**:
```
Android Language Learning:
├── Material You dynamic theming
├── Vibration patterns for feedback
├── App shortcuts for quick access
├── Home screen widget
├── Google Assistant integration
├── Do Not Disturb awareness
└── Notification channels

Gestures:
├── Material motion for transitions
├── Drag and drop for matching
├── Edge swipe for navigation
└── Long press for context menu
```

### 9. Accessibility

**Learning Accessibility**:
```
Visual:
├── High contrast mode for flashcards
├── Dyslexia-friendly font option
├── Color-blind friendly indicators
├── Large text support
└── Screen reader optimization

Motor:
├── No time limits (optional)
├── Large touch targets
├── Swipe alternatives (tap buttons)
├── Voice input for answers
└── Switch control support

Cognitive:
├── Clear, simple instructions
├── Progress save points
├── Adjustable difficulty
├── Break reminders
└── Review session length options
```

## Performance Guidelines

### Rendering
- Pre-render flashcard stack
- Lazy load images
- Cache audio files
- Smooth 60fps swipe animations

### Data
- Sync progress in background
- Offline-first architecture
- Efficient SRS algorithm
- Batch API requests

## Deliverables

For: $ARGUMENTS

Provide:
1. **Flashcard Design**: Card layouts, flip animations, gesture handling
2. **Exercise Types**: Multiple choice, fill-in, matching, building
3. **SRS Interface**: Review scheduling, interval display
4. **Gamification System**: XP, streaks, achievements, leaderboards
5. **Progress Tracking**: Skill tree, dashboard, statistics
6. **Lesson Structure**: Overview, progress, completion
7. **Platform Specifics**: iOS and Android adaptations
8. **Accessibility**: Visual, motor, cognitive accommodations
9. **Animation Specs**: Card flips, transitions, celebrations
10. **Implementation Notes**: State management, data sync
