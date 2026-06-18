`timescale 1ns / 1ps

// =============================================================================
// Modulo: clock_divider
// Descripcion: A partir del reloj de placa (100 MHz) genera:
//   * en_out: ENABLE de ~1 kHz (pulso de un ciclo) para el refresco/mux de los
//     displays y para el modulo audio. Sustituye al antiguo reloj derivado clk_out
//     (ahora todo corre con el reloj unico clk_in mediante clock-enable).
//   * clk_400Hz/clk_1kHz/clk_10k: ondas cuadradas usadas como DATO (fuentes de
//     tono) por el modulo audio; NO son relojes (no excitan pines de reloj).
// Entradas:
//   clk_in - reloj de 100 MHz de la placa Nexys 4.
//   rst    - reset asincrono activo-alto (pone enables, tonos y contadores a 0).
// Salidas:
//   en_out    - enable de ~1 kHz (pulso de un ciclo) para mux de displays/audio.
//   clk_400Hz - onda cuadrada (tono de coccion).
//   clk_1kHz  - onda cuadrada (tono de audio).
//   clk_10k   - onda cuadrada (alarma de fin de ciclo).
// =============================================================================
module clock_divider(
    input  wire clk_in,
    input  wire rst,
    output reg  en_out,
    output reg  clk_400Hz,
    output reg  clk_1kHz,
    output reg  clk_10k
);
    parameter DIVISOR = 100000;   // 100 MHz / 1 kHz (periodo completo en ciclos)

    reg [16:0] counter;
    reg [17:0] counter2;
    reg [14:0] counter3;
    reg [13:0] counter4;

    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            counter   <= 0;
            counter2  <= 0;
            counter3  <= 0;
            counter4  <= 0;
            en_out    <= 1'b0;
            clk_400Hz <= 1'b0;
            clk_1kHz  <= 1'b0;
            clk_10k   <= 1'b0;
        end else begin
            // Enable de ~1 kHz: pulso de un ciclo cada DIVISOR (mux de displays).
            if (counter == (DIVISOR-1)) begin
                counter <= 0;
                en_out  <= 1'b1;
            end else begin
                counter <= counter + 1;
                en_out  <= 1'b0;
            end

            // Tonos de audio: ondas cuadradas (datos para 'audio', no relojes).
            counter2 <= counter2 + 1;
            counter3 <= counter3 + 1;
            counter4 <= counter4 + 1;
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
