---
name: react-native-2026-bottom-sheet
description: Create performant bottom sheet modals with @gorhom/bottom-sheet for React Native - gestures, keyboard handling, snap points
argument-hint: "[bottom sheet use case or content]"
allowed-tools: Read, Glob, Grep, WebSearch
---

# Bottom Sheet Patterns with @gorhom/bottom-sheet

Create bottom sheet for: $ARGUMENTS

## Expert Knowledge

You are a React Native bottom sheet specialist with expertise in:
- @gorhom/bottom-sheet configuration
- Gesture handling and snap points
- Keyboard-aware behavior
- Modal presentation patterns
- Performance optimization
- Accessibility

## Installation

```bash
# Core library
npx expo install @gorhom/bottom-sheet

# Required peer dependencies
npx expo install react-native-reanimated react-native-gesture-handler

# Keyboard handling (optional but recommended)
npx expo install react-native-keyboard-controller
```

## Setup

### GestureHandlerRootView

```tsx
// src/app/_layout.tsx
import { GestureHandlerRootView } from 'react-native-gesture-handler'

export default function RootLayout() {
  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      {/* Your app */}
    </GestureHandlerRootView>
  )
}
```

## Basic Bottom Sheet

```tsx
import React, { useCallback, useMemo, useRef } from 'react'
import { View, Text, StyleSheet } from 'react-native'
import BottomSheet, { BottomSheetView } from '@gorhom/bottom-sheet'

export function BasicBottomSheet() {
  const bottomSheetRef = useRef<BottomSheet>(null)

  // Snap points: 25% and 50% of screen height
  const snapPoints = useMemo(() => ['25%', '50%'], [])

  const handleSheetChanges = useCallback((index: number) => {
    console.log('Sheet changed to index:', index)
  }, [])

  return (
    <BottomSheet
      ref={bottomSheetRef}
      index={0} // Start at first snap point
      snapPoints={snapPoints}
      onChange={handleSheetChanges}
    >
      <BottomSheetView style={styles.contentContainer}>
        <Text>Bottom Sheet Content</Text>
      </BottomSheetView>
    </BottomSheet>
  )
}
```

## Modal Bottom Sheet

```tsx
import { BottomSheetModal, BottomSheetModalProvider } from '@gorhom/bottom-sheet'

// Wrap your app with provider
export function App() {
  return (
    <BottomSheetModalProvider>
      <MainContent />
    </BottomSheetModalProvider>
  )
}

// Use modal
function FilterSheet() {
  const bottomSheetModalRef = useRef<BottomSheetModal>(null)
  const snapPoints = useMemo(() => ['50%', '90%'], [])

  const handlePresentModal = useCallback(() => {
    bottomSheetModalRef.current?.present()
  }, [])

  const handleDismissModal = useCallback(() => {
    bottomSheetModalRef.current?.dismiss()
  }, [])

  return (
    <>
      <Button title="Open Filters" onPress={handlePresentModal} />

      <BottomSheetModal
        ref={bottomSheetModalRef}
        index={0}
        snapPoints={snapPoints}
        enablePanDownToClose
        enableDynamicSizing={false}
        backdropComponent={CustomBackdrop}
      >
        <BottomSheetView style={styles.contentContainer}>
          <Text style={styles.title}>Filters</Text>
          {/* Filter options */}
          <Button title="Apply" onPress={handleDismissModal} />
        </BottomSheetView>
      </BottomSheetModal>
    </>
  )
}
```

## Custom Backdrop

```tsx
import { BottomSheetBackdrop, BottomSheetBackdropProps } from '@gorhom/bottom-sheet'

const CustomBackdrop = (props: BottomSheetBackdropProps) => (
  <BottomSheetBackdrop
    {...props}
    disappearsOnIndex={-1}
    appearsOnIndex={0}
    opacity={0.5}
    pressBehavior="close"
  />
)

// Usage
<BottomSheetModal
  backdropComponent={CustomBackdrop}
>
```

## Scrollable Content

### FlatList

```tsx
import { BottomSheetFlatList } from '@gorhom/bottom-sheet'

function VocabularySheet({ words }) {
  const renderItem = useCallback(
    ({ item }: { item: Word }) => (
      <View style={styles.wordItem}>
        <Text style={styles.word}>{item.word}</Text>
        <Text style={styles.translation}>{item.translation}</Text>
      </View>
    ),
    []
  )

  return (
    <BottomSheet snapPoints={['50%', '90%']}>
      <BottomSheetFlatList
        data={words}
        keyExtractor={(item) => item.id}
        renderItem={renderItem}
        contentContainerStyle={styles.listContent}
      />
    </BottomSheet>
  )
}
```

### ScrollView

```tsx
import { BottomSheetScrollView } from '@gorhom/bottom-sheet'

function LessonDetailsSheet({ lesson }) {
  return (
    <BottomSheet snapPoints={['50%', '90%']}>
      <BottomSheetScrollView contentContainerStyle={styles.scrollContent}>
        <Text style={styles.title}>{lesson.title}</Text>
        <Text style={styles.description}>{lesson.description}</Text>
        {/* More content */}
      </BottomSheetScrollView>
    </BottomSheet>
  )
}
```

## Keyboard Handling

```tsx
import BottomSheet from '@gorhom/bottom-sheet'

function SearchSheet() {
  return (
    <BottomSheet
      snapPoints={['25%', '50%', '90%']}
      keyboardBehavior="interactive" // Adjusts with keyboard
      keyboardBlurBehavior="restore"
      android_keyboardInputMode="adjustResize"
    >
      <BottomSheetView>
        <BottomSheetTextInput
          style={styles.input}
          placeholder="Search vocabulary..."
        />
        {/* Results */}
      </BottomSheetView>
    </BottomSheet>
  )
}
```

### With TextInput

```tsx
import { BottomSheetTextInput } from '@gorhom/bottom-sheet'

function AddWordSheet({ onAdd }) {
  const [word, setWord] = useState('')
  const [translation, setTranslation] = useState('')

  return (
    <BottomSheetModal snapPoints={['50%']}>
      <BottomSheetView style={styles.form}>
        <Text style={styles.label}>Word</Text>
        <BottomSheetTextInput
          style={styles.input}
          value={word}
          onChangeText={setWord}
          placeholder="Enter word"
        />

        <Text style={styles.label}>Translation</Text>
        <BottomSheetTextInput
          style={styles.input}
          value={translation}
          onChangeText={setTranslation}
          placeholder="Enter translation"
        />

        <Button title="Add Word" onPress={() => onAdd({ word, translation })} />
      </BottomSheetView>
    </BottomSheetModal>
  )
}
```

## Dynamic Sizing

```tsx
function DynamicSheet({ content }) {
  return (
    <BottomSheet
      enableDynamicSizing // Auto-size based on content
      maxDynamicContentSize={600} // Max height
    >
      <BottomSheetView>
        {content}
      </BottomSheetView>
    </BottomSheet>
  )
}
```

## Custom Handle

```tsx
import { BottomSheetHandle, BottomSheetHandleProps } from '@gorhom/bottom-sheet'
import Animated, { interpolate, useAnimatedStyle } from 'react-native-reanimated'

const CustomHandle = ({ animatedIndex }: BottomSheetHandleProps) => {
  const indicatorStyle = useAnimatedStyle(() => ({
    width: interpolate(animatedIndex.value, [0, 1], [40, 60]),
  }))

  return (
    <View style={styles.handleContainer}>
      <Animated.View style={[styles.handleIndicator, indicatorStyle]} />
    </View>
  )
}

const styles = StyleSheet.create({
  handleContainer: {
    alignItems: 'center',
    paddingVertical: 12,
  },
  handleIndicator: {
    height: 4,
    backgroundColor: '#DDDDDD',
    borderRadius: 2,
  },
})

// Usage
<BottomSheet handleComponent={CustomHandle}>
```

## Context Store Pattern

```tsx
// src/stores/useBottomSheetStore.ts
import { create } from 'zustand'
import { BottomSheetModal } from '@gorhom/bottom-sheet'

type SheetType = 'filter' | 'vocabulary' | 'settings' | 'lesson-complete'

interface BottomSheetState {
  refs: Map<SheetType, React.RefObject<BottomSheetModal>>
  registerRef: (type: SheetType, ref: React.RefObject<BottomSheetModal>) => void
  present: (type: SheetType) => void
  dismiss: (type: SheetType) => void
}

export const useBottomSheetStore = create<BottomSheetState>((set, get) => ({
  refs: new Map(),

  registerRef: (type, ref) => {
    set((state) => {
      const newRefs = new Map(state.refs)
      newRefs.set(type, ref)
      return { refs: newRefs }
    })
  },

  present: (type) => {
    const ref = get().refs.get(type)
    ref?.current?.present()
  },

  dismiss: (type) => {
    const ref = get().refs.get(type)
    ref?.current?.dismiss()
  },
}))

// Usage in component
function FilterButton() {
  const present = useBottomSheetStore((s) => s.present)

  return (
    <Button title="Filters" onPress={() => present('filter')} />
  )
}
```

## Accessibility

```tsx
<BottomSheet
  snapPoints={['50%', '90%']}
  // Accessibility props
  accessible
  accessibilityLabel="Bottom sheet"
  accessibilityHint="Swipe down to close"
  accessibilityViewIsModal // iOS: treats as modal
>
  <BottomSheetView
    accessible
    accessibilityRole="menu"
  >
    {/* Content */}
  </BottomSheetView>
</BottomSheet>
```

## Animation Customization

```tsx
<BottomSheet
  snapPoints={['50%']}
  animationConfigs={{
    duration: 300,
    easing: Easing.out(Easing.cubic),
  }}
  // Or use spring
  animateOnMount
  enableOverDrag
  overDragResistanceFactor={2.5}
/>
```

## Detached Modal (Floating)

```tsx
<BottomSheetModal
  detached
  bottomInset={50}
  style={{
    marginHorizontal: 16,
    borderRadius: 16,
    overflow: 'hidden',
  }}
>
  <BottomSheetView style={styles.floatingContent}>
    <Text>Floating bottom sheet</Text>
  </BottomSheetView>
</BottomSheetModal>
```

## Complete Example: Vocabulary Review Sheet

```tsx
import React, { useCallback, useMemo, useRef, useState } from 'react'
import { View, Text, StyleSheet, Pressable } from 'react-native'
import BottomSheet, {
  BottomSheetModal,
  BottomSheetModalProvider,
  BottomSheetFlatList,
  BottomSheetBackdrop,
} from '@gorhom/bottom-sheet'
import { Ionicons } from '@expo/vector-icons'
import Animated, { FadeIn } from 'react-native-reanimated'

interface Word {
  id: string
  word: string
  translation: string
  mastery: number
}

export function VocabularyReviewSheet({ words }: { words: Word[] }) {
  const bottomSheetRef = useRef<BottomSheetModal>(null)
  const [selectedWord, setSelectedWord] = useState<Word | null>(null)

  const snapPoints = useMemo(() => ['40%', '80%'], [])

  const handleOpen = useCallback(() => {
    bottomSheetRef.current?.present()
  }, [])

  const handleClose = useCallback(() => {
    bottomSheetRef.current?.dismiss()
  }, [])

  const renderBackdrop = useCallback(
    (props) => (
      <BottomSheetBackdrop
        {...props}
        disappearsOnIndex={-1}
        appearsOnIndex={0}
        opacity={0.5}
      />
    ),
    []
  )

  const renderItem = useCallback(
    ({ item }: { item: Word }) => (
      <Pressable
        style={styles.wordItem}
        onPress={() => setSelectedWord(item)}
      >
        <View style={styles.wordContent}>
          <Text style={styles.word}>{item.word}</Text>
          <Text style={styles.translation}>{item.translation}</Text>
        </View>
        <View style={styles.masteryBadge}>
          <Text style={styles.masteryText}>{item.mastery}%</Text>
        </View>
      </Pressable>
    ),
    []
  )

  return (
    <BottomSheetModalProvider>
      <Pressable style={styles.openButton} onPress={handleOpen}>
        <Ionicons name="library" size={24} color="white" />
        <Text style={styles.openButtonText}>Review Vocabulary</Text>
      </Pressable>

      <BottomSheetModal
        ref={bottomSheetRef}
        index={0}
        snapPoints={snapPoints}
        enablePanDownToClose
        backdropComponent={renderBackdrop}
        handleIndicatorStyle={styles.handle}
      >
        <View style={styles.header}>
          <Text style={styles.title}>Vocabulary Review</Text>
          <Text style={styles.subtitle}>{words.length} words to review</Text>
        </View>

        <BottomSheetFlatList
          data={words}
          keyExtractor={(item) => item.id}
          renderItem={renderItem}
          contentContainerStyle={styles.listContent}
          ItemSeparatorComponent={() => <View style={styles.separator} />}
        />
      </BottomSheetModal>
    </BottomSheetModalProvider>
  )
}

const styles = StyleSheet.create({
  openButton: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#6366F1',
    padding: 16,
    borderRadius: 12,
    gap: 8,
  },
  openButtonText: {
    color: 'white',
    fontSize: 16,
    fontWeight: '600',
  },
  handle: {
    backgroundColor: '#E5E5E5',
    width: 40,
  },
  header: {
    padding: 16,
    borderBottomWidth: 1,
    borderBottomColor: '#E5E5E5',
  },
  title: {
    fontSize: 20,
    fontWeight: '700',
  },
  subtitle: {
    fontSize: 14,
    color: '#666',
    marginTop: 4,
  },
  listContent: {
    paddingBottom: 40,
  },
  wordItem: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 16,
  },
  wordContent: {
    flex: 1,
  },
  word: {
    fontSize: 16,
    fontWeight: '600',
  },
  translation: {
    fontSize: 14,
    color: '#666',
    marginTop: 2,
  },
  masteryBadge: {
    backgroundColor: '#E0E7FF',
    paddingHorizontal: 12,
    paddingVertical: 4,
    borderRadius: 12,
  },
  masteryText: {
    color: '#4F46E5',
    fontWeight: '600',
    fontSize: 12,
  },
  separator: {
    height: 1,
    backgroundColor: '#F3F4F6',
    marginHorizontal: 16,
  },
})
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Bottom sheet configuration
2. Snap points strategy
3. Handle and backdrop customization
4. Keyboard handling (if needed)
5. Scrollable content setup
6. Animation specifications
7. Accessibility considerations
8. Complete code implementation
