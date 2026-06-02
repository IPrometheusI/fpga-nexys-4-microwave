`timescale 1ns / 1ps

// =============================================================================
// Modulo: clock_segundos
// Descripcion: Deriva un reloj de 1 Hz (clk_s) del reloj de 100 MHz; es la base
//   de tiempo de "un segundo" que consumen los modulos tiempo y timer.
// Entradas:
//   clk_in - reloj de 100 MHz de la placa Nexys 4.
// Salidas:
//   clk_s  - reloj de 1 Hz (base de un segundo).
// Notas: el contador llega a DIVISOR-1 (49_999_999) en 26 bits (antes 29) y usa
//   == en vez de >= (avanza de uno en uno y se reinicia al tope: equivalente y
//   mas barato).
// =============================================================================
module clock_segundos(
    input  wire clk_in,
    output reg  clk_s
);
    parameter DIVISOR = 50000000;

    reg [25:0] counter = 0;

    always @(posedge clk_in) begin
        counter <= counter + 1;
        if (counter == (DIVISOR-1)) begin
            counter <= 0;
            clk_s   <= ~clk_s;
        end
    end
endmodule
