// =============================================================
// alu_out_agent.sv  -  PASSIVE agent on the output side
// =============================================================
class alu_out_agent extends uvm_agent;
  `uvm_component_utils(alu_out_agent)

  alu_out_monitor mon;            // monitor only: the DUT drives these pins

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = alu_out_monitor::type_id::create("mon", this);
  endfunction

endclass
