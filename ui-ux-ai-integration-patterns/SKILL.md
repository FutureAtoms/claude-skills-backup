---
name: ui-ux-ai-integration-patterns
description: Design AI service integration UI patterns including loading states, error handling, graceful degradation, offline capabilities, and rate limiting UX
argument-hint: "[feature or screen to design]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# AI Integration Patterns

Design AI service integration UI patterns for: $ARGUMENTS

## Expert Knowledge

You are an AI integration specialist with expertise in:
- AI/ML service integration patterns
- Loading and processing state design
- Graceful degradation and fallbacks
- Error handling for AI services
- Offline AI capabilities
- Rate limiting and quota management
- Multi-model orchestration
- Real-time AI feedback loops

## AI Integration Design Principles

### 1. AI Service Architecture

**Integration Overview**:
```
┌─────────────────────────────────────────────────────┐
│              AI SERVICE ARCHITECTURE                │
├─────────────────────────────────────────────────────┤
│                                                     │
│  CLIENT (App)                                       │
│  ├── Request Queue                                  │
│  ├── Response Cache                                 │
│  ├── Offline Fallback                              │
│  └── UI State Manager                              │
│           │                                         │
│           ▼                                         │
│  API GATEWAY                                        │
│  ├── Rate Limiting                                  │
│  ├── Authentication                                 │
│  ├── Request Routing                               │
│  └── Response Caching                              │
│           │                                         │
│           ▼                                         │
│  AI SERVICES                                        │
│  ├── Speech Recognition                            │
│  ├── Text Generation (LLM)                         │
│  ├── Pronunciation Analysis                        │
│  ├── Translation                                   │
│  └── Text-to-Speech                                │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Service Types**:
```typescript
type AIServiceType =
  | 'speech_recognition'    // Speech-to-text
  | 'text_generation'       // LLM responses
  | 'pronunciation'         // Pronunciation scoring
  | 'translation'           // Language translation
  | 'grammar_check'         // Grammar analysis
  | 'text_to_speech'        // Speech synthesis
  | 'conversation';         // AI tutor chat

interface AIService {
  type: AIServiceType;
  latency: 'low' | 'medium' | 'high';
  offlineCapable: boolean;
  streamable: boolean;
  rateLimitPerMinute: number;
}
```

### 2. Loading State Patterns

**Progressive Loading States**:
```
┌─────────────────────────────────────────────────────┐
│              LOADING STATE PROGRESSION              │
├─────────────────────────────────────────────────────┤
│                                                     │
│  1. INITIATED (0-100ms)                            │
│     └── Optimistic UI feedback                     │
│                                                     │
│  2. PROCESSING (100ms-2s)                          │
│     └── Context-aware loading indicator            │
│                                                     │
│  3. LONG PROCESSING (2s-10s)                       │
│     └── Progress feedback + cancel option          │
│                                                     │
│  4. TIMEOUT (>10s)                                 │
│     └── Retry option + alternative actions         │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Context-Aware Indicators**:
```
Speech Recognition:
┌─────────────────────────────────────┐
│  🎤 Processing your speech...       │
│  ━━━━━━━━━━░░░░░░░░░░              │
└─────────────────────────────────────┘

Pronunciation Analysis:
┌─────────────────────────────────────┐
│  🎯 Analyzing pronunciation...      │
│  Checking accuracy, fluency...      │
│  ━━━━━━━━━━━━━━░░░░░░              │
└─────────────────────────────────────┘

AI Response:
┌─────────────────────────────────────┐
│  [Avatar]  ● ● ●                    │
│            Thinking of a response...│
└─────────────────────────────────────┘

Translation:
┌─────────────────────────────────────┐
│  🌐 Translating...                  │
│  ━━━━━━━━░░░░░░░░░░░░              │
└─────────────────────────────────────┘
```

**Skeleton Loading**:
```
AI Response Skeleton:
┌─────────────────────────────────────┐
│  [Avatar]  ████████████████████     │
│            ████████████████         │
│            ██████████████████       │
│            (shimmer animation)      │
│                                     │
│  [Actions skeleton]                 │
│  ████  ████  ████                  │
└─────────────────────────────────────┘
```

### 3. Error Handling Patterns

**Error Categorization**:
```typescript
type AIErrorType =
  | 'network'           // No connection
  | 'timeout'           // Request timed out
  | 'rate_limit'        // Too many requests
  | 'quota_exceeded'    // Usage limit hit
  | 'service_error'     // AI service failure
  | 'invalid_input'     // Bad user input
  | 'content_filter'    // Content blocked
  | 'model_overloaded'; // Model busy

interface AIErrorHandler {
  type: AIErrorType;
  userMessage: string;
  recoveryActions: RecoveryAction[];
  fallbackBehavior?: () => void;
}
```

**Error UI Patterns**:
```
Network Error:
┌─────────────────────────────────────┐
│  📶 No Internet Connection          │
│                                     │
│  We can't reach our AI tutors       │
│  right now.                         │
│                                     │
│  You can still:                     │
│  ✓ Review saved lessons             │
│  ✓ Practice flashcards offline      │
│  ✓ Listen to downloaded audio       │
│                                     │
│  [Retry]  [Practice Offline]        │
└─────────────────────────────────────┘

Rate Limit:
┌─────────────────────────────────────┐
│  ⏳ You're learning fast!           │
│                                     │
│  Take a short break and try again   │
│  in 30 seconds.                     │
│                                     │
│  Meanwhile, review your progress:   │
│  [View Stats]  [Practice Vocab]     │
└─────────────────────────────────────┘

AI Service Error:
┌─────────────────────────────────────┐
│  ⚠️ Something went wrong            │
│                                     │
│  Our AI tutor is having trouble.    │
│  This usually fixes itself quickly. │
│                                     │
│  [Try Again]  [Report Issue]        │
└─────────────────────────────────────┘

Quota Exceeded:
┌─────────────────────────────────────┐
│  🎯 Daily Limit Reached             │
│                                     │
│  You've used all your AI sessions   │
│  for today. Come back tomorrow!     │
│                                     │
│  Upgrade for unlimited access:      │
│  [View Plans]                       │
│                                     │
│  Or continue practicing offline:    │
│  [Offline Practice]                 │
└─────────────────────────────────────┘
```

### 4. Graceful Degradation

**Fallback Hierarchy**:
```
AI Service Unavailable:
┌─────────────────────────────────────────────────────┐
│                                                     │
│  Level 1: Retry with exponential backoff            │
│           └── 1s → 2s → 4s → 8s (max 3 retries)    │
│                                                     │
│  Level 2: Try alternative AI service               │
│           └── OpenAI → Anthropic → Google          │
│                                                     │
│  Level 3: Use cached/local response                │
│           └── Previously generated content         │
│                                                     │
│  Level 4: On-device ML model                       │
│           └── Local pronunciation scoring          │
│                                                     │
│  Level 5: Static content fallback                  │
│           └── Pre-written responses/exercises      │
│                                                     │
│  Level 6: Graceful feature disabling               │
│           └── Hide feature, offer alternatives     │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Feature Availability States**:
```typescript
type FeatureAvailability =
  | 'available'          // Working normally
  | 'degraded'           // Limited functionality
  | 'offline'            // Using local fallback
  | 'unavailable';       // Cannot be used

interface FeatureState {
  feature: string;
  availability: FeatureAvailability;
  message?: string;
  fallbackMode?: string;
}

// Example states
const aiTutorState: FeatureState = {
  feature: 'AI Tutor',
  availability: 'degraded',
  message: 'Responses may be slower than usual',
  fallbackMode: 'Using backup service',
};
```

### 5. Offline AI Capabilities

**On-Device Models**:
```
Offline-Capable Features:
┌─────────────────────────────────────────────────────┐
│  Feature               │ Offline │ Quality         │
├────────────────────────┼─────────┼─────────────────┤
│  Speech Recognition    │ Yes*    │ Basic accuracy  │
│  Pronunciation Score   │ Yes*    │ Good accuracy   │
│  Grammar Highlight     │ Yes     │ Rule-based      │
│  Translation           │ Yes*    │ Basic phrases   │
│  AI Conversation       │ No      │ N/A             │
│  Text-to-Speech        │ Yes     │ System voice    │
└─────────────────────────────────────────────────────┘
* Requires downloaded language pack
```

**Offline Mode UI**:
```
Offline Banner:
┌─────────────────────────────────────┐
│ 📴 Offline Mode                     │
│ Some features are limited           │
└─────────────────────────────────────┘

Offline Feature Card:
┌─────────────────────────────────────┐
│  🎤 Practice Pronunciation          │
│                                     │
│  📴 Working offline                 │
│  Basic feedback available           │
│                                     │
│  [Start Practice]                   │
│                                     │
│  ℹ️ Connect for detailed AI feedback │
└─────────────────────────────────────┘
```

### 6. Request Queue Management

**Queue Strategy**:
```typescript
interface RequestQueue {
  maxConcurrent: number;     // Max parallel requests
  maxQueueSize: number;      // Max pending requests
  timeout: number;           // Request timeout
  retryStrategy: RetryConfig;
  priorityLevels: Priority[];
}

type Priority = 'critical' | 'high' | 'normal' | 'low';

const requestQueue: RequestQueue = {
  maxConcurrent: 3,
  maxQueueSize: 10,
  timeout: 30000,
  retryStrategy: {
    maxRetries: 3,
    backoffMs: [1000, 2000, 4000],
  },
  priorityLevels: ['critical', 'high', 'normal', 'low'],
};

// Priority examples
// Critical: Current conversation response
// High: Pronunciation feedback
// Normal: Background translation
// Low: Pre-caching content
```

**Queue Status UI**:
```
Request Queued:
┌─────────────────────────────────────┐
│  ⏳ Request queued                  │
│  Position: 2 of 3                   │
│  Estimated wait: ~5 seconds         │
│                                     │
│  [Cancel]                           │
└─────────────────────────────────────┘
```

### 7. Rate Limiting UI

**Proactive Rate Limit Warning**:
```
Approaching Limit:
┌─────────────────────────────────────┐
│  ⚡ 8 of 10 AI sessions used        │
│  ━━━━━━━━━━━━━━━━░░░░              │
│                                     │
│  Sessions reset in 4 hours          │
│  [Upgrade for Unlimited]            │
└─────────────────────────────────────┘

Limit Reached:
┌─────────────────────────────────────┐
│  🎯 Daily limit reached             │
│                                     │
│  You've had 10 AI conversations     │
│  today! Amazing dedication! 🌟      │
│                                     │
│  Continue practicing:               │
│  • Review saved conversations       │
│  • Practice vocabulary flashcards   │
│  • Listen to pronunciation guides   │
│                                     │
│  [Upgrade]  [Practice Offline]      │
└─────────────────────────────────────┘
```

### 8. Response Caching

**Cache Strategy**:
```typescript
interface CacheConfig {
  maxSize: number;           // MB
  ttl: number;               // Time to live (ms)
  invalidateOn: string[];    // Events that invalidate
}

const cacheStrategies = {
  // Frequently accessed, rarely changes
  pronunciation_rules: {
    maxSize: 10,
    ttl: 7 * 24 * 60 * 60 * 1000,  // 7 days
    invalidateOn: ['language_change'],
  },

  // Session-specific, short-lived
  conversation_context: {
    maxSize: 5,
    ttl: 30 * 60 * 1000,  // 30 minutes
    invalidateOn: ['session_end', 'topic_change'],
  },

  // User-specific, medium-lived
  personalized_feedback: {
    maxSize: 20,
    ttl: 24 * 60 * 60 * 1000,  // 24 hours
    invalidateOn: ['skill_level_change'],
  },
};
```

### 9. Multi-Model Orchestration

**Model Selection UI**:
```
When Multiple Models Available:
┌─────────────────────────────────────┐
│  AI Mode:                           │
│                                     │
│  ○ Quick Response                   │
│    Faster, basic accuracy           │
│                                     │
│  ● Detailed Analysis                │
│    Slower, comprehensive feedback   │
│                                     │
│  ○ Conversational                   │
│    Natural dialogue focus           │
└─────────────────────────────────────┘

Automatic Selection (Hidden from user):
- Quick questions → Fast model
- Pronunciation → Specialized model
- Conversation → LLM
- Translation → Translation model
```

### 10. Platform-Specific Patterns

**iOS Guidelines**:
```
iOS AI Integration:
├── Use Core ML for on-device models
├── Integrate with Siri Shortcuts
├── Support Background App Refresh
├── Use Speech framework for STT
├── Leverage Neural Engine
└── Handle low power mode

UI Patterns:
├── SF Symbols for AI states
├── Haptic feedback on AI responses
├── Widget support for quick AI access
├── Shortcut suggestions
└── Spotlight integration
```

**Android Guidelines**:
```
Android AI Integration:
├── Use ML Kit for on-device models
├── Google Assistant integration
├── WorkManager for background AI
├── Use Speech recognizer
├── Leverage NPU when available
└── Handle Doze mode

UI Patterns:
├── Material icons for AI states
├── Vibration on AI responses
├── Widget support
├── App shortcuts
└── Google Assistant actions
```

### 11. Accessibility for AI Features

**AI Accessibility Requirements**:
```
Screen Reader:
├── Announce AI processing states
├── Read AI responses completely
├── Describe visual AI feedback
├── Announce errors clearly
└── Provide text alternatives

Motor:
├── No time pressure on AI interactions
├── Easy cancel/retry actions
├── Keyboard navigable AI features
└── Voice control support

Cognitive:
├── Clear, simple AI explanations
├── Progress indicators for long waits
├── Consistent interaction patterns
└── Option to slow down AI responses
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Service Architecture**: AI service types and integration
2. **Loading States**: Progressive, context-aware indicators
3. **Error Handling**: Error types and recovery patterns
4. **Degradation Strategy**: Fallback hierarchy
5. **Offline Capabilities**: On-device features and limits
6. **Queue Management**: Request prioritization
7. **Rate Limiting UI**: Warnings and limit states
8. **Cache Strategy**: What to cache, TTL, invalidation
9. **Platform Specifics**: iOS and Android patterns
10. **Accessibility**: Screen reader, motor, cognitive support
