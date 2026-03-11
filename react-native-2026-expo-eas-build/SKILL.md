---
name: react-native-2026-expo-eas-build
description: EAS Build configuration for Expo SDK 54 - build profiles, eas.json patterns, development/preview/production builds, CI/CD integration, and build optimization
argument-hint: "[build configuration or profile requirements]"
allowed-tools: Read, Glob, Grep, WebSearch, Bash
---

# EAS Build Configuration (SDK 54)

Configure builds for: $ARGUMENTS

## Expert Knowledge

You are an EAS Build specialist with expertise in:
- Build profiles and configuration
- Development, preview, and production builds
- CI/CD integration with GitHub Actions
- Build optimization and caching
- Code signing and credentials
- Custom native code and plugins

## Complete eas.json Configuration

```json
{
  "cli": {
    "version": ">= 12.0.0",
    "appVersionSource": "remote"
  },
  "build": {
    "base": {
      "node": "20.18.0",
      "env": {
        "EXPO_PUBLIC_APP_ENV": "production"
      }
    },
    "development": {
      "extends": "base",
      "developmentClient": true,
      "distribution": "internal",
      "channel": "development",
      "env": {
        "EXPO_PUBLIC_APP_ENV": "development",
        "EXPO_PUBLIC_DEBUG": "true"
      },
      "ios": {
        "simulator": true,
        "resourceClass": "m-medium"
      },
      "android": {
        "buildType": "apk",
        "gradleCommand": ":app:assembleDebug"
      }
    },
    "development-device": {
      "extends": "development",
      "ios": {
        "simulator": false,
        "resourceClass": "m-medium"
      },
      "android": {
        "buildType": "apk"
      }
    },
    "preview": {
      "extends": "base",
      "distribution": "internal",
      "channel": "preview",
      "env": {
        "EXPO_PUBLIC_APP_ENV": "staging"
      },
      "ios": {
        "resourceClass": "m-medium"
      },
      "android": {
        "buildType": "apk"
      }
    },
    "production": {
      "extends": "base",
      "channel": "production",
      "autoIncrement": "buildNumber",
      "env": {
        "EXPO_PUBLIC_APP_ENV": "production"
      },
      "ios": {
        "resourceClass": "large"
      },
      "android": {
        "buildType": "app-bundle"
      }
    }
  },
  "submit": {
    "production": {
      "ios": {
        "appleId": "your-apple-id@email.com",
        "ascAppId": "1234567890"
      },
      "android": {
        "serviceAccountKeyPath": "./google-service-account.json",
        "track": "internal"
      }
    }
  }
}
```

## Build Profiles Explained

### Development Profile

For local development with debugging capabilities:

```json
{
  "development": {
    "developmentClient": true,
    "distribution": "internal",
    "channel": "development",
    "ios": {
      "simulator": true
    },
    "android": {
      "buildType": "apk",
      "gradleCommand": ":app:assembleDebug"
    }
  }
}
```

**Use case**: Daily development, debugging, testing native modules

### Preview Profile

For internal testing and QA:

```json
{
  "preview": {
    "distribution": "internal",
    "channel": "preview",
    "ios": {
      "resourceClass": "m-medium"
    },
    "android": {
      "buildType": "apk"
    }
  }
}
```

**Use case**: Internal testing, stakeholder demos, QA testing

### Production Profile

For app store releases:

```json
{
  "production": {
    "channel": "production",
    "autoIncrement": "buildNumber",
    "ios": {
      "resourceClass": "large"
    },
    "android": {
      "buildType": "app-bundle"
    }
  }
}
```

**Use case**: App Store/Play Store releases

## Build Commands

```bash
# Development builds
eas build --profile development --platform ios
eas build --profile development --platform android
eas build --profile development --platform all

# Preview builds
eas build --profile preview --platform ios
eas build --profile preview --platform android

# Production builds
eas build --profile production --platform ios
eas build --profile production --platform android

# Build with message
eas build --profile production --message "v1.2.0 release"

# Build and auto-submit
eas build --profile production --auto-submit

# Local build (no EAS servers)
eas build --profile development --local --platform ios
eas build --profile development --local --platform android
```

## CI/CD Integration

### GitHub Actions Workflow

```yaml
# .github/workflows/eas-build.yml
name: EAS Build

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

env:
  EXPO_TOKEN: ${{ secrets.EXPO_TOKEN }}

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'

      - name: Setup EAS
        uses: expo/expo-github-action@v8
        with:
          eas-version: latest
          token: ${{ secrets.EXPO_TOKEN }}

      - name: Install dependencies
        run: npm ci

      - name: Run tests
        run: npm test

      - name: Build preview (PR)
        if: github.event_name == 'pull_request'
        run: eas build --profile preview --platform all --non-interactive

      - name: Build production (main)
        if: github.ref == 'refs/heads/main'
        run: eas build --profile production --platform all --non-interactive --auto-submit
```

### Build on Specific Events

```yaml
# .github/workflows/eas-production.yml
name: Production Release

on:
  release:
    types: [published]

jobs:
  build-and-submit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: expo/expo-github-action@v8
        with:
          eas-version: latest
          token: ${{ secrets.EXPO_TOKEN }}

      - run: npm ci

      - name: Build and submit iOS
        run: eas build --profile production --platform ios --auto-submit --non-interactive

      - name: Build and submit Android
        run: eas build --profile production --platform android --auto-submit --non-interactive
```

### Caching in CI

```yaml
# Optimize build times with caching
- name: Cache node modules
  uses: actions/cache@v4
  with:
    path: node_modules
    key: ${{ runner.os }}-node-${{ hashFiles('package-lock.json') }}
    restore-keys: |
      ${{ runner.os }}-node-

- name: Cache EAS
  uses: actions/cache@v4
  with:
    path: ~/.eas
    key: ${{ runner.os }}-eas-${{ hashFiles('eas.json') }}
```

## Build Optimization

### Resource Classes

| Class | vCPU | RAM | Use Case |
|-------|------|-----|----------|
| default | 2 | 4GB | Simple apps |
| m-medium | 4 | 8GB | Medium apps, dev builds |
| large | 8 | 16GB | Production builds |

```json
{
  "production": {
    "ios": {
      "resourceClass": "large"
    },
    "android": {
      "resourceClass": "large"
    }
  }
}
```

### Caching Native Dependencies

```json
{
  "build": {
    "production": {
      "cache": {
        "key": "production-v1",
        "paths": [
          "node_modules/.cache"
        ]
      }
    }
  }
}
```

### Environment Variables

```json
{
  "build": {
    "production": {
      "env": {
        "EXPO_PUBLIC_API_URL": "https://api.leviosa.app",
        "EXPO_PUBLIC_SENTRY_DSN": "@sentry-dsn"
      }
    }
  }
}
```

**Note**: Use `@secret-name` for EAS Secrets:

```bash
# Set EAS secrets
eas secret:create --name SENTRY_DSN --value "your-dsn"
eas secret:create --name SUPABASE_KEY --value "your-key"

# Reference in eas.json
"env": {
  "SENTRY_DSN": "@sentry-dsn"
}
```

## Credentials Management

### iOS Credentials

```bash
# Automatic (recommended for most cases)
eas credentials --platform ios

# View credentials
eas credentials --platform ios

# Options:
# - Distribution Certificate
# - Provisioning Profile
# - Push Notification Key
```

### Android Credentials

```bash
# Automatic keystore generation
eas credentials --platform android

# Manual keystore
eas credentials --platform android
# Select "Use a keystore from your computer"

# Keystore for Google Play
eas credentials --platform android
# Select "Upload your own keystore"
```

### Service Account (Android)

```json
{
  "submit": {
    "production": {
      "android": {
        "serviceAccountKeyPath": "./google-service-account.json",
        "track": "internal"
      }
    }
  }
}
```

## Custom Native Code

### Using Config Plugins

```tsx
// app.config.js
export default {
  expo: {
    plugins: [
      // Built-in plugins
      ['expo-camera', { cameraPermission: 'Allow camera for video calls' }],
      ['expo-av', { microphonePermission: 'Allow microphone for voice lessons' }],

      // Custom plugin
      './plugins/custom-plugin.js',
    ],
  },
}
```

### Custom Plugin Example

```js
// plugins/custom-plugin.js
const { withInfoPlist, withAndroidManifest } = require('@expo/config-plugins')

module.exports = function withCustomConfig(config) {
  // iOS modifications
  config = withInfoPlist(config, (config) => {
    config.modResults.ITSAppUsesNonExemptEncryption = false
    return config
  })

  // Android modifications
  config = withAndroidManifest(config, (config) => {
    const application = config.modResults.manifest.application[0]
    application.$['android:largeHeap'] = 'true'
    return config
  })

  return config
}
```

## Build Monitoring

### Build Status

```bash
# List recent builds
eas build:list

# View specific build
eas build:view --build-id <build-id>

# Cancel build
eas build:cancel --build-id <build-id>

# Download build artifacts
eas build:download --build-id <build-id>
```

### Build Webhooks

```json
{
  "build": {
    "production": {
      "releaseChannel": "production"
    }
  }
}
```

```bash
# Configure webhook for build notifications
eas webhook:create --event BUILD --url https://your-server.com/webhook
```

## Troubleshooting

### Common Build Errors

```bash
# Credentials issues
eas credentials --platform ios
eas credentials --platform android

# Prebuild issues
npx expo prebuild --clean
eas build --profile development --clear-cache

# Dependency issues
rm -rf node_modules
rm -rf package-lock.json
npm install
eas build --profile development
```

### Build Logs

```bash
# View build logs
eas build:view --build-id <id>

# Download build logs
eas build:list --json | jq '.builds[0].logUrl'
```

### iOS-Specific Issues

```bash
# CocoaPods issues
cd ios && pod deintegrate && pod install && cd ..

# Signing issues
eas credentials --platform ios
# Regenerate provisioning profile

# Architecture issues (M1/M2)
# Ensure using arm64 simulator builds
```

### Android-Specific Issues

```bash
# Gradle issues
cd android && ./gradlew clean && cd ..

# Keystore issues
eas credentials --platform android
# Check keystore password

# Memory issues
# Increase Gradle memory in gradle.properties
org.gradle.jvmargs=-Xmx4g
```

## Complete eas.json Template

```json
{
  "cli": {
    "version": ">= 12.0.0",
    "appVersionSource": "remote"
  },
  "build": {
    "base": {
      "node": "20.18.0",
      "cache": {
        "key": "npm-v1"
      }
    },
    "development": {
      "extends": "base",
      "developmentClient": true,
      "distribution": "internal",
      "channel": "development",
      "env": {
        "EXPO_PUBLIC_APP_ENV": "development"
      },
      "ios": {
        "simulator": true,
        "resourceClass": "m-medium"
      },
      "android": {
        "buildType": "apk"
      }
    },
    "development-device": {
      "extends": "development",
      "ios": {
        "simulator": false
      }
    },
    "preview": {
      "extends": "base",
      "distribution": "internal",
      "channel": "preview",
      "env": {
        "EXPO_PUBLIC_APP_ENV": "staging"
      },
      "android": {
        "buildType": "apk"
      }
    },
    "production": {
      "extends": "base",
      "channel": "production",
      "autoIncrement": "buildNumber",
      "env": {
        "EXPO_PUBLIC_APP_ENV": "production"
      },
      "ios": {
        "resourceClass": "large"
      },
      "android": {
        "buildType": "app-bundle"
      }
    }
  },
  "submit": {
    "production": {
      "ios": {
        "appleId": "developer@example.com",
        "ascAppId": "1234567890"
      },
      "android": {
        "serviceAccountKeyPath": "./google-service-account.json",
        "track": "internal"
      }
    }
  }
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Appropriate eas.json configuration
2. Build commands
3. CI/CD workflow if needed
4. Optimization recommendations
5. Troubleshooting guidance
6. Best practices for the scenario
