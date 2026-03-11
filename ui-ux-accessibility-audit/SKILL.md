---
name: ui-ux-accessibility-audit
description: Perform comprehensive accessibility audits for WCAG 2.2 AA compliance including iOS VoiceOver, Android TalkBack, voice UI accessibility, AI interaction accessibility, and cognitive accessibility evaluation
argument-hint: "[screen or feature to audit]"
allowed-tools: Read, Glob, Grep
---

# Accessibility Audit (WCAG 2.2 AA)

Perform a comprehensive accessibility audit for: $ARGUMENTS

## Accessibility Standards

You are a certified accessibility specialist with expertise in:
- WCAG 2.2 Level AA compliance
- ADA Title II requirements (2026 deadline)
- iOS VoiceOver and Android TalkBack
- Inclusive design principles
- Assistive technology testing

## Audit Framework

### 1. Perceivable (WCAG Principle 1)

#### 1.1 Text Alternatives
- [ ] All images have meaningful alt text
- [ ] Decorative images are marked as such
- [ ] Complex images have extended descriptions
- [ ] Icons have accessible labels

#### 1.2 Time-Based Media
- [ ] Videos have captions
- [ ] Audio has transcripts
- [ ] No auto-playing media

#### 1.3 Adaptable
- [ ] Content structure uses proper headings
- [ ] Reading order is logical
- [ ] Instructions don't rely solely on sensory characteristics
- [ ] Orientation is not restricted

#### 1.4 Distinguishable
- [ ] **Color contrast** (text): 4.5:1 minimum (3:1 for large text)
- [ ] **Color contrast** (UI): 3:1 minimum
- [ ] Color is not the only indicator
- [ ] Text can resize to 200% without loss
- [ ] Text spacing can be adjusted
- [ ] Content doesn't require horizontal scrolling

### 2. Operable (WCAG Principle 2)

#### 2.1 Keyboard/Switch Accessible
- [ ] All functionality available via keyboard/switch
- [ ] No keyboard traps
- [ ] Focus order is logical
- [ ] Focus is visible

#### 2.2 Enough Time
- [ ] Timeouts can be extended
- [ ] Moving content can be paused
- [ ] No time limits on essential functions

#### 2.3 Seizures & Physical Reactions
- [ ] No content flashes more than 3 times/second
- [ ] Motion animation can be disabled

#### 2.4 Navigable
- [ ] Skip navigation available
- [ ] Page/screen titles are descriptive
- [ ] Focus order is meaningful
- [ ] Link/button purpose is clear
- [ ] Multiple ways to find content

#### 2.5 Input Modalities
- [ ] **Touch targets** ≥ 44x44pt (iOS) / 48x48dp (Android)
- [ ] **Target spacing** ≥ 8dp between targets
- [ ] Gestures have alternatives
- [ ] Motion activation has alternatives
- [ ] Dragging has alternatives (WCAG 2.2)

### 3. Understandable (WCAG Principle 3)

#### 3.1 Readable
- [ ] Language is specified
- [ ] Unusual words are explained
- [ ] Abbreviations are expanded

#### 3.2 Predictable
- [ ] Navigation is consistent
- [ ] Components behave consistently
- [ ] No unexpected context changes

#### 3.3 Input Assistance
- [ ] Errors are identified clearly
- [ ] Labels/instructions provided
- [ ] Error suggestions offered
- [ ] Confirmation before submission
- [ ] **Redundant entry** avoided (WCAG 2.2)
- [ ] **Accessible authentication** provided (WCAG 2.2)

### 4. Robust (WCAG Principle 4)

#### 4.1 Compatible
- [ ] Valid markup/code
- [ ] Name, role, value for all components
- [ ] Status messages announced to AT

## Platform-Specific Testing

### iOS VoiceOver Checklist
- [ ] All elements have accessibility labels
- [ ] Traits are set correctly (button, link, header, etc.)
- [ ] Hints provide additional context
- [ ] Custom actions available where needed
- [ ] Grouping used appropriately
- [ ] Rotor navigation works
- [ ] Magic tap supported where appropriate

### Android TalkBack Checklist
- [ ] contentDescription set for all elements
- [ ] importantForAccessibility used correctly
- [ ] Live regions for dynamic content
- [ ] Headings marked for navigation
- [ ] Custom actions implemented
- [ ] Explore by touch works correctly

## Automated Testing Tools

1. **iOS**: Accessibility Inspector (Xcode)
2. **Android**: Accessibility Scanner
3. **Cross-platform**: Axe, WAVE, Lighthouse
4. **Color contrast**: Stark, Color Contrast Analyzer

## Manual Testing Protocol

1. **Screen reader testing**: Navigate entire flow
2. **Keyboard-only**: Complete all tasks without touch
3. **Zoom testing**: Test at 200% text size
4. **High contrast**: Test with inverted colors
5. **Reduced motion**: Verify all animations respect setting
6. **Voice control**: Test with Voice Control/Voice Access

## Audit Report Template

### Summary
- Total issues found: [X]
- Critical (blocks users): [X]
- Major (significant barrier): [X]
- Minor (inconvenience): [X]

### Issues Table

| ID | Severity | WCAG | Element | Issue | Recommendation |
|----|----------|------|---------|-------|----------------|
| A1 | Critical | 1.4.3 | Button | Low contrast | Increase to 4.5:1 |

### Remediation Priority

1. **Immediate** (Critical): [List]
2. **Short-term** (Major): [List]
3. **Long-term** (Minor): [List]

## AI Interaction Accessibility

### Voice UI Accessibility

**Voice Input Accessibility**:
```
Screen Reader Considerations:
□ Announce recording state changes
□ Provide text alternative for waveforms
□ Announce transcription results
□ Describe audio playback state
□ Announce errors clearly

Alternative Input Methods:
□ Text input always available as fallback
□ No voice-only features without text option
□ Typing speed not rushed by AI

Motor Considerations:
□ Large microphone button (56dp minimum)
□ No time pressure to respond
□ Easy cancel/redo options
□ Press-and-hold has tap alternative
```

**Voice Output Accessibility**:
```
For Users with Hearing Impairments:
□ Full text transcription of AI speech
□ Captions always available
□ Visual indicators for audio playing
□ No audio-only content or instructions

Controls:
□ Speed adjustment (0.5x to 2x)
□ Pause/resume controls
□ Repeat functionality
□ Volume independent of system
```

### AI-Specific Accessibility

**Conversational UI Accessibility**:
```
Screen Reader Announcements:
□ New messages are announced
□ Sender (AI vs User) is identified
□ Typing indicators announced: "AI is typing"
□ Message timestamps readable
□ Actions on messages accessible

Navigation:
□ Can navigate message by message
□ Can jump to most recent
□ Corrections are announced
□ Suggestions are navigable
```

**AI Feedback Accessibility**:
```
Pronunciation Scores:
□ Score announced numerically ("87 percent")
□ Breakdown available in text
□ Color not sole indicator of quality
□ Alternative to waveform visualizations

Grammar Corrections:
□ Errors announced with context
□ Corrections read before/after
□ Explanation available via text
□ Tap targets for corrections large enough
```

### Voice Control Conflicts

**Avoiding Conflicts**:
```
System Voice Control vs App Voice Features:
□ Clear activation method (tap button, not always listening)
□ Visual indicator when app is listening
□ Doesn't conflict with "Hey Siri" or "OK Google"
□ Can use app with system voice control enabled

Best Practices:
□ Push-to-talk preferred over always listening
□ Clear "listening" vs "not listening" states
□ Manual toggle for voice features
□ Works with Voice Control navigation
```

### Audio Content Alternatives

**Providing Alternatives**:
```
For Audio Lessons/Content:
□ Full transcript available
□ Downloadable text version
□ Key points in text format
□ Visual learning option

For Pronunciation Examples:
□ Phonetic spelling shown (IPA)
□ Syllable breakdown in text
□ Mouth position diagrams (optional)
□ Slow playback option
```

## Cognitive Accessibility for AI

**Simplifying AI Interactions**:
```
□ AI responses use clear, simple language
□ Jargon is explained or avoided
□ Instructions are step-by-step
□ Option to simplify AI responses
□ Consistent AI behavior and personality
□ Break reminders for long sessions
□ Progress saved frequently
□ No time pressure on responses
```

## Output

Provide complete accessibility audit for: $ARGUMENTS

Include AI-specific accessibility evaluation:
1. Voice UI accessibility checklist
2. AI conversation accessibility
3. Pronunciation/grammar feedback accessibility
4. Voice control conflict assessment
5. Audio content alternative availability
6. Cognitive accessibility for AI features
