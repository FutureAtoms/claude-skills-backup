---
name: personaplex-session-management
description: Design conversation session lifecycle management with state persistence and recovery
argument-hint: "<session-requirements> (e.g., \"multi-device session sync\", \"session recovery after disconnect\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Session Management

Design session management for PersonaPlex: $ARGUMENTS

## Expert Knowledge

You are a session management specialist with expertise in:
- Conversation session lifecycle management
- State persistence and recovery
- Concurrent session handling
- Resource allocation and cleanup
- Session analytics and metrics
- Multi-device session handling

## Session Management Principles

### 1. Session Lifecycle

```
┌─────────────────────────────────────────────────────────────┐
│                   SESSION LIFECYCLE                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────┐     ┌──────────┐     ┌──────────┐            │
│  │ PENDING  │────►│  ACTIVE  │────►│  ENDED   │            │
│  └──────────┘     └────┬─────┘     └──────────┘            │
│       │                │                 ▲                   │
│       │                │                 │                   │
│       │          ┌─────▼─────┐          │                   │
│       │          │  PAUSED   │──────────┘                   │
│       │          └───────────┘                              │
│       │                                                      │
│       └──────────────────────────────────────────────────┐  │
│                                                          │  │
│  ┌──────────┐     ┌──────────┐     ┌──────────┐         │  │
│  │ TIMEOUT  │     │  ERROR   │     │ EXPIRED  │◄────────┘  │
│  └──────────┘     └──────────┘     └──────────┘            │
│                                                              │
│  STATE TRANSITIONS:                                         │
│  - PENDING → ACTIVE: WebSocket connected, auth success     │
│  - ACTIVE → PAUSED: User pauses, network interrupt         │
│  - PAUSED → ACTIVE: User resumes, reconnect success        │
│  - ACTIVE/PAUSED → ENDED: User ends, duration limit        │
│  - ANY → ERROR: Unrecoverable error                        │
│  - PENDING → EXPIRED: Session not started within TTL       │
│  - ACTIVE → TIMEOUT: Idle timeout exceeded                 │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Session Schema

```typescript
interface ConversationSession {
  // Identity
  id: string;                    // UUID
  userId: string;                // User who owns session
  personaId: string;             // Active persona

  // State
  status: SessionStatus;
  startedAt: Date | null;
  endedAt: Date | null;
  pausedAt: Date | null;

  // Configuration
  config: {
    topic?: string;              // Conversation topic
    difficulty: 'beginner' | 'intermediate' | 'advanced';
    maxDuration: number;         // Max session length (seconds)
    autoTranscribe: boolean;     // Enable transcription
  };

  // Metrics
  metrics: {
    turnsCount: number;          // Total conversation turns
    userSpeakTime: number;       // User speaking duration (ms)
    aiSpeakTime: number;         // AI speaking duration (ms)
    interruptCount: number;      // Times user interrupted AI
    correctionCount: number;     // Language corrections made
  };

  // Connection
  connection: {
    websocketId: string | null;  // Active WebSocket connection
    lastActivity: Date;          // Last message timestamp
    clientInfo: {
      platform: string;          // 'ios', 'android', 'web'
      appVersion: string;
      deviceId: string;
    };
  };

  // Context
  context: {
    recentTranscript: TranscriptEntry[];  // Last N turns
    topicHistory: string[];               // Topics discussed
    corrections: Correction[];            // Language corrections
  };

  // Timestamps
  createdAt: Date;
  updatedAt: Date;
  expiresAt: Date;               // Session reservation expiry
}

type SessionStatus =
  | 'pending'    // Created but not started
  | 'active'     // In progress
  | 'paused'     // Temporarily paused
  | 'ended'      // Completed normally
  | 'timeout'    // Ended due to inactivity
  | 'error'      // Ended due to error
  | 'expired';   // Never started, reservation expired

interface TranscriptEntry {
  speaker: 'user' | 'ai';
  content: string;
  timestamp: number;
  audioUrl?: string;
  corrections?: Correction[];
}

interface Correction {
  original: string;
  corrected: string;
  type: 'grammar' | 'pronunciation' | 'vocabulary';
  explanation?: string;
}
```

### 3. Session Manager Implementation

```typescript
class SessionManager {
  private sessions: Map<string, ConversationSession> = new Map();
  private userSessions: Map<string, Set<string>> = new Map();

  // Create new session
  async createSession(request: CreateSessionRequest): Promise<ConversationSession> {
    const { userId, personaId, config } = request;

    // Check user quotas
    await this.checkUserQuota(userId);

    // Check concurrent session limit
    const activeSessions = await this.getActiveSessionsForUser(userId);
    if (activeSessions.length >= MAX_CONCURRENT_SESSIONS) {
      throw new Error('Maximum concurrent sessions reached');
    }

    // Create session
    const session: ConversationSession = {
      id: generateUUID(),
      userId,
      personaId,
      status: 'pending',
      startedAt: null,
      endedAt: null,
      pausedAt: null,
      config: {
        difficulty: config.difficulty || 'intermediate',
        maxDuration: config.maxDuration || 1800, // 30 minutes default
        autoTranscribe: config.autoTranscribe ?? true,
        ...config,
      },
      metrics: {
        turnsCount: 0,
        userSpeakTime: 0,
        aiSpeakTime: 0,
        interruptCount: 0,
        correctionCount: 0,
      },
      connection: {
        websocketId: null,
        lastActivity: new Date(),
        clientInfo: request.clientInfo,
      },
      context: {
        recentTranscript: [],
        topicHistory: [],
        corrections: [],
      },
      createdAt: new Date(),
      updatedAt: new Date(),
      expiresAt: new Date(Date.now() + SESSION_RESERVATION_TTL),
    };

    // Persist session
    await this.persistSession(session);

    // Track user sessions
    this.trackUserSession(userId, session.id);

    return session;
  }

  // Start session (WebSocket connected)
  async startSession(sessionId: string, websocketId: string): Promise<void> {
    const session = await this.getSession(sessionId);

    if (session.status !== 'pending' && session.status !== 'paused') {
      throw new Error(`Cannot start session in ${session.status} state`);
    }

    session.status = 'active';
    session.startedAt = session.startedAt || new Date();
    session.pausedAt = null;
    session.connection.websocketId = websocketId;
    session.connection.lastActivity = new Date();
    session.updatedAt = new Date();

    await this.persistSession(session);

    // Load persona
    await this.loadPersonaForSession(session);

    // Emit event
    this.emit('session:started', session);
  }

  // Pause session
  async pauseSession(sessionId: string, reason: string): Promise<void> {
    const session = await this.getSession(sessionId);

    if (session.status !== 'active') {
      throw new Error(`Cannot pause session in ${session.status} state`);
    }

    session.status = 'paused';
    session.pausedAt = new Date();
    session.updatedAt = new Date();

    await this.persistSession(session);
    this.emit('session:paused', session, reason);
  }

  // Resume session
  async resumeSession(sessionId: string, websocketId: string): Promise<void> {
    const session = await this.getSession(sessionId);

    if (session.status !== 'paused') {
      throw new Error(`Cannot resume session in ${session.status} state`);
    }

    session.status = 'active';
    session.pausedAt = null;
    session.connection.websocketId = websocketId;
    session.connection.lastActivity = new Date();
    session.updatedAt = new Date();

    await this.persistSession(session);
    this.emit('session:resumed', session);
  }

  // End session
  async endSession(
    sessionId: string,
    reason: 'completed' | 'timeout' | 'error' | 'user_ended'
  ): Promise<SessionSummary> {
    const session = await this.getSession(sessionId);

    const endStatus = reason === 'timeout' ? 'timeout' :
                      reason === 'error' ? 'error' : 'ended';

    session.status = endStatus;
    session.endedAt = new Date();
    session.connection.websocketId = null;
    session.updatedAt = new Date();

    // Calculate final metrics
    const duration = session.startedAt
      ? (session.endedAt.getTime() - session.startedAt.getTime()) / 1000
      : 0;

    // Generate summary
    const summary: SessionSummary = {
      sessionId: session.id,
      duration,
      metrics: session.metrics,
      transcript: session.context.recentTranscript,
      corrections: session.context.corrections,
    };

    await this.persistSession(session);
    await this.saveSessionSummary(summary);

    // Cleanup
    this.untrackUserSession(session.userId, session.id);
    this.emit('session:ended', session, summary);

    return summary;
  }

  // Update activity timestamp
  async updateActivity(sessionId: string): Promise<void> {
    const session = await this.getSession(sessionId);
    session.connection.lastActivity = new Date();
    await this.persistSession(session);
  }

  // Record turn
  async recordTurn(
    sessionId: string,
    speaker: 'user' | 'ai',
    content: string,
    duration: number
  ): Promise<void> {
    const session = await this.getSession(sessionId);

    // Update metrics
    session.metrics.turnsCount++;
    if (speaker === 'user') {
      session.metrics.userSpeakTime += duration;
    } else {
      session.metrics.aiSpeakTime += duration;
    }

    // Add to transcript
    session.context.recentTranscript.push({
      speaker,
      content,
      timestamp: Date.now(),
    });

    // Keep only last N entries
    if (session.context.recentTranscript.length > MAX_TRANSCRIPT_ENTRIES) {
      session.context.recentTranscript.shift();
    }

    await this.persistSession(session);
  }
}
```

### 4. Session Cleanup

```typescript
// Background job for session cleanup
class SessionCleanupJob {
  private interval: number = 60000; // 1 minute

  start(): void {
    setInterval(() => this.cleanup(), this.interval);
  }

  async cleanup(): Promise<void> {
    const now = Date.now();

    // 1. Expire pending sessions past reservation TTL
    const expiredPending = await this.findSessions({
      status: 'pending',
      expiresAt: { $lt: new Date(now) },
    });

    for (const session of expiredPending) {
      await sessionManager.endSession(session.id, 'expired');
    }

    // 2. Timeout inactive active sessions
    const idleThreshold = new Date(now - IDLE_TIMEOUT);
    const idleSessions = await this.findSessions({
      status: 'active',
      'connection.lastActivity': { $lt: idleThreshold },
    });

    for (const session of idleSessions) {
      await sessionManager.endSession(session.id, 'timeout');
    }

    // 3. End sessions exceeding max duration
    const durationExceeded = await this.findSessions({
      status: 'active',
      startedAt: { $lt: new Date(now - MAX_SESSION_DURATION) },
    });

    for (const session of durationExceeded) {
      await sessionManager.endSession(session.id, 'timeout');
    }

    // 4. Cleanup paused sessions after extended period
    const stalePaused = await this.findSessions({
      status: 'paused',
      pausedAt: { $lt: new Date(now - PAUSED_SESSION_TTL) },
    });

    for (const session of stalePaused) {
      await sessionManager.endSession(session.id, 'timeout');
    }
  }
}

// Configuration
const IDLE_TIMEOUT = 5 * 60 * 1000;           // 5 minutes
const MAX_SESSION_DURATION = 60 * 60 * 1000;  // 1 hour
const PAUSED_SESSION_TTL = 30 * 60 * 1000;    // 30 minutes
const SESSION_RESERVATION_TTL = 5 * 60 * 1000; // 5 minutes
const MAX_TRANSCRIPT_ENTRIES = 100;
const MAX_CONCURRENT_SESSIONS = 1;
```

### 5. Session Recovery

```typescript
// Handle reconnection and session recovery
class SessionRecoveryManager {
  async attemptRecovery(
    userId: string,
    sessionId: string,
    lastSequence: number
  ): Promise<RecoveryResult> {
    const session = await sessionManager.getSession(sessionId);

    // Verify ownership
    if (session.userId !== userId) {
      return { success: false, reason: 'Session ownership mismatch' };
    }

    // Check if recoverable
    if (!this.isRecoverable(session)) {
      return { success: false, reason: `Session in ${session.status} state` };
    }

    // Calculate missed frames
    const missedFrames = this.calculateMissedFrames(session, lastSequence);

    // If too many frames missed, start fresh context
    if (missedFrames > MAX_RECOVERABLE_FRAMES) {
      return {
        success: true,
        mode: 'fresh',
        context: await this.buildFreshContext(session),
      };
    }

    // Recover with context
    return {
      success: true,
      mode: 'resume',
      context: await this.buildResumeContext(session, missedFrames),
    };
  }

  private isRecoverable(session: ConversationSession): boolean {
    return ['active', 'paused'].includes(session.status);
  }

  private async buildFreshContext(
    session: ConversationSession
  ): Promise<SessionContext> {
    return {
      personaId: session.personaId,
      recentHistory: session.context.recentTranscript.slice(-5),
      topic: session.config.topic,
      difficulty: session.config.difficulty,
      resumeMessage: "Let's continue our conversation.",
    };
  }

  private async buildResumeContext(
    session: ConversationSession,
    missedFrames: number
  ): Promise<SessionContext> {
    return {
      personaId: session.personaId,
      recentHistory: session.context.recentTranscript,
      topic: session.config.topic,
      difficulty: session.config.difficulty,
      missedFrames,
    };
  }
}
```

### 6. Multi-Device Handling

```typescript
// Handle session access from multiple devices
class MultiDeviceHandler {
  async handleNewConnection(
    sessionId: string,
    newDeviceId: string
  ): Promise<ConnectionResult> {
    const session = await sessionManager.getSession(sessionId);

    if (!session.connection.websocketId) {
      // No active connection, allow
      return { allowed: true };
    }

    const currentDeviceId = session.connection.clientInfo.deviceId;

    if (currentDeviceId === newDeviceId) {
      // Same device reconnecting (e.g., network hiccup)
      return { allowed: true, takeOver: true };
    }

    // Different device trying to connect
    // Policy: Allow takeover with notification
    await this.notifyExistingConnection(
      session.connection.websocketId,
      'Session taken over by another device'
    );

    return {
      allowed: true,
      takeOver: true,
      previousDevice: currentDeviceId,
    };
  }

  private async notifyExistingConnection(
    websocketId: string,
    message: string
  ): Promise<void> {
    // Send disconnect message to existing connection
    await websocketServer.sendToConnection(websocketId, {
      type: 'event',
      event: 'session_takeover',
      data: { message },
    });

    // Close connection
    await websocketServer.closeConnection(websocketId, 4000, message);
  }
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Session state machine implementation
2. Session creation and validation logic
3. Lifecycle management (start, pause, resume, end)
4. Metrics tracking implementation
5. Cleanup job configuration
6. Recovery procedures
7. Multi-device handling policy
8. Database queries for session operations
9. Event emission for session state changes
