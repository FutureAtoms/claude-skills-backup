---
name: git-github-version
description: Manage version numbers following semantic versioning
argument-hint: "[bump type or version number]"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Semantic Version Management

Manage version numbers following semantic versioning: $ARGUMENTS

## Expert Knowledge

You are a versioning specialist with expertise in:
- Semantic Versioning (SemVer)
- Version bump strategies
- Pre-release versioning
- Build metadata
- Multi-package versioning

## Semantic Versioning (SemVer)

### Format

```
MAJOR.MINOR.PATCH[-PRERELEASE][+BUILD]

Examples:
- 1.0.0
- 2.1.3
- 1.0.0-alpha.1
- 1.0.0-beta.2+build.123
```

### Version Components

| Component | When to Increment | Example |
|-----------|-------------------|---------|
| MAJOR | Breaking changes | 1.0.0 → 2.0.0 |
| MINOR | New features (backwards compatible) | 1.0.0 → 1.1.0 |
| PATCH | Bug fixes (backwards compatible) | 1.0.0 → 1.0.1 |
| PRERELEASE | Testing versions | 1.0.0-alpha.1 |
| BUILD | Build metadata | 1.0.0+20240115 |

## Version Bump Decision Tree

```
Is there a breaking API change?
├── Yes → MAJOR bump (X.0.0)
└── No
    └── Is there new functionality?
        ├── Yes → MINOR bump (x.Y.0)
        └── No
            └── Is it a bug fix?
                ├── Yes → PATCH bump (x.y.Z)
                └── No → No version change needed
```

## Breaking Changes

### What Constitutes a Breaking Change

| Type | Example | Breaking? |
|------|---------|-----------|
| Remove public API | Delete function | Yes |
| Change return type | Object → Array | Yes |
| Change required params | Add required arg | Yes |
| Rename public method | `getUser` → `fetchUser` | Yes |
| Change default behavior | Silent → throws | Yes |
| Add optional param | New optional arg | No |
| Add new function | New export | No |
| Bug fix | Fix incorrect behavior | Usually No |

### Deprecation Strategy

```javascript
// v1.x - Add deprecation warning
/**
 * @deprecated Use `newMethod` instead. Will be removed in v2.0.0.
 */
function oldMethod() {
  console.warn('Deprecation: oldMethod is deprecated, use newMethod');
  return newMethod();
}

// v2.0 - Remove deprecated method
// (oldMethod no longer exists)
```

## Pre-Release Versions

### Stages

| Stage | Pattern | Purpose |
|-------|---------|---------|
| Alpha | X.Y.Z-alpha.N | Early development |
| Beta | X.Y.Z-beta.N | Feature complete, testing |
| RC | X.Y.Z-rc.N | Release candidate |
| Stable | X.Y.Z | Production ready |

### Ordering

```
1.0.0-alpha < 1.0.0-alpha.1 < 1.0.0-alpha.beta
< 1.0.0-beta < 1.0.0-beta.2 < 1.0.0-beta.11
< 1.0.0-rc.1 < 1.0.0
```

## Version Commands

### Node.js (npm/yarn)

```bash
# View current version
npm version

# Bump patch (1.0.0 → 1.0.1)
npm version patch

# Bump minor (1.0.0 → 1.1.0)
npm version minor

# Bump major (1.0.0 → 2.0.0)
npm version major

# Set specific version
npm version 1.2.3

# Pre-release versions
npm version premajor --preid=alpha  # 1.0.0 → 2.0.0-alpha.0
npm version preminor --preid=beta   # 1.0.0 → 1.1.0-beta.0
npm version prepatch --preid=rc     # 1.0.0 → 1.0.1-rc.0
npm version prerelease              # 1.0.0-alpha.0 → 1.0.0-alpha.1

# Without git tag
npm version patch --no-git-tag-version
```

### Python (bumpversion)

```bash
# Install
pip install bumpversion

# Bump versions
bumpversion patch  # 1.0.0 → 1.0.1
bumpversion minor  # 1.0.0 → 1.1.0
bumpversion major  # 1.0.0 → 2.0.0
```

### Manual Version Update

```bash
# Find current version
grep '"version"' package.json

# Update version in multiple files
sed -i '' 's/"version": "1.0.0"/"version": "1.1.0"/' package.json

# Or with npm
npm version 1.1.0 --no-git-tag-version
```

## Version Detection from Changes

### Analyze Commits

```bash
# Check for breaking changes
git log --oneline HEAD~10..HEAD | grep -i "BREAKING\|!"

# Check for features
git log --oneline HEAD~10..HEAD | grep "^feat"

# Check for fixes
git log --oneline HEAD~10..HEAD | grep "^fix"
```

### Conventional Commits to Version

| Commit Type | Version Bump |
|-------------|--------------|
| `feat!:` or `BREAKING CHANGE:` | MAJOR |
| `feat:` | MINOR |
| `fix:` | PATCH |
| `perf:` | PATCH |
| `docs:` | None |
| `style:` | None |
| `refactor:` | PATCH (optional) |
| `test:` | None |
| `chore:` | None |

## Multi-Package Versioning

### Monorepo Strategies

| Strategy | Description |
|----------|-------------|
| Fixed | All packages share same version |
| Independent | Each package has own version |
| Hybrid | Core packages fixed, utils independent |

### Lerna Example

```bash
# Fixed mode (default)
lerna version patch

# Independent mode
lerna version --independent

# Conventional commits
lerna version --conventional-commits
```

## Version Comparison

### SemVer Comparison Rules

```javascript
// Using semver npm package
const semver = require('semver');

semver.gt('1.2.3', '1.2.0');   // true
semver.lt('1.2.3', '2.0.0');   // true
semver.satisfies('1.2.3', '^1.0.0'); // true
semver.satisfies('2.0.0', '^1.0.0'); // false
```

### Version Ranges

| Range | Meaning |
|-------|---------|
| `^1.2.3` | >= 1.2.3 < 2.0.0 |
| `~1.2.3` | >= 1.2.3 < 1.3.0 |
| `1.2.x` | >= 1.2.0 < 1.3.0 |
| `*` | Any version |
| `>=1.2.3` | 1.2.3 or higher |
| `1.2.3 - 2.0.0` | >= 1.2.3 <= 2.0.0 |

## Version File Locations

### Common Locations

| File | Language/Framework |
|------|-------------------|
| `package.json` | Node.js |
| `setup.py` / `pyproject.toml` | Python |
| `Cargo.toml` | Rust |
| `pubspec.yaml` | Dart/Flutter |
| `build.gradle` | Android/Java |
| `Info.plist` | iOS |
| `VERSION` | Generic |

## Good vs Bad Versioning

### Good

```
v1.0.0 - Initial release
v1.0.1 - Bug fix
v1.1.0 - New feature (backwards compatible)
v1.1.1 - Bug fix for new feature
v2.0.0 - Breaking API change
v2.0.0-beta.1 - Testing new major version
```

### Bad

```
v1.0 - Missing patch number
v2 - Not semantic
1.0.0.0 - Too many segments
v1.0.0.beta - Wrong pre-release format
v20240115 - Date-based (not semver)
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Current version analysis
2. Recommended version bump with rationale
3. Breaking changes identified (if any)
4. Commands to update version
5. Files that need version updates
6. Pre-release strategy (if applicable)
