# /web-test - Test Generation

Generate unit tests, integration tests, and E2E tests for web applications.

## Test Framework Detection

| Framework | Test Runner  | Detection                           |
| --------- | ------------ | ----------------------------------- |
| React     | Jest + RTL   | `@testing-library/react`            |
| React     | Vitest + RTL | `vitest` + `@testing-library/react` |
| Vue       | Vitest       | `vitest` + `@vue/test-utils`        |
| Angular   | Jest/Karma   | `angular.json`                      |
| Node.js   | Jest         | `jest` in package.json              |
| Node.js   | Vitest       | `vitest` in package.json            |
| Python    | Pytest       | `pytest` in requirements            |
| E2E       | Playwright   | `@playwright/test`                  |
| E2E       | Cypress      | `cypress`                           |

## Unit Test Generation

### React Component Test

```
/web-test Write tests for the Button component
```

Generates:

```tsx
// components/Button/Button.test.tsx
import { render, screen, fireEvent } from "@testing-library/react";
import { describe, it, expect, vi } from "vitest";
import { Button } from "./Button";

describe("Button", () => {
  it("renders children correctly", () => {
    render(<Button>Click me</Button>);
    expect(screen.getByRole("button")).toHaveTextContent("Click me");
  });

  it("applies variant classes", () => {
    render(<Button variant="primary">Primary</Button>);
    expect(screen.getByRole("button")).toHaveClass("bg-primary");
  });

  it("shows loading state", () => {
    render(<Button isLoading>Submit</Button>);
    expect(screen.getByRole("button")).toBeDisabled();
    expect(screen.getByRole("button")).toContainElement(
      screen.getByTestId("loader"),
    );
  });

  it("calls onClick handler", () => {
    const handleClick = vi.fn();
    render(<Button onClick={handleClick}>Click</Button>);

    fireEvent.click(screen.getByRole("button"));
    expect(handleClick).toHaveBeenCalledTimes(1);
  });

  it("is disabled when disabled prop is true", () => {
    const handleClick = vi.fn();
    render(
      <Button disabled onClick={handleClick}>
        Disabled
      </Button>,
    );

    fireEvent.click(screen.getByRole("button"));
    expect(handleClick).not.toHaveBeenCalled();
    expect(screen.getByRole("button")).toBeDisabled();
  });
});
```

### Python Function Test

```
/web-test Write pytest tests for the user service
```

Generates:

```python
# tests/test_user_service.py
import pytest
from unittest.mock import Mock, patch
from app.services.user_service import UserService
from app.schemas.user import UserCreate, UserUpdate

class TestUserService:
    @pytest.fixture
    def mock_db(self):
        return Mock()

    @pytest.fixture
    def user_service(self, mock_db):
        return UserService(db=mock_db)

    def test_create_user_success(self, user_service, mock_db):
        # Arrange
        user_data = UserCreate(
            email="test@example.com",
            name="Test User",
            password="securepass123"
        )
        mock_db.query.return_value.filter.return_value.first.return_value = None

        # Act
        result = user_service.create(user_data)

        # Assert
        assert result.email == "test@example.com"
        mock_db.add.assert_called_once()
        mock_db.commit.assert_called_once()

    def test_create_user_duplicate_email(self, user_service, mock_db):
        # Arrange
        user_data = UserCreate(
            email="existing@example.com",
            name="Test User",
            password="securepass123"
        )
        mock_db.query.return_value.filter.return_value.first.return_value = Mock()

        # Act & Assert
        with pytest.raises(ValueError, match="Email already exists"):
            user_service.create(user_data)

    def test_get_user_by_id(self, user_service, mock_db):
        # Arrange
        mock_user = Mock(id=1, email="test@example.com")
        mock_db.query.return_value.filter.return_value.first.return_value = mock_user

        # Act
        result = user_service.get_by_id(1)

        # Assert
        assert result.id == 1
        assert result.email == "test@example.com"

    def test_get_user_not_found(self, user_service, mock_db):
        # Arrange
        mock_db.query.return_value.filter.return_value.first.return_value = None

        # Act
        result = user_service.get_by_id(999)

        # Assert
        assert result is None
```

## Integration Test Generation

```
/web-test Write API integration tests for the users endpoint
```

Generates tests with test database and fixtures.

## E2E Test Generation

### Playwright Test

```
/web-test Write Playwright E2E tests for the login flow
```

Generates:

```typescript
// e2e/login.spec.ts
import { test, expect } from "@playwright/test";

test.describe("Login Flow", () => {
  test.beforeEach(async ({ page }) => {
    await page.goto("/login");
  });

  test("displays login form", async ({ page }) => {
    await expect(page.getByRole("heading", { name: "Sign In" })).toBeVisible();
    await expect(page.getByLabel("Email")).toBeVisible();
    await expect(page.getByLabel("Password")).toBeVisible();
    await expect(page.getByRole("button", { name: "Sign In" })).toBeVisible();
  });

  test("shows validation errors for empty fields", async ({ page }) => {
    await page.getByRole("button", { name: "Sign In" }).click();

    await expect(page.getByText("Email is required")).toBeVisible();
    await expect(page.getByText("Password is required")).toBeVisible();
  });

  test("shows error for invalid credentials", async ({ page }) => {
    await page.getByLabel("Email").fill("wrong@example.com");
    await page.getByLabel("Password").fill("wrongpassword");
    await page.getByRole("button", { name: "Sign In" }).click();

    await expect(page.getByText("Invalid email or password")).toBeVisible();
  });

  test("redirects to dashboard on successful login", async ({ page }) => {
    await page.getByLabel("Email").fill("test@example.com");
    await page.getByLabel("Password").fill("password123");
    await page.getByRole("button", { name: "Sign In" }).click();

    await expect(page).toHaveURL("/dashboard");
    await expect(page.getByText("Welcome back")).toBeVisible();
  });
});
```

## Test Patterns

### Snapshot Testing

```
/web-test Add snapshot tests for UI components
```

### Mocking

```
/web-test Create tests with mocked API responses
```

### Coverage

```
/web-test Add tests to improve coverage for user module
```

### TDD

```
/web-test Write failing tests for the new feature first
```

## Usage Examples

### Component Tests

```
/web-test Write tests for all components in src/components/
```

### API Tests

```
/web-test Generate API tests for all endpoints in routes/
```

### Hook Tests

```
/web-test Write tests for the useAuth custom hook
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** web-development
- **Extension:** chipos-web-development
