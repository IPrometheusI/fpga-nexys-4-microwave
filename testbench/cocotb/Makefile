TOPLEVEL_LANG := verilog
SIM ?= icarus

REPO_ROOT := $(abspath ../..)

VERILOG_SOURCES := $(REPO_ROOT)/rtl/Micro.v
TOPLEVEL := Micro
COCOTB_TEST_MODULES := test_micro_cocotb

SIM_BUILD := $(abspath sim_build/$(SIM))
COCOTB_RESULTS_FILE := $(abspath results_$(SIM).xml)

WAVES ?= 0
COMPILE_ARGS += -DCOCOTB_FAST_CLOCKS

# rtl/Micro.v incluye los modulos hoja por nombre; rtl/ debe estar en la ruta de
# busqueda de includes del simulador.
ifeq ($(SIM),verilator)
    COMPILE_ARGS += +incdir+$(REPO_ROOT)/rtl
    EXTRA_ARGS += -DCOCOTB_FAST_CLOCKS
    EXTRA_ARGS += --trace --trace-structs --public-flat-rw
    EXTRA_ARGS += -Wno-WIDTH
else
    COMPILE_ARGS += -I$(REPO_ROOT)/rtl
endif

include $(shell cocotb-config --makefiles)/Makefile.sim
