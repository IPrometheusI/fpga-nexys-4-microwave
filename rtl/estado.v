`timescale 1ns / 1ps

// =============================================================================
// Modulo: estado
// Descripcion: FSM principal. Por flanco de clk, prioridad: start (toma
//   state_finish de timer) > cancel (IDLE) > timers > comida > potencia. Sin
//   entradas y con state_finish == 5 vuelve a IDLE.
//   Codigos de state: 2=sec_60 3=sec_10 4=sec_1 5=IDLE 6=descongelar 7=palomitas
//   8=mantequilla 9=pizza 10=100W 11=350W 12=700W.
// Entradas:
//   clk          - reloj de la FSM.
//   rst          - reset asincrono activo-alto (estado inicial: IDLE = 5).
//   start        - inicia el ciclo (carga state_finish).
//   cancel       - cancela y vuelve a IDLE.
//   sec_60/sec_10/sec_1 - seleccionan los timers ajustables.
//   descongelar/palomitas/mantequilla/pizza - presets de comida.
//   boton_100/boton_350/boton_700 - niveles de potencia.
//   state_finish - estado realimentado por timer (fin de cuenta / IDLE).
// Salidas:
//   state - codigo del modo actual (ver lista de codigos).
// =============================================================================
module estado(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       cancel,
    input  wire       sec_60,
    input  wire       sec_10,
    input  wire       sec_1,

    input  wire       descongelar,
    input  wire       palomitas,
    input  wire       mantequilla,
    input  wire       pizza,

    input  wire       boton_100,
    input  wire       boton_350,
    input  wire       boton_700,

    output reg  [3:0] state,
    input  wire [3:0] state_finish
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= 4'd5;   // IDLE inicial
        end else if (start) begin
            state <= state_finish;
        end else if (cancel) begin
            state <= 5;
        end else if (sec_60) begin
            state <= 2;
        end else if (sec_10) begin
            state <= 3;
        end else if (sec_1) begin
            state <= 4;
        end else if (descongelar) begin
            state <= 6;
        end else if (palomitas) begin
            state <= 7;
        end else if (mantequilla) begin
            state <= 8;
        end else if (pizza) begin
            state <= 9;
        end else if (boton_100) begin
            state <= 10;
        end else if (boton_350) begin
            state <= 11;
        end else if (boton_700) begin
            state <= 12;
        end else if (state_finish == 5) begin
            state <= state_finish;
        end
    end
endmodule
