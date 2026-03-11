# Kartix Launch Smoke Test Verdict

## Overall Verdict: PASS

Kartix.app launches correctly, creates its main window, runs without errors, and produces the expected startup log sequence and state files.

## Scenario: Kartix.app Launch and Smoke Test

| Check | Result | Detail |
|-------|--------|--------|
| Process starts | PASS | PID 11876 at /Applications/Kartix.app/Contents/MacOS/kartix |
| App becomes frontmost | PASS | `osascript` confirmed Kartix (process name "kartix") is frontmost after activate |
| Log: "logging initialized" | PASS | Found in kartix.2026-03-10.log (1 match) |
| Log: "database initialized" | PASS | Found in kartix.2026-03-10.log (2 matches) |
| Log: "Kartix started" | PASS | Found in kartix.2026-03-10.log (1 match) |
| Log: "pty session created" | PASS | Found in kartix.2026-03-10.log (1 match) |
| No ERROR-level log entries | PASS | 0 error-level entries in startup log |
| Config file exists | PASS | kartix.toml present at Application Support/com.kartix.terminal/ |
| Database file exists | PASS | kartix.db present with valid schema and migrations |
| DB migrations applied | PASS | _sqlx_migrations table has at least 1 row |
| Screenshot captured | BLOCKED | Screen Recording permission denied for osascript/screencapture |

## Assertion Sources Used

1. **App log** (`~/Library/Application Support/com.kartix.terminal/logs/kartix.2026-03-10.log`): Confirmed full startup sequence with no errors.
2. **SQLite database** (`~/Library/Application Support/com.kartix.terminal/kartix.db`): Tables (sessions, command_history, tab_state, app_state, _sqlx_migrations) present and migrations applied.
3. **Config file** (`~/Library/Application Support/com.kartix.terminal/kartix.toml`): Version 1 config with terminal, appearance, keybindings, agents, and checkpoints sections.
4. **Process listing**: Kartix process confirmed running at PID 11876.
5. **Frontmost check**: Kartix confirmed as frontmost app after activation.

## Limitations

- Screenshot capture was blocked due to Screen Recording permission not being granted to the terminal/osascript. This means visual evidence of the window is not available, but all non-visual assertions passed.
- System Events UI scripting (for reading window title, position, size) was blocked due to Accessibility permission for osascript specifically (the basic frontmost check works but detailed property queries do not).

## Files on Startup

Kartix creates the following files/directories on startup:

| Path | Type | Purpose |
|------|------|---------|
| `~/Library/Application Support/com.kartix.terminal/kartix.db` | SQLite DB | Sessions, command history, tab state, app state, migrations |
| `~/Library/Application Support/com.kartix.terminal/kartix.toml` | TOML config | Terminal settings, appearance, keybindings, agent CLI paths |
| `~/Library/Application Support/com.kartix.terminal/logs/kartix.<date>.log` | JSON log | Daily rotated structured log with startup events |
| `~/Library/Caches/com.kartix.terminal/` | Cache dir | WebKit cache (Tauri webview) |
| `~/Library/Caches/kartix/` | Cache dir | Additional WebKit cache |
