# /web-api - API Endpoint Generation

Generate REST and GraphQL API endpoints for Node.js and Python backends.

## Backend Framework Detection

| Framework   | Language | Detection                |
| ----------- | -------- | ------------------------ |
| Express     | Node.js  | `package.json` → express |
| Fastify     | Node.js  | `package.json` → fastify |
| NestJS      | Node.js  | `nest-cli.json`          |
| FastAPI     | Python   | `main.py` → FastAPI      |
| Flask       | Python   | `app.py` → Flask         |
| Django REST | Python   | `manage.py`              |

## REST API Patterns

### FastAPI Endpoint

```
/web-api Create a CRUD API for users with FastAPI
```

Generates:

```python
# app/api/v1/endpoints/users.py
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.crud import crud_user
from app.schemas.user import UserCreate, UserUpdate, UserResponse

router = APIRouter()

@router.get("/", response_model=list[UserResponse])
async def list_users(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user),
):
    """List all users with pagination."""
    users = crud_user.get_multi(db, skip=skip, limit=limit)
    return users

@router.post("/", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
async def create_user(
    user_in: UserCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user),
):
    """Create a new user."""
    user = crud_user.get_by_email(db, email=user_in.email)
    if user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="User with this email already exists",
        )
    user = crud_user.create(db, obj_in=user_in)
    return user

@router.get("/{user_id}", response_model=UserResponse)
async def get_user(
    user_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user),
):
    """Get a user by ID."""
    user = crud_user.get(db, id=user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return user

@router.put("/{user_id}", response_model=UserResponse)
async def update_user(
    user_id: int,
    user_in: UserUpdate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user),
):
    """Update a user."""
    user = crud_user.get(db, id=user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    user = crud_user.update(db, db_obj=user, obj_in=user_in)
    return user

@router.delete("/{user_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_user(
    user_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user),
):
    """Delete a user."""
    user = crud_user.get(db, id=user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    crud_user.remove(db, id=user_id)
```

### Express + TypeScript Endpoint

```
/web-api Create a products API with Express and Prisma
```

Generates:

```typescript
// src/routes/products.ts
import { Router, Request, Response, NextFunction } from "express";
import { z } from "zod";
import { prisma } from "../lib/prisma";
import { authenticate } from "../middleware/auth";

const router = Router();

const ProductSchema = z.object({
  name: z.string().min(1),
  description: z.string().optional(),
  price: z.number().positive(),
  category: z.string(),
});

// GET /products
router.get("/", async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { page = 1, limit = 10, category } = req.query;

    const products = await prisma.product.findMany({
      where: category ? { category: String(category) } : undefined,
      skip: (Number(page) - 1) * Number(limit),
      take: Number(limit),
      orderBy: { createdAt: "desc" },
    });

    const total = await prisma.product.count();

    res.json({
      data: products,
      pagination: {
        page: Number(page),
        limit: Number(limit),
        total,
        totalPages: Math.ceil(total / Number(limit)),
      },
    });
  } catch (error) {
    next(error);
  }
});

// POST /products
router.post(
  "/",
  authenticate,
  async (req: Request, res: Response, next: NextFunction) => {
    try {
      const data = ProductSchema.parse(req.body);

      const product = await prisma.product.create({
        data,
      });

      res.status(201).json(product);
    } catch (error) {
      next(error);
    }
  },
);

export default router;
```

## GraphQL API

```
/web-api Create a GraphQL API for blog posts with Apollo Server
```

Generates type definitions, resolvers, and data sources.

## API Features

### Authentication

```
/web-api Add JWT authentication middleware to the API
```

### Validation

```
/web-api Add Zod/Pydantic validation to user endpoints
```

### Rate Limiting

```
/web-api Add rate limiting to the public API endpoints
```

### Documentation

```
/web-api Generate OpenAPI/Swagger documentation for the API
```

## Usage Examples

### CRUD Endpoints

```
/web-api Create CRUD endpoints for orders resource
```

### Webhook Handler

```
/web-api Create a Stripe webhook handler for payment events
```

### File Upload

```
/web-api Create a file upload endpoint with S3 integration
```

### Batch Operations

```
/web-api Create bulk import/export endpoints for products
```

## Generated Files

| File               | Purpose            |
| ------------------ | ------------------ |
| `routes/*.ts`      | Route handlers     |
| `controllers/*.ts` | Business logic     |
| `schemas/*.ts`     | Validation schemas |
| `middleware/*.ts`  | Auth, validation   |
| `tests/*.test.ts`  | API tests          |

## ChipOS App Pack

- **Tier:** Free
- **App ID:** web-development
- **Extension:** chipos-web-development
