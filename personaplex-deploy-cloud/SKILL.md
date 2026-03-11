---
name: personaplex-deploy-cloud
description: Deploy PersonaPlex to cloud GPU infrastructure with auto-scaling and cost optimization
argument-hint: "<cloud-config> (e.g., \"RunPod serverless with auto-scaling\", \"Lambda Labs reserved A100\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Deploy Cloud

Deploy PersonaPlex to cloud GPU infrastructure for: $ARGUMENTS

## Expert Knowledge

You are a cloud GPU deployment specialist with expertise in:
- RunPod, Lambda Labs, and other GPU cloud providers
- Serverless GPU deployment patterns
- Auto-scaling configuration
- Cost optimization for GPU workloads
- Container registry management
- Multi-region deployment

## Cloud Deployment Principles

### 1. Cloud Provider Comparison

```
┌─────────────────────────────────────────────────────────────┐
│                CLOUD GPU PROVIDER COMPARISON                 │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  PROVIDER       GPU OPTIONS      PRICING       BEST FOR     │
│  ───────────────────────────────────────────────────────    │
│  RunPod         A100, H100       $0.74/hr+     Serverless   │
│  Lambda Labs    A100, H100       $1.10/hr+     Reserved     │
│  Vast.ai        Various          $0.20/hr+     Budget       │
│  Modal          A100, H100       $2.78/hr+     Developer    │
│  Replicate      A100             Per-second    API-first    │
│                                                              │
│  RECOMMENDED: RunPod Serverless for variable workloads     │
│               Lambda Labs for predictable base load         │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. RunPod Serverless Configuration

```yaml
# runpod.yaml
name: personaplex-serverless
image: your-registry/personaplex:latest

# GPU Configuration
gpu:
  type: A100
  count: 1
  vram: 40GB

# Scaling Configuration
scaling:
  minWorkers: 0          # Scale to zero when idle
  maxWorkers: 10         # Maximum concurrent workers
  idleTimeout: 300       # 5 minutes before scale down
  cooldownPeriod: 60     # Wait between scale events

# Worker Configuration
worker:
  maxConcurrency: 2      # Sessions per worker
  timeout: 3600          # 1 hour max session
  healthCheck:
    path: /health
    interval: 30
    timeout: 10

# Environment
env:
  HF_TOKEN: ${HF_TOKEN}
  PERSONAPLEX_PRECISION: bf16
  CUDA_VISIBLE_DEVICES: "0"

# Network
network:
  port: 8998
  type: websocket        # Enable WebSocket support

# Storage
storage:
  - name: models
    path: /root/.cache/huggingface
    size: 30GB
  - name: personas
    path: /app/personas
    size: 1GB
```

### 3. RunPod Handler Implementation

```python
# handler.py - RunPod Serverless Handler
import runpod
import asyncio
from personaplex import PersonaPlexServer

# Initialize server
server = None

async def init_server():
    global server
    if server is None:
        server = PersonaPlexServer(
            precision='bf16',
            device='cuda:0'
        )
        await server.load_model()
    return server

def handler(job):
    """
    RunPod serverless handler for PersonaPlex.
    Supports both REST and WebSocket connections.
    """
    job_input = job["input"]
    action = job_input.get("action", "session")

    if action == "health":
        return {"status": "healthy", "gpu": "ready"}

    elif action == "session":
        # Create new conversation session
        session_id = job_input.get("session_id")
        persona_id = job_input.get("persona_id")

        server = asyncio.run(init_server())
        session = server.create_session(
            session_id=session_id,
            persona_id=persona_id
        )

        return {
            "session_id": session.id,
            "websocket_url": f"wss://{job['endpoint']}/v1/conversation?session={session.id}",
            "status": "ready"
        }

    elif action == "process_audio":
        # Process audio chunk (for REST-based streaming)
        session_id = job_input.get("session_id")
        audio_data = job_input.get("audio")  # Base64 encoded

        server = asyncio.run(init_server())
        response = server.process_audio(session_id, audio_data)

        return {
            "audio": response.audio,  # Base64 encoded
            "transcript": response.transcript,
            "events": response.events
        }

    else:
        return {"error": f"Unknown action: {action}"}

runpod.serverless.start({"handler": handler})
```

### 4. Lambda Labs Deployment

```bash
# Lambda Labs setup script
#!/bin/bash

# Create instance
lambda instance create \
    --gpu-type A100 \
    --gpu-count 1 \
    --region us-west-1 \
    --name personaplex-prod

# SSH and setup
lambda instance ssh personaplex-prod << 'EOF'
# Clone and setup
git clone https://github.com/NVIDIA/personaplex.git
cd personaplex
pip install moshi/.

# Create systemd service
sudo tee /etc/systemd/system/personaplex.service << 'SERVICE'
[Unit]
Description=PersonaPlex Service
After=network.target

[Service]
Type=simple
Environment="HF_TOKEN=${HF_TOKEN}"
WorkingDirectory=/home/ubuntu/personaplex
ExecStart=/usr/bin/python3 -m moshi.server --host 0.0.0.0 --port 8998
Restart=always

[Install]
WantedBy=multi-user.target
SERVICE

sudo systemctl enable personaplex
sudo systemctl start personaplex
EOF
```

### 5. Auto-Scaling Logic

```typescript
// Auto-scaling configuration
interface AutoScalingConfig {
  metrics: {
    // Scale up triggers
    scaleUpThresholds: {
      concurrentSessions: number;    // e.g., 80% of capacity
      queueDepth: number;            // Pending session requests
      latency: number;               // P95 latency in ms
    };

    // Scale down triggers
    scaleDownThresholds: {
      concurrentSessions: number;    // e.g., 20% of capacity
      idleTime: number;              // Minutes without activity
    };
  };

  scaling: {
    minInstances: number;            // Minimum running instances
    maxInstances: number;            // Maximum instances
    cooldownPeriod: number;          // Seconds between scale events
    scaleUpStep: number;             // Instances to add per event
    scaleDownStep: number;           // Instances to remove per event
  };

  scheduling: {
    // Predictive scaling based on time
    peakHours: { start: number; end: number; minInstances: number }[];
  };
}

// Example configuration
const scalingConfig: AutoScalingConfig = {
  metrics: {
    scaleUpThresholds: {
      concurrentSessions: 0.8,       // 80% capacity
      queueDepth: 5,                  // 5 pending sessions
      latency: 500,                   // 500ms P95
    },
    scaleDownThresholds: {
      concurrentSessions: 0.2,       // 20% capacity
      idleTime: 10,                   // 10 minutes idle
    },
  },
  scaling: {
    minInstances: 0,
    maxInstances: 10,
    cooldownPeriod: 300,             // 5 minutes
    scaleUpStep: 2,
    scaleDownStep: 1,
  },
  scheduling: {
    peakHours: [
      { start: 9, end: 12, minInstances: 3 },   // Morning peak
      { start: 18, end: 22, minInstances: 5 },  // Evening peak
    ],
  },
};
```

### 6. Cost Optimization Strategies

```
┌─────────────────────────────────────────────────────────────┐
│                 COST OPTIMIZATION STRATEGIES                 │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  1. SCALE TO ZERO                                           │
│     - Use serverless for variable workloads                 │
│     - Cold start: 60-120s (acceptable for non-realtime)     │
│     - Keep warm pool for latency-sensitive traffic          │
│                                                              │
│  2. SPOT/PREEMPTIBLE INSTANCES                              │
│     - 60-80% cost savings                                   │
│     - Handle interruptions gracefully                       │
│     - Use for non-critical/overflow traffic                 │
│                                                              │
│  3. RESERVED CAPACITY                                       │
│     - Use for predictable base load                         │
│     - 30-40% savings with commitments                       │
│     - Lambda Labs reserved instances                        │
│                                                              │
│  4. RIGHT-SIZE GPUS                                         │
│     - A10 (24GB): 1 session, $0.50/hr                      │
│     - A100 (40GB): 2-3 sessions, $1.10/hr                  │
│     - H100 (80GB): 4-6 sessions, $2.50/hr                  │
│     - Calculate cost per session                            │
│                                                              │
│  5. REGIONAL PRICING                                        │
│     - US regions typically cheapest                         │
│     - Route users to nearest available region               │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 7. Multi-Region Setup

```typescript
// Regional routing configuration
interface RegionalConfig {
  regions: {
    id: string;
    provider: 'runpod' | 'lambda' | 'modal';
    endpoint: string;
    priority: number;
    healthCheck: string;
  }[];

  routing: {
    strategy: 'latency' | 'cost' | 'availability';
    fallbackRegion: string;
    healthCheckInterval: number;
  };
}

const regionalConfig: RegionalConfig = {
  regions: [
    {
      id: 'us-east',
      provider: 'runpod',
      endpoint: 'https://us-east.personaplex.api',
      priority: 1,
      healthCheck: '/health',
    },
    {
      id: 'us-west',
      provider: 'lambda',
      endpoint: 'https://us-west.personaplex.api',
      priority: 2,
      healthCheck: '/health',
    },
    {
      id: 'eu-central',
      provider: 'runpod',
      endpoint: 'https://eu.personaplex.api',
      priority: 3,
      healthCheck: '/health',
    },
  ],
  routing: {
    strategy: 'latency',
    fallbackRegion: 'us-east',
    healthCheckInterval: 30,
  },
};
```

### 8. Deployment Commands

```bash
# RunPod Serverless Deployment
# 1. Build and push image
docker build -t personaplex:latest .
docker tag personaplex:latest your-registry/personaplex:latest
docker push your-registry/personaplex:latest

# 2. Create serverless endpoint
runpodctl create endpoint \
    --name personaplex \
    --image your-registry/personaplex:latest \
    --gpu A100 \
    --min-workers 0 \
    --max-workers 10

# 3. Configure environment
runpodctl env set HF_TOKEN=$HF_TOKEN

# 4. Deploy
runpodctl deploy

# 5. Get endpoint URL
runpodctl endpoint list
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Cloud provider selection with justification
2. Complete deployment configuration
3. Container image and registry setup
4. Auto-scaling configuration
5. Cost estimate and optimization recommendations
6. Multi-region setup (if applicable)
7. Deployment script/commands
8. Monitoring and alerting setup
9. Rollback procedure
