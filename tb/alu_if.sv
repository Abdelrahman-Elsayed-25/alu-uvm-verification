// =============================================================
// alu_if.sv  -  Interface: all ALU signals in one place
// =============================================================
`timescale 1ns/1ps

interface alu_if (input logic clk);

  // ---------- 1. Signals (same names and widths as the DUT ports) ----------
  logic       rst_n;
  logic       in_valid;
  logic [7:0] a;
  logic [7:0] b;
  logic [1:0] op;
  logic [8:0] result;
  logic       out_valid;

  // ---------- 2. Clocking block for the DRIVER ----------
  // The driver WRITES the DUT inputs.
  clocking drv_cb @(posedge clk);
    default input #1step output #1;   // sample just before the edge, drive 1ns after it
    output in_valid, a, b, op;
  endclocking

  // ---------- 3. Clocking block for the MONITORS ----------
  // The monitors only READ (inputs and outputs).
  clocking mon_cb @(posedge clk);
    default input #1step;
    input in_valid, a, b, op, result, out_valid;
  endclocking

endinterface
