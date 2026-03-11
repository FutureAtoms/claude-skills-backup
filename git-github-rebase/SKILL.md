---
name: git-github-rebase
description: Perform safe rebasing operations for history cleanup
argument-hint: "<branch or commit range to rebase>"
allowed-tools: Read, Grep, Glob, Bash(git status, git diff, git add, git commit, git log, gh pr view, gh pr diff)
---

# Interactive Rebase

Perform safe rebasing operations for history cleanup: $ARGUMENTS

## Expert Knowledge

You are a Git rebase specialist with expertise in:
- Interactive rebase operations
- Commit squashing and fixup
- History rewriting safety
- Conflict resolution during rebase
- Preserving merge commits

## Rebase vs Merge

| Aspect | Rebase | Merge |
|--------|--------|-------|
| History | Linear, clean | Non-linear, preserves branches |
| Commits | Rewrites commit hashes | Preserves original commits |
| Collaboration | Risky on shared branches | Safe for shared branches |
| Conflicts | Resolved per commit | Resolved once |

## The Golden Rule

**NEVER rebase commits that have been pushed to a shared branch.**

Rebasing rewrites history, which can cause serious problems for collaborators.

## Basic Rebase Operations

### Rebase onto Main

```bash
# Update your feature branch with latest main
git checkout feature/user-auth
git rebase main

# Visual:
# Before:
# main:    A─B─C─D
# feature:     └─E─F─G

# After:
# main:    A─B─C─D
# feature:           └─E'─F'─G'
```

### Interactive Rebase

```bash
# Rebase last N commits interactively
git rebase -i HEAD~5

# Rebase all commits since main
git rebase -i main
```

## Interactive Rebase Commands

When you run `git rebase -i`, you'll see:

```
pick abc1234 feat: add login form
pick def5678 fix: correct validation
pick ghi9012 wip: debugging
pick jkl3456 fix: typo
pick mno7890 feat: add logout

# Commands:
# p, pick   = use commit
# r, reword = use commit, but edit message
# e, edit   = use commit, but stop for amending
# s, squash = use commit, but meld into previous
# f, fixup  = like squash, but discard message
# d, drop   = remove commit
# x, exec   = run command
# b, break  = stop here (continue later with 'git rebase --continue')
```

### Common Operations

#### Squash Commits

```bash
# Original:
pick abc1234 feat: add login form
pick def5678 fix: correct validation
pick ghi9012 wip: debugging

# Change to:
pick abc1234 feat: add login form
squash def5678 fix: correct validation
squash ghi9012 wip: debugging

# Result: Single commit with combined message
```

#### Fixup (Squash without message)

```bash
# Original:
pick abc1234 feat: add login form
pick def5678 fix: typo in login

# Change to:
pick abc1234 feat: add login form
fixup def5678 fix: typo in login

# Result: Single commit with first message only
```

#### Reorder Commits

```bash
# Original:
pick abc1234 feat: add login
pick def5678 feat: add logout
pick ghi9012 fix: login validation

# Change to:
pick abc1234 feat: add login
pick ghi9012 fix: login validation
pick def5678 feat: add logout
```

#### Reword Commit Message

```bash
pick abc1234 feat: add login form
reword def5678 bad commit message  # Will prompt to edit

# After save, you'll be prompted to edit the message
```

#### Drop Commits

```bash
# Original:
pick abc1234 feat: add login
pick def5678 wip: debugging (accidental commit)
pick ghi9012 feat: add logout

# Change to:
pick abc1234 feat: add login
drop def5678 wip: debugging
pick ghi9012 feat: add logout
```

## Autosquash Workflow

### Mark Fixup Commits

```bash
# Create a fixup commit for abc1234
git commit --fixup=abc1234

# Create a squash commit
git commit --squash=abc1234

# Then autosquash during rebase
git rebase -i --autosquash main
```

### Automatic Reordering

```bash
# Your commits:
# abc1234 feat: add login
# def5678 feat: add logout
# ghi9012 fixup! feat: add login  # Marked as fixup

# After --autosquash:
# pick abc1234 feat: add login
# fixup ghi9012 fixup! feat: add login
# pick def5678 feat: add logout
```

## Handling Conflicts

### During Rebase

```bash
# If conflict occurs:
# 1. Fix the conflicts in files
# 2. Stage resolved files
git add <resolved-files>

# 3. Continue rebase
git rebase --continue

# Or skip this commit
git rebase --skip

# Or abort entire rebase
git rebase --abort
```

### Conflict Prevention

```bash
# Update with main before rebasing
git checkout main
git pull
git checkout feature/branch
git rebase main
```

## Safety Checks

### Before Rebasing

```bash
# 1. Check if branch is shared
git branch -r --contains HEAD  # If results, DON'T rebase

# 2. Create backup branch
git branch backup/feature-branch

# 3. Ensure clean working directory
git status

# 4. Stash if needed
git stash
```

### After Rebasing

```bash
# Compare with backup
git diff backup/feature-branch

# Verify commit count
git log --oneline main..HEAD

# Run tests
npm test
```

## Good vs Bad Examples

### Good

```bash
# Squash WIP commits before PR
git rebase -i main
# Change WIP commits to fixup

# Reword unclear commit message
git rebase -i HEAD~3
# Change 'pick' to 'reword' for target commit

# Clean up feature branch history
git rebase -i main --autosquash
```

### Bad

```bash
# Rebasing shared branch
git checkout main
git rebase feature  # NEVER do this

# Force pushing rebased shared branch
git push --force origin shared-branch  # Dangerous!

# Rebasing without backup
git rebase -i HEAD~20  # No safety net
```

## Recovery from Bad Rebase

```bash
# Use reflog to find pre-rebase state
git reflog
# abc1234 HEAD@{0}: rebase finished
# def5678 HEAD@{1}: rebase: checkout main
# ghi9012 HEAD@{2}: commit: your last commit  # <-- Before rebase

# Reset to pre-rebase state
git reset --hard ghi9012
```

## Preserve Merge Commits

```bash
# Keep merge commits during rebase
git rebase -i --rebase-merges main
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Safety assessment (is rebase appropriate?)
2. Recommended rebase strategy
3. Interactive rebase instructions
4. Expected result preview
5. Recovery plan if issues occur
