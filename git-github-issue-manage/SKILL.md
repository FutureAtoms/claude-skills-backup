---
name: git-github-issue-manage
description: Create and manage GitHub issues effectively with labels, milestones, and triage workflows
argument-hint: "<issue description or action>"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# GitHub Issues Management

Create and manage GitHub issues effectively: $ARGUMENTS

## Expert Knowledge

You are a GitHub Issues specialist with expertise in:
- Issue creation and formatting
- Label and milestone management
- Issue triage workflows
- Project board integration
- Issue linking and references

## Issue Lifecycle

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Created   │───▶│   Triaged   │───▶│ In Progress │───▶│   Closed    │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
       │                  │                  │                  │
       │                  │                  │                  │
       ▼                  ▼                  ▼                  ▼
  needs-triage       prioritized        assigned          resolved
```

## GitHub CLI Commands

### Create Issues

```bash
# Basic issue
gh issue create --title "Bug: Login fails" --body "Description here"

# With labels and assignees
gh issue create \
  --title "Bug: Login fails on mobile" \
  --body "Description" \
  --label "bug,priority:high" \
  --assignee username

# With milestone
gh issue create \
  --title "Feature: Dark mode" \
  --milestone "v1.2.0"

# Interactive mode
gh issue create

# From file
gh issue create --title "Bug report" --body-file issue-body.md

# With HEREDOC
gh issue create --title "feat: Add OAuth login" --body "$(cat <<'EOF'
## Summary
Add OAuth 2.0 authentication support.

## Requirements
- [ ] Google OAuth
- [ ] GitHub OAuth
- [ ] Session management

## Acceptance Criteria
- User can sign in with Google
- User can sign in with GitHub
- Sessions persist for 7 days

## Design
See [Figma mockup](link)

## Notes
Consider using passport.js
EOF
)"
```

### List Issues

```bash
# List open issues
gh issue list

# List with filters
gh issue list --state open
gh issue list --state closed
gh issue list --state all

# Filter by label
gh issue list --label "bug"
gh issue list --label "bug,priority:high"

# Filter by assignee
gh issue list --assignee @me
gh issue list --assignee username

# Filter by milestone
gh issue list --milestone "v1.2.0"

# Filter by author
gh issue list --author username

# Search
gh issue list --search "login in:title"

# Limit results
gh issue list --limit 50

# JSON output
gh issue list --json number,title,labels
```

### View Issues

```bash
# View issue details
gh issue view 123

# View in browser
gh issue view 123 --web

# View comments
gh issue view 123 --comments

# JSON output
gh issue view 123 --json title,body,labels,assignees
```

### Update Issues

```bash
# Edit title
gh issue edit 123 --title "New title"

# Edit body
gh issue edit 123 --body "New description"
gh issue edit 123 --body-file updated-body.md

# Add labels
gh issue edit 123 --add-label "priority:high"

# Remove labels
gh issue edit 123 --remove-label "needs-triage"

# Add assignees
gh issue edit 123 --add-assignee username1,username2

# Remove assignees
gh issue edit 123 --remove-assignee username

# Set milestone
gh issue edit 123 --milestone "v1.2.0"

# Add to project
gh issue edit 123 --add-project "Sprint 5"
```

### Close/Reopen Issues

```bash
# Close issue
gh issue close 123

# Close with comment
gh issue close 123 --comment "Fixed in PR #456"

# Close as not planned
gh issue close 123 --reason "not planned"

# Reopen issue
gh issue reopen 123
```

### Comment on Issues

```bash
# Add comment
gh issue comment 123 --body "Working on this"

# Add comment from file
gh issue comment 123 --body-file response.md

# Edit last comment
gh issue comment 123 --edit-last --body "Updated response"
```

## Issue Templates

### Bug Report

```markdown
## Bug Description
[Clear description of the bug]

## Steps to Reproduce
1. Go to...
2. Click on...
3. See error

## Expected Behavior
[What should happen]

## Actual Behavior
[What actually happens]

## Environment
- OS: [e.g., iOS 17.2]
- Device: [e.g., iPhone 15]
- App Version: [e.g., 1.2.3]

## Screenshots
[If applicable]

## Additional Context
[Any other information]
```

### Feature Request

```markdown
## Summary
[Brief description of the feature]

## Problem
[What problem does this solve?]

## Proposed Solution
[How would this work?]

## Alternatives Considered
[Other approaches you've thought about]

## Additional Context
[Mockups, examples, etc.]
```

## Label System

### Recommended Labels

| Category | Labels | Color |
|----------|--------|-------|
| Type | `bug`, `feature`, `enhancement`, `docs` | Various |
| Priority | `priority:critical`, `priority:high`, `priority:medium`, `priority:low` | Red gradient |
| Status | `needs-triage`, `in-progress`, `blocked`, `ready-for-review` | Yellow/Orange |
| Area | `area:frontend`, `area:backend`, `area:mobile`, `area:api` | Blue |
| Effort | `effort:small`, `effort:medium`, `effort:large` | Green |
| Other | `good-first-issue`, `help-wanted`, `duplicate`, `wontfix` | Gray |

### Create Labels

```bash
# Create label
gh label create "priority:high" --color "d73a4a" --description "High priority issue"

# List labels
gh label list

# Edit label
gh label edit "bug" --color "ff0000" --description "Something isn't working"

# Delete label
gh label delete "old-label" --yes
```

## Milestones

```bash
# Create milestone
gh api repos/{owner}/{repo}/milestones \
  -f title="v1.2.0" \
  -f description="Feature release" \
  -f due_on="2024-03-01T00:00:00Z"

# List milestones
gh api repos/{owner}/{repo}/milestones

# Close milestone
gh api repos/{owner}/{repo}/milestones/{milestone_number} \
  -X PATCH -f state="closed"
```

## Issue Linking

### In Commit Messages

```bash
git commit -m "fix: resolve login issue

Fixes #123"
```

### In PR Descriptions

```markdown
Closes #123
Fixes #456
Resolves #789
Refs #100  # Reference without closing
```

### Cross-Repository

```markdown
Fixes owner/repo#123
Refs organization/other-repo#456
```

## Triage Workflow

### 1. New Issue Arrives

```bash
# View new issues
gh issue list --label "needs-triage"
```

### 2. Assess and Label

```bash
# Add type and priority
gh issue edit 123 \
  --add-label "bug,priority:high,area:auth" \
  --remove-label "needs-triage"
```

### 3. Assign

```bash
# Assign to team member
gh issue edit 123 --add-assignee developer1

# Add to milestone
gh issue edit 123 --milestone "v1.2.0"
```

### 4. Track Progress

```bash
# Add to project board
gh issue edit 123 --add-project "Sprint 5"

# Update status
gh issue edit 123 --add-label "in-progress"
```

## Issue Search

### Search Operators

| Operator | Example | Description |
|----------|---------|-------------|
| `in:title` | `login in:title` | Search in title |
| `in:body` | `error in:body` | Search in body |
| `is:open` | `is:open` | Open issues |
| `is:closed` | `is:closed` | Closed issues |
| `label:` | `label:bug` | Has label |
| `author:` | `author:username` | Created by |
| `assignee:` | `assignee:username` | Assigned to |
| `mentions:` | `mentions:username` | Mentions user |
| `milestone:` | `milestone:"v1.2.0"` | In milestone |
| `created:` | `created:>2024-01-01` | Created after |
| `updated:` | `updated:>2024-01-01` | Updated after |
| `no:` | `no:assignee` | Missing field |

### Search Examples

```bash
# Open bugs without assignee
gh issue list --search "is:open label:bug no:assignee"

# High priority this month
gh issue list --search "label:priority:high created:>2024-02-01"

# My assigned issues
gh issue list --search "is:open assignee:@me"

# Stale issues
gh issue list --search "is:open updated:<2024-01-01"
```

## Bulk Operations

```bash
# Close multiple issues
for i in 1 2 3 4 5; do
  gh issue close $i --comment "Closing as duplicate of #100"
done

# Add label to multiple issues
gh issue list --label "bug" --json number --jq '.[].number' | \
  xargs -I {} gh issue edit {} --add-label "needs-review"

# Assign issues from search
gh issue list --search "is:open label:bug no:assignee" --json number --jq '.[].number' | \
  head -5 | xargs -I {} gh issue edit {} --add-assignee developer1
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Well-formatted issue content
2. Appropriate labels and metadata
3. `gh issue` commands to execute
4. Linked issues/PRs if applicable
5. Follow-up actions recommended
