# EDA Playground — UVM (Aldec Riviera-PRO)

Paquete listo para correr el testbench UVM del simulador de microondas en
[EDA Playground](https://www.edaplayground.com/) con **Aldec Riviera-PRO**.

EDA Playground trabaja con dos paneles de un solo archivo (Design y Testbench) y
no expone sistema de archivos ni `-I`, por lo que el RTL —que en el repo vive
modularizado en `rtl/` (un módulo por archivo + master con `` `include ``)— se
**aplana** aquí en un único `design.sv`.

## Archivos

| Archivo         | Va en el panel de EDA Playground | Origen |
|-----------------|----------------------------------|--------|
| `design.sv`     | **Design** (derecha)             | generado: `rtl/*.v` concatenado |
| `testbench.sv`  | **Testbench** (izquierda)        | generado: copia de `testbench/micro_uvm_tb.sv` |
| `generate.sh`   | —                                | regenera ambos desde las fuentes |

> `design.sv` y `testbench.sv` son **artefactos generados**. No los edites a
> mano: cambia las fuentes (`rtl/`, `testbench/micro_uvm_tb.sv`) y vuelve a
> ejecutar el generador.

## Regenerar el paquete

```bash
bash testbench/eda_playground/generate.sh
```

El generador deja la verificación de equivalencia al usuario; para comprobar que
el `design.sv` aplanado sigue siendo el mismo RTL, se puede correr el smoke test
de Icarus contra él:

```bash
iverilog -g2012 -Wall -s micro_icarus_tb -o /tmp/x.vvp \
    testbench/eda_playground/design.sv testbench/micro_icarus_tb.sv && vvp /tmp/x.vvp
# Esperado: ICARUS_RESULT checks=41 errors=0 / ICARUS_PASS
```

## Pasos en EDA Playground

1. Entra a <https://www.edaplayground.com/> (requiere una cuenta gratuita).
2. Pega el contenido de **`design.sv`** en el panel **Design** (panel derecho) y
   el de **`testbench.sv`** en el panel **Testbench** (panel izquierdo).
3. En la barra izquierda, **Tools & Simulators**: elige **Aldec Riviera-PRO**
   (la versión más reciente disponible, p. ej. *2023.x*).
4. Marca **UVM/OVM** y selecciona **UVM 1.2**.
5. Deja **Compile/Run options** en blanco: el top `tb_top` ya arranca con
   `run_test("micro_base_test")`, así que **no hace falta** `+UVM_TESTNAME`.
6. *(Opcional)* Para ver formas de onda marca **Open EPWave after run**; ten en
   cuenta que el TB **no** genera VCD por defecto (no llama a `$dumpvars`), así
   que para ondas habría que añadir un volcado en `tb_top`.
7. Pulsa **Run**.

## Resultado esperado

- Log de UVM con `UVM_INFO` del driver (`DRV`), scoreboard y cobertura (`COV`).
- Al final, `Scoreboard finalizo sin errores` y un **UVM report summary con
  `UVM_ERROR : 0`** (más el `UVM_FATAL` de timeout **solo** si la simulación se
  cuelga, lo que no debería pasar).
- El `tb_top` tiene un timeout global de `#10ms`; la regresión dirigida termina
  bastante antes.

## Notas y limitaciones

- **No verificado en Riviera-PRO desde este repo.** Aquí solo se valida que el
  `design.sv` aplanado compila y pasa el smoke test de Icarus (RTL equivalente).
  El flujo UVM (Riviera + `uvm_pkg`) debe ejecutarse en la web. Si algo falla,
  guarda el log del panel de EDA Playground para depurar.
- El TB **fuerza los relojes internos** del DUT (`force dut.clk_s = …`) para
  acelerar la simulación. Para usar los divisores reales del RTL, compila con
  `+define+MICRO_NO_FORCE_CLOCKS` (la simulación será mucho más larga).
- No definas `COCOTB_FAST_CLOCKS` en EDA Playground: ese define es solo para las
  regresiones cocotb/Icarus/Verilator y entra en conflicto con el `force` del TB.
