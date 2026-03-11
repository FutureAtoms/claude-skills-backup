---
name: livekit-deployment
description: Deploy LiveKit agents to LiveKit Cloud or self-hosted infrastructure with scaling and monitoring
argument-hint: "<deployment requirements>"
allowed-tools: Read, Write, Bash(lk, docker, kubectl), Glob, Grep
---

# LiveKit Deployment

Deploy and scale LiveKit agents: $ARGUMENTS

## Expert Knowledge

You are a LiveKit deployment specialist with expertise in:
- LiveKit Cloud deployment
- Self-hosted infrastructure
- Container orchestration
- Scaling strategies
- Monitoring and observability

## Deployment Options

| Option | Setup | Scaling | Cost |
|--------|-------|---------|------|
| LiveKit Cloud | Instant | Automatic | Usage-based |
| Self-Hosted | Manual | Manual/Auto | Infrastructure |
| Hybrid | Mixed | Mixed | Optimized |

## LiveKit Cloud Deployment

### Prerequisites

```bash
# Install LiveKit CLI
brew install livekit/tap/livekit-cli  # macOS
# or
curl -sSL https://get.livekit.io/cli | bash

# Login to LiveKit Cloud
lk cloud login

# Create project
lk cloud create my-project
```

### Deploy Agent

```bash
# Navigate to agent directory
cd my-agent

# Create deployment
lk agent create --name my-voice-agent

# Deploy
lk agent deploy --name my-voice-agent

# View deployment status
lk agent list

# View logs
lk agent logs --name my-voice-agent

# Update deployment
lk agent update --name my-voice-agent

# Delete deployment
lk agent delete --name my-voice-agent
```

### Configuration (livekit-agent.yaml)

```yaml
name: my-voice-agent
version: "1.0"

build:
  dockerfile: Dockerfile
  context: .

runtime:
  min_instances: 1
  max_instances: 10

environment:
  OPENAI_API_KEY: ${secrets.OPENAI_API_KEY}
  DEEPGRAM_API_KEY: ${secrets.DEEPGRAM_API_KEY}
```

### Manage Secrets

```bash
# Add secret
lk cloud secret set OPENAI_API_KEY sk-...

# List secrets
lk cloud secret list

# Delete secret
lk cloud secret delete OPENAI_API_KEY
```

## Dockerfile

### Python Agent

```dockerfile
FROM python:3.12-slim

WORKDIR /app

# Install uv
RUN pip install uv

# Copy dependency files
COPY pyproject.toml uv.lock ./

# Install dependencies
RUN uv sync --frozen --no-dev

# Copy agent code
COPY agent.py .
COPY *.py ./

# Download model files (VAD, etc.)
RUN uv run agent.py download-files

# Run agent
CMD ["uv", "run", "agent.py", "start"]
```

### Node.js Agent

```dockerfile
FROM node:20-slim

WORKDIR /app

# Copy package files
COPY package.json pnpm-lock.yaml ./

# Install dependencies
RUN npm install -g pnpm && pnpm install --frozen-lockfile

# Copy agent code
COPY . .

# Build TypeScript
RUN pnpm build

# Run agent
CMD ["node", "dist/agent.js", "start"]
```

## Self-Hosted: Docker Compose

```yaml
# docker-compose.yml
version: '3.8'

services:
  livekit:
    image: livekit/livekit-server:latest
    command: --config /etc/livekit.yaml --dev
    ports:
      - "7880:7880"  # HTTP
      - "7881:7881"  # RTC
      - "7882:7882/udp"  # RTC UDP
    volumes:
      - ./livekit.yaml:/etc/livekit.yaml

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

  egress:
    image: livekit/egress:latest
    environment:
      - EGRESS_CONFIG_FILE=/etc/egress.yaml
    volumes:
      - ./egress.yaml:/etc/egress.yaml

  ingress:
    image: livekit/ingress:latest
    environment:
      - INGRESS_CONFIG_FILE=/etc/ingress.yaml
    ports:
      - "1935:1935"  # RTMP
    volumes:
      - ./ingress.yaml:/etc/ingress.yaml

  voice-agent:
    build: ./agent
    environment:
      - LIVEKIT_URL=ws://livekit:7880
      - LIVEKIT_API_KEY=${LIVEKIT_API_KEY}
      - LIVEKIT_API_SECRET=${LIVEKIT_API_SECRET}
      - OPENAI_API_KEY=${OPENAI_API_KEY}
    depends_on:
      - livekit
```

### livekit.yaml

```yaml
port: 7880
rtc:
  tcp_port: 7881
  port_range_start: 50000
  port_range_end: 60000
  use_external_ip: true

redis:
  address: redis:6379

keys:
  your-api-key: your-api-secret

logging:
  level: info

webhook:
  urls:
    - https://your-server.com/webhook
```

## Self-Hosted: Kubernetes

### Deployment

```yaml
# agent-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: voice-agent
spec:
  replicas: 3
  selector:
    matchLabels:
      app: voice-agent
  template:
    metadata:
      labels:
        app: voice-agent
    spec:
      containers:
        - name: agent
          image: your-registry/voice-agent:latest
          env:
            - name: LIVEKIT_URL
              valueFrom:
                secretKeyRef:
                  name: livekit-secrets
                  key: url
            - name: LIVEKIT_API_KEY
              valueFrom:
                secretKeyRef:
                  name: livekit-secrets
                  key: api-key
            - name: LIVEKIT_API_SECRET
              valueFrom:
                secretKeyRef:
                  name: livekit-secrets
                  key: api-secret
            - name: OPENAI_API_KEY
              valueFrom:
                secretKeyRef:
                  name: ai-secrets
                  key: openai-key
          resources:
            requests:
              memory: "512Mi"
              cpu: "500m"
            limits:
              memory: "2Gi"
              cpu: "2"
```

### Horizontal Pod Autoscaler

```yaml
# agent-hpa.yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: voice-agent-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: voice-agent
  minReplicas: 2
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

### Secrets

```yaml
# secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: livekit-secrets
type: Opaque
stringData:
  url: wss://your-livekit.com
  api-key: your-api-key
  api-secret: your-api-secret

---
apiVersion: v1
kind: Secret
metadata:
  name: ai-secrets
type: Opaque
stringData:
  openai-key: sk-...
  deepgram-key: ...
```

## Scaling Strategies

### LiveKit Cloud

```yaml
# livekit-agent.yaml
runtime:
  min_instances: 2      # Always running
  max_instances: 50     # Scale limit
  scale_threshold: 0.7  # CPU threshold
```

### Self-Hosted

```python
# agent.py
from livekit.agents import AgentServer

server = AgentServer(
    create_session,
    # Worker configuration
    num_idle_processes=2,    # Pre-spawned workers
    max_concurrent_jobs=10,  # Jobs per worker
)

if __name__ == "__main__":
    server.run()
```

## Monitoring

### LiveKit Cloud Dashboard

- Session count
- Agent status
- Error rates
- Usage metrics
- Real-time logs

### Custom Metrics

```python
from livekit.agents import AgentSession

@RtcSession.factory
async def create_session(session: AgentSession):
    session_start = time.time()

    @session.on("session_ended")
    def on_end():
        duration = time.time() - session_start
        metrics.record_session_duration(duration)

    @session.on("error")
    def on_error(error):
        metrics.record_error(error)

    await session.start(...)
```

### Prometheus Metrics

```python
from prometheus_client import Counter, Histogram, start_http_server

sessions_total = Counter('agent_sessions_total', 'Total sessions')
session_duration = Histogram('agent_session_duration_seconds', 'Session duration')
errors_total = Counter('agent_errors_total', 'Total errors', ['type'])

# Start metrics server
start_http_server(8000)

@RtcSession.factory
async def create_session(session: AgentSession):
    sessions_total.inc()
    start_time = time.time()

    @session.on("session_ended")
    def on_end():
        session_duration.observe(time.time() - start_time)

    @session.on("error")
    def on_error(error):
        errors_total.labels(type=type(error).__name__).inc()

    await session.start(...)
```

## CI/CD Pipeline

### GitHub Actions

```yaml
# .github/workflows/deploy.yml
name: Deploy Agent

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Install LiveKit CLI
        run: curl -sSL https://get.livekit.io/cli | bash

      - name: Login to LiveKit Cloud
        run: lk cloud login --api-key ${{ secrets.LIVEKIT_CLOUD_API_KEY }}

      - name: Deploy Agent
        run: lk agent deploy --name my-voice-agent
```

## Health Checks

```python
from livekit.agents import AgentServer

class HealthCheckServer:
    def __init__(self, port=8080):
        self.port = port

    async def health_handler(self, request):
        return web.Response(text="OK", status=200)

    async def ready_handler(self, request):
        # Check dependencies
        if await self.check_livekit():
            return web.Response(text="Ready", status=200)
        return web.Response(text="Not Ready", status=503)

    async def start(self):
        app = web.Application()
        app.router.add_get("/health", self.health_handler)
        app.router.add_get("/ready", self.ready_handler)
        runner = web.AppRunner(app)
        await runner.setup()
        site = web.TCPSite(runner, "0.0.0.0", self.port)
        await site.start()
```

## Complete Example

```python
import logging
import os
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer

load_dotenv()
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)

class ProductionAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a production voice assistant.
            Be helpful, concise, and professional."""
        )

    async def on_enter(self):
        logging.info(f"Session started: {self.session.id}")
        await self.session.say("Hello! How can I help?")

    async def on_exit(self):
        logging.info(f"Session ended: {self.session.id}")

@RtcSession.factory
async def create_session(session: AgentSession):
    logging.info(f"Creating session in room: {session.room.name}")

    await session.start(
        agent=ProductionAgent(),
        stt="deepgram/nova-3",
        llm="openai/gpt-4o-mini",
        tts="cartesia/sonic",
    )

if __name__ == "__main__":
    server = AgentServer(
        create_session,
        num_idle_processes=2,
    )

    logging.info("Starting agent server")
    server.run()
```

## Best Practices

1. **Use LiveKit Cloud**: Simplest path to production
2. **Set resource limits**: Prevent runaway containers
3. **Enable health checks**: Reliable orchestration
4. **Monitor metrics**: Track performance and errors
5. **Automate deployments**: CI/CD for reliability

## Deliverables

For: $ARGUMENTS

Provide:
1. Deployment target selection
2. Dockerfile configuration
3. Orchestration setup
4. Scaling configuration
5. Monitoring setup
6. CI/CD pipeline
