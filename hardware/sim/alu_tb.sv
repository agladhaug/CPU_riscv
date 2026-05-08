/*  alu_tb.sv
    Authors: Xander, Andrea
    Date: 04/01/2026
    Description: Testbench for ALU. Tests all 10 operations with the
    4-bit alu_sel = {inst[30], funct3}
*/

`timescale 1ns/1ns

module alu_tb();

    // DUT signals
    logic [31:0] A;
    logic [31:0] B;
    logic [3:0]  alu_sel;
    logic [31:0] alu_out;

    // ALU operation encodings: {inst[30], funct3}
    localparam [3:0] ALU_ADD = 4'b0000;
    localparam [3:0] ALU_SUB = 4'b1000;
    localparam [3:0] ALU_SLL = 4'b0001;
    localparam [3:0] ALU_SLT = 4'b0010;
    localparam [3:0] ALU_SLTU = 4'b0011;
    localparam [3:0] ALU_XOR = 4'b0100;
    localparam [3:0] ALU_SRL = 4'b0101;
    localparam [3:0] ALU_SRA = 4'b1101;
    localparam [3:0] ALU_OR = 4'b0110;
    localparam [3:0] ALU_AND = 4'b0111;

    // Test tracking
    integer num_pass = 0;
    integer num_fail = 0;

    // Setup ALU
    alu dut (
        .A(A),
        .B(B),
        .alu_sel(alu_sel),
        .alu_out(alu_out)
    );

    task check(
        input string test_name,
        input [31:0] a_in,
        input [31:0] b_in,
        input [3:0] sel,
        input [31:0] expected
    );
        begin
            A = a_in;
            B = b_in;
            alu_sel = sel;
            #1;
            if (alu_out === expected) begin
                $display("  PASS: %s  A = 0x%08h B = 0x%08h out = 0x%08h", test_name, A, B, alu_out);
                num_pass = num_pass + 1;
            end
            else begin
                $display("  FAIL: %s  A = 0x%08h B = 0x%08h got=0x%08h exp = 0x%08h", test_name, A, B, alu_out, expected);
                num_fail = num_fail + 1;
            end
        end
    endtask

    initial begin
        `ifdef IVERILOG
            $dumpfile("alu_tb.fst");
            $dumpvars(0, alu_tb);
        `endif

        A = 32'd0;
        B = 32'd0;
        alu_sel = 4'd0;

        // ADD
        $display("\nADD");
        check("12 + 7", 32'd12, 32'd7, ALU_ADD, 32'd19);
        check("0 + 0", 32'd0, 32'd0, ALU_ADD, 32'd0);
        check("-1 + 1", 32'hFFFF_FFFF, 32'd1, ALU_ADD, 32'd0);
        check("overflow", 32'h7FFF_FFFF, 32'd1, ALU_ADD, 32'h8000_0000);

        // SUB
        $display("\nSUB");
        check("12 - 7", 32'd12, 32'd7, ALU_SUB, 32'd5);
        check("0 - 1", 32'd0, 32'd1, ALU_SUB, 32'hFFFF_FFFF);
        check("1 - 1", 32'd1, 32'd1, ALU_SUB, 32'd0);

        // SLL
        $display("\nSLL");
        check("1 << 4", 32'd1, 32'd4, ALU_SLL, 32'd16);
        check("0x9 << 3", 32'h0000_0009, 32'd3, ALU_SLL, 32'h0000_0048);
        check("1 << 31", 32'd1, 32'd31, ALU_SLL, 32'h8000_0000);
        check("1 << 0", 32'd1, 32'd0, ALU_SLL, 32'd1);

        // SRL
        $display("\nSRL");
        check("16 >> 2", 32'd16, 32'd2, ALU_SRL, 32'd4);
        check("0x80000000>>1", 32'h8000_0000, 32'd1, ALU_SRL, 32'h4000_0000);
        check("0xFFFFFFFF>>4", 32'hFFFF_FFFF, 32'd4, ALU_SRL, 32'h0FFF_FFFF);

        // SRA
        $display("\nSRA");
        check("-1 >>> 4", 32'hFFFF_FFFF, 32'd4, ALU_SRA, 32'hFFFF_FFFF);
        check("0x80000000>>>1",32'h8000_0000, 32'd1, ALU_SRA, 32'hC000_0000);
        check("16 >>> 2", 32'd16, 32'd2, ALU_SRA, 32'd4);

        // SLT
        $display("\nSLT");
        check("7 < 12", 32'd7, 32'd12, ALU_SLT, 32'd1);
        check("12 < 7", 32'd12, 32'd7, ALU_SLT, 32'd0);
        check("-1 < 1", 32'hFFFF_FFFF, 32'd1, ALU_SLT, 32'd1);
        check("1 < -1", 32'd1, 32'hFFFF_FFFF, ALU_SLT, 32'd0);
        check("equal", 32'd5, 32'd5, ALU_SLT, 32'd0);

        // SLTU
        $display("\nSLTU");
        check("7 < 12", 32'd7, 32'd12, ALU_SLTU, 32'd1);
        check("0xFFFFFFFF < 1", 32'hFFFF_FFFF, 32'd1, ALU_SLTU, 32'd0);
        check("1 < 0xFFFFFFFF", 32'd1, 32'hFFFF_FFFF, ALU_SLTU, 32'd1);

        // XOR
        $display("\nXOR");
        check("0xFF ^ 0x0F", 32'h0000_00FF, 32'h0000_000F, ALU_XOR, 32'h0000_00F0);
        check("same", 32'h1234_5678, 32'h1234_5678, ALU_XOR, 32'h0000_0000);

        // OR
        $display("\nOR");
        check("0xF0 | 0x0F", 32'h0000_00F0, 32'h0000_000F, ALU_OR, 32'h0000_00FF);
        check("0 | 0", 32'd0, 32'd0, ALU_OR, 32'd0);

        // AND
        $display("\nAND");
        check("0xFF & 0x0F", 32'h0000_00FF, 32'h0000_000F, ALU_AND, 32'h0000_000F);
        check("0xFFFF & 0", 32'h0000_FFFF, 32'd0, ALU_AND, 32'd0);

        // Results
        $display("\n==========================================");
        $display("Results: %0d passed, %0d failed", num_pass, num_fail);
        if (num_fail == 0) begin
            $display("ALL TESTS PASSED");
        end
        else begin
            $display("SOME TESTS FAILED");
        end
        $finish();
    end

endmodule