# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

# defaults
SIM ?= icarus
FST ?= -fst # Use more efficient FST format
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(CURDIR)/../src
PROJECT_SOURCES = project.v debounce.v poker_inputs.v prng.v poker_dealer.v clock_gate.v poker_evaluator.v poker_core.v vga.v font_rom.v payout_table.v hold_labels.v credits_bet.v payout_characters.v hand_message.v card_faces.v
UNIT_TEST_SOURCES = debounce.v poker_inputs.v prng.v poker_dealer.v clock_gate.v poker_evaluator.v poker_core.v font_rom.v hold_labels.v credits_bet.v payout_characters.v hand_message.v card_faces.v

ifneq ($(GATES),yes)

# RTL simulation:
SIM_BUILD				= sim_build/rtl
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(filter-out $(UNIT_TEST_SOURCES),$(PROJECT_SOURCES)))

else

# Gate level simulation:
SIM_BUILD				= sim_build/gl
COMPILE_ARGS    += -DGL_TEST
COMPILE_ARGS    += -DFUNCTIONAL
COMPILE_ARGS    += -DUSE_POWER_PINS
COMPILE_ARGS    += -DSIM
COMPILE_ARGS    += -DUNIT_DELAY=\#1
VERILOG_SOURCES += $(PDK_ROOT)/gf180mcuD/libs.ref/gf180mcu_fd_sc_mcu7t5v0/verilog/primitives.v
VERILOG_SOURCES += $(PDK_ROOT)/gf180mcuD/libs.ref/gf180mcu_fd_sc_mcu7t5v0/verilog/gf180mcu_fd_sc_mcu7t5v0.v

# this gets copied in by the GDS action workflow
VERILOG_SOURCES += $(CURDIR)/gate_level_netlist.v

endif

# Standalone unit tests use RTL in both RTL and gate-level simulations.
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(UNIT_TEST_SOURCES))

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS 		+= -I$(SRC_DIR)

# Include the testbench sources:
VERILOG_SOURCES += $(CURDIR)/tb.v
TOPLEVEL = tb

# List test modules to run, separated by commas and without the .py suffix:
COCOTB_TEST_MODULES = test

# Cocotb provides the default chip test target and gate-level simulation rules.
include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: play play-vga capture-vga test-sim
play:
	$(MAKE) sim COCOTB_TEST_MODULES=sim.poker_terminal COCOTB_TEST_FILTER= COCOTB_TESTCASE=

# VGA playback and capture use the native Verilator model without waveforms.
play-vga:
	python3 -m sim.native_vga

capture-vga:
	VGA_HEADLESS=1 $(MAKE) play-vga

test-sim:
	@mkdir -p sim_build
	iverilog -g2012 -s tb_credits_exhaustive -o sim_build/bcd-exhaustive $(SRC_DIR)/credits_bet.v $(SRC_DIR)/clock_gate.v tb_credits_exhaustive.v
	vvp sim_build/bcd-exhaustive
	iverilog -g2012 -s tb_wallet -o sim_build/wallet $(SRC_DIR)/poker_core.v $(SRC_DIR)/clock_gate.v tb_wallet.v
	vvp sim_build/wallet
	python3 -m pytest -q sim/tests/test_vga_tools.py sim/tests/test_native.py
	$(MAKE) sim COCOTB_TEST_MODULES=sim.tests.test_native_equivalence,sim.tests.test_terminal COCOTB_TEST_FILTER= COCOTB_TESTCASE= COCOTB_PLUSARGS="$(COCOTB_PLUSARGS) +NO_WAVES"
	@! grep '<failure' results.xml
	@mkdir -p output
	cp results.xml output/sim-results.xml
