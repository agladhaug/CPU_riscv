`timescale 1ns/1ns
`include "mem_path.vh"

module asm_tb();
  reg clk, rst;
  parameter CPU_CLOCK_PERIOD = 20;
  parameter CPU_CLOCK_FREQ   = 1_000_000_000 / CPU_CLOCK_PERIOD;

  initial clk = 0;
  always #(CPU_CLOCK_PERIOD/2) clk = ~clk;
  
  reg bp_enable = 1'b0;

  cpu # (
    .CPU_CLOCK_FREQ(CPU_CLOCK_FREQ)
  ) cpu (
    .clk(clk),
    .rst(rst),
    .system_clk(clk),
    .serial_in(1'b1),
    .serial_out(),
    .errors()
  );

  // A task to check if the value contained in a register equals an expected value
  task check_reg;
    input [4:0] reg_number;
    input [31:0] expected_value;
    input [10:0] test_num;
    if (expected_value !== `RF_PATH.mem[reg_number]) begin
      $display("FAIL - test %d, got: %d, expected: %d for reg %d",
               test_num, `RF_PATH.mem[reg_number], expected_value, reg_number);
      $finish();
    end
    else begin
      $display("PASS - test %d, got: %d for reg %d", test_num, expected_value, reg_number);
    end
  endtask

  // A task that runs the simulation until a register contains some value
  task wait_for_reg_to_equal;
    input [4:0] reg_number;
    input [31:0] expected_value;
    while (`RF_PATH.mem[reg_number] !== expected_value)
      @(posedge clk);
  endtask

  initial begin
    $readmemh("../../software/asm/asm.hex", `BIOS_PATH.mem, 0, 4095);

    `ifndef IVERILOG
        $vcdpluson;
    `endif
    `ifdef IVERILOG
        $dumpfile("asm_tb.fst");
        $dumpvars(0, asm_tb);
    `endif
    rst = 0;

    // Reset the CPU
    rst = 1;
    repeat (10) @(posedge clk);             // Hold reset for 10 cycles
    @(negedge clk);
    rst = 0;

    // Your processor should begin executing the code in /software/asm/start.s

    // R-type
    // Test ADD
    wait_for_reg_to_equal(20, 32'd1);       // Run the simulation until the flag is set to 1
    check_reg(1, 32'd300, 1);               // Verify that x1 contains 300

    // Test SUB: x1 = 200 - 75 = 125
    wait_for_reg_to_equal(20, 32'd2);
    check_reg(1, 32'd125, 2);

    // Test AND: x1 = 0xFF & 0x0F = 0x0F
    wait_for_reg_to_equal(20, 32'd3);
    check_reg(1, 32'h0F, 3);

    // Test OR: x1 = 0xF0 | 0x0F = 0xFF
    wait_for_reg_to_equal(20, 32'd4);
    check_reg(1, 32'hFF, 4);
 
    // Test XOR: x1 = 0xFF ^ 0x0F = 0xF0
    wait_for_reg_to_equal(20, 32'd5);
    check_reg(1, 32'hF0, 5);
 
    // Test SLL: x1 = 1 << 4 = 16
    wait_for_reg_to_equal(20, 32'd6);
    check_reg(1, 32'd16, 6);
 
    // Test SRL: x1 = 32 >> 3 = 4
    wait_for_reg_to_equal(20, 32'd7);
    check_reg(1, 32'd4, 7);
 
    // Test SRA: x1 = 32 >>> 3 = 4
    wait_for_reg_to_equal(20, 32'd8);
    check_reg(1, 32'd4, 8);
 
    // Test SLT true: x1 = (5 < 10) = 1
    wait_for_reg_to_equal(20, 32'd9);
    check_reg(1, 32'd1, 9);
 
    // Test SLT false: x1 = (10 < 5) = 0
    wait_for_reg_to_equal(20, 32'd10);
    check_reg(1, 32'd0, 10);
 
    // Test SLTU: x1 = (5 <u 10) = 1
    wait_for_reg_to_equal(20, 32'd11);
    check_reg(1, 32'd1, 11);

    // ── I-Type ──
 
    // Test ADDI: x1 = 100 + 50 = 150
    wait_for_reg_to_equal(20, 32'd12);
    check_reg(1, 32'd150, 12);
 
    // Test ANDI: x1 = 0xFF & 0x0F = 0x0F
    wait_for_reg_to_equal(20, 32'd13);
    check_reg(1, 32'h0F, 13);
 
    // Test ORI: x1 = 0xF0 | 0x0F = 0xFF
    wait_for_reg_to_equal(20, 32'd14);
    check_reg(1, 32'hFF, 14);
 
    // Test XORI: x1 = 0xFF ^ 0x0F = 0xF0
    wait_for_reg_to_equal(20, 32'd15);
    check_reg(1, 32'hF0, 15);
 
    // Test SLTI true: x1 = (5 < 10) = 1
    wait_for_reg_to_equal(20, 32'd16);
    check_reg(1, 32'd1, 16);
 
    // Test SLLI: x1 = 1 << 4 = 16
    wait_for_reg_to_equal(20, 32'd17);
    check_reg(1, 32'd16, 17);
 
    // Test SRLI: x1 = 32 >> 3 = 4
    wait_for_reg_to_equal(20, 32'd18);
    check_reg(1, 32'd4, 18);
 
    // Test SRAI: x1 = 32 >>> 3 = 4
    wait_for_reg_to_equal(20, 32'd19);
    check_reg(1, 32'd4, 19);
 
    // ── U-Type ──
 
    // Test LUI: x1 = 0x12345000
    wait_for_reg_to_equal(20, 32'd20);
    check_reg(1, 32'h12345000, 20);
 
    // Test AUIPC: just check it ran
    wait_for_reg_to_equal(20, 32'd21);
    $display("PASS - test 21, AUIPC executed");
 
    // Branch
    // Test BEQ
    wait_for_reg_to_equal(20, 32'd2);       // Run the simulation until the flag is set to 2
    check_reg(1, 32'd500, 2);               // Verify that x1 contains 500
    check_reg(2, 32'd100, 3);               // Verify that x2 contains 100

    // Test BNE not taken: x1 = 99
    wait_for_reg_to_equal(20, 32'd23);
    check_reg(1, 32'd99, 24);
 
    // Test BLT taken: x1 = 0, x2 = 77
    wait_for_reg_to_equal(20, 32'd24);
    check_reg(1, 32'd0, 25);
    check_reg(2, 32'd77, 26);
 
    // Test BGE not taken: x1 = 55
    wait_for_reg_to_equal(20, 32'd25);
    check_reg(1, 32'd55, 27);
 
    // Jump
 
    // Test JAL: x2 = 77 (not 999)
    wait_for_reg_to_equal(20, 32'd26);
    check_reg(2, 32'd77, 28);
 
    // Test JALR: x2 = 33 (not 888)
    wait_for_reg_to_equal(20, 32'd27);
    check_reg(2, 32'd33, 29);
 
    // Memory
 
    // Test SW/LW: x1 = 12345
    wait_for_reg_to_equal(20, 32'd28);
    check_reg(1, 32'd12345, 30);
 
    // Test SB/LB sign-extend: x1 = 0xFFFFFF80
    wait_for_reg_to_equal(20, 32'd29);
    check_reg(1, 32'hFFFFFF80, 31);
 
    // Test SB/LBU zero-extend: x1 = 0x80
    wait_for_reg_to_equal(20, 32'd30);
    check_reg(1, 32'h00000080, 32);
 
    // Test SH/LH sign-extend: x1 = 0xFFFF8000
    wait_for_reg_to_equal(20, 32'd31);
    check_reg(1, 32'hFFFF8000, 33);
 
    // Test SH/LHU zero-extend: x1 = 0x8000
    wait_for_reg_to_equal(20, 32'd32);
    check_reg(1, 32'h00008000, 34);
 
    //Hazards
    // ALU -> ALU forwarding: x1 = 60, x2 = 65
    wait_for_reg_to_equal(20, 32'd33);
    check_reg(1, 32'd60, 35);
    check_reg(2, 32'd65, 36);
 
    // ALU->ALU x1 = 4
    wait_for_reg_to_equal(20, 32'd34);
    check_reg(1, 32'd4, 37);
 
    // MEM -> ALU forwarding: x1 = 100, x2 = 105
    wait_for_reg_to_equal(20, 32'd35);
    check_reg(1, 32'd100, 38);
    check_reg(2, 32'd105, 39);
 
    // ALU -> MEM forwarding: x1 = 50, x2 = 50
    wait_for_reg_to_equal(20, 32'd36);
    check_reg(1, 32'd50, 40);
    check_reg(2, 32'd50, 41);

    $display("ALL ASSEMBLY TESTS PASSED!");
    $finish();
  end

  initial begin
    repeat (5000) @(posedge clk);
    $display("Failed: timing out");
    $fatal();
  end
endmodule
