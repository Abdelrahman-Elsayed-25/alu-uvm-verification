// =============================================================
// alu_driver.sv  -  Driver: HOW to put an item on the pins
// =============================================================
class alu_driver extends uvm_driver #(alu_item);
  `uvm_component_utils(alu_driver)

  virtual alu_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // ---------- Get the virtual interface ----------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not found in config_db")
  endfunction

  // ---------- Drive items forever ----------
  task run_phase(uvm_phase phase);
    vif.drv_cb.in_valid <= 1'b0;
    @(posedge vif.rst_n);                     // wait until reset is released

    forever begin
      @(vif.drv_cb);                          // one clock edge
      seq_item_port.try_next_item(req);       // is there an item? (non-blocking)
      if (req != null) begin
        vif.drv_cb.a        <= req.a;
        vif.drv_cb.b        <= req.b;
        vif.drv_cb.op       <= req.op;
        vif.drv_cb.in_valid <= 1'b1;
        seq_item_port.item_done();
      end
      else begin
        vif.drv_cb.in_valid <= 1'b0;          // no item: stay idle
      end
    end
  endtask

endclass
