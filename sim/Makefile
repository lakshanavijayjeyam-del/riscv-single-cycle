# make comp | make run | make gui | make cov | make clean
.RECIPEPREFIX = >

TOP  ?= tb_riscv_top
SEED ?= random
RUN   = run -all; quit -f

comp:
> vlib work
> vlog -sv -timescale 1ns/1ps +cover=bcesf -f files.f -l compile.log
> vopt $(TOP) -o $(TOP)_opt +acc +cover=bcesf

run:
> cp ../tb/program.hex .
> vsim -c $(TOP)_opt -coverage -sv_seed $(SEED) -wlf $(TOP).wlf \
   -do "coverage save -onexit $(TOP).ucdb; log -r /*; $(RUN)" -l sim.log
> @grep -E '\*\* (Error|Fatal)|FAIL' sim.log || echo "==== CLEAN: no errors, no FAIL ===="

gui:
> cp ../tb/program.hex .
> vsim -gui $(TOP)_opt -do "log -r /*; add wave -r /$(TOP)/dut/*; run -all; wave zoom full" &

cov:
> vcover report -html -details -htmldir covhtml $(TOP).ucdb
> vcover report -details $(TOP).ucdb > cov_all.txt
> @echo "Coverage report: sim/covhtml/index.html  (text: sim/cov_all.txt)"

clean:
> rm -rf work *.log *.wlf *.ucdb covhtml transcript program.hex cov_all.txt

.PHONY: comp run gui cov clean
