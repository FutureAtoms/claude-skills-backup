# /pi-service - Systemd Service Creation

Create systemd services for Raspberry Pi Python scripts with automatic restart.

## Service Template

```
/pi-service Create a systemd service for my sensor monitoring script
```

Generates:

```ini
# /etc/systemd/system/sensor-monitor.service
[Unit]
Description=Sensor Monitoring Service
After=network.target

[Service]
Type=simple
User=pi
Group=pi
WorkingDirectory=/home/pi/projects/sensor-monitor
ExecStart=/usr/bin/python3 /home/pi/projects/sensor-monitor/main.py
Restart=always
RestartSec=10
StandardOutput=append:/var/log/sensor-monitor.log
StandardError=append:/var/log/sensor-monitor.error.log

# Resource limits
MemoryMax=256M
CPUQuota=50%

# Security hardening
ProtectSystem=strict
ProtectHome=read-only
PrivateTmp=true
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
```

## Service Types

### Simple Service (Default)

For long-running scripts:

```ini
Type=simple
ExecStart=/usr/bin/python3 /path/to/script.py
Restart=always
```

### Oneshot Service

For startup scripts that run once:

```ini
Type=oneshot
ExecStart=/usr/bin/python3 /path/to/setup.py
RemainAfterExit=yes
```

### Forking Service

For scripts that daemonize:

```ini
Type=forking
PIDFile=/run/myservice.pid
ExecStart=/path/to/daemon.py
```

## Installation Script

```
/pi-service Generate installation script for the service
```

Generates:

```bash
#!/bin/bash
# install-service.sh

SERVICE_NAME="sensor-monitor"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
LOG_DIR="/var/log"

echo "Installing ${SERVICE_NAME} service..."

# Copy service file
sudo cp "${SERVICE_NAME}.service" "${SERVICE_FILE}"

# Set permissions
sudo chmod 644 "${SERVICE_FILE}"

# Create log files
sudo touch "${LOG_DIR}/${SERVICE_NAME}.log"
sudo touch "${LOG_DIR}/${SERVICE_NAME}.error.log"
sudo chown pi:pi "${LOG_DIR}/${SERVICE_NAME}.log"
sudo chown pi:pi "${LOG_DIR}/${SERVICE_NAME}.error.log"

# Reload systemd
sudo systemctl daemon-reload

# Enable service to start on boot
sudo systemctl enable "${SERVICE_NAME}"

# Start service
sudo systemctl start "${SERVICE_NAME}"

# Check status
sudo systemctl status "${SERVICE_NAME}"

echo "Service installed and started!"
echo "Commands:"
echo "  sudo systemctl status ${SERVICE_NAME}"
echo "  sudo systemctl restart ${SERVICE_NAME}"
echo "  sudo journalctl -u ${SERVICE_NAME} -f"
```

## Service Management

### Common Commands

```bash
# Check status
sudo systemctl status sensor-monitor

# Start/stop/restart
sudo systemctl start sensor-monitor
sudo systemctl stop sensor-monitor
sudo systemctl restart sensor-monitor

# Enable/disable on boot
sudo systemctl enable sensor-monitor
sudo systemctl disable sensor-monitor

# View logs
sudo journalctl -u sensor-monitor -f
sudo journalctl -u sensor-monitor --since "1 hour ago"

# Reload after changes
sudo systemctl daemon-reload
```

## Environment Variables

```
/pi-service Create service with environment variables
```

Generates:

```ini
[Service]
# Inline environment
Environment="API_KEY=secret123"
Environment="LOG_LEVEL=INFO"

# Or from file
EnvironmentFile=/home/pi/projects/myapp/.env
```

## GPIO Access

For services needing GPIO access:

```ini
[Service]
User=root
# Or add user to gpio group and use:
# User=pi
# SupplementaryGroups=gpio i2c spi
```

## Timer-Based Services

```
/pi-service Create a timer to run script every 5 minutes
```

Generates:

```ini
# /etc/systemd/system/backup.timer
[Unit]
Description=Run backup every 5 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=5min
Unit=backup.service

[Install]
WantedBy=timers.target
```

```ini
# /etc/systemd/system/backup.service
[Unit]
Description=Backup Service

[Service]
Type=oneshot
ExecStart=/home/pi/scripts/backup.sh
```

Enable timer:

```bash
sudo systemctl enable backup.timer
sudo systemctl start backup.timer
sudo systemctl list-timers
```

## Watchdog Integration

```ini
[Service]
Type=notify
WatchdogSec=30s
Restart=on-watchdog

# In Python script:
# from systemd.daemon import notify
# notify('WATCHDOG=1')  # Call periodically
```

## Usage Examples

### Sensor Monitor

```
/pi-service Create service for sensor_monitor.py with auto-restart
```

### Web Server

```
/pi-service Create service for Flask app on port 5000
```

### Scheduled Task

```
/pi-service Create timer to run cleanup.py daily at midnight
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** raspberry-pi
- **Extension:** chipos-raspberry-pi
