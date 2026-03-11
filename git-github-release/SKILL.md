---
name: git-github-release
description: Create GitHub release with proper versioning and release notes
argument-hint: "<version or release type>"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# GitHub Release

Create a GitHub release with proper versioning and release notes: $ARGUMENTS

## Expert Knowledge

You are a release management specialist with expertise in:
- Semantic versioning
- Release note generation
- Asset management
- Release workflows
- Pre-release and draft releases

## Release Types

| Type | Version Pattern | Example | Use Case |
|------|-----------------|---------|----------|
| Major | X.0.0 | 2.0.0 | Breaking changes |
| Minor | x.Y.0 | 1.5.0 | New features |
| Patch | x.y.Z | 1.5.1 | Bug fixes |
| Pre-release | x.y.z-alpha.N | 1.5.0-alpha.1 | Testing |
| Release Candidate | x.y.z-rc.N | 1.5.0-rc.1 | Final testing |

## Pre-Release Checklist

- [ ] All tests passing
- [ ] Documentation updated
- [ ] Changelog updated
- [ ] Version numbers bumped
- [ ] Dependencies up to date
- [ ] Security vulnerabilities addressed
- [ ] Migration guide (if breaking changes)
- [ ] Release notes drafted

## Release Notes Format

```markdown
# v1.2.0 - Release Title

> Brief one-line description of this release

## Highlights
- Key feature or change
- Another important update

## New Features
- **Feature Name**: Description (#PR)
- **Feature Name**: Description (#PR)

## Bug Fixes
- Fix description (#PR)
- Fix description (#PR)

## Improvements
- Improvement description (#PR)

## Breaking Changes
- **BREAKING**: Description of breaking change
  - Migration: How to update

## Security
- Security fix description (#PR)

## Dependencies
- Updated `package` from x.x.x to y.y.y

## Contributors
Thank you to all contributors:
- @username
- @username

**Full Changelog**: https://github.com/owner/repo/compare/v1.1.0...v1.2.0
```

## GitHub CLI Commands

### Create Release

```bash
# Basic release
gh release create v1.2.0 --title "v1.2.0" --notes "Release notes here"

# Release with notes file
gh release create v1.2.0 --title "v1.2.0 - Feature Release" --notes-file RELEASE_NOTES.md

# Release from specific tag
gh release create v1.2.0 --target main --title "v1.2.0"

# Draft release (not published)
gh release create v1.2.0 --draft --title "v1.2.0"

# Pre-release
gh release create v1.2.0-beta.1 --prerelease --title "v1.2.0 Beta 1"

# Generate notes automatically
gh release create v1.2.0 --generate-notes --title "v1.2.0"

# With assets
gh release create v1.2.0 \
  --title "v1.2.0" \
  --notes "Release notes" \
  ./dist/app.zip \
  ./dist/app.dmg \
  ./dist/app.exe

# Full example with HEREDOC
gh release create v1.2.0 \
  --title "v1.2.0 - Authentication Overhaul" \
  --notes "$(cat <<'EOF'
## Highlights
- Complete authentication system rewrite
- OAuth 2.0 support for Google and GitHub

## New Features
- Add OAuth 2.0 authentication (#123)
- Add session management (#124)
- Add "Remember Me" functionality (#125)

## Bug Fixes
- Fix session expiry issue (#130)
- Fix password reset flow (#131)

## Breaking Changes
- **BREAKING**: Auth token format changed
  - Migration: Logout and re-login required

**Full Changelog**: https://github.com/owner/repo/compare/v1.1.0...v1.2.0
EOF
)"
```

### Manage Releases

```bash
# List releases
gh release list

# View release
gh release view v1.2.0

# Edit release
gh release edit v1.2.0 --title "New Title" --notes "Updated notes"

# Delete release
gh release delete v1.2.0 --yes

# Download release assets
gh release download v1.2.0

# Upload assets to existing release
gh release upload v1.2.0 ./new-asset.zip
```

### Auto-Generated Notes

```bash
# Generate notes from commits since last release
gh release create v1.2.0 --generate-notes

# Generate notes with custom config
# Create .github/release.yml for customization
```

## Release Configuration

### .github/release.yml

```yaml
changelog:
  exclude:
    labels:
      - ignore-for-release
      - dependencies
    authors:
      - dependabot
  categories:
    - title: Breaking Changes
      labels:
        - breaking-change
    - title: New Features
      labels:
        - enhancement
        - feature
    - title: Bug Fixes
      labels:
        - bug
        - fix
    - title: Documentation
      labels:
        - documentation
    - title: Other Changes
      labels:
        - "*"
```

## Release Workflow

### 1. Prepare Release

```bash
# Create release branch (optional for major releases)
git checkout -b release/v1.2.0 main

# Bump version
npm version minor  # or major/patch

# Update changelog
# Edit CHANGELOG.md

# Commit changes
git add .
git commit -m "chore: prepare v1.2.0 release"
```

### 2. Create Tag

```bash
# Create annotated tag
git tag -a v1.2.0 -m "Release v1.2.0"

# Push tag
git push origin v1.2.0
```

### 3. Create Release

```bash
# Create release from tag
gh release create v1.2.0 \
  --title "v1.2.0 - Feature Release" \
  --notes-file CHANGELOG.md
```

### 4. Post-Release

```bash
# Merge release branch back (if used)
git checkout main
git merge release/v1.2.0
git push origin main

# Delete release branch
git branch -d release/v1.2.0
git push origin --delete release/v1.2.0
```

## Pre-Release Strategy

### Alpha/Beta Workflow

```bash
# Alpha release (early testing)
gh release create v1.2.0-alpha.1 \
  --prerelease \
  --title "v1.2.0 Alpha 1" \
  --notes "Early preview release for testing"

# Beta release (feature complete)
gh release create v1.2.0-beta.1 \
  --prerelease \
  --title "v1.2.0 Beta 1" \
  --notes "Feature complete, testing welcome"

# Release candidate (final testing)
gh release create v1.2.0-rc.1 \
  --prerelease \
  --title "v1.2.0 Release Candidate 1" \
  --notes "Final testing before stable release"

# Stable release
gh release create v1.2.0 \
  --title "v1.2.0" \
  --latest \
  --notes "Stable release"
```

## Asset Management

### Common Assets

| Asset Type | Platform | Naming Convention |
|------------|----------|-------------------|
| Binary | macOS | `app-darwin-x64.tar.gz` |
| Binary | Windows | `app-win32-x64.zip` |
| Binary | Linux | `app-linux-x64.tar.gz` |
| Source | All | `source.tar.gz` |
| Checksum | All | `checksums.txt` |

### Generate Checksums

```bash
# Create checksums file
sha256sum dist/* > checksums.txt

# Upload with release
gh release upload v1.2.0 checksums.txt
```

## Good vs Bad Examples

### Good Release Notes

```markdown
# v1.2.0 - OAuth Authentication

OAuth 2.0 support is here! Users can now sign in with Google and GitHub.

## New Features
- **OAuth Login**: Sign in with Google or GitHub (#123)
- **Session Persistence**: "Remember Me" option for 30-day sessions (#124)

## Bug Fixes
- Fix session expiring during active use (#130)
- Fix password reset not sending email (#131)

## Breaking Changes
- **Auth Token Format**: Changed to JWT format
  - Action required: Users must re-login after update

## Upgrade Guide
1. Update to v1.2.0
2. Clear browser cookies
3. Re-login with new auth flow
```

### Bad Release Notes

```markdown
# v1.2.0

- fixed stuff
- new features
- bug fixes
```

## Rollback Strategy

```bash
# If release has issues, unpublish
gh release edit v1.2.0 --draft

# Or delete and re-release
gh release delete v1.2.0 --yes
git tag -d v1.2.0
git push origin :v1.2.0

# Create new patched release
gh release create v1.2.1 --title "v1.2.1 - Hotfix"
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Version number recommendation
2. Release type (major/minor/patch/pre-release)
3. Complete release notes
4. `gh release create` command
5. Post-release checklist
