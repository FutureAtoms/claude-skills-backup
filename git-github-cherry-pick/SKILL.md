---
name: git-github-cherry-pick
description: Selectively apply commits from one branch to another with conflict handling
argument-hint: "<commit SHA or branch>"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Git Cherry-Pick

Selectively apply commits from one branch to another: $ARGUMENTS

## Expert Knowledge

You are a Git cherry-pick specialist with expertise in:
- Selective commit application
- Conflict resolution during cherry-pick
- Range cherry-picking
- Preserving commit metadata
- Cherry-pick strategies

## Cherry-Pick Basics

```
Source:  A---B---C---D---E  (feature)
                    ↓
Target:  X---Y---Z---D'     (main)

D' is a copy of D with new hash
```

## Basic Operations

### Single Commit

```bash
# Cherry-pick a single commit
git cherry-pick abc1234

# Cherry-pick the tip of a branch
git cherry-pick feature-branch
```

### Multiple Commits

```bash
# Cherry-pick multiple specific commits
git cherry-pick abc1234 def5678 ghi9012

# Cherry-pick range (exclusive start)
git cherry-pick abc1234..ghi9012  # Excludes abc1234

# Cherry-pick range (inclusive)
git cherry-pick abc1234^..ghi9012  # Includes abc1234
```

### Without Committing

```bash
# Apply changes but don't commit (stage only)
git cherry-pick --no-commit abc1234
git cherry-pick -n abc1234

# Useful for:
# - Combining multiple cherry-picks into one commit
# - Reviewing changes before committing
# - Modifying changes before committing
```

## Cherry-Pick Options

| Option | Effect |
|--------|--------|
| `-n, --no-commit` | Apply changes but don't commit |
| `-e, --edit` | Edit commit message |
| `-x` | Append "(cherry picked from commit...)" |
| `--signoff` | Add Signed-off-by line |
| `-m <parent>` | For merge commits, specify parent |
| `--strategy=<s>` | Use specific merge strategy |
| `--allow-empty` | Allow empty commits |

## Handling Conflicts

### When Conflict Occurs

```bash
# Cherry-pick with conflict
git cherry-pick abc1234
# CONFLICT (content): Merge conflict in file.js

# Check status
git status

# Options:
# 1. Resolve and continue
# 2. Skip this commit
# 3. Abort cherry-pick
```

### Resolve and Continue

```bash
# Edit conflicted files
# Remove conflict markers
# <<<<<<< HEAD
# your changes
# =======
# cherry-picked changes
# >>>>>>> abc1234

# Stage resolved files
git add file.js

# Continue cherry-pick
git cherry-pick --continue
```

### Skip Commit

```bash
# Skip current commit, continue with next
git cherry-pick --skip
```

### Abort Cherry-Pick

```bash
# Abort entire cherry-pick operation
git cherry-pick --abort
```

## Cherry-Pick Strategies

### Strategy 1: Backport Bug Fix

```bash
# On main branch, find the bug fix commit
git log --oneline --grep="fix: login bug"
# abc1234 fix: login bug

# Switch to release branch
git checkout release/1.0

# Cherry-pick the fix
git cherry-pick -x abc1234
# -x adds reference to original commit
```

### Strategy 2: Selective Feature Port

```bash
# List commits in feature branch
git log main..feature --oneline

# Cherry-pick only the commits you want
git checkout main
git cherry-pick def5678 jkl3456  # Skip abc1234
```

### Strategy 3: Cherry-Pick from PR

```bash
# Get commits from a PR
gh pr view 123 --json commits --jq '.commits[].oid'

# Cherry-pick specific commits
git cherry-pick abc1234 def5678
```

### Strategy 4: Create Clean Feature

```bash
# Instead of merging messy branch, cherry-pick clean commits
git checkout main
git checkout -b feature-clean

# Cherry-pick only meaningful commits
git cherry-pick abc1234  # Main feature
git cherry-pick def5678  # Tests
# Skip: "wip", "fix typo", "oops" commits
```

## Cherry-Pick Merge Commits

Merge commits have multiple parents. You must specify which parent's changes to apply.

```bash
# View merge commit parents
git show abc1234 --format="%P"
# Shows: parent1 parent2

# Cherry-pick changes from first parent perspective
git cherry-pick -m 1 abc1234

# Cherry-pick changes from second parent perspective
git cherry-pick -m 2 abc1234
```

**Parent Selection**:
- `-m 1`: Changes from feature branch (usually what you want)
- `-m 2`: Changes from target branch perspective

## Interactive Cherry-Pick

### With Rebase

```bash
# Interactive selection using rebase
git rebase -i --onto main feature~5 feature

# In editor, pick the commits you want
# pick abc1234 good commit
# drop def5678 skip this one
# pick ghi9012 another good one
```

### Review Before Applying

```bash
# See what will be cherry-picked
git log abc1234 -1 --stat

# Diff the commit
git show abc1234

# Dry run (sort of)
git cherry-pick -n abc1234
git diff --cached  # Review staged changes
git reset HEAD     # Undo if not wanted
```

## Best Practices

### Do

- Use `-x` for backports (tracks origin)
- Test after cherry-picking
- Cherry-pick from oldest to newest
- Document cherry-picks in commit messages
- Use `--signoff` for compliance

### Don't

- Cherry-pick to/from shared branches without coordination
- Cherry-pick the same commit multiple times
- Cherry-pick without understanding the changes
- Create long chains of cherry-picks (consider merge instead)

## Finding Commits to Cherry-Pick

### By Message

```bash
git log --oneline --grep="fix:" main..feature
```

### By Author

```bash
git log --oneline --author="developer@example.com" main..feature
```

### By File

```bash
git log --oneline -- src/auth.js main..feature
```

### By Date

```bash
git log --oneline --since="2024-01-01" --until="2024-01-31" feature
```

## Cherry-Pick Tracking

### Mark Cherry-Picked Commits

```bash
# Use -x to track source
git cherry-pick -x abc1234

# Commit message will include:
# (cherry picked from commit abc1234)
```

### Find If Already Cherry-Picked

```bash
# Compare branches for equivalent commits
git cherry main feature

# Output:
# + abc1234  # Not in main
# - def5678  # Already in main (cherry-picked)
```

## Common Issues

### "bad object" Error

```bash
# Commit doesn't exist
git fetch origin  # Fetch latest
git cherry-pick abc1234
```

### Empty Cherry-Pick

```bash
# Changes already exist
git cherry-pick --allow-empty abc1234
# or
git cherry-pick --skip
```

### Duplicate Changes

```bash
# Commit was already cherry-picked
# Git may auto-skip or conflict
# Check with:
git cherry main feature
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Commits to cherry-pick identified
2. Cherry-pick strategy recommendation
3. Exact commands to execute
4. Conflict handling guidance
5. Verification steps
