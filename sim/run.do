# =============================================================
# run.do  -  Compile and run the ALU UVM testbench in Questa
# Usage: in the Questa transcript, cd to the sim folder, then:  do run.do
# To run another test, change TEST below.
# =============================================================

set TEST alu_random_test

# ---------- 1. Fresh work library ----------
if {[file exists work]} { vdel -lib work -all }
vlib work

# ---------- 2. Compile (ORDER MATTERS) ----------
vlog -sv ../rtl/alu.sv
vlog -sv ../tb/alu_if.sv
vlog -sv +incdir+../tb ../tb/alu_pkg.sv
vlog -sv +incdir+../tb ../tb/tb_top.sv

# ---------- 3. Simulate with full visibility ----------
vsim -voptargs=+acc -onfinish stop work.tb_top +UVM_TESTNAME=$TEST

# ---------- 4. Waveform ----------
add wave -radix unsigned /tb_top/dut/*

# ---------- 5. Run ----------
run -all
wave zoom full