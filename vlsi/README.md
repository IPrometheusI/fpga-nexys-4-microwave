# VLSI — Llevar `Micro` a silicio (flujo ASIC RTL→GDSII)

Guía paso a paso, **para macOS Apple Silicon (M-series)**, para sintetizar e
implementar físicamente el diseño `Micro` como un **ASIC** usando el flujo
open-source **OpenLane + PDK SkyWater Sky130**.

> Esta guía describe comandos de la documentación oficial de OpenLane. **No se
> ejecutó en este repo** (el flujo necesita ~30 GB de PDK/imágenes y Docker/Nix
> que no están instalados aquí). Trátala como receta validada por su origen, no
> como algo ya corrido en esta máquina.

---

## 0. FPGA ≠ ASIC — qué estás haciendo

Hay **dos** caminos físicos distintos para este RTL, no los confundas:

| | **FPGA** (lo original del proyecto) | **ASIC** (esta guía, carpeta `vlsi/`) |
|---|---|---|
| Herramienta | Xilinx Vivado | OpenLane + Sky130 |
| Resultado | `bitstream` (.bit) | `GDSII` (.gds) — las máscaras del chip |
| "Fabricar" | Cargar el .bit en la **Nexys 4** | Mandar el .gds a un **shuttle** (Sky130) |
| Reprogramable | Sí | No — es silicio físico |

Si lo que querés es **verlo funcionar en tu placa**, ese es el flujo FPGA (Vivado),
no este. Esta carpeta es para **diseñar el chip propiamente dicho** (tape-out).

---

## 1. Antes de empezar: limitaciones del RTL para ASIC

El diseño nació para FPGA, así que hay cosas que **funcionan en FPGA pero no se
traducen directo a silicio**. El flujo OpenLane igual va a **generar el GDS**,
pero conviene que las conozcas (y son material honesto para un informe):

1. **No hay señal de reset.** Los registros se inicializan con `reg = valor`
   (p.ej. `state = 4'd5`). En FPGA eso lo aplica el *Global Set/Reset* al cargar
   el bitstream; en un **ASIC genérico no existe ese mecanismo**, así que esos
   valores iniciales **no garantizan** el estado de arranque del silicio. Para un
   tape-out real habría que **añadir un puerto `rst`** y resetear los FF.
   → Para *este ejercicio de flujo*, OpenLane sintetiza igual (Yosys ignora o
   aproxima los `initial`), pero el chip arrancaría en estado indefinido.

2. **`segment_table` (963 entradas × 10 bits).** Es una ROM grande y muy
   redundante (los dígitos 0–9 repetidos cientos de veces). Se sintetiza como
   lógica/ROM → ocupa **área** y puede alargar la síntesis. Funciona, pero no es
   eficiente para silicio.

3. **Relojes derivados por división** (`clk_s`, `clk_out`, `clk_400`, …) con
   contadores enormes (`DIVISOR = 50_000_000`). Para STA estricta deberían
   declararse como *generated clocks* en el SDC; esta guía usa el flujo básico
   (solo el reloj principal `clk`). Los contadores grandes también suman área.

4. **`clk` a 100 MHz en Sky130 (130 nm).** Es alcanzable para esta lógica, pero
   si la STA no cierra, se relaja `CLOCK_PERIOD` (ver más abajo).

Ninguna de estas impide **completar el flujo y obtener un GDS**; solo afectan la
calidad/realismo del resultado.

---

## 2. Qué vamos a usar

- **OpenLane 2** — orquesta el flujo RTL→GDSII (Yosys para síntesis, OpenROAD
  para floorplan/place/CTS/route, Magic/KLayout para GDS y DRC, Netgen para LVS).
- **Sky130 PDK** (`sky130A`, librería estándar `sky130_fd_sc_hd`).
- Config del diseño ya provista: **`vlsi/openlane/config.json`**.

Tu Mac (**M4, arm64, 16 GB, ~85 GB libres**) sirve. Recomiendo la ruta **Nix**
porque corre **nativo en Apple Silicon** (sin emular x86, mucho más rápido).

---

## 3. Prerrequisitos comunes

```bash
# Ya tenés git, python3 y brew. Verificá espacio: el PDK + herramientas pesan ~25-30 GB.
df -h /
```

---

## 4. Ruta A (recomendada para M4) — OpenLane 2 con Nix

Nix instala todas las herramientas compiladas para `aarch64-darwin`: **sin Docker,
sin emulación**.

### 4.1 Instalar Nix

```bash
# Instalador de Determinate Systems (manejo limpio en macOS, fácil de desinstalar)
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
# Cerrá y reabrí la terminal para cargar Nix en el PATH.
nix --version
```

### 4.2 Clonar OpenLane 2 y entrar al entorno

```bash
cd ~/   # o donde prefieras
git clone https://github.com/efabless/openlane2.git
cd openlane2

# Entra a un shell con TODAS las herramientas (Yosys, OpenROAD, Magic, etc.).
# La primera vez descarga el PDK y los binarios desde el cache de Nix (~20-30 min).
nix-shell
```

> Si Nix pregunta por *substituters* / *trusted keys*, aceptá los de
> `openlane.cachix.org` (los indica la propia documentación) para bajar binarios
> precompilados en vez de compilarlos.

### 4.3 Correr el flujo sobre nuestro diseño

Dentro del `nix-shell` (y desde la raíz del repo del microondas):

```bash
# Ruta al config de ESTE repo:
openlane /ruta/al/repo/fpga-nexys-4-microwave/vlsi/openlane/config.json
```

Eso corre el flujo completo. Al terminar verás un directorio `runs/` junto al
config con todos los resultados.

---

## 5. Ruta B (alternativa) — Docker vía Colima (emulación x86)

Si preferís Docker en vez de Nix. En Apple Silicon, las imágenes de OpenLane son
x86, así que se emulan (más lento, pero funciona para un diseño de este tamaño).

```bash
# Docker CLI + máquina Linux liviana (Colima), todo por brew
brew install colima docker

# VM en modo x86_64 para las imágenes de OpenLane (emulación). Dale RAM:
colima start --arch x86_64 --cpu 4 --memory 10 --disk 60

docker info   # confirmá que responde
```

Luego, con OpenLane 2 en modo dockerizado:

```bash
cd ~/ && git clone https://github.com/efabless/openlane2.git && cd openlane2
python3 -m venv venv && source venv/bin/activate
pip install openlane

# El flag --dockerized usa la imagen con todas las herramientas:
openlane --dockerized /ruta/al/repo/.../vlsi/openlane/config.json
```

> Nota M4: si una herramienta crashea bajo emulación, esa es la señal para pasarte
> a la **Ruta A (Nix)**, que es nativa.

---

## 6. La configuración del diseño (`vlsi/openlane/config.json`)

Ya está lista. Lo esencial:

```json
{
  "DESIGN_NAME": "Micro",
  "VERILOG_FILES": ["dir::../../rtl/Micro.v"],
  "VERILOG_INCLUDE_DIRS": ["dir::../../rtl"],
  "CLOCK_PORT": "clk",
  "CLOCK_PERIOD": 10,
  "FP_CORE_UTIL": 40,
  "PL_TARGET_DENSITY": 0.45
}
```

- `VERILOG_FILES` + `VERILOG_INCLUDE_DIRS`: `Micro.v` incluye los módulos hoja por
  nombre (`` `include "timer.v" ``), así que Yosys necesita `rtl/` en el include
  path — exactamente como en simulación (`-I rtl`).
- `CLOCK_PERIOD: 10` ns = 100 MHz. **Si la STA reporta violaciones de setup**,
  subilo (p.ej. `20` = 50 MHz) y volvé a correr.
- `FP_CORE_UTIL` / `PL_TARGET_DENSITY`: dejan que OpenLane dimensione el área
  automáticamente (40 % de utilización). Si el place falla por congestión, bajá
  la utilización (p.ej. `FP_CORE_UTIL: 30`).

---

## 7. Qué mirar en los resultados

Tras correr, dentro de `runs/<fecha>/` (OpenLane 2):

| Archivo / carpeta | Qué te dice |
|---|---|
| `final/gds/Micro.gds` | **El layout final** del chip (ábrelo con KLayout) |
| `final/def/`, `final/lef/` | Vistas físicas para integración |
| `*-yosys*/` reports | Área y celdas tras **síntesis** |
| `*-openroad-stapostpnr*/` | **Timing** final (setup/hold, slack) |
| `*-magic-drc*/` o `*-klayout-drc*/` | **DRC** (reglas de diseño) — debe dar 0 |
| `*-netgen-lvs*/` | **LVS** (layout vs esquemático) — debe coincidir |
| `metrics.csv` / `*.json` | Resumen: área, WNS/TNS, densidad, violaciones |

Ver el GDS:

```bash
brew install --cask klayout
klayout runs/<fecha>/final/gds/Micro.gds
```

**Criterio de "salió bien" para este ejercicio:** el flujo llega a `final/gds`
con **DRC y LVS limpios**. Las violaciones de *timing* son aceptables como
hallazgo (y se discuten relajando el reloj o anotando los dominios derivados).

---

## 8. Si algo falla (atajos de diagnóstico)

- **Síntesis falla por los `` `include ``** → usa el RTL aplanado en un solo
  archivo: cambiá `VERILOG_FILES` a `["dir::../../testbench/eda_playground/design.sv"]`
  y quitá `VERILOG_INCLUDE_DIRS` (ese `design.sv` no usa includes).
- **Place sin convergencia / congestión** → bajá `FP_CORE_UTIL` a 30 y
  `PL_TARGET_DENSITY` a 0.35.
- **Setup violado** → subí `CLOCK_PERIOD`.
- **La ROM `segment_table` explota el área/tiempo** → es esperable; es la mayor
  oportunidad de optimización del RTL (reemplazarla por un decodificador de 7
  segmentos real en vez de una tabla de 963 entradas).

---

## 9. Próximo nivel: fabricarlo de verdad

- **Tiny Tapeout** (<https://tinytapeout.com>) — la vía más barata y accesible para
  tape-out real de diseños pequeños en Sky130 (shuttle compartido). Requiere
  adaptar el diseño a su plantilla de pines y a su límite de área (la
  `segment_table` y la falta de reset habría que resolverlas primero).
- **Efabless / Google MPW** (cuando hay shuttles abiertos) — para diseños más
  grandes con el harness Caravel.

---

## Resumen del flujo

```
rtl/Micro.v (+ rtl/*.v)
        │  Yosys (síntesis)            → netlist de celdas Sky130
        ▼
   OpenROAD (floorplan → place → CTS → route)
        │
        ▼
   Magic/KLayout (streaming a GDS) + DRC + LVS
        ▼
   vlsi/openlane/runs/<fecha>/final/gds/Micro.gds   ← el chip
```
