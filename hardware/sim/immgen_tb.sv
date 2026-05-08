`timescale 1ns/1ns
`include "mem_path.vh"
// TODO: Make immgen testbench, we want to assure us that we are poroperly extracting 
// desired immgen

// Test case where the opcode doesnt match any
// when opcode matches each of them

// This is a combinational DUT

module immgen_tb();
    reg clk, rst;
    parameter CPU_CLOCK_PERIOD = 20;
    parameter CPU_CLOCK_FREQ   = 1_000_000_000 / CPU_CLOCK_PERIOD;
    localparam TIMEOUT_CYCLE = 1000;

    initial clk = 0;
    always #(CPU_CLOCK_PERIOD/2) clk = ~clk;
    
    logic [31:0] inst;
    logic [31:0] imm;
    // This will hold the value for the desired answer
    logic [31:0] answer;

    // cycle counter  
    reg [31:0] cycle;
    always @(posedge clk) begin
        if (rst === 1)
            cycle <= 0;
        else
            cycle <= cycle + 1;
    end

    immgen # (
    ) immgen
    (
        .inst(inst),
        .imm(imm)
    );

    task check_imm (input [31:0] instr,
                    input [31:0] expected,
                    input [127:0] test_name);
        begin
            inst  = instr;
            answer  = expected;

            #1;

            if (imm == answer)
                $display("PASS %s: isa_in=%h, imm=%h", test_name, inst, imm);
            else 
                $display("FAIL %s: isa_in=%h, got=%h, expected=%h", test_name, inst, imm, answer);
        end
    endtask

    initial begin
        `ifndef IVERILOG
            $vcdpluson;
        `endif
        `ifdef IVERILOG
            $dumpfile("_tb.fst");
            $dumpvars(0, immgen_tb);
        `endif

        rst = 1;

        // Default set isa in as R-type
        inst = 0;
        answer = 0;

        repeat(5) @(posedge clk);
        @(negedge clk);
            rst = 0;
        repeat (10) @(posedge clk);

        check_imm(32'h00000033, 32'h00000000, "R-type add");
        check_imm(32'hFFC10093, 32'hFFFFFFFC, "I-type addi -4");
        check_imm(32'h0051A423, 32'h00000008, "S-type sw offset 8");
        check_imm(32'h00000863, 32'h00000010, "B-type beq offset 16");
        check_imm(32'h123450B7, 32'h12345000, "U-type lui");
        check_imm(32'h020000EF, 32'h00000020, "J-type jal offset 32");
        check_imm(32'h51E2_D0F3, 32'h0000_0005, "CSR uimm = 5");
        check_imm(32'hFFFFFFFF, 32'h00000000, "Invalid opcode");

        $finish;
    end

endmodule
