# Claude Code Skills Backup

Portable backup of all Claude Code user-level skills and commands. Clone this repo on any new machine to instantly restore your full Claude Code setup.

## Quick Restore

```bash
# Clone this repo
git clone https://github.com/FutureAtoms/claude-skills-backup.git

# Run the restore script
cd claude-skills-backup
./restore.sh
```

## Manual Restore

```bash
# Copy skills
cp -r */SKILL.md respective dirs to ~/.claude/skills/

# Or use the granular approach - copy only what you need:
cp -r git-github-* ~/.claude/skills/
cp -r react-native-* ~/.claude/skills/
cp -r ui-ux-* ~/.claude/skills/
```

## What's Included

### Skills (180 total)

| Category | Count | Description |
|----------|-------|-------------|
| `git-github-*` | 31 | Git workflows, PR management, CI/CD |
| `ui-ux-*` | 33 | UI/UX design patterns and audits |
| `react-native-2026-*` | 17 | React Native / Expo development |
| `livekit-*` | 18 | LiveKit real-time audio/video |
| `gemini-*` | 14 | Google Gemini AI integration |
| `personaplex-*` | 14 | PersonaPlex voice AI |
| `typography-2026-*` | 14 | Typography and font systems |
| `playwright-*` | 7 | Testing with Playwright |
| `dutch-*` | 13 | Dutch legal domain skills |
| `vercel-browser-*` | 4 | Browser automation |
| `remotion-*` | 1 | Video creation |
| `macos-native-app-qa*` | 2 | macOS QA testing |
| `eu-law-*` | 1 | EU law integration |
| `nda-triage-nl` | 1 | NDA triage |
| `gws` | 1 | Google Workspace |

### Commands (31 total)

Slash commands including `/doc-generate`, `/pushpr`, `/deploy`, `/test`, `/build`, `/axe`, and more.

## Updating This Backup

After installing new skills on your machine:

```bash
cd claude-skills-backup
./sync.sh
```
