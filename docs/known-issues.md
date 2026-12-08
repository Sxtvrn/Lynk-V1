# Known issues in the published code

This repository documents what was built and flown, not an improved version.
The files in `firmware/` and `ground-station/` are published as they were, **except for three compile errors and one inverted condition that were fixed** (below). The originals are kept in `firmware/as-found/` (as `.ino.txt`).
The fixes were not compiled by the repository maintainer's tooling: please build before use. Everything else listed here is unchanged behaviour.

## Changes made (compile fixes only)

| File | Original | Fixed |
|---|---|---|
| `flight-computer/intercom_nrf/intercom_nrf.ino`, line 191 | `latura_relativa` | `altura_relativa` |
| `flight-computer/intercom_nrf/intercom_nrf.ino`, line 199 | `ser4vo.write(10);` | `servo.write(10);` |
| `ground-receiver/receptor/receptor.ino`, line 42 | stray `/` after `if (!nrf24.init())` | removed |
| `flight-computer/intercom_nrf/intercom_nrf.ino`, BMP280 init (**behaviour change**) | `if (bmp.begin(0x76)) { ... while (1); }` (hung when the sensor was found) | `if (!bmp.begin(0x76)) { error; while (1); } else { "BMP OK" }` (stops only when the sensor is missing) |

## Flight computer (`firmware/flight-computer/intercom_nrf/intercom_nrf.ino`)

- **Which files are these.** They are the final versions: `intercom_nrf` (Nano with nRF24L01, BMP280 and MPU6050; it prints `altitude,roll,pitch` on the serial port, which is the UART link to the second Nano running `sdcard.ino`) and `receptor` (ground side). Their file dates (8-9 Sep 2025) are later than flight 2 (31 Aug 2025), so they were edited after the flights.
- **It did not compile as found** (fixed, see above). The file is probably not byte-for-byte what was uploaded to the board. [PENDING: confirm which version flew]
- The BMP280 init condition was inverted (it hung after a successful `bmp.begin`). Fixed, see above; this is the only functional change.
- Apogee detection is barometric: it triggers when the relative altitude falls more than 5 m below the maximum seen. The complementary filter (0.98 gyro / 0.02 accelerometer) is only used for roll and pitch.
- The first `nrf24.recv()` of `loop()` consumes incoming packets, so commands sent by the ground station (`eyeccion`, `reposicion`...) can be lost. The 32-byte buffer is also written at `buf[buflen]`, which can overflow.
- The vertical axis is chosen at every loop from the axis with the largest acceleration, which can flip the axis mapping during flight.

## Ground receiver (`firmware/ground-receiver/receptor/receptor.ino`)

- Did not compile as found: a stray `/` at the end of `if (!nrf24.init())` (fixed, see above).
- The igniter output (pin 3) is set HIGH after the countdown and is never set LOW again.
- The physical button sets lift-off directly, with no arming step.

## Ground station (`ground-station/lynk_ground_station/`)

- `modo_emisor` / `modo_receptor` are written to the serial port on every frame (30 times per second).
- Charts scale the Y axis to 4 m while the labels say 100-400 m. "Velocity" is computed without dividing by dt (it equals the altitude change per sample) and the sensor-test indicators are never set to OK.
- `ground-station/prototypes/COHETE_3D_MOVIMIENTOS` is an early prototype that expects 5 fields and does not match the final protocol (4 fields: roll, pitch, altitude, lift-off flag).

## SD logger (`firmware/sd-logger/sdcard/sdcard.ino`)

- The time column is **synthetic**: 0.5 s is added for every line written. There is no real timestamp, so all times derived from the flight logs are approximate. Altitude is a barometric reading with no stated calibration.
- `Alt Max` is updated from every line received, including lines not written to the card, so it can be higher than the highest value in the `Altura` column (flight 2: 119.6 m vs 117.4 m).
