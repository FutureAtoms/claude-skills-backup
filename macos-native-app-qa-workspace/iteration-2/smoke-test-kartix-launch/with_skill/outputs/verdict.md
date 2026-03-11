# Kartix.app Launch Smoke Test Verdict

**Verdict: PASS**

## Scenario

Verify that Kartix.app launches correctly on macOS, the main window appears, the app process is running, and startup logs/state files are created.

## Action

1. Confirmed Kartix.app is installed at `/Applications/Kartix.app` (symlink to debug bundle at `/Users/abhilashchadhar/uncloud/taurminal/src-tauri/target/debug/bundle/macos/Kartix.app`).
2. Killed any existing Kartix processes to ensure a clean state.
3. Launched Kartix.app via `open /Applications/Kartix.app`.
4. Activated the app via AppleScript and confirmed it became the frontmost process.
5. Verified the main window appeared with correct properties via System Events.

## Assertions (all passed)

| Assertion | Source | Result |
|-----------|--------|--------|
| Kartix process is running | `pgrep -x kartix` | PID 26152 found |
| App is frontmost | System Events query | frontmost_app=kartix |
| Main window exists | System Events window count | count=1, name="Kartix", size=1200x800 |
| "Kartix started" in log | log-assert.sh | 6 matches (multiple launches today) |
| "pty session created" in log | log-assert.sh | 6 matches |
| "database initialized" in log | log-assert.sh | 12 matches |
| DB migrations succeeded | sqlite-assert.sh (migrations table) | 1 successful migration |
| No ERROR logs | grep for ERROR level | None found |
| No WARN logs | grep for WARN level | None found |
| Config file exists | File check | kartix.toml present |
| SQLite DB exists | File check | kartix.db present (45 KB) |

## Startup Sequence (from logs)

Each launch follows this exact sequence with no errors:
1. `logging initialized` - Log directory set up at `~/Library/Application Support/com.kartix.terminal/logs`
2. `database initialized` - SQLite DB at `~/Library/Application Support/com.kartix.terminal/kartix.db`
3. `Kartix started` - App startup complete
4. `pty session created` - Initial terminal PTY session created with `/opt/homebrew/bin/zsh`

## Files Created on Startup

| Path | Purpose |
|------|---------|
| `~/Library/Application Support/com.kartix.terminal/kartix.db` | SQLite database (sessions, tabs, command history, app state, migrations) |
| `~/Library/Application Support/com.kartix.terminal/kartix.toml` | Configuration (terminal settings, appearance, keybindings, agents) |
| `~/Library/Application Support/com.kartix.terminal/logs/kartix.YYYY-MM-DD.log` | Daily JSON-structured log files |
| `~/Library/Caches/com.kartix.terminal/WebKit/` | WebKit cache (Tauri framework) |

## Evidence

- `screenshot.png` / `kartix-launch-screenshot.png` - Kartix running with terminal visible
- `logs/kartix.2026-03-10.log.*` - Copied startup log
- `db/kartix.db.*` - Copied database snapshot
- `kartix.toml` - Copied configuration
- `metadata.txt` - Capture metadata (accessibility=ok, screen_recording=ok)
- `processes.txt` - Running process info
- `pre-state.txt` - Pre-test file system state scan

## App Details

- **Bundle ID**: com.kartix.terminal
- **Version**: 0.1.0
- **Framework**: Tauri (Rust + WebKit)
- **Window**: 1200x800 at position (428, 147)
- **Shell**: /opt/homebrew/bin/zsh
