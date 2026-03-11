# /web-scaffold - Project Scaffolding

Create project structures for popular web frameworks with best practices.

## Framework Detection

The extension auto-detects your project type:

| Detection                | Framework | Type      |
| ------------------------ | --------- | --------- |
| `next.config.*`          | Next.js   | Fullstack |
| `nuxt.config.*`          | Nuxt      | Fullstack |
| `angular.json`           | Angular   | Frontend  |
| `svelte.config.js`       | SvelteKit | Fullstack |
| `astro.config.mjs`       | Astro     | Frontend  |
| `package.json` → react   | React     | Frontend  |
| `package.json` → vue     | Vue       | Frontend  |
| `package.json` → express | Express   | Backend   |
| `main.py` → FastAPI      | FastAPI   | Backend   |
| `manage.py`              | Django    | Backend   |

## Scaffolding Templates

### React + TypeScript

```
/web-scaffold Create a React TypeScript project with Vite
```

Generates:

```
my-app/
├── src/
│   ├── components/
│   │   └── App.tsx
│   ├── hooks/
│   ├── utils/
│   ├── types/
│   ├── main.tsx
│   └── App.css
├── public/
├── package.json
├── tsconfig.json
├── vite.config.ts
└── README.md
```

### Next.js App Router

```
/web-scaffold Create a Next.js 14 app with App Router and TypeScript
```

Generates:

```
my-app/
├── app/
│   ├── layout.tsx
│   ├── page.tsx
│   ├── loading.tsx
│   ├── error.tsx
│   └── globals.css
├── components/
├── lib/
├── public/
├── next.config.ts
├── tailwind.config.ts
└── package.json
```

### FastAPI Backend

```
/web-scaffold Create a FastAPI project with SQLAlchemy and Alembic
```

Generates:

```
my-api/
├── app/
│   ├── api/
│   │   └── v1/
│   │       └── endpoints/
│   ├── core/
│   │   ├── config.py
│   │   └── security.py
│   ├── models/
│   ├── schemas/
│   ├── crud/
│   └── main.py
├── alembic/
├── tests/
├── requirements.txt
├── pyproject.toml
└── Dockerfile
```

### Express + TypeScript

```
/web-scaffold Create an Express API with TypeScript and Prisma
```

Generates:

```
my-api/
├── src/
│   ├── routes/
│   ├── controllers/
│   ├── middleware/
│   ├── services/
│   ├── types/
│   └── index.ts
├── prisma/
│   └── schema.prisma
├── tests/
├── package.json
├── tsconfig.json
└── Dockerfile
```

## Scaffold Options

### Include Testing

```
/web-scaffold Create React project with Jest and React Testing Library
```

### Include CI/CD

```
/web-scaffold Create Next.js project with GitHub Actions CI
```

### Include Docker

```
/web-scaffold Create FastAPI project with Docker and docker-compose
```

### Monorepo Setup

```
/web-scaffold Create Turborepo monorepo with Next.js frontend and Express backend
```

## Configuration Files Generated

| File                       | Purpose               |
| -------------------------- | --------------------- |
| `.eslintrc.js`             | Linting rules         |
| `.prettierrc`              | Code formatting       |
| `tsconfig.json`            | TypeScript config     |
| `.env.example`             | Environment variables |
| `.gitignore`               | Git ignore patterns   |
| `Dockerfile`               | Container config      |
| `.github/workflows/ci.yml` | CI pipeline           |

## Usage Examples

### New Project

```
/web-scaffold Create a new Vue 3 + Vite project with TypeScript
```

### Add to Existing

```
/web-scaffold Add testing infrastructure to this project
```

### Convert Project

```
/web-scaffold Convert this JavaScript project to TypeScript
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** web-development
- **Extension:** chipos-web-development
