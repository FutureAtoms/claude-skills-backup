# /pi-dashboard - Monitoring Dashboard

Generate simple monitoring dashboards for Raspberry Pi projects.

## Dashboard Types

### Flask + Chart.js Dashboard

```
/pi-dashboard Create a sensor monitoring dashboard
```

Generates:

```python
# dashboard/app.py
from flask import Flask, render_template, jsonify
from datetime import datetime
import threading
import time

app = Flask(__name__)

# Sensor data storage (in-memory)
sensor_data = {
    "temperature": [],
    "humidity": [],
    "timestamps": []
}

MAX_POINTS = 100  # Keep last 100 readings

def collect_sensor_data():
    """Background thread to collect sensor data."""
    import board
    import adafruit_dht

    dht = adafruit_dht.DHT22(board.D4)

    while True:
        try:
            temp = dht.temperature
            humidity = dht.humidity

            if temp is not None and humidity is not None:
                timestamp = datetime.now().strftime("%H:%M:%S")

                sensor_data["temperature"].append(temp)
                sensor_data["humidity"].append(humidity)
                sensor_data["timestamps"].append(timestamp)

                # Keep only last MAX_POINTS
                if len(sensor_data["temperature"]) > MAX_POINTS:
                    sensor_data["temperature"] = sensor_data["temperature"][-MAX_POINTS:]
                    sensor_data["humidity"] = sensor_data["humidity"][-MAX_POINTS:]
                    sensor_data["timestamps"] = sensor_data["timestamps"][-MAX_POINTS:]

        except Exception as e:
            print(f"Sensor error: {e}")

        time.sleep(2)

@app.route("/")
def index():
    return render_template("index.html")

@app.route("/api/data")
def get_data():
    return jsonify(sensor_data)

@app.route("/api/latest")
def get_latest():
    if sensor_data["temperature"]:
        return jsonify({
            "temperature": sensor_data["temperature"][-1],
            "humidity": sensor_data["humidity"][-1],
            "timestamp": sensor_data["timestamps"][-1]
        })
    return jsonify({})

if __name__ == "__main__":
    # Start sensor collection thread
    collector = threading.Thread(target=collect_sensor_data, daemon=True)
    collector.start()

    # Run Flask app
    app.run(host="0.0.0.0", port=5000, debug=False)
```

### HTML Template

```html
<!-- dashboard/templates/index.html -->
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Raspberry Pi Dashboard</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }
      body {
        font-family:
          -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        background: #1a1a2e;
        color: #eee;
        padding: 20px;
      }
      h1 {
        margin-bottom: 20px;
        color: #00d4ff;
      }
      .cards {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 20px;
        margin-bottom: 30px;
      }
      .card {
        background: #16213e;
        border-radius: 12px;
        padding: 20px;
        text-align: center;
      }
      .card h2 {
        font-size: 0.9rem;
        opacity: 0.7;
        margin-bottom: 10px;
      }
      .card .value {
        font-size: 2.5rem;
        font-weight: bold;
      }
      .card.temp .value {
        color: #ff6b6b;
      }
      .card.humidity .value {
        color: #4ecdc4;
      }
      .chart-container {
        background: #16213e;
        border-radius: 12px;
        padding: 20px;
        height: 400px;
      }
    </style>
  </head>
  <body>
    <h1>Sensor Dashboard</h1>

    <div class="cards">
      <div class="card temp">
        <h2>Temperature</h2>
        <div class="value" id="temp-value">--</div>
        <div>°C</div>
      </div>
      <div class="card humidity">
        <h2>Humidity</h2>
        <div class="value" id="humidity-value">--</div>
        <div>%</div>
      </div>
    </div>

    <div class="chart-container">
      <canvas id="chart"></canvas>
    </div>

    <script>
      const ctx = document.getElementById("chart").getContext("2d");
      const chart = new Chart(ctx, {
        type: "line",
        data: {
          labels: [],
          datasets: [
            {
              label: "Temperature (°C)",
              data: [],
              borderColor: "#ff6b6b",
              tension: 0.3,
              fill: false,
            },
            {
              label: "Humidity (%)",
              data: [],
              borderColor: "#4ecdc4",
              tension: 0.3,
              fill: false,
            },
          ],
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          scales: {
            y: { beginAtZero: false },
          },
        },
      });

      async function updateData() {
        try {
          const res = await fetch("/api/data");
          const data = await res.json();

          // Update chart
          chart.data.labels = data.timestamps;
          chart.data.datasets[0].data = data.temperature;
          chart.data.datasets[1].data = data.humidity;
          chart.update("none");

          // Update cards
          if (data.temperature.length > 0) {
            document.getElementById("temp-value").textContent =
              data.temperature[data.temperature.length - 1].toFixed(1);
            document.getElementById("humidity-value").textContent =
              data.humidity[data.humidity.length - 1].toFixed(1);
          }
        } catch (e) {
          console.error("Failed to fetch data:", e);
        }
      }

      // Initial load and refresh every 2 seconds
      updateData();
      setInterval(updateData, 2000);
    </script>
  </body>
</html>
```

## Terminal Dashboard (Rich)

```
/pi-dashboard Create a terminal-based dashboard
```

Generates:

```python
# terminal_dashboard.py
from rich.console import Console
from rich.live import Live
from rich.table import Table
from rich.panel import Panel
from rich.layout import Layout
import time

console = Console()

def create_layout():
    layout = Layout()
    layout.split_column(
        Layout(name="header", size=3),
        Layout(name="main"),
        Layout(name="footer", size=3)
    )
    layout["main"].split_row(
        Layout(name="sensors"),
        Layout(name="chart")
    )
    return layout

def get_sensor_panel(temp: float, humidity: float):
    table = Table(show_header=False, box=None)
    table.add_column("Label", style="cyan")
    table.add_column("Value", style="bold")
    table.add_row("Temperature", f"{temp:.1f}°C")
    table.add_row("Humidity", f"{humidity:.1f}%")
    return Panel(table, title="[bold]Sensors[/bold]")

def get_chart_panel(history: list):
    # Simple ASCII chart
    if not history:
        return Panel("No data", title="[bold]History[/bold]")

    max_val = max(history)
    min_val = min(history)
    range_val = max_val - min_val or 1

    lines = []
    for val in history[-20:]:
        bar_len = int((val - min_val) / range_val * 30)
        lines.append("█" * bar_len)

    return Panel("\n".join(lines), title="[bold]Temperature[/bold]")

def main():
    layout = create_layout()
    temp_history = []

    with Live(layout, refresh_per_second=1, console=console):
        while True:
            # Simulate sensor reading (replace with actual sensor)
            import random
            temp = 22 + random.uniform(-2, 2)
            humidity = 50 + random.uniform(-5, 5)
            temp_history.append(temp)

            layout["header"].update(
                Panel("[bold cyan]Raspberry Pi Monitor[/bold cyan]")
            )
            layout["sensors"].update(get_sensor_panel(temp, humidity))
            layout["chart"].update(get_chart_panel(temp_history))
            layout["footer"].update(
                Panel(f"[dim]Updated: {time.strftime('%H:%M:%S')}[/dim]")
            )

            time.sleep(1)

if __name__ == "__main__":
    main()
```

## Usage Examples

### Simple Sensor Dashboard

```
/pi-dashboard Create a dashboard for DHT22 temperature and humidity
```

### Multi-Sensor

```
/pi-dashboard Create a dashboard for temperature, pressure, and light sensors
```

### System Monitor

```
/pi-dashboard Create a system stats dashboard (CPU, memory, disk, network)
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** raspberry-pi
- **Extension:** chipos-raspberry-pi
