// =============================================================
// alu_pkg.sv  -  Package: collects all the classes in order
// =============================================================
`timescale 1ns/1ps

package alu_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // ORDER MATTERS: a class must be defined before it is used
  `include "alu_item.sv"

  typedef uvm_sequencer #(alu_item) alu_sequencer;

  `include "alu_sequence.sv"
  `include "alu_driver.sv"
  `include "alu_in_monitor.sv"
  `include "alu_out_monitor.sv"
  `include "alu_in_agent.sv"
  `include "alu_out_agent.sv"
  `include "alu_scoreboard.sv"
  `include "alu_coverage.sv"
  `include "alu_env.sv"
  `include "alu_test.sv"

endpackage
