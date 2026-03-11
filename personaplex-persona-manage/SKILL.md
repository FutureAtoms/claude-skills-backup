---
name: personaplex-persona-manage
description: Manage PersonaPlex persona library with versioning, A/B testing, and analytics
argument-hint: "<operation> (e.g., \"list Spanish personas\", \"deprecate persona-123\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Persona Manage

Manage PersonaPlex persona library for: $ARGUMENTS

## Expert Knowledge

You are a persona library administrator with expertise in:
- Persona versioning and lifecycle management
- A/B testing persona effectiveness
- User preference analytics
- Persona performance metrics
- Multi-language persona organization
- Voice embedding storage and retrieval

## Persona Management Principles

### 1. Persona Lifecycle

```
┌─────────────────────────────────────────────────────────────┐
│                   PERSONA LIFECYCLE                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  DRAFT ──► TESTING ──► ACTIVE ──► DEPRECATED ──► ARCHIVED  │
│    │          │           │           │                      │
│    │          │           │           └── Still usable       │
│    │          │           └── Primary, visible to users      │
│    │          └── Limited rollout, A/B testing              │
│    └── In development, not visible                          │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Persona Library Operations

```typescript
interface PersonaManager {
  // CRUD Operations
  create(persona: PersonaConfig): Promise<Persona>;
  get(id: string): Promise<Persona>;
  update(id: string, updates: Partial<PersonaConfig>): Promise<Persona>;
  delete(id: string): Promise<void>;

  // Listing & Filtering
  list(filters?: PersonaFilters): Promise<Persona[]>;
  search(query: string): Promise<Persona[]>;

  // Lifecycle Management
  publish(id: string): Promise<void>;
  deprecate(id: string, replacement?: string): Promise<void>;
  archive(id: string): Promise<void>;

  // Version Control
  createVersion(id: string, changes: PersonaChanges): Promise<PersonaVersion>;
  rollback(id: string, versionId: string): Promise<void>;
  compareVersions(v1: string, v2: string): Promise<VersionDiff>;

  // Analytics
  getUsageStats(id: string, period: DateRange): Promise<UsageStats>;
  getPerformanceMetrics(id: string): Promise<PerformanceMetrics>;
  getUserRatings(id: string): Promise<Rating[]>;
}

interface PersonaFilters {
  language?: string;
  status?: PersonaStatus;
  difficulty?: DifficultyLevel[];
  specialties?: string[];
  isPublic?: boolean;
  createdBy?: string;
}
```

### 3. Database Queries

```sql
-- List all active personas by language
SELECT p.*,
       COUNT(DISTINCT s.id) as session_count,
       AVG(s.duration_seconds) as avg_session_duration
FROM personas p
LEFT JOIN sessions s ON s.persona_id = p.id
WHERE p.status = 'active'
  AND p.language_code = $1
GROUP BY p.id
ORDER BY session_count DESC;

-- Get persona performance metrics
SELECT
  p.id,
  p.name,
  COUNT(s.id) as total_sessions,
  AVG(s.turns_count) as avg_turns,
  AVG(s.duration_seconds) as avg_duration,
  COUNT(CASE WHEN s.status = 'completed' THEN 1 END)::float /
    NULLIF(COUNT(s.id), 0) as completion_rate
FROM personas p
LEFT JOIN sessions s ON s.persona_id = p.id
WHERE s.started_at > NOW() - INTERVAL '30 days'
GROUP BY p.id;

-- Find similar personas
SELECT p2.*,
       similarity(p1.system_prompt, p2.system_prompt) as prompt_similarity
FROM personas p1
JOIN personas p2 ON p1.id != p2.id
WHERE p1.id = $1
  AND p1.language_code = p2.language_code
ORDER BY prompt_similarity DESC
LIMIT 5;

-- Deprecate persona and migrate users
UPDATE user_preferences
SET default_persona_id = $2
WHERE default_persona_id = $1;

UPDATE personas
SET status = 'deprecated',
    deprecated_at = NOW(),
    replacement_id = $2
WHERE id = $1;
```

### 4. API Endpoints

```typescript
// Persona Management API
const personaRoutes = {
  // CRUD
  'POST   /api/v1/personas':           'create persona',
  'GET    /api/v1/personas':           'list personas',
  'GET    /api/v1/personas/:id':       'get persona',
  'PUT    /api/v1/personas/:id':       'update persona',
  'DELETE /api/v1/personas/:id':       'delete persona',

  // Lifecycle
  'POST   /api/v1/personas/:id/publish':    'publish persona',
  'POST   /api/v1/personas/:id/deprecate':  'deprecate persona',
  'POST   /api/v1/personas/:id/archive':    'archive persona',

  // Versions
  'GET    /api/v1/personas/:id/versions':   'list versions',
  'POST   /api/v1/personas/:id/versions':   'create version',
  'POST   /api/v1/personas/:id/rollback':   'rollback to version',

  // Voice Embeddings
  'POST   /api/v1/personas/:id/voice':      'upload voice embedding',
  'GET    /api/v1/personas/:id/voice':      'get voice embedding',
  'DELETE /api/v1/personas/:id/voice':      'delete voice embedding',

  // Analytics
  'GET    /api/v1/personas/:id/stats':      'get usage stats',
  'GET    /api/v1/personas/:id/metrics':    'get performance metrics',
  'GET    /api/v1/personas/:id/ratings':    'get user ratings',
};
```

### 5. Bulk Operations

```typescript
// Bulk import personas from JSON
async function importPersonas(personas: PersonaConfig[]): Promise<ImportResult> {
  const results: ImportResult = { success: [], failed: [] };

  for (const persona of personas) {
    try {
      const validated = await validatePersona(persona);
      const created = await personaManager.create(validated);
      results.success.push({ id: created.id, name: persona.name });
    } catch (error) {
      results.failed.push({ name: persona.name, error: error.message });
    }
  }

  return results;
}

// Bulk export for backup
async function exportPersonas(filters?: PersonaFilters): Promise<string> {
  const personas = await personaManager.list(filters);
  return JSON.stringify(personas, null, 2);
}

// Clone persona with modifications
async function clonePersona(
  sourceId: string,
  modifications: Partial<PersonaConfig>
): Promise<Persona> {
  const source = await personaManager.get(sourceId);
  const cloned = {
    ...source,
    id: undefined,
    name: modifications.name || `${source.name} (Copy)`,
    status: 'draft',
    ...modifications,
  };
  return personaManager.create(cloned);
}
```

### 6. A/B Testing Configuration

```typescript
interface PersonaABTest {
  id: string;
  name: string;
  description: string;
  personas: {
    control: string;      // Persona ID
    variants: string[];   // Variant persona IDs
  };
  allocation: {
    control: number;      // Percentage (e.g., 50)
    variants: number[];   // Percentages for each variant
  };
  metrics: string[];      // ['completion_rate', 'avg_turns', 'user_rating']
  startDate: Date;
  endDate?: Date;
  status: 'draft' | 'running' | 'paused' | 'completed';
}

// Get persona for A/B test
async function getPersonaForUser(
  testId: string,
  userId: string
): Promise<string> {
  const test = await getABTest(testId);
  const bucket = hashUserId(userId) % 100;

  let cumulative = 0;
  if (bucket < test.allocation.control) {
    return test.personas.control;
  }

  cumulative = test.allocation.control;
  for (let i = 0; i < test.personas.variants.length; i++) {
    cumulative += test.allocation.variants[i];
    if (bucket < cumulative) {
      return test.personas.variants[i];
    }
  }

  return test.personas.control;
}
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Specific management operation implementation
2. SQL queries for the operation
3. API endpoint specification
4. Error handling for edge cases
5. Migration strategy (if applicable)
6. Rollback procedure
7. Monitoring/alerting recommendations
