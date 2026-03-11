---
name: git-github-templates
description: Create GitHub issue and pull request templates
argument-hint: "[template type or project]"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Issue & PR Templates

Create GitHub issue and pull request templates: $ARGUMENTS

## Expert Knowledge

You are a GitHub templates specialist with expertise in:
- Issue template creation
- PR template design
- GitHub forms (YAML templates)
- Template customization
- Community guidelines

## Template Directory Structure

```
.github/
├── ISSUE_TEMPLATE/
│   ├── config.yml
│   ├── bug_report.yml
│   ├── feature_request.yml
│   └── custom_template.yml
├── PULL_REQUEST_TEMPLATE.md
├── PULL_REQUEST_TEMPLATE/
│   ├── feature.md
│   ├── bugfix.md
│   └── documentation.md
├── CONTRIBUTING.md
├── CODE_OF_CONDUCT.md
└── SECURITY.md
```

## Issue Templates (YAML Forms)

### Bug Report Template

```yaml
# .github/ISSUE_TEMPLATE/bug_report.yml
name: Bug Report
description: Report a bug or unexpected behavior
title: "[Bug]: "
labels: ["bug", "needs-triage"]
assignees: []

body:
  - type: markdown
    attributes:
      value: |
        Thanks for taking the time to fill out this bug report!

  - type: textarea
    id: description
    attributes:
      label: Bug Description
      description: A clear description of the bug
      placeholder: Describe what happened
    validations:
      required: true

  - type: textarea
    id: reproduction
    attributes:
      label: Steps to Reproduce
      description: Steps to reproduce the behavior
      placeholder: |
        1. Go to '...'
        2. Click on '....'
        3. Scroll down to '....'
        4. See error
    validations:
      required: true

  - type: textarea
    id: expected
    attributes:
      label: Expected Behavior
      description: What did you expect to happen?
    validations:
      required: true

  - type: textarea
    id: actual
    attributes:
      label: Actual Behavior
      description: What actually happened?
    validations:
      required: true

  - type: dropdown
    id: severity
    attributes:
      label: Severity
      description: How severe is this bug?
      options:
        - Critical (app crashes, data loss)
        - High (major feature broken)
        - Medium (feature partially broken)
        - Low (minor inconvenience)
    validations:
      required: true

  - type: input
    id: version
    attributes:
      label: Version
      description: What version are you using?
      placeholder: e.g., 1.2.3
    validations:
      required: true

  - type: dropdown
    id: platform
    attributes:
      label: Platform
      options:
        - iOS
        - Android
        - Web
        - macOS
        - Windows
        - Linux
    validations:
      required: true

  - type: textarea
    id: environment
    attributes:
      label: Environment Details
      description: Device, OS version, browser, etc.
      placeholder: |
        - Device: iPhone 15 Pro
        - OS: iOS 17.2
        - App Version: 1.2.3

  - type: textarea
    id: logs
    attributes:
      label: Relevant Logs
      description: Any error messages or logs
      render: shell

  - type: textarea
    id: screenshots
    attributes:
      label: Screenshots
      description: Add screenshots if applicable

  - type: checkboxes
    id: terms
    attributes:
      label: Checklist
      options:
        - label: I have searched for similar issues
          required: true
        - label: I have provided all requested information
          required: true
```

### Feature Request Template

```yaml
# .github/ISSUE_TEMPLATE/feature_request.yml
name: Feature Request
description: Suggest a new feature or enhancement
title: "[Feature]: "
labels: ["enhancement", "needs-triage"]

body:
  - type: markdown
    attributes:
      value: |
        Thanks for suggesting a feature! Please fill out the form below.

  - type: textarea
    id: problem
    attributes:
      label: Problem Statement
      description: What problem does this feature solve?
      placeholder: I'm always frustrated when...
    validations:
      required: true

  - type: textarea
    id: solution
    attributes:
      label: Proposed Solution
      description: Describe the solution you'd like
    validations:
      required: true

  - type: textarea
    id: alternatives
    attributes:
      label: Alternatives Considered
      description: Other solutions you've considered

  - type: dropdown
    id: priority
    attributes:
      label: Priority
      options:
        - Nice to have
        - Important
        - Critical for my use case
    validations:
      required: true

  - type: textarea
    id: context
    attributes:
      label: Additional Context
      description: Screenshots, mockups, examples, etc.

  - type: checkboxes
    id: contribution
    attributes:
      label: Contribution
      options:
        - label: I would be willing to help implement this feature
```

### Template Configuration

```yaml
# .github/ISSUE_TEMPLATE/config.yml
blank_issues_enabled: false
contact_links:
  - name: Documentation
    url: https://docs.example.com
    about: Check our documentation first
  - name: Discussions
    url: https://github.com/owner/repo/discussions
    about: Ask questions and share ideas
  - name: Discord
    url: https://discord.gg/example
    about: Join our community chat
```

## Pull Request Templates

### Default PR Template

```markdown
<!-- .github/PULL_REQUEST_TEMPLATE.md -->

## Summary
<!-- Brief description of the changes -->

## Type of Change
<!-- Check relevant options -->
- [ ] Bug fix (non-breaking change fixing an issue)
- [ ] New feature (non-breaking change adding functionality)
- [ ] Breaking change (fix or feature that would break existing functionality)
- [ ] Documentation update
- [ ] Refactoring (no functional changes)
- [ ] Performance improvement

## Related Issues
<!-- Link related issues using "Closes #123" or "Refs #456" -->
Closes #

## Changes Made
<!-- List of changes -->
-
-
-

## Screenshots
<!-- Add screenshots for UI changes -->

## Testing
<!-- Describe testing performed -->
- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] Manual testing performed

### Test Instructions
<!-- Steps to test the changes -->
1.
2.
3.

## Checklist
- [ ] My code follows the project's style guidelines
- [ ] I have performed a self-review
- [ ] I have commented hard-to-understand areas
- [ ] I have updated documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests proving my fix/feature works
- [ ] All tests pass locally
- [ ] I have updated the CHANGELOG (if applicable)

## Additional Notes
<!-- Any additional information for reviewers -->
```

### Feature PR Template

```markdown
<!-- .github/PULL_REQUEST_TEMPLATE/feature.md -->

## Feature: [Name]

### Summary
<!-- What does this feature do? -->

### User Story
<!-- As a [user], I want [goal], so that [benefit] -->

### Implementation Details
<!-- Technical approach -->

### Changes
- [ ] Component/Module changes
- [ ] API changes
- [ ] Database changes
- [ ] Configuration changes

### Dependencies
<!-- New dependencies or breaking changes -->

### Screenshots/Demo
<!-- Visual demonstration -->

### Testing
- [ ] Unit tests
- [ ] Integration tests
- [ ] E2E tests
- [ ] Manual testing

### Documentation
- [ ] README updated
- [ ] API docs updated
- [ ] Inline comments added

### Rollback Plan
<!-- How to revert if issues arise -->
```

### Bugfix PR Template

```markdown
<!-- .github/PULL_REQUEST_TEMPLATE/bugfix.md -->

## Bug Fix: [Brief Description]

### Issue Reference
Fixes #

### Root Cause
<!-- What caused the bug? -->

### Solution
<!-- How did you fix it? -->

### Changes Made
-
-

### Testing
- [ ] Reproduced the bug before fix
- [ ] Verified fix resolves the issue
- [ ] No regression in related functionality
- [ ] Edge cases tested

### Screenshots
<!-- Before/after if applicable -->

| Before | After |
|--------|-------|
| | |
```

## Community Files

### CONTRIBUTING.md

```markdown
# Contributing to [Project Name]

Thank you for your interest in contributing!

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/REPO_NAME.git`
3. Create a branch: `git checkout -b feature/your-feature`
4. Make your changes
5. Commit: `git commit -m "feat: your feature"`
6. Push: `git push origin feature/your-feature`
7. Open a Pull Request

## Development Setup

```bash
npm install
npm run dev
```

## Code Style

- Follow existing code patterns
- Run `npm run lint` before committing
- Use conventional commits

## Commit Messages

We use [Conventional Commits](https://conventionalcommits.org/):

- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation
- `style:` - Formatting
- `refactor:` - Code restructuring
- `test:` - Tests
- `chore:` - Maintenance

## Pull Request Process

1. Update documentation if needed
2. Add tests for new functionality
3. Ensure all tests pass
4. Request review from maintainers

## Code of Conduct

Please read our [Code of Conduct](CODE_OF_CONDUCT.md).

## Questions?

Open a [Discussion](https://github.com/owner/repo/discussions) or reach out on Discord.
```

### SECURITY.md

```markdown
# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 2.x.x   | :white_check_mark: |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them via email to: security@example.com

Please include:
- Type of vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

You will receive a response within 48 hours.

## Disclosure Policy

- We will acknowledge receipt within 48 hours
- We aim to confirm/deny within 7 days
- We will work with you on a fix timeline
- We will credit you in the release notes (unless you prefer anonymity)
```

## Creating Templates

### Using GitHub CLI

```bash
# Create template directory
mkdir -p .github/ISSUE_TEMPLATE

# Create bug report
cat > .github/ISSUE_TEMPLATE/bug_report.yml << 'EOF'
name: Bug Report
description: Report a bug
labels: ["bug"]
body:
  - type: textarea
    id: description
    attributes:
      label: Description
    validations:
      required: true
EOF

# Create PR template
cat > .github/PULL_REQUEST_TEMPLATE.md << 'EOF'
## Summary

## Changes

## Testing
EOF
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Issue templates (bug report, feature request)
2. PR templates (default and specialized)
3. Template configuration
4. Contributing guidelines
5. Security policy template
