---
name: vercel-browser-kernel
description: Set up Browserbase Kernel cloud browser infrastructure for stealth browsing, session persistence, and parallel execution
argument-hint: "<setup scenario or configuration need>"
allowed-tools: Read, Write, Edit, Bash(npm install, npx, curl), Glob, Grep
---

# Browserbase Kernel Setup

Configure Browserbase cloud browser infrastructure: $ARGUMENTS

## Expert Knowledge

You are a Browserbase Kernel specialist with expertise in:
- Cloud browser infrastructure setup
- Stealth mode and anti-bot bypass
- Session persistence and management
- Parallel browser execution
- Residential proxy configuration
- Live debugging and session recording
- Integration with AI agents

## Overview

Browserbase Kernel provides cloud-hosted browser infrastructure that enables:
- **Stealth browsing** - Bypass anti-bot detection
- **Persistent sessions** - Maintain auth across runs
- **Scalability** - Run thousands of parallel browsers
- **Debugging** - Live view and session recordings
- **Proxies** - Residential IP addresses

## Installation & Setup

### 1. Create Browserbase Account

```bash
# Sign up at https://browserbase.com
# Get API key from dashboard
```

### 2. Set Environment Variables

```bash
# Add to ~/.bashrc or ~/.zshrc
export BROWSERBASE_API_KEY="bb_live_xxxxxxxx"
export BROWSERBASE_PROJECT_ID="proj_xxxxxxxx"

# Verify
echo $BROWSERBASE_API_KEY
```

### 3. Install SDK

```bash
# Node.js
npm install @browserbase/sdk

# Python
pip install browserbase
```

## SDK Usage

### Node.js / TypeScript

```typescript
import Browserbase from '@browserbase/sdk';

// Initialize client
const browserbase = new Browserbase({
  apiKey: process.env.BROWSERBASE_API_KEY,
  projectId: process.env.BROWSERBASE_PROJECT_ID,
});

// Create session
async function createBrowser() {
  const session = await browserbase.sessions.create({
    // Browser options
    browserSettings: {
      viewport: { width: 1920, height: 1080 },
      timezone: 'America/New_York',
      locale: 'en-US',
    },

    // Stealth options
    stealth: {
      enabled: true,
      level: 'aggressive', // 'basic' | 'standard' | 'aggressive'
    },

    // Proxy options
    proxy: {
      type: 'residential', // 'datacenter' | 'residential' | 'mobile'
      country: 'US',
      state: 'CA',
    },

    // Persistence
    persist: true,
    name: 'my-session',
  });

  return session;
}
```

### Python

```python
from browserbase import Browserbase

# Initialize client
browserbase = Browserbase(
    api_key=os.environ['BROWSERBASE_API_KEY'],
    project_id=os.environ['BROWSERBASE_PROJECT_ID']
)

# Create session
async def create_browser():
    session = await browserbase.sessions.create(
        browser_settings={
            'viewport': {'width': 1920, 'height': 1080},
            'timezone': 'America/New_York',
        },
        stealth={
            'enabled': True,
            'level': 'aggressive'
        },
        proxy={
            'type': 'residential',
            'country': 'US'
        },
        persist=True,
        name='my-session'
    )
    return session
```

## Playwright Integration

### Connect to Cloud Browser

```typescript
import { chromium } from 'playwright';
import Browserbase from '@browserbase/sdk';

const browserbase = new Browserbase();

async function runWithBrowserbase() {
  // Create cloud session
  const session = await browserbase.sessions.create({
    stealth: { enabled: true },
  });

  // Connect Playwright to cloud browser
  const browser = await chromium.connectOverCDP(session.connectUrl);

  // Use Playwright normally
  const context = browser.contexts()[0];
  const page = context.pages()[0];

  await page.goto('https://example.com');
  await page.screenshot({ path: 'screenshot.png' });

  // Cleanup
  await browser.close();
  await browserbase.sessions.stop(session.id);
}
```

### Reuse Persistent Session

```typescript
async function reuseSession(sessionName: string) {
  // Get existing session or create new
  let session = await browserbase.sessions.get(sessionName).catch(() => null);

  if (!session) {
    session = await browserbase.sessions.create({
      name: sessionName,
      persist: true,
    });
  }

  const browser = await chromium.connectOverCDP(session.connectUrl);
  return browser;
}
```

## Stealth Mode Configuration

### Stealth Levels

| Level | Description | Use Case |
|-------|-------------|----------|
| `basic` | Minimal fingerprint masking | Standard sites |
| `standard` | Common detection bypass | Most protected sites |
| `aggressive` | Maximum evasion | Highly protected sites |

### Stealth Options

```typescript
const session = await browserbase.sessions.create({
  stealth: {
    enabled: true,
    level: 'aggressive',

    // Additional options
    fingerprintOptions: {
      // Randomize browser fingerprint
      randomize: true,

      // Consistent fingerprint across sessions
      seed: 'my-consistent-fingerprint',
    },

    // Evasion techniques
    evasions: {
      webdriver: true,      // Hide webdriver flag
      chrome: true,         // Mask chrome automation
      permissions: true,    // Spoof permission API
      plugins: true,        // Fake plugins
      webgl: true,          // Mask WebGL fingerprint
      canvas: true,         // Protect canvas fingerprint
    },
  },
});
```

## Proxy Configuration

### Proxy Types

| Type | Description | Speed | Cost |
|------|-------------|-------|------|
| `datacenter` | Server IPs | Fast | Low |
| `residential` | Real user IPs | Medium | Medium |
| `mobile` | Mobile carrier IPs | Slow | High |

### Configuration

```typescript
const session = await browserbase.sessions.create({
  proxy: {
    type: 'residential',

    // Geographic targeting
    country: 'US',
    state: 'California',
    city: 'San Francisco',

    // Sticky session (same IP for duration)
    sticky: true,
    stickyDuration: '30m', // 30 minutes

    // Rotation
    rotateOnRequest: false, // New IP per request
  },
});
```

## Session Management

### Session Lifecycle

```typescript
// Create session
const session = await browserbase.sessions.create({
  name: 'my-session',
  persist: true,
  timeout: 3600, // 1 hour
});

// List sessions
const sessions = await browserbase.sessions.list({
  status: 'active',
});

// Get session details
const details = await browserbase.sessions.get(session.id);

// Stop session
await browserbase.sessions.stop(session.id);

// Delete persistent session
await browserbase.sessions.delete('my-session');
```

### Session Storage

```typescript
// Sessions persist:
// - Cookies
// - localStorage
// - sessionStorage
// - IndexedDB
// - Service workers
// - Cache

// Example: Login once, reuse auth
const session = await browserbase.sessions.create({
  name: 'logged-in-session',
  persist: true,
});

// First run: Login
const browser = await chromium.connectOverCDP(session.connectUrl);
// ... perform login ...
await browser.close();

// Later runs: Already logged in
const browser2 = await chromium.connectOverCDP(session.connectUrl);
// ... user is still logged in ...
```

## Live Debugging

### Enable Live View

```typescript
const session = await browserbase.sessions.create({
  live: {
    enabled: true,
    recording: true, // Record session
  },
});

console.log('Live view URL:', session.liveUrl);
// https://browserbase.com/sessions/xxx/live

console.log('Recording URL:', session.recordingUrl);
// Available after session ends
```

### Debug Logs

```typescript
const session = await browserbase.sessions.create({
  debug: {
    console: true,  // Capture console.log
    network: true,  // Capture network requests
    errors: true,   // Capture errors
  },
});

// Retrieve logs
const logs = await browserbase.sessions.getLogs(session.id);
console.log(logs.console);
console.log(logs.network);
```

## Parallel Execution

### Run Multiple Sessions

```typescript
async function parallelScrape(urls: string[]) {
  const results = await Promise.all(
    urls.map(async (url) => {
      const session = await browserbase.sessions.create({
        stealth: { enabled: true },
      });

      const browser = await chromium.connectOverCDP(session.connectUrl);
      const page = browser.contexts()[0].pages()[0];

      await page.goto(url);
      const title = await page.title();

      await browser.close();
      await browserbase.sessions.stop(session.id);

      return { url, title };
    })
  );

  return results;
}
```

### With Concurrency Limit

```typescript
import pLimit from 'p-limit';

const limit = pLimit(10); // Max 10 concurrent browsers

async function scrapeManyUrls(urls: string[]) {
  const results = await Promise.all(
    urls.map((url) =>
      limit(async () => {
        const session = await browserbase.sessions.create();
        try {
          // ... scrape logic ...
        } finally {
          await browserbase.sessions.stop(session.id);
        }
      })
    )
  );
  return results;
}
```

## API Reference

### Sessions API

```bash
# Create session
curl -X POST https://api.browserbase.com/v1/sessions \
  -H "Authorization: Bearer $BROWSERBASE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "projectId": "proj_xxx",
    "browserSettings": { "viewport": { "width": 1920, "height": 1080 } },
    "stealth": { "enabled": true }
  }'

# List sessions
curl https://api.browserbase.com/v1/sessions \
  -H "Authorization: Bearer $BROWSERBASE_API_KEY"

# Get session
curl https://api.browserbase.com/v1/sessions/{sessionId} \
  -H "Authorization: Bearer $BROWSERBASE_API_KEY"

# Stop session
curl -X POST https://api.browserbase.com/v1/sessions/{sessionId}/stop \
  -H "Authorization: Bearer $BROWSERBASE_API_KEY"
```

## Error Handling

```typescript
import { BrowserbaseError } from '@browserbase/sdk';

try {
  const session = await browserbase.sessions.create({
    stealth: { enabled: true },
  });
} catch (error) {
  if (error instanceof BrowserbaseError) {
    switch (error.code) {
      case 'QUOTA_EXCEEDED':
        console.error('Usage limit reached');
        break;
      case 'SESSION_TIMEOUT':
        console.error('Session expired');
        break;
      case 'PROXY_ERROR':
        console.error('Proxy connection failed');
        break;
      default:
        console.error('Browserbase error:', error.message);
    }
  }
  throw error;
}
```

## Pricing Tiers

| Plan | Sessions/mo | Parallel | Stealth | Proxies |
|------|-------------|----------|---------|---------|
| Free | 100 | 1 | Basic | No |
| Pro | 10,000 | 10 | All | Datacenter |
| Business | 100,000 | 100 | All | Residential |
| Enterprise | Unlimited | Custom | All | All |

## Deliverables

For: $ARGUMENTS

Provide:
1. Browserbase configuration for the use case
2. Session management setup
3. Stealth/proxy configuration if needed
4. Integration code (Playwright/Puppeteer)
5. Error handling patterns
6. Cost estimation based on usage
