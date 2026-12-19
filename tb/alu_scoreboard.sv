// =============================================================
// alu_scoreboard.sv  -  Compares DUT output with the reference model
// =============================================================
`uvm_analysis_imp_decl(_in)       // creates uvm_analysis_imp_in  -> write_in()
`uvm_analysis_imp_decl(_out)      // creates uvm_analysis_imp_out -> write_out()

class alu_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(alu_scoreboard)

  uvm_analysis_imp_in  #(alu_item, alu_scoreboard) in_imp;
  uvm_analysis_imp_out #(alu_item, alu_scoreboard) out_imp;

  alu_item expected_q[$];         // inputs + expected result, waiting for the DUT
  int      match_cnt;
  int      mismatch_cnt;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    in_imp  = new("in_imp", this);
    out_imp = new("out_imp", this);
  endfunction

  // ---------- Reference model: what the ALU SHOULD do ----------
  function bit [8:0] ref_model(bit [7:0] a, bit [7:0] b, bit [1:0] op);
    case (op)
      2'b00:   return {1'b0, a} + {1'b0, b};
      2'b01:   return {1'b0, a} - {1'b0, b};
      2'b10:   return {1'b0, a & b};
      default: return {1'b0, a ^ b};
    endcase
  endfunction

  // ---------- Helper: op code to a readable name ----------
  function string op_name(bit [1:0] op);
    case (op)
      2'b00:   return "ADD";
      2'b01:   return "SUB";
      2'b10:   return "AND";
      default: return "XOR";
    endcase
  endfunction

  // ---------- Input arrived: build the expected item ----------
  function void write_in(alu_item t);
    alu_item exp_item = alu_item::type_id::create("exp_item");
    exp_item.a      = t.a;
    exp_item.b      = t.b;
    exp_item.op     = t.op;
    exp_item.result = ref_model(t.a, t.b, t.op);
    expected_q.push_back(exp_item);
  endfunction

  // ---------- Output arrived: compare with the oldest expected ----------
  function void write_out(alu_item t);
    alu_item exp_item;
    if (expected_q.size() == 0) begin
      `uvm_error("SB", $sformatf("Unexpected output %0d: no input was sent", t.result))
      return;
    end
    exp_item = expected_q.pop_front();
    if (t.result == exp_item.result)
      match_cnt++;
    else begin
      mismatch_cnt++;
      `uvm_error("SB", $sformatf("MISMATCH: %0d %s %0d -> expected %0d, got %0d",
                                 exp_item.a, op_name(exp_item.op), exp_item.b,
                                 exp_item.result, t.result))
    end
  endfunction

  // ---------- After run: nothing should be left waiting ----------
  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (expected_q.size() != 0)
      `uvm_error("SB", $sformatf("%0d expected results never came out of the DUT",
                                 expected_q.size()))
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SB", $sformatf("Matches = %0d, Mismatches = %0d", match_cnt, mismatch_cnt),
              UVM_LOW)
  endfunction

endclass
