---
name: react-native-2026-state-management
description: Configure Zustand + TanStack Query state management architecture for React Native apps - server state, client state, offline-first patterns
argument-hint: "[state requirements or feature to implement]"
allowed-tools: Read, Glob, Grep, WebSearch
---

# State Management with Zustand + TanStack Query (2026)

Configure state management for: $ARGUMENTS

## Expert Knowledge

You are a React Native state management specialist with expertise in:
- Zustand store patterns and middleware
- TanStack Query (React Query) v5
- Server state vs client state separation
- Offline-first architecture with MMKV
- Optimistic updates and cache invalidation
- TypeScript type safety

## 2026 State Management Philosophy

```
State Categories:

┌─────────────────────────────────────────────────────────────┐
│ SERVER STATE (80%) → TanStack Query                        │
│ - API data (users, lessons, vocabulary)                    │
│ - Caching, background updates, stale-while-revalidate      │
│ - Pagination, infinite scroll                              │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│ CLIENT STATE (20%) → Zustand                               │
│ - UI state (modals, tabs, selections)                      │
│ - Form state (before submission)                           │
│ - Optimistic updates                                       │
│ - Feature-level stores                                     │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│ LOCAL STATE → useState/useReducer                          │
│ - Component-specific state                                 │
│ - Ephemeral UI state                                       │
└─────────────────────────────────────────────────────────────┘
```

## Installation

```bash
# TanStack Query v5
npx expo install @tanstack/react-query

# Zustand
npx expo install zustand

# Persistence
npx expo install react-native-mmkv

# DevTools (optional)
npx expo install @tanstack/react-query-devtools
```

## TanStack Query Setup

### Provider Configuration

```tsx
// src/providers/QueryProvider.tsx
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { focusManager, onlineManager } from '@tanstack/react-query'
import { AppState, Platform } from 'react-native'
import NetInfo from '@react-native-community/netinfo'

// Configure focus manager for React Native
focusManager.setEventListener((handleFocus) => {
  const subscription = AppState.addEventListener('change', (state) => {
    handleFocus(state === 'active')
  })
  return () => subscription.remove()
})

// Configure online manager
onlineManager.setEventListener((setOnline) => {
  return NetInfo.addEventListener((state) => {
    setOnline(!!state.isConnected)
  })
})

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 1000 * 60 * 5, // 5 minutes
      gcTime: 1000 * 60 * 60, // 1 hour (formerly cacheTime)
      retry: 2,
      refetchOnWindowFocus: true,
      refetchOnReconnect: true,
    },
    mutations: {
      retry: 1,
    },
  },
})

export function QueryProvider({ children }) {
  return (
    <QueryClientProvider client={queryClient}>
      {children}
    </QueryClientProvider>
  )
}
```

### Query Hooks

```tsx
// src/hooks/useLessons.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { supabase } from '@/lib/supabase'

// Query Keys (centralized)
export const lessonKeys = {
  all: ['lessons'] as const,
  lists: () => [...lessonKeys.all, 'list'] as const,
  list: (filters: LessonFilters) => [...lessonKeys.lists(), filters] as const,
  details: () => [...lessonKeys.all, 'detail'] as const,
  detail: (id: string) => [...lessonKeys.details(), id] as const,
}

// Fetch lessons
export function useLessons(unitId: string) {
  return useQuery({
    queryKey: lessonKeys.list({ unitId }),
    queryFn: async () => {
      const { data, error } = await supabase
        .from('lessons')
        .select('*')
        .eq('unit_id', unitId)
        .order('order')

      if (error) throw error
      return data as Lesson[]
    },
    staleTime: 1000 * 60 * 10, // 10 minutes
  })
}

// Fetch single lesson
export function useLesson(id: string) {
  return useQuery({
    queryKey: lessonKeys.detail(id),
    queryFn: async () => {
      const { data, error } = await supabase
        .from('lessons')
        .select('*, activities(*)')
        .eq('id', id)
        .single()

      if (error) throw error
      return data as LessonWithActivities
    },
    enabled: !!id,
  })
}

// Complete lesson mutation
export function useCompleteLesson() {
  const queryClient = useQueryClient()

  return useMutation({
    mutationFn: async ({ lessonId, score }: CompleteLessonInput) => {
      const { data, error } = await supabase
        .from('user_lesson_progress')
        .upsert({
          lesson_id: lessonId,
          completed_at: new Date().toISOString(),
          score,
        })

      if (error) throw error
      return data
    },
    onSuccess: (_, { lessonId }) => {
      // Invalidate related queries
      queryClient.invalidateQueries({ queryKey: lessonKeys.detail(lessonId) })
      queryClient.invalidateQueries({ queryKey: ['progress'] })
      queryClient.invalidateQueries({ queryKey: ['stats'] })
    },
  })
}
```

### Infinite Query (Pagination)

```tsx
// src/hooks/useVocabulary.ts
import { useInfiniteQuery } from '@tanstack/react-query'

export function useVocabulary() {
  return useInfiniteQuery({
    queryKey: ['vocabulary'],
    queryFn: async ({ pageParam = 0 }) => {
      const limit = 20
      const { data, error } = await supabase
        .from('vocabulary')
        .select('*')
        .order('created_at', { ascending: false })
        .range(pageParam, pageParam + limit - 1)

      if (error) throw error
      return { items: data, nextCursor: data.length === limit ? pageParam + limit : undefined }
    },
    getNextPageParam: (lastPage) => lastPage.nextCursor,
    initialPageParam: 0,
  })
}

// Usage
function VocabularyList() {
  const {
    data,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useVocabulary()

  const items = data?.pages.flatMap((page) => page.items) ?? []

  return (
    <FlatList
      data={items}
      onEndReached={() => hasNextPage && fetchNextPage()}
      ListFooterComponent={isFetchingNextPage ? <Spinner /> : null}
    />
  )
}
```

## Zustand Store Patterns

### Feature Store Pattern

```tsx
// src/stores/useConversationStore.ts
import { create } from 'zustand'
import { immer } from 'zustand/middleware/immer'

interface ConversationState {
  // State
  isRecording: boolean
  isProcessing: boolean
  messages: Message[]
  currentTurn: 'user' | 'ai' | null

  // Actions
  startRecording: () => void
  stopRecording: () => void
  addMessage: (message: Message) => void
  setProcessing: (isProcessing: boolean) => void
  clearMessages: () => void
}

export const useConversationStore = create<ConversationState>()(
  immer((set) => ({
    // Initial state
    isRecording: false,
    isProcessing: false,
    messages: [],
    currentTurn: null,

    // Actions
    startRecording: () =>
      set((state) => {
        state.isRecording = true
        state.currentTurn = 'user'
      }),

    stopRecording: () =>
      set((state) => {
        state.isRecording = false
      }),

    addMessage: (message) =>
      set((state) => {
        state.messages.push(message)
        state.currentTurn = message.role === 'user' ? 'ai' : 'user'
      }),

    setProcessing: (isProcessing) =>
      set((state) => {
        state.isProcessing = isProcessing
      }),

    clearMessages: () =>
      set((state) => {
        state.messages = []
        state.currentTurn = null
      }),
  }))
)
```

### Persisted Store with MMKV

```tsx
// src/stores/useUserPreferencesStore.ts
import { create } from 'zustand'
import { persist, createJSONStorage } from 'zustand/middleware'
import { MMKV } from 'react-native-mmkv'

const storage = new MMKV()

const mmkvStorage = {
  getItem: (name: string) => {
    const value = storage.getString(name)
    return value ?? null
  },
  setItem: (name: string, value: string) => {
    storage.set(name, value)
  },
  removeItem: (name: string) => {
    storage.delete(name)
  },
}

interface UserPreferencesState {
  theme: 'light' | 'dark' | 'system'
  language: string
  dailyGoal: number
  notificationsEnabled: boolean

  setTheme: (theme: 'light' | 'dark' | 'system') => void
  setLanguage: (language: string) => void
  setDailyGoal: (goal: number) => void
  setNotificationsEnabled: (enabled: boolean) => void
}

export const useUserPreferencesStore = create<UserPreferencesState>()(
  persist(
    (set) => ({
      theme: 'system',
      language: 'en',
      dailyGoal: 10,
      notificationsEnabled: true,

      setTheme: (theme) => set({ theme }),
      setLanguage: (language) => set({ language }),
      setDailyGoal: (dailyGoal) => set({ dailyGoal }),
      setNotificationsEnabled: (notificationsEnabled) =>
        set({ notificationsEnabled }),
    }),
    {
      name: 'user-preferences',
      storage: createJSONStorage(() => mmkvStorage),
    }
  )
)
```

### Selectors for Performance

```tsx
// src/stores/useConversationStore.ts
import { shallow } from 'zustand/shallow'

// ✅ Good: Selecting specific values
const isRecording = useConversationStore((state) => state.isRecording)

// ✅ Good: Multiple values with shallow comparison
const { isRecording, isProcessing } = useConversationStore(
  (state) => ({
    isRecording: state.isRecording,
    isProcessing: state.isProcessing,
  }),
  shallow
)

// ❌ Bad: Selecting entire state causes unnecessary re-renders
const state = useConversationStore()
```

### Derived State

```tsx
// src/stores/useProgressStore.ts
export const useProgressStore = create<ProgressState>()((set, get) => ({
  xp: 0,
  streak: 0,
  lessonsCompleted: 0,

  // Derived/computed
  get level() {
    const xp = get().xp
    return Math.floor(xp / 1000) + 1
  },

  get xpToNextLevel() {
    const xp = get().xp
    return 1000 - (xp % 1000)
  },

  addXp: (amount: number) =>
    set((state) => ({ xp: state.xp + amount })),
}))
```

## Combining Zustand + React Query

### Optimistic Updates

```tsx
// src/hooks/useAddVocabulary.ts
import { useMutation, useQueryClient } from '@tanstack/react-query'
import { useToastStore } from '@/stores/useToastStore'

export function useAddVocabulary() {
  const queryClient = useQueryClient()
  const showToast = useToastStore((state) => state.showToast)

  return useMutation({
    mutationFn: async (word: NewWord) => {
      const { data, error } = await supabase
        .from('vocabulary')
        .insert(word)
        .select()
        .single()

      if (error) throw error
      return data
    },

    // Optimistic update
    onMutate: async (newWord) => {
      // Cancel outgoing refetches
      await queryClient.cancelQueries({ queryKey: ['vocabulary'] })

      // Snapshot previous value
      const previousWords = queryClient.getQueryData(['vocabulary'])

      // Optimistically update
      queryClient.setQueryData(['vocabulary'], (old: Word[]) => [
        { ...newWord, id: 'temp-id', created_at: new Date().toISOString() },
        ...(old ?? []),
      ])

      return { previousWords }
    },

    onError: (err, newWord, context) => {
      // Rollback on error
      queryClient.setQueryData(['vocabulary'], context?.previousWords)
      showToast({ type: 'error', message: 'Failed to add word' })
    },

    onSettled: () => {
      // Always refetch after mutation
      queryClient.invalidateQueries({ queryKey: ['vocabulary'] })
    },

    onSuccess: () => {
      showToast({ type: 'success', message: 'Word added!' })
    },
  })
}
```

### Syncing Server State to Zustand

```tsx
// When you need real-time updates in Zustand from server data
import { useEffect } from 'react'
import { useQuery } from '@tanstack/react-query'
import { useUserStore } from '@/stores/useUserStore'

export function UserSyncProvider({ children }) {
  const { data: user } = useQuery({
    queryKey: ['currentUser'],
    queryFn: fetchCurrentUser,
  })

  const setUser = useUserStore((state) => state.setUser)

  useEffect(() => {
    if (user) {
      setUser(user)
    }
  }, [user, setUser])

  return children
}
```

## Offline-First Pattern

```tsx
// src/lib/offlineStorage.ts
import { MMKV } from 'react-native-mmkv'
import NetInfo from '@react-native-community/netinfo'

const storage = new MMKV()
const PENDING_MUTATIONS_KEY = 'pending_mutations'

interface PendingMutation {
  id: string
  type: 'CREATE' | 'UPDATE' | 'DELETE'
  table: string
  data: any
  createdAt: string
}

export const offlineStorage = {
  queueMutation: (mutation: Omit<PendingMutation, 'id' | 'createdAt'>) => {
    const pending = JSON.parse(
      storage.getString(PENDING_MUTATIONS_KEY) ?? '[]'
    ) as PendingMutation[]

    pending.push({
      ...mutation,
      id: crypto.randomUUID(),
      createdAt: new Date().toISOString(),
    })

    storage.set(PENDING_MUTATIONS_KEY, JSON.stringify(pending))
  },

  getPendingMutations: (): PendingMutation[] => {
    return JSON.parse(storage.getString(PENDING_MUTATIONS_KEY) ?? '[]')
  },

  removePendingMutation: (id: string) => {
    const pending = offlineStorage.getPendingMutations()
    storage.set(
      PENDING_MUTATIONS_KEY,
      JSON.stringify(pending.filter((m) => m.id !== id))
    )
  },

  syncPendingMutations: async () => {
    const isConnected = (await NetInfo.fetch()).isConnected

    if (!isConnected) return

    const pending = offlineStorage.getPendingMutations()

    for (const mutation of pending) {
      try {
        await executeMutation(mutation)
        offlineStorage.removePendingMutation(mutation.id)
      } catch (error) {
        console.error('Failed to sync mutation:', mutation.id, error)
      }
    }
  },
}
```

## DevTools

```tsx
// src/app/_layout.tsx
import { useReactQueryDevTools } from '@dev-plugins/react-query'

export default function RootLayout() {
  useReactQueryDevTools(queryClient)

  return (
    <QueryProvider>
      {/* ... */}
    </QueryProvider>
  )
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. State architecture diagram
2. TanStack Query setup and hooks
3. Zustand stores for client state
4. MMKV persistence configuration
5. Optimistic update patterns
6. Offline sync strategy
7. TypeScript types
