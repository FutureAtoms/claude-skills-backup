---
name: livekit-authentication
description: Implement JWT-based authentication for LiveKit with token generation, permissions, and access control
argument-hint: "<auth requirements>"
allowed-tools: Read, Write, Bash(npm install, pip install), Glob, Grep
---

# LiveKit Authentication

Secure access to LiveKit rooms: $ARGUMENTS

## Expert Knowledge

You are a LiveKit authentication specialist with expertise in:
- JWT token generation
- Permission grants
- Room access control
- Token refresh and lifecycle
- Security best practices

## Token Overview

| Component | Purpose |
|-----------|---------|
| API Key | Identifies your project |
| API Secret | Signs tokens (keep secret!) |
| Identity | Unique participant identifier |
| Grants | Permissions for rooms/actions |
| TTL | Token expiration time |

## Token Generation

### Node.js

```typescript
import { AccessToken } from 'livekit-server-sdk';

function generateToken(
  roomName: string,
  identity: string,
  options?: {
    name?: string;
    metadata?: string;
    ttl?: string;
    canPublish?: boolean;
    canSubscribe?: boolean;
  }
): string {
  const token = new AccessToken(
    process.env.LIVEKIT_API_KEY!,
    process.env.LIVEKIT_API_SECRET!,
    {
      identity,
      name: options?.name,
      metadata: options?.metadata,
      ttl: options?.ttl || '10m',
    }
  );

  token.addGrant({
    roomJoin: true,
    room: roomName,
    canPublish: options?.canPublish ?? true,
    canSubscribe: options?.canSubscribe ?? true,
  });

  return token.toJwt();
}

// Usage
const token = generateToken('my-room', 'user-123', {
  name: 'John Doe',
  ttl: '2h',
});
```

### Python

```python
from livekit.api import AccessToken, VideoGrant
from datetime import timedelta
import os

def generate_token(
    room_name: str,
    identity: str,
    name: str = None,
    metadata: str = None,
    ttl_minutes: int = 10,
    can_publish: bool = True,
    can_subscribe: bool = True,
) -> str:
    token = AccessToken(
        api_key=os.environ["LIVEKIT_API_KEY"],
        api_secret=os.environ["LIVEKIT_API_SECRET"],
    )

    token.identity = identity
    token.name = name
    token.metadata = metadata
    token.ttl = timedelta(minutes=ttl_minutes)

    grant = VideoGrant(
        room_join=True,
        room=room_name,
        can_publish=can_publish,
        can_subscribe=can_subscribe,
    )
    token.add_grant(grant)

    return token.to_jwt()

# Usage
token = generate_token(
    room_name="my-room",
    identity="user-123",
    name="John Doe",
    ttl_minutes=120,
)
```

## Video Grants

```typescript
import { VideoGrant } from 'livekit-server-sdk';

// Full permissions
const fullGrant: VideoGrant = {
  roomJoin: true,
  room: 'my-room',
  canPublish: true,
  canSubscribe: true,
  canPublishData: true,
  canUpdateOwnMetadata: true,
};

// View-only permissions
const viewerGrant: VideoGrant = {
  roomJoin: true,
  room: 'my-room',
  canPublish: false,
  canSubscribe: true,
};

// Publish-only (recording/bot)
const publisherGrant: VideoGrant = {
  roomJoin: true,
  room: 'my-room',
  canPublish: true,
  canSubscribe: false,
};

// Room admin
const adminGrant: VideoGrant = {
  roomJoin: true,
  room: 'my-room',
  canPublish: true,
  canSubscribe: true,
  roomAdmin: true,          // Can kick/mute others
  roomRecord: true,         // Can start recording
  canUpdateOwnMetadata: true,
};

// Hidden participant (agent)
const hiddenGrant: VideoGrant = {
  roomJoin: true,
  room: 'my-room',
  canPublish: true,
  canSubscribe: true,
  hidden: true,  // Not visible to other participants
  agent: true,   // Marked as agent
};
```

## SIP Grants

For telephony participants:

```typescript
import { SIPGrant } from 'livekit-server-sdk';

const sipGrant: SIPGrant = {
  admin: true,  // Can manage SIP calls
  call: true,   // Can make outbound calls
};

const token = new AccessToken(apiKey, apiSecret, { identity: 'sip-agent' });
token.addGrant({ roomJoin: true, room: 'phone-room' });
token.addSIPGrant(sipGrant);
```

## Room Pattern Matching

```typescript
// Allow access to any room matching pattern
const wildcardGrant: VideoGrant = {
  roomJoin: true,
  room: 'meeting-*',  // Matches meeting-123, meeting-abc, etc.
  canPublish: true,
  canSubscribe: true,
};

// Multiple rooms
const multiRoomToken = new AccessToken(apiKey, apiSecret, {
  identity: 'user-123',
});
multiRoomToken.addGrant({ roomJoin: true, room: 'room-a', canPublish: true });
multiRoomToken.addGrant({ roomJoin: true, room: 'room-b', canPublish: false });
```

## Participant Metadata

```typescript
// Set metadata in token
const token = new AccessToken(apiKey, apiSecret, {
  identity: 'user-123',
  metadata: JSON.stringify({
    role: 'moderator',
    avatar: 'https://...',
    department: 'sales',
  }),
});

// Read metadata client-side
room.on(RoomEvent.ParticipantConnected, (participant) => {
  const metadata = JSON.parse(participant.metadata || '{}');
  console.log('Role:', metadata.role);
});

// Update metadata (if canUpdateOwnMetadata is true)
await room.localParticipant.setMetadata(JSON.stringify({
  status: 'away',
}));
```

## Token Refresh

```typescript
// Server auto-refreshes tokens for connected clients
// Refreshed tokens have 10-minute expiry

// Client-side: Handle token expiry
room.on(RoomEvent.Disconnected, async (reason) => {
  if (reason === 'TOKEN_EXPIRED') {
    // Fetch new token from your server
    const newToken = await fetchNewToken();
    await room.connect(url, newToken);
  }
});
```

## Dynamic Permission Updates

```typescript
import { RoomServiceClient } from 'livekit-server-sdk';

const roomService = new RoomServiceClient(url, apiKey, apiSecret);

// Promote user to publisher
await roomService.updateParticipant('my-room', 'user-123', {
  permission: {
    canPublish: true,
    canSubscribe: true,
    canPublishData: true,
  },
});

// Demote to viewer
await roomService.updateParticipant('my-room', 'user-123', {
  permission: {
    canPublish: false,
    canSubscribe: true,
  },
});
```

## Token Endpoint (Express)

```typescript
import express from 'express';
import { AccessToken } from 'livekit-server-sdk';

const app = express();
app.use(express.json());

// Authenticate users before generating tokens!
app.post('/token', authenticateUser, async (req, res) => {
  const { roomName, permissions } = req.body;
  const user = req.user; // From your auth middleware

  // Validate room access
  if (!await canUserAccessRoom(user.id, roomName)) {
    return res.status(403).json({ error: 'Access denied' });
  }

  const token = new AccessToken(
    process.env.LIVEKIT_API_KEY!,
    process.env.LIVEKIT_API_SECRET!,
    {
      identity: user.id,
      name: user.displayName,
      metadata: JSON.stringify({
        role: user.role,
        avatar: user.avatar,
      }),
      ttl: '2h',
    }
  );

  token.addGrant({
    roomJoin: true,
    room: roomName,
    canPublish: permissions?.publish ?? true,
    canSubscribe: permissions?.subscribe ?? true,
    roomAdmin: user.role === 'admin',
  });

  res.json({ token: token.toJwt() });
});

app.listen(3000);
```

## Token Endpoint (Python/FastAPI)

```python
from fastapi import FastAPI, Depends, HTTPException
from pydantic import BaseModel
from livekit.api import AccessToken, VideoGrant

app = FastAPI()

class TokenRequest(BaseModel):
    room_name: str
    can_publish: bool = True
    can_subscribe: bool = True

@app.post("/token")
async def get_token(
    request: TokenRequest,
    user = Depends(get_current_user),  # Your auth dependency
):
    # Validate room access
    if not await can_access_room(user.id, request.room_name):
        raise HTTPException(403, "Access denied")

    token = AccessToken(
        api_key=os.environ["LIVEKIT_API_KEY"],
        api_secret=os.environ["LIVEKIT_API_SECRET"],
    )
    token.identity = user.id
    token.name = user.display_name
    token.metadata = json.dumps({"role": user.role})
    token.ttl = timedelta(hours=2)

    token.add_grant(VideoGrant(
        room_join=True,
        room=request.room_name,
        can_publish=request.can_publish,
        can_subscribe=request.can_subscribe,
        room_admin=user.role == "admin",
    ))

    return {"token": token.to_jwt()}
```

## Security Best Practices

### Token Security

```typescript
// DO: Set reasonable TTL
token.ttl = '30m';  // Not too long

// DO: Validate identity
if (!isValidIdentity(identity)) {
  throw new Error('Invalid identity');
}

// DO: Check room access
if (!await userCanAccessRoom(userId, roomName)) {
  throw new Error('Unauthorized');
}

// DON'T: Expose API secret
// Never put API_SECRET in client code!

// DON'T: Use predictable identities
// Use UUIDs or authenticated user IDs
```

### Room Security

```typescript
// Validate room names
const roomNameRegex = /^[a-zA-Z0-9_-]{3,64}$/;
if (!roomNameRegex.test(roomName)) {
  throw new Error('Invalid room name');
}

// Set max participants
await roomService.createRoom({
  name: roomName,
  maxParticipants: 50,  // Prevent abuse
  emptyTimeout: 300,    // Clean up unused rooms
});
```

## CLI Token Generation

```bash
# Generate basic token
lk token create \
  --room my-room \
  --identity user-123 \
  --valid-for 1h

# Generate with permissions
lk token create \
  --room my-room \
  --identity broadcaster \
  --valid-for 2h \
  --grant-admin \
  --grant-record

# Viewer token
lk token create \
  --room my-room \
  --identity viewer \
  --no-publish
```

## Complete Example

```typescript
import { AccessToken, VideoGrant, RoomServiceClient } from 'livekit-server-sdk';

class AuthService {
  private apiKey: string;
  private apiSecret: string;
  private roomService: RoomServiceClient;

  constructor() {
    this.apiKey = process.env.LIVEKIT_API_KEY!;
    this.apiSecret = process.env.LIVEKIT_API_SECRET!;
    this.roomService = new RoomServiceClient(
      process.env.LIVEKIT_URL!,
      this.apiKey,
      this.apiSecret
    );
  }

  generateHostToken(roomName: string, userId: string, userName: string): string {
    const token = new AccessToken(this.apiKey, this.apiSecret, {
      identity: userId,
      name: userName,
      metadata: JSON.stringify({ role: 'host' }),
      ttl: '4h',
    });

    token.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: true,
      canSubscribe: true,
      canPublishData: true,
      roomAdmin: true,
      roomRecord: true,
    });

    return token.toJwt();
  }

  generateParticipantToken(roomName: string, userId: string, userName: string): string {
    const token = new AccessToken(this.apiKey, this.apiSecret, {
      identity: userId,
      name: userName,
      metadata: JSON.stringify({ role: 'participant' }),
      ttl: '2h',
    });

    token.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: true,
      canSubscribe: true,
      canPublishData: true,
    });

    return token.toJwt();
  }

  generateViewerToken(roomName: string, viewerId: string): string {
    const token = new AccessToken(this.apiKey, this.apiSecret, {
      identity: viewerId,
      ttl: '2h',
    });

    token.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: false,
      canSubscribe: true,
    });

    return token.toJwt();
  }

  async promoteToPublisher(roomName: string, identity: string): Promise<void> {
    await this.roomService.updateParticipant(roomName, identity, {
      permission: {
        canPublish: true,
        canSubscribe: true,
        canPublishData: true,
      },
    });
  }

  async demoteToViewer(roomName: string, identity: string): Promise<void> {
    await this.roomService.updateParticipant(roomName, identity, {
      permission: {
        canPublish: false,
        canSubscribe: true,
        canPublishData: false,
      },
    });
  }
}

export const authService = new AuthService();
```

## Best Practices

1. **Validate before generating**: Check user auth first
2. **Use short TTLs**: 10-30 minutes typical
3. **Never expose secrets**: Keep API secret server-side
4. **Use unique identities**: UUIDs or user IDs
5. **Log token generation**: Audit trail for security

## Deliverables

For: $ARGUMENTS

Provide:
1. Token generation endpoint
2. Permission grant configuration
3. Room access validation
4. Token refresh handling
5. Dynamic permission updates
6. Security measures
