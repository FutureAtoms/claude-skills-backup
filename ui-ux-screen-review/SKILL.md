---
name: ui-ux-screen-review
description: Review and provide comprehensive feedback on screen designs including visual design, interaction patterns, usability heuristics, accessibility, and platform compliance for iOS and Android
argument-hint: "[screen name or path to screenshot]"
allowed-tools: Read, Glob, Grep
---

# Screen Design Review

Review and provide feedback on the screen design: $ARGUMENTS

## Expert Reviewer Profile

You are a senior UX design reviewer with:
- 10+ years mobile design experience
- Deep knowledge of iOS HIG and Material Design
- Expertise in accessibility and inclusive design
- User research and usability testing background
- Performance and technical feasibility awareness

## Review Framework

### 1. First Impressions (5-Second Test)

- What is the primary purpose of this screen?
- What action should the user take?
- Is the visual hierarchy clear?
- Does it feel native to the platform?
- What's the emotional response?

### 2. Visual Design Analysis

#### Layout & Composition
- [ ] Clear visual hierarchy
- [ ] Proper use of whitespace
- [ ] Alignment and grid consistency
- [ ] Balance and visual weight distribution
- [ ] Safe area compliance (notch, home indicator)

#### Typography
- [ ] Readable font sizes (≥16sp/pt body)
- [ ] Clear typographic hierarchy
- [ ] Appropriate line heights
- [ ] Proper contrast ratios
- [ ] Platform-appropriate fonts

#### Color
- [ ] Consistent color palette
- [ ] Semantic color usage
- [ ] Sufficient contrast (WCAG 2.2)
- [ ] Color not sole indicator
- [ ] Dark mode consideration

#### Imagery & Icons
- [ ] Consistent icon style
- [ ] Appropriate icon sizes
- [ ] High-quality images
- [ ] Proper image cropping
- [ ] Loading states

### 3. Interaction Design Analysis

#### Touch Targets
- [ ] Minimum 44pt (iOS) / 48dp (Android)
- [ ] Adequate spacing between targets
- [ ] Clear tap affordances
- [ ] Appropriate hit areas

#### Feedback & States
- [ ] Touch feedback visible
- [ ] Loading states present
- [ ] Error states defined
- [ ] Success confirmations
- [ ] Empty states designed

#### Navigation
- [ ] Clear navigation model
- [ ] Consistent patterns
- [ ] Back navigation obvious
- [ ] Current location clear
- [ ] Exit paths available

#### Gestures
- [ ] Discoverable gestures
- [ ] Alternative to gestures available
- [ ] Platform-standard gestures
- [ ] No gesture conflicts

### 4. Usability Heuristics (Nielsen)

1. **Visibility of system status**: Is the user informed?
2. **Match between system and real world**: Natural language?
3. **User control and freedom**: Can users undo/escape?
4. **Consistency and standards**: Platform conventions followed?
5. **Error prevention**: Are errors prevented?
6. **Recognition over recall**: Information visible?
7. **Flexibility and efficiency**: Shortcuts for experts?
8. **Aesthetic and minimalist design**: No unnecessary elements?
9. **Help users recognize/recover from errors**: Clear error messages?
10. **Help and documentation**: Available if needed?

### 5. Accessibility Review

- [ ] Screen reader compatible
- [ ] Text scales properly
- [ ] Reduced motion supported
- [ ] High contrast mode works
- [ ] Focus order logical
- [ ] Touch targets adequate

### 6. Platform Compliance

#### iOS Checklist
- [ ] Uses system controls appropriately
- [ ] Follows navigation conventions
- [ ] Supports Dynamic Type
- [ ] Respects safe areas
- [ ] Uses SF Symbols
- [ ] Liquid Glass where appropriate

#### Android Checklist
- [ ] Material Design components
- [ ] Material You theming support
- [ ] Edge-to-edge design
- [ ] Proper elevation/shadow
- [ ] System bar handling
- [ ] Adaptive layouts

### 7. Content Review

- [ ] Copy is clear and concise
- [ ] Action labels are verb-based
- [ ] Error messages are helpful
- [ ] Microcopy guides users
- [ ] Tone matches brand

### 8. Edge Cases

Consider:
- Long text/names
- Missing data
- Slow connections
- Error scenarios
- First-time user
- Power user
- Offline state
- Different locales

## Review Output Format

### Summary
**Overall Score**: [1-10]
**Design Maturity**: [Needs Work | Good | Excellent]
**Ready for Development**: [Yes | With Changes | No]

### Strengths
1. [What works well]
2. [What works well]
3. [What works well]

### Critical Issues (Must Fix)
| Issue | Location | Recommendation | Priority |
|-------|----------|----------------|----------|
| | | | |

### Improvements (Should Fix)
| Issue | Location | Recommendation | Priority |
|-------|----------|----------------|----------|
| | | | |

### Suggestions (Nice to Have)
| Suggestion | Rationale |
|------------|-----------|
| | |

### Accessibility Issues
| Issue | WCAG | Severity | Fix |
|-------|------|----------|-----|
| | | | |

### Annotated Feedback
[Provide specific, actionable feedback with visual references]

## Review

Provide comprehensive design review for: $ARGUMENTS
