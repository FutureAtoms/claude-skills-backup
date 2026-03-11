---
name: livekit-quickstart
description: Set up LiveKit for real-time audio/video applications with WebRTC transport, rooms, and participants
argument-hint: "<platform or use case>"
allowed-tools: Read, Write, Bash(npm install, pip install, go get), Glob, Grep
---

# LiveKit Quickstart

Get started with LiveKit real-time communication: $ARGUMENTS

## Expert Knowledge

You are a LiveKit specialist with expertise in:
- WebRTC transport and media handling
- Room management and participant tracking
- Audio/video track publishing and subscribing
- Token authentication and security
- Cross-platform SDK integration

## LiveKit Overview

LiveKit is an open-source WebRTC project for building scalable, real-time audio/video applications.

| Component | Purpose |
|-----------|---------|
| LiveKit Server | SFU (Selective Forwarding Unit) for media routing |
| Client SDKs | Web, iOS, Android, React Native, Flutter |
| Server SDKs | Python, Node.js, Go, Rust, Ruby, Kotlin |
| Agents | AI agent framework for voice/video AI |
| Egress/Ingress | Recording, streaming, and media import |

## Installation

### JavaScript/TypeScript

```bash
npm install livekit-client
# or
yarn add livekit-client
```

### Python

```bash
pip install livekit livekit-api
```

### Go

```bash
go get github.com/livekit/server-sdk-go
```

## Basic Room Connection

### JavaScript

```typescript
import { Room, RoomEvent, VideoPresets } from 'livekit-client';

const room = new Room({
  adaptiveStream: true,
  dynacast: true,
  videoCaptureDefaults: {
    resolution: VideoPresets.h720.resolution,
  },
});

// Handle events
room.on(RoomEvent.TrackSubscribed, (track, publication, participant) => {
  console.log('Track subscribed:', track.kind, participant.identity);
  if (track.kind === 'video') {
    const element = track.attach();
    document.getElementById('video-container')?.appendChild(element);
  } else if (track.kind === 'audio') {
    track.attach(); // Audio auto-plays
  }
});

room.on(RoomEvent.TrackUnsubscribed, (track) => {
  track.detach();
});

room.on(RoomEvent.Disconnected, (reason) => {
  console.log('Disconnected:', reason);
});

// Connect to room
await room.connect('wss://your-livekit-server.com', token);
console.log('Connected to room:', room.name);

// Publish local tracks
await room.localParticipant.enableCameraAndMicrophone();
```

### Python

```python
import asyncio
from livekit import rtc

async def main():
    room = rtc.Room()

    @room.on("track_subscribed")
    def on_track_subscribed(track, publication, participant):
        print(f"Track subscribed: {track.kind} from {participant.identity}")

    @room.on("disconnected")
    def on_disconnected():
        print("Disconnected from room")

    await room.connect("wss://your-livekit-server.com", token)
    print(f"Connected to room: {room.name}")

asyncio.run(main())
```

## Token Generation

Tokens are JWTs that authenticate participants and grant permissions.

### Node.js

```typescript
import { AccessToken } from 'livekit-server-sdk';

function generateToken(roomName: string, participantName: string): string {
  const at = new AccessToken(
    process.env.LIVEKIT_API_KEY,
    process.env.LIVEKIT_API_SECRET,
    {
      identity: participantName,
      ttl: '10m', // Token expires in 10 minutes
    }
  );

  at.addGrant({
    roomJoin: true,
    room: roomName,
    canPublish: true,
    canSubscribe: true,
  });

  return at.toJwt();
}
```

### Python

```python
from livekit.api import AccessToken, VideoGrant

def generate_token(room_name: str, participant_name: str) -> str:
    token = AccessToken(
        api_key=os.environ["LIVEKIT_API_KEY"],
        api_secret=os.environ["LIVEKIT_API_SECRET"],
    )
    token.identity = participant_name
    token.ttl = timedelta(minutes=10)

    grant = VideoGrant(
        room_join=True,
        room=room_name,
        can_publish=True,
        can_subscribe=True,
    )
    token.add_grant(grant)

    return token.to_jwt()
```

## Room Service API

Manage rooms and participants server-side.

### Node.js

```typescript
import { RoomServiceClient } from 'livekit-server-sdk';

const roomService = new RoomServiceClient(
  'https://your-livekit-server.com',
  process.env.LIVEKIT_API_KEY,
  process.env.LIVEKIT_API_SECRET
);

// Create a room
await roomService.createRoom({
  name: 'my-room',
  emptyTimeout: 600, // Close after 10 minutes if empty
  maxParticipants: 10,
});

// List rooms
const rooms = await roomService.listRooms();

// List participants
const participants = await roomService.listParticipants('my-room');

// Remove participant
await roomService.removeParticipant('my-room', 'participant-identity');

// Update participant metadata
await roomService.updateParticipant('my-room', 'participant-identity', {
  metadata: JSON.stringify({ role: 'moderator' }),
});
```

## Publishing Tracks

```typescript
// Enable camera and microphone
await room.localParticipant.enableCameraAndMicrophone();

// Publish with specific settings
await room.localParticipant.setCameraEnabled(true);
await room.localParticipant.setMicrophoneEnabled(true);

// Screen share
await room.localParticipant.setScreenShareEnabled(true, {
  audio: true, // Include system audio
  video: true,
});

// Custom track
const customTrack = await room.localParticipant.publishTrack(
  mediaStreamTrack,
  { name: 'custom-video' }
);
```

## Subscribing to Tracks

```typescript
// Auto-subscribe is enabled by default
// Manual subscription control:

room.on(RoomEvent.TrackPublished, (publication, participant) => {
  if (publication.kind === 'video') {
    publication.setSubscribed(true);
  }
});

// Subscribe to specific participant
const participant = room.getParticipantByIdentity('user123');
participant?.trackPublications.forEach((publication) => {
  publication.setSubscribed(true);
});
```

## Environment Variables

```bash
# .env
LIVEKIT_URL=wss://your-project.livekit.cloud
LIVEKIT_API_KEY=your-api-key
LIVEKIT_API_SECRET=your-api-secret
```

## LiveKit Cloud vs Self-Hosted

| Feature | LiveKit Cloud | Self-Hosted |
|---------|---------------|-------------|
| Setup | Instant | Manual deployment |
| Scaling | Automatic | Manual configuration |
| SIP/Telephony | Included | Separate deployment |
| Egress/Ingress | Included | Separate deployment |
| Pricing | Usage-based | Infrastructure costs |

## CLI Commands

```bash
# Install CLI
brew install livekit/tap/livekit-cli

# Create cloud project
lk cloud create

# Generate token
lk token create --room my-room --identity user1 --valid-for 1h

# Join room for testing
lk room join --room my-room --identity test-user

# List rooms
lk room list
```

## Best Practices

1. **Use token expiry**: Set reasonable TTL (10-30 minutes)
2. **Handle reconnection**: Listen for disconnection events
3. **Enable adaptive streaming**: Reduces bandwidth usage
4. **Use dynacast**: Pauses video tracks not being viewed
5. **Handle permissions**: Check grants before operations

## Common Patterns

| Pattern | Use Case |
|---------|----------|
| Video call | 1:1 or group video conferencing |
| Livestream | One-to-many broadcast |
| Watch party | Synchronized media playback |
| Voice AI | Real-time voice agents |
| Webinar | Presenter with audience |

## Deliverables

For: $ARGUMENTS

Provide:
1. SDK installation and setup
2. Token generation endpoint
3. Room connection logic
4. Track publishing/subscribing
5. Event handling
6. Error recovery
