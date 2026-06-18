`timescale 1ns / 1ps

// =============================================================================
//  design.sv  -- ARTEFACTO GENERADO por generate.sh; no editar a mano.
//  RTL del simulador de microondas (top-level: Micro) aplanado en un unico
//  archivo para el panel "Design" de EDA Playground. Fuente: ../../rtl/*.v
// =============================================================================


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


// =============================================================================
// Modulo: tiempo
// Descripcion: Reloj de pared HH:MM:SS (formato 24 h). Corre con el reloj unico
//   clk y avanza un segundo cada pulso de en_s (clock-enable de 1 Hz). Con
//   modify_hour/modify_min activo, plus/minus ajustan hora o minuto.
// Entradas:
//   clk         - reloj de 100 MHz de la placa.
//   en_s        - enable de 1 Hz (un pulso por segundo).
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
    input  wire       clk,
    input  wire       en_s,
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

    always @(posedge clk or posedge rst) begin
      if (rst) begin
        segundo     <= 4;
        minuto      <= 52;
        hora        <= 19;
        segundo_out <= 4;
        minuto_out  <= 52;
        hora_out    <= 19;
      end else if (en_s) begin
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


// =============================================================================
// Modulo: estado
// Descripcion: FSM principal. Por flanco de clk, prioridad: start (toma
//   state_finish de timer) > cancel (IDLE) > timers > comida > potencia. Sin
//   entradas y con state_finish == 5 vuelve a IDLE.
//   Codigos de state: 2=sec_60 3=sec_10 4=sec_1 5=IDLE 6=descongelar 7=palomitas
//   8=mantequilla 9=pizza 10=100W 11=350W 12=700W.
// Entradas:
//   clk          - reloj de la FSM.
//   rst          - reset asincrono activo-alto (estado inicial: IDLE = 5).
//   start        - inicia el ciclo (carga state_finish).
//   cancel       - cancela y vuelve a IDLE.
//   sec_60/sec_10/sec_1 - seleccionan los timers ajustables.
//   descongelar/palomitas/mantequilla/pizza - presets de comida.
//   boton_100/boton_350/boton_700 - niveles de potencia.
//   state_finish - estado realimentado por timer (fin de cuenta / IDLE).
// Salidas:
//   state - codigo del modo actual (ver lista de codigos).
// =============================================================================
module estado(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       cancel,
    input  wire       sec_60,
    input  wire       sec_10,
    input  wire       sec_1,

    input  wire       descongelar,
    input  wire       palomitas,
    input  wire       mantequilla,
    input  wire       pizza,

    input  wire       boton_100,
    input  wire       boton_350,
    input  wire       boton_700,

    output reg  [3:0] state,
    input  wire [3:0] state_finish
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= 4'd5;   // IDLE inicial
        end else if (start) begin
            state <= state_finish;
        end else if (cancel) begin
            state <= 5;
        end else if (sec_60) begin
            state <= 2;
        end else if (sec_10) begin
            state <= 3;
        end else if (sec_1) begin
            state <= 4;
        end else if (descongelar) begin
            state <= 6;
        end else if (palomitas) begin
            state <= 7;
        end else if (mantequilla) begin
            state <= 8;
        end else if (pizza) begin
            state <= 9;
        end else if (boton_100) begin
            state <= 10;
        end else if (boton_350) begin
            state <= 11;
        end else if (boton_700) begin
            state <= 12;
        end else if (state_finish == 5) begin
            state <= state_finish;
        end
    end
endmodule


// =============================================================================
// Modulo: decoder
// Descripcion: Multiplexa los 8 displays de 7 segmentos. Corre con el reloj unico
//   clk y avanza el barrido en cada pulso de en_out (enable de ~1 kHz): 'number'
//   (0-7) selecciona el digito activo (displays, activo-bajo) y 'state' decide que
//   mostrar en 'segments': reloj (5), timers (2/3/4), comidas (6/7/8/9) o nivel de
//   potencia (10/11/12, letra 'P' + valor).
// Entradas:
//   number  - indice del display activo en el barrido (0-7).
//   clk     - reloj de 100 MHz de la placa.
//   en_out  - enable de ~1 kHz (un pulso por refresco de display).
//   rst     - reset asincrono activo-alto (displays y segments apagados).
//   state   - modo actual; decide la fuente de datos a mostrar.
//   segundo_out/minuto_out/hora_out - reloj de pared.
//   segundo_60_out/segundo_10_out/segundo_1_out - cuentas de los timers.
//   segundo_descongelar_out/segundo_palomitas_out/segundo_mantequilla_out/
//     segundo_pizza_out - cuentas de los presets de comida.
// Salidas:
//   displays - seleccion one-hot activo-bajo del digito activo (8 bits).
//   segments - patron de 7 segmentos del digito activo.
// =============================================================================
module decoder(
    input  wire [3:0]  number,
    input  wire        clk,
    input  wire        en_out,
    input  wire        rst,

    output reg  [7:0]  displays,
    output reg  [6:0]  segments,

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

    input  wire [3:0]  state
);
    // Patrones de 7 segmentos (orden a b c d e f g).
    localparam [6:0] OFF     = 7'b1111111;  // todos los segmentos apagados
    localparam [6:0] LETRA_P = 7'b0011000;  // letra 'P'

    // -------------------------------------------------------------------------
    // Funcion: seg7
    // Descripcion: Traduce un digito decimal (0-9) a su patron de 7 segmentos
    //   (orden a b c d e f g, activo-bajo). Para valores >9 devuelve OFF.
    // Entradas:
    //   d - digito a codificar (4 bits, 0-9).
    // Salidas:
    //   seg7 - patron de 7 segmentos del digito (valor de retorno).
    // -------------------------------------------------------------------------
    function [6:0] seg7;
        input [3:0] d;
        begin
            case (d)
                4'd0: seg7 = 7'b0000001;
                4'd1: seg7 = 7'b1001111;
                4'd2: seg7 = 7'b0010010;
                4'd3: seg7 = 7'b0000110;
                4'd4: seg7 = 7'b1001100;
                4'd5: seg7 = 7'b0100100;
                4'd6: seg7 = 7'b0100000;
                4'd7: seg7 = 7'b0001111;
                4'd8: seg7 = 7'b0000000;
                4'd9: seg7 = 7'b0000100;
                default: seg7 = OFF;
            endcase
        end
    endfunction

    always @(posedge clk or posedge rst) begin
      if (rst) begin
        displays <= 8'b11111111;   // todos los digitos deshabilitados
        segments <= 7'b1111111;    // todos los segmentos apagados
      end else if (en_out) begin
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
        if (number == 0 && state == 10) segments <= OFF;
        if (number == 1 && state == 10) segments <= OFF;
        if (number == 2 && state == 10) segments <= OFF;
        if (number == 7 && state == 10) segments <= OFF;
        if (number == 5 && state == 10) segments <= LETRA_P;
        if (number == 4 && state == 10) segments <= seg7(4'd1);
        if (number == 6 && state == 10) segments <= seg7(4'd0);
        if (number == 3 && state == 10) segments <= seg7(4'd0);

        // Potencia 350 W: "P 3 5 0".
        if (number == 0 && state == 11) segments <= OFF;
        if (number == 1 && state == 11) segments <= OFF;
        if (number == 2 && state == 11) segments <= OFF;
        if (number == 7 && state == 11) segments <= OFF;
        if (number == 5 && state == 11) segments <= LETRA_P;
        if (number == 4 && state == 11) segments <= seg7(4'd3);
        if (number == 6 && state == 11) segments <= seg7(4'd5);
        if (number == 3 && state == 11) segments <= seg7(4'd0);

        // Potencia 700 W: "P 7 0 0".
        if (number == 0 && state == 12) segments <= OFF;
        if (number == 1 && state == 12) segments <= OFF;
        if (number == 2 && state == 12) segments <= OFF;
        if (number == 7 && state == 12) segments <= OFF;
        if (number == 5 && state == 12) segments <= LETRA_P;
        if (number == 4 && state == 12) segments <= seg7(4'd7);
        if (number == 6 && state == 12) segments <= seg7(4'd0);
        if (number == 3 && state == 12) segments <= seg7(4'd0);

        // IDLE: reloj de pared HH:MM:SS.
        if (number == 0 && state == 5) segments <= seg7(segundo_out % 10);
        if (number == 1 && state == 5) segments <= seg7((segundo_out / 10) % 10);
        if (number == 2 && state == 5) segments <= seg7(minuto_out % 10);
        if (number == 3 && state == 5) segments <= seg7((minuto_out / 10) % 10);
        if (number == 4 && state == 5) segments <= seg7(hora_out % 10);
        if (number == 5 && state == 5) segments <= seg7((hora_out / 10) % 10);
        if (number == 6 && state == 5) segments <= OFF;

        // Timer 60 s.
        if (number == 0 && state == 2) segments <= seg7(segundo_60_out % 10);
        if (number == 1 && state == 2) segments <= seg7((segundo_60_out / 10) % 10);
        if (number == 7 && state == 2) segments <= seg7((segundo_60_out / 100) % 10);
        if (number == 2 && state == 2) segments <= OFF;
        if (number == 3 && state == 2) segments <= OFF;
        if (number == 4 && state == 2) segments <= OFF;
        if (number == 5 && state == 2) segments <= OFF;
        if (number == 6 && state == 2) segments <= OFF;

        // Timer 10 s.
        if (number == 0 && state == 3) segments <= seg7(segundo_10_out % 10);
        if (number == 1 && state == 3) segments <= seg7((segundo_10_out / 10) % 10);
        if (number == 7 && state == 3) segments <= seg7((segundo_10_out / 100) % 10);
        if (number == 2 && state == 3) segments <= OFF;
        if (number == 3 && state == 3) segments <= OFF;
        if (number == 4 && state == 3) segments <= OFF;
        if (number == 5 && state == 3) segments <= OFF;
        if (number == 6 && state == 3) segments <= OFF;

        // Timer 1 s.
        if (number == 0 && state == 4) segments <= seg7(segundo_1_out % 10);
        if (number == 1 && state == 4) segments <= seg7((segundo_1_out / 10) % 10);
        if (number == 7 && state == 4) segments <= seg7((segundo_1_out / 100) % 10);
        if (number == 2 && state == 4) segments <= OFF;
        if (number == 3 && state == 4) segments <= OFF;
        if (number == 4 && state == 4) segments <= OFF;
        if (number == 5 && state == 4) segments <= OFF;
        if (number == 6 && state == 4) segments <= OFF;

        // Descongelar.
        if (number == 0 && state == 6) segments <= seg7(segundo_descongelar_out % 10);
        if (number == 1 && state == 6) segments <= seg7((segundo_descongelar_out / 10) % 10);
        if (number == 2 && state == 6) segments <= OFF;
        if (number == 3 && state == 6) segments <= OFF;
        if (number == 4 && state == 6) segments <= OFF;
        if (number == 5 && state == 6) segments <= OFF;
        if (number == 6 && state == 6) segments <= OFF;

        // Palomitas.
        if (number == 0 && state == 7) segments <= seg7(segundo_palomitas_out % 10);
        if (number == 1 && state == 7) segments <= seg7((segundo_palomitas_out / 10) % 10);
        if (number == 2 && state == 7) segments <= OFF;
        if (number == 3 && state == 7) segments <= OFF;
        if (number == 4 && state == 7) segments <= OFF;
        if (number == 5 && state == 7) segments <= OFF;
        if (number == 6 && state == 7) segments <= OFF;

        // Mantequilla (solo 1 digito, max 5 s).
        if (number == 0 && state == 8) segments <= seg7(segundo_mantequilla_out % 10);
        if (number == 1 && state == 8) segments <= OFF;
        if (number == 2 && state == 8) segments <= OFF;
        if (number == 3 && state == 8) segments <= OFF;
        if (number == 4 && state == 8) segments <= OFF;
        if (number == 5 && state == 8) segments <= OFF;
        if (number == 6 && state == 8) segments <= OFF;

        // Pizza.
        if (number == 0 && state == 9) segments <= seg7(segundo_pizza_out % 10);
        if (number == 1 && state == 9) segments <= seg7((segundo_pizza_out / 10) % 10);
        if (number == 2 && state == 9) segments <= OFF;
        if (number == 3 && state == 9) segments <= OFF;
        if (number == 4 && state == 9) segments <= OFF;
        if (number == 5 && state == 9) segments <= OFF;
        if (number == 6 && state == 9) segments <= OFF;
      end
    end
endmodule

// --- Top-level: Micro (interconexion de todos los modulos) ---
module Micro(
    input  wire       clk,
    input  wire       rst,

    output wire [7:0] displays,
    output wire [6:0] segments,

    input  wire       up_start,
    input  wire       right_60,
    input  wire       down_cancel,
    input  wire       left_1,
    input  wire       center_10,

    input  wire       button_descongelar,
    input  wire       button_palomitas,
    input  wire       button_mantequilla,
    input  wire       button_pizza,

    output wire       aud_sd,
    output wire [15:0] leds,
    output wire       aux,

    input  wire       mod_hour,
    input  wire       mod_min,
    input  wire       plus,
    input  wire       minus,

    input  wire       boton_100,
    input  wire       boton_350,
    input  wire       boton_700
);
    // Enables derivados (clock-enable, reloj unico clk) y tonos de audio.
    wire en_s;      // enable de 1 Hz (base de un segundo)
    wire en_out;    // enable de ~1 kHz (mux de displays / muestreo de audio)
    wire clk_400;   // onda cuadrada de tono (dato para audio, no reloj)
    wire clk_1000;
    wire clk_10k;

    // Reloj de pared.
    wire [5:0] segundo_out;
    wire [5:0] minuto_out;
    wire [4:0] hora_out;

    // Cuentas de los temporizadores.
    wire [10:0] segundo_60_out;
    wire [10:0] segundo_10_out;
    wire [10:0] segundo_1_out;
    wire [5:0] segundo_descongelar_out, segundo_palomitas_out, segundo_mantequilla_out, segundo_pizza_out;

    wire finish_sound;
    wire activacion_out;
    wire [3:0] state;
    wire [3:0] state_finish;   // salida de timer que realimenta a 'estado'
    reg  [3:0] number;

    // Bus de botones consumido por audio.
    wire [8:0] buttons;
    assign buttons = {up_start, right_60, down_cancel, left_1, center_10,
                      button_descongelar, button_palomitas, button_mantequilla, button_pizza};

    clock_segundos u_clock_segundos (
        .clk_in(clk),
        .rst(rst),
        .en_s(en_s)
    );

    clock_divider u_clock_divider (
        .clk_in(clk),
        .rst(rst),
        .en_out(en_out),
        .clk_400Hz(clk_400),
        .clk_1kHz(clk_1000),
        .clk_10k(clk_10k)
    );

    tiempo u_tiempo (
        .clk(clk),
        .en_s(en_s),
        .rst(rst),
        .segundo_out(segundo_out),
        .minuto_out(minuto_out),
        .hora_out(hora_out),
        .modify_hour(mod_hour),
        .modify_min(mod_min),
        .plus(plus),
        .minus(minus)
    );

    estado u_estado (
        .clk(clk),
        .rst(rst),
        .start(up_start),
        .cancel(down_cancel),
        .sec_60(right_60),
        .sec_10(center_10),
        .sec_1(left_1),
        .descongelar(button_descongelar),
        .palomitas(button_palomitas),
        .mantequilla(button_mantequilla),
        .pizza(button_pizza),
        .state(state),
        .state_finish(state_finish),

        .boton_100(boton_100),
        .boton_350(boton_350),
        .boton_700(boton_700)
    );

    timer u_timer (
        .clk(clk),
        .en_s(en_s),
        .rst(rst),
        .button_s_60(right_60),
        .button_s_10(center_10),
        .button_s_1(left_1),
        .descongelar(button_descongelar),
        .palomitas(button_palomitas),
        .mantequilla(button_mantequilla),
        .pizza(button_pizza),
        .segundo_60_out(segundo_60_out),
        .segundo_10_out(segundo_10_out),
        .segundo_1_out(segundo_1_out),
        .segundo_descongelar_out(segundo_descongelar_out),
        .segundo_palomitas_out(segundo_palomitas_out),
        .segundo_mantequilla_out(segundo_mantequilla_out),
        .segundo_pizza_out(segundo_pizza_out),
        .state(state),
        .state_finish(state_finish),

        .activation_sound(activacion_out),
        .finish_sound(finish_sound),
        .start(up_start),
        .cancel(down_cancel)
    );

    sonido_final u_sonido_final (
        .clk(clk),
        .en_s(en_s),
        .rst(rst),
        .activacion(finish_sound),
        .leds(leds),
        .activacion_out(activacion_out)
    );

    audio u_audio (
        .clk(clk),
        .en(en_out),
        .rst(rst),
        .clk_1(clk_400),
        .clk_2(clk_10k),
        .clk_3(clk_1000),
        .state(state),
        .out(aux),
        .aud_sd(aud_sd),
        .activation(activacion_out),
        .buttons(buttons)
    );

    decoder u_decoder (
        .number(number),
        .clk(clk),
        .en_out(en_out),
        .rst(rst),
        .displays(displays),
        .segments(segments),

        .segundo_out(segundo_out),
        .minuto_out(minuto_out),
        .hora_out(hora_out),

        .segundo_60_out(segundo_60_out),
        .segundo_10_out(segundo_10_out),
        .segundo_1_out (segundo_1_out),
        .segundo_descongelar_out(segundo_descongelar_out),
        .segundo_palomitas_out(segundo_palomitas_out),
        .segundo_mantequilla_out(segundo_mantequilla_out),
        .segundo_pizza_out(segundo_pizza_out),

        .state(state_finish)
    );

    // Ciclo 0..7 que refresca cada display por turnos (un paso por pulso en_out).
    always @(posedge clk or posedge rst) begin
        if (rst)         number <= 0;
        else if (en_out) number <= (number == 7) ? 0 : number + 1;
    end

endmodule
