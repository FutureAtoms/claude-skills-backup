---
name: git-github-merge
description: Perform Git merge operations with appropriate strategy selection
argument-hint: "<branch to merge or merge description>"
allowed-tools: Read, Grep, Glob, Bash(git status, git diff, git add, git commit, git log, gh pr view, gh pr diff)
---

# Merge Strategy

Perform Git merge operations with appropriate strategy selection: $ARGUMENTS

## Expert Knowledge

You are a Git merge specialist with expertise in:
- Merge strategies and their use cases
- Conflict detection and preview
- Fast-forward vs merge commits
- Merge commit message conventions
- Safe merge practices

## Merge Strategies

### Strategy Comparison

| Strategy | Use Case | History | Command |
|----------|----------|---------|---------|
| Fast-forward | Linear history, clean branches | Linear | `--ff-only` |
| Merge commit | Preserve branch history | Non-linear | `--no-ff` |
| Squash | Combine commits into one | Linear | `--squash` |
| Rebase | Rewrite history for linear | Linear | `git rebase` |

### Fast-Forward Merge

```bash
# Only merge if fast-forward is possible
git merge --ff-only feature/user-auth

# Visual representation
# Before:
# main:    A─B─C
# feature:       D─E─F

# After (fast-forward):
# main:    A─B─C─D─E─F
```

**Use when:**
- Branch has no diverged commits
- Want linear history
- Small, simple changes

### Merge Commit (No Fast-Forward)

```bash
# Always create merge commit
git merge --no-ff feature/user-auth

# Visual representation
# Before:
# main:    A─B─C
# feature:     └─D─E─F

# After:
# main:    A─B─C───────M
# feature:     └─D─E─F─┘
```

**Use when:**
- Want to preserve branch history
- Feature represents logical unit
- Team uses PR-based workflow

### Squash Merge

```bash
# Combine all commits into one
git merge --squash feature/user-auth
git commit -m "feat(auth): add user authentication"

# Visual representation
# Before:
# main:    A─B─C
# feature:     └─D─E─F (3 commits)

# After:
# main:    A─B─C─S (single squashed commit)
```

**Use when:**
- Branch has messy commit history
- Want clean main branch history
- Commits don't need individual preservation

## Pre-Merge Checklist

### 1. Update Your Branches

```bash
# Update main branch
git checkout main
git pull origin main

# Update feature branch with latest main
git checkout feature/user-auth
git merge main  # or git rebase main
```

### 2. Preview Changes

```bash
# See what will be merged
git log main..feature/user-auth --oneline

# Preview merge conflicts
git merge --no-commit --no-ff feature/user-auth
git diff --cached
git merge --abort  # Cancel preview
```

### 3. Check for Conflicts

```bash
# Dry run to check for conflicts
git merge --no-commit --no-ff feature/user-auth
git status  # Check for conflicts
git merge --abort  # If issues found
```

### 4. Verify Tests Pass

```bash
# Run tests on the feature branch
git checkout feature/user-auth
npm test  # or your test command
```

## Merge Commands

### Basic Merge

```bash
# Merge feature into main
git checkout main
git merge feature/user-auth
```

### With Custom Message

```bash
git merge feature/user-auth -m "Merge feature/user-auth: Add OAuth support

- Implements Google OAuth
- Adds session management
- Includes unit tests

Closes #123"
```

### Abort Merge

```bash
# Cancel merge in progress
git merge --abort
```

### Continue After Resolving Conflicts

```bash
# After fixing conflicts
git add <resolved-files>
git merge --continue
# or
git commit
```

## Merge Commit Message Format

```
Merge <branch> into <target>: <summary>

<detailed description>

- Key change 1
- Key change 2
- Key change 3

Closes #<issue-number>
```

### Example

```
Merge feature/PROJ-123-user-auth into main: Add OAuth authentication

Implements OAuth 2.0 authentication with multiple providers.

- Add Google OAuth provider
- Add GitHub OAuth provider
- Implement session management
- Add unit and integration tests

Closes #123
```

## Conflict Resolution Strategy

### When Conflicts Occur

```bash
# Check conflicted files
git status

# View conflict details
git diff

# Use merge tool
git mergetool

# Manual resolution
# Edit files, remove conflict markers, then:
git add <resolved-files>
git commit
```

### Conflict Markers

```
<<<<<<< HEAD
Your current changes
=======
Incoming changes
>>>>>>> feature/user-auth
```

## Safe Merge Workflow

```bash
# 1. Ensure clean working directory
git status

# 2. Update main
git checkout main
git pull origin main

# 3. Preview merge
git merge --no-commit --no-ff feature/user-auth

# 4. Review changes
git diff --cached
git status

# 5. If looks good, commit
git commit

# 6. If issues, abort and fix
git merge --abort
```

## Good vs Bad Examples

### Good

```bash
# Clear merge with message
git merge --no-ff feature/PROJ-123-auth -m "Merge feature/PROJ-123-auth: OAuth implementation"

# Squash merge for clean history
git merge --squash feature/wip-experiments
git commit -m "feat: add experimental features"
```

### Bad

```bash
# Merge without updating main first
git merge feature/old-branch  # May cause unnecessary conflicts

# Force merge ignoring conflicts
git merge -X theirs feature/risky  # May lose important changes

# Merge dirty working directory
git merge feature/auth  # When you have uncommitted changes
```

## Branch Cleanup After Merge

```bash
# Delete local branch
git branch -d feature/user-auth

# Delete remote branch
git push origin --delete feature/user-auth

# Clean up tracking references
git fetch --prune
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended merge strategy with rationale
2. Pre-merge conflict analysis
3. Exact commands to execute
4. Suggested merge commit message
5. Post-merge cleanup commands
