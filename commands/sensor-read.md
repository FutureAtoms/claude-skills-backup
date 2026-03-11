# /sensor-read - Sensor Integration

Read from common Raspberry Pi sensors with proper library integration.

## Supported Sensors

| Sensor   | Type                   | Interface | Library                          |
| -------- | ---------------------- | --------- | -------------------------------- |
| DHT11/22 | Temperature/Humidity   | GPIO      | `adafruit-circuitpython-dht`     |
| BMP280   | Pressure/Temperature   | I2C       | `adafruit-circuitpython-bmp280`  |
| BME280   | Pressure/Temp/Humidity | I2C       | `adafruit-circuitpython-bme280`  |
| DS18B20  | Temperature            | 1-Wire    | `w1thermsensor`                  |
| HC-SR04  | Ultrasonic Distance    | GPIO      | `gpiozero`                       |
| MCP3008  | ADC (Analog)           | SPI       | `adafruit-circuitpython-mcp3xxx` |
| MPU6050  | Accelerometer/Gyro     | I2C       | `mpu6050-raspberrypi`            |
| PIR      | Motion                 | GPIO      | `gpiozero`                       |

## Temperature/Humidity Sensors

### DHT22 (AM2302)

```
/sensor-read Create a DHT22 temperature/humidity reader
```

Generates:

```python
# dht22_sensor.py
import time
import board
import adafruit_dht

# Initialize DHT22 on GPIO4 (pin 7)
# Pull-up resistor: 10kΩ between DATA and VCC
dht = adafruit_dht.DHT22(board.D4)

def read_temperature_humidity():
    """Read temperature and humidity from DHT22."""
    try:
        temperature_c = dht.temperature
        humidity = dht.humidity

        if humidity is not None and temperature_c is not None:
            return {
                "temperature_c": temperature_c,
                "temperature_f": temperature_c * 9/5 + 32,
                "humidity": humidity
            }
        else:
            return None
    except RuntimeError as e:
        # DHT sensors can fail occasionally, retry
        print(f"Reading failed: {e}")
        return None

def monitor(interval: float = 2.0):
    """Continuously monitor sensor readings."""
    while True:
        reading = read_temperature_humidity()
        if reading:
            print(f"Temp: {reading['temperature_c']:.1f}°C "
                  f"({reading['temperature_f']:.1f}°F), "
                  f"Humidity: {reading['humidity']:.1f}%")
        time.sleep(interval)

if __name__ == "__main__":
    try:
        monitor()
    finally:
        dht.exit()
```

### BMP280 (Pressure/Temperature)

```
/sensor-read Create a BMP280 barometric pressure reader
```

Generates:

```python
# bmp280_sensor.py
import time
import board
import busio
import adafruit_bmp280

# Initialize I2C
i2c = busio.I2C(board.SCL, board.SDA)

# Initialize BMP280 (default address 0x76 or 0x77)
bmp280 = adafruit_bmp280.Adafruit_BMP280_I2C(i2c)

# Set sea level pressure for altitude calculation (hPa)
bmp280.sea_level_pressure = 1013.25

def read_all():
    """Read all BMP280 values."""
    return {
        "temperature_c": bmp280.temperature,
        "pressure_hpa": bmp280.pressure,
        "altitude_m": bmp280.altitude
    }

def monitor(interval: float = 1.0):
    """Continuously monitor sensor readings."""
    while True:
        reading = read_all()
        print(f"Temp: {reading['temperature_c']:.1f}°C, "
              f"Pressure: {reading['pressure_hpa']:.2f} hPa, "
              f"Altitude: {reading['altitude_m']:.1f} m")
        time.sleep(interval)

if __name__ == "__main__":
    monitor()
```

## Distance Sensor

### HC-SR04 Ultrasonic

```
/sensor-read Create an HC-SR04 distance sensor reader
```

Generates:

```python
# hcsr04_sensor.py
from gpiozero import DistanceSensor
from time import sleep

# HC-SR04 wiring:
# - VCC → 5V
# - GND → GND
# - TRIG → GPIO23
# - ECHO → GPIO24 (through voltage divider: 1kΩ + 2kΩ)
sensor = DistanceSensor(echo=24, trigger=23, max_distance=4)

def read_distance_cm():
    """Read distance in centimeters."""
    return sensor.distance * 100

def read_distance_inches():
    """Read distance in inches."""
    return sensor.distance * 39.37

def monitor(interval: float = 0.5):
    """Continuously monitor distance."""
    while True:
        dist = read_distance_cm()
        print(f"Distance: {dist:.1f} cm")
        sleep(interval)

def wait_for_in_range(threshold_cm: float = 30.0):
    """Wait until object is within threshold."""
    sensor.threshold_distance = threshold_cm / 100
    sensor.wait_for_in_range()
    return read_distance_cm()

if __name__ == "__main__":
    try:
        monitor()
    except KeyboardInterrupt:
        pass
    finally:
        sensor.close()
```

## Analog Sensors (via MCP3008)

```
/sensor-read Read analog light sensor via MCP3008 ADC
```

Generates:

```python
# analog_sensor.py
import busio
import digitalio
import board
import adafruit_mcp3xxx.mcp3008 as MCP
from adafruit_mcp3xxx.analog_in import AnalogIn

# SPI setup
spi = busio.SPI(clock=board.SCK, MISO=board.MISO, MOSI=board.MOSI)
cs = digitalio.DigitalInOut(board.CE0)  # Chip select

# Create MCP3008 object
mcp = MCP.MCP3008(spi, cs)

# Create analog input channel on CH0
channel = AnalogIn(mcp, MCP.P0)

def read_raw():
    """Read raw ADC value (0-65535)."""
    return channel.value

def read_voltage():
    """Read voltage (0-3.3V)."""
    return channel.voltage

def read_percentage():
    """Read as percentage (0-100%)."""
    return (channel.value / 65535) * 100

if __name__ == "__main__":
    while True:
        print(f"Raw: {read_raw()}, "
              f"Voltage: {read_voltage():.2f}V, "
              f"Percent: {read_percentage():.1f}%")
        time.sleep(0.5)
```

## I2C Device Discovery

```bash
# Enable I2C in raspi-config
sudo raspi-config

# Scan for I2C devices
sudo i2cdetect -y 1
```

Common I2C addresses:

- `0x76`/`0x77`: BMP280, BME280
- `0x3C`/`0x3D`: OLED displays
- `0x68`: MPU6050, DS3231 RTC
- `0x20`-`0x27`: PCF8574 I/O expander

## Usage Examples

### Temperature Logger

```
/sensor-read Create a DHT22 temperature logger to CSV file
```

### Weather Station

```
/sensor-read Read BME280 and log pressure, temp, humidity every minute
```

### Distance Alert

```
/sensor-read Alert when HC-SR04 detects object closer than 20cm
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** raspberry-pi
- **Extension:** chipos-raspberry-pi
