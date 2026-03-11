---
name: personaplex-api-design
description: Design REST and WebSocket APIs for PersonaPlex with authentication and rate limiting
argument-hint: "<api-requirements> (e.g., \"full conversation API with WebSocket streaming\", \"persona management endpoints\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# API Design

Design PersonaPlex API for: $ARGUMENTS

## Expert Knowledge

You are an API design specialist with expertise in:
- RESTful API design patterns
- WebSocket protocol design
- OpenAPI/Swagger specification
- Authentication and authorization
- Rate limiting and quotas
- API versioning strategies

## API Design Principles

### 1. API Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    API ARCHITECTURE                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  CLIENT                                                      │
│  ──────                                                      │
│  ┌─────────────┐     ┌─────────────┐     ┌─────────────┐   │
│  │ REST API    │     │ WebSocket   │     │ Webhooks    │   │
│  │ /api/v1/*   │     │ /v1/conv... │     │ (callbacks) │   │
│  └──────┬──────┘     └──────┬──────┘     └──────┬──────┘   │
│         │                   │                   │           │
│  ┌──────▼───────────────────▼───────────────────▼──────┐   │
│  │                  API GATEWAY                         │   │
│  │  ┌─────────┐  ┌─────────┐  ┌─────────┐             │   │
│  │  │ Auth    │  │ Rate    │  │ Logging │             │   │
│  │  │ (JWT)   │  │ Limit   │  │ Metrics │             │   │
│  │  └─────────┘  └─────────┘  └─────────┘             │   │
│  └──────────────────────────────────────────────────────┘   │
│         │                   │                               │
│  ┌──────▼──────┐     ┌──────▼──────┐                       │
│  │ Supabase    │     │ PersonaPlex │                       │
│  │ Edge Funcs  │     │ Service     │                       │
│  │ (REST)      │     │ (WebSocket) │                       │
│  └─────────────┘     └─────────────┘                       │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. REST API Endpoints

```yaml
# OpenAPI 3.0 Specification
openapi: '3.0.0'
info:
  title: PersonaPlex API
  version: '1.0.0'
  description: Full-duplex conversational AI for language learning

servers:
  - url: https://api.leviosa.app/api/v1
    description: Production

paths:
  # Persona Management
  /personas:
    get:
      summary: List all personas
      tags: [Personas]
      parameters:
        - name: language
          in: query
          schema:
            type: string
        - name: status
          in: query
          schema:
            type: string
            enum: [active, draft, deprecated]
      responses:
        '200':
          description: List of personas
          content:
            application/json:
              schema:
                type: array
                items:
                  $ref: '#/components/schemas/Persona'

    post:
      summary: Create a persona
      tags: [Personas]
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/CreatePersonaRequest'
      responses:
        '201':
          description: Persona created
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Persona'

  /personas/{id}:
    get:
      summary: Get persona by ID
      tags: [Personas]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      responses:
        '200':
          description: Persona details
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Persona'

    put:
      summary: Update persona
      tags: [Personas]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/UpdatePersonaRequest'
      responses:
        '200':
          description: Persona updated

    delete:
      summary: Delete persona
      tags: [Personas]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      responses:
        '204':
          description: Persona deleted

  /personas/{id}/voice:
    post:
      summary: Upload voice embedding
      tags: [Personas]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      requestBody:
        required: true
        content:
          multipart/form-data:
            schema:
              type: object
              properties:
                audio:
                  type: string
                  format: binary
                consent:
                  type: boolean
      responses:
        '200':
          description: Voice embedding processed

  # Session Management
  /sessions:
    post:
      summary: Create conversation session
      tags: [Sessions]
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/CreateSessionRequest'
      responses:
        '201':
          description: Session created
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Session'

  /sessions/{id}:
    get:
      summary: Get session details
      tags: [Sessions]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      responses:
        '200':
          description: Session details
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Session'

    delete:
      summary: End session
      tags: [Sessions]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      responses:
        '204':
          description: Session ended

  /sessions/{id}/transcript:
    get:
      summary: Get session transcript
      tags: [Sessions]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      responses:
        '200':
          description: Session transcript
          content:
            application/json:
              schema:
                type: array
                items:
                  $ref: '#/components/schemas/TranscriptEntry'

  # System
  /health:
    get:
      summary: Health check
      tags: [System]
      responses:
        '200':
          description: Service healthy

  /status:
    get:
      summary: System status
      tags: [System]
      responses:
        '200':
          description: System status
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/SystemStatus'

components:
  schemas:
    Persona:
      type: object
      properties:
        id:
          type: string
          format: uuid
        name:
          type: string
        language_code:
          type: string
        voice_preset:
          type: string
        system_prompt:
          type: string
        personality:
          type: object
        capabilities:
          type: object
        created_at:
          type: string
          format: date-time

    Session:
      type: object
      properties:
        id:
          type: string
          format: uuid
        persona_id:
          type: string
          format: uuid
        websocket_url:
          type: string
          format: uri
        status:
          type: string
          enum: [pending, active, ended]
        created_at:
          type: string
          format: date-time

  securitySchemes:
    bearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT

security:
  - bearerAuth: []
```

### 3. WebSocket Protocol

```typescript
// WebSocket endpoint: wss://api.leviosa.app/v1/conversation?session={session_id}

// Connection handshake
interface WSHandshake {
  // Query parameters
  session: string;        // Session ID from POST /sessions

  // Headers
  Authorization: string;  // Bearer token
}

// Message types
type WSMessageType = 'audio' | 'control' | 'event' | 'error';

// Client → Server messages
interface ClientMessage {
  type: 'audio' | 'control';
  timestamp: number;       // Unix timestamp (ms)
  payload: AudioPayload | ControlPayload;
}

interface AudioPayload {
  data: string;            // Base64-encoded Opus audio
  sequence: number;        // Frame sequence number
}

interface ControlPayload {
  action: 'start' | 'pause' | 'resume' | 'stop' | 'switch_persona';
  data?: {
    personaId?: string;
    topic?: string;
    difficulty?: string;
  };
}

// Server → Client messages
interface ServerMessage {
  type: 'audio' | 'event' | 'error';
  timestamp: number;
  payload: AudioPayload | EventPayload | ErrorPayload;
}

interface EventPayload {
  event: EventType;
  data: any;
}

type EventType =
  | 'session_ready'      // Session initialized, ready to stream
  | 'turn_start'         // AI started speaking
  | 'turn_end'           // AI finished speaking
  | 'interrupt'          // User interrupted AI
  | 'backchannel'        // AI backchannel ("uh-huh", "mmm")
  | 'transcript_update'  // New transcript segment
  | 'correction'         // Language correction
  | 'session_end';       // Session ended

interface ErrorPayload {
  code: string;
  message: string;
  recoverable: boolean;
  retryAfter?: number;    // Seconds
}

// Error codes
const ErrorCodes = {
  AUTH_FAILED: 'E001',
  SESSION_NOT_FOUND: 'E002',
  SESSION_EXPIRED: 'E003',
  QUOTA_EXCEEDED: 'E004',
  INVALID_AUDIO: 'E005',
  SERVER_OVERLOAD: 'E006',
  PERSONA_NOT_FOUND: 'E007',
  NETWORK_ERROR: 'E008',
  MODEL_ERROR: 'E009',
};
```

### 4. Authentication & Authorization

```typescript
// JWT payload structure
interface JWTPayload {
  sub: string;             // User ID
  email: string;
  tier: 'free' | 'standard' | 'premium';
  quotas: {
    sessionsPerDay: number;
    minutesPerSession: number;
    totalMinutesPerMonth: number;
  };
  iat: number;
  exp: number;
}

// Authorization middleware
async function authMiddleware(req: Request): Promise<AuthContext> {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) throw new UnauthorizedError('Missing token');

  const payload = await verifyJWT(token);

  // Check quotas
  const usage = await getUserUsage(payload.sub);
  if (usage.sessionsToday >= payload.quotas.sessionsPerDay) {
    throw new QuotaExceededError('Daily session limit reached');
  }

  return {
    userId: payload.sub,
    tier: payload.tier,
    quotas: payload.quotas,
  };
}
```

### 5. Rate Limiting

```typescript
// Rate limiting configuration
interface RateLimitConfig {
  // Per-user limits
  user: {
    requestsPerMinute: number;
    sessionsPerHour: number;
    sessionsPerDay: number;
  };

  // Per-tier limits
  tiers: {
    free: { sessionsPerDay: 3; minutesPerSession: 5 };
    standard: { sessionsPerDay: 20; minutesPerSession: 30 };
    premium: { sessionsPerDay: 100; minutesPerSession: 60 };
  };

  // Global limits
  global: {
    concurrentSessions: number;
    requestsPerSecond: number;
  };
}

// Rate limiter implementation
class RateLimiter {
  async checkLimit(userId: string, action: string): Promise<boolean> {
    const key = `ratelimit:${userId}:${action}`;
    const current = await redis.incr(key);

    if (current === 1) {
      await redis.expire(key, this.getWindowSeconds(action));
    }

    const limit = this.getLimit(userId, action);
    return current <= limit;
  }

  getRetryAfter(userId: string, action: string): number {
    // Return seconds until limit resets
  }
}
```

### 6. Response Formats

```typescript
// Success response
interface SuccessResponse<T> {
  success: true;
  data: T;
  meta?: {
    pagination?: {
      page: number;
      perPage: number;
      total: number;
      totalPages: number;
    };
  };
}

// Error response
interface ErrorResponse {
  success: false;
  error: {
    code: string;
    message: string;
    details?: any;
  };
}

// Pagination
interface PaginationParams {
  page?: number;      // Default: 1
  per_page?: number;  // Default: 20, Max: 100
  sort?: string;      // Field to sort by
  order?: 'asc' | 'desc';
}

// Example responses
const exampleResponses = {
  createSession: {
    success: true,
    data: {
      id: 'session_abc123',
      persona_id: 'persona_xyz789',
      websocket_url: 'wss://api.leviosa.app/v1/conversation?session=session_abc123',
      status: 'pending',
      expires_at: '2024-01-15T12:30:00Z',
    },
  },

  quotaExceeded: {
    success: false,
    error: {
      code: 'E004',
      message: 'Daily session limit reached',
      details: {
        limit: 3,
        used: 3,
        resetAt: '2024-01-16T00:00:00Z',
      },
    },
  },
};
```

### 7. Webhook Events

```typescript
// Webhook configuration
interface WebhookConfig {
  url: string;
  events: WebhookEvent[];
  secret: string;        // For signature verification
}

type WebhookEvent =
  | 'session.started'
  | 'session.ended'
  | 'session.error'
  | 'transcript.ready'
  | 'correction.detected';

// Webhook payload
interface WebhookPayload {
  id: string;            // Event ID
  type: WebhookEvent;
  created_at: string;
  data: any;
}

// Signature verification
function verifyWebhookSignature(
  payload: string,
  signature: string,
  secret: string
): boolean {
  const expected = crypto
    .createHmac('sha256', secret)
    .update(payload)
    .digest('hex');
  return crypto.timingSafeEqual(
    Buffer.from(signature),
    Buffer.from(expected)
  );
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Complete OpenAPI specification
2. WebSocket protocol documentation
3. Authentication implementation
4. Rate limiting configuration
5. Error handling patterns
6. Example requests/responses
7. SDK code generation config
8. API versioning strategy
