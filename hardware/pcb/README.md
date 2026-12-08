# Avionics PCB (EasyEDA)

Custom through-hole board designed in EasyEDA (editor 6.5.5). Files:

- `SCH_COHETE_2025-09-07.json`: schematic (EasyEDA project export)
- `PCB_PCB_COHETE_2025-09-07.json`: board layout (EasyEDA export)
- `pcb-logo.jpg`: logo used on the silkscreen

![Assembled board](../../media/pcb_assembled.jpg)

Components found in the schematic:

| Reference type | Part |
|---|---|
| Microcontroller | Arduino Nano (headers) |
| Barometer | BMP280 breakout |
| IMU | MPU6050 breakout |
| Radio | nRF24L01 adapter board |
| Diode | 1N5819 |
| Resistor | 220 ohm, 1/4 W, 5 % |
| LEDs | through-hole LED |
| Connectors | JST XHP 2-pin, 2.54 mm pin headers, 3-pin header |
| Capacitor | through-hole electrolytic (value: [PENDING]) |

How to open: import the `.json` files in EasyEDA (File > Open > EasyEDA source).

## Gerbers

`gerber/Gerber_PCB_PCB_COHETE_2025-09-07_2026-12-08.zip`: Gerber and drill files (top and bottom copper, silkscreen, solder mask, outline, PTH/NPTH drills). Board outline roughly 73.7 x 37.8 mm (read from the outline layer).

**These Gerbers were regenerated on 2026-12-08 with EasyEDA Pro 2.2.40.8 from the 2025-09-07 design.** They are not guaranteed to be byte-identical to the files that were sent to the manufacturer for the flown board. [PENDING: confirm the board design matches the flown board.]

[PENDING: BOM with exact values (e.g. electrolytic capacitor value) and part links. The `.rar` copies of the JSON exports are not included because they duplicate the JSON.]
