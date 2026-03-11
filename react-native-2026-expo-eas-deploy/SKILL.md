---
name: react-native-2026-expo-eas-deploy
description: EAS Update and Submit for Expo SDK 54 - OTA updates, deployment patterns, channel/branch alignment, app store submission, and rollout strategies
argument-hint: "[deployment pattern or submission requirements]"
allowed-tools: Read, Glob, Grep, WebSearch, Bash
---

# EAS Deployment & Updates (SDK 54)

Configure deployment for: $ARGUMENTS

## Expert Knowledge

You are an EAS deployment specialist with expertise in:
- EAS Update (OTA updates)
- EAS Submit (app store submission)
- Channel and branch strategies
- Rollout and rollback patterns
- Version management
- Production deployment workflows

## Deployment Patterns

### Pattern 1: Simple (Single Environment)

Best for small teams or simple apps:

```
main branch → production channel → App Store
```

```bash
# Deploy update to production
eas update --branch production --message "Bug fix v1.0.1"
```

### Pattern 2: Staging + Production

Best for teams with QA process:

```
develop branch → preview channel → Internal testing
main branch    → production channel → App Store
```

```json
// eas.json
{
  "build": {
    "preview": {
      "channel": "preview"
    },
    "production": {
      "channel": "production"
    }
  }
}
```

```bash
# Deploy to staging
eas update --branch preview --message "Feature: voice lessons"

# After QA approval, deploy to production
eas update --branch production --message "Release v1.1.0"
```

### Pattern 3: Version-Based (Recommended for Leviosa)

Best for apps with multiple live versions:

```
v1.0 builds → v1.0 channel → Legacy users
v1.1 builds → v1.1 channel → Current users
v1.2 builds → v1.2 channel → Beta users
```

```json
// eas.json
{
  "build": {
    "production-v1.0": {
      "channel": "v1.0"
    },
    "production-v1.1": {
      "channel": "v1.1"
    },
    "production-v1.2": {
      "channel": "v1.2"
    }
  }
}
```

```bash
# Critical fix for v1.0 users
eas update --branch v1.0 --message "Security patch"

# New feature for v1.1
eas update --branch v1.1 --message "Improved voice AI"
```

## Channel Configuration

### Understanding Channels vs Branches

| Concept | Purpose | Example |
|---------|---------|---------|
| Channel | Target for builds | `production`, `preview` |
| Branch | Source of updates | `main`, `develop`, `v1.0` |
| Runtime Version | Compatibility key | `1.0.0`, `54.0.0` |

### Runtime Version Configuration

```json
// app.json
{
  "expo": {
    "runtimeVersion": {
      "policy": "appVersion"
    }
  }
}
```

**Runtime Version Policies:**

| Policy | When | Best For |
|--------|------|----------|
| `appVersion` | Uses version field | Simple versioning |
| `nativeVersion` | Uses native version | Native code changes |
| `sdkVersion` | Uses Expo SDK | SDK-aligned updates |
| `fingerprint` | Auto-generated hash | Automatic detection |

```json
// Recommended for most apps
{
  "expo": {
    "runtimeVersion": {
      "policy": "fingerprint"
    }
  }
}
```

## EAS Update Commands

### Publishing Updates

```bash
# Update to specific branch
eas update --branch production --message "v1.2.0 release"

# Update with auto-detected message
eas update --branch production --auto

# Update specific platforms
eas update --branch production --platform ios
eas update --branch production --platform android

# Preview update (don't publish)
eas update --branch production --message "Test" --dry-run
```

### Managing Updates

```bash
# List updates
eas update:list

# View specific update
eas update:view --update-id <id>

# Delete update
eas update:delete --update-id <id>

# Rollback to previous update
eas update:rollback --branch production
```

## Update Progress & Reload (SDK 54)

SDK 54 adds APIs for monitoring update progress:

```tsx
import * as Updates from 'expo-updates'

function UpdateBanner() {
  const [progress, setProgress] = useState(0)
  const [updateAvailable, setUpdateAvailable] = useState(false)

  useEffect(() => {
    async function checkForUpdates() {
      try {
        const update = await Updates.checkForUpdateAsync()

        if (update.isAvailable) {
          setUpdateAvailable(true)

          // Fetch with progress tracking (SDK 54)
          await Updates.fetchUpdateAsync({
            onProgress: (event) => {
              setProgress(event.totalBytesWritten / event.totalBytesExpected)
            },
          })
        }
      } catch (error) {
        console.error('Update check failed:', error)
      }
    }

    checkForUpdates()
  }, [])

  const handleReload = async () => {
    await Updates.reloadAsync()
  }

  if (!updateAvailable) return null

  return (
    <View style={styles.banner}>
      <Text>Update available!</Text>
      <ProgressBar progress={progress} />
      {progress === 1 && (
        <Button title="Restart to apply" onPress={handleReload} />
      )}
    </View>
  )
}
```

### Update Hooks

```tsx
import { useUpdates } from 'expo-updates'

function App() {
  const {
    isUpdateAvailable,
    isUpdatePending,
    isChecking,
    isDownloading,
    downloadedUpdate,
    checkError,
    downloadError,
  } = useUpdates()

  useEffect(() => {
    if (isUpdatePending) {
      // Prompt user to restart
      Alert.alert(
        'Update Ready',
        'A new version is ready. Restart now?',
        [
          { text: 'Later', style: 'cancel' },
          { text: 'Restart', onPress: () => Updates.reloadAsync() },
        ]
      )
    }
  }, [isUpdatePending])

  return <AppContent />
}
```

## EAS Submit

### App Store Connect (iOS)

```bash
# Submit latest iOS build
eas submit --platform ios

# Submit specific build
eas submit --platform ios --id <build-id>

# Auto-submit after build
eas build --platform ios --auto-submit
```

```json
// eas.json
{
  "submit": {
    "production": {
      "ios": {
        "appleId": "developer@leviosa.app",
        "ascAppId": "1234567890",
        "appleTeamId": "ABC123XYZ"
      }
    }
  }
}
```

### Google Play Store (Android)

```bash
# Submit latest Android build
eas submit --platform android

# Submit to specific track
eas submit --platform android --track internal
eas submit --platform android --track alpha
eas submit --platform android --track beta
eas submit --platform android --track production
```

```json
// eas.json
{
  "submit": {
    "production": {
      "android": {
        "serviceAccountKeyPath": "./google-service-account.json",
        "track": "internal",
        "releaseStatus": "draft"
      }
    }
  }
}
```

### Service Account Setup

```bash
# 1. Create service account in Google Cloud Console
# 2. Grant "Service Account User" role
# 3. Download JSON key file
# 4. Link to Play Console:
#    Play Console → Settings → API access → Link to service account

# 5. Reference in eas.json
{
  "submit": {
    "production": {
      "android": {
        "serviceAccountKeyPath": "./google-service-account.json"
      }
    }
  }
}
```

## Rollback Procedures

### OTA Rollback

```bash
# Rollback to previous update
eas update:rollback --branch production

# Rollback to specific update
eas update:republish --update-id <previous-update-id> --branch production
```

### Preventing Bad Updates

```tsx
// Implement update validation
import * as Updates from 'expo-updates'

async function safeUpdate() {
  try {
    const update = await Updates.checkForUpdateAsync()

    if (update.isAvailable) {
      await Updates.fetchUpdateAsync()

      // Validate update before applying
      const manifest = await Updates.getUpdateMetadataAsync(
        Updates.UpdateMetadataStatus.PENDING
      )

      if (isValidUpdate(manifest)) {
        await Updates.reloadAsync()
      } else {
        console.warn('Invalid update detected, not applying')
        // Report to analytics
      }
    }
  } catch (error) {
    // Don't crash, just skip update
    console.error('Update failed:', error)
  }
}

function isValidUpdate(manifest) {
  // Check minimum app version
  // Validate required fields
  // Check feature flags
  return true
}
```

## Staged Rollouts

### Percentage-Based Rollout

```tsx
// Implement in-app rollout logic
function shouldReceiveUpdate(userId: string, rolloutPercentage: number) {
  // Deterministic hash based on user ID
  const hash = hashCode(userId)
  const userBucket = Math.abs(hash % 100)
  return userBucket < rolloutPercentage
}

async function checkUpdateWithRollout() {
  const rolloutPercentage = await getRemoteConfig('update_rollout_percentage')
  const userId = await getUserId()

  if (shouldReceiveUpdate(userId, rolloutPercentage)) {
    const update = await Updates.checkForUpdateAsync()
    if (update.isAvailable) {
      await Updates.fetchUpdateAsync()
      await Updates.reloadAsync()
    }
  }
}
```

### Feature Flags with Updates

```tsx
// Combine updates with feature flags
import * as Updates from 'expo-updates'

function App() {
  const [features, setFeatures] = useState({})

  useEffect(() => {
    // Get feature flags from update manifest
    const manifest = Updates.manifest
    if (manifest?.extra?.features) {
      setFeatures(manifest.extra.features)
    }
  }, [])

  return (
    <FeatureFlagProvider value={features}>
      <AppContent />
    </FeatureFlagProvider>
  )
}
```

## Production Deployment Workflow

### Complete Release Checklist

```markdown
## Release Checklist

### Pre-Release
- [ ] All tests passing
- [ ] Code review completed
- [ ] QA sign-off on preview build
- [ ] Version bumped in app.json
- [ ] Changelog updated

### Build
- [ ] eas build --profile production --platform all
- [ ] Verify build artifacts
- [ ] Test production build on devices

### Submit
- [ ] eas submit --platform ios
- [ ] eas submit --platform android
- [ ] Update store listing if needed
- [ ] Submit for review

### Post-Release
- [ ] Monitor crash reports
- [ ] Monitor analytics
- [ ] Prepare rollback if needed
- [ ] Tag release in git
```

### Automated Release Script

```bash
#!/bin/bash
# scripts/release.sh

VERSION=$1
MESSAGE=$2

if [ -z "$VERSION" ]; then
  echo "Usage: ./release.sh <version> [message]"
  exit 1
fi

echo "🚀 Starting release $VERSION"

# Update version
npm version $VERSION --no-git-tag-version

# Build
echo "📦 Building..."
eas build --profile production --platform all --non-interactive

# Create git tag
git add .
git commit -m "Release $VERSION"
git tag "v$VERSION"
git push origin main --tags

# Submit to stores
echo "📱 Submitting to stores..."
eas submit --platform all --latest

echo "✅ Release $VERSION complete!"
```

## Commands Reference

```bash
# Update Commands
eas update --branch <branch> --message "<message>"
eas update:list
eas update:view --update-id <id>
eas update:delete --update-id <id>
eas update:rollback --branch <branch>
eas update:republish --update-id <id> --branch <branch>

# Submit Commands
eas submit --platform ios
eas submit --platform android
eas submit --platform all
eas submit --id <build-id>
eas submit --latest

# Channel Commands
eas channel:list
eas channel:create <name>
eas channel:edit <name>
eas channel:rollout <name> --percent <0-100>

# Branch Commands
eas branch:list
eas branch:view <name>
eas branch:delete <name>
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended deployment pattern
2. Channel/branch configuration
3. eas.json configuration
4. Update handling code
5. Rollback strategy
6. Release checklist
