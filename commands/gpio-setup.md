# /gpio-setup - GPIO Pin Configuration

Configure Raspberry Pi GPIO pins with safety checks and best practices.

## GPIO Pin Reference

### Raspberry Pi 4/5 Pinout

```
                    3.3V  (1) (2)  5V
               GPIO2/SDA  (3) (4)  5V
               GPIO3/SCL  (5) (6)  GND
                  GPIO4   (7) (8)  GPIO14/TXD
                    GND   (9) (10) GPIO15/RXD
                 GPIO17  (11) (12) GPIO18/PWM0
                 GPIO27  (13) (14) GND
                 GPIO22  (15) (16) GPIO23
                   3.3V  (17) (18) GPIO24
          GPIO10/MOSI   (19) (20) GND
           GPIO9/MISO   (21) (22) GPIO25
          GPIO11/SCLK   (23) (24) GPIO8/CE0
                    GND  (25) (26) GPIO7/CE1
              GPIO0/ID   (27) (28) GPIO1/ID
                  GPIO5  (29) (30) GND
                  GPIO6  (31) (32) GPIO12/PWM0
            GPIO13/PWM1  (33) (34) GND
            GPIO19/MISO  (35) (36) GPIO16
                 GPIO26  (37) (38) GPIO20/MOSI
                    GND  (39) (40) GPIO21/SCLK
```

## Safety Checks

### Before Configuration

1. **Identify special-purpose pins:**
   - GPIO2/3: I2C (SDA/SCL)
   - GPIO14/15: UART (TXD/RXD)
   - GPIO7-11: SPI
   - GPIO0/1: ID EEPROM

2. **Check current usage:**

   ```bash
   gpio readall  # or pinout command
   ```

3. **Never exceed:**
   - 3.3V on any GPIO
   - 16mA per GPIO
   - 50mA total for all GPIOs

## gpiozero Examples

### LED Control

```
/gpio-setup Configure GPIO17 for an LED with safe current limiting
```

Generates:

```python
# led_control.py
from gpiozero import LED
from signal import pause

# GPIO17 with a 330Ω resistor for 3.3V LED
# Current = (3.3V - 2V) / 330Ω ≈ 4mA (safe)
led = LED(17)

def blink_led():
    """Blink LED with 0.5s on/off cycle."""
    led.blink(on_time=0.5, off_time=0.5)

def set_brightness(value: float):
    """Set LED brightness (0.0 to 1.0)."""
    # Note: Requires PWM-capable pin or software PWM
    led.value = value

if __name__ == "__main__":
    blink_led()
    pause()  # Keep running until Ctrl+C
```

### Button Input

```
/gpio-setup Configure GPIO18 for a button with pull-up resistor
```

Generates:

```python
# button_input.py
from gpiozero import Button
from signal import pause

# GPIO18 with internal pull-up resistor
# Button connects GPIO to GND when pressed
button = Button(18, pull_up=True, bounce_time=0.1)

def on_button_pressed():
    print("Button pressed!")

def on_button_released():
    print("Button released!")

def on_button_held():
    print("Button held for 2 seconds!")

button.when_pressed = on_button_pressed
button.when_released = on_button_released
button.when_held = on_button_held  # Requires hold_time parameter

if __name__ == "__main__":
    print("Waiting for button press (GPIO18)...")
    pause()
```

### PWM Motor Control

```
/gpio-setup Configure GPIO12 for PWM motor control
```

Generates:

```python
# motor_pwm.py
from gpiozero import PWMOutputDevice
from time import sleep

# GPIO12 is hardware PWM capable
motor = PWMOutputDevice(12, frequency=1000)

def set_speed(speed: float):
    """Set motor speed (0.0 to 1.0)."""
    motor.value = max(0.0, min(1.0, speed))

def ramp_up(duration: float = 2.0, steps: int = 20):
    """Gradually increase speed."""
    for i in range(steps + 1):
        set_speed(i / steps)
        sleep(duration / steps)

def stop():
    """Stop motor safely."""
    motor.value = 0

if __name__ == "__main__":
    try:
        ramp_up()
        sleep(1)
        stop()
    finally:
        motor.close()
```

## Pin Mode Configuration

| Mode   | Use Case           | Library                    |
| ------ | ------------------ | -------------------------- |
| Input  | Buttons, switches  | `gpiozero.Button`          |
| Output | LEDs, relays       | `gpiozero.LED`             |
| PWM    | Motors, dimmers    | `gpiozero.PWMOutputDevice` |
| I2C    | Sensors, displays  | `smbus2`                   |
| SPI    | High-speed sensors | `spidev`                   |
| UART   | Serial devices     | `pyserial`                 |

## Safety Warnings

### DO NOT:

- Connect GPIO directly to 5V (will damage Pi)
- Exceed 16mA per pin without transistor
- Short GPIO to GND when configured as output
- Use GPIO0/1 (reserved for HAT EEPROM)

### ALWAYS:

- Use current-limiting resistors for LEDs
- Use pull-up/pull-down resistors for inputs
- Use transistors/MOSFETs for high-current loads
- Disconnect hardware before changing wiring

## Usage Examples

### Simple LED

```
/gpio-setup Create an LED blink script for GPIO17
```

### Multi-Button

```
/gpio-setup Configure 4 buttons on GPIO17, 18, 22, 23 with callbacks
```

### Motor + Direction

```
/gpio-setup Create DC motor control with GPIO12 (PWM) and GPIO16 (direction)
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** raspberry-pi
- **Extension:** chipos-raspberry-pi
