// =============================================================
// alu_env.sv  -  Environment: builds and connects everything
// =============================================================
class alu_env extends uvm_env;
  `uvm_component_utils(alu_env)

  alu_in_agent   in_agent;
  alu_out_agent  out_agent;
  alu_scoreboard sb;
  alu_coverage   cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    in_agent  = alu_in_agent::type_id::create("in_agent", this);
    out_agent = alu_out_agent::type_id::create("out_agent", this);
    sb        = alu_scoreboard::type_id::create("sb", this);
    cov       = alu_coverage::type_id::create("cov", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    in_agent.mon.ap.connect(sb.in_imp);             // inputs  -> scoreboard
    out_agent.mon.ap.connect(sb.out_imp);           // outputs -> scoreboard
    in_agent.mon.ap.connect(cov.analysis_export);   // inputs  -> coverage (broadcast)
  endfunction

endclass
