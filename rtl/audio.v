`timescale 1ns / 1ps

// audio: salida PWM (out) y habilitacion del amplificador (aud_sd) de la Nexys 4.
// Prioridad: boton (click, clk_3) > activation (alarma, clk_2) >
// state != IDLE (tono de coccion, clk_1) > reposo.
module audio(
    input  wire       clk,
    input  wire       clk_1,   // 400 Hz, tono de coccion
    input  wire       clk_2,   // 10 kHz, alarma de fin
    input  wire       clk_3,   // 4 kHz, click de boton
    input  wire [3:0] state,
    output reg        out = 1'b0,
    output reg        aud_sd = 1'b1,   // amplificador habilitado por defecto
    input  wire       activation,
    input  wire [8:0] buttons
);
    reg [8:0]  bttn_state   = 9'b000000000;
    reg [12:0] bttn_counter = 0;
    wire counter_done = (bttn_counter >= 4_000);

    always @(posedge clk) begin
        if (!bttn_state && (state != 5)) begin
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
            bttn_state <= buttons;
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
endmodule
