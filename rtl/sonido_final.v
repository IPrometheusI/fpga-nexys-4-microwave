`timescale 1ns / 1ps

// =============================================================================
// Modulo: sonido_final
// Descripcion: Aviso visual de fin de ciclo. Mientras 'activacion' este activo,
//   parpadea los LEDs hasta 6 veces y mantiene activacion_out en alto.
// Entradas:
//   clk_s      - base de tiempo de 1 Hz.
//   activacion - solicita el aviso de fin (viene de timer.finish_sound).
// Salidas:
//   leds           - 16 LEDs que parpadean durante el aviso.
//   activacion_out - alto mientras dura el aviso (lo consumen timer y audio).
// =============================================================================
module sonido_final(
    input  wire        clk_s,
    input  wire        activacion,
    output reg  [15:0] leds,
    output reg         activacion_out
);
    reg [2:0] contador = 0;

    initial begin
        leds           = 0;
        activacion_out = 0;
    end

    always @(negedge clk_s) begin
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
endmodule
