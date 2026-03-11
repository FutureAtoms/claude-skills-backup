---
name: playwright-mcp-setup
description: Set up Playwright MCP server integration for Claude Code browser automation and AI-assisted testing
argument-hint: "<automation scenario or setup requirement>"
allowed-tools: Read, Write, Edit, Bash(npx playwright, npm install, node), Glob, Grep
---

# Playwright MCP Setup

Set up Playwright MCP server for Claude Code: $ARGUMENTS

## Expert Knowledge

You are a Playwright MCP specialist with expertise in:
- @playwright/mcp server configuration
- Claude Code integration for browser automation
- AI-assisted test generation
- Screenshot and snapshot handling
- Console and network log capture
- Headless and headed browser modes

## Overview

The Playwright MCP server allows Claude Code to:
- Navigate and interact with web pages
- Take screenshots for visual verification
- Generate test code from interactions
- Debug web applications
- Capture console and network activity

## Installation

```bash
# Install Playwright MCP server globally
npm install -g @playwright/mcp

# Or as a project dependency
npm install -D @playwright/mcp
```

## Claude Code Configuration

### claude_desktop_config.json (macOS)

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    }
  }
}
```

### Configuration Location

- **macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`
- **Windows**: `%APPDATA%\Claude\claude_desktop_config.json`
- **Linux**: `~/.config/claude/claude_desktop_config.json`

### Advanced Configuration

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"],
      "env": {
        "PLAYWRIGHT_BROWSERS_PATH": "/path/to/browsers",
        "DISPLAY": ":0"
      }
    }
  }
}
```

## MCP Server Options

### Command Line Arguments

```bash
# Run in headed mode (see browser)
npx @playwright/mcp --headed

# Specify browser
npx @playwright/mcp --browser=firefox
npx @playwright/mcp --browser=webkit

# Custom viewport
npx @playwright/mcp --viewport="1920x1080"

# Enable video recording
npx @playwright/mcp --video

# Slow motion (ms between actions)
npx @playwright/mcp --slow-mo=100

# Specify user data directory
npx @playwright/mcp --user-data-dir=/path/to/profile
```

### Configuration with Options

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": [
        "@playwright/mcp@latest",
        "--headed",
        "--browser=chromium",
        "--viewport=1280x720"
      ]
    }
  }
}
```

## Available MCP Tools

### Navigation

| Tool | Description |
|------|-------------|
| `browser_navigate` | Navigate to a URL |
| `browser_go_back` | Go back in history |
| `browser_go_forward` | Go forward in history |
| `browser_reload` | Reload current page |

### Interaction

| Tool | Description |
|------|-------------|
| `browser_click` | Click an element |
| `browser_fill` | Fill input field |
| `browser_select` | Select dropdown option |
| `browser_check` | Check checkbox |
| `browser_uncheck` | Uncheck checkbox |
| `browser_press` | Press keyboard key |
| `browser_scroll` | Scroll the page |
| `browser_hover` | Hover over element |

### Capture

| Tool | Description |
|------|-------------|
| `browser_screenshot` | Take screenshot |
| `browser_snapshot` | Get accessibility tree |
| `browser_console` | Get console logs |
| `browser_network` | Get network activity |
| `browser_pdf` | Generate PDF |

### State

| Tool | Description |
|------|-------------|
| `browser_get_cookies` | Get all cookies |
| `browser_set_cookies` | Set cookies |
| `browser_clear_cookies` | Clear all cookies |
| `browser_get_storage` | Get localStorage |
| `browser_set_storage` | Set localStorage |

## Usage Examples

### Basic Navigation

```
User: Go to https://example.com and tell me what you see

Claude: I'll navigate to that page and describe it.
[Uses browser_navigate to go to https://example.com]
[Uses browser_snapshot to capture accessibility tree]

The page shows Example Domain with a heading and a paragraph
explaining this domain is for use in illustrative examples.
There's a "More information..." link.
```

### Form Interaction

```
User: Fill out the login form on https://app.example.com/login

Claude: I'll navigate to the login page and fill out the form.
[Uses browser_navigate to go to login page]
[Uses browser_snapshot to see form structure]
[Uses browser_fill with selector "[name='email']" and value "test@example.com"]
[Uses browser_fill with selector "[name='password']" and value "password123"]
[Uses browser_click with selector "button[type='submit']"]
```

### Screenshot Analysis

```
User: Take a screenshot of the homepage and identify any issues

Claude: I'll capture the homepage and analyze it.
[Uses browser_navigate to go to homepage]
[Uses browser_screenshot]

Looking at the screenshot, I notice:
1. The hero image has low contrast text overlay
2. The navigation menu items are too close together on mobile
3. There's a console error about a missing image
```

### Test Generation

```
User: Generate a Playwright test for the checkout flow

Claude: I'll walk through the checkout flow and generate test code.
[Performs checkout flow using MCP tools]
[Captures each step's state]

Based on my interaction, here's the generated test:

```typescript
import { test, expect } from '@playwright/test';

test('checkout flow', async ({ page }) => {
  await page.goto('/products');
  await page.getByRole('button', { name: 'Add to Cart' }).first().click();
  await page.getByRole('link', { name: 'Cart' }).click();
  await expect(page.getByTestId('cart-item')).toHaveCount(1);

  await page.getByRole('button', { name: 'Checkout' }).click();
  // ... continue with shipping and payment
});
```
```

## Debugging with MCP

### Capture Console Errors

```
User: Check for JavaScript errors on this page

Claude: I'll check the console for any errors.
[Uses browser_navigate to the page]
[Uses browser_console to get console logs]

I found the following errors:
1. TypeError: Cannot read property 'map' of undefined (line 45)
2. 404 error loading /api/user endpoint
3. Warning: React key prop missing in list
```

### Network Analysis

```
User: Show me slow API calls on this page

Claude: I'll analyze the network activity.
[Uses browser_navigate]
[Uses browser_network]

Slow requests detected:
1. GET /api/products - 2.3s (should be cached)
2. POST /api/analytics - 1.8s (blocking render)
3. GET /images/hero.png - 4.1s (unoptimized, 2.4MB)
```

## Integration with Test Suites

### Using MCP to Generate Tests

```typescript
// Generated from MCP session
import { test, expect } from '@playwright/test';

test.describe('User Registration', () => {
  test('can create new account', async ({ page }) => {
    // Navigate to registration
    await page.goto('/register');

    // Fill form (captured from MCP interaction)
    await page.getByLabel('Full Name').fill('John Doe');
    await page.getByLabel('Email').fill('john@example.com');
    await page.getByLabel('Password').fill('SecurePass123!');
    await page.getByLabel('Confirm Password').fill('SecurePass123!');

    // Submit
    await page.getByRole('button', { name: 'Create Account' }).click();

    // Verify success
    await expect(page).toHaveURL('/dashboard');
    await expect(page.getByText('Welcome, John')).toBeVisible();
  });
});
```

### MCP-Assisted Debugging

```typescript
// When a test fails, use MCP to investigate
test('debug failing test', async ({ page }) => {
  await page.goto('/problematic-page');

  // If this fails, use MCP to:
  // 1. Take screenshot: browser_screenshot
  // 2. Get console: browser_console
  // 3. Check network: browser_network
  // 4. Get DOM snapshot: browser_snapshot

  await expect(page.getByText('Expected content')).toBeVisible();
});
```

## Browser Profiles

### Persistent Authentication

```json
{
  "mcpServers": {
    "playwright-auth": {
      "command": "npx",
      "args": [
        "@playwright/mcp@latest",
        "--user-data-dir=./browser-profile"
      ]
    }
  }
}
```

### Multiple Browser Configurations

```json
{
  "mcpServers": {
    "playwright-chrome": {
      "command": "npx",
      "args": ["@playwright/mcp@latest", "--browser=chromium"]
    },
    "playwright-firefox": {
      "command": "npx",
      "args": ["@playwright/mcp@latest", "--browser=firefox"]
    },
    "playwright-safari": {
      "command": "npx",
      "args": ["@playwright/mcp@latest", "--browser=webkit"]
    }
  }
}
```

## Best Practices

### 1. Use Accessibility Snapshots

The `browser_snapshot` tool provides an accessibility tree that's more reliable than screenshots for understanding page structure.

### 2. Prefer Role-Based Selectors

When Claude generates selectors, prefer:
- `getByRole('button', { name: 'Submit' })`
- `getByLabel('Email')`
- `getByText('Welcome')`

Over:
- `locator('.btn-primary')`
- `locator('#email-input')`

### 3. Capture State Before Actions

```
Before clicking a button:
1. browser_snapshot - understand current state
2. browser_click - perform action
3. browser_snapshot - verify new state
```

### 4. Use Network Interception for Testing

```
For testing error states:
1. Navigate to page
2. Set up network mock for error response
3. Trigger action that makes API call
4. Verify error handling UI
```

## Troubleshooting

### Browser Not Starting

```bash
# Ensure browsers are installed
npx playwright install

# Check browser path
npx playwright install --with-deps
```

### Permission Issues (macOS)

```bash
# Grant screen recording permission
# System Preferences > Security & Privacy > Screen Recording > Add Terminal
```

### Headed Mode Not Working

```bash
# On Linux, ensure display is available
export DISPLAY=:0
npx @playwright/mcp --headed
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Claude Code MCP configuration
2. Server options for the use case
3. Example prompts for common tasks
4. Test generation workflow
5. Debugging strategy with MCP tools
6. Browser profile setup if needed
