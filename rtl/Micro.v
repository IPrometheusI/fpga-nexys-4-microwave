`timescale 1ns / 1ps

// Simulador de horno de microondas. Top-level: Micro.
// Plataforma: Digilent Nexys 4 (Xilinx Artix-7, xc7a100tcsg324-1).
//
// Archivo MASTER: incluye cada modulo hoja (uno por archivo en rtl/) y define el
// top-level Micro. Para compilar/sintetizar anadir SOLO este archivo (rtl/Micro.v)
// con rtl/ en la ruta de busqueda de includes (iverilog -I rtl ; verilator
// +incdir+rtl ; Vivado: anadir rtl/ como "include directory"). No anadir tambien
// los demas .v de rtl/, o se definirian los modulos dos veces.
// Texto ASCII; comentarios en espanol sin acentos.
`include "clock_divider.v"
`include "clock_segundos.v"
`include "tiempo.v"
`include "audio.v"
`include "sonido_final.v"
`include "timer.v"
`include "estado.v"
`include "decoder.v"


`timescale 1ns / 1ps   // cada include redefine el timescale; se restablece aqui

// Micro (TOP-LEVEL): instancia y conecta todos los submodulos. Concatena los
// botones crudos en el bus 'buttons' (9 bits) que consume audio y genera 'number'
// (ciclo 0..7) para refrescar los displays. Las instancias llevan nombre explicito
// (u_*) para compilar tanto en Vivado como en iverilog.
module Micro(
    input  wire       clk,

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
    // Relojes derivados.
    wire clk_s;
    wire clk_out;
    wire clk_400;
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
    wire [9:0] display_100;
    wire [9:0] display_350;
    wire [9:0] display_700;
    wire [3:0] state;
    wire [3:0] state_finish;   // salida de timer que realimenta a 'estado'
    reg  [3:0] number = 0;

    // Bus de botones consumido por audio.
    wire [8:0] buttons;
    assign buttons = {up_start, right_60, down_cancel, left_1, center_10,
                      button_descongelar, button_palomitas, button_mantequilla, button_pizza};

`ifdef COCOTB_FAST_CLOCKS
    // Relojes acelerados solo para regresiones cocotb/Icarus/Verilator
    // (no se compilan en el flujo de sintesis).
    reg fast_clk_s    = 0;
    reg fast_clk_out  = 0;
    reg fast_clk_400  = 0;
    reg fast_clk_1000 = 0;
    reg fast_clk_10k  = 0;
    reg [4:0] fast_count_s    = 0;
    reg [1:0] fast_count_out  = 0;
    reg [2:0] fast_count_400  = 0;
    reg [2:0] fast_count_1000 = 0;
    reg [1:0] fast_count_10k  = 0;

    assign clk_s    = fast_clk_s;
    assign clk_out  = fast_clk_out;
    assign clk_400  = fast_clk_400;
    assign clk_1000 = fast_clk_1000;
    assign clk_10k  = fast_clk_10k;

    always @(posedge clk) begin
        fast_count_s    <= fast_count_s + 1;
        fast_count_out  <= fast_count_out + 1;
        fast_count_400  <= fast_count_400 + 1;
        fast_count_1000 <= fast_count_1000 + 1;
        fast_count_10k  <= fast_count_10k + 1;

        if (fast_count_s == 9) begin
            fast_count_s <= 0;
            fast_clk_s   <= ~fast_clk_s;
        end
        if (fast_count_out == 1) begin
            fast_count_out <= 0;
            fast_clk_out   <= ~fast_clk_out;
        end
        if (fast_count_400 == 4) begin
            fast_count_400 <= 0;
            fast_clk_400   <= ~fast_clk_400;
        end
        if (fast_count_1000 == 3) begin
            fast_count_1000 <= 0;
            fast_clk_1000   <= ~fast_clk_1000;
        end
        if (fast_count_10k == 2) begin
            fast_count_10k <= 0;
            fast_clk_10k   <= ~fast_clk_10k;
        end
    end
`else
    clock_segundos u_clock_segundos (
        .clk_in(clk),
        .clk_s(clk_s)
    );

    clock_divider u_clock_divider (
        .clk_in(clk),
        .clk_out(clk_out),
        .clk_400Hz(clk_400),
        .clk_1kHz(clk_1000),
        .clk_10k(clk_10k)
    );
`endif

    tiempo u_tiempo (
        .clk_s(clk_s),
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
        .clk_s(clk_s),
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
        .cancel(down_cancel),

        .display_100(display_100),
        .display_350(display_350),
        .display_700(display_700)
    );

    sonido_final u_sonido_final (
        .clk_s(clk_s),
        .activacion(finish_sound),
        .leds(leds),
        .activacion_out(activacion_out)
    );

    audio u_audio (
        .clk(clk_out),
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
        .clk_out(clk_out),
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

        .state(state_finish),

        .display_100(display_100),
        .display_350(display_350),
        .display_700(display_700)
    );

    // Ciclo 0..7 que refresca cada display por turnos.
    always @(posedge clk_out) begin
        number <= (number == 7) ? 0 : number + 1;
    end

endmodule
