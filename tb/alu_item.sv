// =============================================================
// alu_item.sv  -  The transaction: one ALU operation
// =============================================================
class alu_item extends uvm_sequence_item;

  // ---------- 1. Fields ----------
  rand bit [7:0] a;
  rand bit [7:0] b;
  rand bit [1:0] op;        // 00 ADD, 01 SUB, 10 AND, 11 XOR
       bit [8:0] result;    // NOT rand: filled by the output monitor

  // ---------- 2. Constraints ----------
  // Make the corner values 0 and 255 appear more often (bugs love corners)
  constraint c_a_corners {
    a dist { 8'h00 := 10, 8'hFF := 10, [8'h01:8'hFE] :/ 80 };
  }
  constraint c_b_corners {
    b dist { 8'h00 := 10, 8'hFF := 10, [8'h01:8'hFE] :/ 80 };
  }

  // ---------- 3. Factory registration ----------
  `uvm_object_utils(alu_item)

  // ---------- 4. Constructor (object: name only, no parent) ----------
  function new(string name = "alu_item");
    super.new(name);
  endfunction

  // ---------- 5. Printing helper ----------
  function string convert2string();
    return $sformatf("a=%0d b=%0d op=%0d result=%0d", a, b, op, result);
  endfunction

endclass
