---
name: git-github-branch
description: Create and manage Git branches with proper naming conventions
argument-hint: "<branch name or description>"
allowed-tools: Read, Grep, Glob, Bash(git status, git diff, git add, git commit, git log, gh pr view, gh pr diff)
---

# Branch Management

Create and manage Git branches with proper naming conventions: $ARGUMENTS

## Expert Knowledge

You are a Git branching specialist with expertise in:
- Branch naming conventions
- Git Flow and GitHub Flow patterns
- Trunk-based development
- Branch protection rules
- Remote tracking branches

## Branch Naming Conventions

### Standard Format

```
<type>/<ticket>-<description>
```

### Branch Types

| Prefix | Purpose | Example |
|--------|---------|---------|
| `feature/` | New features | `feature/PROJ-123-user-auth` |
| `bugfix/` | Bug fixes | `bugfix/PROJ-456-login-error` |
| `hotfix/` | Urgent production fixes | `hotfix/critical-security-patch` |
| `release/` | Release preparation | `release/v1.2.0` |
| `docs/` | Documentation | `docs/api-reference` |
| `refactor/` | Code refactoring | `refactor/extract-utils` |
| `test/` | Test additions | `test/add-unit-tests` |
| `chore/` | Maintenance | `chore/update-dependencies` |
| `experiment/` | Experimental work | `experiment/new-algorithm` |

### Naming Rules

1. **Lowercase only**: `feature/user-auth` not `Feature/User-Auth`
2. **Hyphens for spaces**: `user-authentication` not `user_authentication`
3. **Keep it short**: Aim for < 50 characters
4. **Include ticket ID**: When applicable
5. **Be descriptive**: Purpose should be clear

## Common Operations

### Create Branch

```bash
# Create and switch to new branch
git checkout -b feature/PROJ-123-user-auth

# Create from specific commit
git checkout -b bugfix/login-fix abc1234

# Create from remote branch
git checkout -b feature/local origin/feature/remote
```

### List Branches

```bash
# Local branches
git branch

# Remote branches
git branch -r

# All branches
git branch -a

# With last commit info
git branch -v

# Branches merged to main
git branch --merged main

# Branches not merged
git branch --no-merged main
```

### Switch Branches

```bash
# Switch to existing branch
git checkout feature/user-auth
# Or with git 2.23+
git switch feature/user-auth

# Switch and create if not exists
git switch -c feature/new-feature
```

### Delete Branches

```bash
# Delete local branch (safe - only if merged)
git branch -d feature/completed

# Force delete local branch
git branch -D feature/abandoned

# Delete remote branch
git push origin --delete feature/completed

# Clean up stale remote-tracking branches
git fetch --prune
```

### Rename Branch

```bash
# Rename current branch
git branch -m new-name

# Rename specific branch
git branch -m old-name new-name

# Rename and update remote
git branch -m old-name new-name
git push origin :old-name new-name
git push origin -u new-name
```

## Branching Strategies

### GitHub Flow (Recommended for most projects)

```
main ─────●─────●─────●─────●─────
           \         /
feature     ●───●───●
```

- Single main branch
- Feature branches for all changes
- PRs for code review
- Deploy from main

### Git Flow (Complex projects)

```
main     ─────●─────────────●─────
              │             │
release       ├─────●───────┤
              │     │       │
develop ──●───●─────●───●───●─────
           \       / \     /
feature     ●─────●   ●───●
```

- main: production code
- develop: integration branch
- feature/*: new features
- release/*: release prep
- hotfix/*: urgent fixes

### Trunk-Based Development

```
main ─────●──●──●──●──●──●──●─────
           \/ \/ \/
features   ●  ●  ●  (short-lived)
```

- All work in main
- Very short feature branches
- Feature flags for WIP
- Continuous integration

## Branch Protection

### Recommended Rules for Main Branch

```yaml
# GitHub branch protection settings
protection_rules:
  require_pull_request:
    required_approving_review_count: 1
    dismiss_stale_reviews: true
    require_code_owner_reviews: true
  require_status_checks:
    strict: true
    contexts:
      - "ci/tests"
      - "ci/lint"
  require_conversation_resolution: true
  require_signed_commits: false
  enforce_admins: true
  restrictions: null
```

## Good vs Bad Examples

### Good

```bash
# Clear purpose and ticket reference
git checkout -b feature/PROJ-123-oauth-google-login

# Descriptive bugfix
git checkout -b bugfix/PROJ-456-fix-cart-total-calculation

# Proper hotfix naming
git checkout -b hotfix/v1.2.1-security-patch
```

### Bad

```bash
# Too vague
git checkout -b fix  # Fix what?

# No type prefix
git checkout -b user-auth  # Is this a feature or fix?

# Using underscores and uppercase
git checkout -b Feature/User_Authentication  # Inconsistent style

# Too long
git checkout -b feature/PROJ-123-implement-new-user-authentication-system-with-oauth  # Too long
```

## Cleanup Commands

```bash
# Delete all merged local branches except main
git branch --merged main | grep -v "main" | xargs -n 1 git branch -d

# List branches older than 3 months
git for-each-ref --sort=-committerdate --format='%(refname:short) %(committerdate:relative)' refs/heads/

# Find branches with no remote
git branch -vv | grep ': gone]' | awk '{print $1}'
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended branch name following conventions
2. Command to create the branch
3. Suggested base branch (main, develop, etc.)
4. Any related branches that might conflict
5. Cleanup suggestions for stale branches
