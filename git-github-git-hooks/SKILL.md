---
name: git-github-git-hooks
description: Configure Git hooks for automated quality checks
argument-hint: "[hook type or setup]"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Git Hooks Setup

Configure Git hooks for automated quality checks: $ARGUMENTS

## Expert Knowledge

You are a Git hooks specialist with expertise in:
- Git hook types and triggers
- Husky and lint-staged setup
- Commitlint configuration
- Pre-commit frameworks
- CI/CD integration

## Git Hook Types

| Hook | Trigger | Common Use |
|------|---------|------------|
| `pre-commit` | Before commit created | Lint, format, test |
| `prepare-commit-msg` | Before editor opens | Template messages |
| `commit-msg` | After message entered | Validate message |
| `post-commit` | After commit complete | Notifications |
| `pre-push` | Before push to remote | Run tests |
| `pre-rebase` | Before rebase starts | Safety checks |
| `post-merge` | After merge complete | Install deps |
| `post-checkout` | After checkout | Setup tasks |

## Husky Setup (Node.js)

### Installation

```bash
# Install Husky
npm install --save-dev husky

# Initialize Husky
npx husky init

# Or manually create hooks directory
mkdir -p .husky
```

### Configure Pre-commit Hook

```bash
# Create pre-commit hook
npx husky add .husky/pre-commit "npm run lint"

# Or create manually
cat > .husky/pre-commit << 'EOF'
#!/usr/bin/env sh
. "$(dirname -- "$0")/_/husky.sh"

npm run lint
npm run test
EOF

chmod +x .husky/pre-commit
```

### Configure Commit-msg Hook

```bash
# For commitlint
npx husky add .husky/commit-msg "npx --no -- commitlint --edit $1"
```

### Configure Pre-push Hook

```bash
npx husky add .husky/pre-push "npm run test:ci"
```

## lint-staged Setup

### Installation

```bash
npm install --save-dev lint-staged
```

### Configuration

```json
// package.json
{
  "lint-staged": {
    "*.{js,jsx,ts,tsx}": [
      "eslint --fix",
      "prettier --write"
    ],
    "*.{json,md,yml,yaml}": [
      "prettier --write"
    ],
    "*.css": [
      "stylelint --fix",
      "prettier --write"
    ]
  }
}
```

Or in `.lintstagedrc.json`:

```json
{
  "*.{js,jsx,ts,tsx}": ["eslint --fix", "prettier --write"],
  "*.{json,md}": ["prettier --write"]
}
```

### Integrate with Husky

```bash
# Update pre-commit hook
cat > .husky/pre-commit << 'EOF'
#!/usr/bin/env sh
. "$(dirname -- "$0")/_/husky.sh"

npx lint-staged
EOF
```

## Commitlint Setup

### Installation

```bash
npm install --save-dev @commitlint/cli @commitlint/config-conventional
```

### Configuration

```javascript
// commitlint.config.js
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [
      2,
      'always',
      [
        'feat',
        'fix',
        'docs',
        'style',
        'refactor',
        'perf',
        'test',
        'build',
        'ci',
        'chore',
        'revert'
      ]
    ],
    'subject-case': [2, 'always', 'lower-case'],
    'subject-max-length': [2, 'always', 72],
    'body-max-line-length': [2, 'always', 100]
  }
};
```

### Test Commitlint

```bash
# Test a commit message
echo "feat: add new feature" | npx commitlint

# Test with scope
echo "feat(auth): add OAuth login" | npx commitlint
```

## Pre-commit Framework (Python)

### Installation

```bash
pip install pre-commit
```

### Configuration

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-json
      - id: check-added-large-files

  - repo: https://github.com/psf/black
    rev: 24.1.0
    hooks:
      - id: black

  - repo: https://github.com/pycqa/isort
    rev: 5.13.0
    hooks:
      - id: isort

  - repo: https://github.com/pycqa/flake8
    rev: 7.0.0
    hooks:
      - id: flake8

  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.8.0
    hooks:
      - id: mypy
```

### Install Hooks

```bash
# Install hooks
pre-commit install

# Install commit-msg hook
pre-commit install --hook-type commit-msg

# Run on all files
pre-commit run --all-files

# Update hooks
pre-commit autoupdate
```

## Native Git Hooks

### Manual Hook Creation

```bash
# Create hooks directory
mkdir -p .git/hooks

# Create pre-commit hook
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/sh

# Run linter
npm run lint
if [ $? -ne 0 ]; then
  echo "Linting failed. Please fix errors before committing."
  exit 1
fi

# Run tests
npm test
if [ $? -ne 0 ]; then
  echo "Tests failed. Please fix before committing."
  exit 1
fi

exit 0
EOF

chmod +x .git/hooks/pre-commit
```

### Shared Hooks (Non-Husky)

```bash
# Create hooks in repo
mkdir -p .githooks

# Configure git to use custom hooks directory
git config core.hooksPath .githooks
```

## Common Hook Scripts

### Pre-commit: Prevent Debug Code

```bash
#!/bin/sh
# Check for debug statements
if git diff --cached --name-only | xargs grep -l "console.log\|debugger\|binding.pry" 2>/dev/null; then
  echo "Error: Debug statements found. Remove before committing."
  exit 1
fi
```

### Pre-commit: Check File Size

```bash
#!/bin/sh
# Block files over 5MB
MAX_SIZE=5242880
for file in $(git diff --cached --name-only); do
  if [ -f "$file" ]; then
    size=$(wc -c < "$file")
    if [ $size -gt $MAX_SIZE ]; then
      echo "Error: $file is too large ($(($size / 1024))KB > 5MB)"
      exit 1
    fi
  fi
done
```

### Pre-commit: Secrets Detection

```bash
#!/bin/sh
# Check for potential secrets
PATTERNS="password|secret|api_key|apikey|token|AWS_|PRIVATE_KEY"
if git diff --cached | grep -iE "$PATTERNS"; then
  echo "Warning: Potential secrets detected. Review before committing."
  exit 1
fi
```

### Pre-push: Run Tests

```bash
#!/bin/sh
echo "Running tests before push..."
npm test
if [ $? -ne 0 ]; then
  echo "Tests failed. Push aborted."
  exit 1
fi
```

### Commit-msg: Format Check

```bash
#!/bin/sh
# Check commit message format
MSG=$(cat "$1")
PATTERN="^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\(.+\))?: .{1,72}"

if ! echo "$MSG" | grep -qE "$PATTERN"; then
  echo "Error: Invalid commit message format."
  echo "Expected: type(scope): description"
  echo "Example: feat(auth): add OAuth login"
  exit 1
fi
```

## Complete Setup Example

### package.json

```json
{
  "scripts": {
    "lint": "eslint . --ext .js,.jsx,.ts,.tsx",
    "lint:fix": "eslint . --ext .js,.jsx,.ts,.tsx --fix",
    "format": "prettier --write .",
    "test": "jest",
    "prepare": "husky install"
  },
  "devDependencies": {
    "@commitlint/cli": "^18.0.0",
    "@commitlint/config-conventional": "^18.0.0",
    "eslint": "^8.0.0",
    "husky": "^9.0.0",
    "lint-staged": "^15.0.0",
    "prettier": "^3.0.0"
  },
  "lint-staged": {
    "*.{js,jsx,ts,tsx}": ["eslint --fix", "prettier --write"],
    "*.{json,md,yml}": ["prettier --write"]
  }
}
```

### Setup Commands

```bash
# Install dependencies
npm install

# Initialize Husky
npx husky init

# Create pre-commit hook
cat > .husky/pre-commit << 'EOF'
#!/usr/bin/env sh
. "$(dirname -- "$0")/_/husky.sh"

npx lint-staged
EOF

# Create commit-msg hook
cat > .husky/commit-msg << 'EOF'
#!/usr/bin/env sh
. "$(dirname -- "$0")/_/husky.sh"

npx --no -- commitlint --edit $1
EOF

# Make hooks executable
chmod +x .husky/pre-commit .husky/commit-msg
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended hook setup for project type
2. Configuration files content
3. Hook scripts for common checks
4. Installation commands
5. Testing instructions
