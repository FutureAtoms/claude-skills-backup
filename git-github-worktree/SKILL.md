---
name: git-github-worktree
description: Manage multiple working directories from a single repository for parallel development
argument-hint: "<branch name or action>"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Git Worktree - Parallel Development

Manage multiple working directories from a single repository: $ARGUMENTS

## Expert Knowledge

You are a Git worktree specialist with expertise in:
- Multiple checkout management
- Parallel development workflows
- Branch isolation
- Resource optimization
- CI/CD worktree patterns

## Understanding Worktrees

A worktree allows multiple working directories linked to the same repository:

```
main-repo/
├── .git/
├── src/          # Working on main
└── ...

../feature-worktree/
├── src/          # Working on feature (same repo)
└── ...

../hotfix-worktree/
├── src/          # Working on hotfix (same repo)
└── ...
```

Benefits:
- No stashing required
- No context switching overhead
- Parallel builds
- Instant branch switching

## Basic Operations

### Add Worktree

```bash
# Create worktree for existing branch
git worktree add ../feature-auth feature/auth

# Create worktree with new branch
git worktree add -b hotfix/login ../hotfix-login main

# Create worktree at specific commit
git worktree add ../review-v1 v1.0.0

# Create detached HEAD worktree
git worktree add --detach ../experiment abc1234
```

### List Worktrees

```bash
# List all worktrees
git worktree list

# Output:
# /path/to/main-repo      abc1234 [main]
# /path/to/feature-auth   def5678 [feature/auth]
# /path/to/hotfix-login   ghi9012 [hotfix/login]

# With details
git worktree list --porcelain
```

### Remove Worktree

```bash
# Remove worktree (must be clean)
git worktree remove ../feature-auth

# Force remove (even with changes)
git worktree remove --force ../feature-auth

# Clean up stale worktree references
git worktree prune
```

### Move Worktree

```bash
# Move worktree to new location
git worktree move ../feature-auth ../auth-feature
```

## Worktree Workflows

### Workflow 1: Feature + Hotfix

```bash
# Working on feature
# Suddenly need to do hotfix

# Create hotfix worktree (from main)
git worktree add -b hotfix/critical ../hotfix main

# Work on hotfix in new terminal
cd ../hotfix
# ... make fixes ...
git commit -m "fix: critical bug"
git push origin hotfix/critical

# Return to feature work
cd ../main-repo
# Feature work continues uninterrupted
```

### Workflow 2: Code Review

```bash
# Create worktree to review PR
git fetch origin
git worktree add ../review-pr-123 origin/feature-branch

# Review in separate directory
cd ../review-pr-123
npm install
npm test
# ... review code ...

# Clean up after review
cd ../main-repo
git worktree remove ../review-pr-123
```

### Workflow 3: Parallel Testing

```bash
# Create worktrees for different versions
git worktree add ../test-v1 v1.0.0
git worktree add ../test-v2 v2.0.0
git worktree add ../test-main main

# Run tests in parallel
cd ../test-v1 && npm test &
cd ../test-v2 && npm test &
cd ../test-main && npm test &
wait
```

### Workflow 4: Build Comparison

```bash
# Build current and previous version
git worktree add ../build-prev HEAD~10

# Build both
cd ../main-repo && npm run build
cd ../build-prev && npm run build

# Compare builds
diff -r ../main-repo/dist ../build-prev/dist
```

## Worktree Organization

### Directory Structure

```bash
# Option 1: Sibling directories
project/
├── main/           # Main worktree
├── feature-auth/   # Feature worktree
└── hotfix-login/   # Hotfix worktree

# Option 2: Worktrees subdirectory
project/
├── main/           # Main worktree
└── worktrees/
    ├── feature-auth/
    └── hotfix-login/

# Option 3: Bare repo with worktrees
project/
├── project.git/    # Bare repository
├── main/           # Main worktree
├── develop/        # Develop worktree
└── features/
    └── auth/       # Feature worktree
```

### Bare Repository Pattern

```bash
# Clone as bare repo
git clone --bare git@github.com:owner/repo.git project.git

# Create main worktree
cd project.git
git worktree add ../main main

# Create other worktrees as needed
git worktree add ../develop develop
git worktree add -b feature/new ../feature-new develop
```

## Common Operations

### Switch Branch in Worktree

```bash
# Navigate to worktree and switch
cd ../feature-worktree
git checkout other-feature

# Or switch from main repo
git -C ../feature-worktree checkout other-feature
```

### Fetch Across All Worktrees

```bash
# Fetch updates (works from any worktree)
git fetch origin

# All worktrees share the same Git objects
```

### Status of All Worktrees

```bash
#!/bin/bash
# check-all-worktrees.sh

for wt in $(git worktree list --porcelain | grep "^worktree" | cut -d' ' -f2); do
  echo "=== $wt ==="
  git -C "$wt" status -sb
  echo ""
done
```

## Worktree Rules

### Limitations

- Each branch can only be checked out in one worktree
- Cannot delete branch checked out in a worktree
- Worktrees share:
  - Git history/objects
  - Remote configurations
  - Hooks
- Worktrees don't share:
  - Working directory state
  - Index (staging area)
  - Untracked files

### Lock Worktree

```bash
# Prevent worktree from being pruned
git worktree lock ../important-worktree

# With reason
git worktree lock --reason "Long-running build" ../build-worktree

# Unlock
git worktree unlock ../build-worktree
```

## Troubleshooting

### "already checked out" Error

```bash
# Branch is checked out in another worktree
git worktree list  # Find which worktree has it

# Either remove that worktree or checkout different branch there
git worktree remove ../other-worktree
# or
git -C ../other-worktree checkout different-branch
```

### Stale Worktree

```bash
# If worktree directory was manually deleted
git worktree prune

# Force remove stale reference
git worktree remove --force ../deleted-worktree
```

### Worktree Corruption

```bash
# If .git file in worktree is corrupted
# Check .git file contents
cat ../worktree/.git
# Should contain: gitdir: /path/to/main/.git/worktrees/name

# Repair by removing and re-adding
git worktree remove --force ../corrupted-worktree
git worktree add ../new-worktree branch-name
```

## Best Practices

### Do

- Use consistent naming conventions
- Clean up worktrees after use
- Use for long-running tasks (builds, tests)
- Use bare repo pattern for many worktrees
- Lock worktrees during important operations

### Don't

- Create too many worktrees (memory/disk)
- Forget to clean up old worktrees
- Use for quick branch switches (checkout is faster)
- Modify same files across worktrees simultaneously

## Automation

### Git Alias

```bash
git config --global alias.feature '!f() { git worktree add "../feature-$1" -b "feature/$1" main; }; f'
git config --global alias.hotfix '!f() { git worktree add "../hotfix-$1" -b "hotfix/$1" main; }; f'

# Usage
git feature user-auth  # Creates worktree for feature/user-auth
git hotfix login-bug   # Creates worktree for hotfix/login-bug
```

### Cleanup Script

```bash
#!/bin/bash
# cleanup-worktrees.sh

# Remove worktrees for merged branches
git worktree list --porcelain | grep "^worktree" | cut -d' ' -f2 | while read wt; do
  branch=$(git -C "$wt" rev-parse --abbrev-ref HEAD)
  if git branch --merged main | grep -q "$branch"; then
    echo "Removing merged worktree: $wt ($branch)"
    git worktree remove "$wt"
  fi
done

git worktree prune
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended worktree organization
2. Commands to set up worktrees
3. Workflow for the specific use case
4. Cleanup instructions
5. Automation suggestions
