# LYNK

Cohete de 83 cm, 56 mm de diámetro y 868 g con ordenador de vuelo propio, sistema propio de eyección de paracaídas y estación de tierra en tiempo real. Construido y volado dos veces con un motor comercial TSP F35 (proyecto de primer curso, 2024-2025).

![LYNK en la rampa](media/lynk_launch_pad.jpg)

> Estado: primera versión de la documentación. Lo marcado como **[PENDIENTE]** son datos que debe aportar el autor. El código y los diseños son lo que se construyó y voló. Los únicos cambios en el código son la corrección de tres errores de compilación en dos sketches y una condición invertida en el arranque del barómetro del ordenador de vuelo, con los originales en `firmware/as-found/` (ver [`docs/known-issues.md`](docs/known-issues.md), en inglés).

## Resultados clave

| | Vuelo 1 | Vuelo 2 (31/08/2025) |
|---|---|---|
| Motor | TSP F35 (COTS) | TSP F35 (COTS) |
| Apogeo medido (barómetro, log de la SD) | **104,7 m** | **119,6 m** |
| Despliegue de drogue y paracaídas principal | exitoso | exitoso |
| Vídeo | sin publicar | vídeo desde tierra |

- Apogeo simulado con el mismo motor (OpenRocket, viento 2 m/s): **252-264 m**. Los apogeos medidos son el 41 % y el 47 % del simulado.
- Vídeos (YouTube, no listados):
  - [Vuelo 2: despegue](https://youtu.be/0wTBQJIgon4)
  - [Vuelo 2: despegue en cámara lenta](https://youtu.be/cvg7FQELW3I)
  - [Prueba de eyección de la ojiva](https://youtu.be/HRDgLyhUwyw)
  - [Telemetría y navegación (estación de tierra)](https://youtu.be/CnoWWIO85ps)
- Extractos en GIF: [despegue del vuelo 2](media/flight2_liftoff_slowmo.gif), [ascenso y estela](media/flight2_ascent_trail.gif).

![Altitud medida frente a simulada](media/altitude_vs_simulation.png)

## Arquitectura

![Arquitectura del sistema LYNK](docs/diagrams/architecture.svg)

*Fuente editable: [`docs/diagrams/architecture.drawio`](docs/diagrams/architecture.drawio) (se abre con draw.io / diagrams.net).*

- **Mecánica** (`hardware/mechanical/`): fuselaje impreso en 3D, ojiva ojival, 4 aletas, soporte de motor impreso y tubos unidos con bulkheads. Eyección propia con servo y muelles sobre la ojiva. En vuelo no se usó ninguna carga de eyección: las piezas "ejection charge" del CAD son de una prueba en tierra de lo que haría la carga de eyección del propio motor tras consumirse. Ensamblaje final en STEP (`cad/CONJUNTO COHETE COMPLETO.stp`) y en Solid Edge, planos, piezas del ensamblaje y STL. Masa total: 868 g (cifra del autor).
- **Aviónica** (`hardware/pcb/`): Arduino Nano en una PCB propia through-hole (EasyEDA) con barómetro BMP280 (I2C 0x76), IMU MPU6050 y radio nRF24L01. Servo en el pin 3. La actitud (roll y pitch) sale de un filtro complementario (0,98 giróscopo / 0,02 acelerómetro). **El apogeo lo detecta el barómetro**: salta cuando la altura cae 5 m respecto al máximo.

![Placa de aviónica montada](media/pcb_assembled.jpg)

- **Firmware** (`firmware/`): ordenador de vuelo, receptor de tierra (cuenta atrás con tira NeoPixel y salida de igniter), segundo Arduino Nano dentro del cohete que recibe por UART `altura,roll,pitch` y lo guarda en SD cada 0,5 s (el código de logging no cabía en la memoria del primero) y sketches de prueba.
- **Estación de tierra** (`ground-station/`): interfaz en Processing con altura y actitud 3D en vivo, cuenta atrás, lift-off, mando de eyección, gráficas y exportación a CSV.

## Simulado frente a real

| | Apogeo |
|---|---|
| OpenRocket Simulation 12, TSP F35 | 252-253 m |
| OpenRocket Simulation 13, TSP F35 | 264 m |
| Vuelo 1, medido | 104,7 m |
| Vuelo 2, medido | 119,6 m |

Lo que muestran los datos (medido):
- Ambos vuelos llegan al apogeo unos 5 s tras el despegue en los logs, frente a unos 7,3 s en la simulación.
- El descenso desde el apogeo es de ~10 m/s (vuelo 1) y ~8 m/s (vuelo 2), cercano a los ~10 m/s simulados. La recuperación funcionó.
- Con el cohete en la rampa la IMU marca ~25° de pitch (vuelo 1) y ~37° de roll (vuelo 2): es la orientación del sensor, no el ángulo de lanzamiento.
- El tiempo del log es sintético (0,5 s por línea escrita), así que es aproximado.

Hipótesis principal del autor, **sin comprobar**: **desalineación de las aletas**, que se pegaron a mano; cualquier desalineación añade rozamiento e induce giro, y resta altura. Otras hipótesis, también **sin comprobar**: (1) el motor entregó menos impulso que la curva `TSP_F35.eng` (una curva trazada, no medida); (2) el cohete real era más pesado o tenía más rozamiento que el modelo; (3) separación temprana o despliegue parcial cerca del burnout; (4) viento y rampa distintos de lo simulado; (5) desfase del barómetro durante el ascenso rápido.

**[PENDIENTE: medidas que respalden la hipótesis de las aletas (fotos, masa real, impulso del motor). Se podría mirar el roll/pitch registrado en vuelo para ver si hay giro.]**

Para regenerar la gráfica y la tabla: `python data/analyze_flights.py`.

## Cómo reproducirlo

OpenRocket (`simulation/lynk.ork`), Solid Edge o los STL, EasyEDA (importar los `.json`), Arduino IDE (RadioHead, Adafruit BMP280, Adafruit NeoPixel, I2Cdev/MPU6050, Servo, SD), Processing (abrir `ground-station/lynk_ground_station/lynk_ground_station.pde` y ajustar el índice del puerto serie) y Python 3 con matplotlib y openpyxl.

## Licencia y contacto

Código: MIT ([`LICENSE`](LICENSE)). Documentación, diseños, datos y medios: CC BY 4.0 ([`LICENSE-DOCS.md`](LICENSE-DOCS.md)). El material de terceros (fuentes, librerías) mantiene su licencia.

Autor: Alejandro Ariza ([Sxtvrn](https://github.com/Sxtvrn)).

- Correo: ariser.contacta@gmail.com
- LinkedIn: [alejandro-ariza-serrano](https://www.linkedin.com/in/alejandro-ariza-serrano-280824401)
