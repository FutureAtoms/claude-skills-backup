---
name: livekit-react-native
description: Set up LiveKit React Native SDK for audio/video rooms with native WebRTC, tracks, and participant management
argument-hint: "<app requirements or feature>"
allowed-tools: Read, Write, Bash(npm install, yarn add, npx), Glob, Grep
---

# LiveKit React Native SDK

Implement real-time audio/video in React Native: $ARGUMENTS

## Expert Knowledge

You are a LiveKit React Native specialist with expertise in:
- React Native WebRTC integration
- Native module configuration (iOS/Android)
- Audio session management
- Track rendering and lifecycle
- Expo vs bare React Native setup

## Installation

### Bare React Native

```bash
npm install @livekit/react-native @livekit/react-native-webrtc livekit-client
# or
yarn add @livekit/react-native @livekit/react-native-webrtc livekit-client

# iOS
cd ios && pod install
```

### Expo (Development Build Required)

```bash
npm install @livekit/react-native @livekit/react-native-expo-plugin @livekit/react-native-webrtc @config-plugins/react-native-webrtc livekit-client
```

**Note:** LiveKit is NOT compatible with Expo Go. Use `expo-dev-client`.

## Configuration

### Bare React Native - iOS

Add to `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access for video calls</string>
<key>NSMicrophoneUsageDescription</key>
<string>Microphone access for voice calls</string>
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
    <string>voip</string>
</array>
```

### Bare React Native - Android

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.INTERNET" />
```

### Expo Configuration

Add to `app.json`:

```json
{
  "expo": {
    "plugins": [
      "@livekit/react-native-expo-plugin",
      "@config-plugins/react-native-webrtc"
    ],
    "ios": {
      "infoPlist": {
        "NSCameraUsageDescription": "Camera for video calls",
        "NSMicrophoneUsageDescription": "Microphone for voice calls",
        "UIBackgroundModes": ["audio", "voip"]
      }
    }
  }
}
```

## Initialize SDK

```tsx
// App.tsx or index.js
import { registerGlobals } from '@livekit/react-native';

// Call this before any LiveKit usage
registerGlobals();
```

## Audio Session Management

```tsx
import { AudioSession } from '@livekit/react-native';
import { useEffect } from 'react';

function App() {
  useEffect(() => {
    // Start audio session before connecting
    const startAudio = async () => {
      await AudioSession.startAudioSession();
    };
    startAudio();

    return () => {
      // Stop when app unmounts
      AudioSession.stopAudioSession();
    };
  }, []);

  return <RoomScreen />;
}
```

## Basic Room Implementation

```tsx
import React, { useEffect, useState } from 'react';
import { View, StyleSheet } from 'react-native';
import {
  LiveKitRoom,
  useTracks,
  VideoTrack,
  isTrackReference,
} from '@livekit/react-native';
import { Track } from 'livekit-client';

interface RoomScreenProps {
  serverUrl: string;
  token: string;
}

export function RoomScreen({ serverUrl, token }: RoomScreenProps) {
  return (
    <LiveKitRoom
      serverUrl={serverUrl}
      token={token}
      connect={true}
      audio={true}
      video={true}
      onConnected={() => console.log('Connected to room')}
      onDisconnected={() => console.log('Disconnected from room')}
      onError={(error) => console.error('Room error:', error)}
    >
      <RoomView />
    </LiveKitRoom>
  );
}

function RoomView() {
  const tracks = useTracks([Track.Source.Camera, Track.Source.ScreenShare]);

  return (
    <View style={styles.container}>
      {tracks.map((trackRef) =>
        isTrackReference(trackRef) && trackRef.publication?.track ? (
          <VideoTrack
            key={trackRef.participant.sid + trackRef.source}
            trackRef={trackRef}
            style={styles.video}
          />
        ) : null
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    flexDirection: 'row',
    flexWrap: 'wrap',
  },
  video: {
    width: '50%',
    aspectRatio: 16 / 9,
  },
});
```

## Hooks Reference

### useRoom

```tsx
import { useRoom } from '@livekit/react-native';

function RoomInfo() {
  const room = useRoom();

  return (
    <View>
      <Text>Room: {room?.name}</Text>
      <Text>State: {room?.state}</Text>
      <Text>Participants: {room?.numParticipants}</Text>
    </View>
  );
}
```

### useParticipants

```tsx
import { useParticipants } from '@livekit/react-native';

function ParticipantList() {
  const participants = useParticipants();

  return (
    <FlatList
      data={participants}
      keyExtractor={(p) => p.sid}
      renderItem={({ item }) => (
        <Text>{item.identity}</Text>
      )}
    />
  );
}
```

### useLocalParticipant

```tsx
import { useLocalParticipant } from '@livekit/react-native';

function LocalControls() {
  const { localParticipant, isMicrophoneEnabled, isCameraEnabled } =
    useLocalParticipant();

  const toggleMicrophone = async () => {
    await localParticipant?.setMicrophoneEnabled(!isMicrophoneEnabled);
  };

  const toggleCamera = async () => {
    await localParticipant?.setCameraEnabled(!isCameraEnabled);
  };

  return (
    <View style={styles.controls}>
      <TouchableOpacity onPress={toggleMicrophone}>
        <Ionicons
          name={isMicrophoneEnabled ? 'mic' : 'mic-off'}
          size={24}
        />
      </TouchableOpacity>
      <TouchableOpacity onPress={toggleCamera}>
        <Ionicons
          name={isCameraEnabled ? 'videocam' : 'videocam-off'}
          size={24}
        />
      </TouchableOpacity>
    </View>
  );
}
```

### useRemoteParticipant

```tsx
import { useRemoteParticipant } from '@livekit/react-native';

function RemoteUser({ identity }: { identity: string }) {
  const participant = useRemoteParticipant(identity);

  if (!participant) return null;

  return (
    <View>
      <Text>{participant.identity}</Text>
      <Text>Speaking: {participant.isSpeaking ? 'Yes' : 'No'}</Text>
    </View>
  );
}
```

### useTracks

```tsx
import { useTracks, isTrackReference, TrackReferenceOrPlaceholder } from '@livekit/react-native';
import { Track } from 'livekit-client';

function VideoGrid() {
  // Get specific track sources
  const cameraTracks = useTracks([Track.Source.Camera]);
  const screenTracks = useTracks([Track.Source.ScreenShare]);

  // Get all video tracks
  const allVideoTracks = useTracks([
    Track.Source.Camera,
    Track.Source.ScreenShare,
  ]);

  return (
    <View style={styles.grid}>
      {allVideoTracks.map((trackRef) => (
        <TrackTile key={getTrackKey(trackRef)} trackRef={trackRef} />
      ))}
    </View>
  );
}

function getTrackKey(trackRef: TrackReferenceOrPlaceholder): string {
  if (isTrackReference(trackRef)) {
    return `${trackRef.participant.sid}-${trackRef.source}`;
  }
  return `${trackRef.participant.sid}-${trackRef.source}-placeholder`;
}
```

## Audio-Only Room

```tsx
function AudioRoom({ serverUrl, token }: RoomScreenProps) {
  return (
    <LiveKitRoom
      serverUrl={serverUrl}
      token={token}
      connect={true}
      audio={true}
      video={false} // Disable video
    >
      <AudioParticipants />
    </LiveKitRoom>
  );
}

function AudioParticipants() {
  const participants = useParticipants();

  return (
    <View style={styles.audioGrid}>
      {participants.map((p) => (
        <View key={p.sid} style={styles.audioTile}>
          <View style={[
            styles.speakingIndicator,
            p.isSpeaking && styles.speaking
          ]} />
          <Text>{p.identity}</Text>
        </View>
      ))}
    </View>
  );
}
```

## Screen Sharing

```tsx
function ScreenShareButton() {
  const { localParticipant } = useLocalParticipant();
  const [isSharing, setIsSharing] = useState(false);

  const toggleScreenShare = async () => {
    try {
      await localParticipant?.setScreenShareEnabled(!isSharing);
      setIsSharing(!isSharing);
    } catch (error) {
      console.error('Screen share error:', error);
    }
  };

  return (
    <TouchableOpacity onPress={toggleScreenShare}>
      <Ionicons
        name={isSharing ? 'stop-circle' : 'share'}
        size={24}
      />
    </TouchableOpacity>
  );
}
```

## Connection State Handling

```tsx
import { useConnectionState } from '@livekit/react-native';
import { ConnectionState } from 'livekit-client';

function ConnectionStatus() {
  const connectionState = useConnectionState();

  const getStatusColor = () => {
    switch (connectionState) {
      case ConnectionState.Connected:
        return '#22c55e';
      case ConnectionState.Connecting:
      case ConnectionState.Reconnecting:
        return '#f59e0b';
      case ConnectionState.Disconnected:
        return '#ef4444';
      default:
        return '#6b7280';
    }
  };

  return (
    <View style={[styles.status, { backgroundColor: getStatusColor() }]}>
      <Text style={styles.statusText}>{connectionState}</Text>
    </View>
  );
}
```

## Complete Room Component

```tsx
import React from 'react';
import { View, StyleSheet, SafeAreaView } from 'react-native';
import {
  LiveKitRoom,
  useTracks,
  useLocalParticipant,
  useConnectionState,
  VideoTrack,
  isTrackReference,
} from '@livekit/react-native';
import { Track, ConnectionState } from 'livekit-client';

interface VideoRoomProps {
  serverUrl: string;
  token: string;
  onLeave: () => void;
}

export function VideoRoom({ serverUrl, token, onLeave }: VideoRoomProps) {
  return (
    <LiveKitRoom
      serverUrl={serverUrl}
      token={token}
      connect={true}
      audio={true}
      video={true}
      onDisconnected={onLeave}
    >
      <SafeAreaView style={styles.container}>
        <VideoGrid />
        <ControlBar onLeave={onLeave} />
      </SafeAreaView>
    </LiveKitRoom>
  );
}

function VideoGrid() {
  const tracks = useTracks([Track.Source.Camera, Track.Source.ScreenShare]);

  return (
    <View style={styles.videoGrid}>
      {tracks.map((trackRef) =>
        isTrackReference(trackRef) ? (
          <VideoTrack
            key={`${trackRef.participant.sid}-${trackRef.source}`}
            trackRef={trackRef}
            style={styles.videoTile}
          />
        ) : null
      )}
    </View>
  );
}

function ControlBar({ onLeave }: { onLeave: () => void }) {
  const { localParticipant, isMicrophoneEnabled, isCameraEnabled } =
    useLocalParticipant();
  const connectionState = useConnectionState();

  const isConnected = connectionState === ConnectionState.Connected;

  return (
    <View style={styles.controlBar}>
      <TouchableOpacity
        style={[styles.controlButton, !isMicrophoneEnabled && styles.disabled]}
        onPress={() => localParticipant?.setMicrophoneEnabled(!isMicrophoneEnabled)}
        disabled={!isConnected}
      >
        <Ionicons
          name={isMicrophoneEnabled ? 'mic' : 'mic-off'}
          size={24}
          color="white"
        />
      </TouchableOpacity>

      <TouchableOpacity
        style={[styles.controlButton, !isCameraEnabled && styles.disabled]}
        onPress={() => localParticipant?.setCameraEnabled(!isCameraEnabled)}
        disabled={!isConnected}
      >
        <Ionicons
          name={isCameraEnabled ? 'videocam' : 'videocam-off'}
          size={24}
          color="white"
        />
      </TouchableOpacity>

      <TouchableOpacity
        style={[styles.controlButton, styles.leaveButton]}
        onPress={onLeave}
      >
        <Ionicons name="call" size={24} color="white" />
      </TouchableOpacity>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#1a1a1a',
  },
  videoGrid: {
    flex: 1,
    flexDirection: 'row',
    flexWrap: 'wrap',
  },
  videoTile: {
    width: '50%',
    aspectRatio: 16 / 9,
  },
  controlBar: {
    flexDirection: 'row',
    justifyContent: 'center',
    alignItems: 'center',
    paddingVertical: 16,
    gap: 16,
  },
  controlButton: {
    width: 56,
    height: 56,
    borderRadius: 28,
    backgroundColor: '#374151',
    justifyContent: 'center',
    alignItems: 'center',
  },
  disabled: {
    backgroundColor: '#ef4444',
  },
  leaveButton: {
    backgroundColor: '#ef4444',
    transform: [{ rotate: '135deg' }],
  },
});
```

## Best Practices

1. **Call `registerGlobals()` early**: Before any LiveKit imports
2. **Manage audio session**: Start before connecting, stop on unmount
3. **Handle permissions**: Request camera/microphone before connecting
4. **Use connection state**: Show loading/reconnecting UI
5. **Clean up on unmount**: Disconnect from room properly

## Deliverables

For: $ARGUMENTS

Provide:
1. SDK installation and configuration
2. Permission setup (iOS/Android)
3. Room connection component
4. Track rendering logic
5. Control UI (mute/camera/leave)
6. Connection state handling
