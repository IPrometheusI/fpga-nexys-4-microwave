`timescale 1ns / 1ps

// =============================================================================
// Modulo: decoder
// Descripcion: Multiplexa los 8 displays de 7 segmentos. Corre con el reloj unico
//   clk y avanza el barrido en cada pulso de en_out (enable de ~1 kHz): 'number'
//   (0-7) selecciona el digito activo (displays, activo-bajo) y 'state' decide que
//   mostrar en 'segments': reloj (5), timers (2/3/4), comidas (6/7/8/9) o nivel de
//   potencia (10/11/12, letra 'P' + valor).
// Entradas:
//   number  - indice del display activo en el barrido (0-7).
//   clk     - reloj de 100 MHz de la placa.
//   en_out  - enable de ~1 kHz (un pulso por refresco de display).
//   rst     - reset asincrono activo-alto (displays y segments apagados).
//   state   - modo actual; decide la fuente de datos a mostrar.
//   segundo_out/minuto_out/hora_out - reloj de pared.
//   segundo_60_out/segundo_10_out/segundo_1_out - cuentas de los timers.
//   segundo_descongelar_out/segundo_palomitas_out/segundo_mantequilla_out/
//     segundo_pizza_out - cuentas de los presets de comida.
// Salidas:
//   displays - seleccion one-hot activo-bajo del digito activo (8 bits).
//   segments - patron de 7 segmentos del digito activo.
// =============================================================================
module decoder(
    input  wire [3:0]  number,
    input  wire        clk,
    input  wire        en_out,
    input  wire        rst,

    output reg  [7:0]  displays,
    output reg  [6:0]  segments,

    input  wire [5:0]  segundo_out,
    input  wire [5:0]  minuto_out,
    input  wire [4:0]  hora_out,

    input  wire [10:0] segundo_60_out,
    input  wire [10:0] segundo_10_out,
    input  wire [10:0] segundo_1_out,

    input  wire [5:0]  segundo_descongelar_out,
    input  wire [5:0]  segundo_palomitas_out,
    input  wire [5:0]  segundo_mantequilla_out,
    input  wire [5:0]  segundo_pizza_out,

    input  wire [3:0]  state
);
    // Patrones de 7 segmentos (orden a b c d e f g).
    localparam [6:0] OFF     = 7'b1111111;  // todos los segmentos apagados
    localparam [6:0] LETRA_P = 7'b0011000;  // letra 'P'

    // -------------------------------------------------------------------------
    // Funcion: seg7
    // Descripcion: Traduce un digito decimal (0-9) a su patron de 7 segmentos
    //   (orden a b c d e f g, activo-bajo). Para valores >9 devuelve OFF.
    // Entradas:
    //   d - digito a codificar (4 bits, 0-9).
    // Salidas:
    //   seg7 - patron de 7 segmentos del digito (valor de retorno).
    // -------------------------------------------------------------------------
    function [6:0] seg7;
        input [3:0] d;
        begin
            case (d)
                4'd0: seg7 = 7'b0000001;
                4'd1: seg7 = 7'b1001111;
                4'd2: seg7 = 7'b0010010;
                4'd3: seg7 = 7'b0000110;
                4'd4: seg7 = 7'b1001100;
                4'd5: seg7 = 7'b0100100;
                4'd6: seg7 = 7'b0100000;
                4'd7: seg7 = 7'b0001111;
                4'd8: seg7 = 7'b0000000;
                4'd9: seg7 = 7'b0000100;
                default: seg7 = OFF;
            endcase
        end
    endfunction

    always @(posedge clk or posedge rst) begin
      if (rst) begin
        displays <= 8'b11111111;   // todos los digitos deshabilitados
        segments <= 7'b1111111;    // todos los segmentos apagados
      end else if (en_out) begin
        // Digito activo (one-hot activo-bajo) segun number.
        case (number)
            0: displays <= 8'b11111110;
            1: displays <= 8'b11111101;
            2: displays <= 8'b11110111;
            3: displays <= 8'b11101111;
            4: displays <= 8'b10111111;
            5: displays <= 8'b01111111;
            6: displays <= 8'b11011111;
            7: displays <= 8'b11111011;
            default: displays <= 8'b11111111;
        endcase

        // Potencia 100 W: "P 1 0 0".
        if (number == 0 && state == 10) segments <= OFF;
        if (number == 1 && state == 10) segments <= OFF;
        if (number == 2 && state == 10) segments <= OFF;
        if (number == 7 && state == 10) segments <= OFF;
        if (number == 5 && state == 10) segments <= LETRA_P;
        if (number == 4 && state == 10) segments <= seg7(4'd1);
        if (number == 6 && state == 10) segments <= seg7(4'd0);
        if (number == 3 && state == 10) segments <= seg7(4'd0);

        // Potencia 350 W: "P 3 5 0".
        if (number == 0 && state == 11) segments <= OFF;
        if (number == 1 && state == 11) segments <= OFF;
        if (number == 2 && state == 11) segments <= OFF;
        if (number == 7 && state == 11) segments <= OFF;
        if (number == 5 && state == 11) segments <= LETRA_P;
        if (number == 4 && state == 11) segments <= seg7(4'd3);
        if (number == 6 && state == 11) segments <= seg7(4'd5);
        if (number == 3 && state == 11) segments <= seg7(4'd0);

        // Potencia 700 W: "P 7 0 0".
        if (number == 0 && state == 12) segments <= OFF;
        if (number == 1 && state == 12) segments <= OFF;
        if (number == 2 && state == 12) segments <= OFF;
        if (number == 7 && state == 12) segments <= OFF;
        if (number == 5 && state == 12) segments <= LETRA_P;
        if (number == 4 && state == 12) segments <= seg7(4'd7);
        if (number == 6 && state == 12) segments <= seg7(4'd0);
        if (number == 3 && state == 12) segments <= seg7(4'd0);

        // IDLE: reloj de pared HH:MM:SS.
        if (number == 0 && state == 5) segments <= seg7(segundo_out % 10);
        if (number == 1 && state == 5) segments <= seg7((segundo_out / 10) % 10);
        if (number == 2 && state == 5) segments <= seg7(minuto_out % 10);
        if (number == 3 && state == 5) segments <= seg7((minuto_out / 10) % 10);
        if (number == 4 && state == 5) segments <= seg7(hora_out % 10);
        if (number == 5 && state == 5) segments <= seg7((hora_out / 10) % 10);
        if (number == 6 && state == 5) segments <= OFF;

        // Timer 60 s.
        if (number == 0 && state == 2) segments <= seg7(segundo_60_out % 10);
        if (number == 1 && state == 2) segments <= seg7((segundo_60_out / 10) % 10);
        if (number == 7 && state == 2) segments <= seg7((segundo_60_out / 100) % 10);
        if (number == 2 && state == 2) segments <= OFF;
        if (number == 3 && state == 2) segments <= OFF;
        if (number == 4 && state == 2) segments <= OFF;
        if (number == 5 && state == 2) segments <= OFF;
        if (number == 6 && state == 2) segments <= OFF;

        // Timer 10 s.
        if (number == 0 && state == 3) segments <= seg7(segundo_10_out % 10);
        if (number == 1 && state == 3) segments <= seg7((segundo_10_out / 10) % 10);
        if (number == 7 && state == 3) segments <= seg7((segundo_10_out / 100) % 10);
        if (number == 2 && state == 3) segments <= OFF;
        if (number == 3 && state == 3) segments <= OFF;
        if (number == 4 && state == 3) segments <= OFF;
        if (number == 5 && state == 3) segments <= OFF;
        if (number == 6 && state == 3) segments <= OFF;

        // Timer 1 s.
        if (number == 0 && state == 4) segments <= seg7(segundo_1_out % 10);
        if (number == 1 && state == 4) segments <= seg7((segundo_1_out / 10) % 10);
        if (number == 7 && state == 4) segments <= seg7((segundo_1_out / 100) % 10);
        if (number == 2 && state == 4) segments <= OFF;
        if (number == 3 && state == 4) segments <= OFF;
        if (number == 4 && state == 4) segments <= OFF;
        if (number == 5 && state == 4) segments <= OFF;
        if (number == 6 && state == 4) segments <= OFF;

        // Descongelar.
        if (number == 0 && state == 6) segments <= seg7(segundo_descongelar_out % 10);
        if (number == 1 && state == 6) segments <= seg7((segundo_descongelar_out / 10) % 10);
        if (number == 2 && state == 6) segments <= OFF;
        if (number == 3 && state == 6) segments <= OFF;
        if (number == 4 && state == 6) segments <= OFF;
        if (number == 5 && state == 6) segments <= OFF;
        if (number == 6 && state == 6) segments <= OFF;

        // Palomitas.
        if (number == 0 && state == 7) segments <= seg7(segundo_palomitas_out % 10);
        if (number == 1 && state == 7) segments <= seg7((segundo_palomitas_out / 10) % 10);
        if (number == 2 && state == 7) segments <= OFF;
        if (number == 3 && state == 7) segments <= OFF;
        if (number == 4 && state == 7) segments <= OFF;
        if (number == 5 && state == 7) segments <= OFF;
        if (number == 6 && state == 7) segments <= OFF;

        // Mantequilla (solo 1 digito, max 5 s).
        if (number == 0 && state == 8) segments <= seg7(segundo_mantequilla_out % 10);
        if (number == 1 && state == 8) segments <= OFF;
        if (number == 2 && state == 8) segments <= OFF;
        if (number == 3 && state == 8) segments <= OFF;
        if (number == 4 && state == 8) segments <= OFF;
        if (number == 5 && state == 8) segments <= OFF;
        if (number == 6 && state == 8) segments <= OFF;

        // Pizza.
        if (number == 0 && state == 9) segments <= seg7(segundo_pizza_out % 10);
        if (number == 1 && state == 9) segments <= seg7((segundo_pizza_out / 10) % 10);
        if (number == 2 && state == 9) segments <= OFF;
        if (number == 3 && state == 9) segments <= OFF;
        if (number == 4 && state == 9) segments <= OFF;
        if (number == 5 && state == 9) segments <= OFF;
        if (number == 6 && state == 9) segments <= OFF;
      end
    end
endmodule
