# Transcript: Kartix Launch Smoke Test

## Date: 2026-03-10

## Step 1: Read SKILL.md and Understand Workflow
- Read `/Users/abhilashchadhar/.claude/skills/macos-native-app-qa/SKILL.md`
- Identified the workflow: drive app -> assert against logs/hooks/db/files -> capture screenshots -> record verdict
- Listed available scripts: `run-applescript.sh`, `capture-evidence.sh`, `log-assert.sh`, `sqlite-assert.sh`

## Step 2: Verify Preconditions
- Confirmed macOS platform
- Confirmed `osascript` and `screencapture` are available
- Confirmed Kartix.app exists at `/Applications/Kartix.app`
- Confirmed basic System Events accessibility works (frontmost app query succeeded)
- Checked for AppleScript dictionary: Kartix has no rich sdef dictionary

## Step 3: Build Verification Inventory

| Scenario | UI action | Assertion source | Evidence |
|----------|-----------|------------------|----------|
| App launches | `tell application "Kartix" to activate` | Process list, log file | screenshot + log copy |
| Main window appears | Activate + frontmost check | System Events frontmost query | screenshot |
| Startup log sequence | Launch app | Log entries: logging init, db init, started, pty | log copy |
| No startup errors | Launch app | Absence of ERROR log entries | log copy |
| State files created | Launch app | File existence checks | file listing, db backup |

## Step 4: Identify Assertion Sources
- Found Kartix state directory: `~/Library/Application Support/com.kartix.terminal/`
- Found log directory with daily rotated logs
- Found SQLite database `kartix.db` with tables: `_sqlx_migrations`, `sessions`, `command_history`, `tab_state`, `app_state`
- Found config file `kartix.toml`
- Analyzed existing log from 2026-03-09 to understand expected startup sequence:
  1. `logging initialized`
  2. `database initialized`
  3. `Kartix started`
  4. `pty session created`

## Step 5: Quit Existing Kartix Instance
- Kartix was already running (PID 20059)
- Sent quit command: `tell application "Kartix" to quit`
- Waited 3 seconds and confirmed process was no longer running
- Verified no new log file existed for today's date yet

## Step 6: Fresh Launch
- Launched Kartix: `tell application "Kartix" to activate`
- Waited 5 seconds for full startup
- Confirmed new process started: PID 11876
- Confirmed new log file created: `kartix.2026-03-10.log`

## Step 7: Verify App Is Frontmost
- Activated Kartix and checked frontmost status
- `System Events` confirmed frontmost process is "kartix"

## Step 8: Run Log Assertions
All four startup marker assertions passed:
- `logging initialized`: 1 match
- `database initialized`: 2 matches
- `Kartix started`: 1 match
- `pty session created`: 1 match
- ERROR-level entries: 0 matches (good -- no errors)

## Step 9: Run State File Assertions
- `kartix.toml` exists: PASS
- `kartix.db` exists: PASS
- DB migrations count >= 1: PASS

## Step 10: Capture Evidence
- Ran `capture-evidence.sh` with `--app Kartix`, log and db paths
- Screenshot capture was blocked (Screen Recording permission denied)
- Process info captured: PID 11876
- Log file copied to outputs
- Database backed up to outputs
- Metadata recorded

## Step 11: Record Verdict
- Overall: PASS (with screenshot evidence BLOCKED due to permissions)
- All non-visual assertions passed
- No errors in startup log
- App is running and was confirmed frontmost

## Permissions Notes
- Screen Recording: BLOCKED for screencapture
- System Events detailed UI scripting: BLOCKED (error -25211) for reading window properties
- System Events basic queries (frontmost app name): WORKS
- AppleScript activate: WORKS
