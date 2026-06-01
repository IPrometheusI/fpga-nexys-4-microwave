`timescale 1ns / 1ps

// clock_divider: divide el reloj de placa (100 MHz) en clk_out (~1 kHz, mux de
// displays), clk_400Hz/clk_1kHz (tonos de audio) y clk_10k (alarma de fin).
module clock_divider(
    input  wire clk_in,
    output reg  clk_out,
    output reg  clk_400Hz,
    output reg  clk_1kHz,
    output reg  clk_10k
);
    parameter DIVISOR = 50000;

    reg [16:0] counter  = 0;
    reg [18:0] counter2 = 0;
    reg [16:0] counter3 = 0;
    reg [14:0] counter4 = 0;

    always @(posedge clk_in) begin
        counter  <= counter  + 1;
        counter2 <= counter2 + 1;
        counter3 <= counter3 + 1;
        counter4 <= counter4 + 1;

        if (counter >= (DIVISOR-1)) begin
            counter <= 0;
            clk_out <= ~clk_out;
        end
        if (counter2 >= 250000) begin
            counter2  <= 0;
            clk_400Hz <= ~clk_400Hz;
        end
        if (counter3 >= 20000) begin
            counter3 <= 0;
            clk_1kHz <= ~clk_1kHz;
        end
        if (counter4 >= 15000) begin
            counter4 <= 0;
            clk_10k  <= ~clk_10k;
        end
    end
endmodule
