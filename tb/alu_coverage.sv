// =============================================================
// alu_coverage.sv  -  Functional coverage on the inputs
// =============================================================
class alu_coverage extends uvm_subscriber #(alu_item);
  `uvm_component_utils(alu_coverage)

  alu_item item;

  covergroup alu_cg;
    cp_op: coverpoint item.op {
      bins add_op = {2'b00};
      bins sub_op = {2'b01};
      bins and_op = {2'b10};
      bins xor_op = {2'b11};
    }
    cp_a: coverpoint item.a {
      bins zero = {8'h00};
      bins max  = {8'hFF};
      bins low  = {[8'h01:8'h7F]};
      bins high = {[8'h80:8'hFE]};
    }
    cp_b: coverpoint item.b {
      bins zero = {8'h00};
      bins max  = {8'hFF};
      bins low  = {[8'h01:8'h7F]};
      bins high = {[8'h80:8'hFE]};
    }
    op_x_a: cross cp_op, cp_a;      // 4 x 4 = 16 combinations
    op_x_b: cross cp_op, cp_b;      // 4 x 4 = 16 combinations
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    alu_cg = new();                 // covergroup MUST be built in the constructor
  endfunction

  // Called by the input monitor for every transaction
  function void write(alu_item t);
    item = t;
    alu_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COV", $sformatf("Functional coverage = %0.2f%%", alu_cg.get_coverage()),
              UVM_LOW)
  endfunction

endclass
