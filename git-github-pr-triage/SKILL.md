---
name: git-github-pr-triage
description: Organize and prioritize pull requests for efficient review with workload balancing
argument-hint: "<PR number or triage action>"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Pull Request Triage

Organize and prioritize pull requests for efficient review: $ARGUMENTS

## Expert Knowledge

You are a PR triage specialist with expertise in:
- PR prioritization strategies
- Reviewer assignment algorithms
- Review workload balancing
- Stale PR management
- Merge queue optimization

## PR Triage Framework

### Priority Matrix

| Impact | Urgency | Priority | SLA |
|--------|---------|----------|-----|
| High | High | P0 - Critical | < 4 hours |
| High | Low | P1 - High | < 24 hours |
| Low | High | P2 - Medium | < 48 hours |
| Low | Low | P3 - Low | < 1 week |

### Priority Indicators

| Indicator | Impact Level |
|-----------|--------------|
| Security fix | Critical |
| Production bug | High |
| Blocking other PRs | High |
| Feature completion | Medium |
| Documentation | Low |
| Chore/Maintenance | Low |

## GitHub CLI Commands

### List PRs

```bash
# All open PRs
gh pr list

# PRs needing review
gh pr list --search "is:open review:required"

# PRs you need to review
gh pr list --search "is:open review-requested:@me"

# PRs by author
gh pr list --author username

# PRs with specific labels
gh pr list --label "priority:high"

# Draft PRs
gh pr list --draft

# Ready for review
gh pr list --search "is:open draft:false"

# Oldest first (stale)
gh pr list --search "is:open sort:created-asc"

# Recently updated
gh pr list --search "is:open sort:updated-desc"

# JSON output for scripting
gh pr list --json number,title,author,labels,reviewRequests,updatedAt
```

### Triage Actions

```bash
# Assign reviewers
gh pr edit 123 --add-reviewer reviewer1,reviewer2

# Add labels
gh pr edit 123 --add-label "priority:high,needs-review"

# Set milestone
gh pr edit 123 --milestone "v1.2.0"

# Add to project
gh pr edit 123 --add-project "Sprint 5"

# Request review from team
gh pr edit 123 --add-reviewer @org/team-name
```

### Check PR Status

```bash
# View PR details
gh pr view 123

# Check CI status
gh pr checks 123

# View reviews
gh pr view 123 --json reviews --jq '.reviews[].state'

# View review requests
gh pr view 123 --json reviewRequests
```

## Reviewer Assignment

### Assignment Strategies

| Strategy | Description | Best For |
|----------|-------------|----------|
| Round Robin | Rotate through team | Equal distribution |
| Code Owners | Based on file paths | Domain expertise |
| Load Balanced | Based on current load | Prevent burnout |
| Random | Random selection | Small teams |
| Expertise | Based on history | Complex changes |

### CODEOWNERS File

```
# .github/CODEOWNERS

# Default owner
* @default-team

# By directory
/src/auth/ @auth-team
/src/api/ @api-team
/docs/ @docs-team

# By file type
*.js @frontend-team
*.py @backend-team

# Specific files
package.json @devops-team
Dockerfile @devops-team
```

### Load Balancing Script

```bash
# Get current review load
gh pr list --search "is:open review-requested:user1" --json number | jq length
gh pr list --search "is:open review-requested:user2" --json number | jq length

# Assign to least loaded reviewer
REVIEWERS=("user1" "user2" "user3")
MIN_LOAD=999
SELECTED=""

for reviewer in "${REVIEWERS[@]}"; do
  load=$(gh pr list --search "is:open review-requested:$reviewer" --json number | jq length)
  if [ $load -lt $MIN_LOAD ]; then
    MIN_LOAD=$load
    SELECTED=$reviewer
  fi
done

gh pr edit 123 --add-reviewer $SELECTED
```

## Triage Workflow

### Daily Triage

```bash
# 1. Check new PRs (no labels)
gh pr list --search "is:open no:label created:>$(date -v-1d +%Y-%m-%d)"

# 2. Check PRs needing review
gh pr list --search "is:open review:required draft:false"

# 3. Check stale PRs (no updates in 7 days)
gh pr list --search "is:open updated:<$(date -v-7d +%Y-%m-%d)"

# 4. Check blocked PRs
gh pr list --label "blocked"

# 5. Check PRs with failing CI
gh pr list --json number,title --jq '.[] | select(.statusCheckRollup != "SUCCESS")'
```

### Triage Labels

| Label | Purpose | Color |
|-------|---------|-------|
| `needs-triage` | New, unreviewed | Yellow |
| `needs-review` | Ready for review | Green |
| `needs-work` | Changes requested | Orange |
| `needs-info` | Waiting for author | Purple |
| `blocked` | Blocked by dependency | Red |
| `ready-to-merge` | Approved, checks pass | Green |

### Apply Triage Labels

```bash
# New PR triage
gh pr edit 123 \
  --remove-label "needs-triage" \
  --add-label "needs-review,size:medium"

# After review with changes
gh pr edit 123 \
  --remove-label "needs-review" \
  --add-label "needs-work"

# Ready to merge
gh pr edit 123 \
  --remove-label "needs-review" \
  --add-label "ready-to-merge"
```

## PR Size Classification

### Size Labels

| Size | Lines Changed | Label |
|------|---------------|-------|
| XS | < 10 | `size:xs` |
| S | 10-50 | `size:s` |
| M | 50-200 | `size:m` |
| L | 200-500 | `size:l` |
| XL | > 500 | `size:xl` |

### Auto-Size Label Script

```bash
#!/bin/bash
# Add size label based on changes

PR_NUM=$1
ADDITIONS=$(gh pr view $PR_NUM --json additions --jq '.additions')
DELETIONS=$(gh pr view $PR_NUM --json deletions --jq '.deletions')
TOTAL=$((ADDITIONS + DELETIONS))

if [ $TOTAL -lt 10 ]; then
  SIZE="size:xs"
elif [ $TOTAL -lt 50 ]; then
  SIZE="size:s"
elif [ $TOTAL -lt 200 ]; then
  SIZE="size:m"
elif [ $TOTAL -lt 500 ]; then
  SIZE="size:l"
else
  SIZE="size:xl"
fi

gh pr edit $PR_NUM --add-label "$SIZE"
echo "PR #$PR_NUM: $TOTAL lines changed, labeled as $SIZE"
```

## Stale PR Management

### Identify Stale PRs

```bash
# PRs with no activity in 14 days
gh pr list --search "is:open updated:<$(date -v-14d +%Y-%m-%d)"

# PRs with no review in 7 days
gh pr list --search "is:open review:none created:<$(date -v-7d +%Y-%m-%d)"

# Draft PRs older than 30 days
gh pr list --search "is:open draft:true created:<$(date -v-30d +%Y-%m-%d)"
```

### Stale PR Actions

```bash
# Add stale label
gh pr edit 123 --add-label "stale"

# Comment on stale PR
gh pr comment 123 --body "$(cat <<'EOF'
This PR has been inactive for 14 days.

Please update or let us know if you need help. If no activity in 7 more days, this PR may be closed.

/cc @author
EOF
)"

# Close stale PR
gh pr close 123 --comment "Closing due to inactivity. Feel free to reopen if still relevant."
```

## Triage Dashboard

### Generate Report

```bash
#!/bin/bash
# Daily triage report

echo "# PR Triage Report - $(date +%Y-%m-%d)"
echo ""

echo "## Summary"
echo "- Open PRs: $(gh pr list --state open --json number | jq length)"
echo "- Draft PRs: $(gh pr list --draft --json number | jq length)"
echo "- Ready for review: $(gh pr list --search 'is:open draft:false review:required' --json number | jq length)"
echo ""

echo "## Needs Immediate Attention"
gh pr list --label "priority:critical,priority:high" --json number,title,author --jq '.[] | "- #\(.number): \(.title) (@\(.author.login))"'
echo ""

echo "## Stale PRs (>7 days)"
gh pr list --search "is:open updated:<$(date -v-7d +%Y-%m-%d)" --json number,title,updatedAt --jq '.[] | "- #\(.number): \(.title) (last update: \(.updatedAt))"'
echo ""

echo "## Review Load"
for reviewer in user1 user2 user3; do
  count=$(gh pr list --search "is:open review-requested:$reviewer" --json number | jq length)
  echo "- $reviewer: $count pending reviews"
done
```

## Deliverables

For: $ARGUMENTS

Provide:
1. PR prioritization assessment
2. Recommended reviewers with rationale
3. Labels and metadata to apply
4. Any blockers or dependencies identified
5. Commands to execute triage actions
