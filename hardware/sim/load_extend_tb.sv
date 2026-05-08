/*  load_extend_tb.sv
    Authors: Xander, Andrea
    Date: 04/01/2026
    Description: Testbench for the load extend. Tests all five load
    types at every valid byte offset includes with sign extension of negative values.
*/

`timescale 1ns/1ns

module load_extend_tb();

    // DUT signals
    logic [31:0] mem_data;
    logic [1:0] byte_offset;
    logic [2:0] funct3;
    logic [31:0] load_out;

    // funct3 encodings
    localparam logic [2:0] FNC_LB = 3'b000;
    localparam logic [2:0] FNC_LH = 3'b001;
    localparam logic [2:0] FNC_LW = 3'b010;
    localparam logic [2:0] FNC_LBU = 3'b100;
    localparam logic [2:0] FNC_LHU = 3'b101;

    // Setup load extend
    load_extend dut (
        .mem_data(mem_data),
        .byte_offset(byte_offset),
        .funct3(funct3),
        .load_out(load_out)
    );

    // Test tracking
    integer num_pass = 0;
    integer num_fail = 0;

    task check(
        input string test_name,
        input [31:0] got,
        input [31:0] expected
    );
        if (got === expected) begin
            $display("  PASS: %s  got = 0x%08h", test_name, got);
            num_pass = num_pass + 1;
        end
        else begin
            $display("  FAIL: %s  got = 0x%08h expected = 0x%08h", test_name, got, expected);
            num_fail = num_fail + 1;
        end
    endtask

    initial begin
        `ifdef IVERILOG
            $dumpfile("load_extend_tb.fst");
            $dumpvars(0, load_extend_tb);
        `endif

        // looked up good word to test with for this
        // Reason: all four bytes of 0xDEADBEEF have bit 7 set, so all should sign-extend to 0xFFFFFFxx
        mem_data = 32'hDEAD_BEEF;

        // TEST 1: LB - load byte, sign-extend
        $display("\nTEST 1: LB - load byte, sign-extend");
        funct3 = FNC_LB;

        byte_offset = 2'b00; 
        #1;
        check("LB offset = 0 0xEF", load_out, 32'hFFFF_FFEF);

        byte_offset = 2'b01; 
        #1;
        check("LB offset = 1 0xBE", load_out, 32'hFFFF_FFBE);

        byte_offset = 2'b10; 
        #1;
        check("LB offse = 2 0xAD", load_out, 32'hFFFF_FFAD);

        byte_offset = 2'b11; 
        #1;
        check("LB offset = 3 0xDE", load_out, 32'hFFFF_FFDE);

        // TEST 2: LBU - load byte, zero-extend
        $display("\nTEST 2: LBU - load byte, zero-extend");
        funct3 = FNC_LBU;

        byte_offset = 2'b00; 
        #1;
        check("LBU offset = 0 0xEF", load_out, 32'h0000_00EF);

        byte_offset = 2'b01; 
        #1;
        check("LBU offset = 1 0xBE", load_out, 32'h0000_00BE);

        byte_offset = 2'b10; 
        #1;
        check("LBU offset = 2 0xAD", load_out, 32'h0000_00AD);

        byte_offset = 2'b11; 
        #1;
        check("LBU offset = 3 0xDE", load_out, 32'h0000_00DE);

        // TEST 3: LH - load halfword, sign-extend
        // Both half words have bit 15 set so will extend to 0xFFFFxxxx
        $display("\nTEST 3: LH - load halfword, sign-extend");
        funct3 = FNC_LH;

        byte_offset = 2'b00; 
        #1;
        check("LH offset = 0 0xBEEF", load_out, 32'hFFFF_BEEF);

        byte_offset = 2'b10; 
        #1;
        check("LH offset = 2 0xDEAD", load_out, 32'hFFFF_DEAD);

        // TEST 4: LHU - load halfword, zero-extend
        $display("\nTEST 4: LHU - load halfword, zero-extend");
        funct3 = FNC_LHU;

        byte_offset = 2'b00; 
        #1;
        check("LHU offset = 0 0xBEEF", load_out, 32'h0000_BEEF);

        byte_offset = 2'b10; 
        #1;
        check("LHU offset = 2 0xDEAD", load_out, 32'h0000_DEAD);

        // TEST 5: LW - load word, no extension
        // Full 32-bit passthrough
        $display("\nTEST 5: LW - load word");
        funct3 = FNC_LW;

        byte_offset = 2'b00; 
        #1;
        check("LW (full word)", load_out, 32'hDEAD_BEEF);

        // Now where bits to extend are pos
        // TEST 6: Positive bytes, bit 7 = 0
        // Looked up good word to use: 0102_7F40 all 4 bytes bits 7 are 0
        $display("\nTEST 6: Positive bytes no sign-extend");
        mem_data = 32'h0102_7F40;
        funct3 = FNC_LB;

        byte_offset = 2'b00; 
        #1;
        check("LB offset = 0 0x40", load_out, 32'h0000_0040);

        byte_offset = 2'b01; 
        #1;
        check("LB offset = 1 0x7F", load_out, 32'h0000_007F);

        byte_offset = 2'b10; 
        #1;
        check("LB offset = 2 0x02", load_out, 32'h0000_0002);

        byte_offset = 2'b11; 
        #1;
        check("LB offset = 3 0x01", load_out, 32'h0000_0001);

        // TEST 7: Positive halfwords, bit 15 = 0
        // both halves have bit 15 = 0
        $display("\nTEST 7: Positive halfwords no sign-extend");
        funct3 = FNC_LH;

        byte_offset = 2'b00; 
        #1;
        check("LH offset = 0 0x7F40", load_out, 32'h0000_7F40);

        byte_offset = 2'b10; 
        #1;
        check("LH offset = 2 (0x0102", load_out, 32'h0000_0102);

        // TEST 8: Boundary value — byte = 0x80 smallest negative signed byte
        $display("\nTEST 8: Boundary byte 0x80");
        mem_data = 32'h0000_0080;

        funct3 = FNC_LB; 
        byte_offset = 2'b00; 
        #1;
        check("LB 0x80 sign-extend", load_out, 32'hFFFF_FF80);

        funct3 = FNC_LBU; 
        byte_offset = 2'b00; 
        #1;
        check("LBU 0x80 zero-extend", load_out, 32'h0000_0080);

        // TEST 9: Boundary value — half = 0x8000 smallest negative signed halfword
        $display("\nTEST 9: Boundary halfword 0x8000");
        mem_data = 32'h0000_8000;

        funct3 = FNC_LH; 
        byte_offset = 2'b00; 
        #1;
        check("LH 0x8000 sign-extend", load_out, 32'hFFFF_8000);

        funct3 = FNC_LHU; 
        byte_offset = 2'b00; 
        #1;
        check("LHU 0x8000 zero-extend", load_out, 32'h0000_8000);

        // TEST 10: All zeros and all ones
        $display("\nTEST 10: All zeros and all ones");

        mem_data = 32'h0000_0000;
        funct3 = FNC_LB; 
        byte_offset = 2'b00; 
        #1;
        check("LB all zeros", load_out, 32'h0000_0000);

        mem_data = 32'hFFFF_FFFF;
        funct3 = FNC_LB; 
        byte_offset = 2'b00; 
        #1;
        check("LB all ones - 0xFF sign-extend", load_out, 32'hFFFF_FFFF);

        funct3 = FNC_LBU; 
        byte_offset = 2'b00; 
        #1;
        check("LBU all ones - 0xFF zero-extend", load_out, 32'h0000_00FF);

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