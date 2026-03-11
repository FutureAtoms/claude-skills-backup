---
name: git-github-merge-pr
description: Safely merge a pull request with appropriate method selection
argument-hint: "<PR number>"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git status, git diff, git add, git commit, git log, gh pr view, gh pr diff)
---

# Merge Pull Request

Safely merge a pull request with appropriate method selection: $ARGUMENTS

## Expert Knowledge

You are a PR merging specialist with expertise in:
- Merge method selection
- Pre-merge validation
- Branch protection compliance
- Post-merge cleanup
- Release coordination

## Pre-Merge Checklist

### Required Checks

- [ ] All CI checks passing
- [ ] Required reviewers approved
- [ ] No merge conflicts
- [ ] Branch is up-to-date with base
- [ ] No blocking review comments
- [ ] Linked issues referenced

### Recommended Checks

- [ ] PR description is complete
- [ ] Tests cover new code
- [ ] Documentation updated
- [ ] No console.log/debug code
- [ ] No TODO comments for this PR
- [ ] Changelog updated (if applicable)

## Merge Methods

### Comparison

| Method | History | Commits | Best For |
|--------|---------|---------|----------|
| Merge commit | Non-linear | Preserved | Feature branches, audit trail |
| Squash | Linear | Combined | Messy branches, clean history |
| Rebase | Linear | Preserved | Small PRs, linear history |

### Merge Commit

```bash
gh pr merge <PR-number> --merge

# Creates:
# main: A─B─C─────M
#            \   /
# feature:    D─E
```

**Use when:**
- Want to preserve full branch history
- Feature represents logical unit of work
- Need clear audit trail
- Team prefers explicit merge points

### Squash and Merge

```bash
gh pr merge <PR-number> --squash

# Creates:
# main: A─B─C─S  (S = squashed D+E)
#
# feature: D─E (commits combined)
```

**Use when:**
- Branch has messy commit history
- Many "WIP" or "fixup" commits
- Want clean, linear main branch
- Each PR = one commit in main

### Rebase and Merge

```bash
gh pr merge <PR-number> --rebase

# Creates:
# main: A─B─C─D'─E'  (rebased commits)
#
# Original feature: D─E
```

**Use when:**
- Want linear history
- Want to preserve individual commits
- Commits are already clean and meaningful
- Small PR with few commits

## GitHub CLI Commands

### Check PR Status

```bash
# View PR details
gh pr view <PR-number>

# Check merge status
gh pr checks <PR-number>

# View reviews
gh pr view <PR-number> --json reviews --jq '.reviews[].state'
```

### Merge PR

```bash
# Merge commit (default)
gh pr merge <PR-number> --merge

# Squash and merge
gh pr merge <PR-number> --squash

# Rebase and merge
gh pr merge <PR-number> --rebase

# With custom commit title (squash)
gh pr merge <PR-number> --squash --subject "feat(auth): add OAuth login (#123)"

# With custom commit body
gh pr merge <PR-number> --squash --body "$(cat <<'EOF'
Implements OAuth 2.0 authentication.

- Add Google OAuth provider
- Add session management
- Add comprehensive tests

Closes #123
EOF
)"

# Delete branch after merge
gh pr merge <PR-number> --squash --delete-branch

# Auto-merge when checks pass
gh pr merge <PR-number> --auto --squash
```

### Auto-Merge Setup

```bash
# Enable auto-merge (merges when all requirements met)
gh pr merge <PR-number> --auto --squash

# Disable auto-merge
gh pr merge <PR-number> --disable-auto
```

## Merge Validation

### Update Branch First

```bash
# Check if branch needs update
gh pr view <PR-number> --json mergeable,mergeStateStatus

# Update branch with base
gh pr update-branch <PR-number>

# Or via git
git checkout feature/branch
git fetch origin main
git merge origin/main
git push
```

### Resolve Conflicts

```bash
# Checkout PR locally
gh pr checkout <PR-number>

# Merge main
git merge main

# Resolve conflicts, then
git add .
git commit
git push

# Or abort if needed
git merge --abort
```

### Verify CI Status

```bash
# List all checks
gh pr checks <PR-number>

# Wait for checks to complete
gh pr checks <PR-number> --watch

# Re-run failed checks
gh run rerun <run-id>
```

## Merge Commit Message Format

### For Squash Merge

```
<type>(<scope>): <description> (#PR)

<body>

<footer>
```

Example:

```
feat(auth): add OAuth 2.0 authentication (#123)

Implements OAuth authentication with multiple providers.

- Add Google OAuth provider
- Add GitHub OAuth provider
- Implement session management
- Add unit and integration tests

Closes #100
Co-authored-by: Developer <dev@example.com>
```

### For Merge Commit

```
Merge pull request #123 from user/feature-branch

feat(auth): add OAuth 2.0 authentication
```

## Post-Merge Actions

### Delete Feature Branch

```bash
# Delete remote branch
gh pr merge <PR-number> --delete-branch

# Or manually
git push origin --delete feature/branch

# Delete local branch
git branch -d feature/branch

# Clean up remote references
git fetch --prune
```

### Close Related Issues

```bash
# If not auto-closed by "Closes #X"
gh issue close <issue-number>

# Add comment
gh issue comment <issue-number> --body "Fixed in PR #123"
```

### Update Local Repository

```bash
# Switch to main and pull
git checkout main
git pull origin main

# Clean up merged branches
git branch --merged main | grep -v "main" | xargs -n 1 git branch -d
```

### Deploy (if applicable)

```bash
# Trigger deployment workflow
gh workflow run deploy.yml --ref main

# Check deployment status
gh run list --workflow=deploy.yml
```

## Handling Merge Issues

### Merge Blocked by Checks

```bash
# Check which checks failed
gh pr checks <PR-number>

# View run logs
gh run view <run-id> --log

# Re-run failed checks
gh run rerun <run-id>
```

### Merge Blocked by Reviews

```bash
# Check review status
gh pr view <PR-number> --json reviews

# Re-request review
gh pr edit <PR-number> --add-reviewer <username>
```

### Merge Conflicts

```bash
# Update branch
gh pr update-branch <PR-number>

# Or resolve locally
gh pr checkout <PR-number>
git merge main
# ... resolve conflicts ...
git push
```

## Good vs Bad Practices

### Good

```bash
# Use squash for clean history
gh pr merge 123 --squash --subject "feat(auth): add OAuth (#123)" --delete-branch

# Enable auto-merge for approved PRs
gh pr merge 123 --auto --squash

# Verify checks before merging
gh pr checks 123 && gh pr merge 123 --squash
```

### Bad

```bash
# Merge without checking status
gh pr merge 123  # What if checks are failing?

# Force merge bypassing protections
gh pr merge 123 --admin  # Bypasses branch protection

# Leaving branches undeleted
gh pr merge 123  # Branch stays around cluttering repo
```

## Merge Strategy by Project Type

| Project Type | Recommended | Rationale |
|--------------|-------------|-----------|
| Open source | Squash | Clean history, one commit per contribution |
| Enterprise | Merge commit | Audit trail, compliance |
| Fast-moving startup | Squash | Speed, clean main |
| Monorepo | Squash | Prevent history bloat |
| Library | Merge commit | Preserve detailed history |

## Deliverables

For: $ARGUMENTS

Provide:
1. Pre-merge checklist verification
2. Recommended merge method with rationale
3. Merge commit message
4. Commands to execute merge
5. Post-merge cleanup commands
