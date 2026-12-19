# 8-bit ALU — UVM Verification Environment

A complete UVM 1.1d verification environment for an 8-bit ALU with 1-cycle latency, built from scratch in SystemVerilog and run on Siemens QuestaSim.

## DUT

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk`, `rst_n` | in | 1 | Clock, active-low async reset |
| `in_valid` | in | 1 | New operation on `a`, `b`, `op` |
| `a`, `b` | in | 8 | Operands |
| `op` | in | 2 | `00` ADD, `01` SUB, `10` AND, `11` XOR |
| `result` | out | 9 | Result (bit 8 = carry / borrow) |
| `out_valid` | out | 1 | `result` is valid (1 cycle after `in_valid`) |

## Testbench Architecture

```
uvm_test_top (alu_random_test / alu_corner_test)
└── env
    ├── in_agent  (ACTIVE)  : sequencer, driver, input monitor
    ├── out_agent (PASSIVE) : output monitor
    ├── sb  : scoreboard (reference model + expected queue)
    └── cov : functional coverage (uvm_subscriber)
```

- **Driver** uses `try_next_item` to drive back-to-back transactions (one per clock) and idle cycles when no item is available.
- **Clocking blocks** in the interface avoid testbench/DUT race conditions.
- **Scoreboard** computes expected results from the spec with an independent reference model, uses a queue to handle DUT latency, and reports three bug classes: wrong result, unexpected output, and missing output (`check_phase`).
- **Functional coverage** on all ops, operand corner values (0, 255) and ranges, with `op × a` and `op × b` crosses.
- **Constrained-random stimulus** with `dist` constraints to bias operands toward corner values.

## Tests

| Test | Stimulus | Result |
|---|---|---|
| `alu_random_test` | 300 constrained-random back-to-back operations | 300 matches, 0 errors, 100% functional coverage |
| `alu_corner_test` | 144 directed operations: every op × every pair of {0x00, 0x01, 0x7F, 0x80, 0xFE, 0xFF} | 144 matches, 0 errors, 100% functional coverage |

## How to Run (QuestaSim)

From the `sim` folder:

```tcl
do run.do
```

To run another test, change `set TEST alu_random_test` in `run.do`, or run directly:

```tcl
vsim -voptargs=+acc work.tb_top +UVM_TESTNAME=alu_corner_test
```

## Plain Testbench vs. UVM

`tb_plain/alu_tb.sv` is a traditional SystemVerilog testbench for comparison. It works, but it mixes stimulus and checking in one task, needs two cycles per operation (so it never tests back-to-back traffic), and has no coverage. The UVM environment separates these concerns into reusable components.

## Debugging Note

The first UVM run reported one expected result that never came out of the DUT. The simulation ended at `x.050 ns`, which didn't match the 10 ns clock. This showed that a `set_drain_time(this, 50ns)` call was being interpreted as 50 ps: the precompiled UVM library used a different timescale than the testbench package. The DUT was correct. The test was ending before the last outputs were checked. The fix was an explicit `#100ns` delay in the test before dropping the objection.

## Tools

SystemVerilog, UVM 1.1d, Siemens QuestaSim 2021.1
