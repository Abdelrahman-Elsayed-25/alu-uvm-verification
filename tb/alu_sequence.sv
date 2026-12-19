// =============================================================
// alu_sequence.sv  -  Sequences: WHAT stimulus to send
// =============================================================

// ---------- Sequence 1: random operations ----------
class alu_random_seq extends uvm_sequence #(alu_item);
  `uvm_object_utils(alu_random_seq)

  int unsigned num_items = 300;

  function new(string name = "alu_random_seq");
    super.new(name);
  endfunction

  task body();
    repeat (num_items) begin
      alu_item item = alu_item::type_id::create("item");
      start_item(item);
      if (!item.randomize())
        `uvm_error("RAND", "Randomization failed")
      finish_item(item);
    end
  endtask
endclass

// ---------- Sequence 2: directed corner cases ----------
// Every op with every pair of "interesting" values
class alu_corner_seq extends uvm_sequence #(alu_item);
  `uvm_object_utils(alu_corner_seq)

  function new(string name = "alu_corner_seq");
    super.new(name);
  endfunction

  task body();
    bit [7:0] vals[] = '{8'h00, 8'h01, 8'h7F, 8'h80, 8'hFE, 8'hFF};
    foreach (vals[i]) begin
      foreach (vals[j]) begin
        for (int o = 0; o < 4; o++) begin
          alu_item item = alu_item::type_id::create("item");
          start_item(item);
          item.a  = vals[i];      // no randomize: we set the values ourselves
          item.b  = vals[j];
          item.op = o[1:0];
          finish_item(item);
        end
      end
    end
  endtask
endclass
