/*  reg_file_tb.sv
    Authors: Xander, Andrea
    Date: 03/31/2026
    Description: Testbench for Regfile. Tests x0 stays 0,
    write and reads according to async or sync respectively, write enable,
    and updating registers.
*/
`timescale 1ns/1ns

module reg_file_tb();
    // Clock generation
    // Need clock for the synchronous write port
    // The clock period is arbitrary for the simulation — 20ns = 50MHz.
    parameter CPU_CLOCK_PERIOD = 20;
    logic clk;
    initial clk = 0;
    always #(CPU_CLOCK_PERIOD/2) clk = ~clk;

    // DUT signals

    // write enable
    logic we;              
    // read addresses rs1, rs2
    logic [4:0] ra1, ra2;  
    // write address rd
    logic [4:0] wa;       
    // write data 
    logic [31:0] wd;       
    // read data outputs
    logic [31:0] rd1, rd2; 

    // the register file
    reg_file dut (
        .clk(clk),
        .we(we),
        .ra1(ra1),
        .ra2(ra2),
        .wa(wa),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    // Test tracking
    integer num_pass = 0;
    integer num_fail = 0;

    task check(input string test_name, input [31:0] got, input [31:0] expected);
        if (got === expected) begin
            $display("  PASS: %s — got 0x%08h", test_name, got);
            num_pass = num_pass + 1;
        end else begin
            $display("  FAIL: %s — got 0x%08h, expected 0x%08h", test_name, got, expected);
            num_fail = num_fail + 1;
        end
    endtask

    initial begin
        `ifdef IVERILOG
            $dumpfile("reg_file_tb.fst");
            $dumpvars(0, reg_file_tb);
        `endif

        // Initialize all inputs
        we = 0;
        ra1 = 0;
        ra2 = 0;
        wa = 0;
        wd = 0;

        repeat (3) @(posedge clk);

        // TEST 1: x0 always reads as zero
        $display("\nTEST 1: x0 reads as zero");
        ra1 = 5'd0;
        ra2 = 5'd0;
        #1; 
        check("x0 on port 1", rd1, 32'd0);
        check("x0 on port 2", rd2, 32'd0);

        // TEST 2: Write to x0 should be ignored
        $display("\nTEST 2: Write to x0 is ignored");
        @(negedge clk); 
        wa = 5'd0;
        wd = 32'h1234_5678;
        @(posedge clk);
        #1;
        we = 0;
        ra1 = 5'd0;
        #1;
        check("x0 after write attempt", rd1, 32'd0);

        // TEST 3: write and read
        // Write 0x12345678 to x1, then read it back from both ports
        $display("\nTEST 3: Write x1 and read back");
        @(negedge clk);
        we = 1;
        wa = 5'd1;
        wd = 32'h1234_5678;
        @(posedge clk);
        #1;
        we = 0;
        ra1 = 5'd1;
        ra2 = 5'd1;
        #1;
        check("x1 on port 1", rd1, 32'h1234_5678);
        check("x1 on port 2", rd2, 32'h1234_5678);

        // TEST 4: Write enable must be high to write
        $display("\nTEST 4: we = 0 prevents write");
        @(negedge clk);
        we = 0; 
        wa = 5'd1;
        wd = 32'hFFFF_FFFF; 
        @(posedge clk);
        #1;
        ra1 = 5'd1;
        #1;
        check("x1 unchanged when we = 0", rd1, 32'h1234_5678);

        // TEST 5: Read two different registers simultaneously
        $display("\nTEST 5: Two simultaneous reads");
        // Write x2
        @(negedge clk);
        we = 1; 
        wa = 5'd2; 
        wd = 32'hAAAA_AAAA;
        @(posedge clk); #1;
        // Write x3
        @(negedge clk);
        we = 1; 
        wa = 5'd3; 
        wd = 32'hBBBB_BBBB;
        @(posedge clk); #1;
        // Read both
        we = 0;
        ra1 = 5'd2;
        ra2 = 5'd3;
        #1;
        check("x2 on port 1", rd1, 32'hAAAA_AAAA);
        check("x3 on port 2", rd2, 32'hBBBB_BBBB);

        // TEST 6: Write all registers, read all back
        // Write a unique value to every register (x1-x31), then verify
        $display("\nTEST 6: Write all registers x1-x31");
        for (int i = 0; i < 32; i++) begin
            @(negedge clk);
            we = 1;
            wa = i[4:0];
            wd = 32'h100 * i;
            @(posedge clk); 
            #1;
        end
        we = 0;

        // Now read them all back
        for (int i = 0; i < 32; i++) begin
            ra1 = i[4:0];
            #1;
            if (i == 0)
                check($sformatf("x%0d readback", i), rd1, 32'd0);
            else
                check($sformatf("x%0d readback", i), rd1, 32'h100 * i);
        end

        // TEST 7: Update a register
        $display("\nTEST 7: Update x1");
        @(negedge clk);
        we = 1; wa = 5'd1; wd = 32'h1288_1288;
        @(posedge clk); 
        #1;
        we = 0;
        ra1 = 5'd1;
        #1;
        check("x1 overwritten", rd1, 32'h1288_1288);
        // check x2 wasn't affected
        ra1 = 5'd2;
        #1;
        check("x2 unaffected", rd1, 32'h200);

        // TEST 8: Asynchronous read check
        $display("\nTEST 8: Async read — output changes without clock");
        ra1 = 5'd1; 
        #1;
        check("async read x1", rd1, 32'h1288_1288);
        ra1 = 5'd3; 
        #1; 
        check("async read x3", rd1, 32'h300);
        ra1 = 5'd0; 
        #1;
        check("async read x0", rd1, 32'd0);

        // RESULTS
        repeat (3) @(posedge clk);
        $display("\n===============================");
        $display("Results: %0d passed, %0d failed", num_pass, num_fail);
        if (num_fail == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");
        $finish();
    end

    // Timeout safety net
    initial begin
        repeat (500) @(posedge clk);
        $display("TIMEOUT");
        $fatal();
    end

endmodule