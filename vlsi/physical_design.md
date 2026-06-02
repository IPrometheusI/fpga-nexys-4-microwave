# VLSI — Llevar `Micro` a silicio (flujo ASIC RTL→GDSII)

Guía paso a paso, **para macOS Apple Silicon (M-series)**, para sintetizar e
implementar físicamente el diseño `Micro` como un **ASIC** usando el flujo
open-source **OpenLane + PDK SkyWater Sky130**. El resultado es un `GDSII`
(`.gds`) — las máscaras del chip, listas para mandar a un *shuttle* (tape-out).

> Esta guía describe comandos de la documentación oficial de OpenLane. **No se
> ejecutó en este repo** (el flujo necesita ~30 GB de PDK/imágenes y Nix, que no
> están instalados aquí). Trátala como receta validada por su origen, no
> como algo ya corrido en esta máquina.

---

## 1. Antes de empezar: el RTL frente al silicio

El RTL ya viene **optimizado para síntesis**: la
antigua ROM `segment_table` se reemplazó por una función combinacional `seg7()`,
se eliminó el código muerto y los contadores se ajustaron a su ancho mínimo. Aun
así quedan detalles que conviene conocer (y son material honesto para un
informe). El flujo OpenLane igual va a **generar el GDS**, pero:

1. **Reset asíncrono `rst` (activo-alto).** El diseño expone un puerto `rst`: en
   alto fuerza, de forma asíncrona, el estado de arranque de **todos** los
   registros (reloj a 19:52:04, FSM en IDLE, cuentas a su valor por defecto). Así
   el estado inicial del silicio queda **garantizado** y ya no depende de los
   valores `initial`, que un ASIC genérico no respeta. Se eligió asíncrono (y no
   síncrono) porque varios registros se cargan con relojes derivados muy lentos
   (`clk_s` a 1 Hz): un reset síncrono tardaría hasta ~1 s en propagarse a esos
   dominios. El reset está **verificado** por la regresión Icarus (task
   `run_reset_test` en `testbench/micro_icarus_tb.sv`): asierta `rst` en plena
   actividad y comprueba que todos los registros visibles vuelven a su valor de
   arranque.
   → Para un tape-out con rigor conviene **sincronizar la des-aserción** de `rst`
   en cada dominio de reloj (*reset synchronizer*), para evitar violaciones de
   recovery/removal; la aserción puede seguir siendo asíncrona.

2. **Relojes derivados por división** (`clk_s`, `clk_out`, `clk_400`, …) con
   contadores grandes (`DIVISOR = 50_000_000` en `clock_segundos`). Para STA
   estricta deberían declararse como *generated clocks* en el SDC; esta guía usa
   el flujo básico (solo el reloj principal `clk`). Esos contadores son hoy el
   mayor consumidor de **área** del diseño.

3. **`clk` a 100 MHz en Sky130 (130 nm).** Es alcanzable para esta lógica, pero
   si la STA no cierra, se relaja `CLOCK_PERIOD` (ver más abajo).

Ninguna de estas impide **completar el flujo y obtener un GDS**; solo afectan la
calidad/realismo del resultado.

---

## 2. Qué vamos a usar

- **OpenLane 2** — orquesta el flujo RTL→GDSII (Yosys para síntesis, OpenROAD
  para floorplan/place/CTS/route, Magic/KLayout para GDS y DRC, Netgen para LVS).
- **Sky130 PDK** (`sky130A`, librería estándar `sky130_fd_sc_hd`).
- Config del diseño ya provista: **`vlsi/openlane/config.json`**.

Tu Mac (**M4, arm64, 16 GB, ~85 GB libres**) sirve. Usamos **Nix**: corre
**nativo en Apple Silicon** (sin emular x86, sin Docker).

---

## 3. Prerrequisitos comunes

```bash
# Ya tenés git, python3 y brew. Verificá espacio: el PDK + herramientas pesan ~25-30 GB.
df -h /
```

---

## 4. OpenLane 2 con Nix (nativo en Apple Silicon)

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

## 5. La configuración del diseño (`vlsi/openlane/config.json`)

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
- `rst` es un puerto de entrada normal (reset asíncrono activo-alto); el flujo
  básico no necesita declararlo en el SDC.

---

## 6. Qué mirar en los resultados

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

## 7. Si algo falla (atajos de diagnóstico)

- **Síntesis falla por los `` `include ``** → usa el RTL aplanado en un solo
  archivo: cambiá `VERILOG_FILES` a `["dir::../../testbench/eda_playground/design.sv"]`
  y quitá `VERILOG_INCLUDE_DIRS` (ese `design.sv` no usa includes).
- **Place sin convergencia / congestión** → bajá `FP_CORE_UTIL` a 30 y
  `PL_TARGET_DENSITY` a 0.35.
- **Setup violado** → subí `CLOCK_PERIOD`.
- **El área crece más de lo esperado** → revisá los contadores de los divisores de
  reloj (`DIVISOR = 50_000_000` infiere ~26 bits por cada uno); son el mayor
  consumidor de área. Reducir el set de relojes derivados es la palanca principal.

---

## 8. Próximo nivel: fabricarlo de verdad

- **Tiny Tapeout** (<https://tinytapeout.com>) — la vía más barata y accesible para
  tape-out real de diseños pequeños en Sky130 (shuttle compartido). Requiere
  adaptar el diseño a su plantilla de pines y a su límite de área (recortar los
  contadores de los divisores de reloj es lo primero).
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
