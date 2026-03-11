---
name: personaplex-deploy-hybrid
description: Design hybrid deployment strategy combining self-hosted and cloud GPU infrastructure
argument-hint: "<hybrid-requirements> (e.g., \"80% self-hosted, 20% cloud overflow\", \"multi-tier with failover\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Deploy Hybrid

Design hybrid deployment strategy for PersonaPlex: $ARGUMENTS

## Expert Knowledge

You are a hybrid infrastructure architect with expertise in:
- Multi-cloud and hybrid deployment patterns
- Load balancing across infrastructure types
- Cost optimization for variable workloads
- High availability and disaster recovery
- Traffic routing and failover
- Capacity planning and forecasting

## Hybrid Deployment Principles

### 1. Hybrid Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                 HYBRID DEPLOYMENT ARCHITECTURE               │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │              GLOBAL LOAD BALANCER                    │   │
│  │  (Cloudflare / AWS ALB / Custom)                    │   │
│  │                                                      │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐ │   │
│  │  │ Health Check│  │ Geo Routing │  │ Quota Check │ │   │
│  │  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘ │   │
│  └─────────┼────────────────┼────────────────┼─────────┘   │
│            │                │                │              │
│    ┌───────▼───────┐ ┌──────▼──────┐ ┌──────▼──────┐      │
│    │   PRIORITY 1  │ │  PRIORITY 2 │ │  PRIORITY 3 │      │
│    │   Self-Hosted │ │  Reserved   │ │  Serverless │      │
│    │   (Base Load) │ │  Cloud GPUs │ │  (Overflow) │      │
│    │               │ │             │ │             │      │
│    │  A100 x 2     │ │ Lambda Labs │ │  RunPod     │      │
│    │  80% traffic  │ │ 15% traffic │ │  5% traffic │      │
│    │  Premium tier │ │ Standard    │ │  Burst      │      │
│    └───────────────┘ └─────────────┘ └─────────────┘      │
│                                                              │
│  ROUTING RULES:                                             │
│  1. Premium users → Self-hosted (guaranteed latency)       │
│  2. Standard users → Reserved cloud (cost-effective)       │
│  3. Overflow → Serverless (elastic)                        │
│  4. Failover: Self-hosted → Cloud → Serverless            │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Traffic Routing Strategy

```typescript
interface HybridRoutingConfig {
  tiers: {
    id: string;
    name: string;
    infrastructure: InfraConfig;
    routing: RoutingRules;
    fallback: string[];
  }[];

  globalConfig: {
    healthCheckInterval: number;
    failoverThreshold: number;
    stickySession: boolean;
    sessionTimeout: number;
  };
}

interface InfraConfig {
  type: 'self-hosted' | 'reserved' | 'serverless';
  provider?: string;
  endpoint: string;
  capacity: number;           // Max concurrent sessions
  costPerHour: number;
  latencyTarget: number;      // ms
}

interface RoutingRules {
  userTiers: string[];        // 'premium', 'standard', 'free'
  maxUtilization: number;     // Route away above this %
  geoRestrictions?: string[]; // Region codes
  timeBasedRules?: TimeRule[];
}

// Example configuration
const hybridConfig: HybridRoutingConfig = {
  tiers: [
    {
      id: 'self-hosted',
      name: 'Self-Hosted A100',
      infrastructure: {
        type: 'self-hosted',
        endpoint: 'wss://gpu1.leviosa.internal:8998',
        capacity: 6,
        costPerHour: 2.50,     // Amortized
        latencyTarget: 200,
      },
      routing: {
        userTiers: ['premium'],
        maxUtilization: 0.9,
      },
      fallback: ['reserved-cloud', 'serverless'],
    },
    {
      id: 'reserved-cloud',
      name: 'Lambda Labs Reserved',
      infrastructure: {
        type: 'reserved',
        provider: 'lambda',
        endpoint: 'wss://lambda.leviosa.app',
        capacity: 9,           // 3 instances x 3 sessions
        costPerHour: 3.30,
        latencyTarget: 250,
      },
      routing: {
        userTiers: ['premium', 'standard'],
        maxUtilization: 0.85,
      },
      fallback: ['serverless'],
    },
    {
      id: 'serverless',
      name: 'RunPod Serverless',
      infrastructure: {
        type: 'serverless',
        provider: 'runpod',
        endpoint: 'wss://runpod.leviosa.app',
        capacity: 100,         // Auto-scaling
        costPerHour: 0.74,     // Per GPU-hour
        latencyTarget: 400,    // Including cold start
      },
      routing: {
        userTiers: ['premium', 'standard', 'free'],
        maxUtilization: 1.0,   // Elastic
      },
      fallback: [],
    },
  ],
  globalConfig: {
    healthCheckInterval: 10,
    failoverThreshold: 3,
    stickySession: true,
    sessionTimeout: 3600,
  },
};
```

### 3. Load Balancer Implementation

```typescript
// Hybrid load balancer service
class HybridLoadBalancer {
  private config: HybridRoutingConfig;
  private healthStatus: Map<string, HealthStatus>;
  private currentLoad: Map<string, number>;

  async routeSession(request: SessionRequest): Promise<Endpoint> {
    const { userId, userTier, region } = request;

    // Get eligible tiers for user
    const eligibleTiers = this.config.tiers.filter(tier =>
      tier.routing.userTiers.includes(userTier)
    );

    // Try each tier in order of preference
    for (const tier of eligibleTiers) {
      const health = this.healthStatus.get(tier.id);
      const load = this.currentLoad.get(tier.id) || 0;
      const capacity = tier.infrastructure.capacity;

      // Check health
      if (!health?.healthy) continue;

      // Check capacity
      if (load / capacity > tier.routing.maxUtilization) continue;

      // Found available tier
      return {
        tierId: tier.id,
        endpoint: tier.infrastructure.endpoint,
        expectedLatency: tier.infrastructure.latencyTarget,
      };
    }

    // All tiers exhausted - queue or reject
    throw new Error('No capacity available');
  }

  async handleFailover(sessionId: string, failedTier: string): Promise<Endpoint> {
    const tier = this.config.tiers.find(t => t.id === failedTier);
    if (!tier) throw new Error('Unknown tier');

    for (const fallbackId of tier.fallback) {
      const fallbackTier = this.config.tiers.find(t => t.id === fallbackId);
      if (!fallbackTier) continue;

      const health = this.healthStatus.get(fallbackId);
      if (health?.healthy) {
        return {
          tierId: fallbackId,
          endpoint: fallbackTier.infrastructure.endpoint,
          expectedLatency: fallbackTier.infrastructure.latencyTarget,
        };
      }
    }

    throw new Error('No fallback available');
  }
}
```

### 4. Cost Optimization Model

```
┌─────────────────────────────────────────────────────────────┐
│                  COST OPTIMIZATION MODEL                     │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  WORKLOAD ANALYSIS                                          │
│  ─────────────────                                          │
│  Base load: 500 sessions/day (predictable)                  │
│  Peak load: 2000 sessions/day (4x during peak hours)        │
│  Session duration: 10 minutes average                       │
│                                                              │
│  INFRASTRUCTURE ALLOCATION                                  │
│  ─────────────────────────                                  │
│                                                              │
│  Self-Hosted (2x A100):                                     │
│    Capacity: 6 concurrent, ~36 sessions/hour                │
│    Monthly cost: $3,600 (amortized hardware + power)        │
│    Best for: Premium users, low-latency guarantee           │
│                                                              │
│  Reserved Cloud (3x Lambda A100):                           │
│    Capacity: 9 concurrent, ~54 sessions/hour                │
│    Monthly cost: $2,400 (reserved pricing)                  │
│    Best for: Predictable base load overflow                 │
│                                                              │
│  Serverless (RunPod):                                       │
│    Capacity: Elastic (10+ concurrent)                       │
│    Monthly cost: ~$500-2000 (usage-based)                   │
│    Best for: Peak handling, burst traffic                   │
│                                                              │
│  TOTAL ESTIMATED: $6,500-8,000/month                        │
│  vs. Full Cloud: $12,000-15,000/month (45% savings)        │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 5. Failover Scenarios

```typescript
// Failover handling
interface FailoverScenario {
  trigger: string;
  detection: string;
  action: string;
  recovery: string;
}

const failoverScenarios: FailoverScenario[] = [
  {
    trigger: 'Self-hosted GPU failure',
    detection: 'Health check fails 3 consecutive times',
    action: 'Route all traffic to reserved cloud, alert ops',
    recovery: 'Manual investigation, restore when healthy',
  },
  {
    trigger: 'Reserved cloud capacity exhausted',
    detection: 'Utilization > 90% for 5 minutes',
    action: 'Overflow to serverless, scale up reserved if possible',
    recovery: 'Auto-scale down when utilization < 50%',
  },
  {
    trigger: 'Network partition (region)',
    detection: 'Latency > 500ms or packet loss > 5%',
    action: 'Route affected users to alternate region',
    recovery: 'Restore routing when network stabilizes',
  },
  {
    trigger: 'Model degradation',
    detection: 'Error rate > 5% or latency P95 > 1s',
    action: 'Isolate affected instance, route to healthy',
    recovery: 'Restart instance, reload model',
  },
];
```

### 6. Monitoring Dashboard

```typescript
// Key metrics for hybrid monitoring
interface HybridMetrics {
  // Per-tier metrics
  tierMetrics: {
    tierId: string;
    currentSessions: number;
    utilization: number;
    avgLatency: number;
    errorRate: number;
    costThisHour: number;
  }[];

  // Global metrics
  global: {
    totalActiveSessions: number;
    sessionQueueDepth: number;
    avgLatency: number;
    successRate: number;
    totalCostToday: number;
    failoverEvents: number;
  };

  // Alerts
  alerts: {
    type: 'capacity' | 'latency' | 'error' | 'cost';
    tier: string;
    message: string;
    severity: 'info' | 'warning' | 'critical';
  }[];
}
```

### 7. Deployment Checklist

```
┌─────────────────────────────────────────────────────────────┐
│               HYBRID DEPLOYMENT CHECKLIST                    │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  SELF-HOSTED TIER                                           │
│  □ GPU hardware provisioned and tested                      │
│  □ PersonaPlex deployed and verified                        │
│  □ SSL certificates configured                              │
│  □ Monitoring agents installed                              │
│  □ Backup power and network verified                        │
│                                                              │
│  RESERVED CLOUD TIER                                        │
│  □ Cloud account and billing configured                     │
│  □ Reserved instances provisioned                           │
│  □ Container images deployed                                │
│  □ Network connectivity to self-hosted verified             │
│                                                              │
│  SERVERLESS TIER                                            │
│  □ Serverless endpoint created                              │
│  □ Auto-scaling limits configured                           │
│  □ Spending alerts set                                      │
│                                                              │
│  LOAD BALANCER                                              │
│  □ Routing rules configured                                 │
│  □ Health checks active                                     │
│  □ Failover tested (each scenario)                          │
│  □ SSL termination configured                               │
│                                                              │
│  MONITORING                                                  │
│  □ Metrics collection active                                │
│  □ Dashboards created                                       │
│  □ Alerts configured                                        │
│  □ On-call rotation defined                                 │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Complete hybrid architecture diagram
2. Traffic routing configuration
3. Load balancer implementation
4. Cost analysis and projections
5. Failover procedures for each scenario
6. Monitoring and alerting setup
7. Deployment scripts for each tier
8. Testing plan for failover scenarios
9. Capacity planning recommendations
