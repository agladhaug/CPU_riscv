/*  branch_comp_tb.sv
    Authors: Xander, Andrea
    Date: 04/01/2026
    Description: Testbench for branch comparator. Tests equality,
    signed/unsigned less-than, boundaries, and edge cases.
*/

`timescale 1ns/1ns

module branch_comp_tb();

    // DUT signals
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    logic br_un;
    logic br_eq;
    logic br_lt;

    // Setup the branch comparator
    branch_comp dut (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .br_un(br_un),
        .br_eq(br_eq),
        .br_lt(br_lt)
    );

    // Test tracking
    integer num_pass = 0;
    integer num_fail = 0;

    task check(
        input string test_name,
        input logic got_eq,
        input logic exp_eq,
        input logic got_lt,
        input logic exp_lt
    );
        if (got_eq === exp_eq && got_lt === exp_lt) begin
            $display("  PASS: %s  br_eq = %0b br_lt = %0b", test_name, got_eq, got_lt);
            num_pass = num_pass + 1;
        end
        else begin
            $display("  FAIL: %s  br_eq = %0b(exp %0b) br_lt = %0b(exp %0b)", test_name, got_eq, exp_eq, got_lt, exp_lt);
            num_fail = num_fail + 1;
        end
    endtask

    initial begin
        `ifdef IVERILOG
            $dumpfile("branch_comp_tb.fst");
            $dumpvars(0, branch_comp_tb);
        `endif

        // TEST 1: Equal values
        // Should be br_eq = 1, br_lt = 0
        $display("\nTEST 1: Equal values");
        // Signed
        rs1_data = 32'd100; 
        rs2_data = 32'd100; 
        br_un = 1'b0; 
        #1;
        check("100 == 100", br_eq, 1'b1, br_lt, 1'b0);

        //Unsigned
        rs1_data = 32'd100; 
        rs2_data = 32'd100; 
        br_un = 1'b1; 
        #1;
        check("100 == 100", br_eq, 1'b1, br_lt, 1'b0);
        // Signed
        rs1_data = 32'd0; 
        rs2_data = 32'd0; 
        br_un = 1'b0; 
        #1;
        check("0 == 0", br_eq, 1'b1, br_lt, 1'b0);
        // Signed
        rs1_data = 32'hFFFF_FFFF; 
        rs2_data = 32'hFFFF_FFFF;
        br_un = 1'b0; 
        #1;
        check("-1 == -1", br_eq, 1'b1, br_lt, 1'b0);

        // TEST 2: Unsigned comparisons
        $display("\nTEST 2: Unsigned comparisons");

        rs1_data = 32'd5; 
        rs2_data = 32'd10; 
        br_un = 1'b1; 
        #1;
        check("5 < 10", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'd10; 
        rs2_data = 32'd5; 
        br_un = 1'b1; 
        #1;
        check("10 > 5", br_eq, 1'b0, br_lt, 1'b0);

        rs1_data = 32'd0; 
        rs2_data = 32'd1; 
        br_un = 1'b1; 
        #1;
        check("0 < 1", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'hFFFF_FFFF; 
        rs2_data = 32'd1;
        br_un = 1'b1; 
        #1;
        check("0xFFFFFFFF > 1", br_eq, 1'b0, br_lt, 1'b0);

        rs1_data = 32'd1; 
        rs2_data = 32'hFFFF_FFFF;
        br_un = 1'b1; 
        #1;
        check("1 < 0xFFFFFFFF", br_eq, 1'b0, br_lt, 1'b1);

        // TEST 3: Signed comparisons
        $display("\nTEST 3: Signed comparisons");

        rs1_data = 32'd5; 
        rs2_data = 32'd10; 
        br_un = 1'b0; 
        #1;
        check("5 < 10", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'd10; 
        rs2_data = 32'd5; 
        br_un = 1'b0; 
        #1;
        check("10 > 5", br_eq, 1'b0, br_lt, 1'b0);

        rs1_data = 32'hFFFF_FFFF; 
        rs2_data = 32'd1;
        br_un = 1'b0; 
        #1;
        check("-1 < 1", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'hFFFF_FFFB; 
        rs2_data = 32'hFFFF_FFFF;
        br_un = 1'b0; 
        #1;
        check("-5 < -1", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'hFFFF_FFFF; 
        rs2_data = 32'hFFFF_FFFB;
        br_un = 1'b0; 
        #1;
        check("-1 > -5", br_eq, 1'b0, br_lt, 1'b0);

        // TEST 4: Edge cases around zero
        $display("\nTEST 4: Edge cases around zero");

        rs1_data = 32'd0; 
        rs2_data = 32'd0; 
        br_un = 1'b0; 
        #1;
        check("0 == 0 Signed", br_eq, 1'b1, br_lt, 1'b0);

        rs1_data = 32'hFFFF_FFFF; 
        rs2_data = 32'd0;
        br_un = 1'b0; 
        #1;
        check("-1 < 0 Signed", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'd0; 
        rs2_data = 32'hFFFF_FFFF;
        br_un = 1'b0; 
        #1;
        check("0 > -1 Signed", br_eq, 1'b0, br_lt, 1'b0);

        rs1_data = 32'd0; 
        rs2_data = 32'hFFFF_FFFF;
        br_un = 1'b1; 
        #1;
        check("0 < 0xFFFFFFFF Unsigned", br_eq, 1'b0, br_lt, 1'b1);

        // TEST 5: Signed boundary
        $display("\nTEST 5: Signed boundary values");

        rs1_data = 32'h7FFF_FFFF; 
        rs2_data = 32'h8000_0000;
        br_un = 1'b0; 
        #1;
        check("MAX_POS > MIN_NEG Signed",br_eq, 1'b0, br_lt, 1'b0);

        rs1_data = 32'h8000_0000; 
        rs2_data = 32'h7FFF_FFFF;
        br_un = 1'b0;
        #1;
        check("MIN_NEG < MAX_POS Signed", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'h7FFF_FFFF; 
        rs2_data = 32'h8000_0000;
        br_un = 1'b1; 
        #1;
        check("0x7FFFFFFF < 0x80000000 Unsigned", br_eq, 1'b0, br_lt, 1'b1);

        rs1_data = 32'h8000_0000; rs2_data = 32'h7FFF_FFFF;
        br_un = 1'b1; #1;
        check("0x80000000 > 0x7FFFFFFF Unsigned", br_eq, 1'b0, br_lt, 1'b0);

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