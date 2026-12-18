## Arduino Uno & Mega 2560 Screw Hole Dimensions

Both the Arduino Uno and Arduino Mega 2560 use **3.2 mm (about 0.125 in.) mounting holes** sized for **M3-0.5 or UNC 4-40 screws and standoffs**.

### Hole Diameter and Fastener Specs
* **Mounting hole diameter:** 3.2 mm (~0.125 in.) across standard Uno and Mega 2560 boards.
* **Compatible hardware:** M3-0.5 metric or UNC 4-40 machine screws and standoffs.
* **Pre-tap drill sizes:** 2.5 mm for tapping M3-0.5 threads, or a #43 drill bit for tapping 4-40 threads.
* **Printable drilling template:** [Adafruit Arduino Hole Dimensions PDF](https://adafruit.com) (1:1 scale).

### Arduino Uno Hole Coordinates (4 Holes)
Measured from the left (USB) edge as `X = 0` and the bottom (power jack) edge as `Y = 0` on a 68.6 × 53.4 mm board:

| Hole position | X coordinate (mm / in.) | Y coordinate (mm / in.) |
| --- | --- | --- |
| Bottom-left (near power jack) | 14.0 mm (0.55 in.) | 2.5 mm (0.10 in.) |
| Top-left (near digital header) | 15.2 mm (0.60 in.) | 50.8 mm (2.00 in.) |
| Bottom-right (near analog header) | 66.0 mm (2.60 in.) | 7.6 mm (0.30 in.) |
| Top-right (near digital header) | 66.0 mm (2.60 in.) | 35.6 mm (1.40 in.) |

### Arduino Mega 2560 Hole Coordinates (6 Holes)
The Mega 2560 shares the same four left-side hole locations as the Uno and adds two holes toward the right end of the 101.6 × 53.3 mm board (measured from the left edge as `X = 0` and bottom edge as `Y = 0`, from Eagle PCB coordinates shared on [Reddit](https://reddit.com)):

| Hole position | X coordinate (mm / in.) | Y coordinate (mm / in.) |
| --- | --- | --- |
| Bottom-left (near power jack) | 13.97 mm (0.55 in.) | 2.54 mm (0.10 in.) |
| Top-left (near PWM header) | 15.24 mm (0.60 in.) | 50.80 mm (2.00 in.) |
| Mid-lower (shared Uno position) | 66.04 mm (2.60 in.) | 7.62 mm (0.30 in.) |
| Mid-upper (shared Uno position) | 66.04 mm (2.60 in.) | 35.56 mm (1.40 in.) |
| Top-right (end of PWM header) | 90.17 mm (3.55 in.) | 50.80 mm (2.00 in.) |
| Bottom-right (end of analog header) | 96.52 mm (3.80 in.) | 2.54 mm (0.10 in.) |

### Practical Clearance Note
* **Tight header clearance:** On both boards, the top-left hole at `(15.24, 50.80)` mm sits very close to the female pin header, so standard M3 or 4-40 screw heads and nuts often rub against the plastic housing.
* **Workarounds:** Use an M2.5 screw with a narrower head in that spot, file down a nylon M3 screw head, or leave that hole empty since the remaining holes hold the board securely.