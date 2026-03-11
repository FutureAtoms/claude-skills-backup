---
name: playwright-component-testing
description: Set up Playwright component testing for React, Vue, Angular, and Svelte with isolated component rendering
argument-hint: "<framework and component name>"
allowed-tools: Read, Write, Edit, Bash(npx playwright test, npm install, pnpm add), Glob, Grep
---

# Playwright Component Testing

Set up isolated component testing: $ARGUMENTS

## Expert Knowledge

You are a Playwright component testing specialist with expertise in:
- React, Vue, Angular, and Svelte component testing
- Isolated component rendering with @playwright/experimental-ct-*
- Mock Service Worker (MSW) integration
- Props and state testing
- Event handling verification
- Accessibility testing for components

## Installation by Framework

### React

```bash
npm init playwright@latest -- --ct
# or
npm install -D @playwright/experimental-ct-react
```

### Vue

```bash
npm install -D @playwright/experimental-ct-vue
```

### Svelte

```bash
npm install -D @playwright/experimental-ct-svelte
```

### Angular

```bash
npm install -D @playwright/experimental-ct-angular
```

## Configuration

### playwright-ct.config.ts

```typescript
import { defineConfig, devices } from '@playwright/experimental-ct-react';

export default defineConfig({
  testDir: './tests/components',

  // Snapshot directory
  snapshotDir: './tests/__snapshots__',

  // Timeout for component mounting
  timeout: 10000,

  // Fully parallel execution
  fullyParallel: true,

  // Fail fast in CI
  forbidOnly: !!process.env.CI,

  // Retry on CI
  retries: process.env.CI ? 2 : 0,

  use: {
    // Trace on first retry
    trace: 'on-first-retry',

    // CT specific options
    ctPort: 3100,
    ctViteConfig: {
      // Custom Vite config for CT
      resolve: {
        alias: {
          '@': './src',
        },
      },
    },
  },

  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
    },
    {
      name: 'firefox',
      use: { ...devices['Desktop Firefox'] },
    },
    {
      name: 'webkit',
      use: { ...devices['Desktop Safari'] },
    },
  ],
});
```

### playwright/index.tsx (React)

```typescript
// playwright/index.tsx - Component test entry point
import { beforeMount, afterMount } from '@playwright/experimental-ct-react/hooks';
import '../src/index.css'; // Global styles

// Setup before mounting
beforeMount(async ({ App }) => {
  // Wrap with providers
  return (
    <ThemeProvider>
      <App />
    </ThemeProvider>
  );
});
```

## React Component Testing

### Basic Test

```typescript
// tests/components/Button.spec.tsx
import { test, expect } from '@playwright/experimental-ct-react';
import { Button } from '../../src/components/Button';

test('renders button with text', async ({ mount }) => {
  const component = await mount(<Button>Click me</Button>);

  await expect(component).toContainText('Click me');
  await expect(component).toHaveRole('button');
});

test('handles click events', async ({ mount }) => {
  let clicked = false;

  const component = await mount(
    <Button onClick={() => { clicked = true; }}>
      Click me
    </Button>
  );

  await component.click();
  expect(clicked).toBe(true);
});

test('applies variant styles', async ({ mount }) => {
  const primary = await mount(<Button variant="primary">Primary</Button>);
  const secondary = await mount(<Button variant="secondary">Secondary</Button>);

  await expect(primary).toHaveClass(/btn-primary/);
  await expect(secondary).toHaveClass(/btn-secondary/);
});
```

### Testing with Props

```typescript
// tests/components/UserCard.spec.tsx
import { test, expect } from '@playwright/experimental-ct-react';
import { UserCard } from '../../src/components/UserCard';

const mockUser = {
  id: 1,
  name: 'John Doe',
  email: 'john@example.com',
  avatar: 'https://placekitten.com/100/100',
};

test('displays user information', async ({ mount }) => {
  const component = await mount(<UserCard user={mockUser} />);

  await expect(component.getByText('John Doe')).toBeVisible();
  await expect(component.getByText('john@example.com')).toBeVisible();
  await expect(component.getByRole('img')).toHaveAttribute('src', mockUser.avatar);
});

test('handles missing avatar gracefully', async ({ mount }) => {
  const userWithoutAvatar = { ...mockUser, avatar: undefined };
  const component = await mount(<UserCard user={userWithoutAvatar} />);

  await expect(component.getByRole('img')).toHaveAttribute('src', /default-avatar/);
});
```

### Testing with Slots/Children

```typescript
// tests/components/Modal.spec.tsx
import { test, expect } from '@playwright/experimental-ct-react';
import { Modal } from '../../src/components/Modal';

test('renders children content', async ({ mount }) => {
  const component = await mount(
    <Modal isOpen={true} title="Confirm Action">
      <p>Are you sure you want to continue?</p>
      <button>Confirm</button>
      <button>Cancel</button>
    </Modal>
  );

  await expect(component.getByText('Confirm Action')).toBeVisible();
  await expect(component.getByText('Are you sure')).toBeVisible();
  await expect(component.getByRole('button', { name: 'Confirm' })).toBeVisible();
});

test('closes on backdrop click', async ({ mount }) => {
  let closed = false;

  const component = await mount(
    <Modal isOpen={true} onClose={() => { closed = true; }}>
      Content
    </Modal>
  );

  await component.locator('.backdrop').click();
  expect(closed).toBe(true);
});
```

## Vue Component Testing

### Basic Test

```typescript
// tests/components/Button.spec.ts
import { test, expect } from '@playwright/experimental-ct-vue';
import Button from '../../src/components/Button.vue';

test('renders button with text', async ({ mount }) => {
  const component = await mount(Button, {
    props: {
      label: 'Click me',
    },
  });

  await expect(component).toContainText('Click me');
});

test('emits click event', async ({ mount }) => {
  const messages: string[] = [];

  const component = await mount(Button, {
    props: {
      label: 'Click',
    },
    on: {
      click: () => messages.push('clicked'),
    },
  });

  await component.click();
  expect(messages).toEqual(['clicked']);
});
```

### Testing with Slots

```typescript
// tests/components/Card.spec.ts
import { test, expect } from '@playwright/experimental-ct-vue';
import Card from '../../src/components/Card.vue';

test('renders slot content', async ({ mount }) => {
  const component = await mount(Card, {
    slots: {
      default: '<p>Card content</p>',
      header: '<h2>Card Title</h2>',
      footer: '<button>Action</button>',
    },
  });

  await expect(component.getByText('Card Title')).toBeVisible();
  await expect(component.getByText('Card content')).toBeVisible();
  await expect(component.getByRole('button')).toBeVisible();
});
```

## Svelte Component Testing

```typescript
// tests/components/Counter.spec.ts
import { test, expect } from '@playwright/experimental-ct-svelte';
import Counter from '../../src/components/Counter.svelte';

test('increments count', async ({ mount }) => {
  const component = await mount(Counter, {
    props: {
      initialCount: 0,
    },
  });

  await expect(component.getByText('Count: 0')).toBeVisible();
  await component.getByRole('button', { name: 'Increment' }).click();
  await expect(component.getByText('Count: 1')).toBeVisible();
});

test('dispatches change event', async ({ mount }) => {
  const values: number[] = [];

  const component = await mount(Counter, {
    props: { initialCount: 5 },
    on: {
      change: (e: CustomEvent<number>) => values.push(e.detail),
    },
  });

  await component.getByRole('button', { name: 'Increment' }).click();
  expect(values).toEqual([6]);
});
```

## MSW Integration

### Setup MSW Handlers

```typescript
// playwright/msw-handlers.ts
import { http, HttpResponse } from 'msw';

export const handlers = [
  http.get('/api/user', () => {
    return HttpResponse.json({
      id: 1,
      name: 'Test User',
      email: 'test@example.com',
    });
  }),

  http.post('/api/login', async ({ request }) => {
    const body = await request.json();
    if (body.email === 'test@example.com') {
      return HttpResponse.json({ token: 'fake-token' });
    }
    return HttpResponse.json({ error: 'Invalid credentials' }, { status: 401 });
  }),
];
```

### Using MSW in Tests

```typescript
// tests/components/UserProfile.spec.tsx
import { test, expect } from '@playwright/experimental-ct-react';
import { setupServer } from 'msw/node';
import { http, HttpResponse } from 'msw';
import { UserProfile } from '../../src/components/UserProfile';

const server = setupServer();

test.beforeAll(() => server.listen());
test.afterEach(() => server.resetHandlers());
test.afterAll(() => server.close());

test('loads and displays user data', async ({ mount }) => {
  server.use(
    http.get('/api/user/1', () => {
      return HttpResponse.json({
        id: 1,
        name: 'John Doe',
        email: 'john@example.com',
      });
    })
  );

  const component = await mount(<UserProfile userId={1} />);

  await expect(component.getByText('John Doe')).toBeVisible();
  await expect(component.getByText('john@example.com')).toBeVisible();
});

test('handles API errors', async ({ mount }) => {
  server.use(
    http.get('/api/user/1', () => {
      return HttpResponse.json({ error: 'Not found' }, { status: 404 });
    })
  );

  const component = await mount(<UserProfile userId={1} />);

  await expect(component.getByText('User not found')).toBeVisible();
});
```

## Form Component Testing

```typescript
// tests/components/LoginForm.spec.tsx
import { test, expect } from '@playwright/experimental-ct-react';
import { LoginForm } from '../../src/components/LoginForm';

test('validates required fields', async ({ mount }) => {
  const component = await mount(<LoginForm onSubmit={() => {}} />);

  await component.getByRole('button', { name: 'Sign In' }).click();

  await expect(component.getByText('Email is required')).toBeVisible();
  await expect(component.getByText('Password is required')).toBeVisible();
});

test('validates email format', async ({ mount }) => {
  const component = await mount(<LoginForm onSubmit={() => {}} />);

  await component.getByLabel('Email').fill('invalid-email');
  await component.getByLabel('Password').fill('password123');
  await component.getByRole('button', { name: 'Sign In' }).click();

  await expect(component.getByText('Invalid email address')).toBeVisible();
});

test('submits valid form', async ({ mount }) => {
  let submittedData: any = null;

  const component = await mount(
    <LoginForm onSubmit={(data) => { submittedData = data; }} />
  );

  await component.getByLabel('Email').fill('test@example.com');
  await component.getByLabel('Password').fill('password123');
  await component.getByRole('button', { name: 'Sign In' }).click();

  expect(submittedData).toEqual({
    email: 'test@example.com',
    password: 'password123',
  });
});
```

## Accessibility Testing

```typescript
// tests/components/Accordion.spec.tsx
import { test, expect } from '@playwright/experimental-ct-react';
import { Accordion } from '../../src/components/Accordion';

test('has correct ARIA attributes', async ({ mount }) => {
  const component = await mount(
    <Accordion items={[
      { title: 'Section 1', content: 'Content 1' },
      { title: 'Section 2', content: 'Content 2' },
    ]} />
  );

  const trigger = component.getByRole('button', { name: 'Section 1' });
  const panel = component.getByRole('region', { name: 'Section 1' });

  // Initially collapsed
  await expect(trigger).toHaveAttribute('aria-expanded', 'false');
  await expect(panel).toBeHidden();

  // Expand
  await trigger.click();
  await expect(trigger).toHaveAttribute('aria-expanded', 'true');
  await expect(panel).toBeVisible();
});

test('supports keyboard navigation', async ({ mount }) => {
  const component = await mount(
    <Accordion items={[
      { title: 'Section 1', content: 'Content 1' },
      { title: 'Section 2', content: 'Content 2' },
    ]} />
  );

  const firstTrigger = component.getByRole('button', { name: 'Section 1' });
  const secondTrigger = component.getByRole('button', { name: 'Section 2' });

  // Focus first trigger
  await firstTrigger.focus();
  await expect(firstTrigger).toBeFocused();

  // Press Enter to expand
  await firstTrigger.press('Enter');
  await expect(firstTrigger).toHaveAttribute('aria-expanded', 'true');

  // Arrow down to next
  await firstTrigger.press('ArrowDown');
  await expect(secondTrigger).toBeFocused();
});
```

## Running Component Tests

```bash
# Run all component tests
npx playwright test -c playwright-ct.config.ts

# Run specific test file
npx playwright test -c playwright-ct.config.ts tests/components/Button.spec.tsx

# Run in headed mode
npx playwright test -c playwright-ct.config.ts --headed

# Run with UI mode
npx playwright test -c playwright-ct.config.ts --ui

# Update snapshots
npx playwright test -c playwright-ct.config.ts --update-snapshots
```

## Project Structure

```
src/
├── components/
│   ├── Button.tsx
│   ├── Modal.tsx
│   └── UserCard.tsx
tests/
├── components/
│   ├── Button.spec.tsx
│   ├── Modal.spec.tsx
│   └── UserCard.spec.tsx
├── __snapshots__/
playwright/
├── index.tsx          # CT entry point
└── msw-handlers.ts    # API mocks
playwright-ct.config.ts
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Component test configuration (playwright-ct.config.ts)
2. Test file with comprehensive component tests
3. Props and event testing examples
4. MSW handlers for API mocking if needed
5. Accessibility test assertions
6. Commands for running component tests
