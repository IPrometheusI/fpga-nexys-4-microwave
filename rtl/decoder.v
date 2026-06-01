`timescale 1ns / 1ps

// decoder: multiplexa los 8 displays de 7 segmentos. En cada flanco de clk_out,
// 'number' (0-7) selecciona el digito activo (displays, activo-bajo) y 'state'
// decide que mostrar en 'segments': reloj (5), timers (2/3/4), comidas (6/7/8/9)
// o nivel de potencia (10/11/12, letra 'P' + valor).
module decoder(
    input  wire [3:0]  number,
    input  wire        clk_out,

    output reg  [7:0]  displays = 8'b11111111,
    output reg  [6:0]  segments = 7'b1111111,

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

    input  wire [3:0]  state,

    input  wire [9:0]  display_100,
    input  wire [9:0]  display_350,
    input  wire [9:0]  display_700
);
    integer i;
    reg [9:0] segment_table [0:962];

    // Patrones de 7 segmentos (orden a b c d e f g): indices 0-9 = digitos
    // (replicados en bloques de 10), 961 = apagado, 962 = letra 'P'.
    initial begin
        for (i = 0; i < 960; i = i + 10) begin
            segment_table[i + 0] = 7'b0000001; // 0
            segment_table[i + 1] = 7'b1001111; // 1
            segment_table[i + 2] = 7'b0010010; // 2
            segment_table[i + 3] = 7'b0000110; // 3
            segment_table[i + 4] = 7'b1001100; // 4
            segment_table[i + 5] = 7'b0100100; // 5
            segment_table[i + 6] = 7'b0100000; // 6
            segment_table[i + 7] = 7'b0001111; // 7
            segment_table[i + 8] = 7'b0000000; // 8
            segment_table[i + 9] = 7'b0000100; // 9
        end
        segment_table[961] = 7'b1111111;  // apagado
        segment_table[962] = 7'b0011000;  // letra P
    end

    always @(posedge clk_out) begin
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
        if (number == 0 && state == 10) begin
            segments <= segment_table[961];
        end
        if (number == 1 && state == 10) begin
            segments <= segment_table[961];
        end
        if (number == 2 && state == 10) begin
            segments <= segment_table[961];
        end
        if (number == 7 && state == 10) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 10) begin
            segments <= segment_table[962];
        end
        if (number == 4 && state == 10) begin
            segments <= segment_table[1];
        end
        if (number == 6 && state == 10) begin
            segments <= segment_table[0];
        end
        if (number == 3 && state == 10) begin
            segments <= segment_table[0];
        end

        // Potencia 350 W: "P 3 5 0".
        if (number == 0 && state == 11) begin
            segments <= segment_table[961];
        end
        if (number == 1 && state == 11) begin
            segments <= segment_table[961];
        end
        if (number == 2 && state == 11) begin
            segments <= segment_table[961];
        end
        if (number == 7 && state == 11) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 11) begin
            segments <= segment_table[962];
        end
        if (number == 4 && state == 11) begin
            segments <= segment_table[3];
        end
        if (number == 6 && state == 11) begin
            segments <= segment_table[5];
        end
        if (number == 3 && state == 11) begin
            segments <= segment_table[0];
        end

        // Potencia 700 W: "P 7 0 0".
        if (number == 0 && state == 12) begin
            segments <= segment_table[961];
        end
        if (number == 1 && state == 12) begin
            segments <= segment_table[961];
        end
        if (number == 2 && state == 12) begin
            segments <= segment_table[961];
        end
        if (number == 7 && state == 12) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 12) begin
            segments <= segment_table[962];
        end
        if (number == 4 && state == 12) begin
            segments <= segment_table[7];
        end
        if (number == 6 && state == 12) begin
            segments <= segment_table[0];
        end
        if (number == 3 && state == 12) begin
            segments <= segment_table[0];
        end

        // IDLE: reloj de pared HH:MM:SS.
        if (number == 0 && state == 5) begin
            segments <= segment_table[segundo_out];
        end
        if (number == 1 && state == 5) begin
            segments <= segment_table[segundo_out/10];
        end
        if (number == 2 && state == 5) begin
            segments <= segment_table[minuto_out];
        end
        if (number == 3 && state == 5) begin
            segments <= segment_table[minuto_out/10];
        end
        if (number == 4 && state == 5) begin
            segments <= segment_table[hora_out];
        end
        if (number == 5 && state == 5) begin
            segments <= segment_table[hora_out/10];
        end
        if (number == 6 && state == 5) begin
            segments <= segment_table[961];
        end

        // Timer 60 s.
        if (number == 0 && state == 2) begin
            segments <= segment_table[segundo_60_out % 10];
        end
        if (number == 1 && state == 2) begin
            segments <= segment_table[(segundo_60_out/10) % 10];
        end
        if (number == 7 && state == 2) begin
            segments <= segment_table[(segundo_60_out/100) % 10];
        end
        if (number == 2 && state == 2) begin
            segments <= segment_table[961];
        end
        if (number == 3 && state == 2) begin
            segments <= segment_table[961];
        end
        if (number == 4 && state == 2) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 2) begin
            segments <= segment_table[961];
        end
        if (number == 6 && state == 2) begin
            segments <= segment_table[961];
        end

        // Timer 10 s.
        if (number == 0 && state == 3) begin
            segments <= segment_table[segundo_10_out % 10];
        end
        if (number == 1 && state == 3) begin
            segments <= segment_table[(segundo_10_out/10) % 10];
        end
        if (number == 7 && state == 3) begin
            segments <= segment_table[segundo_10_out/100];
        end
        if (number == 2 && state == 3) begin
            segments <= segment_table[961];
        end
        if (number == 3 && state == 3) begin
            segments <= segment_table[961];
        end
        if (number == 4 && state == 3) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 3) begin
            segments <= segment_table[961];
        end
        if (number == 6 && state == 3) begin
            segments <= segment_table[961];
        end

        // Timer 1 s.
        if (number == 0 && state == 4) begin
            segments <= segment_table[segundo_1_out];
        end
        if (number == 1 && state == 4) begin
            segments <= segment_table[segundo_1_out/10];
        end
        if (number == 7 && state == 4) begin
            segments <= segment_table[segundo_1_out/100];
        end
        if (number == 2 && state == 4) begin
            segments <= segment_table[961];
        end
        if (number == 3 && state == 4) begin
            segments <= segment_table[961];
        end
        if (number == 4 && state == 4) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 4) begin
            segments <= segment_table[961];
        end
        if (number == 6 && state == 4) begin
            segments <= segment_table[961];
        end

        // Descongelar.
        if (number == 0 && state == 6) begin
            segments <= segment_table[segundo_descongelar_out];
        end
        if (number == 1 && state == 6) begin
            segments <= segment_table[segundo_descongelar_out / 10];
        end
        if (number == 2 && state == 6) begin
            segments <= segment_table[961];
        end
        if (number == 3 && state == 6) begin
            segments <= segment_table[961];
        end
        if (number == 4 && state == 6) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 6) begin
            segments <= segment_table[961];
        end
        if (number == 6 && state == 6) begin
            segments <= segment_table[961];
        end

        // Palomitas.
        if (number == 0 && state == 7) begin
            segments <= segment_table[segundo_palomitas_out];
        end
        if (number == 1 && state == 7) begin
            segments <= segment_table[segundo_palomitas_out / 10];
        end
        if (number == 2 && state == 7) begin
            segments <= segment_table[961];
        end
        if (number == 3 && state == 7) begin
            segments <= segment_table[961];
        end
        if (number == 4 && state == 7) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 7) begin
            segments <= segment_table[961];
        end
        if (number == 6 && state == 7) begin
            segments <= segment_table[961];
        end

        // Mantequilla (solo 1 digito, max 5 s).
        if (number == 0 && state == 8) begin
            segments <= segment_table[segundo_mantequilla_out];
        end
        if (number == 1 && state == 8) begin
            segments <= segment_table[961];
        end
        if (number == 2 && state == 8) begin
            segments <= segment_table[961];
        end
        if (number == 3 && state == 8) begin
            segments <= segment_table[961];
        end
        if (number == 4 && state == 8) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 8) begin
            segments <= segment_table[961];
        end
        if (number == 6 && state == 8) begin
            segments <= segment_table[961];
        end

        // Pizza.
        if (number == 0 && state == 9) begin
            segments <= segment_table[segundo_pizza_out];
        end
        if (number == 1 && state == 9) begin
            segments <= segment_table[segundo_pizza_out / 10];
        end
        if (number == 2 && state == 9) begin
            segments <= segment_table[961];
        end
        if (number == 3 && state == 9) begin
            segments <= segment_table[961];
        end
        if (number == 4 && state == 9) begin
            segments <= segment_table[961];
        end
        if (number == 5 && state == 9) begin
            segments <= segment_table[961];
        end
        if (number == 6 && state == 9) begin
            segments <= segment_table[961];
        end
    end
endmodule
