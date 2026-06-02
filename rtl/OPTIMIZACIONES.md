# rtl/ — optimizaciones de hardware inferido

Este `rtl/` está reescrito para que las herramientas de síntesis infieran menos
lógica y menos registros, **conservando la interfaz de `Micro` y el mismo
comportamiento** que la primera versión del diseño. Se compila como siempre
(añadir solo `Micro.v` con `rtl/` como *include directory*):

```
iverilog -g2012 -Wall -I rtl -s micro_icarus_tb \
    -o /tmp/opt.vvp rtl/Micro.v testbench/micro_icarus_tb.sv && vvp /tmp/opt.vvp
```

## Cambios por módulo

| Módulo | Optimización | Ahorro |
|--------|--------------|--------|
| `decoder.v` | Se elimina la ROM `segment_table[0:962]` (963×10 ≈ **9.6 kbit**) que replicaba los dígitos 0-9 en 96 bloques solo para hacer el módulo-10 por indexación. Se sustituye por una función combinacional `seg7()` de 12 patrones + extracción de dígito con `% 10`. | La mayor reducción: una BRAM/ROM o cientos de LUTs → unas pocas LUTs. |
| `timer.v` | Se eliminan `display_100/350/700` y `local_100/350/700`: **código muerto** (el decoder los declaraba como entrada pero nunca los leía; la potencia se dibuja con dígitos fijos). | 6 registros de 10 bits + su lógica de carga. |
| `audio.v` | `bttn_state` de 9 bits solo se usaba para comprobar "≠ 0" y nunca se reseteaba, así que equivale a 1 bit (`bttn_active`). `bttn_counter` 13 → 12 bits. | 8 + 1 flip-flops. |
| `clock_divider.v` | Contadores ajustados a su ancho mínimo (17→16, 19→18, 17→15, 15→14) y `>=` → `==`. | 5 flip-flops + comparadores de magnitud → de igualdad. |
| `clock_segundos.v` | Contador 29 → 26 bits y `>=` → `==`. | 3 flip-flops. |
| `tiempo.v`, `estado.v`, `sonido_final.v` | Sin cambios (ya estaban bien dimensionados). | — |

## Verificación

- **Regresión funcional** (`testbench/micro_icarus_tb.sv`): 41 checks, 0 errores,
  igual que el original.
- **Equivalencia exacta del decoder**: barrido de todos los estados, posiciones
  (`number` 0-7) y todo el rango de los contadores comparando el decoder original
  contra el optimizado ciclo a ciclo → **25 624 checks, 0 diferencias** en el
  rango de operación (0-959).
- Las únicas diferencias aparecen para valores de contador ≥ 960, inalcanzables
  en operación normal, donde el decoder **original** devolvía `X` (índice fuera de
  su tabla) o glifos erróneos por colisión con las ranuras 961/962 (apagado/'P').
  Ahí la versión optimizada es estrictamente más correcta.
