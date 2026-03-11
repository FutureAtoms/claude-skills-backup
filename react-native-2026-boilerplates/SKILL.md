---
name: react-native-2026-boilerplates
description: Get production-ready React Native boilerplate templates with Expo, NativeWind, React Query, TypeScript, and testing setup
argument-hint: "[specific requirements or stack preferences]"
allowed-tools: Read, Glob, Grep, WebSearch, Bash
---

# React Native Boilerplates & Templates (2026)

Find boilerplate for: $ARGUMENTS

## Expert Knowledge

You are a React Native project setup specialist with expertise in:
- Expo SDK 55+ configuration
- Turborepo monorepo setup
- NativeWind + TailwindCSS
- TanStack Query + Zustand
- TypeScript strict mode
- ESLint + Prettier
- Detox/Maestro E2E testing
- EAS Build and Submit

## Top Boilerplates (2026)

### 1. ixartz/React-Native-Boilerplate

**Best for**: Comprehensive NativeWind setup with testing

```bash
npx degit ixartz/React-Native-Boilerplate my-app
cd my-app
npm install
```

**Includes**:
- Expo SDK 55
- NativeWind v4
- TypeScript 5.x
- ESLint + Prettier
- Husky + lint-staged
- Jest + React Testing Library
- Detox E2E
- GitHub Actions CI

**Structure**:
```
my-app/
├── src/
│   ├── app/            # Expo Router
│   ├── components/     # UI components
│   ├── lib/            # Utilities
│   └── styles/         # Global styles
├── tests/
│   ├── __tests__/      # Unit tests
│   └── e2e/            # Detox tests
├── tailwind.config.js
├── app.json
└── package.json
```

**GitHub**: https://github.com/ixartz/React-Native-Boilerplate

---

### 2. TheCodingMachine Boilerplate

**Best for**: Enterprise-ready architecture

```bash
npx @react-native-community/cli@latest init MyApp \
  --template @thecodingmachine/react-native-boilerplate
```

**Includes**:
- React Native (bare workflow)
- TypeScript
- Redux Toolkit
- React Navigation
- i18n support
- Environment configs
- Flipper debugging

**Structure**:
```
src/
├── components/
├── containers/
├── navigators/
├── services/
├── stores/
├── theme/
└── translations/
```

**GitHub**: https://github.com/thecodingmachine/react-native-boilerplate

---

### 3. Obytes React Native Template

**Best for**: Modern Expo + React Query + Zustand

```bash
npx create-expo-app -t obytes my-app
```

**Includes**:
- Expo SDK 55
- Expo Router v3
- NativeWind v4
- React Query v5
- Zustand
- React Hook Form + Zod
- i18next
- EAS configured
- GitHub Actions

**Structure**:
```
src/
├── app/               # Expo Router pages
├── api/               # API layer + React Query
├── components/        # UI components
├── core/              # Config, storage, utils
├── ui/                # Design system
└── translations/      # i18n
```

**GitHub**: https://github.com/obytes/react-native-template-obytes

---

### 4. Infinite Red Ignite

**Best for**: MobX-State-Tree, Reactotron debugging

```bash
npx ignite-cli new PizzaApp
```

**Includes**:
- Expo or bare workflow (choose)
- MobX-State-Tree
- React Navigation
- Reactotron
- Generators (component, screen, model)
- Storybook (optional)

**GitHub**: https://github.com/infinitered/ignite

---

## Custom Boilerplate Setup

### Minimal Expo + NativeWind + React Query

```bash
# Create Expo app
npx create-expo-app@latest my-app --template tabs
cd my-app

# Add NativeWind
npx expo install nativewind tailwindcss
npx tailwindcss init

# Add state management
npx expo install @tanstack/react-query zustand

# Add form handling
npx expo install react-hook-form zod @hookform/resolvers

# Add navigation
npx expo install expo-router

# Add animations
npx expo install react-native-reanimated moti

# Add storage
npx expo install react-native-mmkv

# Add icons
npx expo install @expo/vector-icons

# Add dev tools
npm install -D @tanstack/react-query-devtools
```

### tailwind.config.js

```js
/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./src/**/*.{js,jsx,ts,tsx}'],
  presets: [require('nativewind/preset')],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#EEF2FF',
          100: '#E0E7FF',
          500: '#6366F1',
          600: '#4F46E5',
          700: '#4338CA',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui'],
      },
    },
  },
  plugins: [],
}
```

### babel.config.js

```js
module.exports = function (api) {
  api.cache(true)
  return {
    presets: [
      ['babel-preset-expo', { jsxImportSource: 'nativewind' }],
      'nativewind/babel',
    ],
    plugins: ['react-native-reanimated/plugin'],
  }
}
```

### tsconfig.json

```json
{
  "extends": "expo/tsconfig.base",
  "compilerOptions": {
    "strict": true,
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["**/*.ts", "**/*.tsx", ".expo/types/**/*.ts", "expo-env.d.ts"]
}
```

### Project Structure

```
my-app/
├── src/
│   ├── app/                    # Expo Router
│   │   ├── _layout.tsx
│   │   ├── index.tsx
│   │   ├── (auth)/
│   │   │   ├── _layout.tsx
│   │   │   ├── login.tsx
│   │   │   └── register.tsx
│   │   └── (tabs)/
│   │       ├── _layout.tsx
│   │       ├── index.tsx
│   │       └── profile.tsx
│   │
│   ├── components/             # Shared components
│   │   ├── ui/                 # Design system
│   │   │   ├── Button.tsx
│   │   │   ├── Card.tsx
│   │   │   └── Input.tsx
│   │   └── features/           # Feature components
│   │
│   ├── hooks/                  # React Query + custom hooks
│   │   ├── useAuth.ts
│   │   └── useLessons.ts
│   │
│   ├── stores/                 # Zustand stores
│   │   ├── useAuthStore.ts
│   │   └── usePreferencesStore.ts
│   │
│   ├── lib/                    # Utilities
│   │   ├── supabase.ts
│   │   ├── storage.ts
│   │   └── api.ts
│   │
│   ├── types/                  # TypeScript types
│   │   └── index.ts
│   │
│   └── providers/              # Context providers
│       ├── QueryProvider.tsx
│       └── AuthProvider.tsx
│
├── assets/                     # Static assets
├── tests/                      # Test files
├── tailwind.config.js
├── babel.config.js
├── tsconfig.json
├── app.json
└── package.json
```

## Monorepo Setup (Turborepo)

```bash
# Create monorepo
npx create-turbo@latest my-monorepo
cd my-monorepo

# Add Expo app
npx create-expo-app apps/mobile --template blank-typescript

# Add shared packages
mkdir -p packages/core packages/ui packages/api
```

### turbo.json

```json
{
  "$schema": "https://turbo.build/schema.json",
  "globalDependencies": ["**/.env.*local"],
  "pipeline": {
    "build": {
      "dependsOn": ["^build"],
      "outputs": ["dist/**", ".next/**", "!.next/cache/**"]
    },
    "lint": {},
    "test": {
      "dependsOn": ["^build"]
    },
    "dev": {
      "cache": false,
      "persistent": true
    },
    "ios": {
      "cache": false,
      "persistent": true
    },
    "android": {
      "cache": false,
      "persistent": true
    }
  }
}
```

### Monorepo Structure

```
my-monorepo/
├── apps/
│   ├── mobile/              # Expo app
│   │   ├── src/app/
│   │   └── package.json
│   └── web/                 # Next.js (optional)
│
├── packages/
│   ├── core/                # Business logic
│   │   ├── src/
│   │   │   ├── models/
│   │   │   └── utils/
│   │   └── package.json
│   │
│   ├── api/                 # API client + React Query
│   │   ├── src/
│   │   │   ├── client.ts
│   │   │   └── hooks/
│   │   └── package.json
│   │
│   ├── ui/                  # Design system
│   │   ├── src/
│   │   │   ├── components/
│   │   │   └── theme/
│   │   └── package.json
│   │
│   └── typescript-config/   # Shared TS config
│
├── turbo.json
├── package.json
└── pnpm-workspace.yaml
```

## EAS Configuration

### eas.json

```json
{
  "cli": {
    "version": ">= 7.0.0"
  },
  "build": {
    "development": {
      "developmentClient": true,
      "distribution": "internal",
      "ios": {
        "simulator": true
      }
    },
    "preview": {
      "distribution": "internal"
    },
    "production": {
      "autoIncrement": true
    }
  },
  "submit": {
    "production": {}
  }
}
```

## GitHub Actions CI

```yaml
# .github/workflows/ci.yml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: 'npm'
      - run: npm ci
      - run: npm run lint
      - run: npm run typecheck

  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: 'npm'
      - run: npm ci
      - run: npm test -- --coverage

  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: 'npm'
      - uses: expo/expo-github-action@v8
        with:
          eas-version: latest
          token: ${{ secrets.EXPO_TOKEN }}
      - run: npm ci
      - run: eas build --platform all --non-interactive --no-wait
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended boilerplate with justification
2. Installation steps
3. Configuration files
4. Project structure
5. Key dependencies
6. CI/CD setup
7. Development workflow guide
