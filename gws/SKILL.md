---
name: gws
description: "Google Workspace CLI — use `gws` to interact with Drive, Gmail, Calendar, Sheets, Docs, Chat, Tasks, Meet, Keep, Forms, Slides, People, Classroom, Events, Model Armor, Admin, and more from the terminal. TRIGGER this skill whenever the user wants to: list/search/upload/download/share Google Drive files, send/read/triage Gmail, create/query calendar events, read/write/append Google Sheets data, create/edit Google Docs, send Google Chat messages, manage Tasks, schedule Meets, work with Forms or Slides, manage contacts/people, work with Classroom courses/rosters, subscribe to Workspace events, use Model Armor for AI safety filtering, run admin reports, or automate any Google Workspace workflow. Also trigger for cross-service workflows like standup reports, meeting prep, email-to-task conversion, weekly digests, or file announcements. Also trigger when the user mentions 'gws' directly, or asks about Google API operations that gws can handle."
argument-hint: "<what you want to do with Google Workspace>"
allowed-tools: Bash(gws *), Bash(jq *), Read, Write, Edit
---

# Google Workspace CLI (`gws`)

One CLI for all of Google Workspace — built for humans and AI agents.
Repository: https://github.com/googleworkspace/cli

## Command Pattern

All commands follow one of two structures:

```
# Standard API call
gws <service> <resource> <method> [--params '{"key": "value"}'] [--json '{"body": "data"}'] [flags]

# Helper command (high-level, cross-step workflows prefixed with +)
gws <service> +<helper> [args] [flags]
```

Output is always structured JSON, suitable for piping to `jq`.

## Quick Reference

| Service | Common Operations |
|---------|-------------------|
| `drive` | `files list`, `files create`, `files get`, `files update`, `files delete`, `files copy`, `files download`, `files export`, `+upload` |
| `gmail` | `users messages list/get/send`, `users drafts list/create/send`, `users threads list/get`, `users labels list`, `users settings getAutoForwarding` |
| `calendar` | `events list`, `events insert`, `events delete`, `events update` |
| `sheets` | `spreadsheets create`, `spreadsheets values get`, `spreadsheets values update`, `spreadsheets values append` |
| `docs` | `documents get`, `documents create`, `documents batchUpdate` |
| `chat` | `spaces list`, `spaces messages create`, `spaces messages list` |
| `tasks` | `tasklists list`, `tasks list`, `tasks insert`, `tasks update` |
| `meet` | `conferenceRecords list`, `spaces create` |
| `keep` | `notes list`, `notes create`, `notes get`, `media download` |
| `forms` | `forms get`, `forms responses list` |
| `slides` | `presentations create`, `presentations get` |
| `people` | `people searchContacts`, `people createContact`, `people updateContact`, `people deleteContact`, `people get`, `people listDirectoryPeople`, `contactGroups list`, `otherContacts list` |
| `classroom` | `courses list`, `courses create`, `invitations list` |
| `admin-reports` | `activities list`, `userUsageReport get`, `customerUsageReports get`, `entityUsageReports get`, `channels stop` (alias: `reports`) |
| `events` | `subscriptions list`, `+subscribe`, `+renew` |
| `modelarmor` | `+sanitize-prompt`, `+sanitize-response`, `+create-template` |
| `workflow` | `+standup-report`, `+meeting-prep`, `+email-to-task`, `+weekly-digest`, `+file-announce` (alias: `wf`) |

## Authentication

### First-Time Setup (interactive machine with gcloud)

```bash
gws auth setup          # Automated GCP project creation + OAuth
gws auth login --scopes drive,gmail,calendar   # Login with specific scopes
gws auth login -s drive,gmail    # Limit scope picker to specific services
gws auth login --readonly        # Request read-only scopes only
gws auth login --full            # Request all scopes incl. pubsub + cloud-platform
```

### First-Time Setup (manual, no gcloud)

1. Create a Desktop OAuth client in Google Cloud Console
2. Save credentials to `~/.config/gws/client_secret.json`
3. Run `gws auth login`
4. Add your account as a test user in OAuth consent screen (or you'll get "Access blocked")

### Check Auth Status

```bash
gws auth status   # Shows current auth method, credential paths, and token state
```

### Environment Variables

| Variable | Purpose |
|----------|---------|
| `GOOGLE_WORKSPACE_CLI_TOKEN` | Pre-obtained access token (highest priority) |
| `GOOGLE_WORKSPACE_CLI_CREDENTIALS_FILE` | Path to OAuth or service account JSON |
| `GOOGLE_WORKSPACE_CLI_CLIENT_ID` | OAuth client ID |
| `GOOGLE_WORKSPACE_CLI_CLIENT_SECRET` | OAuth client secret |
| `GOOGLE_WORKSPACE_CLI_CONFIG_DIR` | Override config directory |
| `GOOGLE_WORKSPACE_CLI_SANITIZE_TEMPLATE` | Default Model Armor template for sanitization |
| `GOOGLE_WORKSPACE_CLI_SANITIZE_MODE` | Sanitization mode: `warn` (default) or `block` |
| `GOOGLE_WORKSPACE_PROJECT_ID` | Override the GCP project ID for quota and billing |

### CI / Headless

```bash
# On authenticated machine:
gws auth export --unmasked > credentials.json
# On CI:
export GOOGLE_WORKSPACE_CLI_CREDENTIALS_FILE=/path/to/credentials.json
```

### Service Account

```bash
export GOOGLE_WORKSPACE_CLI_CREDENTIALS_FILE=/path/to/service-account.json
```

## Helper Commands (`+` prefix)

Helpers are high-level commands that combine multiple API calls into a single step. They are prefixed with `+` and live under specific services. Prefer helpers over manual multi-step API calls when available.

```bash
# Drive: upload with automatic metadata (simpler than files create --upload)
gws drive +upload ./report.pdf
gws drive +upload ./report.pdf --parent FOLDER_ID
gws drive +upload ./data.csv --name 'Sales Data.csv'

# Workflow: cross-service productivity (alias: wf)
gws workflow +standup-report       # Today's meetings + open tasks as standup summary
gws workflow +meeting-prep         # Prep for next meeting: agenda, attendees, linked docs
gws workflow +email-to-task        # Convert a Gmail message into a Google Tasks entry
gws workflow +weekly-digest        # Weekly summary: meetings + unread email count
gws workflow +file-announce        # Announce a Drive file in a Chat space

# Events: subscribe to Workspace changes
gws events +subscribe             # Subscribe to events and stream as NDJSON
gws events +renew                 # Renew/reactivate subscriptions

# Model Armor: AI safety filtering
gws modelarmor +sanitize-prompt    # Filter a user prompt through Model Armor
gws modelarmor +sanitize-response  # Filter a model response through Model Armor
gws modelarmor +create-template    # Create a new Model Armor template
```

## Common Recipes

### Drive

```bash
# List recent files
gws drive files list --params '{"pageSize": 10, "orderBy": "modifiedTime desc"}'

# Search for files by name
gws drive files list --params '{"q": "name contains '\''report'\''", "pageSize": 10}'

# Upload a file (prefer +upload helper)
gws drive +upload ./report.pdf
gws drive +upload ./report.pdf --parent FOLDER_ID --name 'Renamed.pdf'

# Download a file (use --output for binary files)
gws drive files get --params '{"fileId": "FILE_ID", "alt": "media"}' --output output.pdf

# Download using the dedicated download method
gws drive files download --params '{"fileId": "FILE_ID"}' --output output.pdf

# Export a Google Docs/Sheets/Slides file to a different format
gws drive files export --params '{"fileId": "FILE_ID", "mimeType": "application/pdf"}' --output exported.pdf

# Copy a file
gws drive files copy --params '{"fileId": "FILE_ID"}' --json '{"name": "Copy of report"}'

# Empty trash
gws drive files emptyTrash

# Share a file
gws drive permissions create --params '{"fileId": "FILE_ID"}' \
  --json '{"role": "reader", "type": "user", "emailAddress": "user@example.com"}'

# List files in a specific folder
gws drive files list --params '{"q": "'\''FOLDER_ID'\'' in parents", "pageSize": 50}'
```

### Gmail

```bash
# List recent messages
gws gmail users messages list --params '{"userId": "me", "maxResults": 10}'

# Read a message
gws gmail users messages get --params '{"userId": "me", "id": "MSG_ID"}'

# Search inbox
gws gmail users messages list --params '{"userId": "me", "q": "from:boss@company.com is:unread"}'

# Send an email (body is base64url-encoded RFC 2822 message)
RAW=$(printf "To: recipient@example.com\r\nSubject: Hello\r\n\r\nBody text" | base64 | tr '+/' '-_' | tr -d '=')
gws gmail users messages send --params '{"userId": "me"}' --json "{\"raw\": \"$RAW\"}"

# List labels
gws gmail users labels list --params '{"userId": "me"}'

# List drafts
gws gmail users drafts list --params '{"userId": "me", "maxResults": 10}'

# Create a draft
RAW=$(printf "To: recipient@example.com\r\nSubject: Draft\r\n\r\nDraft body" | base64 | tr '+/' '-_' | tr -d '=')
gws gmail users drafts create --params '{"userId": "me"}' --json "{\"message\": {\"raw\": \"$RAW\"}}"

# List threads
gws gmail users threads list --params '{"userId": "me", "maxResults": 10}'

# Get a full thread (all messages in conversation)
gws gmail users threads get --params '{"userId": "me", "id": "THREAD_ID"}'

# Get user profile
gws gmail users getProfile --params '{"userId": "me"}'
```

### Calendar

```bash
# List upcoming events
gws calendar events list --params '{"calendarId": "primary", "timeMin": "2026-03-09T00:00:00Z", "maxResults": 10, "orderBy": "startTime", "singleEvents": true}'

# Create an event
gws calendar events insert --params '{"calendarId": "primary"}' \
  --json '{"summary": "Team standup", "start": {"dateTime": "2026-03-10T09:00:00-08:00"}, "end": {"dateTime": "2026-03-10T09:30:00-08:00"}, "attendees": [{"email": "teammate@example.com"}]}'

# Delete an event
gws calendar events delete --params '{"calendarId": "primary", "eventId": "EVENT_ID"}'
```

### Sheets

```bash
# Create a spreadsheet
gws sheets spreadsheets create --json '{"properties": {"title": "Q1 Budget"}}'

# Read a range (always single-quote the range to escape !)
gws sheets spreadsheets values get \
  --params '{"spreadsheetId": "SHEET_ID", "range": "Sheet1!A1:C10"}'

# Write data to a range
gws sheets spreadsheets values update \
  --params '{"spreadsheetId": "SHEET_ID", "range": "Sheet1!A1", "valueInputOption": "USER_ENTERED"}' \
  --json '{"values": [["Name", "Score"], ["Alice", 95], ["Bob", 87]]}'

# Append rows
gws sheets spreadsheets values append \
  --params '{"spreadsheetId": "SHEET_ID", "range": "Sheet1!A1", "valueInputOption": "USER_ENTERED"}' \
  --json '{"values": [["Charlie", 92]]}'
```

### Docs

```bash
# Create a document
gws docs documents create --json '{"title": "Meeting Notes"}'

# Read a document
gws docs documents get --params '{"documentId": "DOC_ID"}'

# Insert text into a document
gws docs documents batchUpdate --params '{"documentId": "DOC_ID"}' \
  --json '{"requests": [{"insertText": {"location": {"index": 1}, "text": "Hello World\n"}}]}'
```

### Chat

```bash
# List spaces
gws chat spaces list

# Send a message
gws chat spaces messages create \
  --params '{"parent": "spaces/SPACE_ID"}' \
  --json '{"text": "Hello from gws CLI!"}'
```

### Tasks

```bash
# List task lists
gws tasks tasklists list

# List tasks in a list
gws tasks tasks list --params '{"tasklist": "TASKLIST_ID"}'

# Create a task
gws tasks tasks insert --params '{"tasklist": "TASKLIST_ID"}' \
  --json '{"title": "Review PR", "notes": "Check the new feature branch"}'
```

### People

```bash
# Search contacts
gws people people searchContacts --params '{"query": "John", "readMask": "names,emailAddresses", "pageSize": 10}'

# Get a specific person (use people/me for authenticated user)
gws people people get --params '{"resourceName": "people/me", "personFields": "names,emailAddresses,phoneNumbers"}'

# Create a contact
gws people people createContact --json '{"names": [{"givenName": "Jane", "familyName": "Doe"}], "emailAddresses": [{"value": "jane@example.com"}]}'

# Update a contact
gws people people updateContact --params '{"resourceName": "people/PERSON_ID", "updatePersonFields": "emailAddresses"}' \
  --json '{"emailAddresses": [{"value": "new@example.com"}]}'

# Delete a contact
gws people people deleteContact --params '{"resourceName": "people/PERSON_ID"}'

# List directory people (organization directory)
gws people people listDirectoryPeople --params '{"readMask": "names,emailAddresses", "sources": ["DIRECTORY_SOURCE_TYPE_DOMAIN_PROFILE"], "pageSize": 25}'

# List contact groups
gws people contactGroups list

# List other contacts (auto-suggested)
gws people otherContacts list --params '{"readMask": "names,emailAddresses", "pageSize": 25}'
```

### Classroom

```bash
# List courses
gws classroom courses list --params '{"pageSize": 10}'

# Create a course
gws classroom courses create --json '{"name": "CS 101", "section": "Period 1", "ownerId": "me"}'

# List invitations
gws classroom invitations list --params '{"courseId": "COURSE_ID"}'
```

## Global Flags

| Flag | Purpose |
|------|---------|
| `--params '{"key": "val"}'` | URL/query parameters (fileId, userId, etc.) |
| `--json '{"key": "val"}'` | Request body (JSON) |
| `--upload ./file` | Multipart file upload |
| `--output <PATH>` | Save binary responses to a file (prefer over shell redirection) |
| `--format <FMT>` | Output format: `json` (default), `table`, `yaml`, `csv` |
| `--api-version <VER>` | Override the API version (e.g., v2, v3) |
| `--page-all` | Auto-paginate, output NDJSON |
| `--page-limit N` | Max pages to fetch (default: 10) |
| `--page-delay MS` | Delay between pages (default: 100ms) |
| `--dry-run` | Preview request without executing |
| `--sanitize "template"` | Scan response for prompt injection (Model Armor) |

## Schema Introspection

When unsure about parameters for any API method:

```bash
gws schema drive.files.list
gws schema sheets.spreadsheets.values.get
gws schema gmail.users.messages.send
gws schema drive.files.list --resolve-refs   # Expand $ref pointers inline for full schema detail
```

This shows the full request/response schema for any method. Use `--resolve-refs` when you need to see nested object structures expanded rather than as references.

## Help

```bash
gws --help                    # Global help
gws drive --help              # Service-level help
gws drive files list --help   # Method-level help
gws auth status               # Diagnose authentication issues
```

## Pagination

For large result sets, use pagination flags:

```bash
# Get all files, streaming as NDJSON
gws drive files list --params '{"pageSize": 100}' --page-all | jq -r '.files[].name'

# Limit to 5 pages
gws drive files list --params '{"pageSize": 100}' --page-all --page-limit 5

# Output as table for quick viewing
gws drive files list --params '{"pageSize": 10}' --format table
```

## Installation

```bash
# npm (recommended)
npm install -g @googleworkspace/cli

# Cargo (build from source)
cargo install --git https://github.com/googleworkspace/cli --locked

# Nix
nix run github:googleworkspace/cli
```

## Troubleshooting

| Error | Fix |
|-------|-----|
| "Access blocked" / 403 on login | Add account as test user in OAuth consent screen |
| "Google hasn't verified this app" | Click Advanced -> Go to app (unsafe) — expected in testing |
| `redirect_uri_mismatch` | OAuth client must be "Desktop" type — recreate it |
| `accessNotConfigured` (403) | Enable the API in your GCP project (error provides URL) |
| Too many scopes | Use `--scopes` to select only what you need |
| `gcloud` not found | Set up OAuth manually in Cloud Console instead |
| Auth not working | Run `gws auth status` to check credential state and paths |
| Binary output garbled | Use `--output <file>` instead of shell redirection (`>`) |

## Tips

- All output is JSON — pipe to `jq` for filtering and formatting, or use `--format table` for quick viewing
- Use `--dry-run` to preview requests before executing
- Prefer `+helper` commands when available — they handle multi-step logic automatically
- Wrap sheet ranges in single quotes to avoid bash `!` history expansion
- Use `--output` for downloading binary files (PDFs, images, exports)
- The Discovery Document is cached for 24 hours; commands auto-update when Google adds API endpoints
- For complex workflows, chain multiple `gws` calls with `jq` to extract IDs between steps
- Use `gws workflow` (alias `wf`) for common cross-service tasks like standup reports and meeting prep
