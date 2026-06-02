`timescale 1ns / 1ps

// =============================================================================
// Modulo: clock_divider
// Descripcion: Divide el reloj de placa (100 MHz) en varios relojes derivados
//   para el multiplexado de displays y la generacion de tonos de audio.
// Entradas:
//   clk_in - reloj de 100 MHz de la placa Nexys 4.
//   rst    - reset asincrono activo-alto (pone los relojes y contadores a 0).
// Salidas:
//   clk_out   - ~1 kHz, refresco/mux de los displays de 7 segmentos.
//   clk_400Hz - tono de coccion (audio).
//   clk_1kHz  - tono de audio.
//   clk_10k   - alarma de fin de ciclo.
// =============================================================================
module clock_divider(
    input  wire clk_in,
    input  wire rst,
    output reg  clk_out,
    output reg  clk_400Hz,
    output reg  clk_1kHz,
    output reg  clk_10k
);
    parameter DIVISOR = 50000;

    reg [15:0] counter;
    reg [17:0] counter2;
    reg [14:0] counter3;
    reg [13:0] counter4;

    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            counter   <= 0;
            counter2  <= 0;
            counter3  <= 0;
            counter4  <= 0;
            clk_out   <= 1'b0;
            clk_400Hz <= 1'b0;
            clk_1kHz  <= 1'b0;
            clk_10k   <= 1'b0;
        end else begin
            counter  <= counter  + 1;
            counter2 <= counter2 + 1;
            counter3 <= counter3 + 1;
            counter4 <= counter4 + 1;

            if (counter == (DIVISOR-1)) begin
                counter <= 0;
                clk_out <= ~clk_out;
            end
            if (counter2 == 250000) begin
                counter2  <= 0;
                clk_400Hz <= ~clk_400Hz;
            end
            if (counter3 == 20000) begin
                counter3 <= 0;
                clk_1kHz <= ~clk_1kHz;
            end
            if (counter4 == 15000) begin
                counter4 <= 0;
                clk_10k  <= ~clk_10k;
            end
        end
    end
endmodule
