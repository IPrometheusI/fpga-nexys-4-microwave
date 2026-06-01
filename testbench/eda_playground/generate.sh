#!/usr/bin/env bash
# =============================================================================
#  generate.sh -- Genera el paquete de EDA Playground (design.sv + testbench.sv)
#
#  El RTL "real" vive modularizado en rtl/ (un modulo por archivo + master
#  rtl/Micro.v con `include) y el TB UVM en testbench/micro_uvm_tb.sv. EDA
#  Playground usa dos paneles de un solo archivo cada uno ("Design" y
#  "Testbench"), sin sistema de archivos ni -I, asi que aqui se aplanan:
#    - design.sv    <- todos los rtl/*.v concatenados (sin `include ni -I)
#    - testbench.sv <- copia de testbench/micro_uvm_tb.sv
#
#  Ambos son ARTEFACTOS GENERADOS. Edita las fuentes (rtl/, micro_uvm_tb.sv) y
#  vuelve a ejecutar este script; no edites design.sv / testbench.sv a mano.
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")"

RTL=../../rtl
TB=../micro_uvm_tb.sv

# Orden: modulos hoja primero, top-level Micro al final.
LEAF=(clock_divider clock_segundos tiempo audio sonido_final timer estado decoder)

{
  echo '`timescale 1ns / 1ps'
  echo
  echo '// ============================================================================='
  echo '//  design.sv  -- ARTEFACTO GENERADO por generate.sh; no editar a mano.'
  echo '//  RTL del simulador de microondas (top-level: Micro) aplanado en un unico'
  echo '//  archivo para el panel "Design" de EDA Playground. Fuente: ../../rtl/*.v'
  echo '//  No definir COCOTB_FAST_CLOCKS: el testbench fuerza los relojes internos.'
  echo '// ============================================================================='
  echo
  for m in "${LEAF[@]}"; do
    # Cada modulo hoja sin su `timescale (ya se emitio uno, arriba).
    grep -v '^`timescale' "$RTL/$m.v"
    echo
  done
  echo '// --- Top-level: Micro (interconexion de todos los modulos) ---'
  # Solo el modulo Micro del master, sin su cabecera, `timescale ni `include.
  awk '/^module Micro\(/{p=1} p' "$RTL/Micro.v"
} > design.sv

# El TB UVM ya es un unico archivo autocontenido: copiarlo con una nota.
{
  echo '// ARTEFACTO GENERADO por generate.sh a partir de testbench/micro_uvm_tb.sv.'
  echo '// No editar a mano; edita la fuente y regenera.'
  cat "$TB"
} > testbench.sv

echo "OK: design.sv ($(wc -l < design.sv) lineas), testbench.sv ($(wc -l < testbench.sv) lineas)."
