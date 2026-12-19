// =============================================================
// tb_top.sv  -  Top module: DUT + interface + clock + run_test
// =============================================================
`timescale 1ns/1ps

module tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import alu_pkg::*;

  // ---------- 1. Clock ----------
  logic clk = 0;
  always #5 clk = ~clk;

  // ---------- 2. Interface ----------
  alu_if vif (clk);

  // ---------- 3. DUT, connected through the interface ----------
  alu dut (
    .clk       (clk),
    .rst_n     (vif.rst_n),
    .in_valid  (vif.in_valid),
    .a         (vif.a),
    .b         (vif.b),
    .op        (vif.op),
    .result    (vif.result),
    .out_valid (vif.out_valid)
  );

  // ---------- 4. Reset ----------
  initial begin
    vif.rst_n = 1'b0;
    repeat (3) @(posedge clk);
    vif.rst_n = 1'b1;
  end

  // ---------- 5. Give the vif to the testbench and start UVM ----------
  initial begin
    uvm_config_db #(virtual alu_if)::set(null, "uvm_test_top.env.*", "vif", vif);
    run_test();
  end

endmodule
