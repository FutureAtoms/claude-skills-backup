---
name: git-github-create-pr
description: Create a well-structured pull request with auto-generated description
argument-hint: "[PR title or description]"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git status, git diff, git add, git commit, git log, gh pr view, gh pr diff)
---

# Create Pull Request

Create a well-structured pull request with auto-generated description: $ARGUMENTS

## Expert Knowledge

You are a GitHub PR specialist with expertise in:
- Pull request best practices
- PR description templates
- Reviewer assignment strategies
- Label and milestone management
- Draft PR workflows

## PR Creation Workflow

### Pre-PR Checklist

- [ ] Branch is up-to-date with base branch
- [ ] All tests pass locally
- [ ] Code follows project style guidelines
- [ ] No console.log/debug statements
- [ ] No secrets or credentials committed
- [ ] Meaningful commit messages
- [ ] Self-reviewed the diff

### PR Size Guidelines

| Size | Lines Changed | Review Time | Recommendation |
|------|---------------|-------------|----------------|
| XS | < 50 | Minutes | Ideal |
| S | 50-200 | < 1 hour | Good |
| M | 200-400 | 1-2 hours | Acceptable |
| L | 400-800 | 2-4 hours | Consider splitting |
| XL | > 800 | 4+ hours | Split required |

## PR Title Format

```
<type>(<scope>): <description>

Examples:
- feat(auth): add OAuth2 login support
- fix(api): handle null response from payment service
- docs(readme): update installation instructions
- refactor(utils): extract date formatting helpers
```

### Title Rules

1. **Max 72 characters**
2. **Imperative mood**: "add" not "added"
3. **Lowercase after colon**
4. **No period at end**
5. **Include ticket reference** if applicable: `feat(auth): add login [PROJ-123]`

## PR Description Template

```markdown
## Summary
<!-- Brief description of changes (2-3 sentences) -->

## Changes
<!-- Bullet list of specific changes -->
-
-
-

## Related Issues
<!-- Link related issues -->
Closes #123
Refs #456

## Type of Change
<!-- Check relevant options -->
- [ ] Bug fix (non-breaking change fixing an issue)
- [ ] New feature (non-breaking change adding functionality)
- [ ] Breaking change (fix or feature causing existing functionality to change)
- [ ] Documentation update
- [ ] Refactoring (no functional changes)
- [ ] Performance improvement
- [ ] Test coverage improvement

## Testing
<!-- Describe testing performed -->
- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] Manual testing performed

## Test Plan
<!-- Steps to verify the changes -->
1.
2.
3.

## Screenshots
<!-- If applicable, add screenshots -->

## Checklist
- [ ] My code follows the project's style guidelines
- [ ] I have performed a self-review
- [ ] I have commented hard-to-understand areas
- [ ] I have updated documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests proving my fix/feature works
- [ ] All tests pass locally
```

## GitHub CLI Commands

### Create PR

```bash
# Basic PR creation
gh pr create --title "feat(auth): add OAuth login" --body "Description here"

# With template
gh pr create --title "feat(auth): add OAuth login" --body-file .github/PULL_REQUEST_TEMPLATE.md

# Draft PR
gh pr create --draft --title "WIP: feat(auth): add OAuth login"

# With reviewers
gh pr create --title "feat(auth): add OAuth login" \
  --reviewer user1,user2 \
  --assignee @me

# With labels
gh pr create --title "feat(auth): add OAuth login" \
  --label "enhancement,needs-review"

# With milestone
gh pr create --title "feat(auth): add OAuth login" \
  --milestone "v1.2.0"

# Full example with HEREDOC
gh pr create --title "feat(auth): add OAuth login" --body "$(cat <<'EOF'
## Summary
Add OAuth 2.0 authentication support with Google and GitHub providers.

## Changes
- Add OAuth configuration
- Implement callback handlers
- Add session management
- Include comprehensive tests

## Related Issues
Closes #123

## Test Plan
1. Click "Login with Google"
2. Complete OAuth flow
3. Verify session is created
4. Verify profile data is correct

EOF
)"
```

### Specify Base Branch

```bash
# Create PR against specific branch
gh pr create --base develop --title "feat: new feature"

# Create PR from specific branch
gh pr create --head feature/my-branch --base main
```

### Web Mode

```bash
# Open browser to create PR
gh pr create --web
```

## Auto-Generate Description

### From Commits

```bash
# Get commit messages for PR body
git log main..HEAD --pretty=format:"- %s" --reverse

# Get detailed commit info
git log main..HEAD --pretty=format:"### %s%n%b" --reverse
```

### From Diff

```bash
# Summary of changed files
git diff main --stat

# List of changed files
git diff main --name-only
```

## Reviewer Selection

### Guidelines

1. **Code owners**: Check CODEOWNERS file
2. **Domain experts**: Who knows this area?
3. **Recent contributors**: Who recently touched these files?
4. **Team rotation**: Balance review load

### Find Relevant Reviewers

```bash
# Who recently edited these files?
git log --pretty=format:"%an" -- src/auth/ | sort | uniq -c | sort -rn

# Who owns this code? (if CODEOWNERS exists)
cat .github/CODEOWNERS
```

## Labels Strategy

| Label | Color | Use Case |
|-------|-------|----------|
| `bug` | #d73a4a | Bug fixes |
| `enhancement` | #a2eeef | New features |
| `documentation` | #0075ca | Docs only |
| `breaking-change` | #e99695 | Breaking changes |
| `needs-review` | #fbca04 | Ready for review |
| `work-in-progress` | #7057ff | Not ready |
| `blocked` | #b60205 | Blocked by dependency |

## Draft PR Workflow

```bash
# Create as draft
gh pr create --draft --title "WIP: feature implementation"

# Mark ready for review
gh pr ready

# Convert back to draft
gh pr ready --undo
```

## Good vs Bad Examples

### Good PR

```markdown
Title: feat(auth): add Google OAuth login

## Summary
Implements Google OAuth 2.0 authentication, allowing users to sign in
with their Google accounts instead of email/password.

## Changes
- Add Google OAuth configuration in `config/oauth.js`
- Implement OAuth callback handler in `routes/auth.js`
- Add session persistence with 7-day expiry
- Create user profile from Google data
- Add comprehensive unit and integration tests

## Related Issues
Closes #123
Refs #100 (design doc)

## Test Plan
1. Navigate to /login
2. Click "Sign in with Google"
3. Complete Google OAuth flow
4. Verify redirect to dashboard
5. Verify user profile shows Google account info
6. Sign out and verify session cleared
```

### Bad PR

```markdown
Title: Update stuff

changes things
```

## Post-Creation Actions

```bash
# View created PR
gh pr view

# Open in browser
gh pr view --web

# Add more reviewers
gh pr edit --add-reviewer user3

# Add labels
gh pr edit --add-label "priority:high"

# Link to project
gh pr edit --add-project "Sprint 5"
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Analysis of changes to be included
2. Generated PR title
3. Complete PR description
4. Recommended reviewers
5. Suggested labels
6. Full `gh pr create` command
