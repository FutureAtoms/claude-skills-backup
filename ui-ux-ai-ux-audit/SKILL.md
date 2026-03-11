---
name: ui-ux-ai-ux-audit
description: Perform comprehensive AI-specific UX audits evaluating transparency, explainability, user control, error recovery, and trust in AI interfaces
argument-hint: "[feature or app to audit]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# AI UX Audit

Perform a comprehensive AI-specific UX audit for: $ARGUMENTS

## Expert Knowledge

You are an AI UX auditor with expertise in:
- AI interface design evaluation
- Conversational UX assessment
- Trust and transparency in AI systems
- AI ethics and responsible design
- Human-AI interaction patterns
- AI error handling evaluation
- Voice UI accessibility
- Language learning AI experiences

## AI UX Audit Framework

### 1. AI-Specific Heuristics

**H1: AI Transparency**
```
Questions:
- Is the AI clearly identified as non-human?
- Are AI capabilities and limitations disclosed?
- Is the AI's confidence level shown when relevant?
- Are data usage and privacy practices clear?

Checklist:
□ AI is not pretending to be human
□ "Powered by AI" or similar disclosure present
□ AI limitations mentioned in onboarding
□ Users understand what AI can/cannot do
□ Confidence indicators for uncertain responses
□ Clear explanation of how AI learns/improves
```

**H2: Explainability**
```
Questions:
- Can users understand why AI made a decision?
- Are AI corrections/feedback explained?
- Is there a way to get more detail on AI reasoning?

Checklist:
□ Corrections include explanations
□ Scoring breakdowns are available
□ Users can ask "Why?" about AI decisions
□ Complex AI outputs have supporting context
□ Feedback is specific, not just "wrong"
```

**H3: User Control**
```
Questions:
- Can users correct or override AI decisions?
- Can users adjust AI behavior/settings?
- Is there a way to disable AI features?
- Can users delete their AI interaction data?

Checklist:
□ Edit/redo options after AI feedback
□ AI behavior preferences available
□ Option to switch to non-AI alternatives
□ Clear data deletion mechanism
□ Feedback mechanism to improve AI
□ Cancel/stop AI processes anytime
```

**H4: Error Recovery**
```
Questions:
- Does AI handle misunderstanding gracefully?
- Are AI errors clearly communicated?
- Can users easily recover from AI mistakes?
- Is there a human fallback when AI fails?

Checklist:
□ AI admits when it doesn't understand
□ Clear error messages for AI failures
□ Retry mechanisms are obvious
□ Alternative actions offered on failure
□ Contact support option available
□ AI doesn't fail silently
```

**H5: Appropriate Trust**
```
Questions:
- Does the UI avoid over-trusting AI outputs?
- Are users encouraged to verify AI suggestions?
- Is critical information double-checked?

Checklist:
□ AI suggestions are framed as suggestions
□ Users can easily verify AI corrections
□ Important decisions require user confirmation
□ AI doesn't make irreversible changes alone
□ Second opinions encouraged where appropriate
```

### 2. Conversational Quality Audit

**Dialogue Flow Assessment**:
```
┌─────────────────────────────────────────────────────┐
│          CONVERSATIONAL QUALITY METRICS             │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Turn-Taking                                        │
│  □ Clear indication of whose turn it is            │
│  □ Appropriate wait time for user response         │
│  □ No interruption of user input                   │
│  □ Natural conversation pacing                     │
│                                                     │
│  Context Retention                                  │
│  □ AI remembers earlier conversation               │
│  □ Pronouns and references work correctly          │
│  □ User preferences are maintained                 │
│  □ Conversation history is accessible              │
│                                                     │
│  Response Quality                                   │
│  □ Responses are relevant to input                 │
│  □ Response length is appropriate                  │
│  □ Tone matches context and user level             │
│  □ Responses are grammatically correct             │
│                                                     │
│  Repair Mechanisms                                  │
│  □ AI can clarify misunderstandings                │
│  □ Users can rephrase or correct AI               │
│  □ Conversation can recover from errors            │
│  □ Topic changes are handled gracefully            │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Conversation Metrics**:
```typescript
interface ConversationMetrics {
  turnTakingClarity: 1 | 2 | 3 | 4 | 5;
  contextRetention: 1 | 2 | 3 | 4 | 5;
  responseRelevance: 1 | 2 | 3 | 4 | 5;
  errorRecovery: 1 | 2 | 3 | 4 | 5;
  naturalFlow: 1 | 2 | 3 | 4 | 5;
}
```

### 3. Voice UI Audit

**Voice Interaction Quality**:
```
Speech Recognition:
□ Accurate transcription of user speech
□ Handles accents and variations
□ Works in noisy environments (or fails gracefully)
□ Shows real-time transcription feedback
□ Allows correction before submission
□ Supports multiple languages

Voice Output:
□ Natural-sounding synthesis
□ Appropriate speed and pacing
□ Clear pronunciation
□ Supports speed adjustment
□ Pause/repeat controls available
□ Text alternative always available

Voice UI Flow:
□ Clear start/stop recording indicators
□ Appropriate wait times
□ Graceful silence handling
□ Background noise feedback
□ Permission handling is clear
□ Offline fallback for basic features
```

### 4. AI Feedback Quality

**Feedback Evaluation**:
```
Pronunciation Feedback:
□ Feedback is specific to sounds/phonemes
□ Comparison with native pronunciation available
□ Actionable improvement suggestions
□ Progress over time is shown
□ Difficulty is appropriate to level
□ Encouraging tone maintained

Grammar Feedback:
□ Errors are clearly highlighted
□ Corrections include explanations
□ Rules are linked to learning materials
□ Feedback adapts to user level
□ Common mistakes are tracked
□ Positive reinforcement included

Scoring Transparency:
□ Score breakdown is available
□ Metrics are clearly defined
□ Comparison to previous attempts shown
□ Goals are realistic and adjustable
□ Scoring feels fair and consistent
□ User can understand how to improve
```

### 5. Trust & Safety Audit

**Trust Indicators**:
```
Data Handling:
□ Clear privacy policy for AI data
□ User data usage is explained
□ Opt-out options for data collection
□ Data deletion is possible
□ Third-party AI providers disclosed
□ On-device vs cloud processing explained

Content Safety:
□ Inappropriate content is filtered
□ User can report AI issues
□ AI doesn't generate harmful content
□ Cultural sensitivity is maintained
□ Age-appropriate content controls
□ Clear community guidelines

Security:
□ Voice data is encrypted
□ Conversation data is protected
□ Authentication for sensitive features
□ Session timeout for AI features
□ Secure API communication
□ No PII in AI prompts visible
```

### 6. Loading & Performance Audit

**AI Response Times**:
```
┌─────────────────────────────────────────────────────┐
│            AI PERFORMANCE METRICS                   │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Metric              Target       Status           │
│  ───────────────────────────────────────────────   │
│  Typing indicator    <100ms       □ Pass □ Fail   │
│  First token         <500ms       □ Pass □ Fail   │
│  Full response       <3s          □ Pass □ Fail   │
│  Voice recognition   <1s          □ Pass □ Fail   │
│  Pronunciation score <2s          □ Pass □ Fail   │
│  Translation         <1s          □ Pass □ Fail   │
│                                                     │
│  Loading States:                                   │
│  □ Appropriate indicators shown                    │
│  □ Progress feedback for long operations           │
│  □ Cancel option for slow requests                 │
│  □ Timeout handling with retry option              │
│  □ Offline state is communicated                   │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 7. Accessibility Audit for AI

**AI Accessibility Checklist**:
```
Screen Reader Compatibility:
□ AI messages are announced
□ Typing indicators are announced
□ Voice UI states are described
□ Corrections are read clearly
□ Score breakdowns are accessible
□ Alternative text for visualizations

Motor Accessibility:
□ Voice input as alternative to typing
□ No time pressure on AI interactions
□ Large touch targets on AI controls
□ Keyboard navigation works
□ Switch control compatible
□ Gesture alternatives available

Cognitive Accessibility:
□ AI responses are clear and simple
□ Jargon is avoided or explained
□ Instructions are step-by-step
□ Option to slow down AI
□ Consistent AI behavior
□ Help is easily accessible

Hearing Accessibility:
□ Visual alternatives for audio
□ Captions for AI speech
□ Visual indicators for voice states
□ Text-only mode available
□ Vibration feedback options
□ No audio-only information
```

### 8. Ethical AI Assessment

**Responsible AI Checklist**:
```
Bias & Fairness:
□ AI works for diverse accents/dialects
□ Cultural content is appropriate
□ No discriminatory language
□ Inclusive examples and scenarios
□ Multiple language varieties supported
□ Feedback on bias testing

User Wellbeing:
□ Encourages healthy usage patterns
□ Break reminders included
□ Not designed to be addictive
□ Failure is handled encouragingly
□ Mental health considerations
□ Realistic progress expectations

Transparency:
□ AI limitations are communicated
□ No deceptive AI practices
□ Clear AI vs human distinction
□ Data usage is honest
□ Pricing for AI features is clear
□ Updates to AI are communicated
```

### 9. Audit Scoring

**Severity Scale**:
```
0 - Not applicable
1 - Cosmetic issue (fix if time)
2 - Minor usability issue (low priority)
3 - Major AI experience issue (high priority)
4 - Critical AI trust/safety issue (must fix)
5 - Dangerous/harmful (immediate fix required)
```

**Category Scores**:
```
┌─────────────────────────────────────────────────────┐
│            AI UX AUDIT SCORECARD                    │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Category                    Score    Max          │
│  ───────────────────────────────────────────────   │
│  AI Transparency             __/20    20           │
│  Conversational Quality      __/25    25           │
│  Voice UI Quality            __/15    15           │
│  Feedback Quality            __/15    15           │
│  Trust & Safety              __/10    10           │
│  Performance                 __/5     5            │
│  Accessibility               __/10    10           │
│  ───────────────────────────────────────────────   │
│  TOTAL                       __/100   100          │
│                                                     │
│  Rating:                                           │
│  90-100: Excellent AI experience                   │
│  75-89:  Good, minor improvements needed           │
│  60-74:  Fair, significant improvements needed     │
│  <60:    Poor, major overhaul required             │
│                                                     │
└─────────────────────────────────────────────────────┘
```

## Audit Report Template

### Executive Summary
```
AI UX Audit: [Feature/App Name]
Date: [Date]
Auditor: [Name]

Overall Score: [X/100]
Rating: [Excellent/Good/Fair/Poor]

Critical Issues: [Count]
Major Issues: [Count]
Minor Issues: [Count]

Top 3 Priorities:
1. [Issue + recommendation]
2. [Issue + recommendation]
3. [Issue + recommendation]
```

### Detailed Findings Table

| ID | Category | Heuristic | Issue | Severity | Location | Recommendation |
|----|----------|-----------|-------|----------|----------|----------------|
| A1 | Transparency | H1 | No AI disclosure | 4 | Onboarding | Add "Powered by AI" badge |
| A2 | Voice UI | Speech | No noise warning | 3 | Recording | Add audio level indicator |

### Prioritized Recommendations

**Immediate (Week 1)**:
1. [Critical AI trust/safety fixes]

**Short-term (Month 1)**:
1. [Major AI experience improvements]

**Long-term (Quarter)**:
1. [AI enhancements and polish]

## Deliverables

For: $ARGUMENTS

Provide:
1. **AI Heuristic Evaluation**: Score against AI-specific heuristics
2. **Conversational Quality Assessment**: Dialogue flow and quality
3. **Voice UI Evaluation**: Speech input/output quality
4. **Feedback Quality Review**: Pronunciation, grammar, scoring
5. **Trust & Safety Audit**: Data handling, content safety
6. **Performance Assessment**: Loading times, latency
7. **Accessibility Review**: AI feature accessibility
8. **Ethical Assessment**: Bias, wellbeing, transparency
9. **Severity-Rated Issue List**: Prioritized findings
10. **Actionable Recommendations**: Specific improvements
