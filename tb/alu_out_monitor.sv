// =============================================================
// alu_out_monitor.sv  -  Watches the OUTPUT side of the DUT
// =============================================================
class alu_out_monitor extends uvm_monitor;
  `uvm_component_utils(alu_out_monitor)

  virtual alu_if vif;
  uvm_analysis_port #(alu_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db #(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not found in config_db")
  endfunction

  task run_phase(uvm_phase phase);
    forever begin
      @(vif.mon_cb);
      if (vif.rst_n && vif.mon_cb.out_valid) begin
        alu_item item = alu_item::type_id::create("item");
        item.result = vif.mon_cb.result;
        ap.write(item);
      end
    end
  endtask

endclass
