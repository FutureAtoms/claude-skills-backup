---
name: ui-ux-media-picker-design
description: Design media picker and gallery interfaces including photo selection, camera capture, cropping, and upload progress
argument-hint: "<feature needing media picker>"
allowed-tools: Read, Glob, Grep
---

# Media Picker & Gallery Design

Design media picker and gallery interfaces for: $ARGUMENTS

## Expert Knowledge

You are a media picker specialist with expertise in:
- Photo and video selection interfaces
- Camera capture integration
- Image cropping and editing
- Gallery and grid layouts
- File upload progress UX
- Permission handling for media
- iOS PHPicker and Android Photo Picker
- Multi-select and batch operations

## Media Picker Principles

### 1. Media Picker Types

**Picker Options**:
```
┌─────────────────────────────────────────────────────┐
│                MEDIA PICKER TYPES                   │
├─────────────────────────────────────────────────────┤
│                                                     │
│  SYSTEM PICKER (Recommended)                        │
│  ├── iOS: PHPicker (iOS 14+)                       │
│  ├── Android: Photo Picker (Android 13+)           │
│  ├── No permission required for selection          │
│  └── Limited customization                         │
│                                                     │
│  CUSTOM PICKER                                      │
│  ├── Full library access (requires permission)     │
│  ├── Custom UI and features                        │
│  ├── More complex implementation                   │
│  └── Better for advanced features                  │
│                                                     │
│  CAMERA CAPTURE                                     │
│  ├── Direct camera access                          │
│  ├── Photo and video recording                     │
│  ├── Requires camera permission                    │
│  └── Custom camera UI optional                     │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Picker Configuration**:
```typescript
interface MediaPickerConfig {
  // Media types
  mediaTypes: ('image' | 'video' | 'livePhoto')[];

  // Selection
  selectionLimit: number;        // 0 = unlimited
  selectionOrder: boolean;       // Show selection order

  // Quality
  quality: 'original' | 'high' | 'medium' | 'low';
  maxFileSize?: number;          // bytes
  maxDimensions?: { width: number; height: number };

  // Editing
  allowsEditing: boolean;
  cropAspectRatio?: { width: number; height: number };

  // Camera
  cameraEnabled: boolean;
  cameraPosition: 'front' | 'back' | 'both';

  // Presentation
  presentationStyle: 'fullScreen' | 'sheet' | 'popover';
}
```

### 2. Photo Picker UI

**Source Selection**:
```
Source Action Sheet:
┌─────────────────────────────────────┐
│                                     │
│  Add Photo                          │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ 📷 Take Photo               │    │
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ 🖼️ Choose from Library      │    │
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ 📁 Choose File              │    │
│  └─────────────────────────────┘    │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ Cancel                      │    │
│  └─────────────────────────────┘    │
│                                     │
└─────────────────────────────────────┘
```

**Photo Grid (Custom Picker)**:
```
┌─────────────────────────────────────┐
│  Select Photos          [Cancel]    │
├─────────────────────────────────────┤
│  Albums ▼                           │
│  ┌──────────────────────────────┐   │
│  │ 🔍 Search photos...          │   │
│  └──────────────────────────────┘   │
├─────────────────────────────────────┤
│                                     │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │ 📷│ │[1]│ │   │ │   │          │
│  │   │ │ ✓ │ │   │ │   │          │
│  └───┘ └───┘ └───┘ └───┘          │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │[2]│ │   │ │   │ │🎬 │          │
│  │ ✓ │ │   │ │   │ │0:15│         │
│  └───┘ └───┘ └───┘ └───┘          │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │   │ │   │ │[3]│ │   │          │
│  │   │ │   │ │ ✓ │ │   │          │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
├─────────────────────────────────────┤
│  3 selected                 [Done]  │
└─────────────────────────────────────┘

Grid Specs:
├── Columns: 3-4 (based on screen width)
├── Spacing: 2-4dp between items
├── Aspect ratio: 1:1 (square thumbnails)
├── Selection indicator: Numbered circle
├── Video badge: Duration overlay
└── Live Photo badge: Bouncing circles icon
```

### 3. Multi-Select Pattern

**Selection States**:
```
Unselected:
┌─────────────────┐
│                 │
│     [Image]     │
│                 │
│              ○  │  ← Empty circle
└─────────────────┘

Selected:
┌─────────────────┐
│                 │
│     [Image]     │
│                 │
│              ① │  ← Numbered, filled
└─────────────────┘  (Blue background)

Selection Order (Multi):
┌───┐ ┌───┐ ┌───┐
│ ① │ │ ② │ │ ③ │
└───┘ └───┘ └───┘
(Shows order of selection)

At Limit:
┌─────────────────┐
│                 │
│     [Image]     │  Dimmed
│   (dimmed)      │  Can't select more
│              ○  │
└─────────────────┘
```

**Selection Bar**:
```typescript
const selectionConfig = {
  // Selection feedback
  onSelect: {
    haptic: 'selection',
    animation: 'scale',  // Brief scale effect
    showNumber: true,    // Show selection order
  },

  // Limits
  maxSelection: 10,
  showLimitWarning: true,
  limitMessage: "Maximum {max} photos",

  // Actions
  actions: {
    done: { label: "Done", enabled: selectionCount > 0 },
    cancel: { label: "Cancel" },
    clear: { label: "Clear", enabled: selectionCount > 0 },
  },
};
```

### 4. Camera Capture

**Camera UI**:
```
Camera Capture Screen:
┌─────────────────────────────────────┐
│  ✕                    ⚡ [HDR] 🔄  │
│                                     │
│                                     │
│                                     │
│        ┌─────────────────┐          │
│        │                 │          │
│        │                 │          │
│        │   Viewfinder    │          │
│        │                 │          │
│        │                 │          │
│        └─────────────────┘          │
│                                     │
│                                     │
│  ┌────┐               ┌────┐       │
│  │Last│     ( ◉ )     │Flip│       │
│  │Pic │    Capture     │Cam │       │
│  └────┘               └────┘       │
│                                     │
│  Photo  ●  Video  ○                │
└─────────────────────────────────────┘

Controls:
├── Close button (×)
├── Flash toggle (⚡)
├── HDR toggle
├── Camera flip (front/back)
├── Capture button (shutter)
├── Last capture preview
├── Photo/Video mode switch
└── Optional: Timer, filters
```

**Capture Flow**:
```typescript
interface CaptureConfig {
  mode: 'photo' | 'video' | 'both';

  photo: {
    flash: 'auto' | 'on' | 'off';
    hdr: boolean;
    timer: 0 | 3 | 10;
    aspectRatio: '4:3' | '16:9' | '1:1';
  };

  video: {
    maxDuration: number;      // seconds
    quality: '720p' | '1080p' | '4k';
    flash: 'auto' | 'on' | 'off';
  };

  // After capture
  review: {
    showPreview: boolean;
    allowRetake: boolean;
    allowEdit: boolean;
  };
}
```

### 5. Image Cropping

**Crop UI**:
```
Crop Screen:
┌─────────────────────────────────────┐
│  Cancel              Crop    [Done] │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────┐    │
│  │ ╭───────────────────────╮   │    │
│  │ │                       │   │    │
│  │ │                       │   │    │
│  │ │    Crop Area          │   │    │
│  │ │                       │   │    │
│  │ │                       │   │    │
│  │ ╰───────────────────────╯   │    │
│  └─────────────────────────────┘    │
│                                     │
│  Aspect Ratio:                      │
│  [Free] [1:1] [4:3] [16:9] [Custom] │
│                                     │
│  ↻ Rotate    🔍 Zoom               │
│                                     │
└─────────────────────────────────────┘

Interactions:
├── Pinch to zoom
├── Drag to pan
├── Drag corners to resize (free crop)
├── Tap aspect ratio to change
├── Rotate button or two-finger twist
└── Reset double-tap
```

**Crop Configuration**:
```typescript
interface CropConfig {
  aspectRatios: {
    id: string;
    label: string;
    ratio?: { width: number; height: number };  // undefined = free
  }[];

  defaultAspectRatio: string;
  lockAspectRatio: boolean;

  allowRotation: boolean;
  rotationSteps: number;  // 90, 45, or free

  allowFlip: boolean;

  minCropSize: { width: number; height: number };
  maxZoom: number;

  showGrid: boolean;
  gridType: 'rule_of_thirds' | 'square' | 'none';
}

const profilePhotoCrop: CropConfig = {
  aspectRatios: [
    { id: 'square', label: '1:1', ratio: { width: 1, height: 1 } },
  ],
  defaultAspectRatio: 'square',
  lockAspectRatio: true,
  allowRotation: true,
  rotationSteps: 90,
  allowFlip: true,
  minCropSize: { width: 100, height: 100 },
  maxZoom: 5,
  showGrid: true,
  gridType: 'rule_of_thirds',
};
```

### 6. Upload Progress

**Upload States**:
```
Preparing:
┌─────────────────────────────────────┐
│  ┌─────┐                            │
│  │[Img]│  Preparing...              │
│  │     │  Processing image          │
│  └─────┘                            │
└─────────────────────────────────────┘

Uploading:
┌─────────────────────────────────────┐
│  ┌─────┐                            │
│  │[Img]│  Uploading...              │
│  │     │  ████████░░░░░░  67%      │
│  └─────┘  23 MB / 45 MB   [✕]      │
└─────────────────────────────────────┘

Complete:
┌─────────────────────────────────────┐
│  ┌─────┐                            │
│  │[Img]│  ✓ Uploaded                │
│  │  ✓  │                            │
│  └─────┘                            │
└─────────────────────────────────────┘

Failed:
┌─────────────────────────────────────┐
│  ┌─────┐                            │
│  │[Img]│  ⚠️ Upload failed          │
│  │  ⚠️ │  [Retry]  [Remove]         │
│  └─────┘                            │
└─────────────────────────────────────┘
```

**Batch Upload**:
```
Multiple Uploads:
┌─────────────────────────────────────┐
│  Uploading 3 photos...              │
│  ████████████░░░░░░░░░  2/3        │
├─────────────────────────────────────┤
│  ┌───┐ ✓  photo1.jpg               │
│  └───┘                              │
│  ┌───┐ ████░░  photo2.jpg          │
│  └───┘  45%                         │
│  ┌───┐ ···  photo3.jpg  (waiting)  │
│  └───┘                              │
├─────────────────────────────────────┤
│  [Cancel All]                       │
└─────────────────────────────────────┘
```

### 7. Gallery Display

**Gallery Grid**:
```
Photo Gallery:
┌─────────────────────────────────────┐
│  My Photos                   [Edit] │
├─────────────────────────────────────┤
│                                     │
│  Today                              │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │   │ │   │ │   │ │   │          │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
│  Yesterday                          │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │   │ │   │ │   │ │   │          │
│  └───┘ └───┘ └───┘ └───┘          │
│  ┌───┐ ┌───┐                       │
│  │   │ │   │                       │
│  └───┘ └───┘                       │
│                                     │
│  Last Week                          │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │   │ │   │ │   │ │   │          │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
└─────────────────────────────────────┘
```

**Full-Screen Viewer**:
```
Photo Viewer:
┌─────────────────────────────────────┐
│  ✕                    ⋮            │
│                                     │
│                                     │
│                                     │
│         [Full Image]                │
│                                     │
│                                     │
│                                     │
│                                     │
├─────────────────────────────────────┤
│  ❤️ 12   💬 3        🔗 Share      │
│  Jan 15, 2026 • 2.3 MB             │
└─────────────────────────────────────┘

Gestures:
├── Swipe left/right: Navigate
├── Pinch: Zoom
├── Double tap: Zoom toggle
├── Swipe down: Dismiss
├── Tap: Toggle controls
└── Long press: Quick actions
```

### 8. Permission Handling

**Permission Flow**:
```
Pre-Permission:
┌─────────────────────────────────────┐
│                                     │
│            [🖼️]                     │
│                                     │
│     Access Your Photos              │
│                                     │
│   To add a profile picture, we      │
│   need access to your photo library.│
│                                     │
│   ┌─────────────────────────────┐   │
│   │   Continue                  │   │
│   └─────────────────────────────┘   │
│                                     │
│        Not Now                      │
│                                     │
└─────────────────────────────────────┘

Limited Access (iOS 14+):
┌─────────────────────────────────────┐
│  Limited Access                     │
│                                     │
│  You've given access to 12 photos.  │
│                                     │
│  [Select More Photos]               │
│  [Allow Access to All]              │
│                                     │
└─────────────────────────────────────┘
```

### 9. Platform-Specific Patterns

**iOS Implementation**:
```swift
// PHPicker (iOS 14+) - Recommended
var config = PHPickerConfiguration()
config.selectionLimit = 5
config.filter = .images

let picker = PHPickerViewController(configuration: config)
picker.delegate = self
present(picker, animated: true)

// Benefits:
// - No permission required
// - System UI
// - Privacy-preserving
```

**Android Implementation**:
```kotlin
// Photo Picker (Android 13+)
val pickMedia = registerForActivityResult(
    ActivityResultContracts.PickVisualMedia()
) { uri ->
    if (uri != null) {
        // Handle selected media
    }
}

// Launch picker
pickMedia.launch(
    PickVisualMediaRequest(
        ActivityResultContracts.PickVisualMedia.ImageOnly
    )
)

// Benefits:
// - No permission required for selection
// - System UI
// - Backported to older Android versions
```

### 10. Accessibility

**Media Picker Accessibility**:
```
Screen Reader:
├── "Photo, January 15, 2026"
├── "Video, 15 seconds, December 10"
├── "Selected, Photo 1 of 3"
├── "Double tap to select"
└── "Selected 3 of maximum 10"

Considerations:
├── Describe image content if available
├── Announce selection state
├── Announce limits and progress
├── Clear navigation instructions
└── Keyboard/switch navigation support
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Picker Type**: System vs custom recommendation
2. **Source Selection**: Camera, library, files
3. **Photo Grid**: Layout, selection states
4. **Multi-Select**: Behavior, limits, feedback
5. **Camera Integration**: Capture UI, settings
6. **Crop/Edit**: Aspect ratios, tools
7. **Upload Progress**: States, batch handling
8. **Gallery Display**: Grid, viewer, gestures
9. **Permissions**: Flow, limited access handling
10. **Platform Code**: iOS and Android implementations
