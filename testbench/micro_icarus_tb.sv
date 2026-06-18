`timescale 1ns/1ps

// =============================================================================
// Modulo: micro_icarus_tb
// Descripcion: Banco de pruebas procedimental (Icarus) del top-level Micro.
//   Instancia el DUT, fuerza relojes internos acelerados (force dut.clk_*) para
//   no esperar los divisores reales, ejecuta una regresion dirigida de comandos
//   y acumula cobertura de estados/displays. Imprime ICARUS_RESULT/ICARUS_PASS.
// Entradas: ninguna (top-level de simulacion).
// Salidas: ninguna (reporta por $display; termina con $finish/$fatal).
// =============================================================================
module micro_icarus_tb;
    localparam int ST_SEC60       = 2;
    localparam int ST_SEC10       = 3;
    localparam int ST_SEC1        = 4;
    localparam int ST_IDLE        = 5;
    localparam int ST_DESCONGELAR = 6;
    localparam int ST_PALOMITAS   = 7;
    localparam int ST_MANTEQUILLA = 8;
    localparam int ST_PIZZA       = 9;
    localparam int ST_P100        = 10;
    localparam int ST_P350        = 11;
    localparam int ST_P700        = 12;

    reg clk;
    reg rst;

    wire [7:0] displays;
    wire [6:0] segments;
    wire       aud_sd;
    wire [15:0] leds;
    wire       aux;

    reg up_start;
    reg right_60;
    reg down_cancel;
    reg left_1;
    reg center_10;
    reg button_descongelar;
    reg button_palomitas;
    reg button_mantequilla;
    reg button_pizza;
    reg mod_hour;
    reg mod_min;
    reg plus;
    reg minus;
    reg boton_100;
    reg boton_350;
    reg boton_700;

    reg fast_clk_400;
    reg fast_clk_1000;
    reg fast_clk_10k;
    integer div_s;
    integer div_out;
    wire en_s_fast   = (div_s   == 0);   // pulso combinacional de 1 ciclo
    wire en_out_fast = (div_out == 0);

    integer errors;
    integer checks;
    integer state_seen [0:15];
    integer cmd_seen [0:16];
    integer display_seen [0:7];
    integer finish_seen;
    integer led_seen;

    Micro dut (
        .clk(clk),
        .rst(rst),
        .displays(displays),
        .segments(segments),
        .up_start(up_start),
        .right_60(right_60),
        .down_cancel(down_cancel),
        .left_1(left_1),
        .center_10(center_10),
        .button_descongelar(button_descongelar),
        .button_palomitas(button_palomitas),
        .button_mantequilla(button_mantequilla),
        .button_pizza(button_pizza),
        .aud_sd(aud_sd),
        .leds(leds),
        .aux(aux),
        .mod_hour(mod_hour),
        .mod_min(mod_min),
        .plus(plus),
        .minus(minus),
        .boton_100(boton_100),
        .boton_350(boton_350),
        .boton_700(boton_700)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Reset asincrono: activo al arranque, se libera antes del estimulo.
    initial begin
        rst = 1'b1;
        #25;
        rst = 1'b0;
    end

    initial fast_clk_400 = 1'b0;
    initial fast_clk_1000 = 1'b0;
    initial fast_clk_10k = 1'b0;
    initial div_s = 0;
    initial div_out = 0;

    // Enables internos acelerados (pulsos de 1 ciclo): evitan esperar los divisores
    // reales (1 Hz / 1 kHz). en_s periodo 4, en_out periodo 3. press_cmd sincroniza
    // cada pulsacion a un unico pulso de en_s (un evento de timer exacto).
    always @(posedge clk) div_s   <= (div_s   == 3) ? 0 : div_s   + 1;
    always @(posedge clk) div_out <= (div_out == 2) ? 0 : div_out + 1;
    // Tonos de audio (ondas cuadradas, datos para u_audio).
    always #35  fast_clk_400 = ~fast_clk_400;
    always #25  fast_clk_1000 = ~fast_clk_1000;
    always #15  fast_clk_10k = ~fast_clk_10k;

    initial begin
        #1;
        force dut.en_s = en_s_fast;
        force dut.en_out = en_out_fast;
        force dut.clk_400 = fast_clk_400;
        force dut.clk_1000 = fast_clk_1000;
        force dut.clk_10k = fast_clk_10k;
    end

    always @(posedge clk) begin
        if (!$isunknown(dut.state) && dut.state < 16) begin
            state_seen[dut.state] = 1;
        end

        case (displays)
            8'b11111110: display_seen[0] = 1;
            8'b11111101: display_seen[1] = 1;
            8'b11110111: display_seen[2] = 1;
            8'b11101111: display_seen[3] = 1;
            8'b10111111: display_seen[4] = 1;
            8'b01111111: display_seen[5] = 1;
            8'b11011111: display_seen[6] = 1;
            8'b11111011: display_seen[7] = 1;
            default: begin
            end
        endcase

        if (dut.finish_sound === 1'b1) finish_seen = 1;
        if (leds !== 16'h0000 && !$isunknown(leds)) led_seen = 1;
    end

    // -------------------------------------------------------------------------
    // Task: clear_inputs
    // Descripcion: Pone a 0 todas las senales de estimulo del DUT (botones y
    //   ajustes), dejando el panel en reposo.
    // Entradas: ninguna.
    // Salidas: ninguna (escribe los reg de estimulo del TB).
    // -------------------------------------------------------------------------
    task automatic clear_inputs;
        begin
            up_start = 1'b0;
            right_60 = 1'b0;
            down_cancel = 1'b0;
            left_1 = 1'b0;
            center_10 = 1'b0;
            button_descongelar = 1'b0;
            button_palomitas = 1'b0;
            button_mantequilla = 1'b0;
            button_pizza = 1'b0;
            mod_hour = 1'b0;
            mod_min = 1'b0;
            plus = 1'b0;
            minus = 1'b0;
            boton_100 = 1'b0;
            boton_350 = 1'b0;
            boton_700 = 1'b0;
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: wait_cycles
    // Descripcion: Espera n flancos de subida de clk (con un pequeno desfase #1
    //   tras cada uno) para sincronizar el estimulo.
    // Entradas:
    //   n - numero de ciclos de reloj a esperar.
    // Salidas: ninguna.
    // -------------------------------------------------------------------------
    task automatic wait_cycles(input integer n);
        integer i;
        begin
            for (i = 0; i < n; i = i + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: check
    // Descripcion: Registra un chequeo: incrementa 'checks' y, si la condicion es
    //   falsa, incrementa 'errors' e imprime el mensaje de error.
    // Entradas:
    //   condition - resultado del chequeo (1 = ok).
    //   msg       - texto a mostrar si falla.
    // Salidas: ninguna (actualiza los contadores checks/errors).
    // -------------------------------------------------------------------------
    task automatic check(input bit condition, input string msg);
        begin
            checks = checks + 1;
            if (!condition) begin
                errors = errors + 1;
                $display("ERROR %0t: %s", $time, msg);
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: press_cmd
    // Descripcion: Simula la pulsacion de un comando (1-16). Mantiene el comando
    //   hasta que el dominio en_s (timer) registre EXACTAMENTE un evento y luego
    //   libera, para una semantica determinista (sin acumulacion espuria).
    //   Marca cmd_seen[cmd] para cobertura.
    // Entradas:
    //   cmd         - codigo de comando (1=start, 2=cancel, 3=60s, ..., 16=min-).
    //   hold_cycles - compatibilidad de firma; la duracion la fija el pulso en_s.
    // Salidas: ninguna (acciona las entradas del DUT).
    // -------------------------------------------------------------------------
    task automatic press_cmd(input integer cmd, input integer hold_cycles);
        begin
            clear_inputs();
            cmd_seen[cmd] = 1;
            @(posedge clk);
            case (cmd)
                1:  up_start = 1'b1;
                2:  down_cancel = 1'b1;
                3:  right_60 = 1'b1;
                4:  center_10 = 1'b1;
                5:  left_1 = 1'b1;
                6:  button_descongelar = 1'b1;
                7:  button_palomitas = 1'b1;
                8:  button_mantequilla = 1'b1;
                9:  button_pizza = 1'b1;
                10: boton_100 = 1'b1;
                11: boton_350 = 1'b1;
                12: boton_700 = 1'b1;
                13: begin mod_hour = 1'b1; plus = 1'b1; end
                14: begin mod_hour = 1'b1; minus = 1'b1; end
                15: begin mod_min = 1'b1; plus = 1'b1; end
                16: begin mod_min = 1'b1; minus = 1'b1; end
                default: begin
                end
            endcase
            // Mantener el comando hasta UN pulso de en_s con el estado ya activo
            // (un unico evento de timer), luego soltar antes del siguiente pulso.
            @(posedge clk);                            // 'estado' fija el nuevo estado
            @(posedge clk);                            // margen: estado ya activo
            while (dut.en_s !== 1'b1) @(posedge clk);  // espera un pulso de en_s
            @(posedge clk);
            clear_inputs();
            wait_cycles(8);
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: expect_state
    // Descripcion: Tras un par de ciclos, comprueba que dut.state es el esperado.
    // Entradas:
    //   expected - codigo de estado esperado.
    //   label    - etiqueta del chequeo para el mensaje de error.
    // Salidas: ninguna (llama a check()).
    // -------------------------------------------------------------------------
    task automatic expect_state(input integer expected, input string label);
        begin
            wait_cycles(2);
            check(dut.state === expected[3:0],
                  $sformatf("%s: state esperado=%0d observado=%0d",
                            label, expected, dut.state));
        end
    endtask

    // -------------------------------------------------------------------------
    // Funcion: legal_segment
    // Descripcion: Indica si un patron de 7 segmentos es uno de los validos que
    //   produce el decoder (digitos 0-9, apagado o letra 'P').
    // Entradas:
    //   seg - patron de 7 segmentos a validar.
    // Salidas:
    //   legal_segment - 1 si el patron es legal, 0 si no (valor de retorno).
    // -------------------------------------------------------------------------
    function automatic bit legal_segment(input [6:0] seg);
        begin
            case (seg)
                7'b0000001,
                7'b1001111,
                7'b0010010,
                7'b0000110,
                7'b1001100,
                7'b0100100,
                7'b0100000,
                7'b0001111,
                7'b0000000,
                7'b0000100,
                7'b1111111,
                7'b0011000: legal_segment = 1'b1;
                default:    legal_segment = 1'b0;
            endcase
        end
    endfunction

    // -------------------------------------------------------------------------
    // Funcion: active_low_onehot
    // Descripcion: Indica si 'value' selecciona exactamente un display en formato
    //   one-hot activo-bajo (un solo bit en 0).
    // Entradas:
    //   value - vector de seleccion de displays (8 bits).
    // Salidas:
    //   active_low_onehot - 1 si es one-hot activo-bajo, 0 si no.
    // -------------------------------------------------------------------------
    function automatic bit active_low_onehot(input [7:0] value);
        begin
            case (value)
                8'b11111110,
                8'b11111101,
                8'b11110111,
                8'b11101111,
                8'b10111111,
                8'b01111111,
                8'b11011111,
                8'b11111011: active_low_onehot = 1'b1;
                default:    active_low_onehot = 1'b0;
            endcase
        end
    endfunction

    // -------------------------------------------------------------------------
    // Task: check_display_scan
    // Descripcion: Tras 80 ciclos, comprueba que se observaron los 8 displays en
    //   el barrido y que displays/segments tienen patrones validos.
    // Entradas: ninguna.
    // Salidas: ninguna (llama a check()).
    // -------------------------------------------------------------------------
    task automatic check_display_scan;
        integer i;
        begin
            wait_cycles(80);
            for (i = 0; i < 8; i = i + 1) begin
                check(display_seen[i] == 1,
                      $sformatf("display %0d no fue observado", i));
            end
            check(active_low_onehot(displays),
                  $sformatf("displays no es one-hot activo-bajo: %08b", displays));
            check(legal_segment(segments),
                  $sformatf("segmentos tienen patron inesperado: %07b", segments));
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: check_all_states_covered
    // Descripcion: Comprueba que durante la regresion se visitaron todos los
    //   estados (IDLE, timers, comidas y potencias).
    // Entradas: ninguna.
    // Salidas: ninguna (llama a check()).
    // -------------------------------------------------------------------------
    task automatic check_all_states_covered;
        begin
            check(state_seen[ST_IDLE] == 1, "No se cubrio estado IDLE");
            check(state_seen[ST_SEC60] == 1, "No se cubrio estado SEC60");
            check(state_seen[ST_SEC10] == 1, "No se cubrio estado SEC10");
            check(state_seen[ST_SEC1] == 1, "No se cubrio estado SEC1");
            check(state_seen[ST_DESCONGELAR] == 1, "No se cubrio estado DESCONGELAR");
            check(state_seen[ST_PALOMITAS] == 1, "No se cubrio estado PALOMITAS");
            check(state_seen[ST_MANTEQUILLA] == 1, "No se cubrio estado MANTEQUILLA");
            check(state_seen[ST_PIZZA] == 1, "No se cubrio estado PIZZA");
            check(state_seen[ST_P100] == 1, "No se cubrio estado P100");
            check(state_seen[ST_P350] == 1, "No se cubrio estado P350");
            check(state_seen[ST_P700] == 1, "No se cubrio estado P700");
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: run_directed_regression
    // Descripcion: Secuencia dirigida de comandos que recorre cancel, potencias,
    //   timers (60/10/1 s), presets de comida y ajustes de reloj, verificando el
    //   estado y los rangos de las cuentas, mas el barrido de displays y la
    //   cobertura de estados.
    // Entradas: ninguna.
    // Salidas: ninguna (acumula resultados en checks/errors).
    // -------------------------------------------------------------------------
    task automatic run_directed_regression;
        begin
            press_cmd(2, 4);
            expect_state(ST_IDLE, "cancel inicial");

            press_cmd(10, 4);
            expect_state(ST_P100, "boton 100W");
            press_cmd(11, 4);
            expect_state(ST_P350, "boton 350W");
            press_cmd(12, 4);
            expect_state(ST_P700, "boton 700W");

            press_cmd(3, 4);
            expect_state(ST_SEC60, "boton 60s");
            press_cmd(2, 4);
            expect_state(ST_IDLE, "cancel despues 60s");

            press_cmd(4, 4);
            expect_state(ST_SEC10, "boton 10s");
            press_cmd(2, 4);
            expect_state(ST_IDLE, "cancel despues 10s");

            press_cmd(5, 4);
            expect_state(ST_SEC1, "boton 1s");
            wait_cycles(60);
            check(dut.segundo_1_out <= 11'd1,
                  $sformatf("segundo_1_out fuera de rango: %0d", dut.segundo_1_out));
            press_cmd(2, 4);
            expect_state(ST_IDLE, "cancel despues 1s");

            press_cmd(6, 4);
            expect_state(ST_DESCONGELAR, "boton descongelar");
            check(dut.segundo_descongelar_out <= 6'd20,
                  $sformatf("descongelar fuera de rango: %0d", dut.segundo_descongelar_out));
            press_cmd(2, 4);

            press_cmd(7, 4);
            expect_state(ST_PALOMITAS, "boton palomitas");
            check(dut.segundo_palomitas_out <= 6'd30,
                  $sformatf("palomitas fuera de rango: %0d", dut.segundo_palomitas_out));
            press_cmd(2, 4);

            press_cmd(8, 4);
            expect_state(ST_MANTEQUILLA, "boton mantequilla");
            check(dut.segundo_mantequilla_out <= 6'd5,
                  $sformatf("mantequilla fuera de rango: %0d", dut.segundo_mantequilla_out));
            press_cmd(2, 4);

            press_cmd(9, 4);
            expect_state(ST_PIZZA, "boton pizza");
            check(dut.segundo_pizza_out <= 6'd15,
                  $sformatf("pizza fuera de rango: %0d", dut.segundo_pizza_out));
            press_cmd(2, 4);

            press_cmd(13, 4);
            press_cmd(14, 4);
            press_cmd(15, 4);
            press_cmd(16, 4);

            check(aud_sd === 1'b1, "aud_sd no esta habilitado");
            check_display_scan();
            check_all_states_covered();
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: run_reset_test
    // Descripcion: Verifica el reset asincrono. Lleva el DUT a un estado activo
    //   (timer de 60 s con el reloj de pared ya avanzado), comprueba que esta
    //   fuera de reposo, asierta rst y comprueba que TODOS los registros visibles
    //   vuelven a su valor de arranque (IDLE, cuentas por defecto, reloj a
    //   19:52:04, displays/segmentos apagados). Luego libera rst.
    // Entradas: ninguna.
    // Salidas: ninguna (acumula resultados en checks/errors).
    // -------------------------------------------------------------------------
    task automatic run_reset_test;
        begin
            // 1) Sacar el DUT del estado de arranque.
            press_cmd(3, 4);          // entra al timer de 60 s (state = SEC60)
            wait_cycles(40);          // deja avanzar el reloj de pared (clk_s)

            // 2) Confirmar que NO esta en el estado de arranque.
            check(dut.state !== 4'd5,
                  $sformatf("pre-reset: state deberia estar fuera de IDLE, observado=%0d", dut.state));
            check(dut.segundo_out !== 6'd4,
                  "pre-reset: el reloj de pared deberia haber avanzado desde 4");

            // 3) Asertar el reset asincrono.
            rst = 1'b1;
            wait_cycles(3);

            // 4) Todo debe haber vuelto al estado de arranque.
            check(dut.state === 4'd5,            "reset: state -> IDLE (5)");
            check(dut.state_finish === 4'd5,     "reset: state_finish -> IDLE (5)");
            check(dut.segundo_60_out === 11'd60, "reset: segundo_60_out -> 60");
            check(dut.segundo_10_out === 11'd10, "reset: segundo_10_out -> 10");
            check(dut.segundo_1_out  === 11'd1,  "reset: segundo_1_out -> 1");
            check(dut.segundo_descongelar_out === 6'd20, "reset: descongelar -> 20");
            check(dut.segundo_palomitas_out   === 6'd30, "reset: palomitas -> 30");
            check(dut.segundo_mantequilla_out === 6'd5,  "reset: mantequilla -> 5");
            check(dut.segundo_pizza_out       === 6'd15, "reset: pizza -> 15");
            check(dut.segundo_out === 6'd4,  "reset: reloj segundo -> 4");
            check(dut.minuto_out  === 6'd52, "reset: reloj minuto -> 52");
            check(dut.hora_out    === 5'd19, "reset: reloj hora -> 19");
            check(dut.displays === 8'b11111111, "reset: displays deshabilitados");
            check(dut.segments === 7'b1111111,  "reset: segments apagados");

            // 5) Liberar el reset y dejar el panel en reposo.
            rst = 1'b0;
            clear_inputs();
            wait_cycles(4);
            expect_state(ST_IDLE, "post-reset en reposo");
        end
    endtask

    integer i;

    initial begin
        $dumpfile("/tmp/micro_icarus_tb.vcd");
        $dumpvars(0, micro_icarus_tb);

        errors = 0;
        checks = 0;
        finish_seen = 0;
        led_seen = 0;

        for (i = 0; i < 16; i = i + 1) begin
            state_seen[i] = 0;
        end
        for (i = 0; i < 17; i = i + 1) begin
            cmd_seen[i] = 0;
        end
        for (i = 0; i < 8; i = i + 1) begin
            display_seen[i] = 0;
        end

        clear_inputs();
        wait_cycles(10);
        run_directed_regression();
        run_reset_test();
        wait_cycles(100);

        $display("ICARUS_COVERAGE states idle/sec60/sec10/sec1/food/power = %0d %0d %0d %0d / %0d%0d%0d%0d / %0d%0d%0d",
                 state_seen[ST_IDLE], state_seen[ST_SEC60], state_seen[ST_SEC10],
                 state_seen[ST_SEC1], state_seen[ST_DESCONGELAR],
                 state_seen[ST_PALOMITAS], state_seen[ST_MANTEQUILLA],
                 state_seen[ST_PIZZA], state_seen[ST_P100],
                 state_seen[ST_P350], state_seen[ST_P700]);
        $display("ICARUS_COVERAGE finish_seen=%0d led_seen=%0d", finish_seen, led_seen);
        $display("ICARUS_RESULT checks=%0d errors=%0d", checks, errors);

        if (errors == 0) begin
            $display("ICARUS_PASS");
            $finish;
        end else begin
            $display("ICARUS_FAIL");
            $fatal(1);
        end
    end
endmodule
