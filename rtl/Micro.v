`timescale 1ns / 1ps

// Simulador de horno de microondas. Top-level: Micro.
// Plataforma: Digilent Nexys 4 (Xilinx Artix-7, xc7a100tcsg324-1).
// Archivo MASTER: incluye cada modulo hoja (uno por archivo en rtl/) y define el
// top-level Micro. Para compilar/sintetizar anadir SOLO este archivo con rtl/ en
// la ruta de busqueda de includes (iverilog -I rtl ; verilator +incdir+rtl ;
// Vivado: anadir rtl/ como "include directory"). No anadir tambien los demas .v,
// o se definirian los modulos dos veces.
`include "clock_divider.v"
`include "clock_segundos.v"
`include "tiempo.v"
`include "audio.v"
`include "sonido_final.v"
`include "timer.v"
`include "estado.v"
`include "decoder.v"


`timescale 1ns / 1ps   // cada include redefine el timescale; se restablece aqui

// =============================================================================
// Modulo: Micro (TOP-LEVEL)
// Descripcion: Instancia y conecta todos los submodulos. Concatena los botones
//   crudos en el bus 'buttons' (9 bits) que consume audio y genera 'number'
//   (ciclo 0..7) para refrescar los displays. Las instancias llevan nombre
//   explicito (u_*) para compilar tanto en Vivado como en iverilog.
// Entradas:
//   clk          - reloj de 100 MHz de la placa.
//   rst          - reset asincrono activo-alto; fija el estado de arranque de
//                  todos los submodulos.
//   up_start     - boton iniciar.
//   right_60     - boton +60 s.
//   down_cancel  - boton cancelar.
//   left_1       - boton +1 s.
//   center_10    - boton +10 s.
//   button_descongelar/button_palomitas/button_mantequilla/button_pizza -
//     presets de comida.
//   mod_hour/mod_min - habilitan el ajuste del reloj de pared.
//   plus/minus   - ajustan el campo del reloj en edicion.
//   boton_100/boton_350/boton_700 - niveles de potencia.
// Salidas:
//   displays - seleccion de digito de los 8 displays (activo-bajo).
//   segments - patron de 7 segmentos del digito activo.
//   aud_sd   - habilitacion del amplificador de audio.
//   leds     - 16 LEDs (aviso de fin de ciclo).
//   aux      - salida PWM de audio.
// =============================================================================
module Micro(
    input  wire       clk,
    input  wire       rst,

    output wire [7:0] displays,
    output wire [6:0] segments,

    input  wire       up_start,
    input  wire       right_60,
    input  wire       down_cancel,
    input  wire       left_1,
    input  wire       center_10,

    input  wire       button_descongelar,
    input  wire       button_palomitas,
    input  wire       button_mantequilla,
    input  wire       button_pizza,

    output wire       aud_sd,
    output wire [15:0] leds,
    output wire       aux,

    input  wire       mod_hour,
    input  wire       mod_min,
    input  wire       plus,
    input  wire       minus,

    input  wire       boton_100,
    input  wire       boton_350,
    input  wire       boton_700
);
    // Enables derivados (clock-enable, reloj unico clk) y tonos de audio.
    wire en_s;      // enable de 1 Hz (base de un segundo)
    wire en_out;    // enable de ~1 kHz (mux de displays / muestreo de audio)
    wire clk_400;   // onda cuadrada de tono (dato para audio, no reloj)
    wire clk_1000;
    wire clk_10k;

    // Reloj de pared.
    wire [5:0] segundo_out;
    wire [5:0] minuto_out;
    wire [4:0] hora_out;

    // Cuentas de los temporizadores.
    wire [10:0] segundo_60_out;
    wire [10:0] segundo_10_out;
    wire [10:0] segundo_1_out;
    wire [5:0] segundo_descongelar_out, segundo_palomitas_out, segundo_mantequilla_out, segundo_pizza_out;

    wire finish_sound;
    wire activacion_out;
    wire [3:0] state;
    wire [3:0] state_finish;   // salida de timer que realimenta a 'estado'
    reg  [3:0] number;

    // Bus de botones consumido por audio.
    wire [8:0] buttons;
    assign buttons = {up_start, right_60, down_cancel, left_1, center_10,
                      button_descongelar, button_palomitas, button_mantequilla, button_pizza};

    clock_segundos u_clock_segundos (
        .clk_in(clk),
        .rst(rst),
        .en_s(en_s)
    );

    clock_divider u_clock_divider (
        .clk_in(clk),
        .rst(rst),
        .en_out(en_out),
        .clk_400Hz(clk_400),
        .clk_1kHz(clk_1000),
        .clk_10k(clk_10k)
    );

    tiempo u_tiempo (
        .clk(clk),
        .en_s(en_s),
        .rst(rst),
        .segundo_out(segundo_out),
        .minuto_out(minuto_out),
        .hora_out(hora_out),
        .modify_hour(mod_hour),
        .modify_min(mod_min),
        .plus(plus),
        .minus(minus)
    );

    estado u_estado (
        .clk(clk),
        .rst(rst),
        .start(up_start),
        .cancel(down_cancel),
        .sec_60(right_60),
        .sec_10(center_10),
        .sec_1(left_1),
        .descongelar(button_descongelar),
        .palomitas(button_palomitas),
        .mantequilla(button_mantequilla),
        .pizza(button_pizza),
        .state(state),
        .state_finish(state_finish),

        .boton_100(boton_100),
        .boton_350(boton_350),
        .boton_700(boton_700)
    );

    timer u_timer (
        .clk(clk),
        .en_s(en_s),
        .rst(rst),
        .button_s_60(right_60),
        .button_s_10(center_10),
        .button_s_1(left_1),
        .descongelar(button_descongelar),
        .palomitas(button_palomitas),
        .mantequilla(button_mantequilla),
        .pizza(button_pizza),
        .segundo_60_out(segundo_60_out),
        .segundo_10_out(segundo_10_out),
        .segundo_1_out(segundo_1_out),
        .segundo_descongelar_out(segundo_descongelar_out),
        .segundo_palomitas_out(segundo_palomitas_out),
        .segundo_mantequilla_out(segundo_mantequilla_out),
        .segundo_pizza_out(segundo_pizza_out),
        .state(state),
        .state_finish(state_finish),

        .activation_sound(activacion_out),
        .finish_sound(finish_sound),
        .start(up_start),
        .cancel(down_cancel)
    );

    sonido_final u_sonido_final (
        .clk(clk),
        .en_s(en_s),
        .rst(rst),
        .activacion(finish_sound),
        .leds(leds),
        .activacion_out(activacion_out)
    );

    audio u_audio (
        .clk(clk),
        .en(en_out),
        .rst(rst),
        .clk_1(clk_400),
        .clk_2(clk_10k),
        .clk_3(clk_1000),
        .state(state),
        .out(aux),
        .aud_sd(aud_sd),
        .activation(activacion_out),
        .buttons(buttons)
    );

    decoder u_decoder (
        .number(number),
        .clk(clk),
        .en_out(en_out),
        .rst(rst),
        .displays(displays),
        .segments(segments),

        .segundo_out(segundo_out),
        .minuto_out(minuto_out),
        .hora_out(hora_out),

        .segundo_60_out(segundo_60_out),
        .segundo_10_out(segundo_10_out),
        .segundo_1_out (segundo_1_out),
        .segundo_descongelar_out(segundo_descongelar_out),
        .segundo_palomitas_out(segundo_palomitas_out),
        .segundo_mantequilla_out(segundo_mantequilla_out),
        .segundo_pizza_out(segundo_pizza_out),

        .state(state_finish)
    );

    // Ciclo 0..7 que refresca cada display por turnos (un paso por pulso en_out).
    always @(posedge clk or posedge rst) begin
        if (rst)         number <= 0;
        else if (en_out) number <= (number == 7) ? 0 : number + 1;
    end

endmodule
