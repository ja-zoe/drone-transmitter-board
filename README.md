# Drone Transmitter Board

A KiCad project for a handheld drone transmitter (remote control) board built
around the Seeed Studio XIAO ESP32-S3. It wires up two joysticks, toggle
switches, an OLED display, and battery power for the controller.

![Board top view](images/board-top.png)

![Board layout](images/board-layout.svg)

## Overview

* **MCU:** Seeed Studio XIAO ESP32-S3 (J6)
* **ADC:** ADS1115 I2C ADC module (J1) for reading the joystick axes, with
  I2C pull-ups R1 (SDA) and R2 (SCL)
* **Joysticks:** left and right stick connections (J7 to J14), horizontal and
  vertical axes each
* **Switches:** SPDT and SP3T toggle switch connections (J2 to J5, J15 to J21,
  J25 to J27)
* **Display:** OLED header (J23)
* **Power:** battery input (J24/J28/J29) with MPM3610 buck converter module
  (J22), battery voltage divider R3/R4 (390k/100k)
* **Arming:** ARM switch connections (J30/J31)

## Board specs

| Property | Value |
|---|---|
| Dimensions | 41.0 × 46.0 mm |
| Mounting holes | 4×, 35 × 40 mm spacing |
| Thickness | 1.6 mm |
| Layers | 2 |

<details>
<summary>Bottom view</summary>

![Board bottom view](images/board-bottom.png)

</details>

## Files

* `drone-transmitter-board.kicad_pro` - KiCad project
* `drone-transmitter-board.kicad_sch` - schematic
* `drone-transmitter-board.kicad_pcb` - PCB layout

Open with KiCad 9 or newer.

## Regenerating the board images

The images in `images/` are generated with the KiCad CLI (3D renders plus a
layer-stacked SVG layout view). Regenerate them with:

```sh
./scripts/export-board-images.sh
```
