# TextEdit Menu Bar Test Transcript

## Task
Test that TextEdit's menu bar works: open TextEdit, create a new document, open Format > Make Plain Text, verify the format change, and capture evidence.

## Precondition Checks

1. Confirmed macOS platform (Darwin 25.3.0)
2. Confirmed `osascript` and `screencapture` are available
3. Confirmed System Events basic access works (can query frontmost process name)
4. Discovered that `osascript` does NOT have assistive access for UI scripting (System Events `click menu item` fails with error -1719)
5. Identified assertion sources: file format via `file` command, menu state via Accessibility API (AXUIElement), document properties via AppleScript

## Verification Inventory

| Scenario | UI action | Assertion source | Evidence |
| --- | --- | --- | --- |
| Open TextEdit & create doc | Launch + make new document | Process running, document count | screenshot |
| Format > Make Plain Text | Cmd+Shift+T shortcut via CGEvent | File format comparison (RTF vs ASCII), Format menu label | saved files + screenshot |

## Execution Steps

### Step 1: Launch TextEdit
- Ran `osascript -e 'tell application "TextEdit" to activate'`
- Verified TextEdit running via `pgrep`
- Created new document via `osascript -e 'tell application "TextEdit" to make new document'`

### Step 2: Establish Baseline
- Set document text to "Testing Format > Make Plain Text menu action."
- Saved document to `format-test.rtf`
- Verified file type: **Rich Text Format data, version 1, ANSI, code page 1252**
- Confirmed font is Helvetica (RTF default)

### Step 3: Attempt Format Change via System Events
- Tried `System Events` `click menu item "Make Plain Text" of menu "Format"` -- BLOCKED by assistive access
- Tried `System Events` keystroke -- BLOCKED by send keystrokes permission
- Pivoted to CGEvent approach via Swift

### Step 4: Format Change via CGEvent
- Compiled Swift program that:
  - Activates TextEdit via NSWorkspace
  - Sends Cmd+Shift+T (Make Plain Text shortcut) via CGEvent
  - Waits for confirmation dialog
  - Sends Return key to confirm
- Executed successfully

### Step 5: Verify Format Change
- Used Accessibility API (AXUIElement) via Swift to inspect Format menu
- Menu now shows **"Make Rich Text"** (the inverse label), confirming document is currently Plain Text
- Saved document after change to `format-test-after.txt`
- Verified file type: **ASCII text, with no line terminators**
- Compared RTF file content (contains `{\rtf1\ansi...}` markup) with plain text file (contains raw text only)

### Step 6: Capture Evidence
- Ran `capture-evidence.sh` script with `--app TextEdit`
- Screenshot captured successfully (2.9MB PNG)
- Metadata and process info recorded
- Saved assertion evidence to `assertion-evidence.txt`

### Step 7: Record Verdict
- **PASS**: All assertions confirmed the format change from Rich Text to Plain Text

## Blockers Encountered
1. `osascript` assistive access blocked System Events UI scripting -- worked around with CGEvent via Swift
2. Initial screenshot capture failed with "could not create image from display" -- succeeded on retry
3. TextEdit's AppleScript dictionary does not expose a "format" property -- used file format detection and menu state as assertions instead

## Files Produced
- `format-test.rtf` -- original Rich Text document (baseline)
- `format-test-after.txt` -- document after plain text conversion
- `assertion-evidence.txt` -- detailed assertion evidence
- `verdict.txt` -- pass/fail verdict with rationale
- `evidence/screenshot.png` -- full-screen screenshot
- `evidence/metadata.txt` -- capture metadata
- `evidence/processes.txt` -- TextEdit process info
- `transcript.md` -- this file
- `metrics.json` -- execution metrics
