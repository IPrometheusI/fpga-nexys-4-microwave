`timescale 1ns / 1ps

// =============================================================================
// Modulo: tiempo
// Descripcion: Reloj de pared HH:MM:SS (formato 24 h). En modo normal avanza con
//   clk_s; con modify_hour/modify_min activo, plus/minus ajustan hora o minuto.
// Entradas:
//   clk_s       - base de tiempo de 1 Hz.
//   rst         - reset asincrono activo-alto (reloj a 19:52:04).
//   modify_hour - habilita el ajuste manual de la hora.
//   modify_min  - habilita el ajuste manual del minuto.
//   plus        - incrementa el campo en ajuste.
//   minus       - decrementa el campo en ajuste.
// Salidas:
//   segundo_out - segundos (0-59).
//   minuto_out  - minutos (0-59).
//   hora_out    - horas (0-23).
// =============================================================================
module tiempo(
    input  wire       clk_s,
    input  wire       rst,
    output reg  [5:0] segundo_out,
    output reg  [5:0] minuto_out,
    output reg  [4:0] hora_out,
    input  wire       modify_hour,
    input  wire       modify_min,
    input  wire       plus,
    input  wire       minus
);
    reg [5:0] segundo;
    reg [5:0] minuto;
    reg [4:0] hora;

    always @(posedge clk_s or posedge rst) begin
      if (rst) begin
        segundo     <= 4;
        minuto      <= 52;
        hora        <= 19;
        segundo_out <= 4;
        minuto_out  <= 52;
        hora_out    <= 19;
      end else begin
        if ((modify_hour == 0) && (modify_min == 0)) begin
            segundo <= segundo + 1;
            if (segundo == 59) begin
                segundo <= 0;
                minuto  <= minuto + 1;
                if (minuto == 59) begin
                    minuto <= 0;
                    hora   <= hora + 1;
                    if (hora == 23) begin
                        hora <= 0;
                    end
                end
            end
        end else if (modify_hour && (modify_min == 0)) begin
            if (plus && (minus == 0) && (hora < 23)) begin
                hora <= hora + 1;
            end else if ((plus == 0) && minus && (hora > 0)) begin
                hora <= hora - 1;
            end
        end else if ((modify_hour == 0) && modify_min) begin
            if (plus && (minus == 0) && (minuto < 60)) begin
                minuto <= minuto + 1;
            end else if ((plus == 0) && minus && (minuto > 0)) begin
                minuto <= minuto - 1;
            end
        end

        segundo_out <= segundo;
        minuto_out  <= minuto;
        hora_out    <= hora;
      end
    end
endmodule
