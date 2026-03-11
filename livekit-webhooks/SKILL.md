---
name: livekit-webhooks
description: Handle LiveKit webhook events for room, participant, track, egress, and ingress notifications
argument-hint: "<webhook requirements>"
allowed-tools: Read, Write, Bash(npm install, pip install), Glob, Grep
---

# LiveKit Webhooks

Handle real-time events from LiveKit: $ARGUMENTS

## Expert Knowledge

You are a LiveKit webhooks specialist with expertise in:
- Webhook event types
- Signature verification
- Event handling patterns
- Integration with backend systems
- Error handling and retries

## Webhook Events

| Event | Trigger |
|-------|---------|
| `room_started` | Room created/first participant joins |
| `room_finished` | Room closed (all left or timeout) |
| `participant_joined` | Participant connected |
| `participant_left` | Participant disconnected |
| `participant_connection_aborted` | Connection failed before join |
| `track_published` | Track published to room |
| `track_unpublished` | Track removed from room |
| `egress_started` | Recording/streaming started |
| `egress_updated` | Egress status changed |
| `egress_ended` | Recording/streaming ended |
| `ingress_started` | External stream connected |
| `ingress_ended` | External stream disconnected |

## Configuration

### LiveKit Cloud

1. Go to project settings in LiveKit Cloud
2. Add webhook URL under "Webhooks"
3. Copy the webhook secret for verification

### Self-Hosted

Set in `livekit.yaml`:

```yaml
webhook:
  urls:
    - https://your-server.com/livekit/webhook
  api_key: your-api-key
```

## Webhook Handler (Express)

```typescript
import express from 'express';
import { WebhookReceiver } from 'livekit-server-sdk';

const app = express();

// Must use raw body for signature verification
app.use('/webhook', express.raw({ type: 'application/webhook+json' }));

const receiver = new WebhookReceiver(
  process.env.LIVEKIT_API_KEY!,
  process.env.LIVEKIT_API_SECRET!
);

app.post('/webhook', async (req, res) => {
  try {
    // Verify signature and parse event
    const event = await receiver.receive(
      req.body,
      req.get('Authorization')
    );

    console.log('Event:', event.event);
    console.log('ID:', event.id);
    console.log('Created At:', event.createdAt);

    // Handle specific events
    switch (event.event) {
      case 'room_started':
        await handleRoomStarted(event.room!);
        break;
      case 'room_finished':
        await handleRoomFinished(event.room!);
        break;
      case 'participant_joined':
        await handleParticipantJoined(event.participant!, event.room!);
        break;
      case 'participant_left':
        await handleParticipantLeft(event.participant!, event.room!);
        break;
      case 'track_published':
        await handleTrackPublished(event.track!, event.participant!);
        break;
      case 'egress_ended':
        await handleEgressEnded(event.egressInfo!);
        break;
      default:
        console.log('Unhandled event:', event.event);
    }

    res.sendStatus(200);
  } catch (error) {
    console.error('Webhook error:', error);
    res.sendStatus(400);
  }
});

app.listen(3000);
```

## Webhook Handler (Python/FastAPI)

```python
from fastapi import FastAPI, Request, HTTPException
from livekit.api import WebhookReceiver
import os

app = FastAPI()

receiver = WebhookReceiver(
    api_key=os.environ["LIVEKIT_API_KEY"],
    api_secret=os.environ["LIVEKIT_API_SECRET"],
)

@app.post("/webhook")
async def handle_webhook(request: Request):
    body = await request.body()
    auth_header = request.headers.get("Authorization")

    try:
        event = receiver.receive(body, auth_header)
    except Exception as e:
        raise HTTPException(400, f"Invalid webhook: {e}")

    print(f"Event: {event.event}")
    print(f"ID: {event.id}")

    if event.event == "room_started":
        await handle_room_started(event.room)
    elif event.event == "room_finished":
        await handle_room_finished(event.room)
    elif event.event == "participant_joined":
        await handle_participant_joined(event.participant, event.room)
    elif event.event == "participant_left":
        await handle_participant_left(event.participant, event.room)
    elif event.event == "track_published":
        await handle_track_published(event.track, event.participant)
    elif event.event == "egress_ended":
        await handle_egress_ended(event.egress_info)

    return {"status": "ok"}
```

## Event Handlers

### Room Events

```typescript
async function handleRoomStarted(room: Room) {
  console.log(`Room started: ${room.name}`);

  // Create room record in database
  await db.rooms.create({
    roomId: room.sid,
    name: room.name,
    metadata: room.metadata,
    startedAt: new Date(),
  });

  // Send notification
  await notifyAdmin(`Room ${room.name} started`);
}

async function handleRoomFinished(room: Room) {
  console.log(`Room finished: ${room.name}`);

  // Update room record
  await db.rooms.update({
    where: { roomId: room.sid },
    data: {
      endedAt: new Date(),
      duration: calculateDuration(room),
    },
  });
}
```

### Participant Events

```typescript
async function handleParticipantJoined(
  participant: ParticipantInfo,
  room: Room
) {
  console.log(`${participant.identity} joined ${room.name}`);

  // Track presence
  await db.presence.create({
    participantId: participant.sid,
    identity: participant.identity,
    roomId: room.sid,
    joinedAt: new Date(),
    metadata: participant.metadata,
  });

  // Real-time update
  await pusher.trigger(`room-${room.name}`, 'participant-joined', {
    identity: participant.identity,
    name: participant.name,
  });
}

async function handleParticipantLeft(
  participant: ParticipantInfo,
  room: Room
) {
  console.log(`${participant.identity} left ${room.name}`);

  // Update presence
  await db.presence.update({
    where: { participantId: participant.sid },
    data: { leftAt: new Date() },
  });
}
```

### Track Events

```typescript
async function handleTrackPublished(
  track: TrackInfo,
  participant: ParticipantInfo
) {
  console.log(`Track published: ${track.type} by ${participant.identity}`);

  // Could trigger recording
  if (track.type === 'AUDIO' && shouldAutoRecord(participant)) {
    await startRecording(participant.roomName, participant.sid);
  }
}
```

### Egress Events

```typescript
async function handleEgressEnded(egress: EgressInfo) {
  console.log(`Egress ended: ${egress.egressId}`);

  if (egress.status === 'EGRESS_COMPLETE') {
    // Get recording URL
    const fileInfo = egress.fileResults?.[0];
    if (fileInfo) {
      await db.recordings.create({
        egressId: egress.egressId,
        roomName: egress.roomName,
        url: fileInfo.location,
        duration: fileInfo.duration,
        size: fileInfo.size,
      });

      // Notify user
      await notifyRecordingReady(egress.roomName, fileInfo.location);
    }
  } else if (egress.status === 'EGRESS_FAILED') {
    console.error(`Egress failed: ${egress.error}`);
    await notifyEgressError(egress.roomName, egress.error);
  }
}
```

## Event Payload Structure

### Room Started/Finished

```typescript
interface RoomEvent {
  event: 'room_started' | 'room_finished';
  id: string;
  createdAt: number;
  room: {
    sid: string;
    name: string;
    emptyTimeout: number;
    maxParticipants: number;
    creationTime: number;
    metadata: string;
    numParticipants: number;
    numPublishers: number;
  };
}
```

### Participant Joined/Left

```typescript
interface ParticipantEvent {
  event: 'participant_joined' | 'participant_left';
  id: string;
  createdAt: number;
  room: Room;
  participant: {
    sid: string;
    identity: string;
    name: string;
    metadata: string;
    joinedAt: number;
    isPublisher: boolean;
  };
}
```

### Track Published/Unpublished

```typescript
interface TrackEvent {
  event: 'track_published' | 'track_unpublished';
  id: string;
  createdAt: number;
  room: Room;
  participant: ParticipantInfo;
  track: {
    sid: string;
    type: 'AUDIO' | 'VIDEO' | 'DATA';
    source: 'CAMERA' | 'MICROPHONE' | 'SCREEN_SHARE' | 'SCREEN_SHARE_AUDIO';
    name: string;
    muted: boolean;
    width?: number;
    height?: number;
  };
}
```

## Retry Handling

LiveKit retries failed webhooks:

```typescript
app.post('/webhook', async (req, res) => {
  const event = await receiver.receive(req.body, req.get('Authorization'));

  // Idempotency: Check if already processed
  const exists = await db.processedEvents.findUnique({
    where: { eventId: event.id },
  });

  if (exists) {
    console.log(`Event ${event.id} already processed`);
    return res.sendStatus(200);
  }

  try {
    await processEvent(event);

    // Mark as processed
    await db.processedEvents.create({
      data: { eventId: event.id, processedAt: new Date() },
    });

    res.sendStatus(200);
  } catch (error) {
    console.error('Processing error:', error);
    // Return 500 to trigger retry
    res.sendStatus(500);
  }
});
```

## Testing Webhooks

### Local Development

```bash
# Use ngrok for local testing
ngrok http 3000

# Update webhook URL in LiveKit settings to:
# https://your-id.ngrok.io/webhook
```

### CLI Testing

```bash
# Trigger test events
lk room create test-room
lk room join test-room --identity test-user
lk room leave test-room
```

## Complete Example

```typescript
import express from 'express';
import { WebhookReceiver, RoomServiceClient } from 'livekit-server-sdk';

const app = express();
app.use('/webhook', express.raw({ type: 'application/webhook+json' }));

const receiver = new WebhookReceiver(
  process.env.LIVEKIT_API_KEY!,
  process.env.LIVEKIT_API_SECRET!
);

const roomService = new RoomServiceClient(
  process.env.LIVEKIT_URL!,
  process.env.LIVEKIT_API_KEY!,
  process.env.LIVEKIT_API_SECRET!
);

class WebhookService {
  async handleRoomStarted(room: any) {
    await db.rooms.upsert({
      where: { sid: room.sid },
      create: {
        sid: room.sid,
        name: room.name,
        startedAt: new Date(room.creationTime * 1000),
        metadata: room.metadata,
      },
      update: {},
    });
  }

  async handleRoomFinished(room: any) {
    await db.rooms.update({
      where: { sid: room.sid },
      data: {
        endedAt: new Date(),
        finalParticipantCount: room.numParticipants,
      },
    });
  }

  async handleParticipantJoined(participant: any, room: any) {
    await db.participantSessions.create({
      data: {
        participantSid: participant.sid,
        identity: participant.identity,
        name: participant.name,
        roomSid: room.sid,
        joinedAt: new Date(participant.joinedAt * 1000),
      },
    });

    // Emit to frontend
    await io.to(room.name).emit('participant:joined', {
      identity: participant.identity,
      name: participant.name,
    });
  }

  async handleParticipantLeft(participant: any, room: any) {
    await db.participantSessions.update({
      where: { participantSid: participant.sid },
      data: { leftAt: new Date() },
    });

    await io.to(room.name).emit('participant:left', {
      identity: participant.identity,
    });
  }

  async handleEgressEnded(egress: any) {
    if (egress.status === 'EGRESS_COMPLETE' && egress.fileResults?.length) {
      const file = egress.fileResults[0];
      await db.recordings.create({
        data: {
          egressId: egress.egressId,
          roomName: egress.roomName,
          fileUrl: file.location,
          duration: file.duration,
          size: file.size,
          createdAt: new Date(),
        },
      });
    }
  }
}

const webhookService = new WebhookService();

app.post('/webhook', async (req, res) => {
  try {
    const event = await receiver.receive(req.body, req.get('Authorization'));

    // Idempotency check
    if (await isEventProcessed(event.id)) {
      return res.sendStatus(200);
    }

    switch (event.event) {
      case 'room_started':
        await webhookService.handleRoomStarted(event.room);
        break;
      case 'room_finished':
        await webhookService.handleRoomFinished(event.room);
        break;
      case 'participant_joined':
        await webhookService.handleParticipantJoined(event.participant, event.room);
        break;
      case 'participant_left':
        await webhookService.handleParticipantLeft(event.participant, event.room);
        break;
      case 'egress_ended':
        await webhookService.handleEgressEnded(event.egressInfo);
        break;
    }

    await markEventProcessed(event.id);
    res.sendStatus(200);
  } catch (error) {
    console.error('Webhook error:', error);
    res.sendStatus(400);
  }
});

app.listen(3000);
```

## Best Practices

1. **Verify signatures**: Always validate webhook authenticity
2. **Implement idempotency**: Handle duplicate events gracefully
3. **Respond quickly**: Return 200 fast, process async
4. **Handle errors**: Return 500 for retriable failures
5. **Log events**: Track all webhook activity

## Deliverables

For: $ARGUMENTS

Provide:
1. Webhook endpoint setup
2. Signature verification
3. Event handlers for required events
4. Database integration
5. Error handling
6. Idempotency handling
