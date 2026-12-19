// =============================================================
// alu_tb.sv  -  Plain SystemVerilog testbench (NO UVM)
// =============================================================
`timescale 1ns/1ps

module alu_tb;

  // ---------- 1. Signals ----------
  logic       clk = 0;
  logic       rst_n;
  logic       in_valid;
  logic [7:0] a, b;
  logic [1:0] op;
  logic [8:0] result;
  logic       out_valid;

  int pass_cnt = 0;
  int fail_cnt = 0;

  // ---------- 2. DUT ----------
  alu dut (
    .clk       (clk),
    .rst_n     (rst_n),
    .in_valid  (in_valid),
    .a         (a),
    .b         (b),
    .op        (op),
    .result    (result),
    .out_valid (out_valid)
  );

  // ---------- 3. Clock: 10 ns period ----------
  always #5 clk = ~clk;

  // ---------- 4. Reference model ----------
  function automatic logic [8:0] ref_model(input logic [7:0] x, input logic [7:0] y,
                                           input logic [1:0] o);
    case (o)
      2'b00:   return {1'b0, x} + {1'b0, y};
      2'b01:   return {1'b0, x} - {1'b0, y};
      2'b10:   return {1'b0, x & y};
      default: return {1'b0, x ^ y};
    endcase
  endfunction

  // ---------- 5. Drive one operation and check it ----------
  task automatic do_op(input logic [7:0] x, input logic [7:0] y, input logic [1:0] o);
    logic [8:0] expected;
    @(negedge clk);                 // drive on the falling edge (no race)
    a = x; b = y; op = o; in_valid = 1;
    @(negedge clk);                 // DUT registered the result at the rising edge
    in_valid = 0;
    expected = ref_model(x, y, o);
    if (out_valid && result == expected)
      pass_cnt++;
    else begin
      fail_cnt++;
      $display("FAIL: a=%0d b=%0d op=%0d expected=%0d got=%0d out_valid=%0b",
               x, y, o, expected, result, out_valid);
    end
  endtask

  // ---------- 6. Test sequence ----------
  initial begin
    rst_n = 0; in_valid = 0; a = 0; b = 0; op = 0;
    repeat (2) @(negedge clk);
    rst_n = 1;

    // Directed tests
    do_op(200, 100, 2'b00);   // ADD with carry: 300
    do_op(5,   3,   2'b01);   // SUB: 2
    do_op(5,   10,  2'b01);   // SUB with borrow
    do_op(255, 255, 2'b00);   // ADD max: 510
    do_op(8'hF0, 8'h3C, 2'b10);  // AND
    do_op(8'hF0, 8'h3C, 2'b11);  // XOR

    // Random tests
    repeat (100) do_op($urandom, $urandom, $urandom);

    $display("==================================");
    $display("  DONE: PASS = %0d   FAIL = %0d", pass_cnt, fail_cnt);
    $display("==================================");
    $finish;
  end

endmodule
