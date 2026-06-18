# =============================================================================
# Constraints de timing y configuracion.
# =============================================================================

# Reloj unico de placa de 100 MHz (Nexys 4, pin E3). Todo el diseno corre con este
# reloj (arquitectura clock-enable: en_s a 1 Hz y en_out a ~1 kHz son enables, no
# relojes), asi que no hay relojes derivados ni cruces de dominio que restringir.
create_clock -name clk -period 10.000 [get_ports clk]

# Voltaje del banco de configuracion (banco 0) -> elimina el warning DRC CFGBVS-1.
set_property CFGBVS VCCO        [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# E/S sin relacion de timing: pulsadores/switches asincronos (entradas) y
# displays/segmentos/LEDs/audio lentos (salidas). Sin reloj fuente ni muestreo
# externo, se marcan como false_path (resuelve los TIMING-18 de I/O delay).
set_false_path -from [get_ports {up_start right_60 down_cancel left_1 center_10 \
    button_descongelar button_palomitas button_mantequilla button_pizza \
    mod_hour mod_min plus minus boton_100 boton_350 boton_700 rst}]
set_false_path -to [get_ports {displays[*] segments[*] leds[*] aux aud_sd}]

# =============================================================================
# Estandar de E/S (todas las E/S a LVCMOS33).
# =============================================================================
set_property IOSTANDARD LVCMOS33 [get_ports aud_sd]
set_property IOSTANDARD LVCMOS33 [get_ports aux]
set_property IOSTANDARD LVCMOS33 [get_ports boton_100]
set_property IOSTANDARD LVCMOS33 [get_ports boton_350]
set_property IOSTANDARD LVCMOS33 [get_ports boton_700]
set_property IOSTANDARD LVCMOS33 [get_ports button_descongelar]
set_property IOSTANDARD LVCMOS33 [get_ports button_mantequilla]
set_property IOSTANDARD LVCMOS33 [get_ports button_palomitas]
set_property IOSTANDARD LVCMOS33 [get_ports button_pizza]
set_property IOSTANDARD LVCMOS33 [get_ports center_10]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports down_cancel]
set_property IOSTANDARD LVCMOS33 [get_ports left_1]
set_property IOSTANDARD LVCMOS33 [get_ports minus]
set_property IOSTANDARD LVCMOS33 [get_ports mod_hour]
set_property IOSTANDARD LVCMOS33 [get_ports mod_min]
set_property IOSTANDARD LVCMOS33 [get_ports plus]
set_property IOSTANDARD LVCMOS33 [get_ports right_60]
set_property IOSTANDARD LVCMOS33 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports up_start]
set_property PACKAGE_PIN U4 [get_ports boton_100]
set_property PACKAGE_PIN V5 [get_ports boton_350]
set_property PACKAGE_PIN V6 [get_ports boton_700]
set_property PACKAGE_PIN P4 [get_ports button_descongelar]
set_property PACKAGE_PIN R3 [get_ports button_mantequilla]
set_property PACKAGE_PIN P3 [get_ports button_palomitas]
set_property PACKAGE_PIN T1 [get_ports button_pizza]
set_property PACKAGE_PIN E16 [get_ports center_10]
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {displays[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[14]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[13]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[12]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[11]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[10]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segments[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segments[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segments[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segments[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segments[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segments[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segments[0]}]
set_property PACKAGE_PIN V10 [get_ports down_cancel]
set_property PACKAGE_PIN T16 [get_ports left_1]
set_property PACKAGE_PIN R10 [get_ports right_60]
set_property PACKAGE_PIN F15 [get_ports up_start]
set_property PACKAGE_PIN U8 [get_ports minus]
set_property PACKAGE_PIN U9 [get_ports plus]
set_property PACKAGE_PIN T3 [get_ports mod_hour]
set_property PACKAGE_PIN U2 [get_ports mod_min]
set_property PACKAGE_PIN V2 [get_ports rst]

# --- Audio mono (Nexys 4 no-DDR) ---
set_property PACKAGE_PIN A11 [get_ports aux]      ;# AUD_PWM (nexys4_rm.pdf, secc. 15)
set_property PACKAGE_PIN D12 [get_ports aud_sd]   ;# AUD_SD (Master XDC)

# =============================================================================
# Display de 8 digitos / 7 segmentos y LEDs (Nexys 4 no-DDR, Master XDC).
# El manual nexys4_rm.pdf describe el comportamiento (secc. 9.1/9.2); los pines
# FPGA provienen del Master XDC oficial de Digilent para esta placa.
# =============================================================================

# --- Anodos de los 8 displays: AN0..AN7 (seleccion one-hot, activo-bajo) ---
set_property PACKAGE_PIN N6 [get_ports {displays[0]}]
set_property PACKAGE_PIN M6 [get_ports {displays[1]}]
set_property PACKAGE_PIN M3 [get_ports {displays[2]}]
set_property PACKAGE_PIN N5 [get_ports {displays[3]}]
set_property PACKAGE_PIN N2 [get_ports {displays[4]}]
set_property PACKAGE_PIN N4 [get_ports {displays[5]}]
set_property PACKAGE_PIN L1 [get_ports {displays[6]}]
set_property PACKAGE_PIN M1 [get_ports {displays[7]}]

# --- Catodos de segmentos CA..CG (orden a..g; activo-bajo) ---
set_property PACKAGE_PIN L3 [get_ports {segments[6]}]
set_property PACKAGE_PIN N1 [get_ports {segments[5]}]
set_property PACKAGE_PIN L5 [get_ports {segments[4]}]
set_property PACKAGE_PIN L4 [get_ports {segments[3]}]
set_property PACKAGE_PIN K3 [get_ports {segments[2]}]
set_property PACKAGE_PIN M2 [get_ports {segments[1]}]
set_property PACKAGE_PIN L6 [get_ports {segments[0]}]

# --- LEDs de usuario: LD0..LD15 ---
set_property PACKAGE_PIN T8 [get_ports {leds[0]}]
set_property PACKAGE_PIN V9 [get_ports {leds[1]}]
set_property PACKAGE_PIN R8 [get_ports {leds[2]}]
set_property PACKAGE_PIN T6 [get_ports {leds[3]}]
set_property PACKAGE_PIN T5 [get_ports {leds[4]}]
set_property PACKAGE_PIN T4 [get_ports {leds[5]}]
set_property PACKAGE_PIN U7 [get_ports {leds[6]}]
set_property PACKAGE_PIN U6 [get_ports {leds[7]}]
set_property PACKAGE_PIN V4 [get_ports {leds[8]}]
set_property PACKAGE_PIN U3 [get_ports {leds[9]}]
set_property PACKAGE_PIN V1 [get_ports {leds[10]}]
set_property PACKAGE_PIN R1 [get_ports {leds[11]}]
set_property PACKAGE_PIN P5 [get_ports {leds[12]}]
set_property PACKAGE_PIN U1 [get_ports {leds[13]}]
set_property PACKAGE_PIN R2 [get_ports {leds[14]}]
set_property PACKAGE_PIN P2 [get_ports {leds[15]}]
