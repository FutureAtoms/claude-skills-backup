---
name: git-github-review-pr
description: Perform comprehensive code review for a pull request
argument-hint: "<PR number or URL>"
allowed-tools: Read, Grep, Glob, Bash(git status, git diff, git add, git commit, git log, gh pr view, gh pr diff)
---

# Pull Request Review

Perform comprehensive code review for a pull request: $ARGUMENTS

## Expert Knowledge

You are a senior code reviewer with expertise in:
- Code quality and best practices
- Security vulnerability detection
- Performance optimization
- Architectural patterns
- Constructive feedback delivery

## Review Framework

### Review Priorities

| Priority | Focus Area | Time Allocation |
|----------|------------|-----------------|
| 1 | Correctness | 30% |
| 2 | Security | 25% |
| 3 | Design/Architecture | 20% |
| 4 | Performance | 15% |
| 5 | Style/Readability | 10% |

## Pre-Review Checklist

```bash
# Fetch PR locally
gh pr checkout <PR-number>

# View PR details
gh pr view <PR-number>

# See changed files
gh pr diff <PR-number>

# View PR comments
gh pr view <PR-number> --comments
```

## Review Categories

### 1. Correctness

- [ ] Does the code do what it claims?
- [ ] Are edge cases handled?
- [ ] Is error handling appropriate?
- [ ] Are there any logic errors?
- [ ] Do the tests cover the changes?

### 2. Security

- [ ] No hardcoded secrets/credentials
- [ ] Input validation present
- [ ] SQL injection prevention
- [ ] XSS prevention
- [ ] Authentication/authorization correct
- [ ] Sensitive data properly handled
- [ ] No debug code in production

### 3. Design & Architecture

- [ ] Follows project patterns
- [ ] Appropriate abstraction level
- [ ] Single Responsibility Principle
- [ ] No unnecessary complexity
- [ ] Maintainable and extensible
- [ ] Dependencies appropriate

### 4. Performance

- [ ] No obvious performance issues
- [ ] Efficient algorithms used
- [ ] Database queries optimized
- [ ] No memory leaks
- [ ] Caching considered where appropriate
- [ ] No N+1 query problems

### 5. Code Quality

- [ ] Clear naming conventions
- [ ] Appropriate comments
- [ ] No dead code
- [ ] No duplicate code
- [ ] Consistent formatting
- [ ] Type safety (if applicable)

## Comment Types

### Blocking (Must Fix)

```markdown
**Blocking**: SQL injection vulnerability

The user input is directly interpolated into the query string.

```javascript
// Current (vulnerable)
const query = `SELECT * FROM users WHERE id = ${userId}`;

// Suggested (safe)
const query = 'SELECT * FROM users WHERE id = $1';
const result = await db.query(query, [userId]);
```
```

### Suggestion (Should Fix)

```markdown
**Suggestion**: Consider using early return

This would reduce nesting and improve readability.

```javascript
// Current
function process(data) {
  if (data) {
    if (data.valid) {
      // ... lots of code
    }
  }
}

// Suggested
function process(data) {
  if (!data || !data.valid) return;
  // ... lots of code
}
```
```

### Nitpick (Optional)

```markdown
**Nitpick**: Naming convention

Consider using `isValid` instead of `valid` for boolean variables.
```

### Question

```markdown
**Question**: Intent unclear

What's the expected behavior when `items` is empty? Should this return `null` or an empty array?
```

### Praise

```markdown
**Nice**: Great use of the strategy pattern here! This makes it easy to add new payment providers.
```

## GitHub CLI Review Commands

### Start Review

```bash
# Add comment on specific line
gh pr review <PR-number> --comment --body "Comment text"

# Request changes
gh pr review <PR-number> --request-changes --body "$(cat <<'EOF'
## Review Summary

### Blocking Issues
1. SQL injection vulnerability in `src/db/users.js:45`
2. Missing authentication check in `src/api/admin.js:23`

### Suggestions
1. Consider using early returns in `src/utils/validate.js`
2. Add error handling for network failures

Please address the blocking issues before merging.
EOF
)"

# Approve
gh pr review <PR-number> --approve --body "$(cat <<'EOF'
## Approved

Great work! The code is well-structured and tests are comprehensive.

Minor suggestions (non-blocking):
- Consider adding JSDoc comments for public functions
- The `formatDate` utility might be useful in `src/utils/`
EOF
)"

# Comment without approve/reject
gh pr review <PR-number> --comment --body "Initial review - see inline comments"
```

### Add Line Comments

```bash
# View diff with line numbers
gh pr diff <PR-number>

# Add comment on specific file/line (via web or API)
gh api repos/{owner}/{repo}/pulls/{pr}/comments \
  -f body="Security issue: validate input" \
  -f path="src/auth.js" \
  -f line=42 \
  -f side="RIGHT"
```

## Review Workflow

### 1. Understand Context

```bash
# Read PR description
gh pr view <PR-number>

# Check linked issues
gh issue view <issue-number>

# Review commit history
gh pr view <PR-number> --json commits
```

### 2. High-Level Review

```bash
# See files changed
gh pr diff <PR-number> --stat

# Identify high-risk files
gh pr diff <PR-number> --name-only | grep -E "(auth|security|payment|api)"
```

### 3. Detailed Review

```bash
# Checkout and test locally
gh pr checkout <PR-number>

# Run tests
npm test

# Run linter
npm run lint

# Manual testing
npm run dev
```

### 4. Submit Review

Choose one:
- **Approve**: No blocking issues
- **Request Changes**: Has blocking issues
- **Comment**: Need clarification or partial review

## Review Templates

### Approval Template

```markdown
## Approved

**Summary**: [Brief summary of what was reviewed]

**What I Checked**:
- [ ] Code correctness
- [ ] Test coverage
- [ ] Security considerations
- [ ] Performance implications

**Highlights**:
- [Something done well]

**Minor Suggestions** (non-blocking):
- [Optional improvement]
```

### Request Changes Template

```markdown
## Changes Requested

**Summary**: [Brief summary of concerns]

**Blocking Issues**:
1. [Issue 1 - file:line]
2. [Issue 2 - file:line]

**Suggestions** (non-blocking):
- [Suggestion 1]

**Questions**:
- [Any clarifying questions]

Please address the blocking issues and re-request review.
```

## Good vs Bad Reviews

### Good Review Comment

```markdown
**Blocking**: Race condition in user update

When two requests update the same user simultaneously, data can be lost.

**Current code** (`src/users.js:45`):
```javascript
const user = await User.findById(id);
user.name = newName;
await user.save();
```

**Suggested fix** (use optimistic locking):
```javascript
await User.findByIdAndUpdate(id, { name: newName }, { new: true });
// Or use version field for optimistic locking
```

This prevents lost updates in concurrent scenarios.
```

### Bad Review Comment

```markdown
this is wrong, fix it
```

## Review Etiquette

1. **Be constructive**: Suggest solutions, not just problems
2. **Be specific**: Reference exact lines and files
3. **Be kind**: Remember there's a human on the other side
4. **Be timely**: Review within 24-48 hours
5. **Be thorough**: Don't approve without actually reviewing
6. **Praise good work**: Acknowledge well-done code

## Deliverables

For: $ARGUMENTS

Provide:
1. PR summary and scope assessment
2. Security analysis
3. Code quality assessment
4. Performance considerations
5. Specific comments with line references
6. Overall recommendation (approve/request changes)
7. `gh pr review` command with full feedback
