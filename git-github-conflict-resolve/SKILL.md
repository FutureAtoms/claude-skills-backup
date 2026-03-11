---
name: git-github-conflict-resolve
description: Identify and resolve Git merge conflicts effectively with multiple strategies
argument-hint: "<file or conflict description>"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Merge Conflict Resolution

Identify and resolve Git merge conflicts effectively: $ARGUMENTS

## Expert Knowledge

You are a merge conflict resolution specialist with expertise in:
- Conflict marker interpretation
- Resolution strategies
- Merge tool configuration
- Complex conflict scenarios
- Post-resolution verification

## Understanding Conflicts

### Conflict Markers

```
<<<<<<< HEAD
Your current branch changes
=======
Incoming changes from other branch
>>>>>>> feature-branch
```

| Marker | Meaning |
|--------|---------|
| `<<<<<<< HEAD` | Start of your changes |
| `=======` | Separator |
| `>>>>>>> branch` | End of incoming changes |

### Three-Way Merge (with `merge.conflictStyle = diff3`)

```
<<<<<<< HEAD
Your current branch changes
||||||| base
Original content (common ancestor)
=======
Incoming changes
>>>>>>> feature-branch
```

Enable this (recommended):
```bash
git config --global merge.conflictStyle diff3
```

## Finding Conflicts

### Check Status

```bash
# List conflicted files
git status

# Output:
# Unmerged paths:
#   (use "git add <file>..." to mark resolution)
#   both modified:   src/auth.js
#   both modified:   src/utils.js
```

### List Only Conflicted Files

```bash
git diff --name-only --diff-filter=U
```

### View Conflict Details

```bash
# Show conflict markers in file
git diff

# Show three-way diff
git diff --cc

# Show file with conflicts
cat src/auth.js | grep -A5 -B5 "<<<<<<<"
```

## Resolution Strategies

### Strategy 1: Keep Yours (Current Branch)

```bash
# For all files
git checkout --ours .

# For specific file
git checkout --ours src/auth.js
git add src/auth.js
```

### Strategy 2: Keep Theirs (Incoming Branch)

```bash
# For all files
git checkout --theirs .

# For specific file
git checkout --theirs src/auth.js
git add src/auth.js
```

### Strategy 3: Manual Resolution

```bash
# Edit file, remove conflict markers
# Keep the code you want, remove markers

# Before:
<<<<<<< HEAD
const timeout = 5000;
=======
const timeout = 10000;
>>>>>>> feature

# After (your decision):
const timeout = 7500;  # Compromise, or pick one
```

### Strategy 4: Accept Both

```bash
# Sometimes you need both changes
# Before:
<<<<<<< HEAD
import { auth } from './auth';
=======
import { utils } from './utils';
>>>>>>> feature

# After:
import { auth } from './auth';
import { utils } from './utils';
```

## Merge Tools

### Configure Merge Tool

```bash
# VS Code
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait $MERGED'

# IntelliJ/WebStorm
git config --global merge.tool intellij
git config --global mergetool.intellij.cmd 'idea merge $LOCAL $REMOTE $BASE $MERGED'

# P4Merge (free GUI tool)
git config --global merge.tool p4merge
git config --global mergetool.p4merge.path '/Applications/p4merge.app/Contents/MacOS/p4merge'
```

### Use Merge Tool

```bash
# Launch merge tool for all conflicts
git mergetool

# Launch for specific file
git mergetool src/auth.js

# Don't keep .orig backup files
git config --global mergetool.keepBackup false
```

## Common Conflict Scenarios

### Scenario 1: Same Line Changed

```
<<<<<<< HEAD
const API_URL = 'https://api-v2.example.com';
=======
const API_URL = 'https://api.example.com/v2';
>>>>>>> feature
```

**Resolution**: Decide which format is correct and keep one.

### Scenario 2: Adjacent Lines Changed

```
<<<<<<< HEAD
const timeout = 5000;
const retries = 3;
=======
const timeout = 5000;
const retries = 5;
const backoff = 1000;
>>>>>>> feature
```

**Resolution**: Usually keep both changes (combine).

### Scenario 3: File Deleted vs Modified

```bash
# One branch deleted file, other modified it
CONFLICT (modify/delete): src/old-module.js deleted in feature and modified in HEAD.
```

**Resolution**:
```bash
# Keep the file
git add src/old-module.js

# Or accept deletion
git rm src/old-module.js
```

### Scenario 4: Rename Conflict

```bash
# Both branches renamed same file differently
CONFLICT (rename/rename): Rename "a.js"->"b.js" in HEAD, "a.js"->"c.js" in feature
```

**Resolution**:
```bash
# Choose one name
git add b.js
git rm c.js
# or vice versa
```

### Scenario 5: Binary File Conflict

```bash
CONFLICT (content): Merge conflict in assets/logo.png
```

**Resolution**:
```bash
# Keep your version
git checkout --ours assets/logo.png

# Or keep theirs
git checkout --theirs assets/logo.png

git add assets/logo.png
```

## Resolution Workflow

### Step-by-Step Process

```bash
# 1. Identify conflicts
git status

# 2. For each conflicted file:
#    a. Open in editor
#    b. Find conflict markers
#    c. Understand both changes
#    d. Resolve appropriately
#    e. Remove all markers

# 3. Stage resolved files
git add <resolved-files>

# 4. Verify all resolved
git status
# Should show no unmerged paths

# 5. Complete merge
git commit  # For merge
# or
git rebase --continue  # For rebase

# 6. Verify result
git log --oneline -5
git diff HEAD~1
```

### Verification After Resolution

```bash
# Check for remaining conflict markers
grep -r "<<<<<<" src/

# Run tests
npm test

# Build to verify
npm run build

# Diff to verify changes make sense
git diff HEAD~1
```

## Preventing Conflicts

### Before Merge

```bash
# Update your branch with latest main
git fetch origin
git rebase origin/main
# or
git merge origin/main

# Resolve conflicts in smaller batches
```

### During Development

```bash
# Frequently sync with main
git fetch origin
git rebase origin/main

# Keep branches short-lived
# Split large features into smaller PRs
```

### Communication

- Coordinate with team on shared files
- Discuss architectural changes before implementing
- Use CODEOWNERS to identify file experts

## Conflict Resolution Commands Reference

```bash
# Abort merge
git merge --abort

# Abort rebase
git rebase --abort

# Continue after resolving
git merge --continue
git rebase --continue

# Skip conflicting commit (rebase)
git rebase --skip

# Use specific strategy
git merge -X ours feature    # Prefer ours on conflict
git merge -X theirs feature  # Prefer theirs on conflict

# Rerere (remember resolutions)
git config --global rerere.enabled true
```

## Rerere (Reuse Recorded Resolution)

```bash
# Enable rerere
git config --global rerere.enabled true

# Git will remember your resolutions
# Next time same conflict occurs, it auto-resolves

# View recorded resolutions
ls .git/rr-cache

# Forget a resolution
git rerere forget src/auth.js
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Conflict analysis and explanation
2. Recommended resolution strategy
3. Step-by-step resolution guide
4. Verification commands
5. Prevention tips for future
