// =============================================================
// alu.sv  -  8-bit ALU with 1-cycle latency (the DUT)
// =============================================================
`timescale 1ns/1ps

module alu (
  input  logic       clk,
  input  logic       rst_n,      // active-low reset
  input  logic       in_valid,   // 1 = new operation on a, b, op
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  logic [1:0] op,         // 00 ADD, 01 SUB, 10 AND, 11 XOR
  output logic [8:0] result,     // 9 bits: bit 8 = carry / borrow
  output logic       out_valid   // 1 = result is valid
);

  localparam logic [1:0] OP_ADD = 2'b00;
  localparam logic [1:0] OP_SUB = 2'b01;
  localparam logic [1:0] OP_AND = 2'b10;
  localparam logic [1:0] OP_XOR = 2'b11;

  logic [8:0] alu_out;

  // Combinational part: compute the result
  always_comb begin
    case (op)
      OP_ADD:  alu_out = {1'b0, a} + {1'b0, b};
      OP_SUB:  alu_out = {1'b0, a} - {1'b0, b};
      OP_AND:  alu_out = {1'b0, a & b};
      OP_XOR:  alu_out = {1'b0, a ^ b};
      default: alu_out = '0;
    endcase
  end

  // Sequential part: register the outputs (1-cycle latency)
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      result    <= '0;
      out_valid <= 1'b0;
    end else begin
      out_valid <= in_valid;
      if (in_valid)
        result <= alu_out;
    end
  end

endmodule
