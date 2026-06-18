`timescale 1ns / 1ps

// =============================================================================
// Modulo: timer
// Descripcion: Nucleo de la cuenta regresiva. Segun state gestiona los timers
//   ajustables (60/10/1 s, acumulables al repetir el boton), los tiempos de
//   comida (descongelar 20, palomitas 30, mantequilla 5, pizza 15 s) y los
//   niveles de potencia (100/350/700 W, solo fijan el estado). start/cancel
//   pausan y cancelan. Corre con el reloj unico clk y avanza un paso por cada
//   pulso de en_s (clock-enable de 1 Hz).
// Entradas:
//   clk              - reloj de 100 MHz de la placa.
//   en_s             - enable de 1 Hz (un pulso por segundo).
//   rst              - reset asincrono activo-alto (cuentas a su valor por
//                      defecto, state_finish = IDLE = 5).
//   button_s_60/button_s_10/button_s_1 - acumulan 60/10/1 s al pulsar.
//   descongelar/palomitas/mantequilla/pizza - cargan el preset de comida.
//   state            - modo actual (de 'estado').
//   activation_sound - aviso activo de sonido_final (realimentacion).
//   start            - arranca la cuenta regresiva.
//   cancel           - cancela la cuenta.
// Salidas:
//   segundo_60_out/segundo_10_out/segundo_1_out - cuentas de los timers (11b).
//   segundo_descongelar_out/segundo_palomitas_out/segundo_mantequilla_out/
//     segundo_pizza_out - cuentas de los presets de comida (6b).
//   state_finish     - estado realimentado a 'estado' (fin de cuenta / IDLE).
//   finish_sound     - pide el aviso de fin de ciclo a sonido_final.
// =============================================================================
module timer(
    input  wire        clk,
    input  wire        en_s,
    input  wire        rst,

    input  wire        button_s_60,
    input  wire        button_s_10,
    input  wire        button_s_1,

    input  wire        descongelar,
    input  wire        palomitas,
    input  wire        mantequilla,
    input  wire        pizza,

    output reg  [10:0] segundo_60_out,
    output reg  [10:0] segundo_10_out,
    output reg  [10:0] segundo_1_out,

    output reg  [5:0]  segundo_descongelar_out,
    output reg  [5:0]  segundo_palomitas_out,
    output reg  [5:0]  segundo_mantequilla_out,
    output reg  [5:0]  segundo_pizza_out,

    input  wire [3:0]  state,
    output reg  [3:0]  state_finish,

    input  wire        activation_sound,
    output reg         finish_sound,
    input  wire        start,
    input  wire        cancel
);
    reg [10:0] segundo_60;
    reg [10:0] segundo_10;
    reg [10:0] segundo_1;

    reg [5:0] segundo_descongelar;
    reg [5:0] segundo_palomitas;
    reg [5:0] segundo_mantequilla;
    reg [5:0] segundo_pizza;

    // Latches: marcan que temporizador esta activo.
    reg active_60, active_10, active_1;
    reg active_descongelar, active_palomitas, active_mantequilla, active_pizza;

    reg [2:0]  counter;
    reg [2:0]  cancel_count;
    reg        finish_count;
    reg [3:0]  last_state;
    reg [10:0] maximo_10;   // tope para no recargar por encima del valor fijado
    reg [10:0] maximo_60;
    reg [10:0] maximo_1;

    always @(posedge clk or posedge rst) begin
      if (rst) begin
        // Valores por defecto del panel: IDLE y cuentas base.
        state_finish            <= 4'd5;   // IDLE inicial
        finish_sound            <= 1'b0;
        segundo_60              <= 60;
        segundo_10              <= 10;
        segundo_1               <= 1;
        segundo_descongelar     <= 20;
        segundo_palomitas       <= 30;
        segundo_mantequilla     <= 5;
        segundo_pizza           <= 15;
        active_60               <= 1'b0;
        active_10               <= 1'b0;
        active_1                <= 1'b0;
        active_descongelar      <= 1'b0;
        active_palomitas        <= 1'b0;
        active_mantequilla      <= 1'b0;
        active_pizza            <= 1'b0;
        counter                 <= 0;
        cancel_count            <= 0;
        finish_count            <= 1'b0;
        last_state              <= 4'd5;
        maximo_10               <= 10;
        maximo_60               <= 60;
        maximo_1                <= 1;
        segundo_60_out          <= 60;
        segundo_10_out          <= 10;
        segundo_1_out           <= 1;
        segundo_descongelar_out <= 20;
        segundo_palomitas_out   <= 30;
        segundo_mantequilla_out <= 5;
        segundo_pizza_out       <= 15;
      end else if (en_s) begin
        // Temporiza la senal de alarma (finish_sound).
        if (counter == 6) begin
            finish_sound = activation_sound;
            counter <= 0;
        end else begin
            counter = counter + 1;
        end

        // Cancelar: reinicia los temporizadores ajustables a su valor por defecto.
        if (cancel) begin
            maximo_1  = 1;
            maximo_10 = 10;
            maximo_60 = 60;
            active_60 = 0;
            active_10 = 0;
            active_1  = 0;
            segundo_60 = 60;
            segundo_10 = 10;
            segundo_1  = 1;
        end

        // Pausa/cancelacion/fin fuera de un modo activo.
        if (state != 2 && state != 3 && state != 4 && state != 6 && state != 7 &&
            state != 8 && state != 9 && state != 10 && state != 11 && state != 12) begin

            if (state == 5 && cancel_count == 0) begin
                cancel_count <= 1;
            end else if (cancel_count && start) begin
                // Reanudar: vuelve al ultimo estado activo.
                cancel_count = 0;
                state_finish = last_state;
            end else if ((cancel_count && state == 5 && cancel) || finish_count) begin
                // Cancelacion total o fin de ciclo: reinicia todo a IDLE.
                active_60 = 0;
                active_10 = 0;
                active_1  = 0;
                active_descongelar = 0;
                active_palomitas   = 0;
                active_mantequilla = 0;
                active_pizza       = 0;

                segundo_60 = 60;
                segundo_10 = 10;
                segundo_1  = 1;

                segundo_descongelar = 20;
                segundo_palomitas   = 30;
                segundo_mantequilla = 5;
                segundo_pizza       = 15;

                state_finish = 5;

                maximo_1  = 1;
                maximo_10 = 10;
                maximo_60 = 60;

                finish_count = 0;
                last_state   = 5;
            end
        end

        // Temporizador de 60 s.
        if ((button_s_60 || active_60) && state == 2) begin
            if (button_s_60 && active_60) begin
                segundo_60 = segundo_60 + 60;   // acumula otros 60 s al repetir el boton
                maximo_60  = segundo_60;
            end
            active_60    <= 1;
            state_finish <= 2;

            if (segundo_60 == 0) begin
                active_60    <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter      <= 0;
                segundo_60   <= 60;
                state_finish <= 5;
                maximo_60     = segundo_60;
            end else if (start || ((segundo_60 < maximo_60) && (segundo_60 >= 1))) begin
                segundo_60 <= segundo_60 - 1;
                last_state  = 2;
            end
        end
        segundo_60_out <= segundo_60;

        // Temporizador de 10 s.
        if ((button_s_10 || active_10) && state == 3) begin
            if (button_s_10 && active_10) begin
                segundo_10 = segundo_10 + 10;   // acumula otros 10 s al repetir el boton
                maximo_10  = segundo_10;
            end
            active_10    <= 1;
            state_finish <= 3;

            if (segundo_10 == 0) begin
                active_10    <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter      <= 0;
                segundo_10   <= 10;
                state_finish <= 5;
                maximo_10    <= segundo_10;
            end else if (start || ((segundo_10 < maximo_10) && (segundo_10 >= 1))) begin
                segundo_10 <= segundo_10 - 1;
                last_state  = 3;
            end
        end
        segundo_10_out <= segundo_10;

        // Niveles de potencia: solo fijan el estado (el valor a mostrar lo dibuja
        // el decoder con patrones fijos).
        if (state == 10) state_finish = 10;
        if (state == 11) state_finish = 11;
        if (state == 12) state_finish = 12;

        // Temporizador de 1 s.
        if ((button_s_1 || active_1) && state == 4) begin
            if (button_s_1 && active_1) begin
                segundo_1 = segundo_1 + 1;      // acumula otro segundo al repetir el boton
                maximo_1  = segundo_1;
            end
            active_1     <= 1;
            state_finish <= 4;

            if (segundo_1 == 0) begin
                active_1     <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter      <= 0;
                segundo_1    <= 1;
                state_finish <= 5;
                maximo_1      = segundo_1;
            end else if (start || ((segundo_1 < maximo_1) && (segundo_1 >= 1))) begin
                segundo_1 <= segundo_1 - 1;
                last_state = 4;
            end
        end
        segundo_1_out <= segundo_1;

        // Descongelar (20 s).
        if ((descongelar || active_descongelar) && state == 6) begin
            active_descongelar <= 1;
            state_finish       <= 6;
            if (segundo_descongelar == 0) begin
                active_descongelar  <= 0;
                finish_count        <= 1;
                finish_sound        <= 1;
                counter             <= 0;
                segundo_descongelar <= 20;
                state_finish        <= 5;
            end else begin
                segundo_descongelar <= segundo_descongelar - 1;
                last_state           = 6;
            end
        end
        segundo_descongelar_out <= segundo_descongelar;

        // Palomitas (30 s).
        if ((palomitas || active_palomitas) && state == 7) begin
            active_palomitas <= 1;
            state_finish     <= 7;
            if (segundo_palomitas == 0) begin
                active_palomitas  <= 0;
                finish_count      <= 1;
                finish_sound      <= 1;
                counter           <= 0;
                segundo_palomitas <= 30;
                state_finish      <= 5;
            end else begin
                segundo_palomitas <= segundo_palomitas - 1;
                last_state         = 7;
            end
        end
        segundo_palomitas_out <= segundo_palomitas;

        // Mantequilla (5 s).
        if ((mantequilla || active_mantequilla) && state == 8) begin
            active_mantequilla <= 1;
            state_finish       <= 8;
            if (segundo_mantequilla == 0) begin
                active_mantequilla  <= 0;
                finish_count        <= 1;
                finish_sound        <= 1;
                counter             <= 0;
                segundo_mantequilla <= 5;
                state_finish        <= 5;
            end else begin
                segundo_mantequilla <= segundo_mantequilla - 1;
                last_state           = 8;
            end
        end
        segundo_mantequilla_out <= segundo_mantequilla;

        // Pizza (15 s).
        if ((pizza || active_pizza) && state == 9) begin
            active_pizza <= 1;
            state_finish <= 9;
            if (segundo_pizza == 0) begin
                active_pizza  <= 0;
                finish_count  <= 1;
                finish_sound  <= 1;
                counter       <= 0;
                segundo_pizza <= 15;
                state_finish  <= 5;
            end else begin
                segundo_pizza <= segundo_pizza - 1;
                last_state     = 9;
            end
        end
        segundo_pizza_out <= segundo_pizza;
      end
    end
endmodule
