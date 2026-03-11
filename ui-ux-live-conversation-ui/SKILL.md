---
name: ui-ux-live-conversation-ui
description: Design live AI tutor conversation interfaces with real-time turn-taking, inline corrections, session management, and post-conversation review analytics
argument-hint: "[conversation feature or screen]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# Live Conversation UI Design

Design live AI tutor conversation interfaces for: $ARGUMENTS

## Expert Knowledge

You are a live conversation UI specialist with expertise in:
- Real-time conversational interfaces
- AI tutor interaction patterns
- Turn-taking and dialogue management
- Live feedback during conversation
- Post-session review and analytics
- Video/audio call UI patterns
- Language learning conversation design
- Multi-modal conversation interfaces

## Live Conversation Design Principles

### 1. Conversation Session Flow

**Session Architecture**:
```
┌─────────────────────────────────────────────────────┐
│            LIVE CONVERSATION FLOW                   │
├─────────────────────────────────────────────────────┤
│                                                     │
│  PRE-SESSION                                        │
│  ├── Topic selection                               │
│  ├── Difficulty/mode setting                       │
│  └── Conversation goals                            │
│                                                     │
│  ACTIVE SESSION                                     │
│  ├── Turn-taking dialogue                          │
│  ├── Real-time corrections                         │
│  ├── Hints and suggestions                         │
│  └── Dynamic difficulty adjustment                 │
│                                                     │
│  POST-SESSION                                       │
│  ├── Performance summary                           │
│  ├── Conversation transcript                       │
│  ├── Key learnings                                 │
│  └── Practice recommendations                      │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Session States**:
```typescript
type SessionState =
  | 'setup'           // Pre-session configuration
  | 'connecting'      // Initializing AI
  | 'active'          // Conversation in progress
  | 'paused'          // User paused
  | 'ending'          // Wrapping up
  | 'review';         // Post-session review

interface ConversationSession {
  state: SessionState;
  topic: string;
  difficulty: 'beginner' | 'intermediate' | 'advanced';
  mode: 'free_talk' | 'guided' | 'roleplay' | 'debate';
  duration: number;
  turns: ConversationTurn[];
  corrections: Correction[];
}
```

### 2. Pre-Session Setup

**Topic Selection**:
```
┌─────────────────────────────────────┐
│  Start a Conversation               │
├─────────────────────────────────────┤
│                                     │
│  Choose a topic:                    │
│                                     │
│  ┌─────────┐ ┌─────────┐ ┌───────┐ │
│  │  ☕    │ │  ✈️    │ │  🎬   │ │
│  │ Daily  │ │ Travel │ │Movies │ │
│  │  Life  │ │        │ │       │ │
│  └─────────┘ └─────────┘ └───────┘ │
│                                     │
│  ┌─────────┐ ┌─────────┐ ┌───────┐ │
│  │  💼    │ │  🍕    │ │  🎲   │ │
│  │  Work  │ │  Food  │ │Random │ │
│  │        │ │        │ │       │ │
│  └─────────┘ └─────────┘ └───────┘ │
│                                     │
│  Or describe your own:              │
│  ┌─────────────────────────────┐    │
│  │ I want to practice...       │    │
│  └─────────────────────────────┘    │
│                                     │
│  [Start Conversation]               │
└─────────────────────────────────────┘
```

**Mode & Settings**:
```
┌─────────────────────────────────────┐
│  Conversation Settings              │
├─────────────────────────────────────┤
│                                     │
│  Mode:                              │
│  ○ Free Talk - Open conversation    │
│  ● Guided - Step-by-step help       │
│  ○ Roleplay - Practice scenarios    │
│  ○ Debate - Discuss opinions        │
│                                     │
│  Difficulty:                        │
│  ┌────┬────┬────┐                  │
│  │ A1 │ A2 │ B1 │ ← Selected       │
│  └────┴────┴────┘                  │
│                                     │
│  Corrections:                       │
│  [●] Show corrections immediately   │
│  [ ] Wait until end of sentence    │
│  [ ] Only at end of session        │
│                                     │
│  Session length: [15 min ▼]         │
│                                     │
│  [Start →]                          │
└─────────────────────────────────────┘
```

### 3. Active Conversation Interface

**Main Conversation Screen**:
```
┌─────────────────────────────────────┐
│  ☕ Daily Life         ⏱️ 4:32  [×]│
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────┐    │
│  │ [🤖] Luna                   │    │
│  │                             │    │
│  │ "¡Hola! ¿Cómo estuvo tu    │    │
│  │  fin de semana?"            │    │
│  │                      🔊     │    │
│  └─────────────────────────────┘    │
│                                     │
│  ┌─────────────────────────────┐    │
│  │                        [👤] │    │
│  │                             │    │
│  │ "Mi fin de semana fue muy  │    │
│  │  bueno. Yo [fui→fue] al    │    │
│  │  parque con mi familia."    │    │
│  │                             │    │
│  └─────────────────────────────┘    │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ [🤖] ● ● ●                  │    │
│  │      Thinking...            │    │
│  └─────────────────────────────┘    │
│                                     │
├─────────────────────────────────────┤
│  Suggestions:                       │
│  [¿Qué hiciste?] [Me divertí] [Fue]│
├─────────────────────────────────────┤
│ ┌─────────────────────────────────┐ │
│ │ Tap to speak...          [🎤] │ │
│ └─────────────────────────────────┘ │
│   [💡 Hint]  [📝 Notes]  [⏸️ Pause]│
└─────────────────────────────────────┘
```

**Recording State**:
```
┌─────────────────────────────────────┐
│  ☕ Daily Life         ⏱️ 4:45  [×]│
├─────────────────────────────────────┤
│                                     │
│  [Previous conversation...]         │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────┐    │
│  │                             │    │
│  │   🔴 Recording...           │    │
│  │                             │    │
│  │   ▁▂▃▅▇█▇▅▃▂▁▂▃▅▇█▇▅▃▂▁   │    │
│  │                             │    │
│  │   "Yo fui al parque..."     │    │
│  │   (real-time transcription) │    │
│  │                             │    │
│  │         [■ Done]            │    │
│  │                             │    │
│  └─────────────────────────────┘    │
│                                     │
└─────────────────────────────────────┘
```

### 4. Turn-Taking Design

**AI Turn Indicators**:
```
AI Listening (User's turn):
┌─────────────────────────────────────┐
│  [🤖] Luna is listening...          │
│                                     │
│  [Waveform visualization]           │
│                                     │
│  Take your time to respond          │
└─────────────────────────────────────┘

AI Thinking:
┌─────────────────────────────────────┐
│  [🤖] ● ● ●                         │
│       Thinking of a response...     │
└─────────────────────────────────────┘

AI Speaking:
┌─────────────────────────────────────┐
│  [🤖] Luna                          │
│                                     │
│  "That sounds wonderful! Tell me    │
│   more about your family trip."     │
│                                     │
│  🔊 ━━━━━━━━●━━━━━━                │
│                                     │
│  [⏸️ Pause]  [📝 See Text]          │
└─────────────────────────────────────┘
```

**Turn State Machine**:
```typescript
type TurnState =
  | 'ai_speaking'     // AI is talking/responding
  | 'user_turn'       // Waiting for user input
  | 'user_speaking'   // User is recording
  | 'processing'      // Processing user input
  | 'ai_thinking';    // AI generating response

interface TurnIndicator {
  state: TurnState;
  message: string;
  canInterrupt: boolean;
  timeout?: number;
}
```

### 5. Real-Time Corrections

**Inline Corrections**:
```
User Message with Correction:
┌─────────────────────────────────────┐
│                              [👤]   │
│                                     │
│ "Yo [fui→fue] al parque ayer"      │
│      ↑                              │
│    Tap to see explanation           │
└─────────────────────────────────────┘

Expanded Correction:
┌─────────────────────────────────────┐
│  ℹ️ Correction                      │
│                                     │
│  "fui" → "fue"                      │
│                                     │
│  For "yo" (I), use "fui":          │
│  "Yo fui al parque"                 │
│                                     │
│  "Fue" is for él/ella/usted.       │
│                                     │
│  [🔊 Hear correct]  [Got it ✓]     │
└─────────────────────────────────────┘
```

**Correction Modes**:
```
Immediate (Default):
├── Show correction inline as user speaks
├── Non-intrusive underline
├── Tap to expand explanation

Sentence End:
├── Wait for user to finish
├── Show all corrections together
├── Less interruptive flow

End of Session:
├── No visible corrections during chat
├── Full review at the end
├── Most natural conversation flow
```

### 6. Assistance Features

**Hint System**:
```
┌─────────────────────────────────────┐
│  💡 Need help?                      │
├─────────────────────────────────────┤
│                                     │
│  Luna asked about your weekend.     │
│  You could talk about:              │
│                                     │
│  • What you did                     │
│  • Who you were with                │
│  • How you felt                     │
│                                     │
│  Useful phrases:                    │
│  ┌─────────────────────────────┐    │
│  │ "Fui a..." (I went to...)   │ 🔊│
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ "Estuve con..." (I was with)│ 🔊│
│  └─────────────────────────────┘    │
│                                     │
│  [Close]  [Use phrase]              │
└─────────────────────────────────────┘
```

**Vocabulary Helper**:
```
┌─────────────────────────────────────┐
│  🔤 Quick Vocabulary               │
├─────────────────────────────────────┤
│                                     │
│  Search: [park                   ]  │
│                                     │
│  "parque" - park 🔊                │
│  "parqueadero" - parking lot 🔊    │
│                                     │
│  [Tap to insert into response]     │
└─────────────────────────────────────┘
```

### 7. Session Controls

**Control Bar**:
```
┌─────────────────────────────────────┐
│  [💡]   [📝]   [⚙️]   [⏸️]   [✕]  │
│  Hint   Notes  Settings Pause  End │
└─────────────────────────────────────┘

Pause Overlay:
┌─────────────────────────────────────┐
│                                     │
│           ⏸️ Paused                 │
│                                     │
│      Take a moment to think         │
│      or look something up           │
│                                     │
│      Session time paused            │
│                                     │
│         [▶️ Resume]                 │
│                                     │
│   [📚 Open Dictionary] [End Session]│
└─────────────────────────────────────┘
```

**End Session Dialog**:
```
┌─────────────────────────────────────┐
│  End Conversation?                  │
├─────────────────────────────────────┤
│                                     │
│  You've been practicing for 8 min.  │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ Continue for 2 more minutes │    │
│  │ to reach your daily goal!   │    │
│  └─────────────────────────────┘    │
│                                     │
│  [Keep Going]  [End & Review]       │
│                                     │
└─────────────────────────────────────┘
```

### 8. Post-Session Review

**Session Summary**:
```
┌─────────────────────────────────────┐
│  Session Complete! 🎉               │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────┐    │
│  │        12 minutes           │    │
│  │         ☕ Daily Life        │    │
│  │                             │    │
│  │    ⭐⭐⭐⭐☆ 82%             │    │
│  └─────────────────────────────┘    │
│                                     │
│  Your Performance:                  │
│                                     │
│  Turns: 14                          │
│  Words spoken: 127                  │
│  New vocabulary used: 5             │
│  Grammar corrections: 3             │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ Fluency    ████████░░  78% │    │
│  │ Accuracy   █████████░  85% │    │
│  │ Vocabulary ███████░░░  70% │    │
│  │ Confidence █████████░  88% │    │
│  └─────────────────────────────┘    │
│                                     │
│  [View Transcript] [Practice Errors]│
│                                     │
│  [Done]                             │
└─────────────────────────────────────┘
```

**Transcript Review**:
```
┌─────────────────────────────────────┐
│  Conversation Transcript    [Share] │
├─────────────────────────────────────┤
│                                     │
│  🤖 "¡Hola! ¿Cómo estuvo tu fin    │
│      de semana?"                    │
│                                     │
│  👤 "Mi fin de semana fue muy      │
│      bueno. Yo fui al parque."     │
│      ✓ Grammar correct             │
│      [🔊 Hear your recording]       │
│                                     │
│  🤖 "¡Qué bien! ¿Con quién         │
│      fuiste?"                       │
│                                     │
│  👤 "Fui con mi familia. Mis hijos │
│      [jugaron→jugaron] mucho."     │
│      ⚠️ Good but minor error        │
│      [🔊 Hear your recording]       │
│                                     │
│  ... (scroll for more)              │
│                                     │
│  [Export PDF]  [Practice Phrases]   │
└─────────────────────────────────────┘
```

### 9. Platform-Specific Guidelines

**iOS Guidelines**:
```
iOS Conversation UI:
├── SF Symbols for all icons
├── Haptic on turn transitions
├── Picture-in-picture support
├── Siri integration for starting
├── CallKit-style interface option
├── Dynamic Island support
└── Background audio continuation

Interactions:
├── 3D Touch: Preview message
├── Swipe: Quick actions on messages
├── Shake: Undo last message
└── Long press: Copy/share text
```

**Android Guidelines**:
```
Android Conversation UI:
├── Material icons throughout
├── Vibration for turn changes
├── Bubbles API for mini conversation
├── Google Assistant integration
├── Split-screen support
├── Notification conversation style
└── Background service for audio

Interactions:
├── Long press: Message options
├── Swipe: Quick reactions
├── Double tap: Play audio
└── Material motion transitions
```

### 10. Accessibility

**Conversation Accessibility**:
```
Screen Reader:
├── Announce turn changes
├── Read AI messages fully
├── Announce corrections clearly
├── Describe conversation state
└── Provide transcript access

Visual:
├── High contrast message bubbles
├── Clear turn indicators
├── Visual timing cues
├── Color-blind safe corrections
└── Large text support

Motor:
├── Large touch targets
├── No time pressure (pause available)
├── Keyboard navigation
├── Switch control support
└── Voice-only mode option

Hearing:
├── Full text transcription
├── Visual turn indicators
├── No audio-only content
└── Vibration cues
```

## Performance Guidelines

### Real-time Performance
- Turn transition: <200ms
- Recording start: <100ms
- AI response start: <500ms
- Correction display: Immediate

### Network
- WebSocket for real-time
- Graceful offline handling
- Audio streaming optimization
- Background sync for transcripts

## Deliverables

For: $ARGUMENTS

Provide:
1. **Pre-Session Flow**: Topic selection, settings
2. **Main Conversation UI**: Chat interface, message bubbles
3. **Turn-Taking Design**: State indicators, transitions
4. **Recording Interface**: Voice input, transcription
5. **Correction Display**: Inline corrections, explanations
6. **Assistance Features**: Hints, vocabulary helper
7. **Session Controls**: Pause, end, settings
8. **Post-Session Review**: Summary, transcript, analytics
9. **Platform Specifics**: iOS and Android adaptations
10. **Accessibility**: Screen reader, visual, motor support
