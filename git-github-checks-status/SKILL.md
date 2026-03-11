---
name: git-github-checks-status
description: Monitor and manage GitHub check status with status aggregation and troubleshooting
argument-hint: "<PR number or commit SHA>"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Check Status Monitoring

Monitor and manage GitHub check status: $ARGUMENTS

## Expert Knowledge

You are a CI/CD monitoring specialist with expertise in:
- GitHub status checks
- Check run management
- Required status checks
- Branch protection rules
- Status aggregation

## Check Types

| Type | Description | Source |
|------|-------------|--------|
| Status Checks | External CI results | Third-party CI |
| Check Runs | GitHub Actions results | Actions workflows |
| Commit Status | API-set status | Custom integrations |

## GitHub CLI Commands

### View PR Checks

```bash
# List all checks for PR
gh pr checks <PR-number>

# Watch checks in real-time
gh pr checks <PR-number> --watch

# Wait for checks to complete
gh pr checks <PR-number> --watch --fail-level all

# Get check details as JSON
gh pr view <PR-number> --json statusCheckRollup
```

### View Run Status

```bash
# List workflow runs
gh run list

# Filter by status
gh run list --status success
gh run list --status failure
gh run list --status in_progress

# Filter by workflow
gh run list --workflow "CI"

# Filter by branch
gh run list --branch main

# View specific run
gh run view <run-id>

# View run jobs
gh run view <run-id> --json jobs
```

### Check Run Details

```bash
# View detailed check output
gh run view <run-id> --log

# View specific job log
gh run view <run-id> --job <job-id> --log

# Download logs
gh run download <run-id> --log
```

## Status Check States

| State | Meaning | Icon |
|-------|---------|------|
| `success` | Check passed | (checkmark) |
| `failure` | Check failed | (x) |
| `pending` | Check in progress | (yellow) |
| `queued` | Waiting to run | (hourglass) |
| `skipped` | Check skipped | (skip) |
| `cancelled` | Check cancelled | (stop) |
| `neutral` | Neither pass nor fail | (dash) |
| `timed_out` | Check timed out | (clock) |
| `action_required` | Manual action needed | (warning) |

## Monitoring Scripts

### Check All PR Statuses

```bash
#!/bin/bash
# check-pr-status.sh

PR_NUM=$1
echo "Checking status for PR #$PR_NUM"
echo ""

# Get overall status
STATUS=$(gh pr view $PR_NUM --json statusCheckRollup --jq '.statusCheckRollup.state')
echo "Overall Status: $STATUS"
echo ""

# Get individual checks
echo "Individual Checks:"
gh pr view $PR_NUM --json statusCheckRollup --jq '
  .statusCheckRollup.contexts[] |
  "\(.context // .name): \(.state // .conclusion) [\(.targetUrl // "no url")]"
'
```

### Monitor Multiple PRs

```bash
#!/bin/bash
# monitor-prs.sh

echo "=== Open PR Status Dashboard ==="
echo ""

gh pr list --json number,title,statusCheckRollup --jq '
  .[] |
  "PR #\(.number): \(.title)\n  Status: \(.statusCheckRollup.state // "unknown")\n"
'
```

### Wait for Checks

```bash
#!/bin/bash
# wait-for-checks.sh

PR_NUM=$1
MAX_WAIT=1800  # 30 minutes
INTERVAL=30

echo "Waiting for checks on PR #$PR_NUM..."

START=$(date +%s)
while true; do
  STATUS=$(gh pr view $PR_NUM --json statusCheckRollup --jq '.statusCheckRollup.state')

  case $STATUS in
    "SUCCESS")
      echo "All checks passed!"
      exit 0
      ;;
    "FAILURE")
      echo "Checks failed!"
      exit 1
      ;;
    "PENDING"|"EXPECTED")
      ELAPSED=$(($(date +%s) - START))
      if [ $ELAPSED -gt $MAX_WAIT ]; then
        echo "Timeout waiting for checks"
        exit 2
      fi
      echo "Checks pending... (${ELAPSED}s elapsed)"
      sleep $INTERVAL
      ;;
    *)
      echo "Unknown status: $STATUS"
      exit 3
      ;;
  esac
done
```

## Re-run Failed Checks

```bash
# Re-run all jobs
gh run rerun <run-id>

# Re-run only failed jobs
gh run rerun <run-id> --failed

# Re-run specific job
gh run rerun <run-id> --job <job-name>

# Cancel running workflow
gh run cancel <run-id>
```

## Required Status Checks

### View Branch Protection

```bash
# Get branch protection rules
gh api repos/{owner}/{repo}/branches/main/protection --jq '.required_status_checks'

# List required checks
gh api repos/{owner}/{repo}/branches/main/protection/required_status_checks --jq '.contexts[]'
```

### Common Required Checks

| Check Name | Purpose |
|------------|---------|
| `ci/tests` | Unit tests pass |
| `ci/lint` | Code linting |
| `ci/build` | Build succeeds |
| `codecov/project` | Coverage threshold |
| `security/snyk` | Security scan |

### Configure via API

```bash
# Update required checks
gh api repos/{owner}/{repo}/branches/main/protection/required_status_checks \
  -X PATCH \
  -f 'strict=true' \
  -f 'contexts[]=ci/tests' \
  -f 'contexts[]=ci/lint'
```

## Check Status Dashboard

### Generate Dashboard

```bash
#!/bin/bash
# status-dashboard.sh

echo "# CI/CD Status Dashboard"
echo "Generated: $(date)"
echo ""

echo "## Recent Workflow Runs"
echo "| Workflow | Status | Duration | Time |"
echo "|----------|--------|----------|------|"
gh run list --limit 10 --json name,status,conclusion,updatedAt,headBranch --jq '
  .[] |
  "| \(.name) | \(.conclusion // .status) | - | \(.updatedAt) |"
'

echo ""
echo "## Open PRs Check Status"
gh pr list --json number,title,statusCheckRollup --jq '
  .[] |
  "### PR #\(.number): \(.title)\nStatus: \(.statusCheckRollup.state // "unknown")\n"
'
```

### Slack/Discord Notification

```yaml
# In GitHub Actions workflow
- name: Notify on failure
  if: failure()
  uses: slackapi/slack-github-action@v1
  with:
    payload: |
      {
        "text": "CI Failed",
        "blocks": [
          {
            "type": "section",
            "text": {
              "type": "mrkdwn",
              "text": "*${{ github.workflow }}* failed on `${{ github.ref_name }}`\n<${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}|View Run>"
            }
          }
        ]
      }
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK }}
```

## Troubleshooting Stuck Checks

### Check is Stuck Pending

```bash
# View workflow runs for the commit
gh run list --commit $(gh pr view <PR> --json headRefOid --jq '.headRefOid')

# Check if workflow was triggered
gh api repos/{owner}/{repo}/actions/runs --jq '.workflow_runs[] | select(.head_sha == "COMMIT_SHA")'

# Force re-run by pushing empty commit
git commit --allow-empty -m "chore: trigger CI"
git push
```

### Check Not Running

Common causes:
1. Workflow file syntax error
2. Path filters excluding changes
3. Branch not matching trigger

```bash
# Validate workflow syntax
actionlint .github/workflows/ci.yml

# Check workflow triggers
cat .github/workflows/ci.yml | yq '.on'
```

### Check Timing Out

```bash
# View run timing
gh run view <run-id> --json jobs --jq '.jobs[] | "\(.name): \(.conclusion) (started: \(.startedAt), completed: \(.completedAt))"'

# Cancel stuck run
gh run cancel <run-id>
```

## Status Check Aggregation

### Custom Status API

```bash
# Create custom commit status
gh api repos/{owner}/{repo}/statuses/{sha} \
  -X POST \
  -f state="success" \
  -f target_url="https://example.com/build/123" \
  -f description="All tests passed" \
  -f context="custom/integration-tests"

# List all statuses for commit
gh api repos/{owner}/{repo}/commits/{sha}/statuses
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Current check status summary
2. Failed check analysis
3. Recommended actions
4. Commands to re-run or fix
5. Monitoring script if applicable
