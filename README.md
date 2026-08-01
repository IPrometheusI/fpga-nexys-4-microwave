<div align="center">

# Controlador de microondas en FPGA

Control digital descrito en Verilog para la **Digilent Nexys 4**, con temporizadores, programas de cocción, selección de potencia y realimentación visual y sonora.

![Verilog](https://img.shields.io/badge/HDL-Verilog-1f6feb)
![FPGA](https://img.shields.io/badge/FPGA-Nexys%204-e01f27)
![Simulación](https://img.shields.io/badge/Icarus-58%20checks-2ea44f)
![Licencia](https://img.shields.io/badge/licencia-MIT-6e40c9)

[Informe del proyecto](reporte/main.pdf) · [Notas de diseño físico](vlsi/physical_design.md)

<img src="reporte/images/nexys_4_manual.jpg" width="820" alt="Asignación de controles del microondas en la Nexys 4">

<sub>Asignación de botones e interruptores sobre la tarjeta Nexys 4.</sub>

</div>

## Descripción

El módulo principal `Micro` integra un reloj de 24 horas, temporizadores manuales, programas predefinidos y tres niveles de potencia. La interfaz utiliza los ocho displays de siete segmentos, los LED, los pulsadores, los interruptores y la salida de audio de la tarjeta.

Entre sus funciones se incluyen:

- incrementos de 1, 10 y 60 segundos;
- programas para descongelar, palomitas, mantequilla y pizza;
- ajuste de hora y minutos;
- selección de potencia baja, media o alta;
- señales sonoras y visuales durante y al finalizar la cocción.

## Máquina de estados

<p align="center">
  <img src="reporte/images/maquina_estados.png" width="720" alt="Máquina de estados del controlador de microondas">
  <br><sub>Control de espera, temporizadores, programas de comida y niveles de potencia.</sub>
</p>

La lógica se organiza alrededor de una máquina de estados que coordina las entradas del usuario, la cuenta regresiva y las salidas del sistema. Los módulos auxiliares se encargan de dividir el reloj, mantener la hora, multiplexar los displays y generar el audio.

## Simulación

La regresión rápida puede ejecutarse con Icarus Verilog:

```bash
iverilog -g2012 -Wall -I rtl -s micro_icarus_tb \
  -o /tmp/micro_icarus_tb.vvp rtl/Micro.v testbench/micro_icarus_tb.sv
vvp /tmp/micro_icarus_tb.vvp
```

El banco de pruebas completa **58 verificaciones sin errores** y termina con `ICARUS_PASS`.

## Exploración ASIC

El repositorio también incluye la configuración y una guía para llevar el mismo RTL por un flujo **OpenLane + SkyWater Sky130**. Esta parte se conserva como exploración y receta reproducible; no representa un *tape-out* validado desde este repositorio.

<p align="center">
  <img src="reporte/images/micro_physical_layout.png" width="640" alt="Vista del diseño físico del controlador Micro">
  <br><sub>Vista de referencia del diseño físico incluida en el informe.</sub>
</p>

## Autores

Maickol A. Fernández Obando y Yerbis Vargas Morales — Escuela de Ingeniería Electrónica, Tecnológico de Costa Rica.

## Licencia

Distribuido bajo la [licencia MIT](LICENSE).
