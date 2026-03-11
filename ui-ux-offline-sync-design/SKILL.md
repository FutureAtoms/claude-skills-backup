---
name: ui-ux-offline-sync-design
description: Design offline-first and sync experiences including network indicators, content downloads, optimistic updates, and conflict resolution
argument-hint: "<app or feature needing offline support>"
allowed-tools: Read, Glob, Grep
---

# Offline & Sync UX Design

Design offline-first and sync experiences for: $ARGUMENTS

## Expert Knowledge

You are an offline-first UX specialist with expertise in:
- Offline-first architecture patterns
- Data synchronization UX
- Conflict resolution interfaces
- Optimistic UI updates
- Network state communication
- Background sync scheduling
- Local-first data strategies
- React Native offline implementations

## Offline & Sync Principles

### 1. Offline-First Philosophy

**Offline-First Approach**:
```
┌─────────────────────────────────────────────────────┐
│              OFFLINE-FIRST DESIGN                   │
├─────────────────────────────────────────────────────┤
│                                                     │
│  PRINCIPLE 1: Local First                           │
│  ├── Write to local database first                 │
│  ├── UI updates immediately                        │
│  └── Sync to server in background                  │
│                                                     │
│  PRINCIPLE 2: Graceful Degradation                 │
│  ├── Core features work offline                    │
│  ├── Clear indication of limited features          │
│  └── Queue actions for when online                 │
│                                                     │
│  PRINCIPLE 3: Seamless Sync                         │
│  ├── Automatic background sync                     │
│  ├── Conflict resolution                           │
│  └── No data loss guarantee                        │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Feature Availability Matrix**:
```typescript
interface FeatureAvailability {
  feature: string;
  online: 'full' | 'limited' | 'none';
  offline: 'full' | 'limited' | 'none';
  requiresSync: boolean;
}

const featureMatrix: FeatureAvailability[] = [
  { feature: 'View lessons', online: 'full', offline: 'full', requiresSync: false },
  { feature: 'Practice flashcards', online: 'full', offline: 'full', requiresSync: true },
  { feature: 'AI conversations', online: 'full', offline: 'none', requiresSync: false },
  { feature: 'Progress tracking', online: 'full', offline: 'limited', requiresSync: true },
  { feature: 'Download content', online: 'full', offline: 'none', requiresSync: false },
  { feature: 'Leaderboards', online: 'full', offline: 'none', requiresSync: false },
];
```

### 2. Network State Indicators

**Connection Status UI**:
```
Online (No indicator - default state):
┌─────────────────────────────────────┐
│  [Normal app content]               │
│  No special indicators needed       │
└─────────────────────────────────────┘

Offline Banner:
┌─────────────────────────────────────┐
│ 📴 You're offline                   │
└─────────────────────────────────────┘
│                                     │
│  [App content continues below]      │
│                                     │

Syncing Banner:
┌─────────────────────────────────────┐
│ ↻ Syncing your progress...          │
└─────────────────────────────────────┘

Sync Complete (Temporary):
┌─────────────────────────────────────┐
│ ✓ All changes synced                │
└─────────────────────────────────────┘
(Auto-dismiss after 3 seconds)
```

**Connection State Machine**:
```typescript
type NetworkState =
  | 'online'              // Connected, all features available
  | 'offline'             // No connection
  | 'limited'             // Slow/unstable connection
  | 'syncing'             // Actively syncing
  | 'sync_failed'         // Sync encountered errors
  | 'sync_complete';      // Just finished syncing

interface NetworkIndicatorConfig {
  state: NetworkState;
  showBanner: boolean;
  bannerPosition: 'top' | 'bottom';
  autoDismiss: boolean;
  autoDismissDelay: number;
  allowDismiss: boolean;
}
```

### 3. Offline Content Management

**Downloadable Content**:
```
Downloads Screen:
┌─────────────────────────────────────┐
│  Downloads                   [Edit] │
├─────────────────────────────────────┤
│                                     │
│  Storage Used: 245 MB / 2 GB        │
│  ████████░░░░░░░░░░░░░░░░░         │
│                                     │
│  DOWNLOADED                         │
│  ┌─────────────────────────────────┐│
│  │ 📚 Spanish Basics        45 MB ││
│  │    ✓ Downloaded                 ││
│  ├─────────────────────────────────┤│
│  │ 📚 Travel Spanish        62 MB ││
│  │    ✓ Downloaded                 ││
│  └─────────────────────────────────┘│
│                                     │
│  AVAILABLE TO DOWNLOAD              │
│  ┌─────────────────────────────────┐│
│  │ 📚 Business Spanish      78 MB ││
│  │    [↓ Download]                 ││
│  ├─────────────────────────────────┤│
│  │ 📚 Advanced Grammar      52 MB ││
│  │    [↓ Download]                 ││
│  └─────────────────────────────────┘│
│                                     │
└─────────────────────────────────────┘
```

**Download Progress**:
```
Downloading:
┌─────────────────────────────────────┐
│ 📚 Spanish Basics                   │
│    Downloading...                   │
│    ████████████░░░░░░░░  67%       │
│    23 MB / 45 MB  •  [Cancel]       │
└─────────────────────────────────────┘

Download Complete:
┌─────────────────────────────────────┐
│ 📚 Spanish Basics           [🗑️]   │
│    ✓ Available offline              │
│    45 MB  •  Downloaded yesterday   │
└─────────────────────────────────────┘

Download Failed:
┌─────────────────────────────────────┐
│ 📚 Spanish Basics                   │
│    ⚠️ Download failed               │
│    [Retry]                          │
└─────────────────────────────────────┘
```

### 4. Optimistic UI Updates

**Optimistic Update Pattern**:
```typescript
const optimisticUpdate = async (action: UserAction) => {
  // 1. Generate temporary ID
  const tempId = generateTempId();

  // 2. Update UI immediately
  dispatch({
    type: 'OPTIMISTIC_UPDATE',
    payload: { ...action, id: tempId, status: 'pending' },
  });

  // 3. Queue for sync
  await syncQueue.add(action);

  // 4. Attempt sync
  try {
    const result = await api.sync(action);
    dispatch({
      type: 'CONFIRM_UPDATE',
      payload: { tempId, realId: result.id, status: 'synced' },
    });
  } catch (error) {
    // Keep local change, mark as failed
    dispatch({
      type: 'SYNC_FAILED',
      payload: { tempId, error, status: 'failed' },
    });
  }
};
```

**Pending State Indicators**:
```
Synced Item:
┌─────────────────────────────────────┐
│ ✓ Lesson completed                  │
│   Spanish Basics - Lesson 3         │
└─────────────────────────────────────┘

Pending Sync:
┌─────────────────────────────────────┐
│ ○ Lesson completed                  │
│   Spanish Basics - Lesson 3         │
│   Waiting to sync...                │
└─────────────────────────────────────┘

Sync Failed:
┌─────────────────────────────────────┐
│ ⚠️ Lesson completed                  │
│   Spanish Basics - Lesson 3         │
│   Couldn't sync  •  [Retry]         │
└─────────────────────────────────────┘
```

### 5. Sync Queue Management

**Queue Visualization**:
```
Pending Changes (Settings):
┌─────────────────────────────────────┐
│  Pending Changes                    │
├─────────────────────────────────────┤
│                                     │
│  3 items waiting to sync            │
│                                     │
│  ┌─────────────────────────────────┐│
│  │ ○ Lesson 3 completed    2m ago ││
│  │ ○ Flashcard reviewed    5m ago ││
│  │ ○ Streak updated       10m ago ││
│  └─────────────────────────────────┘│
│                                     │
│  These will sync when you're back   │
│  online.                            │
│                                     │
│  [Sync Now]  (requires connection)  │
│                                     │
└─────────────────────────────────────┘
```

**Queue Configuration**:
```typescript
interface SyncQueueConfig {
  maxQueueSize: number;        // Maximum pending items
  retryAttempts: number;       // Retries per item
  retryBackoff: number[];      // Backoff delays (ms)
  batchSize: number;           // Items per sync batch
  priorityLevels: string[];    // Sync priority order

  // Automatic sync triggers
  triggers: {
    onNetworkReconnect: boolean;
    onAppForeground: boolean;
    periodicInterval: number;   // Minutes
  };
}

const syncConfig: SyncQueueConfig = {
  maxQueueSize: 1000,
  retryAttempts: 3,
  retryBackoff: [1000, 5000, 15000],
  batchSize: 50,
  priorityLevels: ['critical', 'high', 'normal', 'low'],
  triggers: {
    onNetworkReconnect: true,
    onAppForeground: true,
    periodicInterval: 15,
  },
};
```

### 6. Conflict Resolution

**Conflict Types**:
```
┌─────────────────────────────────────────────────────┐
│                CONFLICT TYPES                       │
├─────────────────────────────────────────────────────┤
│                                                     │
│  AUTOMATIC RESOLUTION (No user action)             │
│  ├── Last-write-wins (timestamps)                  │
│  ├── Server-wins (authoritative)                   │
│  └── Merge (combine changes)                       │
│                                                     │
│  MANUAL RESOLUTION (User chooses)                  │
│  ├── Edit conflicts (same field changed)           │
│  ├── Delete conflicts (deleted vs modified)        │
│  └── Structural conflicts (incompatible changes)   │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Conflict Resolution UI**:
```
Conflict Dialog:
┌─────────────────────────────────────┐
│                                     │
│    Sync Conflict                    │
│                                     │
│    Your progress was updated on     │
│    another device.                  │
│                                     │
│    Your version:                    │
│    ┌─────────────────────────────┐  │
│    │ Streak: 15 days             │  │
│    │ XP: 2,450                   │  │
│    └─────────────────────────────┘  │
│                                     │
│    Other device:                    │
│    ┌─────────────────────────────┐  │
│    │ Streak: 14 days             │  │
│    │ XP: 2,500                   │  │
│    └─────────────────────────────┘  │
│                                     │
│    [Keep Mine]  [Use Other]  [Merge]│
│                                     │
└─────────────────────────────────────┘

Merge Result:
Streak: 15 days (higher value)
XP: 2,500 (higher value)
```

### 7. Background Sync

**Background Sync Status**:
```
Notification (if long-running):
┌─────────────────────────────────────┐
│ ↻ Leviosa syncing                   │
│   Uploading your progress...        │
│   ████████████░░░░░  78%           │
└─────────────────────────────────────┘

App Badge:
├── Show badge when pending syncs exist
├── Clear badge when sync complete
└── Don't badge for normal operation
```

**Background Sync Implementation**:
```typescript
// iOS: BGTaskScheduler
const scheduleBackgroundSync = async () => {
  // Register task
  BGTaskScheduler.register('com.leviosa.sync', async () => {
    await performSync();
  });

  // Schedule
  BGTaskScheduler.submit({
    identifier: 'com.leviosa.sync',
    earliestBeginDate: Date.now() + 15 * 60 * 1000,
  });
};

// Android: WorkManager
const scheduleWorkManagerSync = () => {
  WorkManager.enqueue(
    PeriodicWorkRequest.Builder(SyncWorker.class, 15, TimeUnit.MINUTES)
      .setConstraints(
        Constraints.Builder()
          .setRequiredNetworkType(NetworkType.CONNECTED)
          .build()
      )
      .build()
  );
};
```

### 8. Offline Feature States

**Feature Unavailable Offline**:
```
AI Chat (Requires Connection):
┌─────────────────────────────────────┐
│                                     │
│           📶                        │
│                                     │
│    AI Chat Unavailable              │
│                                     │
│    You need an internet connection  │
│    to chat with your AI tutor.      │
│                                     │
│    While offline, you can:          │
│    • Practice flashcards            │
│    • Review downloaded lessons      │
│    • Complete saved exercises       │
│                                     │
│    ┌─────────────────────────────┐  │
│    │    Practice Flashcards      │  │
│    └─────────────────────────────┘  │
│                                     │
└─────────────────────────────────────┘
```

**Partial Functionality**:
```
Leaderboard (Limited Offline):
┌─────────────────────────────────────┐
│  Leaderboard            📴 Offline │
├─────────────────────────────────────┤
│                                     │
│  Showing last known rankings        │
│  Updated 2 hours ago                │
│                                     │
│  🥇 Maria G.        4,520 XP       │
│  🥈 John D.         3,890 XP       │
│  🥉 You             3,650 XP       │
│                                     │
│  Connect to see live rankings       │
│                                     │
└─────────────────────────────────────┘
```

### 9. Platform-Specific Patterns

**iOS Offline**:
```
iOS Guidelines:
├── Core Data with CloudKit sync
├── NSURLSession background transfers
├── BGTaskScheduler for background sync
├── Reachability/NWPathMonitor
├── NSUbiquitousKeyValueStore for settings
└── On-demand resources for content

Implementation:
├── Use NetworkReachability for status
├── NSPersistentCloudKitContainer for sync
├── Handle .accountChanged notification
└── Show iCloud sync status in settings
```

**Android Offline**:
```
Android Guidelines:
├── Room database with sync
├── WorkManager for background sync
├── ConnectivityManager for status
├── DownloadManager for content
├── Firebase offline persistence
└── DataStore for preferences

Implementation:
├── ConnectivityManager.NetworkCallback
├── Room + Retrofit + Repository pattern
├── WorkManager with constraints
└── Sync status in notification
```

### 10. Data Freshness

**Stale Data Indicators**:
```
Fresh Data (No indicator):
┌─────────────────────────────────────┐
│  Your Stats                         │
│  Streak: 15 days                    │
│  XP: 2,450                          │
└─────────────────────────────────────┘

Stale Data:
┌─────────────────────────────────────┐
│  Your Stats        ⚡ Updated 2h ago │
│  Streak: 15 days                    │
│  XP: 2,450                          │
│                                     │
│  [↻ Refresh]                        │
└─────────────────────────────────────┘

Very Stale:
┌─────────────────────────────────────┐
│  Your Stats        ⚠️ May be outdated│
│  Streak: 15 days                    │
│  XP: 2,450                          │
│  Last synced: 3 days ago            │
│                                     │
│  [↻ Sync Now]                       │
└─────────────────────────────────────┘
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Offline Strategy**: Feature availability matrix
2. **Network Indicators**: Connection state UI
3. **Download Management**: Content downloads, storage
4. **Optimistic Updates**: Pending state indicators
5. **Sync Queue**: Queue visualization, configuration
6. **Conflict Resolution**: Automatic vs manual handling
7. **Background Sync**: Scheduling, status
8. **Feature States**: Unavailable/limited offline UI
9. **Platform Specifics**: iOS and Android patterns
10. **Data Freshness**: Stale data indicators
