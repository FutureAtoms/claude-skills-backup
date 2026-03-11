---
name: git-github-changelog
description: Generate or update changelog following Keep a Changelog format
argument-hint: "[version or range]"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Changelog Generation

Generate or update changelog following Keep a Changelog format: $ARGUMENTS

## Expert Knowledge

You are a changelog specialist with expertise in:
- Keep a Changelog specification
- Semantic versioning integration
- Automated changelog generation
- Commit parsing and categorization
- Release documentation

## Keep a Changelog Format

### Standard Structure

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- New feature description

### Changed
- Change description

### Deprecated
- Deprecated feature description

### Removed
- Removed feature description

### Fixed
- Bug fix description

### Security
- Security fix description

## [1.0.0] - 2024-01-15

### Added
- Initial release features

[Unreleased]: https://github.com/owner/repo/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/owner/repo/releases/tag/v1.0.0
```

## Change Categories

| Category | Description | Conventional Commit |
|----------|-------------|---------------------|
| Added | New features | `feat:` |
| Changed | Changes to existing functionality | `refactor:`, `perf:` |
| Deprecated | Soon-to-be removed features | - |
| Removed | Removed features | - |
| Fixed | Bug fixes | `fix:` |
| Security | Security vulnerability fixes | `fix(security):` |

## Generating from Commits

### Get Commits Since Last Release

```bash
# Find last tag
LAST_TAG=$(git describe --tags --abbrev=0)

# Get commits since tag
git log $LAST_TAG..HEAD --oneline

# Get commits with full message
git log $LAST_TAG..HEAD --pretty=format:"%h %s"

# Get commits by type (conventional commits)
git log $LAST_TAG..HEAD --pretty=format:"%s" | grep "^feat:"
git log $LAST_TAG..HEAD --pretty=format:"%s" | grep "^fix:"
```

### Parse Conventional Commits

```bash
# Features (Added)
git log $LAST_TAG..HEAD --pretty=format:"- %s" | grep "^- feat"

# Bug fixes (Fixed)
git log $LAST_TAG..HEAD --pretty=format:"- %s" | grep "^- fix"

# All with PR numbers
git log $LAST_TAG..HEAD --pretty=format:"- %s" | sed 's/(\#\([0-9]*\))/(#\1)/'
```

## Automated Tools

### standard-version (npm)

```bash
# Install
npm install --save-dev standard-version

# Generate changelog
npx standard-version

# First release
npx standard-version --first-release

# Pre-release
npx standard-version --prerelease alpha
```

### conventional-changelog (npm)

```bash
# Install
npm install -g conventional-changelog-cli

# Generate changelog
conventional-changelog -p angular -i CHANGELOG.md -s

# Generate all history
conventional-changelog -p angular -i CHANGELOG.md -s -r 0
```

### git-cliff (Rust)

```bash
# Install
cargo install git-cliff

# Generate changelog
git cliff -o CHANGELOG.md

# Custom config
git cliff --config cliff.toml
```

## Manual Changelog Entry

### Entry Format

```markdown
## [X.Y.Z] - YYYY-MM-DD

### Added
- **Feature Name**: Brief description of the feature. ([#123](link))
  - Additional detail if needed
  - Another detail

### Changed
- **Component**: What changed and why. ([#124](link))

### Fixed
- Fix description for issue. ([#125](link), [#126](link))

### Security
- **CVE-XXXX-XXXX**: Description of security fix. ([#127](link))
```

### Good Entry Examples

```markdown
### Added
- **OAuth Authentication**: Users can now sign in with Google and GitHub
  accounts, reducing friction for new user registration. ([#123](link))
- **Dark Mode**: Added system-wide dark mode support with automatic
  detection of system preferences. ([#124](link))

### Changed
- **API Response Format**: Standardized all API responses to use JSON:API
  specification for consistency. ([#125](link))
  - Migration guide available in docs/migration/v2.md

### Fixed
- Fixed issue where password reset emails were not being sent for accounts
  created before January 2024. ([#126](link))
- Resolved race condition in concurrent file uploads that could cause
  data corruption. ([#127](link))

### Security
- **[CVE-2024-1234]**: Fixed SQL injection vulnerability in search endpoint
  that could allow unauthorized data access. ([#128](link))
```

### Bad Entry Examples

```markdown
### Fixed
- fixed stuff
- bug fix
- updated code
```

## Changelog Template

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

### Changed

### Deprecated

### Removed

### Fixed

### Security

---

## [1.1.0] - 2024-03-15

### Added
- Feature A description ([#101](link))
- Feature B description ([#102](link))

### Fixed
- Bug fix description ([#103](link))

## [1.0.1] - 2024-02-01

### Fixed
- Critical bug fix ([#50](link))

### Security
- Security patch ([#51](link))

## [1.0.0] - 2024-01-15

### Added
- Initial release
- Core functionality
- Basic API

---

[Unreleased]: https://github.com/owner/repo/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/owner/repo/compare/v1.0.1...v1.1.0
[1.0.1]: https://github.com/owner/repo/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/owner/repo/releases/tag/v1.0.0
```

## Release Process Integration

### Pre-Release Workflow

```bash
# 1. Update version
npm version minor --no-git-tag-version

# 2. Generate changelog entries
git log v1.0.0..HEAD --pretty=format:"- %s ([#%h](link))"

# 3. Edit CHANGELOG.md
# - Move Unreleased items to new version section
# - Add release date
# - Update links

# 4. Commit changelog
git add CHANGELOG.md package.json
git commit -m "chore: prepare v1.1.0 release"

# 5. Tag and release
git tag -a v1.1.0 -m "v1.1.0"
git push origin main --tags
```

## Changelog CLI Commands

### View Changelog Diff

```bash
# What changed since last release
git log --oneline $(git describe --tags --abbrev=0)..HEAD

# Grouped by author
git shortlog $(git describe --tags --abbrev=0)..HEAD

# With stats
git log --stat $(git describe --tags --abbrev=0)..HEAD
```

### GitHub Release Notes

```bash
# Auto-generate from GitHub
gh release create v1.1.0 --generate-notes

# View generated notes without creating
gh api repos/{owner}/{repo}/releases/generate-notes \
  -f tag_name=v1.1.0 \
  -f previous_tag_name=v1.0.0
```

## Best Practices

### Do

- Write for humans, not machines
- Be consistent with formatting
- Link to issues and PRs
- Include migration guides for breaking changes
- Date every release
- Keep Unreleased section updated

### Don't

- Use commit hashes as the only reference
- Write vague entries ("fixed bug")
- Forget to update links
- Mix multiple changes in one entry
- Include internal/irrelevant changes

## Deliverables

For: $ARGUMENTS

Provide:
1. Commits since last release, categorized
2. Formatted changelog entries
3. Updated CHANGELOG.md content
4. Version number recommendation
5. Any breaking changes requiring migration notes
