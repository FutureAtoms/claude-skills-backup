---
name: playwright-mobile-testing
description: Configure Playwright for mobile device emulation, touch gestures, and responsive testing on iOS and Android
argument-hint: "<device name or mobile testing scenario>"
allowed-tools: Read, Write, Edit, Bash(npx playwright test, npx playwright codegen, npm install), Glob, Grep
---

# Playwright Mobile Testing

Set up mobile device emulation and touch-based testing: $ARGUMENTS

## Expert Knowledge

You are a Playwright mobile testing specialist with expertise in:
- Device emulation for iOS and Android (2026 device profiles)
- Touch gestures and mobile-specific interactions
- Viewport and screen orientation testing
- Network throttling and offline simulation
- Mobile-specific performance testing
- PWA testing on mobile devices

## Device Configuration

### Built-in Device Profiles (2026)

```typescript
import { devices } from '@playwright/test';

// iOS Devices
devices['iPhone 15']           // 393x852, Safari iOS 18
devices['iPhone 15 Pro']       // 393x852, Safari iOS 18
devices['iPhone 15 Pro Max']   // 430x932, Safari iOS 18
devices['iPhone 14']           // 390x844, Safari iOS 17
devices['iPad Pro 11']         // 834x1194, Safari iPadOS 18
devices['iPad Mini']           // 768x1024, Safari iPadOS 18

// Android Devices
devices['Pixel 8']             // 412x915, Chrome Android 15
devices['Pixel 8 Pro']         // 448x998, Chrome Android 15
devices['Pixel 7']             // 412x915, Chrome Android 14
devices['Galaxy S24']          // 360x780, Chrome Android 15
devices['Galaxy Tab S9']       // 753x1193, Chrome Android 14
```

### Custom Device Configuration

```typescript
// playwright.config.ts
import { defineConfig } from '@playwright/test';

export default defineConfig({
  projects: [
    {
      name: 'iPhone 15 Portrait',
      use: {
        viewport: { width: 393, height: 852 },
        userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
        deviceScaleFactor: 3,
        isMobile: true,
        hasTouch: true,
        defaultBrowserType: 'webkit',
      },
    },
    {
      name: 'iPhone 15 Landscape',
      use: {
        viewport: { width: 852, height: 393 },
        userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15',
        deviceScaleFactor: 3,
        isMobile: true,
        hasTouch: true,
        defaultBrowserType: 'webkit',
      },
    },
    {
      name: 'Pixel 8',
      use: {
        viewport: { width: 412, height: 915 },
        userAgent: 'Mozilla/5.0 (Linux; Android 15; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
        deviceScaleFactor: 2.625,
        isMobile: true,
        hasTouch: true,
        defaultBrowserType: 'chromium',
      },
    },
  ],
});
```

## Touch Gestures

### Basic Touch Actions

```typescript
import { test, expect } from '@playwright/test';

test('touch interactions', async ({ page }) => {
  // Single tap
  await page.getByRole('button').tap();

  // Double tap
  await page.getByRole('button').dblclick();

  // Long press (touch and hold)
  await page.getByRole('listitem').click({ delay: 1000 });

  // Tap at coordinates
  await page.tap(100, 200);
});
```

### Swipe Gestures

```typescript
test('swipe gestures', async ({ page }) => {
  const element = page.locator('.carousel');
  const box = await element.boundingBox();

  // Swipe left
  await page.mouse.move(box!.x + box!.width * 0.8, box!.y + box!.height / 2);
  await page.mouse.down();
  await page.mouse.move(box!.x + box!.width * 0.2, box!.y + box!.height / 2, { steps: 10 });
  await page.mouse.up();

  // Swipe right
  await page.mouse.move(box!.x + box!.width * 0.2, box!.y + box!.height / 2);
  await page.mouse.down();
  await page.mouse.move(box!.x + box!.width * 0.8, box!.y + box!.height / 2, { steps: 10 });
  await page.mouse.up();
});

// Utility function for swipe
async function swipe(page: Page, element: Locator, direction: 'left' | 'right' | 'up' | 'down') {
  const box = await element.boundingBox();
  if (!box) throw new Error('Element not visible');

  const startX = box.x + box.width / 2;
  const startY = box.y + box.height / 2;

  const offsets = {
    left: { x: -box.width * 0.6, y: 0 },
    right: { x: box.width * 0.6, y: 0 },
    up: { x: 0, y: -box.height * 0.6 },
    down: { x: 0, y: box.height * 0.6 },
  };

  await page.mouse.move(startX, startY);
  await page.mouse.down();
  await page.mouse.move(startX + offsets[direction].x, startY + offsets[direction].y, { steps: 10 });
  await page.mouse.up();
}
```

### Pinch-to-Zoom

```typescript
test('pinch zoom', async ({ page }) => {
  // Playwright doesn't natively support multi-touch
  // Use CDP for advanced gestures on Chromium
  const client = await page.context().newCDPSession(page);

  await client.send('Input.synthesizePinchGesture', {
    x: 200,
    y: 400,
    scaleFactor: 2, // Zoom in
    relativeSpeed: 300,
  });

  await client.send('Input.synthesizePinchGesture', {
    x: 200,
    y: 400,
    scaleFactor: 0.5, // Zoom out
    relativeSpeed: 300,
  });
});
```

## Screen Orientation

```typescript
test('orientation changes', async ({ page }) => {
  // Start in portrait
  await page.setViewportSize({ width: 393, height: 852 });
  await expect(page.locator('.mobile-nav')).toBeVisible();

  // Rotate to landscape
  await page.setViewportSize({ width: 852, height: 393 });
  await expect(page.locator('.desktop-nav')).toBeVisible();
});

// Test both orientations
test.describe('responsive design', () => {
  test('portrait mode', async ({ page }) => {
    await page.setViewportSize({ width: 393, height: 852 });
    // Test portrait-specific UI
  });

  test('landscape mode', async ({ page }) => {
    await page.setViewportSize({ width: 852, height: 393 });
    // Test landscape-specific UI
  });
});
```

## Network Conditions

### Throttling

```typescript
test('slow 3G network', async ({ page, context }) => {
  // Chromium-only: use CDP
  const client = await context.newCDPSession(page);

  await client.send('Network.emulateNetworkConditions', {
    offline: false,
    downloadThroughput: (500 * 1024) / 8, // 500 kbps
    uploadThroughput: (500 * 1024) / 8,
    latency: 400, // 400ms
  });

  await page.goto('/');
  await expect(page.locator('.loading')).toBeVisible();
  await expect(page.locator('.content')).toBeVisible({ timeout: 30000 });
});

// Preset network conditions
const networkProfiles = {
  '4G': { downloadThroughput: 4_000_000, uploadThroughput: 3_000_000, latency: 20 },
  '3G': { downloadThroughput: 1_500_000, uploadThroughput: 750_000, latency: 100 },
  'Slow 3G': { downloadThroughput: 500_000, uploadThroughput: 500_000, latency: 400 },
  'Offline': { offline: true, downloadThroughput: 0, uploadThroughput: 0, latency: 0 },
};
```

### Offline Mode

```typescript
test('offline mode', async ({ page, context }) => {
  // Navigate while online
  await page.goto('/');

  // Go offline
  await context.setOffline(true);

  // Test offline behavior
  await page.getByRole('button', { name: 'Save' }).click();
  await expect(page.getByText('Saved offline')).toBeVisible();

  // Go back online
  await context.setOffline(false);
  await expect(page.getByText('Synced')).toBeVisible();
});
```

## Geolocation

```typescript
test('geolocation', async ({ page, context }) => {
  // Grant geolocation permission
  await context.grantPermissions(['geolocation']);

  // Set location (San Francisco)
  await context.setGeolocation({ latitude: 37.7749, longitude: -122.4194 });

  await page.goto('/nearby');
  await expect(page.getByText('San Francisco')).toBeVisible();

  // Change location (New York)
  await context.setGeolocation({ latitude: 40.7128, longitude: -74.0060 });
  await page.reload();
  await expect(page.getByText('New York')).toBeVisible();
});
```

## Mobile-Specific Features

### Viewport Meta Tag Testing

```typescript
test('viewport meta tag', async ({ page }) => {
  await page.goto('/');

  const viewport = await page.evaluate(() => {
    const meta = document.querySelector('meta[name="viewport"]');
    return meta?.getAttribute('content');
  });

  expect(viewport).toContain('width=device-width');
  expect(viewport).toContain('initial-scale=1');
});
```

### Safe Area Testing (iOS Notch)

```typescript
test('safe area insets', async ({ page }) => {
  await page.goto('/');

  // Check CSS env() usage
  const headerPadding = await page.evaluate(() => {
    return getComputedStyle(document.querySelector('header')!).paddingTop;
  });

  // Verify safe area is respected
  expect(parseInt(headerPadding)).toBeGreaterThanOrEqual(44);
});
```

### PWA Testing

```typescript
test('PWA install prompt', async ({ page, context }) => {
  // Listen for beforeinstallprompt
  const installPrompt = page.evaluate(() => {
    return new Promise((resolve) => {
      window.addEventListener('beforeinstallprompt', (e) => {
        resolve(true);
      });
      setTimeout(() => resolve(false), 5000);
    });
  });

  await page.goto('/');
  const canInstall = await installPrompt;
  expect(canInstall).toBe(true);
});

test('service worker registration', async ({ page }) => {
  await page.goto('/');

  const swRegistered = await page.evaluate(async () => {
    const registration = await navigator.serviceWorker.getRegistration();
    return !!registration;
  });

  expect(swRegistered).toBe(true);
});
```

## Page Object Pattern for Mobile

```typescript
// pages/MobileBasePage.ts
export class MobileBasePage {
  constructor(protected page: Page) {}

  async swipeLeft(locator: Locator) {
    const box = await locator.boundingBox();
    if (!box) throw new Error('Element not visible');

    await this.page.mouse.move(box.x + box.width * 0.8, box.y + box.height / 2);
    await this.page.mouse.down();
    await this.page.mouse.move(box.x + box.width * 0.2, box.y + box.height / 2, { steps: 10 });
    await this.page.mouse.up();
  }

  async pullToRefresh() {
    await this.page.mouse.move(200, 100);
    await this.page.mouse.down();
    await this.page.mouse.move(200, 400, { steps: 20 });
    await this.page.mouse.up();
  }

  async scrollToBottom() {
    await this.page.evaluate(() => {
      window.scrollTo(0, document.body.scrollHeight);
    });
  }
}

// pages/MobileHomePage.ts
export class MobileHomePage extends MobileBasePage {
  readonly hamburgerMenu = this.page.getByRole('button', { name: 'Menu' });
  readonly searchInput = this.page.getByPlaceholder('Search');

  async openMobileMenu() {
    await this.hamburgerMenu.tap();
    await expect(this.page.locator('.mobile-nav')).toBeVisible();
  }
}
```

## Mobile Test Fixtures

```typescript
// fixtures/mobile.ts
import { test as base, devices } from '@playwright/test';

type MobileFixtures = {
  iPhonePage: Page;
  androidPage: Page;
};

export const test = base.extend<MobileFixtures>({
  iPhonePage: async ({ browser }, use) => {
    const context = await browser.newContext({
      ...devices['iPhone 15'],
    });
    const page = await context.newPage();
    await use(page);
    await context.close();
  },

  androidPage: async ({ browser }, use) => {
    const context = await browser.newContext({
      ...devices['Pixel 8'],
    });
    const page = await context.newPage();
    await use(page);
    await context.close();
  },
});

// Usage
test('mobile navigation', async ({ iPhonePage, androidPage }) => {
  // Test on both devices in parallel
  await Promise.all([
    testMobileNav(iPhonePage),
    testMobileNav(androidPage),
  ]);
});
```

## Running Mobile Tests

```bash
# Run on specific device
npx playwright test --project="iPhone 15"

# Run on all mobile devices
npx playwright test --project="iPhone 15" --project="Pixel 8"

# Generate tests with mobile emulation
npx playwright codegen --device="iPhone 15" https://example.com

# Debug mobile tests
npx playwright test --project="iPhone 15" --debug
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Device configuration for playwright.config.ts
2. Touch gesture utilities for the specified interactions
3. Mobile-specific test examples
4. Network/offline testing setup if needed
5. Page Object Model with mobile helpers
6. Test commands for running on mobile devices
