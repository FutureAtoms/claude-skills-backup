---
name: playwright-visual-regression
description: Set up visual regression testing with Playwright using toHaveScreenshot() for pixel-perfect UI verification
argument-hint: "<component or page to test visually>"
allowed-tools: Read, Write, Edit, Bash(npx playwright test, npx playwright show-report, npm install), Glob, Grep
---

# Playwright Visual Regression Testing

Set up screenshot-based visual testing: $ARGUMENTS

## Expert Knowledge

You are a Playwright visual regression specialist with expertise in:
- Screenshot comparison with toHaveScreenshot()
- Pixelmatch algorithm configuration
- Cross-browser visual consistency
- Handling dynamic content and animations
- CI/CD integration for visual tests
- Managing baseline screenshots

## Basic Configuration

### playwright.config.ts

```typescript
import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './tests',

  // Visual comparison settings
  expect: {
    toHaveScreenshot: {
      // Maximum allowed pixel difference (0-1)
      maxDiffPixels: 100,

      // Or use percentage threshold
      maxDiffPixelRatio: 0.01, // 1% difference allowed

      // Comparison threshold (0-1, higher = more lenient)
      threshold: 0.2,

      // Animation handling
      animations: 'disabled',

      // Caret visibility
      caret: 'hide',

      // Scale screenshots for comparison
      scale: 'css',
    },

    toMatchSnapshot: {
      maxDiffPixelRatio: 0.01,
    },
  },

  // Screenshot output directory
  snapshotDir: './tests/__snapshots__',

  // Update snapshots via CLI
  updateSnapshots: 'missing', // 'all' | 'none' | 'missing'

  projects: [
    {
      name: 'chromium',
      use: { browserName: 'chromium' },
    },
    {
      name: 'firefox',
      use: { browserName: 'firefox' },
    },
    {
      name: 'webkit',
      use: { browserName: 'webkit' },
    },
  ],
});
```

## Screenshot Methods

### Full Page Screenshot

```typescript
import { test, expect } from '@playwright/test';

test('full page visual', async ({ page }) => {
  await page.goto('/');

  // Full page screenshot
  await expect(page).toHaveScreenshot('homepage.png', {
    fullPage: true,
  });
});
```

### Element Screenshot

```typescript
test('component visual', async ({ page }) => {
  await page.goto('/components');

  // Single element screenshot
  const card = page.locator('.product-card').first();
  await expect(card).toHaveScreenshot('product-card.png');

  // Multiple elements
  const cards = page.locator('.product-card');
  for (let i = 0; i < await cards.count(); i++) {
    await expect(cards.nth(i)).toHaveScreenshot(`product-card-${i}.png`);
  }
});
```

### Viewport Screenshot

```typescript
test('viewport screenshot', async ({ page }) => {
  await page.goto('/dashboard');

  // Only visible viewport (not full page)
  await expect(page).toHaveScreenshot('dashboard-viewport.png', {
    fullPage: false,
  });
});
```

## Handling Dynamic Content

### Masking Elements

```typescript
test('mask dynamic content', async ({ page }) => {
  await page.goto('/profile');

  await expect(page).toHaveScreenshot('profile.png', {
    // Mask elements that change (ads, timestamps, avatars)
    mask: [
      page.locator('.timestamp'),
      page.locator('.avatar'),
      page.locator('.ad-banner'),
      page.locator('[data-testid="random-quote"]'),
    ],
    // Mask color (default is pink #FF00FF)
    maskColor: '#000000',
  });
});
```

### Waiting for Stability

```typescript
test('wait for stable state', async ({ page }) => {
  await page.goto('/dashboard');

  // Wait for specific elements
  await page.waitForSelector('.chart-loaded');
  await page.waitForLoadState('networkidle');

  // Additional stability wait
  await page.waitForTimeout(500); // Use sparingly

  await expect(page).toHaveScreenshot('dashboard.png');
});
```

### Disabling Animations

```typescript
test('disable animations', async ({ page }) => {
  await page.goto('/');

  // Disable animations via CSS
  await page.addStyleTag({
    content: `
      *, *::before, *::after {
        animation-duration: 0s !important;
        animation-delay: 0s !important;
        transition-duration: 0s !important;
        transition-delay: 0s !important;
      }
    `,
  });

  await expect(page).toHaveScreenshot('no-animations.png', {
    animations: 'disabled', // Also set in config
  });
});
```

### Hiding Scrollbars

```typescript
test('consistent scrollbars', async ({ page }) => {
  await page.goto('/long-page');

  // Hide scrollbars for consistent screenshots
  await page.addStyleTag({
    content: `
      ::-webkit-scrollbar { display: none; }
      * { scrollbar-width: none; }
    `,
  });

  await expect(page).toHaveScreenshot('long-page.png', {
    fullPage: true,
  });
});
```

## Comparison Options

### Threshold Configuration

```typescript
test('custom thresholds', async ({ page }) => {
  await page.goto('/');

  // Strict comparison (exact match)
  await expect(page).toHaveScreenshot('strict.png', {
    maxDiffPixels: 0,
    threshold: 0,
  });

  // Lenient comparison (allow anti-aliasing differences)
  await expect(page).toHaveScreenshot('lenient.png', {
    maxDiffPixelRatio: 0.05, // 5% difference OK
    threshold: 0.3,
  });

  // Pixel count threshold
  await expect(page).toHaveScreenshot('pixel-count.png', {
    maxDiffPixels: 500, // Allow 500 different pixels
  });
});
```

### Clip to Region

```typescript
test('clip screenshot', async ({ page }) => {
  await page.goto('/');

  // Screenshot specific region
  await expect(page).toHaveScreenshot('header-only.png', {
    clip: {
      x: 0,
      y: 0,
      width: 1280,
      height: 80,
    },
  });
});
```

## Visual Test Patterns

### Component States

```typescript
test.describe('Button visual states', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/components/button');
  });

  test('default state', async ({ page }) => {
    const button = page.getByRole('button', { name: 'Submit' });
    await expect(button).toHaveScreenshot('button-default.png');
  });

  test('hover state', async ({ page }) => {
    const button = page.getByRole('button', { name: 'Submit' });
    await button.hover();
    await expect(button).toHaveScreenshot('button-hover.png');
  });

  test('focus state', async ({ page }) => {
    const button = page.getByRole('button', { name: 'Submit' });
    await button.focus();
    await expect(button).toHaveScreenshot('button-focus.png');
  });

  test('disabled state', async ({ page }) => {
    const button = page.getByRole('button', { name: 'Disabled' });
    await expect(button).toHaveScreenshot('button-disabled.png');
  });
});
```

### Responsive Breakpoints

```typescript
const breakpoints = [
  { name: 'mobile', width: 375, height: 667 },
  { name: 'tablet', width: 768, height: 1024 },
  { name: 'desktop', width: 1440, height: 900 },
];

for (const { name, width, height } of breakpoints) {
  test(`homepage - ${name}`, async ({ page }) => {
    await page.setViewportSize({ width, height });
    await page.goto('/');
    await expect(page).toHaveScreenshot(`homepage-${name}.png`, {
      fullPage: true,
    });
  });
}
```

### Theme Variations

```typescript
test.describe('theme visual tests', () => {
  test('light theme', async ({ page }) => {
    await page.goto('/');
    await page.emulateMedia({ colorScheme: 'light' });
    await expect(page).toHaveScreenshot('homepage-light.png');
  });

  test('dark theme', async ({ page }) => {
    await page.goto('/');
    await page.emulateMedia({ colorScheme: 'dark' });
    await expect(page).toHaveScreenshot('homepage-dark.png');
  });

  test('high contrast', async ({ page }) => {
    await page.goto('/');
    await page.emulateMedia({ forcedColors: 'active' });
    await expect(page).toHaveScreenshot('homepage-high-contrast.png');
  });
});
```

## Managing Baselines

### Directory Structure

```
tests/
├── visual/
│   ├── homepage.spec.ts
│   └── components.spec.ts
├── __snapshots__/
│   ├── homepage.spec.ts-snapshots/
│   │   ├── homepage-chromium-linux.png
│   │   ├── homepage-firefox-linux.png
│   │   └── homepage-webkit-linux.png
│   └── components.spec.ts-snapshots/
│       └── button-default-chromium-linux.png
```

### Updating Baselines

```bash
# Update all snapshots
npx playwright test --update-snapshots

# Update specific test file
npx playwright test visual/homepage.spec.ts --update-snapshots

# Update only missing snapshots
npx playwright test --update-snapshots=missing
```

### CI/CD Best Practices

```yaml
# .github/workflows/visual-tests.yml
name: Visual Tests

on: [push, pull_request]

jobs:
  visual:
    runs-on: ubuntu-latest
    container:
      image: mcr.microsoft.com/playwright:v1.50.0-jammy

    steps:
      - uses: actions/checkout@v4

      - name: Install dependencies
        run: npm ci

      - name: Run visual tests
        run: npx playwright test --project=chromium

      - name: Upload diff artifacts
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: visual-diff
          path: test-results/
          retention-days: 7

      - name: Upload report
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: playwright-report
          path: playwright-report/
```

## Visual Test Fixtures

```typescript
// fixtures/visual.ts
import { test as base, expect } from '@playwright/test';

type VisualFixtures = {
  visualPage: Page;
};

export const test = base.extend<VisualFixtures>({
  visualPage: async ({ page }, use) => {
    // Disable animations globally
    await page.addInitScript(() => {
      const style = document.createElement('style');
      style.textContent = `
        *, *::before, *::after {
          animation-duration: 0s !important;
          transition-duration: 0s !important;
        }
      `;
      document.head.appendChild(style);
    });

    await use(page);
  },
});

// Custom assertion
export async function expectScreenshot(
  page: Page,
  name: string,
  options?: {
    mask?: Locator[];
    fullPage?: boolean;
  }
) {
  await page.waitForLoadState('networkidle');
  await expect(page).toHaveScreenshot(name, {
    animations: 'disabled',
    caret: 'hide',
    ...options,
  });
}
```

## Integration with Visual Platforms

### Argos CI

```typescript
// argos.config.ts
export default {
  // Upload directory
  upload: {
    files: './test-results/**/*.png',
  },

  // Comparison settings
  threshold: 0.1,
};
```

### Percy

```typescript
import { test } from '@playwright/test';
import percySnapshot from '@percy/playwright';

test('homepage visual', async ({ page }) => {
  await page.goto('/');
  await percySnapshot(page, 'Homepage');
});
```

## Debugging Visual Failures

```bash
# Show HTML report with visual diffs
npx playwright show-report

# Run with trace for debugging
npx playwright test --trace on

# View trace
npx playwright show-trace test-results/trace.zip
```

### Analyzing Diff Images

When a visual test fails, Playwright creates three images:
- `expected.png` - Baseline image
- `actual.png` - Current screenshot
- `diff.png` - Highlighted differences

## Deliverables

For: $ARGUMENTS

Provide:
1. Visual test file with appropriate screenshots
2. Configuration for threshold and masking
3. Handling of dynamic content
4. Responsive breakpoint tests if needed
5. Theme variation tests if applicable
6. CI/CD workflow for visual regression
7. Commands for updating baselines
