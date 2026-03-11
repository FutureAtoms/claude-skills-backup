# /pi-deploy - Deploy to Raspberry Pi

Deploy code to Raspberry Pi via SSH with rsync and service management.

## Deployment Workflow

```
/pi-deploy Deploy this project to my Raspberry Pi
```

Generates:

```bash
#!/bin/bash
# deploy.sh

set -e

# Configuration
PI_HOST="${PI_HOST:-raspberrypi.local}"
PI_USER="${PI_USER:-pi}"
PI_PATH="${PI_PATH:-/home/pi/projects/$(basename $(pwd))}"
SERVICE_NAME="${SERVICE_NAME:-myapp}"

echo "🚀 Deploying to ${PI_USER}@${PI_HOST}:${PI_PATH}"

# 1. Sync files
echo "📦 Syncing files..."
rsync -avz --delete \
    --exclude '.git' \
    --exclude '__pycache__' \
    --exclude '*.pyc' \
    --exclude 'venv' \
    --exclude '.venv' \
    --exclude 'node_modules' \
    --exclude '.env.local' \
    ./ "${PI_USER}@${PI_HOST}:${PI_PATH}/"

# 2. Install dependencies
echo "📚 Installing dependencies..."
ssh "${PI_USER}@${PI_HOST}" << 'ENDSSH'
cd "${PI_PATH}"
if [ -f requirements.txt ]; then
    pip3 install -r requirements.txt --user
fi
if [ -f package.json ]; then
    npm install --production
fi
ENDSSH

# 3. Restart service if exists
echo "🔄 Restarting service..."
ssh "${PI_USER}@${PI_HOST}" << ENDSSH
if systemctl is-active --quiet "${SERVICE_NAME}"; then
    sudo systemctl restart "${SERVICE_NAME}"
    echo "Service ${SERVICE_NAME} restarted"
else
    echo "Service ${SERVICE_NAME} not found, skipping restart"
fi
ENDSSH

echo "✅ Deployment complete!"
```

## SSH Key Setup

```
/pi-deploy Generate SSH key setup instructions
```

Generates:

```bash
#!/bin/bash
# setup-ssh.sh

PI_HOST="${1:-raspberrypi.local}"
PI_USER="${2:-pi}"

echo "Setting up SSH key authentication for ${PI_USER}@${PI_HOST}"

# Generate key if not exists
if [ ! -f ~/.ssh/id_ed25519 ]; then
    echo "Generating SSH key..."
    ssh-keygen -t ed25519 -C "deploy@$(hostname)" -f ~/.ssh/id_ed25519 -N ""
fi

# Copy key to Pi
echo "Copying key to Raspberry Pi..."
ssh-copy-id -i ~/.ssh/id_ed25519.pub "${PI_USER}@${PI_HOST}"

# Test connection
echo "Testing connection..."
ssh "${PI_USER}@${PI_HOST}" "echo 'SSH connection successful!'"

# Add to SSH config
echo "Adding to SSH config..."
cat >> ~/.ssh/config << EOF

Host pi
    HostName ${PI_HOST}
    User ${PI_USER}
    IdentityFile ~/.ssh/id_ed25519
EOF

echo "✅ SSH setup complete!"
echo "You can now connect with: ssh pi"
```

## Environment Configuration

```
/pi-deploy Create environment file sync for deployment
```

Generates:

```bash
#!/bin/bash
# sync-env.sh

PI_HOST="${PI_HOST:-pi}"
PI_PATH="${PI_PATH:-/home/pi/projects/myapp}"

# Check for .env file
if [ ! -f .env.production ]; then
    echo "❌ .env.production not found"
    echo "Create it with your production environment variables"
    exit 1
fi

echo "📤 Syncing environment file..."

# Securely copy environment file
scp .env.production "${PI_HOST}:${PI_PATH}/.env"

# Set permissions
ssh "${PI_HOST}" "chmod 600 ${PI_PATH}/.env"

echo "✅ Environment synced!"
```

## Makefile for Deployment

```
/pi-deploy Create a Makefile for common deployment tasks
```

Generates:

```makefile
# Makefile for Raspberry Pi deployment

PI_HOST ?= raspberrypi.local
PI_USER ?= pi
PI_PATH ?= /home/pi/projects/myapp
SERVICE_NAME ?= myapp

.PHONY: deploy sync restart logs status setup

# Full deployment
deploy: sync deps restart
	@echo "✅ Deployment complete!"

# Sync files only
sync:
	@echo "📦 Syncing files..."
	rsync -avz --delete \
		--exclude '.git' \
		--exclude '__pycache__' \
		--exclude '*.pyc' \
		--exclude 'venv' \
		--exclude '.venv' \
		--exclude 'node_modules' \
		./ $(PI_USER)@$(PI_HOST):$(PI_PATH)/

# Install dependencies
deps:
	@echo "📚 Installing dependencies..."
	ssh $(PI_USER)@$(PI_HOST) "cd $(PI_PATH) && pip3 install -r requirements.txt --user"

# Restart service
restart:
	@echo "🔄 Restarting service..."
	ssh $(PI_USER)@$(PI_HOST) "sudo systemctl restart $(SERVICE_NAME)"

# View logs
logs:
	ssh $(PI_USER)@$(PI_HOST) "sudo journalctl -u $(SERVICE_NAME) -f"

# Check status
status:
	ssh $(PI_USER)@$(PI_HOST) "sudo systemctl status $(SERVICE_NAME)"

# Initial setup (run once)
setup:
	@echo "🔧 Setting up project on Pi..."
	ssh $(PI_USER)@$(PI_HOST) "mkdir -p $(PI_PATH)"
	scp $(SERVICE_NAME).service $(PI_USER)@$(PI_HOST):/tmp/
	ssh $(PI_USER)@$(PI_HOST) "sudo mv /tmp/$(SERVICE_NAME).service /etc/systemd/system/"
	ssh $(PI_USER)@$(PI_HOST) "sudo systemctl daemon-reload"
	ssh $(PI_USER)@$(PI_HOST) "sudo systemctl enable $(SERVICE_NAME)"

# SSH into Pi
ssh:
	ssh $(PI_USER)@$(PI_HOST)

# Run command on Pi
run:
	ssh $(PI_USER)@$(PI_HOST) "cd $(PI_PATH) && $(CMD)"
```

## Continuous Deployment

```
/pi-deploy Create GitHub Actions workflow for Pi deployment
```

Generates:

```yaml
# .github/workflows/deploy.yml
name: Deploy to Raspberry Pi

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup SSH
        run: |
          mkdir -p ~/.ssh
          echo "${{ secrets.PI_SSH_KEY }}" > ~/.ssh/id_ed25519
          chmod 600 ~/.ssh/id_ed25519
          ssh-keyscan -H ${{ secrets.PI_HOST }} >> ~/.ssh/known_hosts

      - name: Deploy
        env:
          PI_HOST: ${{ secrets.PI_HOST }}
          PI_USER: ${{ secrets.PI_USER }}
          PI_PATH: ${{ secrets.PI_PATH }}
        run: |
          rsync -avz --delete \
            --exclude '.git' \
            --exclude '__pycache__' \
            ./ ${PI_USER}@${PI_HOST}:${PI_PATH}/

          ssh ${PI_USER}@${PI_HOST} "sudo systemctl restart myapp"
```

## Usage Examples

### Simple Deploy

```
/pi-deploy Deploy current project to Raspberry Pi at 192.168.1.50
```

### With Service

```
/pi-deploy Deploy and restart the sensor-monitor service
```

### Multi-Pi

```
/pi-deploy Create deployment script for 3 Raspberry Pis in cluster
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** raspberry-pi
- **Extension:** chipos-raspberry-pi
