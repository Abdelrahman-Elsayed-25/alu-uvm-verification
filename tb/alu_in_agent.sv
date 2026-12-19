// =============================================================
// alu_in_agent.sv  -  ACTIVE agent on the input side
// =============================================================
class alu_in_agent extends uvm_agent;
  `uvm_component_utils(alu_in_agent)

  alu_sequencer  seqr;
  alu_driver     drv;
  alu_in_monitor mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = alu_in_monitor::type_id::create("mon", this);      // always
    if (get_is_active() == UVM_ACTIVE) begin                  // only if active
      seqr = alu_sequencer::type_id::create("seqr", this);
      drv  = alu_driver::type_id::create("drv", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE)
      drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction

endclass
