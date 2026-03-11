---
name: playwright-api-testing
description: Set up Playwright API testing with APIRequestContext for REST endpoints, schema validation, and authentication
argument-hint: "<API endpoint or testing scenario>"
allowed-tools: Read, Write, Edit, Bash(npx playwright test, npm install), Glob, Grep
---

# Playwright API Testing

Set up API testing with Playwright: $ARGUMENTS

## Expert Knowledge

You are a Playwright API testing specialist with expertise in:
- APIRequestContext for REST API testing
- Request/response validation
- JSON schema validation with Zod/AJV
- Authentication flows (Bearer, OAuth, API keys)
- GraphQL testing
- API mocking and interception
- Performance testing for APIs

## Basic Configuration

### playwright.config.ts

```typescript
import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './tests/api',

  use: {
    // Base URL for API requests
    baseURL: process.env.API_URL || 'https://api.example.com',

    // Extra HTTP headers
    extraHTTPHeaders: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  },

  projects: [
    {
      name: 'api',
      testMatch: /.*\.api\.spec\.ts/,
    },
  ],
});
```

## APIRequestContext Basics

### Creating API Context

```typescript
import { test, expect, request } from '@playwright/test';

// Using global request fixture
test('GET request', async ({ request }) => {
  const response = await request.get('/users');

  expect(response.ok()).toBeTruthy();
  expect(response.status()).toBe(200);

  const data = await response.json();
  expect(data).toHaveProperty('users');
});

// Creating standalone context
test('standalone API context', async () => {
  const apiContext = await request.newContext({
    baseURL: 'https://api.example.com',
    extraHTTPHeaders: {
      'Authorization': 'Bearer token123',
    },
  });

  const response = await apiContext.get('/users');
  expect(response.ok()).toBeTruthy();

  await apiContext.dispose();
});
```

### HTTP Methods

```typescript
test.describe('CRUD operations', () => {
  test('GET - list resources', async ({ request }) => {
    const response = await request.get('/users');
    expect(response.status()).toBe(200);
  });

  test('GET - single resource', async ({ request }) => {
    const response = await request.get('/users/1');
    expect(response.status()).toBe(200);

    const user = await response.json();
    expect(user.id).toBe(1);
  });

  test('POST - create resource', async ({ request }) => {
    const response = await request.post('/users', {
      data: {
        name: 'John Doe',
        email: 'john@example.com',
      },
    });

    expect(response.status()).toBe(201);

    const user = await response.json();
    expect(user.id).toBeDefined();
    expect(user.name).toBe('John Doe');
  });

  test('PUT - update resource', async ({ request }) => {
    const response = await request.put('/users/1', {
      data: {
        name: 'Jane Doe',
        email: 'jane@example.com',
      },
    });

    expect(response.status()).toBe(200);

    const user = await response.json();
    expect(user.name).toBe('Jane Doe');
  });

  test('PATCH - partial update', async ({ request }) => {
    const response = await request.patch('/users/1', {
      data: {
        name: 'Updated Name',
      },
    });

    expect(response.status()).toBe(200);
  });

  test('DELETE - remove resource', async ({ request }) => {
    const response = await request.delete('/users/1');
    expect(response.status()).toBe(204);
  });
});
```

## Schema Validation

### With Zod

```typescript
import { z } from 'zod';
import { test, expect } from '@playwright/test';

// Define schemas
const UserSchema = z.object({
  id: z.number(),
  name: z.string(),
  email: z.string().email(),
  createdAt: z.string().datetime(),
  role: z.enum(['admin', 'user', 'guest']),
});

const UsersResponseSchema = z.object({
  users: z.array(UserSchema),
  total: z.number(),
  page: z.number(),
  perPage: z.number(),
});

test('validates response schema', async ({ request }) => {
  const response = await request.get('/users');
  const data = await response.json();

  // Validate against schema (throws if invalid)
  const validated = UsersResponseSchema.parse(data);

  expect(validated.users.length).toBeGreaterThan(0);
  expect(validated.total).toBeGreaterThanOrEqual(validated.users.length);
});

test('validates user creation response', async ({ request }) => {
  const response = await request.post('/users', {
    data: {
      name: 'Test User',
      email: 'test@example.com',
    },
  });

  const user = UserSchema.parse(await response.json());
  expect(user.role).toBe('user'); // Default role
});
```

### With AJV

```typescript
import Ajv from 'ajv';
import addFormats from 'ajv-formats';

const ajv = new Ajv();
addFormats(ajv);

const userSchema = {
  type: 'object',
  required: ['id', 'name', 'email'],
  properties: {
    id: { type: 'number' },
    name: { type: 'string', minLength: 1 },
    email: { type: 'string', format: 'email' },
    createdAt: { type: 'string', format: 'date-time' },
  },
};

const validateUser = ajv.compile(userSchema);

test('validates with AJV', async ({ request }) => {
  const response = await request.get('/users/1');
  const user = await response.json();

  const valid = validateUser(user);

  if (!valid) {
    console.error(validateUser.errors);
  }

  expect(valid).toBe(true);
});
```

## Authentication Patterns

### Bearer Token

```typescript
import { test as base } from '@playwright/test';

// Extend test with authenticated context
const test = base.extend<{ authRequest: APIRequestContext }>({
  authRequest: async ({ playwright }, use) => {
    // Login to get token
    const loginContext = await playwright.request.newContext();
    const loginResponse = await loginContext.post('https://api.example.com/auth/login', {
      data: {
        email: process.env.TEST_USER,
        password: process.env.TEST_PASSWORD,
      },
    });

    const { token } = await loginResponse.json();
    await loginContext.dispose();

    // Create authenticated context
    const authContext = await playwright.request.newContext({
      baseURL: 'https://api.example.com',
      extraHTTPHeaders: {
        'Authorization': `Bearer ${token}`,
      },
    });

    await use(authContext);
    await authContext.dispose();
  },
});

test('authenticated request', async ({ authRequest }) => {
  const response = await authRequest.get('/users/me');
  expect(response.ok()).toBeTruthy();
});
```

### API Key

```typescript
const test = base.extend<{ apiKeyRequest: APIRequestContext }>({
  apiKeyRequest: async ({ playwright }, use) => {
    const context = await playwright.request.newContext({
      baseURL: 'https://api.example.com',
      extraHTTPHeaders: {
        'X-API-Key': process.env.API_KEY!,
      },
    });

    await use(context);
    await context.dispose();
  },
});
```

### OAuth2

```typescript
async function getOAuthToken(): Promise<string> {
  const context = await request.newContext();

  const response = await context.post('https://auth.example.com/oauth/token', {
    form: {
      grant_type: 'client_credentials',
      client_id: process.env.CLIENT_ID!,
      client_secret: process.env.CLIENT_SECRET!,
      scope: 'read write',
    },
  });

  const { access_token } = await response.json();
  await context.dispose();

  return access_token;
}

test.beforeAll(async () => {
  process.env.OAUTH_TOKEN = await getOAuthToken();
});
```

## Error Handling Tests

```typescript
test.describe('error responses', () => {
  test('400 - bad request', async ({ request }) => {
    const response = await request.post('/users', {
      data: {
        // Missing required fields
      },
    });

    expect(response.status()).toBe(400);

    const error = await response.json();
    expect(error.code).toBe('VALIDATION_ERROR');
    expect(error.errors).toBeDefined();
  });

  test('401 - unauthorized', async ({ request }) => {
    const response = await request.get('/protected', {
      headers: {
        'Authorization': 'Bearer invalid-token',
      },
    });

    expect(response.status()).toBe(401);
  });

  test('403 - forbidden', async ({ request }) => {
    // Using user token for admin endpoint
    const response = await request.delete('/admin/users/1');
    expect(response.status()).toBe(403);
  });

  test('404 - not found', async ({ request }) => {
    const response = await request.get('/users/99999');
    expect(response.status()).toBe(404);
  });

  test('429 - rate limited', async ({ request }) => {
    // Make many requests quickly
    const requests = Array(100).fill(null).map(() =>
      request.get('/users')
    );

    const responses = await Promise.all(requests);
    const rateLimited = responses.some(r => r.status() === 429);

    expect(rateLimited).toBe(true);
  });
});
```

## GraphQL Testing

```typescript
test.describe('GraphQL API', () => {
  test('query users', async ({ request }) => {
    const response = await request.post('/graphql', {
      data: {
        query: `
          query GetUsers($limit: Int) {
            users(limit: $limit) {
              id
              name
              email
            }
          }
        `,
        variables: {
          limit: 10,
        },
      },
    });

    expect(response.ok()).toBeTruthy();

    const { data, errors } = await response.json();
    expect(errors).toBeUndefined();
    expect(data.users).toHaveLength(10);
  });

  test('mutation create user', async ({ request }) => {
    const response = await request.post('/graphql', {
      data: {
        query: `
          mutation CreateUser($input: CreateUserInput!) {
            createUser(input: $input) {
              id
              name
              email
            }
          }
        `,
        variables: {
          input: {
            name: 'Test User',
            email: 'test@example.com',
          },
        },
      },
    });

    const { data, errors } = await response.json();
    expect(errors).toBeUndefined();
    expect(data.createUser.id).toBeDefined();
  });
});
```

## API Mocking

### Mock API Responses

```typescript
test('mock API response', async ({ page }) => {
  // Mock API before navigation
  await page.route('**/api/users', async (route) => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({
        users: [
          { id: 1, name: 'Mock User' },
        ],
      }),
    });
  });

  await page.goto('/users');
  await expect(page.getByText('Mock User')).toBeVisible();
});

// Mock with delay
await page.route('**/api/slow', async (route) => {
  await new Promise(resolve => setTimeout(resolve, 3000));
  await route.fulfill({ status: 200, body: '{}' });
});

// Mock error
await page.route('**/api/error', async (route) => {
  await route.fulfill({
    status: 500,
    body: JSON.stringify({ error: 'Internal Server Error' }),
  });
});
```

### Intercept and Modify

```typescript
test('modify API response', async ({ page }) => {
  await page.route('**/api/users', async (route) => {
    // Fetch real response
    const response = await route.fetch();
    const json = await response.json();

    // Modify response
    json.users = json.users.map(user => ({
      ...user,
      name: `[TEST] ${user.name}`,
    }));

    await route.fulfill({
      response,
      body: JSON.stringify(json),
    });
  });

  await page.goto('/users');
});
```

## Performance Testing

```typescript
test('API response time', async ({ request }) => {
  const start = Date.now();
  const response = await request.get('/users');
  const duration = Date.now() - start;

  expect(response.ok()).toBeTruthy();
  expect(duration).toBeLessThan(500); // Under 500ms
});

test('concurrent requests', async ({ request }) => {
  const start = Date.now();

  const requests = Array(10).fill(null).map((_, i) =>
    request.get(`/users/${i + 1}`)
  );

  const responses = await Promise.all(requests);
  const duration = Date.now() - start;

  // All should succeed
  responses.forEach(r => expect(r.ok()).toBeTruthy());

  // Parallel should be faster than sequential
  expect(duration).toBeLessThan(2000);
});
```

## File Upload Testing

```typescript
import fs from 'fs';
import path from 'path';

test('file upload', async ({ request }) => {
  const filePath = path.join(__dirname, 'fixtures', 'test-image.png');
  const fileBuffer = fs.readFileSync(filePath);

  const response = await request.post('/upload', {
    multipart: {
      file: {
        name: 'test-image.png',
        mimeType: 'image/png',
        buffer: fileBuffer,
      },
      description: 'Test upload',
    },
  });

  expect(response.status()).toBe(201);

  const result = await response.json();
  expect(result.url).toContain('test-image.png');
});
```

## Running API Tests

```bash
# Run all API tests
npx playwright test tests/api/

# Run specific test
npx playwright test tests/api/users.api.spec.ts

# Run with debug output
DEBUG=pw:api npx playwright test tests/api/

# Generate API test report
npx playwright test tests/api/ --reporter=html
```

## Deliverables

For: $ARGUMENTS

Provide:
1. API test file with comprehensive endpoint coverage
2. Schema validation setup (Zod or AJV)
3. Authentication fixtures if needed
4. Error handling test cases
5. Mocking examples for frontend integration
6. Performance assertions
7. Commands for running API tests
