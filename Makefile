TOP = top

BUILD_DIR = build

PCF = fpga/icebreaker.pcf

SOURCES = \
	rtl/top.sv \
	rtl/dsp/sinusoid.sv \
	rtl/memory/ram_1r1w_async.sv \
	rtl/interfaces/sipo.sv \
	rtl/interfaces/piso.sv \
	rtl/interfaces/axis_i2s2_synth.v \
	rtl/common/pll.sv \
	rtl/common/dff.sv \
	rtl/common/inv.sv

all: $(BUILD_DIR)/$(TOP).bin


$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)


# Synthesize RTL
$(BUILD_DIR)/$(TOP).json: $(SOURCES) | $(BUILD_DIR)
	yosys -p "read_verilog -sv $(SOURCES); synth_ice40 -top $(TOP) -json $@"


# Place and route
$(BUILD_DIR)/$(TOP).asc: $(BUILD_DIR)/$(TOP).json
	nextpnr-ice40 \
		--up5k \
		--package sg48 \
		--json $< \
		--pcf $(PCF) \
		--asc $@


# Generate FPGA bitstream
$(BUILD_DIR)/$(TOP).bin: $(BUILD_DIR)/$(TOP).asc
	icepack $< $@


# Program FPGA
program: $(BUILD_DIR)/$(TOP).bin
	iceprog $<


# Run synthesis only
synth: $(BUILD_DIR)/$(TOP).json


# Clean generated files
clean:
	rm -rf $(BUILD_DIR)


.PHONY: all synth program clean
