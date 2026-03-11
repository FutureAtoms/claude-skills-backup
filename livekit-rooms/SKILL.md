---
name: livekit-rooms
description: Manage LiveKit rooms, participants, tracks, and real-time communication infrastructure
argument-hint: "<room management requirements>"
allowed-tools: Read, Write, Bash(lk, npm install, pip install), Glob, Grep
---

# LiveKit Room Management

Manage rooms, participants, and tracks: $ARGUMENTS

## Expert Knowledge

You are a LiveKit room management specialist with expertise in:
- Room lifecycle management
- Participant management
- Track publishing and subscribing
- Server-side room control
- Event handling

## Room Architecture

```
┌─────────────────────────────────────────────────┐
│                    Room                          │
│  ┌─────────────────────────────────────────────┐│
│  │              Participants                    ││
│  │  ┌─────────┐  ┌─────────┐  ┌─────────┐     ││
│  │  │ Local   │  │ Remote  │  │ Remote  │     ││
│  │  │ Partic. │  │ Partic. │  │ Partic. │     ││
│  │  ├─────────┤  ├─────────┤  ├─────────┤     ││
│  │  │ Tracks  │  │ Tracks  │  │ Tracks  │     ││
│  │  │ - Audio │  │ - Audio │  │ - Video │     ││
│  │  │ - Video │  │ - Video │  │ - Screen│     ││
│  │  └─────────┘  └─────────┘  └─────────┘     ││
│  └─────────────────────────────────────────────┘│
└─────────────────────────────────────────────────┘
```

## Room Service API

### Node.js

```typescript
import { RoomServiceClient } from 'livekit-server-sdk';

const roomService = new RoomServiceClient(
  process.env.LIVEKIT_URL!,
  process.env.LIVEKIT_API_KEY!,
  process.env.LIVEKIT_API_SECRET!
);

// Create room
await roomService.createRoom({
  name: 'my-room',
  emptyTimeout: 600,      // Close after 10 min if empty
  maxParticipants: 50,
  metadata: JSON.stringify({ type: 'meeting' }),
});

// List rooms
const rooms = await roomService.listRooms();

// Get room info
const room = await roomService.getRoom('my-room');

// Delete room
await roomService.deleteRoom('my-room');
```

### Python

```python
from livekit.api import LiveKitAPI
from livekit.protocol import room as room_proto

api = LiveKitAPI()

# Create room
room = await api.room.create_room(
    room_proto.CreateRoomRequest(
        name="my-room",
        empty_timeout=600,
        max_participants=50,
        metadata='{"type": "meeting"}',
    )
)

# List rooms
rooms = await api.room.list_rooms(room_proto.ListRoomsRequest())

# Get participants
participants = await api.room.list_participants(
    room_proto.ListParticipantsRequest(room="my-room")
)

# Delete room
await api.room.delete_room(
    room_proto.DeleteRoomRequest(room="my-room")
)
```

## Participant Management

### Get Participants

```typescript
// List all participants
const participants = await roomService.listParticipants('my-room');

// Get specific participant
const participant = await roomService.getParticipant('my-room', 'user-identity');
```

### Update Participant

```typescript
// Update metadata
await roomService.updateParticipant('my-room', 'user-identity', {
  metadata: JSON.stringify({ role: 'moderator' }),
});

// Update permissions
await roomService.updateParticipant('my-room', 'user-identity', {
  permission: {
    canPublish: true,
    canSubscribe: true,
    canPublishData: true,
  },
});

// Mute participant
await roomService.mutePublishedTrack('my-room', 'user-identity', 'track-sid', true);
```

### Remove Participant

```typescript
await roomService.removeParticipant('my-room', 'user-identity');
```

## Track Management

### Subscribe/Unsubscribe

```typescript
// Update subscription
await roomService.updateSubscriptions(
  'my-room',
  'subscriber-identity',
  ['track-sid-1', 'track-sid-2'],  // Track SIDs to subscribe
  true  // subscribe (false to unsubscribe)
);
```

### Mute Tracks

```typescript
// Mute a track
await roomService.mutePublishedTrack(
  'my-room',
  'publisher-identity',
  'track-sid',
  true  // muted
);
```

## Client-Side Room

### JavaScript/TypeScript

```typescript
import { Room, RoomEvent, Track } from 'livekit-client';

const room = new Room({
  adaptiveStream: true,
  dynacast: true,
});

// Event handlers
room.on(RoomEvent.Connected, () => {
  console.log('Connected to room:', room.name);
});

room.on(RoomEvent.ParticipantConnected, (participant) => {
  console.log('Participant joined:', participant.identity);
});

room.on(RoomEvent.ParticipantDisconnected, (participant) => {
  console.log('Participant left:', participant.identity);
});

room.on(RoomEvent.TrackSubscribed, (track, publication, participant) => {
  if (track.kind === Track.Kind.Video) {
    const element = track.attach();
    document.getElementById('videos')?.appendChild(element);
  } else if (track.kind === Track.Kind.Audio) {
    track.attach();
  }
});

room.on(RoomEvent.TrackUnsubscribed, (track) => {
  track.detach();
});

// Connect
await room.connect('wss://your-livekit.com', token);

// Publish tracks
await room.localParticipant.enableCameraAndMicrophone();

// Disconnect
room.disconnect();
```

### Python

```python
from livekit import rtc

room = rtc.Room()

@room.on("participant_connected")
def on_participant_connected(participant):
    print(f"Participant joined: {participant.identity}")

@room.on("participant_disconnected")
def on_participant_disconnected(participant):
    print(f"Participant left: {participant.identity}")

@room.on("track_subscribed")
def on_track_subscribed(track, publication, participant):
    print(f"Track subscribed: {track.kind} from {participant.identity}")

# Connect
await room.connect("wss://your-livekit.com", token)

# Disconnect
await room.disconnect()
```

## Publishing Tracks

```typescript
const room = new Room();
await room.connect(url, token);

// Publish camera and microphone
await room.localParticipant.enableCameraAndMicrophone();

// Publish specific device
await room.localParticipant.setCameraEnabled(true, {
  deviceId: 'specific-camera-id',
  resolution: { width: 1280, height: 720 },
  facingMode: 'user',
});

// Publish screen share
await room.localParticipant.setScreenShareEnabled(true, {
  audio: true,
  preferCurrentTab: true,
});

// Publish custom track
const track = await createLocalVideoTrack({ ... });
await room.localParticipant.publishTrack(track, {
  name: 'custom-video',
  source: Track.Source.Camera,
});

// Unpublish
await room.localParticipant.unpublishTrack(track);
```

## Subscription Control

```typescript
// Disable auto-subscribe
const room = new Room({
  autoSubscribe: false,
});

// Manual subscription
room.on(RoomEvent.TrackPublished, (publication, participant) => {
  if (shouldSubscribe(publication, participant)) {
    publication.setSubscribed(true);
  }
});

// Subscription preferences
publication.setSubscriptionPreferences({
  width: 640,
  height: 480,
  enabled: true,
});
```

## Room Events

| Event | Description |
|-------|-------------|
| Connected | Successfully connected to room |
| Disconnected | Disconnected from room |
| Reconnecting | Attempting to reconnect |
| Reconnected | Successfully reconnected |
| ParticipantConnected | New participant joined |
| ParticipantDisconnected | Participant left |
| TrackPublished | Track was published |
| TrackSubscribed | Subscribed to a track |
| TrackUnsubscribed | Unsubscribed from track |
| TrackMuted | Track was muted |
| TrackUnmuted | Track was unmuted |
| ActiveSpeakersChanged | Speaking participants changed |
| DataReceived | Data message received |

## Metadata

### Room Metadata

```typescript
// Server-side
await roomService.updateRoomMetadata('my-room', JSON.stringify({
  title: 'Team Meeting',
  host: 'user-123',
  startTime: Date.now(),
}));

// Client-side reading
room.on(RoomEvent.RoomMetadataChanged, (metadata) => {
  const data = JSON.parse(metadata);
  console.log('Room updated:', data.title);
});
```

### Participant Metadata

```typescript
// Server-side
await roomService.updateParticipant('my-room', 'user-identity', {
  metadata: JSON.stringify({ role: 'speaker' }),
});

// Client-side update
await room.localParticipant.setMetadata(JSON.stringify({
  displayName: 'John Doe',
  avatar: 'https://...',
}));

// Listen for changes
room.on(RoomEvent.ParticipantMetadataChanged, (metadata, participant) => {
  const data = JSON.parse(metadata);
  console.log(`${participant.identity} updated:`, data);
});
```

## Room Configuration

```typescript
// Advanced room options
const room = new Room({
  adaptiveStream: true,      // Auto-adjust video quality
  dynacast: true,            // Pause video for invisible tracks
  stopLocalTrackOnUnpublish: true,
  videoCaptureDefaults: {
    resolution: { width: 1280, height: 720, frameRate: 30 },
  },
  audioCaptureDefaults: {
    echoCancellation: true,
    noiseSuppression: true,
    autoGainControl: true,
  },
  publishDefaults: {
    videoCodec: 'vp8',
    simulcast: true,
    videoSimulcastLayers: [
      { width: 640, height: 480, quality: 0.75 },
      { width: 320, height: 240, quality: 0.5 },
    ],
  },
});
```

## CLI Commands

```bash
# Create room
lk room create my-room --empty-timeout 600

# List rooms
lk room list

# Join room (for testing)
lk room join my-room --identity test-user

# List participants
lk room participant list my-room

# Remove participant
lk room participant remove my-room user-identity

# Delete room
lk room delete my-room
```

## Complete Example

```typescript
import { RoomServiceClient, AccessToken } from 'livekit-server-sdk';

const apiKey = process.env.LIVEKIT_API_KEY!;
const apiSecret = process.env.LIVEKIT_API_SECRET!;
const livekitUrl = process.env.LIVEKIT_URL!;

const roomService = new RoomServiceClient(livekitUrl, apiKey, apiSecret);

class RoomManager {
  async createMeeting(hostId: string): Promise<{ roomName: string; token: string }> {
    const roomName = `meeting-${Date.now()}`;

    // Create room
    await roomService.createRoom({
      name: roomName,
      emptyTimeout: 1800, // 30 minutes
      maxParticipants: 50,
      metadata: JSON.stringify({
        host: hostId,
        createdAt: Date.now(),
      }),
    });

    // Generate host token
    const token = new AccessToken(apiKey, apiSecret, {
      identity: hostId,
      ttl: '2h',
    });
    token.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: true,
      canSubscribe: true,
      roomAdmin: true, // Host can manage room
    });

    return { roomName, token: token.toJwt() };
  }

  async joinMeeting(roomName: string, userId: string): Promise<string> {
    const token = new AccessToken(apiKey, apiSecret, {
      identity: userId,
      ttl: '2h',
    });
    token.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: true,
      canSubscribe: true,
    });

    return token.toJwt();
  }

  async endMeeting(roomName: string): Promise<void> {
    await roomService.deleteRoom(roomName);
  }

  async kickParticipant(roomName: string, identity: string): Promise<void> {
    await roomService.removeParticipant(roomName, identity);
  }

  async muteParticipant(
    roomName: string,
    identity: string,
    trackSid: string
  ): Promise<void> {
    await roomService.mutePublishedTrack(roomName, identity, trackSid, true);
  }
}

export const roomManager = new RoomManager();
```

## Best Practices

1. **Use meaningful room names**: Easy to debug and manage
2. **Set empty timeout**: Clean up unused rooms
3. **Use metadata**: Store room/participant state
4. **Handle reconnection**: Listen for reconnection events
5. **Implement cleanup**: Delete rooms when done

## Deliverables

For: $ARGUMENTS

Provide:
1. Room creation logic
2. Participant management
3. Track handling
4. Event handling
5. Metadata usage
6. Cleanup procedures
