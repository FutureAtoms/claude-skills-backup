---
name: ui-ux-react-native-performance
description: Design performance-optimized React Native UI with 60fps rendering, memory management, native driver animations, list virtualization, and platform-specific tuning
argument-hint: "[component or feature to optimize]"
allowed-tools:
  - Read
  - Glob
  - Grep
---

# React Native Performance Design

Design performance-optimized UI for: $ARGUMENTS

## Expert Knowledge

You are a React Native performance specialist with expertise in:
- 60fps rendering and animation optimization
- Memory management and leak prevention
- Native driver animations with Reanimated
- List virtualization and lazy loading
- JavaScript thread optimization
- Bridge and JSI performance
- Hermes engine optimization
- Platform-specific performance tuning

## Performance Design Principles

### 1. Performance Targets

**Core Metrics**:
```
┌─────────────────────────────────────────────────────┐
│              PERFORMANCE TARGETS                    │
├─────────────────────────────────────────────────────┤
│                                                     │
│  FRAME RATE                                         │
│  ├── Target: 60fps (16.67ms per frame)             │
│  ├── Minimum: 30fps for complex animations         │
│  └── Animation: Always use native driver           │
│                                                     │
│  RESPONSE TIME                                      │
│  ├── Touch response: <100ms                        │
│  ├── Screen transition: <300ms                     │
│  ├── List scroll: Instant (no jank)                │
│  └── Input feedback: <50ms                         │
│                                                     │
│  MEMORY                                             │
│  ├── App memory: <200MB typical                    │
│  ├── Image cache: <100MB                           │
│  └── No memory leaks over time                     │
│                                                     │
│  STARTUP                                            │
│  ├── Cold start: <2 seconds                        │
│  ├── Warm start: <500ms                            │
│  └── TTI (Time to Interactive): <3 seconds         │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 2. Animation Performance

**Native Driver Animations**:
```typescript
// ✅ GOOD: Native driver (runs on UI thread)
Animated.timing(opacity, {
  toValue: 1,
  duration: 300,
  useNativeDriver: true,  // CRITICAL
}).start();

// ❌ BAD: JS driver (runs on JS thread, causes jank)
Animated.timing(width, {
  toValue: 200,
  duration: 300,
  useNativeDriver: false,  // Avoid when possible
}).start();

// Native driver supports:
✓ transform (translateX, translateY, scale, rotate)
✓ opacity
✗ width, height, margin, padding (use transform instead)
✗ backgroundColor (use opacity overlay)
```

**Reanimated 3 Patterns**:
```typescript
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withSpring,
  withTiming,
} from 'react-native-reanimated';

// ✅ Worklet-based animation (UI thread)
const MyComponent = () => {
  const scale = useSharedValue(1);

  const animatedStyle = useAnimatedStyle(() => ({
    transform: [{ scale: scale.value }],
  }));

  const onPress = () => {
    scale.value = withSpring(1.2, {
      damping: 15,
      stiffness: 100,
    });
  };

  return (
    <Animated.View style={animatedStyle}>
      <Pressable onPress={onPress}>...</Pressable>
    </Animated.View>
  );
};
```

**Animation Guidelines**:
```
DO:
├── Use native driver for transform/opacity
├── Use Reanimated for complex gestures
├── Batch animation updates
├── Use spring for natural feel
└── Profile with Perf Monitor

DON'T:
├── Animate layout properties (width, height)
├── Run JS code during animations
├── Use setTimeout for animation timing
├── Chain many sequential animations
└── Animate while scrolling
```

### 3. List Performance

**FlatList Optimization**:
```typescript
<FlatList
  data={data}
  renderItem={renderItem}
  keyExtractor={(item) => item.id}

  // ✅ Critical performance props
  removeClippedSubviews={true}
  maxToRenderPerBatch={10}
  windowSize={5}
  initialNumToRender={10}
  updateCellsBatchingPeriod={50}

  // ✅ Memory optimization
  getItemLayout={(data, index) => ({
    length: ITEM_HEIGHT,
    offset: ITEM_HEIGHT * index,
    index,
  })}

  // ✅ Prevent unnecessary re-renders
  extraData={selectedId}
/>
```

**FlashList for Large Lists**:
```typescript
import { FlashList } from "@shopify/flash-list";

<FlashList
  data={data}
  renderItem={renderItem}
  estimatedItemSize={80}  // Required for FlashList
  drawDistance={500}      // Pre-render buffer
/>

// FlashList benefits:
// ├── 5x faster than FlatList
// ├── Better memory management
// ├── Consistent 60fps
// └── Built-in recycling
```

**Virtualization Best Practices**:
```
Chat Message List:
├── Use inverted FlatList for chat
├── Keep message components pure
├── Memoize renderItem
├── Use getItemLayout for fixed heights
└── Lazy load images in messages

const renderItem = useCallback(({ item }) => (
  <MessageItem message={item} />
), []);

const MessageItem = React.memo(({ message }) => {
  // Render message
});
```

### 4. Render Optimization

**Prevent Unnecessary Re-renders**:
```typescript
// ✅ Memoize components
const ExpensiveComponent = React.memo(({ data }) => {
  return <View>...</View>;
}, (prevProps, nextProps) => {
  // Custom comparison
  return prevProps.data.id === nextProps.data.id;
});

// ✅ Memoize callbacks
const handlePress = useCallback(() => {
  doSomething(id);
}, [id]);

// ✅ Memoize computed values
const sortedData = useMemo(() => {
  return data.sort((a, b) => a.name.localeCompare(b.name));
}, [data]);

// ✅ Split context to prevent cascading re-renders
const UserNameContext = createContext();
const UserAvatarContext = createContext();
```

**Component Structure**:
```
Optimal Component Hierarchy:
├── Screen (minimal state)
│   ├── Header (memoized)
│   ├── Content (virtualized if list)
│   │   ├── Item (React.memo)
│   │   └── Item (React.memo)
│   └── Footer (memoized)

State Management:
├── Keep state close to where it's used
├── Lift state only when necessary
├── Use context sparingly (causes re-renders)
└── Consider Zustand/Jotai for complex state
```

### 5. Image Performance

**Image Optimization**:
```typescript
import FastImage from 'react-native-fast-image';

// ✅ Use FastImage for caching and performance
<FastImage
  source={{
    uri: imageUrl,
    priority: FastImage.priority.normal,
    cache: FastImage.cacheControl.immutable,
  }}
  resizeMode={FastImage.resizeMode.cover}
  style={styles.image}
/>

// Image loading states
<FastImage
  onLoadStart={() => setLoading(true)}
  onLoad={() => setLoading(false)}
  onError={() => setError(true)}
/>
```

**Image Guidelines**:
```
Size Optimization:
├── Serve appropriately sized images
├── Use WebP format when possible
├── Implement progressive loading
├── Cache aggressively
└── Lazy load below-fold images

Memory Management:
├── Limit concurrent image loads
├── Clear cache when memory pressure
├── Use thumbnail for list items
├── Full resolution on detail view
└── Recycle image views in lists
```

### 6. Memory Management

**Memory Leak Prevention**:
```typescript
// ✅ Clean up subscriptions
useEffect(() => {
  const subscription = eventEmitter.addListener('event', handler);

  return () => {
    subscription.remove();  // CRITICAL: Clean up
  };
}, []);

// ✅ Clean up timers
useEffect(() => {
  const timer = setTimeout(doSomething, 1000);

  return () => {
    clearTimeout(timer);  // CRITICAL: Clean up
  };
}, []);

// ✅ Clean up animations
useEffect(() => {
  const animation = Animated.timing(value, config);
  animation.start();

  return () => {
    animation.stop();  // CRITICAL: Stop animation
  };
}, []);
```

**Memory Monitoring**:
```
Warning Signs:
├── Memory increases over time
├── Slow performance after extended use
├── App crashes on low-end devices
├── Images not releasing memory
└── Listeners accumulating

Debug Tools:
├── Flipper Memory plugin
├── Xcode Instruments
├── Android Profiler
├── Performance Monitor in app
└── Heap snapshots
```

### 7. JavaScript Thread Optimization

**Offload Heavy Work**:
```typescript
// ✅ Use InteractionManager for deferred work
InteractionManager.runAfterInteractions(() => {
  // Heavy computation after animations complete
  processLargeDataSet();
});

// ✅ Use requestIdleCallback pattern
const processInChunks = async (items: Item[]) => {
  const CHUNK_SIZE = 100;

  for (let i = 0; i < items.length; i += CHUNK_SIZE) {
    const chunk = items.slice(i, i + CHUNK_SIZE);
    processChunk(chunk);

    // Yield to allow UI updates
    await new Promise(resolve => setTimeout(resolve, 0));
  }
};

// ✅ Move to native module for intensive work
// Audio processing, image manipulation, etc.
```

**Avoid JS Thread Blocking**:
```
DON'T:
├── Large JSON parsing on main thread
├── Complex calculations during render
├── Synchronous storage operations
├── String manipulation in render
└── Date formatting without memoization

DO:
├── Parse JSON in useEffect
├── Memoize expensive calculations
├── Use AsyncStorage properly
├── Pre-format display strings
└── Cache formatted dates
```

### 8. Navigation Performance

**Screen Transition Optimization**:
```typescript
// ✅ Lazy load screens
const ProfileScreen = React.lazy(() => import('./ProfileScreen'));

// ✅ Use native stack navigator
import { createNativeStackNavigator } from '@react-navigation/native-stack';

const Stack = createNativeStackNavigator();

// ✅ Optimize screen options
<Stack.Screen
  name="Details"
  component={DetailsScreen}
  options={{
    animation: 'slide_from_right',  // Native animation
    gestureEnabled: true,
  }}
/>
```

**Tab Navigation**:
```typescript
// ✅ Lazy render inactive tabs
<Tab.Navigator
  screenOptions={{
    lazy: true,
    unmountOnBlur: false,  // Keep mounted for fast switching
  }}
>
  <Tab.Screen name="Home" component={HomeScreen} />
  <Tab.Screen name="Chat" component={ChatScreen} />
</Tab.Navigator>
```

### 9. Bundle Optimization

**Code Splitting**:
```typescript
// ✅ Dynamic imports for large features
const ARFeature = React.lazy(() => import('./ARFeature'));

// ✅ Conditional loading
{showARFeature && (
  <Suspense fallback={<LoadingSpinner />}>
    <ARFeature />
  </Suspense>
)}
```

**Bundle Size Reduction**:
```
Optimization Strategies:
├── Enable Hermes engine
├── Use ProGuard/R8 for Android
├── Enable bitcode for iOS
├── Tree-shake unused code
├── Analyze with react-native-bundle-visualizer
└── Remove unused dependencies

Hermes Benefits:
├── Faster startup time
├── Lower memory usage
├── Smaller bundle size
├── Better runtime performance
└── Improved garbage collection
```

### 10. Platform-Specific Optimization

**iOS Optimization**:
```
iOS Performance Tips:
├── Use Hermes (RN 0.70+)
├── Enable Flipper only in debug
├── Optimize image assets
├── Use native modules for heavy ops
├── Profile with Xcode Instruments
└── Test on older devices (iPhone 8)

Core Animation:
├── Use CALayer for complex shadows
├── Rasterize static content
├── Avoid offscreen rendering
└── Use shouldRasterize wisely
```

**Android Optimization**:
```
Android Performance Tips:
├── Enable Hermes (significant improvement)
├── Enable ProGuard minification
├── Optimize for different screen densities
├── Use native threads for computation
├── Profile with Android Profiler
└── Test on low-end devices

Rendering:
├── Avoid overdraw
├── Use hardware layers
├── Optimize RecyclerView
└── Profile GPU rendering
```

### 11. Performance Monitoring

**In-App Monitoring**:
```typescript
// ✅ Performance Monitor component
if (__DEV__) {
  const { PerfMonitor } = require('react-native-performance-monitor');
  // Shows FPS, JS thread, memory
}

// ✅ Custom performance tracking
const measureRender = (componentName: string) => {
  const startTime = performance.now();

  return () => {
    const duration = performance.now() - startTime;
    if (duration > 16.67) {
      console.warn(`${componentName} render took ${duration}ms`);
    }
  };
};
```

**Metrics to Track**:
```
Critical Metrics:
├── JS FPS (target: 60)
├── UI FPS (target: 60)
├── Memory usage
├── Startup time
├── Screen transition time
├── Interaction latency
└── Error rate

Tools:
├── Flipper (React Native)
├── Reactotron
├── Sentry Performance
├── Firebase Performance
└── Custom analytics
```

## Performance Checklist

```
Before Release:
□ Test on low-end devices
□ Profile memory for leaks
□ Verify 60fps animations
□ Check startup time
□ Audit bundle size
□ Test with slow network
□ Verify list scroll performance
□ Check navigation transitions
□ Profile with Instruments/Profiler
□ Remove debug code and logs
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Performance Targets**: Specific FPS, latency, memory goals
2. **Animation Strategy**: Native driver usage, Reanimated patterns
3. **List Optimization**: Virtualization configuration
4. **Render Optimization**: Memoization strategy
5. **Image Handling**: Loading, caching, memory
6. **Memory Management**: Cleanup patterns, leak prevention
7. **JS Thread Strategy**: Heavy work offloading
8. **Navigation Performance**: Screen transition optimization
9. **Platform Specifics**: iOS and Android optimizations
10. **Monitoring Plan**: Metrics and tools to track
