// ARTEFACTO GENERADO por generate.sh a partir de testbench/micro_uvm_tb.sv.
// No editar a mano; edita la fuente y regenera.
`timescale 1ns/1ps

// UVM testbench para el top Micro. Fuerza los relojes internos del DUT (no
// inicializados por el RTL) para que la simulacion avance; desactivar con
// +define+MICRO_NO_FORCE_CLOCKS.

// =============================================================================
// Interface: micro_if
// Descripcion: Interfaz de verificacion que agrupa las senales del DUT Micro y
//   los probes jerarquicos (dut_*) muestreados desde tb_top. Define los clocking
//   blocks drv_cb (estimulo) y mon_cb (muestreo) y las aserciones de legalidad.
// Entradas:
//   clk - reloj del testbench (100 MHz nominal).
// Salidas: ninguna como puerto; expone las senales del DUT, los clocking blocks
//   drv_cb/mon_cb y las tasks clear_inputs_* para el driver.
// =============================================================================
interface micro_if(input logic clk);
    logic [7:0]  displays;
    logic [6:0]  segments;

    logic        up_start;
    logic        right_60;
    logic        down_cancel;
    logic        left_1;
    logic        center_10;

    logic        button_descongelar;
    logic        button_palomitas;
    logic        button_mantequilla;
    logic        button_pizza;

    logic        aud_sd;
    logic [15:0] leds;
    logic        aux;

    logic        mod_hour;
    logic        mod_min;
    logic        plus;
    logic        minus;

    logic        boton_100;
    logic        boton_350;
    logic        boton_700;

    // Probes jerarquicos asignados desde tb_top.
    logic        dut_clk_s;
    logic        dut_clk_out;
    logic        dut_finish_sound;
    logic        dut_activacion_out;
    logic [3:0]  dut_state;
    logic [3:0]  dut_state_finish;
    logic [3:0]  dut_number;
    logic [10:0] dut_segundo_60_out;
    logic [10:0] dut_segundo_10_out;
    logic [10:0] dut_segundo_1_out;
    logic [5:0]  dut_segundo_descongelar_out;
    logic [5:0]  dut_segundo_palomitas_out;
    logic [5:0]  dut_segundo_mantequilla_out;
    logic [5:0]  dut_segundo_pizza_out;

    int unsigned clk_cycles;

    clocking drv_cb @(posedge clk);
        default input #1step output #1ns;
        output up_start;
        output right_60;
        output down_cancel;
        output left_1;
        output center_10;
        output button_descongelar;
        output button_palomitas;
        output button_mantequilla;
        output button_pizza;
        output mod_hour;
        output mod_min;
        output plus;
        output minus;
        output boton_100;
        output boton_350;
        output boton_700;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input displays;
        input segments;
        input up_start;
        input right_60;
        input down_cancel;
        input left_1;
        input center_10;
        input button_descongelar;
        input button_palomitas;
        input button_mantequilla;
        input button_pizza;
        input aud_sd;
        input leds;
        input aux;
        input mod_hour;
        input mod_min;
        input plus;
        input minus;
        input boton_100;
        input boton_350;
        input boton_700;
        input dut_clk_s;
        input dut_clk_out;
        input dut_finish_sound;
        input dut_activacion_out;
        input dut_state;
        input dut_state_finish;
        input dut_number;
        input dut_segundo_60_out;
        input dut_segundo_10_out;
        input dut_segundo_1_out;
        input dut_segundo_descongelar_out;
        input dut_segundo_palomitas_out;
        input dut_segundo_mantequilla_out;
        input dut_segundo_pizza_out;
    endclocking

    // -------------------------------------------------------------------------
    // Task: clear_inputs_direct
    // Descripcion: Pone a 0 todas las senales de estimulo del DUT por asignacion
    //   directa (bloqueante), sin pasar por el clocking block.
    // Entradas: ninguna.
    // Salidas: ninguna (escribe las senales de la interfaz).
    // -------------------------------------------------------------------------
    task automatic clear_inputs_direct();
        up_start             = 1'b0;
        right_60             = 1'b0;
        down_cancel          = 1'b0;
        left_1               = 1'b0;
        center_10            = 1'b0;
        button_descongelar   = 1'b0;
        button_palomitas     = 1'b0;
        button_mantequilla   = 1'b0;
        button_pizza         = 1'b0;
        mod_hour             = 1'b0;
        mod_min              = 1'b0;
        plus                 = 1'b0;
        minus                = 1'b0;
        boton_100            = 1'b0;
        boton_350            = 1'b0;
        boton_700            = 1'b0;
    endtask

    // -------------------------------------------------------------------------
    // Task: clear_inputs_cb
    // Descripcion: Pone a 0 todas las senales de estimulo a traves del clocking
    //   block drv_cb (no bloqueante, sincronizado al reloj).
    // Entradas: ninguna.
    // Salidas: ninguna (escribe via drv_cb).
    // -------------------------------------------------------------------------
    task automatic clear_inputs_cb();
        drv_cb.up_start           <= 1'b0;
        drv_cb.right_60           <= 1'b0;
        drv_cb.down_cancel        <= 1'b0;
        drv_cb.left_1             <= 1'b0;
        drv_cb.center_10          <= 1'b0;
        drv_cb.button_descongelar <= 1'b0;
        drv_cb.button_palomitas   <= 1'b0;
        drv_cb.button_mantequilla <= 1'b0;
        drv_cb.button_pizza       <= 1'b0;
        drv_cb.mod_hour           <= 1'b0;
        drv_cb.mod_min            <= 1'b0;
        drv_cb.plus               <= 1'b0;
        drv_cb.minus              <= 1'b0;
        drv_cb.boton_100          <= 1'b0;
        drv_cb.boton_350          <= 1'b0;
        drv_cb.boton_700          <= 1'b0;
    endtask

    always @(posedge clk) begin
        clk_cycles <= clk_cycles + 1;
    end

    property p_state_legal;
        @(posedge clk) disable iff (clk_cycles < 10 || $isunknown(dut_state))
            dut_state inside {4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7,
                              4'd8, 4'd9, 4'd10, 4'd11, 4'd12};
    endproperty

    property p_display_onehot_low;
        @(posedge clk) disable iff (clk_cycles < 10 || $isunknown(displays))
            $countones(~displays) == 1;
    endproperty

    property p_outputs_known;
        @(posedge clk) disable iff (clk_cycles < 20 || $isunknown(dut_state_finish))
            !$isunknown({displays, segments, aud_sd, leds});
    endproperty

    a_state_legal:       assert property (p_state_legal);
    a_display_onehot_low: assert property (p_display_onehot_low);
    a_outputs_known:     assert property (p_outputs_known);
endinterface

`include "uvm_macros.svh"

// =============================================================================
// Paquete: micro_uvm_pkg
// Descripcion: Empaqueta el entorno UVM del microondas: el enum de comandos
//   micro_cmd_e, el item de secuencia, el sample y los componentes (sequencer,
//   driver, monitor, coverage, scoreboard, agent, env), las secuencias y el test.
// Entradas: ninguna (contenedor de tipos y clases).
// Salidas: ninguna.
// =============================================================================
package micro_uvm_pkg;
    import uvm_pkg::*;

    typedef enum int {
        CMD_IDLE,
        CMD_START,
        CMD_CANCEL,
        CMD_SEC_60,
        CMD_SEC_10,
        CMD_SEC_1,
        CMD_DESCONGELAR,
        CMD_PALOMITAS,
        CMD_MANTEQUILLA,
        CMD_PIZZA,
        CMD_P100,
        CMD_P350,
        CMD_P700,
        CMD_MOD_HOUR_PLUS,
        CMD_MOD_HOUR_MINUS,
        CMD_MOD_MIN_PLUS,
        CMD_MOD_MIN_MINUS
    } micro_cmd_e;

    // =========================================================================
    // Clase: micro_seq_item
    // Descripcion: Item de secuencia con el comando a aplicar y los tiempos de
    //   mantener (hold_cycles) y de reposo previo (idle_cycles), con constraints
    //   de rango y distribucion de comandos.
    // Entradas (campos rand): cmd, hold_cycles, idle_cycles.
    // Salidas: ninguna (objeto de datos; lo consume el driver).
    // =========================================================================
    class micro_seq_item extends uvm_sequence_item;
        rand micro_cmd_e  cmd;
        rand int unsigned hold_cycles;
        rand int unsigned idle_cycles;

        constraint c_hold_cycles {
            hold_cycles inside {[2:80]};
        }

        constraint c_idle_cycles {
            idle_cycles inside {[2:80]};
        }

        constraint c_command_dist {
            cmd dist {
                CMD_IDLE           := 8,
                CMD_START          := 8,
                CMD_CANCEL         := 8,
                CMD_SEC_60         := 8,
                CMD_SEC_10         := 8,
                CMD_SEC_1          := 8,
                CMD_DESCONGELAR    := 8,
                CMD_PALOMITAS      := 8,
                CMD_MANTEQUILLA    := 8,
                CMD_PIZZA          := 8,
                CMD_P100           := 5,
                CMD_P350           := 5,
                CMD_P700           := 5,
                CMD_MOD_HOUR_PLUS  := 3,
                CMD_MOD_HOUR_MINUS := 3,
                CMD_MOD_MIN_PLUS   := 3,
                CMD_MOD_MIN_MINUS  := 3
            };
        }

        `uvm_object_utils_begin(micro_seq_item)
            `uvm_field_enum(micro_cmd_e, cmd, UVM_ALL_ON)
            `uvm_field_int(hold_cycles, UVM_ALL_ON | UVM_DEC)
            `uvm_field_int(idle_cycles, UVM_ALL_ON | UVM_DEC)
        `uvm_object_utils_end

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del item; delega en uvm_sequence_item.
        // Entradas:
        //   name - nombre de instancia UVM.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name = "micro_seq_item");
            super.new(name);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: convert2string
        // Descripcion: Representacion legible del item (cmd, hold, idle) para los
        //   mensajes de log.
        // Entradas: ninguna.
        // Salidas:
        //   string - texto con los campos del item (valor de retorno).
        // ---------------------------------------------------------------------
        function string convert2string();
            return $sformatf("cmd=%s hold=%0d idle=%0d",
                             cmd.name(), hold_cycles, idle_cycles);
        endfunction
    endclass

    // =========================================================================
    // Clase: micro_sample
    // Descripcion: Instantanea de un ciclo: estimulo aplicado, salidas del DUT y
    //   probes internos (dut_*) capturados por el monitor. La consumen coverage
    //   y scoreboard.
    // Entradas: ninguna (la rellena el monitor).
    // Salidas: ninguna (objeto de datos).
    // =========================================================================
    class micro_sample extends uvm_sequence_item;
        time         sample_time;
        int unsigned cycle;

        bit up_start;
        bit right_60;
        bit down_cancel;
        bit left_1;
        bit center_10;
        bit button_descongelar;
        bit button_palomitas;
        bit button_mantequilla;
        bit button_pizza;
        bit mod_hour;
        bit mod_min;
        bit plus;
        bit minus;
        bit boton_100;
        bit boton_350;
        bit boton_700;

        logic [7:0]  displays;
        logic [6:0]  segments;
        logic        aud_sd;
        logic        aux;
        logic [15:0] leds;

        logic        dut_clk_s;
        logic        dut_clk_out;
        logic        dut_finish_sound;
        logic        dut_activacion_out;
        logic [3:0]  dut_state;
        logic [3:0]  dut_state_finish;
        logic [3:0]  dut_number;
        logic [10:0] dut_segundo_60_out;
        logic [10:0] dut_segundo_10_out;
        logic [10:0] dut_segundo_1_out;
        logic [5:0]  dut_segundo_descongelar_out;
        logic [5:0]  dut_segundo_palomitas_out;
        logic [5:0]  dut_segundo_mantequilla_out;
        logic [5:0]  dut_segundo_pizza_out;

        `uvm_object_utils_begin(micro_sample)
            `uvm_field_int(sample_time, UVM_ALL_ON | UVM_TIME)
            `uvm_field_int(cycle, UVM_ALL_ON | UVM_DEC)
            `uvm_field_int(up_start, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(right_60, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(down_cancel, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(left_1, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(center_10, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(button_descongelar, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(button_palomitas, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(button_mantequilla, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(button_pizza, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(mod_hour, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(mod_min, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(plus, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(minus, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(boton_100, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(boton_350, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(boton_700, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(displays, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(segments, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(aud_sd, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(aux, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(leds, UVM_ALL_ON | UVM_HEX)
            `uvm_field_int(dut_state, UVM_ALL_ON | UVM_DEC)
            `uvm_field_int(dut_state_finish, UVM_ALL_ON | UVM_DEC)
            `uvm_field_int(dut_number, UVM_ALL_ON | UVM_DEC)
            `uvm_field_int(dut_finish_sound, UVM_ALL_ON | UVM_BIN)
            `uvm_field_int(dut_activacion_out, UVM_ALL_ON | UVM_BIN)
        `uvm_object_utils_end

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del sample; delega en uvm_sequence_item.
        // Entradas:
        //   name - nombre de instancia UVM.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name = "micro_sample");
            super.new(name);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: any_button
        // Descripcion: Indica si en este sample hay algun boton o ajuste activo.
        // Entradas: ninguna (lee los campos del sample).
        // Salidas:
        //   bit - 1 si hay alguna entrada activa, 0 si no (valor de retorno).
        // ---------------------------------------------------------------------
        function bit any_button();
            return up_start || right_60 || down_cancel || left_1 || center_10 ||
                   button_descongelar || button_palomitas || button_mantequilla ||
                   button_pizza || boton_100 || boton_350 || boton_700 ||
                   (mod_hour && (plus || minus)) || (mod_min && (plus || minus));
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: observed_cmd
        // Descripcion: Deduce el comando (micro_cmd_e) a partir del estimulo
        //   observado, con la misma prioridad que la FSM. CMD_IDLE si no hay nada.
        // Entradas: ninguna (lee los campos del sample).
        // Salidas:
        //   micro_cmd_e - comando observado (valor de retorno).
        // ---------------------------------------------------------------------
        function micro_cmd_e observed_cmd();
            if (up_start) return CMD_START;
            if (down_cancel) return CMD_CANCEL;
            if (right_60) return CMD_SEC_60;
            if (center_10) return CMD_SEC_10;
            if (left_1) return CMD_SEC_1;
            if (button_descongelar) return CMD_DESCONGELAR;
            if (button_palomitas) return CMD_PALOMITAS;
            if (button_mantequilla) return CMD_MANTEQUILLA;
            if (button_pizza) return CMD_PIZZA;
            if (boton_100) return CMD_P100;
            if (boton_350) return CMD_P350;
            if (boton_700) return CMD_P700;
            if (mod_hour && plus && !minus) return CMD_MOD_HOUR_PLUS;
            if (mod_hour && minus && !plus) return CMD_MOD_HOUR_MINUS;
            if (mod_min && plus && !minus) return CMD_MOD_MIN_PLUS;
            if (mod_min && minus && !plus) return CMD_MOD_MIN_MINUS;
            return CMD_IDLE;
        endfunction
    endclass

    // =========================================================================
    // Clase: micro_sequencer
    // Descripcion: Sequencer estandar UVM para micro_seq_item; arbitra los items
    //   entre las secuencias y el driver.
    // Entradas: items de secuencia (via seq_item_export).
    // Salidas: items hacia el driver.
    // =========================================================================
    class micro_sequencer extends uvm_sequencer #(micro_seq_item);
        `uvm_component_utils(micro_sequencer)

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del sequencer; delega en uvm_sequencer.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction
    endclass

    // =========================================================================
    // Clase: micro_driver
    // Descripcion: Driver UVM: toma items del sequencer y los aplica al DUT a
    //   traves de la interfaz virtual (clocking block drv_cb), respetando los
    //   tiempos de reposo (idle) y mantenimiento (hold) de cada comando.
    // Entradas: items de secuencia (seq_item_port); virtual micro_if (config_db).
    // Salidas: estimulo hacia el DUT via drv_cb.
    // =========================================================================
    class micro_driver extends uvm_driver #(micro_seq_item);
        `uvm_component_utils(micro_driver)

        virtual micro_if vif;

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del driver; delega en uvm_driver.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: build_phase
        // Descripcion: Obtiene la interfaz virtual micro_if del config_db
        //   (uvm_fatal si no esta configurada).
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (inicializa vif).
        // ---------------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual micro_if)::get(this, "", "vif", vif)) begin
                `uvm_fatal("NOVIF", "No se encontro virtual interface micro_if")
            end
        endfunction

        // ---------------------------------------------------------------------
        // Task: run_phase
        // Descripcion: Bucle principal del driver: limpia entradas, espera unos
        //   ciclos y luego, indefinidamente, toma cada item y lo conduce al DUT.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (acciona el DUT via vif).
        // ---------------------------------------------------------------------
        task run_phase(uvm_phase phase);
            micro_seq_item tr;

            vif.clear_inputs_direct();
            repeat (5) @(vif.drv_cb);

            forever begin
                seq_item_port.get_next_item(tr);
                drive_item(tr);
                seq_item_port.item_done();
            end
        endtask

        // ---------------------------------------------------------------------
        // Task: drive_item
        // Descripcion: Aplica un item: idle_cycles de reposo, luego el comando
        //   durante hold_cycles, y finalmente libera las entradas.
        // Entradas:
        //   tr - item de secuencia a conducir.
        // Salidas: ninguna (acciona el DUT via drv_cb).
        // ---------------------------------------------------------------------
        task automatic drive_item(micro_seq_item tr);
            `uvm_info("DRV", {"Driving ", tr.convert2string()}, UVM_MEDIUM)

            repeat (tr.idle_cycles) begin
                @(vif.drv_cb);
                vif.clear_inputs_cb();
            end

            @(vif.drv_cb);
            drive_cmd(tr.cmd);

            repeat (tr.hold_cycles) begin
                @(vif.drv_cb);
            end

            vif.clear_inputs_cb();
        endtask

        // ---------------------------------------------------------------------
        // Task: drive_cmd
        // Descripcion: Activa las senales de drv_cb correspondientes al comando
        //   dado (uvm_error si el comando no esta soportado).
        // Entradas:
        //   cmd - comando a aplicar (micro_cmd_e).
        // Salidas: ninguna (acciona el DUT via drv_cb).
        // ---------------------------------------------------------------------
        task automatic drive_cmd(micro_cmd_e cmd);
            vif.clear_inputs_cb();
            case (cmd)
                CMD_IDLE: begin
                end
                CMD_START: begin
                    vif.drv_cb.up_start <= 1'b1;
                end
                CMD_CANCEL: begin
                    vif.drv_cb.down_cancel <= 1'b1;
                end
                CMD_SEC_60: begin
                    vif.drv_cb.right_60 <= 1'b1;
                end
                CMD_SEC_10: begin
                    vif.drv_cb.center_10 <= 1'b1;
                end
                CMD_SEC_1: begin
                    vif.drv_cb.left_1 <= 1'b1;
                end
                CMD_DESCONGELAR: begin
                    vif.drv_cb.button_descongelar <= 1'b1;
                end
                CMD_PALOMITAS: begin
                    vif.drv_cb.button_palomitas <= 1'b1;
                end
                CMD_MANTEQUILLA: begin
                    vif.drv_cb.button_mantequilla <= 1'b1;
                end
                CMD_PIZZA: begin
                    vif.drv_cb.button_pizza <= 1'b1;
                end
                CMD_P100: begin
                    vif.drv_cb.boton_100 <= 1'b1;
                end
                CMD_P350: begin
                    vif.drv_cb.boton_350 <= 1'b1;
                end
                CMD_P700: begin
                    vif.drv_cb.boton_700 <= 1'b1;
                end
                CMD_MOD_HOUR_PLUS: begin
                    vif.drv_cb.mod_hour <= 1'b1;
                    vif.drv_cb.plus     <= 1'b1;
                end
                CMD_MOD_HOUR_MINUS: begin
                    vif.drv_cb.mod_hour <= 1'b1;
                    vif.drv_cb.minus    <= 1'b1;
                end
                CMD_MOD_MIN_PLUS: begin
                    vif.drv_cb.mod_min <= 1'b1;
                    vif.drv_cb.plus    <= 1'b1;
                end
                CMD_MOD_MIN_MINUS: begin
                    vif.drv_cb.mod_min <= 1'b1;
                    vif.drv_cb.minus   <= 1'b1;
                end
                default: begin
                    `uvm_error("DRV", $sformatf("Comando no soportado: %0d", cmd))
                end
            endcase
        endtask
    endclass

    // =========================================================================
    // Clase: micro_monitor
    // Descripcion: Monitor UVM: cada ciclo muestrea el estimulo, las salidas y los
    //   probes internos del DUT en un micro_sample y lo publica por su analysis
    //   port hacia coverage y scoreboard.
    // Entradas: senales del DUT via virtual micro_if (config_db).
    // Salidas: micro_sample por el analysis port 'ap'.
    // =========================================================================
    class micro_monitor extends uvm_component;
        `uvm_component_utils(micro_monitor)

        virtual micro_if vif;
        uvm_analysis_port #(micro_sample) ap;
        int unsigned cycles;

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del monitor; crea el analysis port 'ap'.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
            ap = new("ap", this);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: build_phase
        // Descripcion: Obtiene la interfaz virtual micro_if del config_db
        //   (uvm_fatal si no esta configurada).
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (inicializa vif).
        // ---------------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual micro_if)::get(this, "", "vif", vif)) begin
                `uvm_fatal("NOVIF", "No se encontro virtual interface micro_if")
            end
        endfunction

        // ---------------------------------------------------------------------
        // Task: run_phase
        // Descripcion: Cada flanco de clk crea un micro_sample con el estimulo,
        //   las salidas y los probes internos del DUT, y lo publica por 'ap'.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: micro_sample por el analysis port.
        // ---------------------------------------------------------------------
        task run_phase(uvm_phase phase);
            micro_sample s;

            forever begin
                @(posedge vif.clk);
                #1ps;
                cycles++;

                s = micro_sample::type_id::create("s", this);
                s.sample_time = $time;
                s.cycle = cycles;

                s.up_start           = vif.up_start;
                s.right_60           = vif.right_60;
                s.down_cancel        = vif.down_cancel;
                s.left_1             = vif.left_1;
                s.center_10          = vif.center_10;
                s.button_descongelar = vif.button_descongelar;
                s.button_palomitas   = vif.button_palomitas;
                s.button_mantequilla = vif.button_mantequilla;
                s.button_pizza       = vif.button_pizza;
                s.mod_hour           = vif.mod_hour;
                s.mod_min            = vif.mod_min;
                s.plus               = vif.plus;
                s.minus              = vif.minus;
                s.boton_100          = vif.boton_100;
                s.boton_350          = vif.boton_350;
                s.boton_700          = vif.boton_700;

                s.displays = vif.displays;
                s.segments = vif.segments;
                s.aud_sd   = vif.aud_sd;
                s.aux      = vif.aux;
                s.leds     = vif.leds;

                s.dut_clk_s                    = vif.dut_clk_s;
                s.dut_clk_out                  = vif.dut_clk_out;
                s.dut_finish_sound             = vif.dut_finish_sound;
                s.dut_activacion_out           = vif.dut_activacion_out;
                s.dut_state                    = vif.dut_state;
                s.dut_state_finish             = vif.dut_state_finish;
                s.dut_number                   = vif.dut_number;
                s.dut_segundo_60_out           = vif.dut_segundo_60_out;
                s.dut_segundo_10_out           = vif.dut_segundo_10_out;
                s.dut_segundo_1_out            = vif.dut_segundo_1_out;
                s.dut_segundo_descongelar_out  = vif.dut_segundo_descongelar_out;
                s.dut_segundo_palomitas_out    = vif.dut_segundo_palomitas_out;
                s.dut_segundo_mantequilla_out  = vif.dut_segundo_mantequilla_out;
                s.dut_segundo_pizza_out        = vif.dut_segundo_pizza_out;

                ap.write(s);
            end
        endtask
    endclass

    // =========================================================================
    // Clase: micro_coverage
    // Descripcion: Subscriber de cobertura funcional: por cada micro_sample
    //   actualiza el covergroup cg_micro (comandos, estados, transiciones,
    //   displays, segmentos, audio, timers y crosses) y reporta el desglose.
    // Entradas: micro_sample (via analysis_export / write()).
    // Salidas: cobertura funcional (covergroup cg_micro) y reporte por log.
    // =========================================================================
    class micro_coverage extends uvm_subscriber #(micro_sample);
        `uvm_component_utils(micro_coverage)

        micro_cmd_e cmd_cp;
        logic [3:0] state_cp;
        logic [3:0] state_finish_cp;
        logic [3:0] number_cp;
        logic [7:0] displays_cp;
        logic [6:0] segments_cp;
        bit         aud_sd_cp;
        bit         aux_cp;
        bit         finish_cp;
        bit         leds_nonzero_cp;
        int unsigned timer_value_cp;

        covergroup cg_micro;
            option.per_instance = 1;

            cp_cmd: coverpoint cmd_cp {
                bins idle       = {CMD_IDLE};
                bins control[]  = {CMD_START, CMD_CANCEL};
                bins timers[]   = {CMD_SEC_60, CMD_SEC_10, CMD_SEC_1};
                bins food[]     = {CMD_DESCONGELAR, CMD_PALOMITAS,
                                   CMD_MANTEQUILLA, CMD_PIZZA};
                bins power[]    = {CMD_P100, CMD_P350, CMD_P700};
                bins clock_adj[] = {CMD_MOD_HOUR_PLUS, CMD_MOD_HOUR_MINUS,
                                    CMD_MOD_MIN_PLUS, CMD_MOD_MIN_MINUS};
            }

            cp_state: coverpoint state_cp {
                bins timers[] = {4'd2, 4'd3, 4'd4};
                bins idle     = {4'd5};
                bins food[]   = {4'd6, 4'd7, 4'd8, 4'd9};
                bins power[]  = {4'd10, 4'd11, 4'd12};
                illegal_bins illegal = default;
            }

            cp_state_trans: coverpoint state_cp {
                bins idle_to_sec60        = (4'd5 => 4'd2);
                bins idle_to_sec10        = (4'd5 => 4'd3);
                bins idle_to_sec1         = (4'd5 => 4'd4);
                bins idle_to_descongelar  = (4'd5 => 4'd6);
                bins idle_to_palomitas    = (4'd5 => 4'd7);
                bins idle_to_mantequilla  = (4'd5 => 4'd8);
                bins idle_to_pizza        = (4'd5 => 4'd9);
                bins idle_to_100w         = (4'd5 => 4'd10);
                bins idle_to_350w         = (4'd5 => 4'd11);
                bins idle_to_700w         = (4'd5 => 4'd12);
                bins sec60_to_idle        = (4'd2 => 4'd5);
                bins sec10_to_idle        = (4'd3 => 4'd5);
                bins sec1_to_idle         = (4'd4 => 4'd5);
                bins descongelar_to_idle  = (4'd6 => 4'd5);
                bins palomitas_to_idle    = (4'd7 => 4'd5);
                bins mantequilla_to_idle  = (4'd8 => 4'd5);
                bins pizza_to_idle        = (4'd9 => 4'd5);
            }

            cp_state_finish: coverpoint state_finish_cp {
                bins timer_finish[] = {4'd2, 4'd3, 4'd4};
                bins idle           = {4'd5};
                bins food_finish[]  = {4'd6, 4'd7, 4'd8, 4'd9};
                bins power_finish[] = {4'd10, 4'd11, 4'd12};
                illegal_bins illegal = default;
            }

            cp_number: coverpoint number_cp {
                bins digits[] = {[4'd0:4'd7]};
                illegal_bins illegal = default;
            }

            cp_displays: coverpoint displays_cp {
                bins digit0 = {8'b11111110};
                bins digit1 = {8'b11111101};
                bins digit2 = {8'b11110111};
                bins digit3 = {8'b11101111};
                bins digit4 = {8'b10111111};
                bins digit5 = {8'b01111111};
                bins digit6 = {8'b11011111};
                bins digit7 = {8'b11111011};
                illegal_bins illegal = default;
            }

            cp_segments: coverpoint segments_cp {
                bins digit_0 = {7'b0000001};
                bins digit_1 = {7'b1001111};
                bins digit_2 = {7'b0010010};
                bins digit_3 = {7'b0000110};
                bins digit_4 = {7'b1001100};
                bins digit_5 = {7'b0100100};
                bins digit_6 = {7'b0100000};
                bins digit_7 = {7'b0001111};
                bins digit_8 = {7'b0000000};
                bins digit_9 = {7'b0000100};
                bins off     = {7'b1111111};
                bins letter_p = {7'b0011000};
                illegal_bins illegal = default;
            }

            cp_audio_enable: coverpoint aud_sd_cp {
                bins on  = {1'b1};
                ignore_bins amp_siempre_on = {1'b0};  // aud_sd siempre habilitado: '0' inalcanzable
            }

            cp_aux: coverpoint aux_cp {
                bins low  = {1'b0};
                bins high = {1'b1};
            }

            cp_finish_sound: coverpoint finish_cp {
                bins inactive = {1'b0};
                bins active   = {1'b1};
                // El pulso no es observable muestreando por clk; se cubren los flancos.
                bins rising   = (1'b0 => 1'b1);
                bins falling  = (1'b1 => 1'b0);
            }

            cp_leds: coverpoint leds_nonzero_cp {
                bins clear = {1'b0};
                bins lit   = {1'b1};
            }

            cp_timer_value: coverpoint timer_value_cp {
                // Rangos (el countdown de sec_60 120 -> 0 recorre los cinco).
                bins zero       = {0};
                bins low        = {[1:9]};
                bins tens       = {[10:59]};
                bins minute     = {[60:119]};
                bins multi_min  = {[120:720]};
            }

            // El comando observado coincide con el estado resultante (cross
            // diagonal): se agrupan las clases alcanzables y se ignora el resto.
            cmd_x_state: cross cp_cmd, cp_state {
                bins idle_en_cualquiera = binsof(cp_cmd.idle);
                bins cancel_a_idle      = binsof(cp_cmd.control)   && binsof(cp_state.idle);
                bins start_en_timer     = binsof(cp_cmd.control)   && binsof(cp_state.timers);
                bins seleccion_timer    = binsof(cp_cmd.timers)    && binsof(cp_state.timers);
                bins seleccion_comida   = binsof(cp_cmd.food)      && binsof(cp_state.food);
                bins seleccion_potencia = binsof(cp_cmd.power)     && binsof(cp_state.power);
                bins ajuste_reloj       = binsof(cp_cmd.clock_adj);
                // Ignora el resto: De Morgan por binsof (Riviera rechaza negar
                // un grupo parentizado).
                ignore_bins resto =
                    !binsof(cp_cmd.idle) &&
                    (!binsof(cp_cmd.control) || !binsof(cp_state.idle))   &&
                    (!binsof(cp_cmd.control) || !binsof(cp_state.timers)) &&
                    (!binsof(cp_cmd.timers)  || !binsof(cp_state.timers)) &&
                    (!binsof(cp_cmd.food)    || !binsof(cp_state.food))   &&
                    (!binsof(cp_cmd.power)   || !binsof(cp_state.power))  &&
                    !binsof(cp_cmd.clock_adj);
            }
            state_x_display: cross cp_state, cp_displays;
            finish_x_leds: cross cp_finish_sound, cp_leds {
                // Solo reposo (sin alarma, leds off) y alarma (leds on); se
                // ignoran flancos y transitorios dificiles de alinear.
                ignore_bins flancos = binsof(cp_finish_sound.rising) ||
                                      binsof(cp_finish_sound.falling);
                ignore_bins transitorios =
                    (binsof(cp_finish_sound.active)   && binsof(cp_leds.clear)) ||
                    (binsof(cp_finish_sound.inactive) && binsof(cp_leds.lit));
            }
        endgroup

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor; instancia el covergroup cg_micro.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
            cg_micro = new();
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: write
        // Descripcion: Callback del subscriber: con cada sample valido (ciclo>=10
        //   y sin X) actualiza los coverpoints y muestrea cg_micro.
        // Entradas:
        //   t - micro_sample observado.
        // Salidas: ninguna (actualiza la cobertura).
        // ---------------------------------------------------------------------
        function void write(micro_sample t);
            if (t.cycle < 10) begin
                return;
            end

            if ($isunknown({t.dut_state, t.dut_state_finish, t.dut_number,
                            t.displays, t.segments, t.aud_sd,
                            t.dut_finish_sound})) begin
                return;
            end

            cmd_cp          = t.observed_cmd();
            state_cp        = t.dut_state;
            state_finish_cp = t.dut_state_finish;
            number_cp       = t.dut_number;
            displays_cp     = t.displays;
            segments_cp     = t.segments;
            aud_sd_cp       = t.aud_sd;
            aux_cp          = (t.aux === 1'b1);
            finish_cp       = t.dut_finish_sound;
            leds_nonzero_cp = (t.leds != 16'h0000);
            timer_value_cp  = t.dut_segundo_60_out;

            cg_micro.sample();
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: report_phase
        // Descripcion: Imprime el desglose de cobertura funcional por coverpoint
        //   y cross al final de la simulacion.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (reporta por log).
        // ---------------------------------------------------------------------
        function void report_phase(uvm_phase phase);
            // Desglose por item: senala que coverpoint/cross esta bajo 100%
            // (get_inst_coverage requiere option.per_instance = 1).
            `uvm_info("COV", "--- Cobertura funcional micro (por item) ---", UVM_LOW)
            `uvm_info("COV", $sformatf("  TOTAL           : %6.2f%%", cg_micro.get_inst_coverage()),                 UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_cmd          : %6.2f%%", cg_micro.cp_cmd.get_inst_coverage()),          UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_state        : %6.2f%%", cg_micro.cp_state.get_inst_coverage()),        UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_state_trans  : %6.2f%%", cg_micro.cp_state_trans.get_inst_coverage()),  UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_state_finish : %6.2f%%", cg_micro.cp_state_finish.get_inst_coverage()), UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_number       : %6.2f%%", cg_micro.cp_number.get_inst_coverage()),       UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_displays     : %6.2f%%", cg_micro.cp_displays.get_inst_coverage()),     UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_segments     : %6.2f%%", cg_micro.cp_segments.get_inst_coverage()),     UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_audio_enable : %6.2f%%", cg_micro.cp_audio_enable.get_inst_coverage()), UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_aux          : %6.2f%%", cg_micro.cp_aux.get_inst_coverage()),          UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_finish_sound : %6.2f%%", cg_micro.cp_finish_sound.get_inst_coverage()), UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_leds         : %6.2f%%", cg_micro.cp_leds.get_inst_coverage()),         UVM_LOW)
            `uvm_info("COV", $sformatf("  cp_timer_value  : %6.2f%%", cg_micro.cp_timer_value.get_inst_coverage()),  UVM_LOW)
            `uvm_info("COV", $sformatf("  cmd_x_state     : %6.2f%%", cg_micro.cmd_x_state.get_inst_coverage()),     UVM_LOW)
            `uvm_info("COV", $sformatf("  state_x_display : %6.2f%%", cg_micro.state_x_display.get_inst_coverage()), UVM_LOW)
            `uvm_info("COV", $sformatf("  finish_x_leds   : %6.2f%%", cg_micro.finish_x_leds.get_inst_coverage()),   UVM_LOW)
        endfunction
    endclass

    // =========================================================================
    // Clase: micro_scoreboard
    // Descripcion: Subscriber de chequeo: por cada micro_sample valida la
    //   legalidad de state/state_finish/number/displays/segments, la respuesta de
    //   la FSM al comando, los limites de los timers y que aud_sd siga habilitado.
    // Entradas: micro_sample (via analysis_export / write()).
    // Salidas: errores acumulados en 'errors' y mensajes uvm_error; resumen final.
    // =========================================================================
    class micro_scoreboard extends uvm_subscriber #(micro_sample);
        `uvm_component_utils(micro_scoreboard)

        int unsigned errors;
        micro_sample last;

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del scoreboard; delega en uvm_subscriber.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: is_legal_state
        // Descripcion: Indica si un codigo de estado esta dentro del rango legal
        //   (2..12).
        // Entradas:
        //   state - codigo de estado a validar.
        // Salidas:
        //   bit - 1 si es legal, 0 si no (valor de retorno).
        // ---------------------------------------------------------------------
        function bit is_legal_state(logic [3:0] state);
            return (state inside {4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7,
                                  4'd8, 4'd9, 4'd10, 4'd11, 4'd12});
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: is_legal_segment
        // Descripcion: Indica si un patron de 7 segmentos es uno de los validos
        //   (digitos 0-9, apagado o letra 'P').
        // Entradas:
        //   seg - patron de 7 segmentos a validar.
        // Salidas:
        //   bit - 1 si es legal, 0 si no (valor de retorno).
        // ---------------------------------------------------------------------
        function bit is_legal_segment(logic [6:0] seg);
            return (seg inside {
                7'b0000001, 7'b1001111, 7'b0010010, 7'b0000110,
                7'b1001100, 7'b0100100, 7'b0100000, 7'b0001111,
                7'b0000000, 7'b0000100, 7'b1111111, 7'b0011000
            });
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: check_state_response
        // Descripcion: Calcula el estado esperado segun el comando observado (con
        //   la prioridad de la FSM) e indica si hay una respuesta verificable.
        // Entradas:
        //   t - micro_sample observado.
        // Salidas:
        //   expected - estado esperado (output).
        //   bit      - 1 si hay respuesta verificable, 0 si no (valor de retorno).
        // ---------------------------------------------------------------------
        function bit check_state_response(micro_sample t, output logic [3:0] expected);
            if (t.up_start) begin
                if (last != null && !$isunknown(last.dut_state_finish)) begin
                    expected = last.dut_state_finish;
                end else if (!$isunknown(t.dut_state_finish)) begin
                    expected = t.dut_state_finish;
                end else begin
                    return 1'b0;
                end
                return 1'b1;
            end
            if (t.down_cancel) begin expected = 4'd5; return 1'b1; end
            if (t.right_60) begin expected = 4'd2; return 1'b1; end
            if (t.center_10) begin expected = 4'd3; return 1'b1; end
            if (t.left_1) begin expected = 4'd4; return 1'b1; end
            if (t.button_descongelar) begin expected = 4'd6; return 1'b1; end
            if (t.button_palomitas) begin expected = 4'd7; return 1'b1; end
            if (t.button_mantequilla) begin expected = 4'd8; return 1'b1; end
            if (t.button_pizza) begin expected = 4'd9; return 1'b1; end
            if (t.boton_100) begin expected = 4'd10; return 1'b1; end
            if (t.boton_350) begin expected = 4'd11; return 1'b1; end
            if (t.boton_700) begin expected = 4'd12; return 1'b1; end
            if (!$isunknown(t.dut_state_finish) && t.dut_state_finish == 4'd5) begin
                expected = 4'd5;
                return 1'b1;
            end
            return 1'b0;
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: raise_error
        // Descripcion: Incrementa el contador de errores y emite un uvm_error.
        // Entradas:
        //   id  - identificador del error.
        //   msg - mensaje descriptivo.
        // Salidas: ninguna (actualiza 'errors').
        // ---------------------------------------------------------------------
        function void raise_error(string id, string msg);
            errors++;
            `uvm_error(id, msg)
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: write
        // Descripcion: Callback del subscriber: ejecuta todos los chequeos sobre
        //   cada sample valido y guarda el ultimo sample para el calculo de start.
        // Entradas:
        //   t - micro_sample observado.
        // Salidas: ninguna (acumula errores via raise_error).
        // ---------------------------------------------------------------------
        function void write(micro_sample t);
            logic [3:0] expected_state;

            if (t.cycle < 10) begin
                last = t;
                return;
            end

            if (!$isunknown(t.dut_state) && !is_legal_state(t.dut_state)) begin
                raise_error("STATE", $sformatf("Estado ilegal %0d en ciclo %0d",
                                               t.dut_state, t.cycle));
            end

            if (!$isunknown(t.dut_state_finish) && !is_legal_state(t.dut_state_finish)) begin
                raise_error("STATE_FINISH",
                            $sformatf("state_finish ilegal %0d en ciclo %0d",
                                      t.dut_state_finish, t.cycle));
            end

            if (!$isunknown(t.dut_number) && t.dut_number > 4'd7) begin
                raise_error("NUMBER", $sformatf("number fuera de rango: %0d",
                                                t.dut_number));
            end

            if (!$isunknown(t.displays) && $countones(~t.displays) != 1) begin
                raise_error("DISPLAY",
                            $sformatf("displays no es one-hot activo-bajo: %08b",
                                      t.displays));
            end

            if (!$isunknown(t.segments) && !is_legal_segment(t.segments)) begin
                raise_error("SEGMENT",
                            $sformatf("Patron de segmentos no esperado: %07b",
                                      t.segments));
            end

            if (check_state_response(t, expected_state)) begin
                if (!$isunknown(t.dut_state) && t.dut_state !== expected_state) begin
                    raise_error("FSM",
                                $sformatf("Estado esperado %0d, observado %0d, cmd=%s ciclo=%0d",
                                          expected_state, t.dut_state,
                                          t.observed_cmd().name(), t.cycle));
                end
            end

            if (!$isunknown(t.dut_segundo_descongelar_out) &&
                t.dut_segundo_descongelar_out > 6'd20) begin
                raise_error("TIMER", "Contador descongelar excedio 20");
            end

            if (!$isunknown(t.dut_segundo_palomitas_out) &&
                t.dut_segundo_palomitas_out > 6'd30) begin
                raise_error("TIMER", "Contador palomitas excedio 30");
            end

            if (!$isunknown(t.dut_segundo_mantequilla_out) &&
                t.dut_segundo_mantequilla_out > 6'd5) begin
                raise_error("TIMER", "Contador mantequilla excedio 5");
            end

            if (!$isunknown(t.dut_segundo_pizza_out) &&
                t.dut_segundo_pizza_out > 6'd15) begin
                raise_error("TIMER", "Contador pizza excedio 15");
            end

            if (!$isunknown(t.aud_sd) && t.aud_sd !== 1'b1) begin
                raise_error("AUDIO", "aud_sd debe permanecer habilitado en este diseno");
            end

            last = t;
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: report_phase
        // Descripcion: Resume al final si el scoreboard termino sin errores o
        //   cuantos encontro.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (reporta por log).
        // ---------------------------------------------------------------------
        function void report_phase(uvm_phase phase);
            if (errors == 0) begin
                `uvm_info("SCOREBOARD", "Scoreboard finalizo sin errores", UVM_LOW)
            end else begin
                `uvm_error("SCOREBOARD", $sformatf("Scoreboard encontro %0d errores", errors))
            end
        endfunction
    endclass

    // =========================================================================
    // Clase: micro_agent
    // Descripcion: Agente UVM activo: agrupa sequencer, driver y monitor, y
    //   conecta el driver al sequencer.
    // Entradas: configuracion is_active.
    // Salidas: estimulo (driver) y observacion (monitor) del DUT.
    // =========================================================================
    class micro_agent extends uvm_agent;
        `uvm_component_utils(micro_agent)

        micro_sequencer sequencer;
        micro_driver    driver;
        micro_monitor   monitor;

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del agente; delega en uvm_agent.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: build_phase
        // Descripcion: Crea el monitor siempre y, si el agente es activo, tambien
        //   el sequencer y el driver.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (instancia los subcomponentes).
        // ---------------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (is_active == UVM_ACTIVE) begin
                sequencer = micro_sequencer::type_id::create("sequencer", this);
                driver    = micro_driver::type_id::create("driver", this);
            end
            monitor = micro_monitor::type_id::create("monitor", this);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: connect_phase
        // Descripcion: Si el agente es activo, conecta el puerto del driver con el
        //   export del sequencer.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (realiza las conexiones).
        // ---------------------------------------------------------------------
        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if (is_active == UVM_ACTIVE) begin
                driver.seq_item_port.connect(sequencer.seq_item_export);
            end
        endfunction
    endclass

    // =========================================================================
    // Clase: micro_env
    // Descripcion: Entorno UVM: instancia el agente, la cobertura y el scoreboard,
    //   y conecta el analysis port del monitor a coverage y scoreboard.
    // Entradas: ninguna.
    // Salidas: ninguna (orquesta los subcomponentes).
    // =========================================================================
    class micro_env extends uvm_env;
        `uvm_component_utils(micro_env)

        micro_agent      agent;
        micro_coverage   coverage;
        micro_scoreboard scoreboard;

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del entorno; delega en uvm_env.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: build_phase
        // Descripcion: Crea el agente, la cobertura y el scoreboard.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (instancia los subcomponentes).
        // ---------------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agent      = micro_agent::type_id::create("agent", this);
            coverage   = micro_coverage::type_id::create("coverage", this);
            scoreboard = micro_scoreboard::type_id::create("scoreboard", this);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: connect_phase
        // Descripcion: Conecta el analysis port del monitor a coverage y
        //   scoreboard.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (realiza las conexiones).
        // ---------------------------------------------------------------------
        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agent.monitor.ap.connect(coverage.analysis_export);
            agent.monitor.ap.connect(scoreboard.analysis_export);
        endfunction
    endclass

    // =========================================================================
    // Clase: micro_directed_sequence
    // Descripcion: Secuencia dirigida que recorre un guion fijo de comandos
    //   (cancel, potencias, comidas con fin de ciclo, timers y ajuste de reloj)
    //   pensado para maximizar la cobertura.
    // Entradas: ninguna.
    // Salidas: items micro_seq_item hacia el sequencer.
    // =========================================================================
    class micro_directed_sequence extends uvm_sequence #(micro_seq_item);
        `uvm_object_utils(micro_directed_sequence)

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor de la secuencia dirigida; delega en
        //   uvm_sequence.
        // Entradas:
        //   name - nombre de instancia UVM.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name = "micro_directed_sequence");
            super.new(name);
        endfunction

        // ---------------------------------------------------------------------
        // Task: send_cmd
        // Descripcion: Crea y envia un micro_seq_item con el comando y los tiempos
        //   indicados (start_item/finish_item).
        // Entradas:
        //   cmd         - comando a enviar (micro_cmd_e).
        //   hold_cycles - ciclos de mantenimiento (def. 40).
        //   idle_cycles - ciclos de reposo previo (def. 20).
        // Salidas: ninguna (envia el item al sequencer).
        // ---------------------------------------------------------------------
        task automatic send_cmd(micro_cmd_e cmd,
                                int unsigned hold_cycles = 40,
                                int unsigned idle_cycles = 20);
            micro_seq_item tr;

            tr = micro_seq_item::type_id::create("tr");
            start_item(tr);
            tr.cmd = cmd;
            tr.hold_cycles = hold_cycles;
            tr.idle_cycles = idle_cycles;
            finish_item(tr);
        endtask

        // ---------------------------------------------------------------------
        // Task: body
        // Descripcion: Cuerpo de la secuencia dirigida: emite el guion fijo de
        //   comandos via send_cmd.
        // Entradas: ninguna.
        // Salidas: ninguna (envia items al sequencer).
        // ---------------------------------------------------------------------
        task body();
            // Arranque: estado IDLE conocido.
            send_cmd(CMD_CANCEL, 12, 12);
            send_cmd(CMD_IDLE, 8, 20);

            // Potencia con regreso a IDLE entre cada uno (cubre idle->350w/700w
            // y cancel observado en estados de potencia).
            send_cmd(CMD_P100, 24, 16);
            send_cmd(CMD_CANCEL, 16, 16);
            send_cmd(CMD_P350, 24, 16);
            send_cmd(CMD_CANCEL, 16, 16);
            send_cmd(CMD_P700, 24, 16);
            send_cmd(CMD_CANCEL, 16, 16);

            // Fin de ciclo completo con la comida mas corta (mantequilla, 5 s):
            // idle largo para que el countdown llegue a 0 y se observe la alarma.
            send_cmd(CMD_MANTEQUILLA, 16, 24);
            send_cmd(CMD_IDLE, 8, 200);

            // Resto de comidas (idle->X y X->idle por cancel).
            send_cmd(CMD_DESCONGELAR, 24, 24);
            send_cmd(CMD_CANCEL, 16, 24);
            send_cmd(CMD_PALOMITAS, 24, 24);
            send_cmd(CMD_CANCEL, 16, 24);
            send_cmd(CMD_PIZZA, 24, 24);
            send_cmd(CMD_CANCEL, 16, 24);

            // Timers cortos con start/cancel.
            send_cmd(CMD_SEC_1, 24, 16);
            send_cmd(CMD_START, 16, 60);
            send_cmd(CMD_CANCEL, 16, 24);
            send_cmd(CMD_SEC_10, 24, 16);
            send_cmd(CMD_START, 16, 60);
            send_cmd(CMD_CANCEL, 16, 24);

            // Countdown largo: dos pulsos de sec_60 acumulan 120 s (cubre
            // multi_min); start arranca y el contador recorre 120 -> 0.
            send_cmd(CMD_SEC_60, 16, 16);
            send_cmd(CMD_SEC_60, 16, 16);
            send_cmd(CMD_START, 16, 16);
            // idle_cycles transcurre ANTES del comando: ~2600 ciclos (~130 ticks
            // de clk_s) para que el countdown recorra 120 -> 0.
            send_cmd(CMD_IDLE, 8, 2600);

            // Ajuste del reloj (hora y minutos).
            send_cmd(CMD_MOD_HOUR_PLUS, 40, 24);
            send_cmd(CMD_MOD_HOUR_MINUS, 40, 24);
            send_cmd(CMD_MOD_MIN_PLUS, 40, 24);
            send_cmd(CMD_MOD_MIN_MINUS, 40, 24);
            send_cmd(CMD_IDLE, 8, 40);
        endtask
    endclass

    // =========================================================================
    // Clase: micro_random_sequence
    // Descripcion: Secuencia aleatoria que genera item_count items con comando y
    //   tiempos aleatorizados (con sus constraints de distribucion).
    // Entradas: item_count (rand, 40..120).
    // Salidas: items micro_seq_item hacia el sequencer.
    // =========================================================================
    class micro_random_sequence extends uvm_sequence #(micro_seq_item);
        `uvm_object_utils(micro_random_sequence)

        rand int unsigned item_count;

        constraint c_item_count {
            item_count inside {[40:120]};
        }

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor de la secuencia aleatoria; fija item_count=80
        //   por defecto.
        // Entradas:
        //   name - nombre de instancia UVM.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name = "micro_random_sequence");
            super.new(name);
            item_count = 80;
        endfunction

        // ---------------------------------------------------------------------
        // Task: body
        // Descripcion: Cuerpo de la secuencia aleatoria: genera y envia
        //   item_count items aleatorizados.
        // Entradas: ninguna.
        // Salidas: ninguna (envia items al sequencer).
        // ---------------------------------------------------------------------
        task body();
            micro_seq_item tr;

            repeat (item_count) begin
                tr = micro_seq_item::type_id::create("tr");
                start_item(tr);
                if (!tr.randomize()) begin
                    `uvm_error("SEQ", "No se pudo aleatorizar micro_seq_item")
                end
                finish_item(tr);
            end
        endtask
    endclass

    // =========================================================================
    // Clase: micro_base_test
    // Descripcion: Test base: construye el entorno y, en run_phase, ejecuta la
    //   secuencia dirigida y luego una aleatoria sobre el sequencer del agente.
    // Entradas: ninguna.
    // Salidas: ninguna (orquesta la simulacion UVM).
    // =========================================================================
    class micro_base_test extends uvm_test;
        `uvm_component_utils(micro_base_test)

        micro_env env;

        // ---------------------------------------------------------------------
        // Funcion: new
        // Descripcion: Constructor del test; delega en uvm_test.
        // Entradas:
        //   name   - nombre de instancia UVM.
        //   parent - componente padre.
        // Salidas: ninguna.
        // ---------------------------------------------------------------------
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        // ---------------------------------------------------------------------
        // Funcion: build_phase
        // Descripcion: Crea el entorno (micro_env).
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (instancia el entorno).
        // ---------------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            env = micro_env::type_id::create("env", this);
        endfunction

        // ---------------------------------------------------------------------
        // Task: run_phase
        // Descripcion: Levanta la objecion, ejecuta la secuencia dirigida y luego
        //   una aleatoria (60 items), espera y baja la objecion.
        // Entradas:
        //   phase - fase UVM en curso.
        // Salidas: ninguna (controla la ejecucion del test).
        // ---------------------------------------------------------------------
        task run_phase(uvm_phase phase);
            micro_directed_sequence directed_seq;
            micro_random_sequence   random_seq;

            phase.raise_objection(this);

            directed_seq = micro_directed_sequence::type_id::create("directed_seq");
            directed_seq.start(env.agent.sequencer);

            random_seq = micro_random_sequence::type_id::create("random_seq");
            random_seq.item_count = 60;
            random_seq.start(env.agent.sequencer);

            #20us;
            phase.drop_objection(this);
        endtask
    endclass
endpackage

// =============================================================================
// Modulo: tb_top
// Descripcion: Top de simulacion UVM. Genera el reloj, instancia la interfaz
//   micro_if y el DUT Micro, cablea los probes jerarquicos (dut_*), fuerza los
//   relojes internos del DUT (salvo MICRO_NO_FORCE_CLOCKS), publica la vif por
//   config_db y lanza run_test("micro_base_test") con un timeout global.
// Entradas: ninguna (top-level de simulacion).
// Salidas: ninguna (resultado via el report summary de UVM).
// =============================================================================
module tb_top;
    import uvm_pkg::*;
    import micro_uvm_pkg::*;

    logic clk;
    logic rst;

    initial begin
        clk = 1'b0;
    end

    always #5 clk = ~clk;  // 100 MHz nominal.

    // Reset asincrono: activo al arranque, se libera antes de run_test.
    initial begin
        rst = 1'b1;
        #25;
        rst = 1'b0;
    end

    micro_if tb_if(clk);

    Micro dut (
        .clk(clk),
        .rst(rst),
        .displays(tb_if.displays),
        .segments(tb_if.segments),
        .up_start(tb_if.up_start),
        .right_60(tb_if.right_60),
        .down_cancel(tb_if.down_cancel),
        .left_1(tb_if.left_1),
        .center_10(tb_if.center_10),
        .button_descongelar(tb_if.button_descongelar),
        .button_palomitas(tb_if.button_palomitas),
        .button_mantequilla(tb_if.button_mantequilla),
        .button_pizza(tb_if.button_pizza),
        .aud_sd(tb_if.aud_sd),
        .leds(tb_if.leds),
        .aux(tb_if.aux),
        .mod_hour(tb_if.mod_hour),
        .mod_min(tb_if.mod_min),
        .plus(tb_if.plus),
        .minus(tb_if.minus),
        .boton_100(tb_if.boton_100),
        .boton_350(tb_if.boton_350),
        .boton_700(tb_if.boton_700)
    );

    assign tb_if.dut_clk_s                   = dut.en_s;     // ahora enable de 1 Hz
    assign tb_if.dut_clk_out                 = dut.en_out;   // ahora enable de ~1 kHz
    assign tb_if.dut_finish_sound            = dut.finish_sound;
    assign tb_if.dut_activacion_out          = dut.activacion_out;
    assign tb_if.dut_state                   = dut.state;
    assign tb_if.dut_state_finish            = dut.state_finish;
    assign tb_if.dut_number                  = dut.number;
    assign tb_if.dut_segundo_60_out          = dut.segundo_60_out;
    assign tb_if.dut_segundo_10_out          = dut.segundo_10_out;
    assign tb_if.dut_segundo_1_out           = dut.segundo_1_out;
    assign tb_if.dut_segundo_descongelar_out = dut.segundo_descongelar_out;
    assign tb_if.dut_segundo_palomitas_out   = dut.segundo_palomitas_out;
    assign tb_if.dut_segundo_mantequilla_out = dut.segundo_mantequilla_out;
    assign tb_if.dut_segundo_pizza_out       = dut.segundo_pizza_out;

`ifndef MICRO_NO_FORCE_CLOCKS
    // Enables internos acelerados (pulsos de 1 ciclo) y tonos de audio (ondas
    // cuadradas), forzados para no esperar los divisores reales (1 Hz / 1 kHz).
    logic   fast_clk_400;
    logic   fast_clk_1000;
    logic   fast_clk_10k;
    logic   en_s_fast;
    logic   en_out_fast;
    integer div_s;
    integer div_out;

    initial begin
        fast_clk_400  = 1'b0;
        fast_clk_1000 = 1'b0;
        fast_clk_10k  = 1'b0;
        en_s_fast     = 1'b0;
        en_out_fast   = 1'b0;
        div_s         = 0;
        div_out       = 0;
    end

    always @(posedge clk) begin
        if (div_s == 4) begin div_s <= 0;         en_s_fast <= 1'b1; end
        else            begin div_s <= div_s + 1; en_s_fast <= 1'b0; end
    end
    always @(posedge clk) begin
        if (div_out == 2) begin div_out <= 0;           en_out_fast <= 1'b1; end
        else              begin div_out <= div_out + 1; en_out_fast <= 1'b0; end
    end
    always #35  fast_clk_400  = ~fast_clk_400;
    always #25  fast_clk_1000 = ~fast_clk_1000;
    always #15  fast_clk_10k  = ~fast_clk_10k;

    initial begin
        #1;
        force dut.en_s     = en_s_fast;
        force dut.en_out   = en_out_fast;
        force dut.clk_400  = fast_clk_400;
        force dut.clk_1000 = fast_clk_1000;
        force dut.clk_10k  = fast_clk_10k;
    end
`endif

    initial begin
        tb_if.clk_cycles = 0;
        tb_if.clear_inputs_direct();
    end

    initial begin
        uvm_config_db#(virtual micro_if)::set(null, "*", "vif", tb_if);
        run_test("micro_base_test");
    end

    initial begin
        #10ms;
        `uvm_fatal("TIMEOUT", "Timeout global del testbench UVM")
    end
endmodule
