# LYNK

An 83 cm, 56 mm diameter, 868 g model rocket with a custom flight computer, a custom parachute-ejection mechanism and a real-time ground station. Built and flown twice on a commercial TSP F35 motor (first-year project, 2024-2025).

![LYNK on the launch pad](media/lynk_launch_pad.jpg)

> Status: first flight-ready release of the documentation. Items marked **[PENDING]** are data the author still has to provide. The code and designs are what was built and flown. The only code changes are the fix of three compile errors in two sketches and one inverted sensor-init condition in the flight computer, with the originals kept in `firmware/as-found/` (see [`docs/known-issues.md`](docs/known-issues.md)).

## Key results

| | Flight 1 | Flight 2 (2025-08-31) |
|---|---|---|
| Motor | TSP F35 (COTS) | TSP F35 (COTS) |
| Measured apogee (barometer, SD log) | **104.7 m** | **119.6 m** |
| Drogue + main parachute deployment | successful | successful |
| Video | not published | ground video (see below) |

- Simulated apogee with the same motor (OpenRocket, 2 m/s wind): **252-264 m**. The measured apogees are 41 % and 47 % of the simulated one (see [Simulated vs. measured](#simulated-vs-measured)).
- Videos (YouTube, unlisted):
  - [Flight 2: lift-off](https://youtu.be/0wTBQJIgon4)
  - [Flight 2: lift-off in slow motion](https://youtu.be/cvg7FQELW3I)
  - [Nose cone ejection test](https://youtu.be/HRDgLyhUwyw)
  - [Telemetry and navigation (ground station)](https://youtu.be/CnoWWIO85ps)
- GIF excerpts: [flight 2 lift-off](media/flight2_liftoff_slowmo.gif), [flight 2 ascent and smoke trail](media/flight2_ascent_trail.gif).

![Measured vs simulated altitude](media/altitude_vs_simulation.png)

## System architecture

```
 ┌──────────────── rocket ────────────────┐         nRF24L01          ┌──── ground ────┐        USB serial        ┌──────────────┐
 │ BMP280 ─┐                              │   channel 2, 250 kbps,    │ nRF24L01       │                          │  Processing   │
 │ MPU6050 ┼─ I2C ─ Arduino Nano ─ servo  │ ◄──── 0 dBm, RadioHead ──►│ Arduino        │ ◄──────────────────────► │  ground       │
 │ nRF24L01┘          (pin 3, ejection)   │  telemetry / commands     │ (+NeoPixel     │  telemetry / commands    │  station      │
 └────────────────────────────────────────┘                           │  countdown,    │                          └──────────────┘
        (second Arduino Nano on the board receives the serial stream by UART and logs it to the SD card)           │  igniter out)  │
                                                                      └────────────────┘
```

### Mechanical (`hardware/mechanical/`)
- Airframe in 3D-printed PETG/PLA (materials per the OpenRocket model), ogive nose cone, 4 fins, 3D-printed motor mount and rings, tube sections joined by bulkheads.
- Own parachute-ejection system: servo-released, spring-loaded nose cone (spring holders, locking guide and servo mount are in the CAD). No ejection charge was flown. The "ejection charge" parts in the CAD are from a ground test of what the motor's own built-in ejection charge would do after burnout.
- Final assembly as a neutral **STEP** file (`cad/CONJUNTO COHETE COMPLETO.stp`), plus the native Solid Edge assembly (`.asm`), drawings (`PLANOS COHETE.dft`), the parts of the final assembly (`.par`) and STL files for printing (`stl/`). Total mass of the rocket: 868 g (author's figure).

### Avionics (`hardware/pcb/`)
- Arduino Nano on a custom through-hole PCB (EasyEDA; schematic, layout and Gerbers in `hardware/pcb/`) with BMP280 (barometer, I2C 0x76), MPU6050 (IMU, I2C) and an nRF24L01 radio. Servo on pin 3.
- Roll and pitch come from a complementary filter (0.98 gyro / 0.02 accelerometer).

![Assembled avionics board](media/pcb_assembled.jpg)

*The assembled board: Arduino Nano, MPU6050, BMP280 and the nRF24L01 radio with external antenna.*

- **Apogee detection is barometric**: it triggers when the altitude falls 5 m below the maximum recorded.

### Firmware (`firmware/`)
- `flight-computer`: sensors, filter, telemetry, apogee logic, servo, command handling.
- `ground-receiver`: radio link to the PC, launch countdown (NeoPixel strip), igniter output.
- `sd-logger`: a second Arduino Nano inside the rocket. The flight computer sends `altitude,roll,pitch` over UART and this board writes it to an SD card every 0.5 s. It is a separate board because the logging code did not fit in the first Nano's memory.
- `bench-tests`: MPU6050 and servo test sketches.

### Ground station (`ground-station/`)
Processing sketch with live altitude and attitude (3D rocket model), launch countdown and lift-off command, manual ejection / reset commands, flight charts and CSV export.

## Simulated vs. measured

| | Apogee |
|---|---|
| OpenRocket Simulation 12, TSP F35 | 252-253 m (exported run: 253.1 m) |
| OpenRocket Simulation 13, TSP F35 | 264 m |
| Flight 1, measured | 104.7 m |
| Flight 2, measured | 119.6 m |

What the data show (measured):
- Both flights reach apogee about 5 s after lift-off in the logs, versus about 7.3 s in the simulation, so the rocket lost energy early, not only near the top.
- Descent after apogee: about 10 m/s (flight 1) and 8 m/s (flight 2) on average, close to the 10 m/s the simulation predicts at ground hit. The recovery system worked as intended.
- At rest on the pad the IMU reads about 25° pitch in flight 1 and about 37° roll in flight 2; this is the sensor mounting/orientation, not the launch angle.
- Time axis caveat: the SD logger adds 0.5 s per written line, so times are approximate.

Main hypothesis of the author, **not verified**: **fin misalignment**. The fins were glued on by hand, so any misalignment would add drag and induce roll/pitch, costing altitude.

Other hypotheses, also **not verified**:
1. The real motor delivered less impulse than the thrust curve in `TSP_F35.eng` (the `.eng` file is a traced curve, not a measured one).
2. The real rocket was heavier or had more drag than the OpenRocket model (rough 3D-printed surface, launch lugs, gaps; real mass 868 g, to compare with the OpenRocket model).
3. Early separation or partial deployment of the recovery system near burnout.
4. The simulated wind/launch-rod settings differ from the real conditions.
5. Barometer offset or pressure disturbance during fast ascent (a logger with no real timestamps limits what can be proven).

[PENDING: supporting measurement for the fin-misalignment hypothesis, e.g. photos of the fins, rocket mass, motor impulse. The logged roll/pitch could be checked for in-flight rotation.]

Reproduce the plot and the summary table: `python data/analyze_flights.py` (needs `matplotlib`, `openpyxl`). Output: [`data/flight_summary.md`](data/flight_summary.md).

## How to reproduce

| What | Software |
|---|---|
| Rocket design | OpenRocket (`simulation/lynk.ork`, motor `simulation/TSP_F35.eng`) |
| CAD | Solid Edge (`.par`, `.asm`, `.dft`); STL files in `hardware/mechanical/stl/` |
| PCB | EasyEDA (import the `.json` files) |
| Firmware | Arduino IDE with RadioHead, Adafruit BMP280, Adafruit NeoPixel, I2Cdev/MPU6050, Servo, SD |
| Ground station | Processing 3/4 (open `ground-station/lynk_ground_station/lynk_ground_station.pde`; edit the serial port index in `setup()`) |
| Data analysis | Python 3 with matplotlib and openpyxl |

## License and contact

Code: MIT ([`LICENSE`](LICENSE)). Documentation, designs, data and media: CC BY 4.0 ([`LICENSE-DOCS.md`](LICENSE-DOCS.md)). Third-party material (fonts, libraries) keeps its own license.

Author: Alejandro Ariza ([Sxtvrn](https://github.com/Sxtvrn)), Coheteros US.

- Email: ariser.contacta@gmail.com
- LinkedIn: [alejandro-ariza-serrano](https://www.linkedin.com/in/alejandro-ariza-serrano-280824401)
