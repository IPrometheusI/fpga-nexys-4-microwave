`timescale 1ns / 1ps

// clock_segundos: deriva un reloj de 1 Hz (clk_s) del reloj de 100 MHz.
// clk_s es la base de tiempo de "un segundo" para tiempo y timer.
module clock_segundos(
    input  wire clk_in,
    output reg  clk_s
);
    parameter DIVISOR = 50000000;

    reg [28:0] counter = 0;

    always @(posedge clk_in) begin
        counter <= counter + 1;
        if (counter >= (DIVISOR-1)) begin
            counter <= 0;
            clk_s   <= ~clk_s;
        end
    end
endmodule
