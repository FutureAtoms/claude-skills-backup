# Push PR - Automated PR Workflow

Complete end-to-end PR workflow: analyze changes, run tests, create missing tests, commit, push, and merge to main.

## Overview

This command automates the entire ChipOS PR workflow:

1. **Analyze** - Examine all changes in the working directory
2. **Test** - Run existing tests related to changes
3. **Coverage** - Check test coverage for changed code
4. **Create Tests** - Generate tests for uncovered code
5. **Commit** - Create conventional commit with proper format
6. **Push** - Push to feature branch and create PR
7. **CI Monitor** - Watch CI and fix any failures
8. **Merge** - Merge to main once CI passes

## Instructions

Execute the full PR workflow for: **$ARGUMENTS**

### Step 0: Pre-flight Checks

**FIRST**, verify the environment is ready:

```bash
# Check we're in the ChipOS repo
git rev-parse --git-dir

# Check current branch (must NOT be main)
CURRENT_BRANCH=$(git branch --show-current)
echo "Current branch: $CURRENT_BRANCH"

# Check for uncommitted changes
git status --porcelain
```

**If on `main` branch**, create a feature branch first:

```bash
# Generate branch name from arguments or changes
git checkout -b feat/auto-pr-$(date +%Y%m%d-%H%M%S)
```

### Step 1: Analyze Changes

**Gather comprehensive change information:**

```bash
# Untracked files (never use -uall flag)
git status --short

# Staged changes
git diff --cached --stat

# Unstaged changes
git diff --stat

# Changed files list
git diff --name-only HEAD
git diff --cached --name-only

# Recent commits on this branch (if any)
git log --oneline -10 origin/main..HEAD 2>/dev/null || echo "No commits ahead of main"
```

**Categorize the changes:**

- **Python files** in `chipos-acf/python/` - Need pytest tests
- **TypeScript/JS files** in `chipos-acf/chipos-ui-main/` - Need Vitest tests
- **Extension files** in `builtins/` - Need extension tests
- **Scripts** in `scripts/` - Need shell tests or manual verification
- **Config files** - Verify syntax and consistency
- **Documentation** - Verify markdown formatting

### Step 2: Run Existing Tests

**Run the unified regression suite in quick mode:**

```bash
cd /path/to/ChipOS

# Quick mode for fast feedback (~3 min)
scripts/unified-regression.sh --quick
```

**If quick tests fail, identify the failures:**

```bash
# Check test report
cat test-reports/summary.json 2>/dev/null || echo "No summary available"

# Re-run specific failing tests with verbose output
# For Python:
cd chipos-acf/python && uv run pytest -v --tb=short -x

# For JavaScript:
cd chipos-acf/chipos-ui-main && npm run test -- --run
```

**Important:** If tests fail, fix the issues before proceeding. Do NOT skip failing tests.

### Step 3: Check Test Coverage

**Analyze coverage for changed files:**

```bash
# Python coverage
cd chipos-acf/python
uv run pytest --cov=src --cov-report=term-missing --cov-report=html -m unit -v

# JavaScript coverage
cd chipos-acf/chipos-ui-main
npm run test:coverage:stream
```

**Identify uncovered code in changed files:**

1. Open `chipos-acf/python/htmlcov/index.html` for Python coverage
2. Check `chipos-acf/chipos-ui-main/coverage/` for JS coverage
3. List functions/methods in changed files without tests

### Step 4: Create Missing Tests

**For each changed file without adequate coverage:**

#### Python Tests (chipos-acf/python/)

Create test files in `tests/` following the pattern:

```python
# tests/test_<module_name>.py
import pytest
from src.<module> import <functions_to_test>

class Test<ClassName>:
    """Tests for <ClassName>"""

    def test_<function>_success(self):
        """Test <function> with valid input"""
        # Arrange
        # Act
        # Assert

    def test_<function>_edge_case(self):
        """Test <function> with edge case"""
        # Arrange
        # Act
        # Assert

    def test_<function>_error(self):
        """Test <function> with invalid input"""
        # Arrange
        # Act
        # Assert - expect exception or error
```

**Mark tests appropriately:**

```python
@pytest.mark.unit
def test_unit_function():
    pass

@pytest.mark.integration
def test_integration_function():
    pass
```

#### JavaScript/TypeScript Tests (chipos-acf/chipos-ui-main/)

Create test files in `src/features/<feature>/` following the pattern:

```typescript
// src/features/<feature>/__tests__/<component>.test.tsx
import { describe, it, expect, vi } from 'vitest'
import { render, screen } from '@testing-library/react'
import { Component } from '../Component'

describe('Component', () => {
  it('renders correctly', () => {
    render(<Component />)
    expect(screen.getByRole('...')).toBeInTheDocument()
  })

  it('handles user interaction', async () => {
    const user = userEvent.setup()
    render(<Component />)
    await user.click(screen.getByRole('button'))
    expect(...).toBe(...)
  })
})
```

### Step 5: Verify All Tests Pass

**Run full test suite after adding new tests:**

```bash
cd /path/to/ChipOS

# Run comprehensive tests
scripts/unified-regression.sh --quick

# If all pass, run full suite for confidence
scripts/unified-regression.sh --full
```

**Coverage targets:**

- Python: Aim for >80% coverage on new code
- JavaScript: Aim for >70% coverage on new code
- Critical paths: 100% coverage

### Step 6: Lint and Format

**Run linters to catch style issues:**

```bash
# Python
cd chipos-acf/python
uv run ruff check src/ tests/
uv run ruff check --fix src/ tests/  # Auto-fix if needed
uv run mypy src/

# JavaScript
cd chipos-acf/chipos-ui-main
npm run biome           # Modern code in /features
npm run biome:fix       # Auto-fix
npm run lint            # Legacy code

# TypeScript compilation check
cd builtins/chipos-dashboard
npx tsc --noEmit
```

### Step 7: Create Commit

**Use conventional commit format:**

```bash
# Stage all relevant changes
git add -A

# Create commit with proper format
# Type: feat, fix, docs, style, refactor, perf, test, build, ci, chore, security, deps
# Scope: dashboard, theme, auth, chat, acf-ui, acf-api, rag, tasks, projects, etc.

git commit -m "<type>(<scope>): <description>

Co-Authored-By: Claude <noreply@anthropic.com>"
```

**Examples based on change type:**

```bash
# For new features
git commit -m "feat(acf-api): add endpoint for batch task updates"

# For bug fixes
git commit -m "fix(rag): resolve search timeout on large indexes"

# For tests
git commit -m "test(acf-ui): add coverage for project selector component"
```

### Step 8: Push and Create PR

**Push to feature branch:**

```bash
# Get current branch name
BRANCH=$(git branch --show-current)

# Push with upstream tracking
git push -u origin "$BRANCH"
```

**Create Pull Request:**

```bash
gh pr create --title "<type>(<scope>): <description>" --body "## Summary
- Change 1
- Change 2

## Test Plan
- [ ] Unit tests pass
- [ ] Coverage maintained or improved
- [ ] No lint errors

---
Generated with Claude Code"
```

### Step 9: Monitor CI and Fix Failures

**Watch CI status:**

```bash
# Check PR status
gh pr checks

# Watch for completion
gh pr checks --watch
```

**Required CI checks (all must pass):**

| Check             | What It Tests                    |
| ----------------- | -------------------------------- |
| `version-check`   | Version consistency across files |
| `backend-tests`   | Python API, MCP, business logic  |
| `frontend-tests`  | React component and hook tests   |
| `extension-build` | TypeScript compilation           |

**If CI fails:**

1. **Read the failure logs:**

   ```bash
   gh run view --log-failed
   ```

2. **Fix the specific issue:**
   - Test failure: Fix the test or the code
   - Lint failure: Run `ruff check --fix` or `npm run biome:fix`
   - Build failure: Fix TypeScript errors
   - Version mismatch: Run `npm run version:check`

3. **Commit the fix:**

   ```bash
   git add -A
   git commit -m "fix(<scope>): resolve CI failure - <specific issue>"
   git push
   ```

4. **Repeat until CI passes**

### Step 10: Merge to Main

**Once all CI checks pass:**

```bash
# Verify all checks passed
gh pr checks

# Merge using squash (combines all commits)
gh pr merge --squash --delete-branch
```

**Post-merge verification:**

```bash
# Switch to main and pull
git checkout main
git pull origin main

# Verify the merge
git log --oneline -5
```

### Step 11: Cleanup

```bash
# Prune stale remote branches
git fetch --prune
```

## Error Handling

### Common Issues and Solutions

**"Direct push to main blocked":**

- Create a feature branch: `git checkout -b feat/my-feature`

**"CI check failed: version-check":**

```bash
npm run version:check
npm run version:bump:patch  # If needed
```

**"CI check failed: backend-tests":**

```bash
cd chipos-acf/python
uv run pytest -v --tb=long
# Fix failing tests, then commit and push
```

**"CI check failed: frontend-tests":**

```bash
cd chipos-acf/chipos-ui-main
npm run test -- --run
# Fix failing tests, then commit and push
```

**"Merge conflict":**

```bash
git fetch origin main
git rebase origin/main
# Resolve conflicts
git add <resolved-files>
git rebase --continue
git push --force-with-lease
```

## Quick Reference

```bash
# Full workflow in one go
git checkout -b feat/my-feature
# ... make changes ...
scripts/unified-regression.sh --quick
git add -A && git commit -m "feat(scope): description"
git push -u origin feat/my-feature
gh pr create --fill
gh pr checks --watch
gh pr merge --squash --delete-branch
```

## Success Criteria

The PR workflow is complete when:

1. All changes are committed with proper conventional commit format
2. Tests exist for new/changed code with adequate coverage
3. All CI checks pass (version-check, backend-tests, frontend-tests, extension-build)
4. PR is merged to main
5. Feature branch is deleted
