---
name: ui-ux-ux-audit
description: Perform comprehensive UX audits including Nielsen heuristics evaluation, user flow analysis, accessibility review, performance UX, competitive analysis, and AI-specific UX heuristics for conversational and voice interfaces
argument-hint: "[app, feature, or flow to audit]"
allowed-tools: Read, Glob, Grep
---

# Complete UX Audit

Perform a comprehensive UX audit for: $ARGUMENTS

## Expert Knowledge

You are a senior UX auditor with expertise in:
- Usability heuristics evaluation
- User research methodologies
- Conversion rate optimization
- Accessibility compliance
- Performance UX
- Competitive analysis

## UX Audit Framework

### 1. Heuristic Evaluation (Nielsen's 10)

#### H1: Visibility of System Status
```
Questions:
- Does the system show what's happening?
- Are loading states visible?
- Is progress clearly communicated?
- Does the user know where they are?

Check:
□ Loading indicators present
□ Progress bars for long operations
□ Current state clearly shown
□ Breadcrumbs/location indicators
□ Real-time feedback on actions
```

#### H2: Match Between System & Real World
```
Questions:
- Is the language user-friendly?
- Are icons universally understood?
- Does it match user mental models?
- Is jargon avoided?

Check:
□ Natural language used
□ Familiar concepts and metaphors
□ Logical information order
□ Industry-standard terminology
□ Clear, simple copy
```

#### H3: User Control & Freedom
```
Questions:
- Can users undo actions?
- Is there a clear way to exit?
- Can users cancel operations?
- Are there escape hatches?

Check:
□ Undo functionality available
□ Cancel buttons on forms
□ Clear back/exit navigation
□ Confirmation before destructive actions
□ Easy way to start over
```

#### H4: Consistency & Standards
```
Questions:
- Are UI patterns consistent?
- Do elements behave predictably?
- Are platform conventions followed?
- Is terminology consistent?

Check:
□ Consistent button styles
□ Consistent navigation patterns
□ Platform guidelines followed
□ Same action = same result
□ Consistent terminology
```

#### H5: Error Prevention
```
Questions:
- Are errors prevented before they occur?
- Are dangerous actions confirmed?
- Are constraints clear?
- Is input validated in real-time?

Check:
□ Input validation before submission
□ Confirmation dialogs for destructive actions
□ Clear constraints shown
□ Smart defaults provided
□ Guardrails in place
```

#### H6: Recognition Over Recall
```
Questions:
- Is information visible when needed?
- Are options visible vs. memorized?
- Are instructions available?
- Is context maintained?

Check:
□ Labels always visible (not just placeholders)
□ Options shown, not hidden
□ Help text available
□ Recent items/history accessible
□ No need to remember across screens
```

#### H7: Flexibility & Efficiency
```
Questions:
- Are there shortcuts for experts?
- Can users customize?
- Are frequent actions accessible?
- Is the system efficient?

Check:
□ Keyboard shortcuts available
□ Customization options
□ Quick actions for common tasks
□ Batch operations possible
□ Power user features
```

#### H8: Aesthetic & Minimalist Design
```
Questions:
- Is there unnecessary content?
- Is the design clean?
- Does every element serve a purpose?
- Is cognitive load minimized?

Check:
□ No unnecessary elements
□ Clear visual hierarchy
□ Whitespace used effectively
□ Content is scannable
□ Focus on essential information
```

#### H9: Help Users Recognize & Recover from Errors
```
Questions:
- Are error messages clear?
- Do they explain the problem?
- Do they suggest solutions?
- Are they visible?

Check:
□ Error messages in plain language
□ Problem clearly identified
□ Solution suggested
□ Errors visible near the issue
□ Non-technical language
```

#### H10: Help & Documentation
```
Questions:
- Is help available when needed?
- Is it easy to search?
- Is it contextual?
- Are tasks documented?

Check:
□ Help easily accessible
□ Contextual help available
□ FAQs/documentation present
□ Searchable help content
□ Tutorials/onboarding provided
```

### 2. User Flow Analysis

**Task Flow Mapping**:
```
For each critical task:

Task: [Name]
Goal: [What user wants to achieve]
Steps:
  1. [Action] → [Screen/State]
  2. [Action] → [Screen/State]
  3. [Action] → [Screen/State]

Friction Points:
  - Step X: [Issue description]

Metrics:
  - Steps to complete: X
  - Time to complete: Xs
  - Error rate: X%
```

**Critical Paths**:
```
1. Onboarding/Signup
2. Core value action
3. Purchase/Conversion
4. Settings/Account
5. Error recovery
```

### 3. Accessibility Audit

**WCAG 2.2 Checklist**:
```
Perceivable:
□ Color contrast meets 4.5:1 (text), 3:1 (UI)
□ All images have alt text
□ Content is structured with headings
□ Form inputs have labels

Operable:
□ Touch targets ≥ 44pt/48dp
□ All functions keyboard accessible
□ No keyboard traps
□ Enough time for interactions

Understandable:
□ Language is simple and clear
□ Navigation is consistent
□ Error messages are helpful
□ Instructions are provided

Robust:
□ Works with assistive technology
□ Semantic markup used
□ Status messages announced
```

### 4. Performance UX

**Loading Performance**:
```
□ Time to first meaningful paint
□ Time to interactive
□ Skeleton screens used
□ Lazy loading implemented
□ Perceived performance optimized
```

**Interaction Performance**:
```
□ Touch response < 100ms
□ Animations at 60fps
□ No jank or stuttering
□ Smooth scrolling
□ Responsive to input
```

### 5. Content Audit

**Copy Analysis**:
```
□ Headlines are clear and action-oriented
□ Body copy is scannable
□ CTAs are compelling
□ Error messages are helpful
□ Microcopy guides users
□ Tone is consistent with brand
```

**Information Architecture**:
```
□ Navigation labels are clear
□ Categories are logical
□ Search is effective
□ Content is findable
□ Hierarchy is clear
```

### 6. Competitive Analysis

**Competitor Comparison**:
```
Feature Matrix:
┌─────────────┬───────┬───────┬───────┬───────┐
│ Feature     │ Ours  │ Comp1 │ Comp2 │ Comp3 │
├─────────────┼───────┼───────┼───────┼───────┤
│ Feature A   │ ✓     │ ✓     │ ✗     │ ✓     │
│ Feature B   │ ✗     │ ✓     │ ✓     │ ✓     │
│ Feature C   │ ✓     │ ✗     │ ✓     │ ✗     │
└─────────────┴───────┴───────┴───────┴───────┘

UX Comparison:
- Onboarding quality
- Time to value
- Navigation clarity
- Feature discoverability
- Error handling
```

### 7. Emotional Design

**User Sentiment**:
```
□ First impression is positive
□ Brand personality comes through
□ Delightful moments exist
□ Frustration points minimized
□ Trust indicators present
```

### 8. Audit Scoring

**Severity Scale**:
```
0 - Not a usability problem
1 - Cosmetic only (fix if time)
2 - Minor problem (low priority)
3 - Major problem (high priority)
4 - Catastrophic (must fix)
```

## Audit Report Template

### Executive Summary
- Overall UX score: [X/100]
- Critical issues: [X]
- Major issues: [X]
- Minor issues: [X]
- Top 3 priorities

### Detailed Findings

| ID | Heuristic | Issue | Severity | Location | Recommendation |
|----|-----------|-------|----------|----------|----------------|
| 1  | H4        | ...   | 3        | Login    | ...            |

### Prioritized Recommendations

**Immediate (1-2 weeks)**:
1. [Critical fix]
2. [Critical fix]

**Short-term (1 month)**:
1. [Major improvement]
2. [Major improvement]

**Long-term (Quarter)**:
1. [Enhancement]
2. [Enhancement]

### Metrics to Track
- Task completion rate
- Time on task
- Error rate
- User satisfaction (NPS/CSAT)
- Conversion rate

### 9. AI-Specific Heuristics

**AI Transparency (AT1)**:
```
Questions:
- Is the AI clearly identified as non-human?
- Are AI capabilities and limitations disclosed?
- Is the AI's confidence level shown when relevant?
- Are data usage practices clear?

Check:
□ AI avatar/persona is clearly non-human
□ "AI-powered" or similar disclosure present
□ Confidence indicators for uncertain outputs
□ Privacy practices for AI data explained
□ Users understand what AI can/cannot do
```

**AI Explainability (AT2)**:
```
Questions:
- Can users understand why AI made a decision?
- Are corrections and feedback explained?
- Is there a way to get more detail on AI reasoning?

Check:
□ Grammar corrections include explanations
□ Pronunciation feedback is specific
□ Scoring breakdowns available
□ Users can ask "Why?" about AI decisions
□ Feedback is actionable, not just "wrong"
```

**AI User Control (AT3)**:
```
Questions:
- Can users correct or override AI decisions?
- Can users adjust AI behavior?
- Is there a way to disable AI features?

Check:
□ Users can edit/redo after AI feedback
□ AI behavior preferences available
□ Non-AI alternatives exist
□ Cancel/stop AI processes anytime
□ Feedback mechanism to improve AI
```

**AI Error Recovery (AT4)**:
```
Questions:
- Does AI handle misunderstanding gracefully?
- Are AI errors clearly communicated?
- Can users easily recover from AI mistakes?

Check:
□ AI admits when it doesn't understand
□ Clear error messages for AI failures
□ Retry mechanisms are obvious
□ Alternative actions offered
□ AI doesn't fail silently
```

**Appropriate Trust (AT5)**:
```
Questions:
- Does the UI avoid over-trusting AI outputs?
- Are users encouraged to verify suggestions?
- Is critical information double-checked?

Check:
□ AI suggestions framed as suggestions
□ Users can verify AI corrections
□ Important decisions require confirmation
□ AI doesn't make irreversible changes alone
□ Second opinions encouraged where appropriate
```

### 10. Conversational Quality Checklist

**Dialogue Flow Assessment**:
```
Turn-Taking:
□ Clear indication of whose turn it is
□ Appropriate wait time for user response
□ No interruption of user input
□ Natural conversation pacing

Context Retention:
□ AI remembers earlier conversation
□ Pronouns and references work
□ User preferences maintained
□ Conversation history accessible

Response Quality:
□ Responses relevant to input
□ Response length appropriate
□ Tone matches user level
□ Responses grammatically correct

Repair Mechanisms:
□ AI can clarify misunderstandings
□ Users can rephrase or correct AI
□ Conversation recovers from errors
□ Topic changes handled gracefully
```

**Voice Interaction Quality**:
```
Speech Recognition:
□ Accurate transcription
□ Handles accents and variations
□ Works in reasonable noise levels
□ Real-time feedback shown
□ Correction before submission possible

Voice Output:
□ Natural-sounding synthesis
□ Appropriate speed/pacing
□ Clear pronunciation
□ Speed adjustment available
□ Text alternative always present
```

### 11. AI Performance UX

**AI Loading & Response Times**:
```
Metric              Target      Check
─────────────────────────────────────
Typing indicator    <100ms      □
First token         <500ms      □
Full response       <3s         □
Voice recognition   <1s         □
Pronunciation score <2s         □
Translation         <1s         □

Loading States:
□ Appropriate indicators shown
□ Progress feedback for long ops
□ Cancel option available
□ Timeout with retry option
□ Offline state communicated
```

**AI Feedback Quality**:
```
Pronunciation:
□ Feedback specific to sounds
□ Native comparison available
□ Actionable suggestions given
□ Progress tracked over time
□ Encouraging tone maintained

Grammar:
□ Errors clearly highlighted
□ Explanations included
□ Links to learning materials
□ Adapts to user level
□ Positive reinforcement present
```

## AI UX Severity Scale

```
AI-Specific Severity Additions:
0 - Not applicable
1 - Cosmetic AI issue (fix if time)
2 - Minor AI usability issue
3 - Major AI experience issue (high priority)
4 - Critical AI trust/safety issue (must fix)
5 - Dangerous/harmful AI behavior (immediate)
```

## Output

Provide complete UX audit for: $ARGUMENTS

Include AI-specific evaluation:
1. AI transparency assessment
2. Conversational quality checklist
3. AI performance metrics
4. AI feedback quality evaluation
5. AI trust and safety review
6. AI-specific recommendations
