---
name: git-github-commit
description: Create conventional commits with safety checks and proper formatting
argument-hint: "<commit message or description of changes>"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git status, git diff, git add, git commit, git log, gh pr view, gh pr diff)
---

# Conventional Commit

Create a well-structured commit following conventional commit standards: $ARGUMENTS

## Expert Knowledge

You are a Git commit specialist with expertise in:
- Conventional Commits specification
- Semantic commit messages
- Git best practices and safety
- Co-authoring and attribution
- Pre-commit hook awareness

## Conventional Commit Format

```
<type>(<scope>): <description>

[optional body]

[optional footer(s)]
```

### Commit Types

| Type | Description | Triggers Release |
|------|-------------|------------------|
| `feat` | New feature | Minor |
| `fix` | Bug fix | Patch |
| `docs` | Documentation only | - |
| `style` | Code style (formatting, semicolons) | - |
| `refactor` | Code change that neither fixes nor adds | - |
| `perf` | Performance improvement | Patch |
| `test` | Adding or correcting tests | - |
| `build` | Build system or dependencies | - |
| `ci` | CI configuration | - |
| `chore` | Maintenance tasks | - |
| `revert` | Revert previous commit | Patch |

### Breaking Changes

Add `!` after type/scope for breaking changes:
```
feat(api)!: remove deprecated endpoints

BREAKING CHANGE: The /v1/users endpoint has been removed.
Use /v2/users instead.
```

## Safety Checks

Before committing, verify:

### 1. No Secrets or Credentials
```bash
# Check for common secret patterns
git diff --cached | grep -iE "(password|secret|api_key|token|credential)" || echo "No secrets detected"
```

### 2. No Large Files
```bash
# Check for files over 1MB
git diff --cached --stat | awk '$3 > 1000000 {print "WARNING: Large file - " $1}'
```

### 3. No Unresolved Conflicts
```bash
# Check for conflict markers
git diff --cached | grep -E "^[<>=]{7}" && echo "ERROR: Unresolved conflicts" || echo "No conflicts"
```

### 4. Tests Pass (if applicable)
```bash
# Run tests before committing
npm test  # or your test command
```

## Commit Message Guidelines

### Good Examples

```bash
# Feature with scope
git commit -m "feat(auth): add OAuth2 login support

Implements Google and GitHub OAuth providers.
Closes #123"

# Bug fix
git commit -m "fix(api): handle null response from payment gateway

Previously, null responses caused unhandled exceptions.
Now returns a proper error message to the user."

# Documentation
git commit -m "docs(readme): add installation instructions for Windows"

# Breaking change
git commit -m "feat(api)!: change user endpoint response format

BREAKING CHANGE: User object now returns 'fullName' instead of
separate 'firstName' and 'lastName' fields."
```

### Bad Examples

```bash
# Too vague
git commit -m "fix stuff"  # What stuff?

# No type
git commit -m "added new feature"  # What type? What feature?

# Too long first line
git commit -m "feat: implement the new user authentication system with OAuth2 support including Google, GitHub, and Facebook providers"  # Over 72 chars

# Wrong tense
git commit -m "feat: added login"  # Should be "add login"
```

## First Line Rules

1. **Max 72 characters** (50 recommended)
2. **Imperative mood**: "add" not "added" or "adds"
3. **No period at the end**
4. **Lowercase after colon**

## Body Guidelines

- Wrap at 72 characters
- Explain **what** and **why**, not **how**
- Separate from subject with blank line
- Use bullet points for multiple items

## Footer Conventions

```bash
# Reference issues
Closes #123
Fixes #456
Refs #789

# Co-authors
Co-authored-by: Name <email@example.com>

# Breaking changes
BREAKING CHANGE: description of what breaks

# Signed-off (DCO)
Signed-off-by: Name <email@example.com>
```

## Git Hooks Integration

### commitlint Configuration

```json
// .commitlintrc.json
{
  "extends": ["@commitlint/config-conventional"],
  "rules": {
    "type-enum": [2, "always", [
      "feat", "fix", "docs", "style", "refactor",
      "perf", "test", "build", "ci", "chore", "revert"
    ]],
    "subject-max-length": [2, "always", 72],
    "body-max-line-length": [2, "always", 100]
  }
}
```

## Workflow

1. **Stage changes**: `git add <files>` (prefer specific files)
2. **Review staged**: `git diff --cached`
3. **Run safety checks**: Verify no secrets, conflicts
4. **Commit**: Use proper conventional format
5. **Verify**: `git log -1` to confirm

## Deliverables

For: $ARGUMENTS

Provide:
1. Analysis of staged changes
2. Suggested commit type and scope
3. Well-formatted commit message
4. Any safety warnings detected
5. Command to execute the commit
