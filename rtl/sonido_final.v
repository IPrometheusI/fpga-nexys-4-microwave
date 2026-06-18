`timescale 1ns / 1ps

// =============================================================================
// Modulo: sonido_final
// Descripcion: Aviso visual de fin de ciclo. Mientras 'activacion' este activo,
//   parpadea los LEDs hasta 6 veces y mantiene activacion_out en alto. Corre con
//   el reloj unico clk y avanza un paso por cada pulso de en_s (enable de 1 Hz).
// Entradas:
//   clk        - reloj de 100 MHz de la placa.
//   en_s       - enable de 1 Hz (un pulso por segundo).
//   rst        - reset asincrono activo-alto (apaga LEDs y aviso).
//   activacion - solicita el aviso de fin (viene de timer.finish_sound).
// Salidas:
//   leds           - 16 LEDs que parpadean durante el aviso.
//   activacion_out - alto mientras dura el aviso (lo consumen timer y audio).
// =============================================================================
module sonido_final(
    input  wire        clk,
    input  wire        en_s,
    input  wire        rst,
    input  wire        activacion,
    output reg  [15:0] leds,
    output reg         activacion_out
);
    reg [2:0] contador;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            leds           <= 0;
            contador       <= 0;
            activacion_out <= 0;
        end else if (en_s) begin
            if (activacion && contador < 6) begin
                leds           <= ~leds;
                contador       <= contador + 1;
                activacion_out <= 1;
            end else begin
                leds           <= 0;
                contador       <= 0;
                activacion_out <= 0;
            end
        end
    end
endmodule
