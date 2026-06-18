`timescale 1ns/1ps

// =============================================================================
// Modulo: tb_vivado
// Descripcion: Banco de pruebas autocontenido para Vivado xsim (sin UVM) del
//   top-level Micro. Integra en un solo modulo:
//     * Generacion de reloj/reset y forzado de los enables internos acelerados
//       (force dut.en_s / dut.en_out) para no esperar los divisores reales.
//     * Un MODELO DE REFERENCIA de la FSM (replica exacta de estado.v) y un
//       SCOREBOARD que lo compara ciclo a ciclo contra dut.state, ademas de
//       chequeos de rangos de timers, one-hot de displays, legalidad de
//       segmentos y habilitacion de audio.
//     * COBERTURA FUNCIONAL (covergroup cg con bins, transiciones y crosses).
//     * ASERCIONES SVA concurrentes de legalidad.
//     * Estimulo dirigido (regresion + drenado de timers + reset asincrono) y
//       una fase ALEATORIA para cerrar cobertura.
//   Al final imprime el desglose de cobertura y TB_VIVADO_PASS / TB_VIVADO_FAIL.
// Entradas: ninguna (top-level de simulacion).
// Salidas: ninguna (reporta por $display; termina con $finish).
//
// Como correr (Vivado 2024, consola "Vivado Tcl Shell"):
//   cd <repo>
//   xvlog -sv -i rtl rtl/Micro.v testbench/tb_vivado.sv
//   xelab -debug typical tb_vivado -s sim_tb_vivado
//   xsim sim_tb_vivado -runall
// =============================================================================
module tb_vivado;

    // ---------------------------------------------------------------------
    // Parametros de configuracion del banco.
    // ---------------------------------------------------------------------
    localparam int CLK_PERIOD = 10;          // 100 MHz
    localparam int WARMUP     = 80;           // ciclos clk antes de chequear/cubrir
    localparam int REC        = 40;           // ventana de recuperacion tras reset
    localparam int HOLD_DIR   = 12;           // hold dirigido (>= 2 periodos de clk_s)
    localparam int N_RANDOM   = 400;          // transacciones aleatorias
    localparam int MAX_PRINT  = 40;           // tope de errores impresos
    localparam int TIMEOUT_NS = 20_000_000;   // watchdog global

    // Codigos de estado de la FSM (ver estado.v / timer.v).
    localparam int ST_SEC60 = 2,  ST_SEC10 = 3,  ST_SEC1  = 4,  ST_IDLE = 5;
    localparam int ST_DESC  = 6,  ST_PALO  = 7,  ST_MANT  = 8,  ST_PIZZA = 9;
    localparam int ST_P100  = 10, ST_P350  = 11, ST_P700  = 12;

    // Codigos de comando del estimulo (0 = reposo).
    localparam int C_IDLE=0,  C_START=1,  C_CANCEL=2, C_S60=3,  C_S10=4,  C_S1=5;
    localparam int C_DESC=6,  C_PALO=7,   C_MANT=8,   C_PIZZA=9;
    localparam int C_P100=10, C_P350=11,  C_P700=12;
    localparam int C_HP=13,   C_HM=14,    C_MP=15,    C_MM=16;

    // ---------------------------------------------------------------------
    // Senales del DUT.
    // ---------------------------------------------------------------------
    reg         clk;
    reg         rst;

    wire [7:0]  displays;
    wire [6:0]  segments;
    wire        aud_sd;
    wire [15:0] leds;
    wire        aux;

    reg up_start, right_60, down_cancel, left_1, center_10;
    reg button_descongelar, button_palomitas, button_mantequilla, button_pizza;
    reg mod_hour, mod_min, plus, minus;
    reg boton_100, boton_350, boton_700;

    // Enables internos acelerados (pulsos) y tonos de audio (forzados sobre dut.*).
    reg     fast_clk_400, fast_clk_1000, fast_clk_10k;   // tonos (datos para audio)
    reg     en_s_fast, en_out_fast;                       // enables acelerados (1 ciclo)
    integer div_s, div_out;

    // ---------------------------------------------------------------------
    // Contadores de verificacion.
    // ---------------------------------------------------------------------
    int   checks, errors, sva_errors, err_prints;
    int   cyc;                       // contador de ciclos de clk
    int   settle = REC;              // >0 durante el reset y su recuperacion
    bit   finish_seen, led_seen, aux_seen;

    // Estado del modelo de referencia de la FSM.
    reg [3:0] model_state;

    // ---------------------------------------------------------------------
    // Instancia del DUT.
    // ---------------------------------------------------------------------
    Micro dut (
        .clk(clk), .rst(rst),
        .displays(displays), .segments(segments),
        .up_start(up_start), .right_60(right_60), .down_cancel(down_cancel),
        .left_1(left_1), .center_10(center_10),
        .button_descongelar(button_descongelar), .button_palomitas(button_palomitas),
        .button_mantequilla(button_mantequilla), .button_pizza(button_pizza),
        .aud_sd(aud_sd), .leds(leds), .aux(aux),
        .mod_hour(mod_hour), .mod_min(mod_min), .plus(plus), .minus(minus),
        .boton_100(boton_100), .boton_350(boton_350), .boton_700(boton_700)
    );

    // ---------------------------------------------------------------------
    // Relojes y reset.
    // ---------------------------------------------------------------------
    initial clk = 1'b0;
    always #(CLK_PERIOD/2) clk = ~clk;

    initial begin
        rst = 1'b1;
        #25;
        rst = 1'b0;
    end

    initial begin
        fast_clk_400 = 0; fast_clk_1000 = 0; fast_clk_10k = 0;
        en_s_fast = 0; en_out_fast = 0; div_s = 0; div_out = 0;
    end
    // Enables acelerados: pulsos de 1 ciclo de clk (en_s cada 5, en_out cada 3)
    // para no esperar los divisores reales (1 Hz / 1 kHz).
    always @(posedge clk) begin
        if (div_s == 4) begin div_s <= 0;         en_s_fast <= 1'b1; end
        else            begin div_s <= div_s + 1; en_s_fast <= 1'b0; end
    end
    always @(posedge clk) begin
        if (div_out == 2) begin div_out <= 0;           en_out_fast <= 1'b1; end
        else              begin div_out <= div_out + 1; en_out_fast <= 1'b0; end
    end
    // Tonos de audio (ondas cuadradas usadas como dato por u_audio).
    always #35 fast_clk_400  = ~fast_clk_400;
    always #15 fast_clk_1000 = ~fast_clk_1000;
    always #8  fast_clk_10k  = ~fast_clk_10k;

    // Ventana de recuperacion: settle>0 mientras hay reset y unos ciclos despues,
    // para no chequear/cubrir displays aun en su valor de arranque (FF).
    always @(posedge clk or posedge rst) begin
        if (rst)              settle <= REC;
        else if (settle > 0)  settle <= settle - 1;
    end

    // Sobrescribe los relojes internos del DUT para acelerar la simulacion.
    initial begin
        #1;
        force dut.en_s     = en_s_fast;
        force dut.en_out   = en_out_fast;
        force dut.clk_400  = fast_clk_400;
        force dut.clk_1000 = fast_clk_1000;
        force dut.clk_10k  = fast_clk_10k;
    end

    // =====================================================================
    // MODELO DE REFERENCIA: replica exacta de la FSM 'estado.v'. Usa
    // dut.state_finish como la realimentacion del timer (misma entrada que ve
    // el DUT), por lo que predice dut.state ciclo a ciclo.
    // =====================================================================
    always @(posedge clk or posedge rst) begin
        if (rst)                         model_state <= 4'd5;
        else if (up_start)               model_state <= dut.state_finish;
        else if (down_cancel)            model_state <= 4'd5;
        else if (right_60)               model_state <= 4'd2;
        else if (center_10)              model_state <= 4'd3;
        else if (left_1)                 model_state <= 4'd4;
        else if (button_descongelar)     model_state <= 4'd6;
        else if (button_palomitas)       model_state <= 4'd7;
        else if (button_mantequilla)     model_state <= 4'd8;
        else if (button_pizza)           model_state <= 4'd9;
        else if (boton_100)              model_state <= 4'd10;
        else if (boton_350)              model_state <= 4'd11;
        else if (boton_700)              model_state <= 4'd12;
        else if (dut.state_finish == 5)  model_state <= 4'd5;
        // resto: conserva el estado
    end

    // ---------------------------------------------------------------------
    // Funcion: observed_cmd
    // Descripcion: Deduce el comando aplicado (0..16) a partir de las entradas,
    //   con la misma prioridad que la FSM. Lo consume la cobertura.
    // Salidas: codigo de comando (valor de retorno).
    // ---------------------------------------------------------------------
    function automatic int observed_cmd();
        if (up_start)                    return C_START;
        if (down_cancel)                 return C_CANCEL;
        if (right_60)                    return C_S60;
        if (center_10)                   return C_S10;
        if (left_1)                      return C_S1;
        if (button_descongelar)          return C_DESC;
        if (button_palomitas)            return C_PALO;
        if (button_mantequilla)          return C_MANT;
        if (button_pizza)                return C_PIZZA;
        if (boton_100)                   return C_P100;
        if (boton_350)                   return C_P350;
        if (boton_700)                   return C_P700;
        if (mod_hour && plus  && !minus) return C_HP;
        if (mod_hour && minus && !plus)  return C_HM;
        if (mod_min  && plus  && !minus) return C_MP;
        if (mod_min  && minus && !plus)  return C_MM;
        return C_IDLE;
    endfunction

    // =====================================================================
    // COBERTURA FUNCIONAL.
    // =====================================================================
    int         cov_cmd;
    logic [3:0] cov_state, cov_state_finish, cov_number;
    logic [7:0] cov_disp;
    logic [6:0] cov_seg;
    bit         cov_aud, cov_aux, cov_finish, cov_leds_nz;
    int         cov_timer60;

    covergroup cg;
        option.per_instance = 1;

        cp_cmd: coverpoint cov_cmd {
            bins idle      = {C_IDLE};
            bins control[] = {C_START, C_CANCEL};
            bins timers[]  = {C_S60, C_S10, C_S1};
            bins food[]    = {C_DESC, C_PALO, C_MANT, C_PIZZA};
            bins power[]   = {C_P100, C_P350, C_P700};
            bins clock_adj[] = {C_HP, C_HM, C_MP, C_MM};
        }

        cp_state: coverpoint cov_state {
            bins timers[] = {ST_SEC60, ST_SEC10, ST_SEC1};
            bins idle     = {ST_IDLE};
            bins food[]   = {ST_DESC, ST_PALO, ST_MANT, ST_PIZZA};
            bins power[]  = {ST_P100, ST_P350, ST_P700};
            illegal_bins ilegal = default;
        }

        // Transiciones clave hacia/desde IDLE.
        cp_trans: coverpoint cov_state {
            bins idle_to_sec60 = (ST_IDLE => ST_SEC60);
            bins idle_to_sec10 = (ST_IDLE => ST_SEC10);
            bins idle_to_sec1  = (ST_IDLE => ST_SEC1);
            bins idle_to_desc  = (ST_IDLE => ST_DESC);
            bins idle_to_palo  = (ST_IDLE => ST_PALO);
            bins idle_to_mant  = (ST_IDLE => ST_MANT);
            bins idle_to_pizza = (ST_IDLE => ST_PIZZA);
            bins idle_to_100   = (ST_IDLE => ST_P100);
            bins idle_to_350   = (ST_IDLE => ST_P350);
            bins idle_to_700   = (ST_IDLE => ST_P700);
            bins sec60_to_idle = (ST_SEC60 => ST_IDLE);
            bins sec10_to_idle = (ST_SEC10 => ST_IDLE);
            bins sec1_to_idle  = (ST_SEC1  => ST_IDLE);
            bins desc_to_idle  = (ST_DESC  => ST_IDLE);
            bins palo_to_idle  = (ST_PALO  => ST_IDLE);
            bins mant_to_idle  = (ST_MANT  => ST_IDLE);
            bins pizza_to_idle = (ST_PIZZA => ST_IDLE);
        }

        cp_state_finish: coverpoint cov_state_finish {
            bins legal[] = {ST_SEC60, ST_SEC10, ST_SEC1, ST_IDLE, ST_DESC,
                            ST_PALO, ST_MANT, ST_PIZZA, ST_P100, ST_P350, ST_P700};
            illegal_bins ilegal = default;
        }

        cp_number: coverpoint cov_number {
            bins digitos[] = {[0:7]};
            illegal_bins ilegal = default;
        }

        cp_displays: coverpoint cov_disp {
            bins d0 = {8'b11111110};
            bins d1 = {8'b11111101};
            bins d2 = {8'b11110111};
            bins d3 = {8'b11101111};
            bins d4 = {8'b10111111};
            bins d5 = {8'b01111111};
            bins d6 = {8'b11011111};
            bins d7 = {8'b11111011};
            illegal_bins ilegal = default;
        }

        cp_segments: coverpoint cov_seg {
            bins g0 = {7'b0000001};  bins g1 = {7'b1001111};
            bins g2 = {7'b0010010};  bins g3 = {7'b0000110};
            bins g4 = {7'b1001100};  bins g5 = {7'b0100100};
            bins g6 = {7'b0100000};  bins g7 = {7'b0001111};
            bins g8 = {7'b0000000};  bins g9 = {7'b0000100};
            bins off     = {7'b1111111};
            bins letra_p = {7'b0011000};
            illegal_bins ilegal = default;
        }

        cp_audio: coverpoint cov_aud {
            bins on = {1'b1};
            ignore_bins amp_off = {1'b0};   // aud_sd siempre habilitado
        }
        cp_aux:    coverpoint cov_aux    { bins low = {0}; bins high = {1}; }
        cp_finish: coverpoint cov_finish { bins inactive = {0}; bins active = {1}; }
        cp_leds:   coverpoint cov_leds_nz{ bins clear = {0}; bins lit = {1}; }

        cp_timer60: coverpoint cov_timer60 {
            bins zero      = {0};
            bins low       = {[1:9]};
            bins tens      = {[10:59]};
            bins minute    = {[60:119]};
            bins multi_min = {[120:720]};
        }

        // Crosses. Solo se cuentan las combinaciones alcanzables: idle/control/
        // ajuste-de-reloj pueden verse en cualquier estado, mientras que timer/
        // comida/potencia solo cruzan con su propio grupo de estados.
        x_cmd_state: cross cp_cmd, cp_state {
            bins idle_cmd     = binsof(cp_cmd.idle);
            bins control_cmd  = binsof(cp_cmd.control);
            bins clockadj_cmd = binsof(cp_cmd.clock_adj);
            bins timer_match  = binsof(cp_cmd.timers) && binsof(cp_state.timers);
            bins food_match   = binsof(cp_cmd.food)   && binsof(cp_state.food);
            bins power_match  = binsof(cp_cmd.power)  && binsof(cp_state.power);
            // Ignora el resto (De Morgan por binsof: negar un grupo parentizado
            // no es portable entre simuladores).
            ignore_bins resto =
                !binsof(cp_cmd.idle) && !binsof(cp_cmd.control) &&
                !binsof(cp_cmd.clock_adj) &&
                (!binsof(cp_cmd.timers) || !binsof(cp_state.timers)) &&
                (!binsof(cp_cmd.food)   || !binsof(cp_state.food))   &&
                (!binsof(cp_cmd.power)  || !binsof(cp_state.power));
        }
        x_state_disp: cross cp_state, cp_displays;
        x_finish_leds: cross cp_finish, cp_leds {
            // Solo reposo (sin alarma, leds off) y alarma (leds on).
            ignore_bins transitorios =
                (binsof(cp_finish.active)   && binsof(cp_leds.clear)) ||
                (binsof(cp_finish.inactive) && binsof(cp_leds.lit));
        }
    endgroup

    cg cov = new();

    // =====================================================================
    // SCOREBOARD: comparacion ciclo a ciclo y chequeos estructurales.
    // =====================================================================
    function automatic bit is_legal_state(logic [3:0] s);
        return (s inside {ST_SEC60, ST_SEC10, ST_SEC1, ST_IDLE, ST_DESC,
                          ST_PALO, ST_MANT, ST_PIZZA, ST_P100, ST_P350, ST_P700});
    endfunction

    function automatic bit is_legal_segment(logic [6:0] s);
        return (s inside {7'b0000001, 7'b1001111, 7'b0010010, 7'b0000110,
                          7'b1001100, 7'b0100100, 7'b0100000, 7'b0001111,
                          7'b0000000, 7'b0000100, 7'b1111111, 7'b0011000});
    endfunction

    task automatic check(input bit cond, input string msg);
        checks++;
        if (!cond) begin
            errors++;
            if (err_prints < MAX_PRINT) begin
                $display("[ERROR] t=%0t cyc=%0d %s", $time, cyc, msg);
                err_prints++;
            end
        end
    endtask

    // Bloque maestro de muestreo: avanza el contador de ciclos, ejecuta el
    // scoreboard y actualiza la cobertura tras un pequeno asentamiento.
    always @(posedge clk) begin
        cyc = cyc + 1;
        #1;

        if (settle == 0 && cyc > WARMUP) begin
            // --- Scoreboard contra el modelo de referencia de la FSM ---
            check(model_state === dut.state,
                  $sformatf("FSM: modelo=%0d dut.state=%0d", model_state, dut.state));

            // --- Chequeos estructurales ---
            check(is_legal_state(dut.state),
                  $sformatf("state ilegal: %0d", dut.state));
            check(is_legal_state(dut.state_finish),
                  $sformatf("state_finish ilegal: %0d", dut.state_finish));
            check(dut.number <= 4'd7,
                  $sformatf("number fuera de rango: %0d", dut.number));
            check($countones(~displays) == 1,
                  $sformatf("displays no es one-hot activo-bajo: %08b", displays));
            check(is_legal_segment(segments),
                  $sformatf("segmentos con patron invalido: %07b", segments));
            check(aud_sd === 1'b1, "aud_sd debe permanecer habilitado");

            // --- Rangos de los timers ---
            check(dut.segundo_descongelar_out <= 6'd20, "descongelar > 20");
            check(dut.segundo_palomitas_out   <= 6'd30, "palomitas > 30");
            check(dut.segundo_mantequilla_out <= 6'd5,  "mantequilla > 5");
            check(dut.segundo_pizza_out       <= 6'd15, "pizza > 15");

            // --- Trazas para el resumen ---
            if (dut.finish_sound === 1'b1)             finish_seen = 1;
            if (leds !== 16'h0000 && !$isunknown(leds)) led_seen   = 1;
            if (aux === 1'b1)                           aux_seen   = 1;

            // --- Muestreo de cobertura ---
            if (!$isunknown({dut.state, dut.state_finish, dut.number,
                             displays, segments, aud_sd, dut.finish_sound})) begin
                cov_cmd          = observed_cmd();
                cov_state        = dut.state;
                cov_state_finish = dut.state_finish;
                cov_number       = dut.number;
                cov_disp         = displays;
                cov_seg          = segments;
                cov_aud          = aud_sd;
                cov_aux          = (aux === 1'b1);
                cov_finish       = dut.finish_sound;
                cov_leds_nz      = (leds != 16'h0000);
                cov_timer60      = dut.segundo_60_out;
                cov.sample();
            end
        end
    end

    // =====================================================================
    // ASERCIONES SVA concurrentes.
    // =====================================================================
    property p_state_legal;
        @(posedge clk) disable iff (settle != 0 || cyc < WARMUP)
            dut.state inside {ST_SEC60, ST_SEC10, ST_SEC1, ST_IDLE, ST_DESC,
                              ST_PALO, ST_MANT, ST_PIZZA, ST_P100, ST_P350, ST_P700};
    endproperty

    property p_display_onehot;
        @(posedge clk) disable iff (settle != 0 || cyc < WARMUP)
            $countones(~displays) == 1;
    endproperty

    property p_outputs_known;
        @(posedge clk) disable iff (settle != 0 || cyc < WARMUP)
            !$isunknown({displays, segments, aud_sd, leds});
    endproperty

    property p_fsm_matches_model;
        @(posedge clk) disable iff (settle != 0 || cyc < WARMUP)
            model_state === dut.state;
    endproperty

    a_state_legal:    assert property (p_state_legal)
        else begin sva_errors++; if (err_prints<MAX_PRINT) begin
            $display("[SVA] t=%0t state ilegal %0d", $time, dut.state); err_prints++; end end
    a_display_onehot: assert property (p_display_onehot)
        else begin sva_errors++; if (err_prints<MAX_PRINT) begin
            $display("[SVA] t=%0t displays no one-hot %08b", $time, displays); err_prints++; end end
    a_outputs_known:  assert property (p_outputs_known)
        else begin sva_errors++; if (err_prints<MAX_PRINT) begin
            $display("[SVA] t=%0t salida con X", $time); err_prints++; end end
    a_fsm_model:      assert property (p_fsm_matches_model)
        else begin sva_errors++; if (err_prints<MAX_PRINT) begin
            $display("[SVA] t=%0t FSM != modelo (%0d/%0d)", $time, dut.state, model_state); err_prints++; end end

    // =====================================================================
    // Tareas de estimulo.
    // =====================================================================
    task automatic clear_inputs();
        up_start=0; right_60=0; down_cancel=0; left_1=0; center_10=0;
        button_descongelar=0; button_palomitas=0; button_mantequilla=0; button_pizza=0;
        mod_hour=0; mod_min=0; plus=0; minus=0;
        boton_100=0; boton_350=0; boton_700=0;
    endtask

    task automatic wait_cycles(input int n);
        for (int i = 0; i < n; i++) begin @(posedge clk); #1; end
    endtask

    // Conduce un comando (sin limpiar al final: lo hace press()).
    task automatic drive_cmd(input int c);
        clear_inputs();
        case (c)
            C_START: up_start=1;            C_CANCEL: down_cancel=1;
            C_S60:   right_60=1;            C_S10:    center_10=1;
            C_S1:    left_1=1;
            C_DESC:  button_descongelar=1;  C_PALO:   button_palomitas=1;
            C_MANT:  button_mantequilla=1;  C_PIZZA:  button_pizza=1;
            C_P100:  boton_100=1;           C_P350:   boton_350=1;  C_P700: boton_700=1;
            C_HP: begin mod_hour=1; plus=1;  end
            C_HM: begin mod_hour=1; minus=1; end
            C_MP: begin mod_min=1;  plus=1;  end
            C_MM: begin mod_min=1;  minus=1; end
            default: ; // C_IDLE: sin entradas
        endcase
    endtask

    // Pulsa un comando durante 'hold' ciclos y libera con un hueco de reposo.
    task automatic press(input int c, input int hold);
        @(posedge clk);
        drive_cmd(c);
        wait_cycles(hold);
        clear_inputs();
        wait_cycles(6);
    endtask

    task automatic expect_state(input int exp, input string label);
        wait_cycles(2);
        check(dut.state === exp[3:0],
              $sformatf("%s: esperado=%0d observado=%0d", label, exp, dut.state));
    endtask

    // ---------------------------------------------------------------------
    // Regresion dirigida: recorre cancel, potencias, timers, comidas y ajuste
    // de reloj verificando el estado resultante.
    // ---------------------------------------------------------------------
    task automatic run_directed_regression();
        press(C_CANCEL, HOLD_DIR); expect_state(ST_IDLE,  "cancel inicial");
        // Cada potencia se entra desde IDLE (cancel intermedio) para cubrir las
        // transiciones idle->100/350/700 de forma determinista.
        press(C_P100, HOLD_DIR);   expect_state(ST_P100,  "100W");
        press(C_CANCEL, HOLD_DIR); expect_state(ST_IDLE,  "cancel tras 100W");
        press(C_P350, HOLD_DIR);   expect_state(ST_P350,  "350W");
        press(C_CANCEL, HOLD_DIR); expect_state(ST_IDLE,  "cancel tras 350W");
        press(C_P700, HOLD_DIR);   expect_state(ST_P700,  "700W");
        press(C_CANCEL, HOLD_DIR); expect_state(ST_IDLE,  "cancel tras 700W");
        press(C_S60, HOLD_DIR);    expect_state(ST_SEC60, "60s");
        press(C_CANCEL, HOLD_DIR); expect_state(ST_IDLE,  "cancel tras 60s");
        press(C_S10, HOLD_DIR);    expect_state(ST_SEC10, "10s");
        press(C_CANCEL, HOLD_DIR); expect_state(ST_IDLE,  "cancel tras 10s");
        press(C_S1, HOLD_DIR);     expect_state(ST_SEC1,  "1s");
        press(C_CANCEL, HOLD_DIR); expect_state(ST_IDLE,  "cancel tras 1s");
        press(C_DESC, HOLD_DIR);   expect_state(ST_DESC,  "descongelar");
        press(C_CANCEL, HOLD_DIR);
        press(C_PALO, HOLD_DIR);   expect_state(ST_PALO,  "palomitas");
        press(C_CANCEL, HOLD_DIR);
        press(C_MANT, HOLD_DIR);   expect_state(ST_MANT,  "mantequilla");
        press(C_CANCEL, HOLD_DIR);
        press(C_PIZZA, HOLD_DIR);  expect_state(ST_PIZZA, "pizza");
        press(C_CANCEL, HOLD_DIR);
        // Ajustes del reloj de pared.
        press(C_HP, HOLD_DIR); press(C_HM, HOLD_DIR);
        press(C_MP, HOLD_DIR); press(C_MM, HOLD_DIR);
        expect_state(ST_IDLE, "reposo tras ajuste reloj");
    endtask

    // ---------------------------------------------------------------------
    // Drenado de timers: lleva cuentas a 0 para cubrir el fin de ciclo
    // (finish_sound, leds, transicion X->IDLE) y los rangos de cp_timer60.
    // ---------------------------------------------------------------------
    task automatic run_timer_drain();
        // Descongelar cuenta sola (20 -> 0) al entrar en su estado.
        press(C_CANCEL, HOLD_DIR);
        press(C_DESC, HOLD_DIR);
        repeat (400) begin @(posedge clk); #1; if (dut.state == ST_IDLE) break; end
        wait_cycles(40);

        // Timer de 60s: acumula a 120 (bin multi_min) y drena con start.
        press(C_CANCEL, HOLD_DIR);
        press(C_S60, HOLD_DIR);          // entra a sec_60 (60)
        press(C_S60, HOLD_DIR);          // repite: acumula a 120
        @(posedge clk); drive_cmd(C_START);   // arranca la cuenta regresiva
        repeat (1500) begin @(posedge clk); #1; if (dut.state == ST_IDLE) break; end
        clear_inputs();
        wait_cycles(40);

        // Timer de 1s: entra y arranca; finaliza casi de inmediato.
        press(C_CANCEL, HOLD_DIR);
        press(C_S1, HOLD_DIR);
        @(posedge clk); drive_cmd(C_START);
        repeat (60) begin @(posedge clk); #1; if (dut.state == ST_IDLE) break; end
        clear_inputs();
        wait_cycles(20);
    endtask

    // ---------------------------------------------------------------------
    // Fase aleatoria: corriente de comandos con hold variable para cerrar la
    // cobertura de comandos/estados/transiciones. El modelo valida cada ciclo.
    // ---------------------------------------------------------------------
    task automatic run_random(input int n);
        int c, hold;
        for (int i = 0; i < n; i++) begin
            c    = $urandom_range(0, 16);
            hold = $urandom_range(2, 8);
            press(c, hold);
            // De vez en cuando un start para que progresen los timers activos.
            if (($urandom_range(0, 3)) == 0) press(C_START, 3);
        end
    endtask

    // ---------------------------------------------------------------------
    // Reset asincrono: lleva el DUT fuera de reposo, asierta rst y comprueba
    // que TODOS los registros visibles vuelven a su valor de arranque.
    // ---------------------------------------------------------------------
    task automatic run_reset_test();
        press(C_S60, HOLD_DIR);
        wait_cycles(40);
        check(dut.state !== ST_IDLE[3:0], "pre-reset: deberia estar fuera de IDLE");

        rst = 1'b1;
        wait_cycles(3);
        check(dut.state === ST_IDLE[3:0],   "reset: state -> IDLE");
        check(dut.state_finish === ST_IDLE[3:0], "reset: state_finish -> IDLE");
        check(dut.segundo_60_out === 11'd60, "reset: segundo_60 -> 60");
        check(dut.segundo_10_out === 11'd10, "reset: segundo_10 -> 10");
        check(dut.segundo_1_out  === 11'd1,  "reset: segundo_1 -> 1");
        check(dut.segundo_descongelar_out === 6'd20, "reset: descongelar -> 20");
        check(dut.segundo_palomitas_out   === 6'd30, "reset: palomitas -> 30");
        check(dut.segundo_mantequilla_out === 6'd5,  "reset: mantequilla -> 5");
        check(dut.segundo_pizza_out       === 6'd15, "reset: pizza -> 15");
        check(dut.segundo_out === 6'd4,  "reset: reloj segundo -> 4");
        check(dut.minuto_out  === 6'd52, "reset: reloj minuto -> 52");
        check(dut.hora_out    === 5'd19, "reset: reloj hora -> 19");
        check(displays === 8'b11111111, "reset: displays deshabilitados");
        check(segments === 7'b1111111,  "reset: segments apagados");

        rst = 1'b0;
        clear_inputs();
        wait_cycles(6);
        expect_state(ST_IDLE, "post-reset en reposo");
    endtask

    // ---------------------------------------------------------------------
    // Reporte final de cobertura y veredicto.
    // ---------------------------------------------------------------------
    task automatic report_and_finish();
        int total_errors;
        total_errors = errors + sva_errors;

        $display("====================================================");
        $display("  COBERTURA FUNCIONAL (por instancia)");
        $display("----------------------------------------------------");
        $display("  TOTAL           : %6.2f %%", cov.get_inst_coverage());
        $display("  cp_cmd          : %6.2f %%", cov.cp_cmd.get_inst_coverage());
        $display("  cp_state        : %6.2f %%", cov.cp_state.get_inst_coverage());
        $display("  cp_trans        : %6.2f %%", cov.cp_trans.get_inst_coverage());
        $display("  cp_state_finish : %6.2f %%", cov.cp_state_finish.get_inst_coverage());
        $display("  cp_number       : %6.2f %%", cov.cp_number.get_inst_coverage());
        $display("  cp_displays     : %6.2f %%", cov.cp_displays.get_inst_coverage());
        $display("  cp_segments     : %6.2f %%", cov.cp_segments.get_inst_coverage());
        $display("  cp_aux          : %6.2f %%", cov.cp_aux.get_inst_coverage());
        $display("  cp_finish       : %6.2f %%", cov.cp_finish.get_inst_coverage());
        $display("  cp_leds         : %6.2f %%", cov.cp_leds.get_inst_coverage());
        $display("  cp_timer60      : %6.2f %%", cov.cp_timer60.get_inst_coverage());
        $display("  x_cmd_state     : %6.2f %%", cov.x_cmd_state.get_inst_coverage());
        $display("  x_state_disp    : %6.2f %%", cov.x_state_disp.get_inst_coverage());
        $display("  x_finish_leds   : %6.2f %%", cov.x_finish_leds.get_inst_coverage());
        $display("----------------------------------------------------");
        $display("  TRAZAS: finish_seen=%0d led_seen=%0d aux_seen=%0d",
                 finish_seen, led_seen, aux_seen);
        $display("  RESULTADO: checks=%0d  errors(scoreboard)=%0d  errors(SVA)=%0d",
                 checks, errors, sva_errors);
        $display("====================================================");

        if (total_errors == 0) $display("TB_VIVADO_PASS");
        else                   $display("TB_VIVADO_FAIL (%0d errores)", total_errors);
        $finish;
    endtask

    // ---------------------------------------------------------------------
    // Secuencia principal.
    // ---------------------------------------------------------------------
    initial begin
        checks=0; errors=0; sva_errors=0; err_prints=0; cyc=0;
        finish_seen=0; led_seen=0; aux_seen=0;
        clear_inputs();

        @(negedge rst);          // espera fin del reset inicial
        wait_cycles(WARMUP + 10);

        run_directed_regression();
        run_timer_drain();
        run_random(N_RANDOM);
        run_reset_test();
        wait_cycles(50);

        report_and_finish();
    end

    // Watchdog: corta y reporta si la simulacion se cuelga.
    initial begin
        #(TIMEOUT_NS);
        $display("[TIMEOUT] t=%0t la simulacion excedio %0d ns", $time, TIMEOUT_NS);
        report_and_finish();
    end

endmodule
