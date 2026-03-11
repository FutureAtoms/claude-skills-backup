---
name: personaplex-deploy-local
description: Deploy PersonaPlex to self-hosted GPU infrastructure with Docker and monitoring
argument-hint: "<deployment-config> (e.g., \"A100 server with nginx\", \"Docker Compose with monitoring\")"
allowed-tools: Read, Write, Glob, Grep, Bash
---

# Deploy Local

Deploy PersonaPlex to self-hosted GPU infrastructure for: $ARGUMENTS

## Expert Knowledge

You are a local deployment specialist with expertise in:
- NVIDIA GPU server configuration
- Docker and container orchestration
- SSL/TLS certificate management
- Network configuration and firewalls
- System monitoring and logging
- Process management (systemd, supervisor)

## Local Deployment Principles

### 1. Deployment Architecture

```
┌─────────────────────────────────────────────────────────────┐
│               LOCAL DEPLOYMENT ARCHITECTURE                  │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │                 REVERSE PROXY                        │   │
│  │                 (nginx/caddy)                        │   │
│  │  ┌─────────┐  ┌─────────┐  ┌─────────┐             │   │
│  │  │ :443    │  │ :8998   │  │ Health  │             │   │
│  │  │ HTTPS   │  │ WSS     │  │ Check   │             │   │
│  │  └────┬────┘  └────┬────┘  └────┬────┘             │   │
│  └───────┼────────────┼────────────┼───────────────────┘   │
│          │            │            │                        │
│  ┌───────▼────────────▼────────────▼───────────────────┐   │
│  │              PERSONAPLEX SERVICE                     │   │
│  │  ┌─────────────────────────────────────────────┐    │   │
│  │  │  Container: personaplex:latest               │    │   │
│  │  │  ├── WebSocket Server (:8998)               │    │   │
│  │  │  ├── Mimi Audio Pipeline                    │    │   │
│  │  │  ├── PersonaPlex 7B Model                   │    │   │
│  │  │  └── Persona Manager                        │    │   │
│  │  └─────────────────────────────────────────────┘    │   │
│  └──────────────────────────┬──────────────────────────┘   │
│                             │                               │
│  ┌──────────────────────────▼──────────────────────────┐   │
│  │                 GPU (A100/H100)                      │   │
│  │  VRAM: 40-80GB | CUDA 12.x | Driver 535+           │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Dockerfile

```dockerfile
# PersonaPlex Production Dockerfile
FROM nvidia/cuda:12.1-devel-ubuntu22.04

# Install system dependencies
RUN apt-get update && apt-get install -y \
    python3.11 \
    python3-pip \
    libopus-dev \
    portaudio19-dev \
    ffmpeg \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Clone PersonaPlex
RUN git clone https://github.com/NVIDIA/personaplex.git .

# Install Python dependencies
RUN pip install --no-cache-dir moshi/. && \
    pip install --no-cache-dir uvicorn gunicorn

# Create directories
RUN mkdir -p /app/personas /app/logs /app/ssl

# Copy startup script
COPY scripts/start-server.sh /app/start-server.sh
RUN chmod +x /app/start-server.sh

# Environment variables
ENV PERSONAPLEX_HOST=0.0.0.0
ENV PERSONAPLEX_PORT=8998
ENV PERSONAPLEX_PERSONA_DIR=/app/personas
ENV PYTHONUNBUFFERED=1

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8998/health || exit 1

# Expose port
EXPOSE 8998

# Start server
CMD ["/app/start-server.sh"]
```

### 3. Docker Compose

```yaml
# docker-compose.yml
version: '3.8'

services:
  personaplex:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: personaplex
    restart: unless-stopped
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: 1
              capabilities: [gpu]
    ports:
      - "8998:8998"
    environment:
      - HF_TOKEN=${HF_TOKEN}
      - PERSONAPLEX_HOST=0.0.0.0
      - PERSONAPLEX_PORT=8998
      - PERSONAPLEX_PRECISION=bf16
      - PERSONAPLEX_CPU_OFFLOAD=${CPU_OFFLOAD:-false}
      - CUDA_VISIBLE_DEVICES=0
    volumes:
      - ./personas:/app/personas
      - ./logs:/app/logs
      - ./ssl:/app/ssl
      - huggingface_cache:/root/.cache/huggingface
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8998/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 120s
    logging:
      driver: "json-file"
      options:
        max-size: "100m"
        max-file: "5"

  nginx:
    image: nginx:alpine
    container_name: personaplex-nginx
    restart: unless-stopped
    ports:
      - "443:443"
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
    depends_on:
      - personaplex

volumes:
  huggingface_cache:
```

### 4. Nginx Configuration

```nginx
# nginx.conf
events {
    worker_connections 1024;
}

http {
    upstream personaplex {
        server personaplex:8998;
    }

    # Redirect HTTP to HTTPS
    server {
        listen 80;
        server_name _;
        return 301 https://$host$request_uri;
    }

    server {
        listen 443 ssl http2;
        server_name _;

        ssl_certificate /etc/nginx/ssl/cert.pem;
        ssl_certificate_key /etc/nginx/ssl/key.pem;
        ssl_protocols TLSv1.2 TLSv1.3;

        # WebSocket endpoint
        location /v1/conversation {
            proxy_pass http://personaplex;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_read_timeout 3600s;
            proxy_send_timeout 3600s;
        }

        # REST API
        location /api/ {
            proxy_pass http://personaplex;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }

        # Health check
        location /health {
            proxy_pass http://personaplex;
        }
    }
}
```

### 5. Startup Script

```bash
#!/bin/bash
# start-server.sh

set -e

# Wait for GPU to be ready
echo "Checking GPU availability..."
nvidia-smi || { echo "GPU not available"; exit 1; }

# Download model if not cached
echo "Checking model weights..."
python3 -c "
from huggingface_hub import snapshot_download
snapshot_download('nvidia/personaplex-7b-v1', local_dir_use_symlinks=False)
"

# Start PersonaPlex server
echo "Starting PersonaPlex server..."
python3 -m moshi.server \
    --host ${PERSONAPLEX_HOST:-0.0.0.0} \
    --port ${PERSONAPLEX_PORT:-8998} \
    --ssl ${PERSONAPLEX_SSL_DIR:-/app/ssl} \
    ${PERSONAPLEX_CPU_OFFLOAD:+--cpu-offload}
```

### 6. Systemd Service (Alternative to Docker)

```ini
# /etc/systemd/system/personaplex.service
[Unit]
Description=PersonaPlex Full-Duplex AI Service
After=network.target

[Service]
Type=simple
User=personaplex
Group=personaplex
WorkingDirectory=/opt/personaplex
Environment="HF_TOKEN=your_token"
Environment="CUDA_VISIBLE_DEVICES=0"
ExecStart=/opt/personaplex/venv/bin/python -m moshi.server \
    --host 0.0.0.0 \
    --port 8998 \
    --ssl /opt/personaplex/ssl
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

### 7. SSL Certificate Setup

```bash
# Generate self-signed certificate (development)
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout ssl/key.pem \
    -out ssl/cert.pem \
    -subj "/CN=personaplex.local"

# Or use Let's Encrypt (production)
certbot certonly --standalone \
    -d your-domain.com \
    --agree-tos \
    -m your-email@example.com
```

### 8. Monitoring Setup

```yaml
# prometheus.yml addition
scrape_configs:
  - job_name: 'personaplex'
    static_configs:
      - targets: ['localhost:8998']
    metrics_path: '/metrics'
```

```bash
# Health check script
#!/bin/bash
# health-check.sh

ENDPOINT="https://localhost:8998/health"
RESPONSE=$(curl -sk -w "%{http_code}" -o /dev/null "$ENDPOINT")

if [ "$RESPONSE" = "200" ]; then
    echo "PersonaPlex is healthy"
    exit 0
else
    echo "PersonaPlex health check failed: $RESPONSE"
    exit 1
fi
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Complete Dockerfile optimized for the hardware
2. Docker Compose configuration
3. Nginx/reverse proxy configuration
4. SSL certificate setup commands
5. Startup and health check scripts
6. Systemd service file (if applicable)
7. Monitoring integration
8. Deployment commands step-by-step
9. Troubleshooting guide
