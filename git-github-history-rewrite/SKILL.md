---
name: git-github-history-rewrite
description: Safely edit Git history with interactive rebase, filter-repo, and proper precautions
argument-hint: "<commits to edit or action>"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# History Rewrite

Safely edit Git history with proper precautions: $ARGUMENTS

## Expert Knowledge

You are a Git history specialist with expertise in:
- Interactive rebase operations
- Filter-branch and filter-repo
- Commit message editing
- Author/committer changes
- Safe history rewriting practices

## Critical Safety Rules

1. **NEVER rewrite history on shared branches** (main, develop, etc.)
2. **Create a backup branch** before rewriting
3. **Communicate with team** if rewriting pushed branches
4. **Force push only to YOUR branches**

```bash
# ALWAYS create backup first
git branch backup-$(date +%Y%m%d) HEAD
```

## History Rewrite Methods

### Method Comparison

| Method | Use Case | Scope |
|--------|----------|-------|
| `commit --amend` | Last commit only | Single commit |
| `rebase -i` | Recent commits | Multiple commits |
| `filter-branch` | All history | Entire repository |
| `git-filter-repo` | All history | Entire repository (recommended) |

## Interactive Rebase (Common Operations)

### Start Interactive Rebase

```bash
# Last N commits
git rebase -i HEAD~5

# All commits since branch point
git rebase -i main

# All commits (CAREFUL)
git rebase -i --root
```

### Rebase Commands

```
pick   abc1234 Keep this commit as-is
reword def5678 Edit commit message
edit   ghi9012 Stop and amend this commit
squash jkl3456 Combine with previous commit
fixup  mno7890 Combine, discard message
drop   pqr1234 Delete this commit
exec   npm test Run command
break           Stop here for editing
```

### Squash Commits

```bash
# Combine last 3 commits
git rebase -i HEAD~3

# In editor, mark commits to squash:
# pick abc1234 First commit
# squash def5678 Second commit
# squash ghi9012 Third commit

# Edit combined message when prompted
```

### Reorder Commits

```bash
git rebase -i HEAD~5

# Simply reorder lines in editor:
# pick ghi9012 Third commit (was 3rd)
# pick abc1234 First commit (was 1st)
# pick def5678 Second commit (was 2nd)
```

### Drop Commits

```bash
git rebase -i HEAD~5

# Delete line or change to 'drop':
# pick abc1234 Keep
# drop def5678 Remove this
# pick ghi9012 Keep
```

### Edit Commit Content

```bash
git rebase -i HEAD~3

# Mark commit with 'edit':
# edit abc1234 Edit this commit

# Rebase will pause at that commit
# Make your changes
git add <files>
git commit --amend

# Continue rebase
git rebase --continue
```

## Amend Operations

### Amend Last Commit

```bash
# Change message only
git commit --amend -m "New message"

# Change message in editor
git commit --amend

# Add forgotten files
git add forgotten-file.js
git commit --amend --no-edit

# Change author
git commit --amend --author="Name <email@example.com>"
```

### Amend Older Commit

```bash
# Use rebase with 'edit'
git rebase -i HEAD~5
# Mark target commit with 'edit'

# After rebase stops:
git add <changes>
git commit --amend
git rebase --continue
```

## Filter-repo (Recommended for Large Changes)

### Installation

```bash
# macOS
brew install git-filter-repo

# pip
pip install git-filter-repo
```

### Common Operations

```bash
# Remove file from all history
git filter-repo --path secrets.json --invert-paths

# Remove directory from all history
git filter-repo --path node_modules/ --invert-paths

# Change author email
git filter-repo --email-callback '
  return email.replace(b"old@example.com", b"new@example.com")
'

# Remove large files
git filter-repo --strip-blobs-bigger-than 10M
```

### Rewrite All Commits

```bash
# Change author name/email
git filter-repo --name-callback '
  if name == b"Old Name":
    return b"New Name"
  return name
'

# Add signature to all commits
git filter-repo --message-callback '
  return message + b"\n\nSigned-off-by: Name <email@example.com>"
'
```

## Specific Rewrite Scenarios

### Remove Sensitive Data

```bash
# Create backup
git branch backup-before-filter

# Remove file from history
git filter-repo --path secrets.env --invert-paths --force

# Or using BFG (alternative tool)
bfg --delete-files secrets.env

# Clean up
git reflog expire --expire=now --all
git gc --prune=now
```

### Change Commit Author

```bash
# Single commit (last)
git commit --amend --author="Name <email@example.com>"

# Specific commit
git rebase -i abc1234^
# Mark with 'edit', then:
git commit --amend --author="Name <email@example.com>"
git rebase --continue

# All commits by old author
git filter-repo --commit-callback '
  if commit.author_email == b"old@example.com":
    commit.author_email = b"new@example.com"
    commit.author_name = b"New Name"
'
```

### Split a Commit

```bash
git rebase -i HEAD~3
# Mark commit with 'edit'

# Reset but keep changes
git reset HEAD~1

# Create multiple commits
git add file1.js
git commit -m "feat: first part"

git add file2.js
git commit -m "feat: second part"

git rebase --continue
```

### Combine Non-Adjacent Commits

```bash
git rebase -i HEAD~5

# Reorder commits to be adjacent first:
# pick abc1234 First commit
# pick jkl3456 Related commit (moved up)
# squash ...
# pick def5678 Other commit
```

## After Rewriting

### Force Push (Your Branch Only)

```bash
# Use force-with-lease (safer)
git push --force-with-lease origin feature-branch

# Never use regular --force on shared branches
```

### Update Team Members

```bash
# Team members need to:
git fetch origin
git reset --hard origin/feature-branch
# or
git checkout feature-branch
git rebase origin/feature-branch
```

## Recovery from Bad Rewrite

```bash
# Find pre-rewrite state in reflog
git reflog

# Reset to before rewrite
git reset --hard HEAD@{5}  # Or appropriate reflog entry

# Or use backup branch
git reset --hard backup-before-filter
```

## Rewrite Checklist

### Before Rewriting

- [ ] Create backup branch
- [ ] Confirm branch is not shared OR team is notified
- [ ] Document what you're changing and why
- [ ] Stash any uncommitted changes

### During Rewriting

- [ ] Take your time with interactive rebase
- [ ] Test after complex rewrites
- [ ] Use --abort if unsure

### After Rewriting

- [ ] Verify history looks correct: `git log --oneline`
- [ ] Verify content is correct: `git diff backup-branch`
- [ ] Run tests
- [ ] Force push if pushing
- [ ] Notify team members
- [ ] Delete backup branch after confirming

## Deliverables

For: $ARGUMENTS

Provide:
1. Safety assessment for the operation
2. Backup commands
3. Step-by-step rewrite instructions
4. Verification steps
5. Recovery plan if needed
