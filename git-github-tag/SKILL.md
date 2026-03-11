---
name: git-github-tag
description: Create and manage Git tags for releases
argument-hint: "<version to tag>"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Git Tagging

Create and manage Git tags for releases: $ARGUMENTS

## Expert Knowledge

You are a Git tagging specialist with expertise in:
- Lightweight vs annotated tags
- Tag naming conventions
- Tag signing with GPG
- Tag management and cleanup
- Release tagging workflows

## Tag Types

### Lightweight Tags

```bash
# Simple pointer to a commit
git tag v1.0.0

# Tag specific commit
git tag v1.0.0 abc1234
```

**Use for**: Temporary, local markers

### Annotated Tags (Recommended)

```bash
# Contains metadata (tagger, date, message)
git tag -a v1.0.0 -m "Release version 1.0.0"

# Tag specific commit
git tag -a v1.0.0 abc1234 -m "Release version 1.0.0"
```

**Use for**: Releases, important milestones

### Signed Tags

```bash
# GPG signed tag
git tag -s v1.0.0 -m "Signed release v1.0.0"

# Verify signed tag
git tag -v v1.0.0
```

**Use for**: Security-critical releases, verified releases

## Tag Naming Conventions

### Semantic Version Tags

```
v{MAJOR}.{MINOR}.{PATCH}

Examples:
- v1.0.0
- v2.1.3
- v0.9.0
```

### Pre-Release Tags

```
v{VERSION}-{STAGE}.{NUMBER}

Examples:
- v1.0.0-alpha.1
- v1.0.0-beta.2
- v1.0.0-rc.1
```

### Other Conventions

| Pattern | Use Case | Example |
|---------|----------|---------|
| `v{version}` | Standard releases | `v1.0.0` |
| `{version}` | Some projects | `1.0.0` |
| `release-{version}` | Explicit release | `release-1.0.0` |
| `{product}-v{version}` | Multi-product | `api-v1.0.0` |

## Tag Commands

### Create Tags

```bash
# Annotated tag (recommended)
git tag -a v1.0.0 -m "Release v1.0.0"

# With detailed message
git tag -a v1.0.0 -m "$(cat <<'EOF'
Release v1.0.0

Major features:
- OAuth authentication
- New dashboard UI
- Performance improvements

Breaking changes:
- API v1 deprecated
EOF
)"

# Tag past commit
git tag -a v1.0.0 abc1234 -m "Release v1.0.0"

# Lightweight tag
git tag v1.0.0-test
```

### List Tags

```bash
# List all tags
git tag

# List with pattern
git tag -l "v1.*"

# List with messages
git tag -n

# List with full messages
git tag -n99

# Sort by version
git tag -l --sort=-version:refname

# Sort by date
git tag -l --sort=-creatordate
```

### View Tag Details

```bash
# Show tag info
git show v1.0.0

# Show tag commit
git rev-parse v1.0.0

# Show tag message only
git tag -l -n1 v1.0.0
```

### Delete Tags

```bash
# Delete local tag
git tag -d v1.0.0

# Delete remote tag
git push origin --delete v1.0.0
# or
git push origin :refs/tags/v1.0.0
```

### Push Tags

```bash
# Push single tag
git push origin v1.0.0

# Push all tags
git push origin --tags

# Push only annotated tags
git push origin --follow-tags
```

### Rename Tags

```bash
# Create new tag pointing to old tag
git tag new-tag old-tag

# Delete old tag
git tag -d old-tag
git push origin :refs/tags/old-tag

# Push new tag
git push origin new-tag
```

## GPG Signing

### Setup

```bash
# List GPG keys
gpg --list-secret-keys --keyid-format=long

# Configure Git to use key
git config user.signingkey YOUR_KEY_ID

# Enable signing by default
git config tag.gpgSign true
```

### Sign Tags

```bash
# Create signed tag
git tag -s v1.0.0 -m "Signed release v1.0.0"

# Verify signature
git tag -v v1.0.0
```

## Tag Workflows

### Release Tagging

```bash
# 1. Ensure on correct commit
git checkout main
git pull

# 2. Verify commit is ready
git log -1
npm test

# 3. Create annotated tag
git tag -a v1.0.0 -m "Release v1.0.0"

# 4. Push tag
git push origin v1.0.0

# 5. Create GitHub release
gh release create v1.0.0 --title "v1.0.0" --generate-notes
```

### Pre-Release Tagging

```bash
# Alpha release
git tag -a v1.0.0-alpha.1 -m "Alpha release for testing"

# After testing, beta
git tag -a v1.0.0-beta.1 -m "Beta release"

# Release candidate
git tag -a v1.0.0-rc.1 -m "Release candidate 1"

# Final release
git tag -a v1.0.0 -m "Stable release v1.0.0"
```

### Hotfix Tagging

```bash
# From release tag, create hotfix branch
git checkout -b hotfix/v1.0.1 v1.0.0

# Make fix
git commit -m "fix: critical bug"

# Tag hotfix
git tag -a v1.0.1 -m "Hotfix release v1.0.1"

# Push
git push origin hotfix/v1.0.1
git push origin v1.0.1
```

## Tag Best Practices

### Do

- Use annotated tags for releases
- Include meaningful messages
- Follow consistent naming conventions
- Sign tags for security-critical releases
- Push tags explicitly (not with `--tags` always)

### Don't

- Move/update existing tags
- Delete tags that others might reference
- Use lightweight tags for releases
- Create tags without testing
- Forget to push tags

## Tag vs Branch for Releases

| Aspect | Tag | Branch |
|--------|-----|--------|
| Immutable | Yes | No |
| Purpose | Mark point in time | Ongoing development |
| Use for | Releases, milestones | Features, fixes |
| Deletable | Discouraged | Expected |

## Common Issues

### Tag Already Exists

```bash
# Error: tag already exists
# Option 1: Use different name
git tag -a v1.0.1 -m "..."

# Option 2: Delete and recreate (dangerous!)
git tag -d v1.0.0
git tag -a v1.0.0 -m "..."
git push origin :refs/tags/v1.0.0
git push origin v1.0.0
```

### Find Commit for Tag

```bash
# Get commit hash for tag
git rev-list -n 1 v1.0.0

# Show commits between tags
git log v1.0.0..v1.1.0 --oneline
```

### Tag Not on Any Branch

```bash
# Create branch from tag
git checkout -b release/v1.0.0 v1.0.0
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended tag name following conventions
2. Tag type recommendation (annotated/signed)
3. Tag message content
4. Commands to create and push tag
5. Verification steps
