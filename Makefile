# headsup: build and test flow for the iCEBreaker (iCE40UP5K)
#
#   make test                 run every unit test (Icarus Verilog)
#   make test SIM=verilator   run them on Verilator instead
#   make test K=counter       run only tests whose name matches "counter"
#   make lint                 Verilator lint on all RTL
#   make bitstream            synth -> place & route -> build/top.bin
#   make timing               timing report (build/top.rpt)
#   make prog                 flash the board (run on your Mac, not in Docker)
#   make schematic MOD=counter   netlist diagram of one module (build/counter.pdf)

SHELL := /bin/bash

TOP   ?= top
PCF   ?= constraints/icebreaker.pcf
FREQ  ?= 12
SIM   ?= icarus
JOBS  ?= auto
K     ?=
MOD   ?= $(TOP)

BUILD := build
RTL   := $(shell find rtl \( -name '*.sv' -o -name '*.v' \) | sort)

.DEFAULT_GOAL := help
.PHONY: help test lint synth pnr bitstream timing prog schematic clean

help:
	@echo "Targets:"
	@echo "  test        Run unit tests (SIM=icarus|verilator, K=<name filter>, JOBS=<n|auto>)"
	@echo "  lint        Verilator lint on all RTL (TOP=$(TOP))"
	@echo "  synth       Yosys synthesis -> $(BUILD)/$(TOP).json"
	@echo "  pnr         nextpnr place & route -> $(BUILD)/$(TOP).asc"
	@echo "  bitstream   icepack -> $(BUILD)/$(TOP).bin"
	@echo "  timing      icetime report -> $(BUILD)/$(TOP).rpt (FREQ=$(FREQ) MHz)"
	@echo "  prog        Flash $(BUILD)/$(TOP).bin with openFPGALoader (on the host)"
	@echo "  schematic   Netlist PDF of one module (MOD=<module>)"
	@echo "  clean       Remove build outputs"

# ---------------------------------------------------------------------------
# Simulation
# ---------------------------------------------------------------------------
test:
	SIM=$(SIM) pytest -n $(JOBS) $(if $(K),-k "$(K)",) tests

lint:
	verilator --lint-only -Wall --top-module $(TOP) $(RTL)

# ---------------------------------------------------------------------------
# FPGA build
# ---------------------------------------------------------------------------
$(BUILD):
	mkdir -p $@

$(BUILD)/$(TOP).json: $(RTL) | $(BUILD)
	yosys -ql $(BUILD)/yosys.log -p 'read_verilog -sv $(RTL); synth_ice40 -top $(TOP) -json $@'

$(BUILD)/$(TOP).asc: $(BUILD)/$(TOP).json $(PCF)
	nextpnr-ice40 -ql $(BUILD)/nextpnr.log --up5k --package sg48 --freq $(FREQ) \
		--pcf $(PCF) --json $< --asc $@

$(BUILD)/$(TOP).bin: $(BUILD)/$(TOP).asc
	icepack $< $@

$(BUILD)/$(TOP).rpt: $(BUILD)/$(TOP).asc
	icetime -d up5k -c $(FREQ) -mtr $@ $<

synth: $(BUILD)/$(TOP).json
pnr: $(BUILD)/$(TOP).asc
bitstream: $(BUILD)/$(TOP).bin
timing: $(BUILD)/$(TOP).rpt
	@grep -i "total path delay" $< || true

prog: $(BUILD)/$(TOP).bin
	openFPGALoader -b ice40_generic -f $<

schematic: | $(BUILD)
	yosys -q -p 'read_verilog -sv $(RTL); prep -top $(MOD) -flatten; write_json $(BUILD)/$(MOD).netlist.json'
	netlistsvg $(BUILD)/$(MOD).netlist.json -o $(BUILD)/$(MOD).svg
	rsvg-convert -f pdf $(BUILD)/$(MOD).svg -o $(BUILD)/$(MOD).pdf

clean:
	rm -rf $(BUILD) .pytest_cache tests/__pycache__
