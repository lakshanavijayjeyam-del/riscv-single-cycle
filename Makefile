# ---------------------------------------------------------------
# Single-cycle RV32I CPU - build flow
# Usage: make <target> BLOCK=<block>
#   blocks: if_stage id_stage ex_stage mem_stage wb_stage riscv_top
# ---------------------------------------------------------------
.RECIPEPREFIX = >

BLOCK  ?= riscv_top
BLOCKS  = if_stage id_stage ex_stage mem_stage wb_stage riscv_top
RTL_DIR = rtl
TB_DIR  = tb

# Which files belong to a block
ifeq ($(BLOCK),riscv_top)
  RTL = $(RTL_DIR)/if_stage.sv $(RTL_DIR)/id_stage.sv $(RTL_DIR)/ex_stage.sv \
        $(RTL_DIR)/mem_stage.sv $(RTL_DIR)/wb_stage.sv $(RTL_DIR)/riscv_top.sv
else
  RTL = $(RTL_DIR)/$(BLOCK).sv
endif

# ---- Lint (Verilator) ----
lint:
> verilator --lint-only -Wall -Wno-UNUSEDSIGNAL -sv --top-module $(BLOCK) $(RTL)

lint-all:
> -for b in $(BLOCKS); do echo "==== $$b ===="; $(MAKE) --no-print-directory lint BLOCK=$$b; done

.PHONY: lint lint-all
