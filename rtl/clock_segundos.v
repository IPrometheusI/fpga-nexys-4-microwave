`timescale 1ns / 1ps

// =============================================================================
// Modulo: clock_segundos
// Descripcion: Genera el ENABLE de 1 Hz (en_s) a partir del reloj de 100 MHz: un
//   pulso de un ciclo de clk_in una vez por segundo. Es la base de tiempo de "un
//   segundo" que habilita a los modulos tiempo, timer y sonido_final, los cuales
//   trabajan todos con el reloj unico clk_in (clock-enable, sin relojes derivados).
// Entradas:
//   clk_in - reloj de 100 MHz de la placa Nexys 4.
//   rst    - reset asincrono activo-alto (pone en_s y el contador a 0).
// Salidas:
//   en_s   - enable de 1 Hz (pulso de un ciclo cada segundo).
// =============================================================================
module clock_segundos(
    input  wire clk_in,
    input  wire rst,
    output reg  en_s
);
    parameter DIVISOR = 100000000;   // 100 MHz / 1 Hz (periodo completo en ciclos)

    reg [26:0] counter;

    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            counter <= 0;
            en_s    <= 1'b0;
        end else if (counter == (DIVISOR-1)) begin
            counter <= 0;
            en_s    <= 1'b1;             // pulso de un ciclo
        end else begin
            counter <= counter + 1;
            en_s    <= 1'b0;
        end
    end
endmodule
