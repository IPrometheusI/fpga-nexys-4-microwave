`timescale 1ns / 1ps

// =============================================================================
// Modulo: audio
// Descripcion: Genera la salida PWM (out) y la habilitacion del amplificador
//   (aud_sd) de la Nexys 4. Prioridad: boton (click, clk_3) > activation (alarma,
//   clk_2) > state != IDLE (tono de coccion, clk_1) > reposo. Corre con el reloj
//   unico clk y muestrea en cada pulso de en (enable de ~1 kHz, antes clk_out).
// Entradas:
//   clk        - reloj de 100 MHz de la placa.
//   en         - enable de ~1 kHz (un pulso por muestra; antes el reloj clk_out).
//   rst        - reset asincrono activo-alto (out=0, amplificador habilitado).
//   clk_1      - onda cuadrada (tono de coccion).
//   clk_2      - onda cuadrada (alarma de fin).
//   clk_3      - onda cuadrada (click de boton).
//   state      - estado actual de la FSM (5 = IDLE).
//   activation - alarma de fin de ciclo activa.
//   buttons    - bus de 9 botones crudos; != 0 dispara el click.
// Salidas:
//   out    - senal PWM hacia el conector de audio.
//   aud_sd - habilitacion del amplificador (1 = habilitado).
// =============================================================================
module audio(
    input  wire       clk,
    input  wire       en,
    input  wire       rst,
    input  wire       clk_1,   // onda cuadrada, tono de coccion
    input  wire       clk_2,   // onda cuadrada, alarma de fin
    input  wire       clk_3,   // onda cuadrada, click de boton
    input  wire [3:0] state,
    output reg        out,
    output reg        aud_sd,
    input  wire       activation,
    input  wire [8:0] buttons
);
    reg        bttn_active;
    reg [11:0] bttn_counter;
    wire counter_done = (bttn_counter >= 4_000);

    always @(posedge clk or posedge rst) begin
      if (rst) begin
        out          <= 1'b0;
        aud_sd       <= 1'b1;   // amplificador habilitado por defecto
        bttn_active  <= 1'b0;
        bttn_counter <= 0;
      end else if (en) begin
        if (!bttn_active && (state != 5)) begin
            bttn_counter <= 0;
        end

        if (buttons != 9'b000000000) begin
            if (!counter_done) begin
                bttn_counter <= bttn_counter + 1;
                out          <= clk_3;
            end else begin
                out          <= 0;
                bttn_counter <= 0;
            end
            bttn_active <= 1'b1;
        end else if (activation) begin
            out    <= clk_2;
            aud_sd <= 1;
        end else if (state != 5) begin
            out    <= clk_1;
            aud_sd <= 1;
        end else begin
            aud_sd <= 1;
        end
      end
    end
endmodule
