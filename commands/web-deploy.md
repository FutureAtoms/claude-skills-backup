# /web-deploy - Deployment Configuration

Generate deployment configurations for various platforms and environments.

## Platform Support

| Platform         | Type              | Config Files                       |
| ---------------- | ----------------- | ---------------------------------- |
| Vercel           | Serverless        | `vercel.json`                      |
| Netlify          | Static/Serverless | `netlify.toml`                     |
| Docker           | Container         | `Dockerfile`, `docker-compose.yml` |
| Railway          | PaaS              | `railway.json`                     |
| Fly.io           | Edge              | `fly.toml`                         |
| GitHub Actions   | CI/CD             | `.github/workflows/`               |
| AWS (ECS/Lambda) | Cloud             | CDK/Terraform                      |
| Google Cloud Run | Container         | `cloudbuild.yaml`                  |

## Docker Configuration

```
/web-deploy Create Docker configuration for this Node.js app
```

Generates:

```dockerfile
# Dockerfile
FROM node:20-alpine AS base

# Install dependencies only when needed
FROM base AS deps
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci

# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN npm run build

# Production image
FROM base AS runner
WORKDIR /app
ENV NODE_ENV=production

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs
EXPOSE 3000
ENV PORT 3000
ENV HOSTNAME "0.0.0.0"

CMD ["node", "server.js"]
```

```yaml
# docker-compose.yml
version: "3.8"

services:
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - DATABASE_URL=${DATABASE_URL}
      - REDIS_URL=${REDIS_URL}
    depends_on:
      - db
      - redis

  db:
    image: postgres:15-alpine
    volumes:
      - postgres_data:/var/lib/postgresql/data
    environment:
      - POSTGRES_USER=${POSTGRES_USER}
      - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
      - POSTGRES_DB=${POSTGRES_DB}

  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data

volumes:
  postgres_data:
  redis_data:
```

## Vercel Configuration

```
/web-deploy Configure this Next.js app for Vercel deployment
```

Generates:

```json
// vercel.json
{
  "buildCommand": "npm run build",
  "outputDirectory": ".next",
  "framework": "nextjs",
  "regions": ["iad1"],
  "env": {
    "DATABASE_URL": "@database-url",
    "NEXT_PUBLIC_API_URL": "@api-url"
  },
  "headers": [
    {
      "source": "/api/(.*)",
      "headers": [{ "key": "Cache-Control", "value": "no-store" }]
    }
  ],
  "rewrites": [{ "source": "/api/:path*", "destination": "/api/:path*" }]
}
```

## GitHub Actions CI/CD

```
/web-deploy Create GitHub Actions workflow for this project
```

Generates:

```yaml
# .github/workflows/ci.yml
name: CI/CD

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: "20"
          cache: "npm"

      - name: Install dependencies
        run: npm ci

      - name: Run linting
        run: npm run lint

      - name: Run tests
        run: npm run test -- --coverage

      - name: Upload coverage
        uses: codecov/codecov-action@v3

  build:
    runs-on: ubuntu-latest
    needs: test
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: "20"
          cache: "npm"

      - name: Install dependencies
        run: npm ci

      - name: Build
        run: npm run build

  deploy:
    runs-on: ubuntu-latest
    needs: build
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4

      - name: Deploy to Vercel
        uses: amondnet/vercel-action@v25
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: ${{ secrets.VERCEL_PROJECT_ID }}
          vercel-args: "--prod"
```

## Cloud Run Configuration

```
/web-deploy Create Cloud Run deployment for FastAPI
```

Generates:

```yaml
# cloudbuild.yaml
steps:
  - name: "gcr.io/cloud-builders/docker"
    args: ["build", "-t", "gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA", "."]

  - name: "gcr.io/cloud-builders/docker"
    args: ["push", "gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA"]

  - name: "gcr.io/google.com/cloudsdktool/cloud-sdk"
    entrypoint: gcloud
    args:
      - "run"
      - "deploy"
      - "myapp"
      - "--image"
      - "gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA"
      - "--region"
      - "us-central1"
      - "--platform"
      - "managed"
      - "--allow-unauthenticated"

images:
  - "gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA"
```

## Environment Configuration

```
/web-deploy Create environment configuration for staging and production
```

Generates `.env.example`, staging and production environment files.

## Usage Examples

### Container Deployment

```
/web-deploy Create Dockerfile and docker-compose for local development
```

### Serverless

```
/web-deploy Configure for Vercel with edge functions
```

### Multi-Environment

```
/web-deploy Create deployment configs for dev, staging, and prod
```

### Infrastructure as Code

```
/web-deploy Generate Terraform for AWS ECS deployment
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** web-development
- **Extension:** chipos-web-development
