`timescale 1ns / 1ps

// =============================================================================
// Modulo: clock_segundos
// Descripcion: Deriva un reloj de 1 Hz (clk_s) del reloj de 100 MHz; es la base
//   de tiempo de "un segundo" que consumen los modulos tiempo y timer.
// Entradas:
//   clk_in - reloj de 100 MHz de la placa Nexys 4.
//   rst    - reset asincrono activo-alto (pone clk_s y el contador a 0).
// Salidas:
//   clk_s  - reloj de 1 Hz (base de un segundo).
// =============================================================================
module clock_segundos(
    input  wire clk_in,
    input  wire rst,
    output reg  clk_s
);
    parameter DIVISOR = 50000000;

    reg [25:0] counter;

    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            counter <= 0;
            clk_s   <= 1'b0;
        end else begin
            counter <= counter + 1;
            if (counter == (DIVISOR-1)) begin
                counter <= 0;
                clk_s   <= ~clk_s;
            end
        end
    end
endmodule
