---
name: ui-ux-search-filter-sort
description: Design search, filter, and sort interfaces including auto-suggest, filter architectures, and voice search
argument-hint: "<screen or feature needing search/filter>"
allowed-tools: Read, Glob, Grep
---

# Search, Filter & Sort Design

Design search, filter, and sort interfaces for: $ARGUMENTS

## Expert Knowledge

You are a search and filter design specialist with expertise in:
- Search UX patterns and auto-suggest
- Filter UI architectures
- Sorting mechanisms and presentation
- Mobile search optimization
- Voice search integration
- Search result ranking display
- iOS and Android search patterns

## Search, Filter & Sort Principles

### 1. Search Architecture

**Search Types**:
```
┌─────────────────────────────────────────────────────┐
│                 SEARCH PATTERNS                     │
├─────────────────────────────────────────────────────┤
│                                                     │
│  EXPLICIT SEARCH                                    │
│  ├── User types query, presses search              │
│  ├── Best for: Complex queries, large datasets     │
│  └── Shows: Search button, clear intent            │
│                                                     │
│  INSTANT SEARCH                                     │
│  ├── Results update as user types                  │
│  ├── Best for: Small datasets, quick lookup        │
│  └── Shows: Live results, debounced (300ms)        │
│                                                     │
│  SCOPED SEARCH                                      │
│  ├── Search within category/section                │
│  ├── Best for: Multi-domain apps                   │
│  └── Shows: Scope selector, filtered results       │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Search States**:
```typescript
type SearchState =
  | 'idle'          // Empty, placeholder shown
  | 'focused'       // Keyboard open, suggestions shown
  | 'typing'        // User entering query
  | 'searching'     // Loading results
  | 'results'       // Showing results
  | 'no_results'    // No matches found
  | 'error';        // Search failed

interface SearchConfig {
  placeholder: string;
  debounceMs: number;
  minQueryLength: number;
  maxSuggestions: number;
  showRecent: boolean;
  showVoice: boolean;
  scopes?: string[];
}
```

### 2. Search Bar Design

**Search Bar Anatomy**:
```
Idle State:
┌─────────────────────────────────────┐
│ 🔍  Search vocabulary...        🎤 │
└─────────────────────────────────────┘

Focused State:
┌─────────────────────────────────────┐
│ 🔍  |                          [×] │
├─────────────────────────────────────┤
│ Recent Searches                     │
│ ┌─────────────────────────────────┐ │
│ │ 🕐  restaurant vocabulary       │ │
│ │ 🕐  past tense verbs            │ │
│ │ 🕐  common phrases              │ │
│ └─────────────────────────────────┘ │
│                                     │
│ Suggested                           │
│ ┌─────────────────────────────────┐ │
│ │ 🔍  numbers in Spanish          │ │
│ │ 🔍  greetings                   │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘

With Query:
┌─────────────────────────────────────┐
│ 🔍  rest                       [×] │
├─────────────────────────────────────┤
│ Suggestions                         │
│ ┌─────────────────────────────────┐ │
│ │ 🔍  restaurant vocabulary       │ │
│ │ 🔍  rest verbs                  │ │
│ │ 🔍  restroom phrases            │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

**Search Bar Specifications**:
```typescript
const searchBarStyles = {
  container: {
    height: 48,           // 44pt iOS minimum
    borderRadius: 12,
    backgroundColor: 'surface.secondary',
    paddingHorizontal: 16,
  },
  input: {
    fontSize: 16,
    color: 'text.primary',
    placeholderColor: 'text.tertiary',
  },
  icons: {
    search: { size: 20, color: 'text.secondary' },
    clear: { size: 20, color: 'text.tertiary' },
    voice: { size: 24, color: 'primary' },
  },
};
```

### 3. Auto-Suggest Design

**Suggestion Types**:
```
┌─────────────────────────────────────┐
│ 🔍  span                       [×] │
├─────────────────────────────────────┤
│                                     │
│ 🔍  spanish lessons                │  ← Query completion
│ 🕐  spanish greetings              │  ← Recent search
│ 📚  "español" (Spanish)            │  ← Dictionary match
│ 🎯  Spanish Basics - Lesson 1      │  ← Content match
│                                     │
└─────────────────────────────────────┘

Highlight matching text:
"span" matches:
- [span]ish lessons
- [Span]ish Basics
```

**Suggestion Ranking**:
```typescript
interface Suggestion {
  text: string;
  type: 'recent' | 'trending' | 'completion' | 'content';
  matchScore: number;
  icon: string;
  action: () => void;
}

// Ranking priority
const suggestionOrder = [
  'exact_match',      // Exact content title
  'recent',           // User's recent searches
  'completion',       // Query auto-complete
  'content',          // Content matches
  'trending',         // Popular searches
];
```

### 4. Filter Design Patterns

**Filter Placement Options**:
```
Option A: Filter Bar (Few Filters)
┌─────────────────────────────────────┐
│ 🔍 Search...                        │
├─────────────────────────────────────┤
│ [All] [Beginner] [Food] [Travel] ▼  │
├─────────────────────────────────────┤
│ Results...                          │
└─────────────────────────────────────┘

Option B: Filter Sheet (Many Filters)
┌─────────────────────────────────────┐
│ 🔍 Search...               [Filter] │
├─────────────────────────────────────┤
│ Active: Beginner, Food    [Clear]   │
├─────────────────────────────────────┤
│ Results...                          │
└─────────────────────────────────────┘
       ↓ Tap Filter
┌─────────────────────────────────────┐
│ ─────                               │
│ Filters                    [Reset]  │
├─────────────────────────────────────┤
│ Difficulty                          │
│ ○ All  ● Beginner  ○ Intermediate  │
│                                     │
│ Category                            │
│ [Food ✓] [Travel ✓] [Business]     │
│ [Culture] [Grammar]                 │
│                                     │
│ Duration                            │
│ ○━━━━━━━●━━━━━━━○                  │
│ 5 min        30 min                 │
│                                     │
│ ┌─────────────────────────────┐     │
│ │  Show 24 Results            │     │
│ └─────────────────────────────┘     │
└─────────────────────────────────────┘
```

**Filter Components**:
```typescript
type FilterType =
  | 'single_select'    // Radio buttons
  | 'multi_select'     // Checkboxes/chips
  | 'range'            // Slider
  | 'toggle'           // On/off
  | 'date_range'       // Date picker
  | 'search';          // Searchable list

interface FilterGroup {
  id: string;
  label: string;
  type: FilterType;
  options: FilterOption[];
  defaultValue: any;
  showCount: boolean;  // Show result count per option
}

interface FilterOption {
  value: string;
  label: string;
  count?: number;      // Results with this filter
  icon?: string;
}
```

**Filter Chips**:
```
Active Filters Display:
┌─────────────────────────────────────┐
│ Filters (3):                        │
│ ┌──────────────┐ ┌────────────────┐ │
│ │ Beginner  ×  │ │ Food  ×        │ │
│ └──────────────┘ └────────────────┘ │
│ ┌──────────────┐                    │
│ │ 5-15 min  ×  │   [Clear All]     │
│ └──────────────┘                    │
└─────────────────────────────────────┘

Chip Specs:
├── Height: 32dp
├── Padding: 8dp horizontal
├── Border radius: 16dp (pill)
├── Background: Primary at 10% opacity
├── Text: Primary color, 14sp
├── Close icon: 16dp, tap target 44dp
```

### 5. Sort Design

**Sort Patterns**:
```
Sort Dropdown:
┌─────────────────────────────────────┐
│ Sort by: Relevance ▼               │
└─────────────────────────────────────┘
       ↓
┌─────────────────────────────────────┐
│ ● Relevance                         │
│ ○ Newest First                      │
│ ○ Oldest First                      │
│ ○ Most Popular                      │
│ ○ Difficulty (Easy → Hard)          │
│ ○ Difficulty (Hard → Easy)          │
│ ○ Duration (Short → Long)           │
└─────────────────────────────────────┘

Segmented Sort (Few Options):
┌─────────────────────────────────────┐
│ [Relevance] [Newest] [Popular]      │
└─────────────────────────────────────┘
```

**Sort Implementation**:
```typescript
interface SortOption {
  id: string;
  label: string;
  shortLabel?: string;  // For segmented control
  field: string;
  direction: 'asc' | 'desc';
  icon?: string;
}

const sortOptions: SortOption[] = [
  { id: 'relevance', label: 'Relevance', field: 'score', direction: 'desc' },
  { id: 'newest', label: 'Newest First', field: 'createdAt', direction: 'desc' },
  { id: 'popular', label: 'Most Popular', field: 'popularity', direction: 'desc' },
];
```

### 6. Search Results

**Results Layout**:
```
Results Header:
┌─────────────────────────────────────┐
│ 24 results for "restaurant"         │
│ Sort: Relevance ▼                   │
├─────────────────────────────────────┤
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 📚 Restaurant Vocabulary        │ │
│ │ Learn essential words for...    │ │
│ │ ⭐ 4.8  •  15 min  •  Beginner  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 🎯 Ordering at a Restaurant     │ │
│ │ Practice conversations for...   │ │
│ │ ⭐ 4.6  •  20 min  •  Beginner  │ │
│ └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

**No Results State**:
```
┌─────────────────────────────────────┐
│                                     │
│         [Illustration]              │
│              🔍                     │
│                                     │
│    No results for "xyz123"          │
│                                     │
│    Suggestions:                     │
│    • Check your spelling            │
│    • Try different keywords         │
│    • Remove some filters            │
│                                     │
│    ┌─────────────────────────────┐  │
│    │     Clear Filters           │  │
│    └─────────────────────────────┘  │
│                                     │
│    Popular Searches:                │
│    [Greetings] [Numbers] [Food]     │
│                                     │
└─────────────────────────────────────┘
```

### 7. Voice Search

**Voice Search Integration**:
```
Voice Search Button:
┌─────────────────────────────────────┐
│ 🔍  Search vocabulary...        [🎤]│
└─────────────────────────────────────┘
                                   ↑
                              Tap for voice

Voice Search Modal:
┌─────────────────────────────────────┐
│                                     │
│              [🎤]                   │
│         ∿∿∿∿∿∿∿∿∿                  │
│                                     │
│     "restaurant vocabulary"         │
│                                     │
│     [Cancel]         [Search]       │
│                                     │
└─────────────────────────────────────┘
```

### 8. Search History & Suggestions

**Recent Searches**:
```typescript
interface SearchHistory {
  query: string;
  timestamp: Date;
  resultCount: number;
  filters?: AppliedFilters;
}

const historyConfig = {
  maxItems: 10,
  showClearAll: true,
  showRemoveIndividual: true,
  persistAcrossSessions: true,
  syncAcrossDevices: false,
};
```

**Saved Searches**:
```
┌─────────────────────────────────────┐
│ Saved Searches                      │
│ ┌─────────────────────────────────┐ │
│ │ ⭐ Business Spanish (Beginner)  │ │
│ │    Category: Business            │ │
│ │    Level: Beginner               │ │
│ └─────────────────────────────────┘ │
│ ┌─────────────────────────────────┐ │
│ │ ⭐ Quick lessons under 10 min   │ │
│ │    Duration: < 10 min            │ │
│ └─────────────────────────────────┘ │
│                                     │
│ [+ Save Current Search]             │
└─────────────────────────────────────┘
```

### 9. Platform-Specific Patterns

**iOS Search**:
```
iOS Guidelines:
├── UISearchController integration
├── UISearchBar with scope buttons
├── Search results in UITableView
├── Pull-down to reveal search (optional)
├── Scope bar for category filtering
├── Recent searches from system

SwiftUI:
NavigationStack {
  List { ... }
    .searchable(text: $searchText,
                placement: .navigationBarDrawer,
                prompt: "Search vocabulary")
    .searchScopes($scope) {
      ForEach(scopes) { Text($0.name) }
    }
}
```

**Android Search**:
```
Android Guidelines:
├── SearchView in Toolbar/AppBar
├── SearchableConfiguration for system search
├── Material search bar patterns
├── Expandable vs persistent search
├── Voice search integration
├── Recent suggestions provider

Jetpack Compose:
SearchBar(
  query = searchQuery,
  onQueryChange = { searchQuery = it },
  onSearch = { performSearch(it) },
  active = searchActive,
  onActiveChange = { searchActive = it }
) {
  // Suggestions content
}
```

### 10. Accessibility

**Search Accessibility**:
```
Screen Reader:
├── Search field: "Search vocabulary, text field"
├── Clear: "Clear search, button"
├── Suggestions: "Search suggestions, list, 5 items"
├── Filters: "Filters, 3 active"
├── Results: "24 results found"
└── No results: Announce with suggestions

Keyboard:
├── Enter to search
├── Arrow keys for suggestions
├── Escape to close suggestions
├── Tab through filter options
└── Clear button focusable

Voice Control:
├── "Search for [query]"
├── "Filter by [category]"
├── "Sort by newest"
└── "Clear filters"
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Search Bar Design**: All states, specifications
2. **Auto-Suggest System**: Types, ranking, UI
3. **Filter Architecture**: Placement, components, chips
4. **Sort Options**: Available sorts, UI patterns
5. **Results Display**: Layout, metadata, states
6. **No Results State**: Copy, suggestions, actions
7. **Voice Search**: Integration, UI flow
8. **History Management**: Recent, saved searches
9. **Platform Specifics**: iOS and Android patterns
10. **Accessibility**: Screen reader, keyboard support
