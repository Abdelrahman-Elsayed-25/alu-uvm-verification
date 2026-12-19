// =============================================================
// alu_test.sv  -  Tests: build the env and choose the sequence
// =============================================================

// ---------- Base test: builds the env, no stimulus ----------
class alu_base_test extends uvm_test;
  `uvm_component_utils(alu_base_test)

  alu_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = alu_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();                 // print the testbench tree
  endfunction
endclass

// ---------- Test 1: random operations ----------
class alu_random_test extends alu_base_test;
  `uvm_component_utils(alu_random_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    alu_random_seq seq = alu_random_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.in_agent.seqr);
    #100ns;                          // let the last results come out of the DUT
    phase.drop_objection(this);
  endtask

endclass

// ---------- Test 2: directed corner cases ----------
class alu_corner_test extends alu_base_test;
  `uvm_component_utils(alu_corner_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    alu_corner_seq seq = alu_corner_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.in_agent.seqr);
    #100ns;                          // let the last results come out of the DUT
    phase.drop_objection(this);
  endtask

endclass
