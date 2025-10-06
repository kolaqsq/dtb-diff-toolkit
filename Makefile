# https://github.com/rockchip-linux/kernel source directory
KERNEL_DIR := ../kernel
# DTS file directory in the kernel source code
REF_DTS_DIR := $(KERNEL_DIR)/arch/arm64/boot/dts/rockchip

# List of DTS filenames from the kernel source code used as references
REF_DTS_NAME_LIST := rk3399-sapphire-excavator-edp.dts rk3399-sapphire-excavator-linux.dts

# Input data is placed in these two directories:

# Directory for storing dumped DTB files
DUMP_DIR := ./dump
# Directory for storing modified DTS files after dumping
MOD_DIR := ./mod

# Build directory
BUILD_DIR := ./build

# Directory for *.rb.p.yaml files generated from kernel source code compilation. Used to compare differences between Android and Linux versions of the same device.
BUILD_REF_DIR := $(BUILD_DIR)/ref

# File extension explanations in the build/ref directory:
# .pp.dts: DTS file after preprocessing includes
# .pp.dtb: DTB file compiled from preprocessed DTS file
# .pp.yaml: YAML file converted from preprocessed DTS file (used to extract node type information)
# .type.yaml: Node type table extracted from .pp.yaml
# .rb.dts: DTS file decompiled from .pp.dtb
# .rb.yaml: YAML file decompiled from .pp.dtb
# .rb.pmap: Phandle map file extracted from .pp.yaml
# .rb.p.yaml: YAML file with phandle paths resolved

REF_DTS_LIST := $(patsubst %,$(REF_DTS_DIR)/%,$(REF_DTS_NAME_LIST))
REF_PP_DTS_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.pp.dts,$(REF_DTS_NAME_LIST))
REF_PP_YAML_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.pp.yaml,$(REF_DTS_NAME_LIST))
TYPE_YAML_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.type.yaml,$(REF_DTS_NAME_LIST))
REF_PP_DTB_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.pp.dtb,$(REF_DTS_NAME_LIST))
REF_RB_DTS_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.rb.dts,$(REF_DTS_NAME_LIST))
REF_RB_YAML_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.rb.yaml,$(REF_DTS_NAME_LIST))
REF_RB_PMAP_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.rb.pmap,$(REF_DTS_NAME_LIST))
REF_RB_P_YAML_LIST := $(patsubst %.dts,$(BUILD_REF_DIR)/%.rb.p.yaml,$(REF_DTS_NAME_LIST))

# Combined node type table
COMBINED_TYPE_YAML := $(BUILD_DIR)/combined.type.yaml

# Directory for *.p.yaml files generated from dumped DTB compilation. Used to compare differences between modified DTS files, original DTB files, and other working DTBs.
BUILD_DUMP_DIR := $(BUILD_DIR)/dump

# File extension explanations in the build/dump directory:
# .dts: DTS file decompiled from DTB
# .yaml: YAML file decompiled from DTB
# .pmap: Phandle map file extracted from YAML
# .p.yaml: YAML file with phandle paths resolved

DUMP_DTB_LIST := $(wildcard $(DUMP_DIR)/*.dtb)
ORI_DTS_LIST := $(patsubst $(DUMP_DIR)/%.dtb,$(BUILD_DUMP_DIR)/%.dts,$(DUMP_DTB_LIST))
ORI_YAML_LIST := $(patsubst $(DUMP_DIR)/%.dtb,$(BUILD_DUMP_DIR)/%.yaml,$(DUMP_DTB_LIST))
ORI_PMAP_LIST := $(patsubst $(DUMP_DIR)/%.dtb,$(BUILD_DUMP_DIR)/%.pmap,$(DUMP_DTB_LIST))
ORI_P_YAML_LIST := $(patsubst $(DUMP_DIR)/%.dtb,$(BUILD_DUMP_DIR)/%.p.yaml,$(DUMP_DTB_LIST))

MOD_DTS_LIST := $(wildcard $(MOD_DIR)/*.dts)
MOD_YAML_LIST := $(patsubst $(MOD_DIR)/%.dts,$(BUILD_DUMP_DIR)/%.yaml,$(MOD_DTS_LIST))
MOD_PMAP_LIST := $(patsubst $(MOD_DIR)/%.dts,$(BUILD_DUMP_DIR)/%.pmap,$(MOD_DTS_LIST))
MOD_P_YAML_LIST := $(patsubst $(MOD_DIR)/%.dts,$(BUILD_DUMP_DIR)/%.p.yaml,$(MOD_DTS_LIST))

BUILD_MOD_DIR := $(BUILD_DIR)/mod

MOD_RELEASE_LIST := $(patsubst $(MOD_DIR)/%.dts,$(BUILD_MOD_DIR)/%.dtb,$(MOD_DTS_LIST))

# Generate all files
all: $(REF_RB_P_YAML_LIST) $(ORI_P_YAML_LIST) $(MOD_P_YAML_LIST)

# Compile modified DTS into DTB
release: $(MOD_RELEASE_LIST)

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all release clean

# Use .SECONDARY to protect all intermediate files
.SECONDARY: \
	$(REF_PP_DTS_LIST) \
	$(REF_PP_YAML_LIST) \
	$(TYPE_YAML_LIST) \
	$(REF_PP_DTB_LIST) \
	$(REF_RB_DTS_LIST) \
	$(REF_RB_YAML_LIST) \
	$(REF_RB_PMAP_LIST) \
	$(ORI_DTS_LIST) \
	$(ORI_YAML_LIST) \
	$(ORI_PMAP_LIST) \
	$(MOD_YAML_LIST) \
	$(MOD_PMAP_LIST)

# Include path for dtsi files
CPP_INCLUDE := -I $(KERNEL_DIR)/include -I $(REF_DTS_DIR)

# Rule for preprocessing DTS includes
$(BUILD_REF_DIR)/%.pp.dts: $(REF_DTS_DIR)/%.dts $(BUILD_REF_DIR)
	cpp -nostdinc $(CPP_INCLUDE) -undef -x assembler-with-cpp $< -o $@

# Rule for converting DTS to YAML
%.yaml: %.dts
	dtc -I dts -O yaml $< -o $@

# Special rule for converting modified DTS to YAML
$(BUILD_DUMP_DIR)/%.yaml: $(MOD_DIR)/%.dts $(BUILD_DUMP_DIR)
	dtc -I dts -O yaml $< -o $@

# Rule for extracting node types from pp.yaml
%.type.yaml: %.pp.yaml
	python3 ./scripts/extract_dts_type.py $@ $<

# Rule for compiling DTS to DTB
%.pp.dtb: %.pp.dts
	dtc -I dts -O dtb $< -o $@

# Special rule for compiling modified DTS to DTB
$(BUILD_MOD_DIR)/%.dtb: $(MOD_DIR)/%.dts $(BUILD_MOD_DIR)
	dtc -I dts -O dtb $< -o $@

# Rule for decompiling DTB to DTS
%.rb.dts: %.pp.dtb
	dtc -I dtb -s -O dts $< -o $@

# Special rule for decompiling dumped DTB to DTS
$(BUILD_DUMP_DIR)/%.dts: $(DUMP_DIR)/%.dtb $(BUILD_DUMP_DIR)
	dtc -I dtb -s -O dts $< -o $@

# Rule for extracting phandle map from YAML
%.pmap: %.yaml
	python3 ./scripts/extract_phandle_map.py $@ $<

# Rule for combining all node type tables
$(COMBINED_TYPE_YAML): $(TYPE_YAML_LIST)
	python3 ./scripts/combine_dts_type.py $@ $(TYPE_YAML_LIST)

# Rule for resolving phandle paths in YAML files
%.p.yaml: %.yaml %.pmap $(COMBINED_TYPE_YAML)
	python3 ./scripts/resolve_dts_phandle.py $@ $^

# Rule for creating directories
$(BUILD_REF_DIR) $(BUILD_DUMP_DIR) $(BUILD_MOD_DIR):
	mkdir -p $@