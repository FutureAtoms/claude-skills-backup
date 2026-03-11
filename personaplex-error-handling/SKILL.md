---
name: personaplex-error-handling
description: Design error handling for full-duplex conversations with graceful degradation
argument-hint: "<error-scenario> (e.g., \"network error recovery\", \"audio pipeline errors\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Error Handling

Design error handling for PersonaPlex full-duplex conversations: $ARGUMENTS

## Expert Knowledge

You are an error handling specialist with expertise in:
- Real-time system error recovery
- Graceful degradation patterns
- User experience during failures
- Distributed system error handling
- Network error recovery
- Audio pipeline error handling

## Error Handling Principles

### 1. Error Categories

```
┌─────────────────────────────────────────────────────────────┐
│                    ERROR CATEGORIES                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  CATEGORY          RECOVERY        USER IMPACT   EXAMPLE    │
│  ─────────────────────────────────────────────────────────  │
│  Network           Auto-retry      Brief pause   Packet loss│
│  Connection        Reconnect       Interruption  WS dropped │
│  Authentication    Re-auth         Session end   Token exp  │
│  Quota             Upgrade/wait    Blocked       Limit hit  │
│  Audio             Skip/recover    Glitch        Bad frame  │
│  Model             Retry/fallback  Delay         GPU error  │
│  Session           End session     Session end   State error│
│  Server            Failover        Delay         Server down│
│                                                              │
│  SEVERITY LEVELS:                                           │
│  - INFO: Normal operation events                            │
│  - WARNING: Degraded but functional                         │
│  - ERROR: Feature impacted, recovery possible               │
│  - CRITICAL: Session must end, manual intervention needed   │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Error Codes

```typescript
// Error code definitions
const ErrorCodes = {
  // Network errors (1xxx)
  NETWORK_TIMEOUT: { code: 'E1001', recoverable: true, retryable: true },
  NETWORK_UNREACHABLE: { code: 'E1002', recoverable: true, retryable: true },
  PACKET_LOSS: { code: 'E1003', recoverable: true, retryable: false },

  // Connection errors (2xxx)
  WS_CONNECTION_FAILED: { code: 'E2001', recoverable: true, retryable: true },
  WS_CONNECTION_CLOSED: { code: 'E2002', recoverable: true, retryable: true },
  WS_PROTOCOL_ERROR: { code: 'E2003', recoverable: false, retryable: false },

  // Authentication errors (3xxx)
  AUTH_TOKEN_INVALID: { code: 'E3001', recoverable: false, retryable: false },
  AUTH_TOKEN_EXPIRED: { code: 'E3002', recoverable: true, retryable: true },
  AUTH_PERMISSION_DENIED: { code: 'E3003', recoverable: false, retryable: false },

  // Quota errors (4xxx)
  QUOTA_SESSIONS_EXCEEDED: { code: 'E4001', recoverable: false, retryable: false },
  QUOTA_DURATION_EXCEEDED: { code: 'E4002', recoverable: false, retryable: false },
  QUOTA_RATE_LIMITED: { code: 'E4003', recoverable: true, retryable: true },

  // Audio errors (5xxx)
  AUDIO_DECODE_FAILED: { code: 'E5001', recoverable: true, retryable: false },
  AUDIO_ENCODE_FAILED: { code: 'E5002', recoverable: true, retryable: false },
  AUDIO_QUALITY_LOW: { code: 'E5003', recoverable: true, retryable: false },
  AUDIO_SILENCE_TIMEOUT: { code: 'E5004', recoverable: true, retryable: false },

  // Model errors (6xxx)
  MODEL_INFERENCE_FAILED: { code: 'E6001', recoverable: true, retryable: true },
  MODEL_OVERLOADED: { code: 'E6002', recoverable: true, retryable: true },
  MODEL_TIMEOUT: { code: 'E6003', recoverable: true, retryable: true },

  // Session errors (7xxx)
  SESSION_NOT_FOUND: { code: 'E7001', recoverable: false, retryable: false },
  SESSION_EXPIRED: { code: 'E7002', recoverable: false, retryable: false },
  SESSION_STATE_INVALID: { code: 'E7003', recoverable: false, retryable: false },
  SESSION_CONFLICT: { code: 'E7004', recoverable: true, retryable: false },

  // Server errors (8xxx)
  SERVER_INTERNAL_ERROR: { code: 'E8001', recoverable: true, retryable: true },
  SERVER_UNAVAILABLE: { code: 'E8002', recoverable: true, retryable: true },
  SERVER_CAPACITY_FULL: { code: 'E8003', recoverable: true, retryable: true },

  // Persona errors (9xxx)
  PERSONA_NOT_FOUND: { code: 'E9001', recoverable: false, retryable: false },
  PERSONA_LOAD_FAILED: { code: 'E9002', recoverable: true, retryable: true },
};

interface ErrorDefinition {
  code: string;
  recoverable: boolean;
  retryable: boolean;
}
```

### 3. Error Response Format

```typescript
interface ErrorResponse {
  success: false;
  error: {
    code: string;           // e.g., 'E2001'
    message: string;        // Human-readable message
    userMessage?: string;   // User-friendly message
    details?: any;          // Additional context
    recoverable: boolean;   // Can the client recover?
    retryable: boolean;     // Should client retry?
    retryAfter?: number;    // Seconds to wait before retry
    action?: ErrorAction;   // Suggested action
  };
  timestamp: number;
  requestId?: string;
}

type ErrorAction =
  | 'retry'           // Retry the same request
  | 'reconnect'       // Reconnect WebSocket
  | 'reauthenticate'  // Refresh auth token
  | 'upgrade'         // Upgrade subscription
  | 'contact_support' // Manual intervention needed
  | 'end_session';    // Session must end
```

### 4. Client-Side Error Handler

```typescript
class PersonaPlexErrorHandler {
  private retryCount: Map<string, number> = new Map();
  private maxRetries = 3;

  async handleError(error: ErrorResponse): Promise<ErrorResolution> {
    const { code, recoverable, retryable, action } = error.error;

    // Log error
    this.logError(error);

    // Non-recoverable errors
    if (!recoverable) {
      return this.handleFatalError(error);
    }

    // Retryable errors
    if (retryable) {
      return this.handleRetryableError(error);
    }

    // Recoverable but not retryable
    return this.handleRecoverableError(error);
  }

  private async handleFatalError(error: ErrorResponse): Promise<ErrorResolution> {
    const { action, userMessage, code } = error.error;

    // Show user message
    this.showUserNotification({
      type: 'error',
      title: 'Session Ended',
      message: userMessage || this.getDefaultMessage(code),
      actions: this.getActionsForCode(code),
    });

    return {
      shouldEndSession: true,
      userNotified: true,
      action: action || 'end_session',
    };
  }

  private async handleRetryableError(error: ErrorResponse): Promise<ErrorResolution> {
    const { code, retryAfter } = error.error;
    const retries = this.retryCount.get(code) || 0;

    if (retries >= this.maxRetries) {
      // Max retries exceeded, treat as fatal
      return this.handleFatalError({
        ...error,
        error: {
          ...error.error,
          userMessage: 'Unable to connect. Please try again later.',
          recoverable: false,
        },
      });
    }

    // Increment retry count
    this.retryCount.set(code, retries + 1);

    // Calculate backoff
    const delay = this.calculateBackoff(retries, retryAfter);

    // Show retry indicator
    this.showRetryIndicator(delay);

    return {
      shouldRetry: true,
      retryDelay: delay,
      retryCount: retries + 1,
    };
  }

  private async handleRecoverableError(error: ErrorResponse): Promise<ErrorResolution> {
    const { code, action } = error.error;

    switch (action) {
      case 'reconnect':
        return { shouldReconnect: true };

      case 'reauthenticate':
        const newToken = await this.refreshAuthToken();
        return { shouldReconnect: true, newToken };

      case 'upgrade':
        this.showUpgradePrompt();
        return { shouldEndSession: true };

      default:
        // Graceful degradation
        return this.handleGracefulDegradation(code);
    }
  }

  private calculateBackoff(retries: number, suggestedDelay?: number): number {
    if (suggestedDelay) return suggestedDelay * 1000;

    // Exponential backoff with jitter
    const base = 1000;
    const exponential = base * Math.pow(2, retries);
    const jitter = exponential * 0.3 * Math.random();
    return Math.min(exponential + jitter, 30000);
  }

  private getDefaultMessage(code: string): string {
    const messages: Record<string, string> = {
      E3001: 'Your session has expired. Please sign in again.',
      E4001: "You've reached your session limit. Upgrade for more.",
      E4002: 'Maximum session duration reached.',
      E7002: 'This session has expired.',
      E8002: 'Service temporarily unavailable. Please try again.',
    };
    return messages[code] || 'An error occurred. Please try again.';
  }
}

interface ErrorResolution {
  shouldEndSession?: boolean;
  shouldRetry?: boolean;
  shouldReconnect?: boolean;
  retryDelay?: number;
  retryCount?: number;
  newToken?: string;
  userNotified?: boolean;
  action?: ErrorAction;
}
```

### 5. Server-Side Error Handling

```typescript
// Server error handling middleware
class ServerErrorHandler {
  handleError(error: Error, context: RequestContext): ErrorResponse {
    // Classify error
    const classification = this.classifyError(error);

    // Log with context
    this.logError(error, context, classification);

    // Map to user-facing error
    const response = this.buildErrorResponse(error, classification);

    // Track metrics
    this.recordErrorMetrics(classification);

    // Alert if critical
    if (classification.severity === 'critical') {
      this.alertOnCall(error, context);
    }

    return response;
  }

  private classifyError(error: Error): ErrorClassification {
    // Network errors
    if (error instanceof NetworkError) {
      return {
        category: 'network',
        severity: 'warning',
        code: ErrorCodes.NETWORK_TIMEOUT,
      };
    }

    // Audio pipeline errors
    if (error instanceof AudioError) {
      return {
        category: 'audio',
        severity: error.isFatal ? 'error' : 'warning',
        code: error.isDecodeFailed
          ? ErrorCodes.AUDIO_DECODE_FAILED
          : ErrorCodes.AUDIO_ENCODE_FAILED,
      };
    }

    // Model errors
    if (error instanceof ModelError) {
      return {
        category: 'model',
        severity: 'error',
        code: error.isOverloaded
          ? ErrorCodes.MODEL_OVERLOADED
          : ErrorCodes.MODEL_INFERENCE_FAILED,
      };
    }

    // Default to internal error
    return {
      category: 'server',
      severity: 'error',
      code: ErrorCodes.SERVER_INTERNAL_ERROR,
    };
  }

  private buildErrorResponse(
    error: Error,
    classification: ErrorClassification
  ): ErrorResponse {
    const { code, recoverable, retryable } = classification.code;

    return {
      success: false,
      error: {
        code,
        message: error.message,
        userMessage: this.getUserMessage(code),
        recoverable,
        retryable,
        retryAfter: retryable ? this.calculateRetryAfter(classification) : undefined,
        action: this.getRecommendedAction(classification),
      },
      timestamp: Date.now(),
    };
  }
}
```

### 6. Audio Error Recovery

```typescript
// Audio pipeline error recovery
class AudioErrorRecovery {
  private consecutiveErrors = 0;
  private maxConsecutiveErrors = 5;

  handleDecodeError(frame: AudioFrame): RecoveryAction {
    this.consecutiveErrors++;

    if (this.consecutiveErrors >= this.maxConsecutiveErrors) {
      // Too many errors, notify user
      return {
        action: 'notify_user',
        message: 'Audio quality issues detected',
        skipFrame: true,
      };
    }

    // Single frame error, skip silently
    return {
      action: 'skip_frame',
      skipFrame: true,
      insertSilence: true,
    };
  }

  handleEncodeError(samples: Float32Array): RecoveryAction {
    // Try lower quality encoding
    return {
      action: 'retry_lower_quality',
      newBitrate: 24000,
    };
  }

  handleSilenceTimeout(): RecoveryAction {
    // User has been silent too long
    return {
      action: 'prompt_user',
      aiMessage: '¿Sigues ahí? (Are you still there?)',
    };
  }

  onSuccessfulFrame(): void {
    // Reset consecutive error count on success
    this.consecutiveErrors = 0;
  }
}
```

### 7. Graceful Degradation

```typescript
// Graceful degradation strategies
interface DegradationStrategy {
  trigger: string;
  action: string;
  userImpact: string;
}

const degradationStrategies: DegradationStrategy[] = [
  {
    trigger: 'High latency (>500ms)',
    action: 'Increase jitter buffer, reduce audio quality',
    userImpact: 'Slightly delayed responses, lower audio fidelity',
  },
  {
    trigger: 'Packet loss (>5%)',
    action: 'Enable FEC, increase redundancy',
    userImpact: 'Brief audio glitches',
  },
  {
    trigger: 'Model overloaded',
    action: 'Queue requests, show typing indicator',
    userImpact: 'Delayed AI responses',
  },
  {
    trigger: 'Network unstable',
    action: 'Buffer audio locally, batch send',
    userImpact: 'Conversation continues with brief delays',
  },
  {
    trigger: 'GPU memory pressure',
    action: 'Reduce batch size, single session mode',
    userImpact: 'None visible to current user',
  },
];

class GracefulDegradation {
  private currentMode: 'normal' | 'degraded' | 'minimal' = 'normal';

  assessConditions(metrics: SystemMetrics): DegradationMode {
    if (metrics.latency > 500 || metrics.packetLoss > 0.05) {
      return 'degraded';
    }
    if (metrics.latency > 1000 || metrics.packetLoss > 0.1) {
      return 'minimal';
    }
    return 'normal';
  }

  applyDegradation(mode: DegradationMode): void {
    if (mode === this.currentMode) return;

    this.currentMode = mode;

    switch (mode) {
      case 'degraded':
        this.config.jitterBuffer = 100;
        this.config.audioBitrate = 24000;
        this.config.enableFEC = true;
        break;

      case 'minimal':
        this.config.jitterBuffer = 200;
        this.config.audioBitrate = 16000;
        this.config.enableFEC = true;
        this.config.enableLocalBuffer = true;
        break;

      case 'normal':
        this.config.jitterBuffer = 40;
        this.config.audioBitrate = 48000;
        this.config.enableFEC = false;
        this.config.enableLocalBuffer = false;
        break;
    }
  }
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Error classification and codes
2. Client-side error handler implementation
3. Server-side error handling middleware
4. Retry logic with backoff
5. Audio error recovery procedures
6. Graceful degradation strategies
7. User notification patterns
8. Error logging and monitoring
9. Alerting configuration for critical errors
