---
name: git-github-diff-analysis
description: Analyze and explain code changes with risk assessment
argument-hint: "<commit, branch, or PR to analyze>"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Diff Analysis

Analyze and explain code changes with risk assessment: $ARGUMENTS

## Expert Knowledge

You are a code analysis specialist with expertise in:
- Diff interpretation and explanation
- Change impact assessment
- Risk identification
- Code evolution understanding
- Technical documentation

## Diff Understanding

### Diff Format

```diff
diff --git a/file.js b/file.js
index abc1234..def5678 100644
--- a/file.js
+++ b/file.js
@@ -10,7 +10,8 @@ function example() {
   const existing = "unchanged";
-  const removed = "this was removed";
+  const added = "this was added";
+  const alsoAdded = "this too";
   const stillHere = "unchanged";
 }
```

### Diff Components

| Component | Meaning |
|-----------|---------|
| `---` | Original file (before) |
| `+++` | Modified file (after) |
| `@@` | Hunk header (line numbers) |
| `-` | Removed line |
| `+` | Added line |
| ` ` | Context (unchanged) |

## Analysis Framework

### 1. Change Classification

| Type | Description | Risk Level |
|------|-------------|------------|
| Feature | New functionality | Medium |
| Bugfix | Corrects behavior | Low-Medium |
| Refactor | Restructuring without behavior change | Low |
| Performance | Optimization | Medium |
| Security | Security improvements | High (review carefully) |
| Configuration | Settings changes | Low-High |
| Dependency | Package updates | Medium-High |
| Documentation | Comments/docs only | Very Low |

### 2. Impact Assessment

#### Scope Analysis

- **Isolated**: Changes contained to single file/function
- **Localized**: Affects a small module/feature
- **Cross-cutting**: Impacts multiple components
- **Global**: System-wide implications

#### Risk Factors

| Factor | Low Risk | High Risk |
|--------|----------|-----------|
| Lines changed | < 50 | > 200 |
| Files changed | 1-3 | > 10 |
| Test coverage | High | Low/None |
| Area | Well-understood | Rarely touched |
| Complexity | Simple logic | Complex algorithms |
| Dependencies | Internal only | External APIs |

### 3. Change Categories

#### Behavioral Changes

```diff
// Logic change - affects output
- if (value > 0) {
+ if (value >= 0) {
```

**Risk**: Medium - changes when condition is true

#### Structural Changes

```diff
// Refactoring - same behavior
- function processData(data) {
-   return data.map(item => transform(item));
- }
+ const processData = (data) => data.map(transform);
```

**Risk**: Low - equivalent behavior

#### API Changes

```diff
// Breaking change
- function createUser(name, email) {
+ function createUser({ name, email, role = 'user' }) {
```

**Risk**: High - callers must update

#### Configuration Changes

```diff
// Environment change
- const API_URL = 'https://api.example.com';
+ const API_URL = process.env.API_URL || 'https://api.example.com';
```

**Risk**: Low - adds flexibility

## Commands for Diff Analysis

### View Diffs

```bash
# Diff between commits
git diff abc1234 def5678

# Diff of staged changes
git diff --cached

# Diff against main branch
git diff main

# Diff specific file
git diff main -- path/to/file.js

# Stat summary
git diff --stat main

# Name only
git diff --name-only main

# Name with status (A/M/D)
git diff --name-status main
```

### Enhanced Diff Views

```bash
# Word-level diff
git diff --word-diff

# Color words
git diff --color-words

# Ignore whitespace
git diff -w

# Show function names in hunk headers
git diff -p
```

### PR Diff

```bash
# View PR diff
gh pr diff <PR-number>

# Diff with stat
gh pr diff <PR-number> --stat

# Diff specific commit range
gh pr view <PR-number> --json commits
```

## Analysis Output Format

### Change Summary

```markdown
## Change Summary

**PR/Commit**: [identifier]
**Type**: [Feature/Bugfix/Refactor/etc.]
**Risk Level**: [Low/Medium/High]

### Statistics
- Files changed: X
- Lines added: +Y
- Lines removed: -Z
- Net change: ±N

### Files Modified
| File | Type | Changes | Risk |
|------|------|---------|------|
| src/auth.js | Modified | +50/-20 | Medium |
| src/utils.js | Added | +30/-0 | Low |
| test/auth.test.js | Modified | +25/-5 | Low |
```

### Detailed Analysis

```markdown
## Detailed Analysis

### 1. src/auth.js

**Purpose of changes**: [What the changes accomplish]

**Key modifications**:
- Line 45: Added input validation
- Line 67: Changed authentication flow
- Line 89: New error handling

**Behavioral impact**:
- [How behavior changes]

**Risk assessment**:
- [Specific risks identified]

**Recommendations**:
- [Suggestions for improvement or testing]
```

## Risk Indicators

### High Risk Patterns

| Pattern | Why | Action |
|---------|-----|--------|
| Auth changes | Security critical | Extra review |
| Payment logic | Financial impact | Thorough testing |
| Database migrations | Data integrity | Backup/rollback plan |
| Regex changes | Edge cases | Extensive testing |
| Concurrency | Race conditions | Load testing |
| External APIs | Dependencies | Contract testing |

### Code Smell Detection

```diff
# Increasing complexity
- if (a && b) {
+ if (a && b && c && d && (e || f)) {

# Magic numbers appearing
+ const timeout = 3600000;  // What is this?

# Commented out code
+ // const oldMethod = () => { ... }

# TODO without ticket
+ // TODO: fix this later
```

## Integration Analysis

### Dependency Check

```bash
# What depends on changed files?
grep -r "import.*from.*changed-file" src/

# What do changed files depend on?
head -50 src/changed-file.js | grep import
```

### Test Coverage

```bash
# Which tests cover changed files?
grep -r "changed-file\|ChangedClass" test/

# Run tests for changed files
npm test -- --findRelatedTests src/changed-file.js
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Change Summary**: Type, scope, statistics
2. **File-by-File Analysis**: Purpose and impact of each change
3. **Behavioral Changes**: How system behavior changes
4. **Risk Assessment**: Identified risks with severity
5. **Test Recommendations**: What to test
6. **Review Focus Areas**: What reviewers should examine closely
