/*  control.sv
    Authors: Xander, Andrea
    Date: 04/01/2026
    Description: Testbench for the control unit. Verifies that each instruction
    type produces the correct control signals
*/

`timescale 1ns/1ns

module control_tb();

    // DUT signals
    logic [31:0] inst;
    logic reg_wen;
    logic br_un;
    logic a_sel;
    logic b_sel;
    logic [3:0] alu_sel;
    logic [1:0] mem_rw;
    logic [1:0] wb_sel;
    logic csr_wen;
    logic [1:0] ctrl_type;

    // Test tracking
    integer num_pass = 0;
    integer num_fail = 0;

    control dut (
        .inst(inst),
        .reg_wen(reg_wen),
        .br_un(br_un),
        .a_sel(a_sel),
        .b_sel(b_sel),
        .alu_sel(alu_sel),
        .mem_rw(mem_rw),
        .wb_sel(wb_sel),
        .csr_wen(csr_wen),
        .ctrl_type(ctrl_type)
    );

    task check(
        input string test_name,
        input exp_reg_wen,
        input exp_a_sel,
        input exp_b_sel,
        input [3:0] exp_alu_sel,
        input [1:0] exp_mem_rw,
        input [1:0] exp_wb_sel,
        input [1:0] exp_ctrl_type
    );
        logic pass;
        pass = (reg_wen === exp_reg_wen)
            && (a_sel === exp_a_sel)
            && (b_sel === exp_b_sel)
            && (alu_sel === exp_alu_sel)
            && (mem_rw === exp_mem_rw)
            && (wb_sel === exp_wb_sel)
            && (ctrl_type === exp_ctrl_type);

        if (pass) begin
            $display("PASS: %s", test_name);
            num_pass = num_pass + 1;
        end
        else begin
            $display("FAIL: %s", test_name);
            $display(" reg_wen = %b(exp %b) a_sel = %b(exp %b) b_sel = %b(exp %b)", reg_wen, exp_reg_wen, a_sel, exp_a_sel, b_sel, exp_b_sel);
            $display(" alu_sel = %04b(exp %04b) mem_rw = %02b(exp %02b)", alu_sel, exp_alu_sel, mem_rw, exp_mem_rw);
            $display(" wb_sel = %02b(exp %02b) ctrl_type = %02b(exp %02b)", wb_sel, exp_wb_sel, ctrl_type, exp_ctrl_type);
            num_fail = num_fail + 1;
        end
    endtask

    initial begin
        `ifdef IVERILOG
            $dumpfile("control_tb.fst");
            $dumpvars(0, control_tb);
        `endif

        // R-type: add x1, x2, x3
        // op=0110011, funct3=000, funct7=0000000
        // reg_wen=1, a_sel=0(rs1), b_sel=0(rs2), wb_sel=01(ALU)
        $display("\nR-type");
        inst = 32'b0000000_00011_00010_000_00001_0110011; 
        #1;
        check("add x1,x2,x3", 1'b1, 1'b0, 1'b0, 4'b0000, 2'b00, 2'b01, 2'b00);
 
        // sub x1, x2, x3
        // funct7=0100000 rs2=00011 rs1=00010 f3=000 rd=00001 op=0110011
        inst = 32'b0100000_00011_00010_000_00001_0110011; 
        #1;
        check("sub x1,x2,x3", 1'b1, 1'b0, 1'b0, 4'b1000, 2'b00, 2'b01, 2'b00);
 
        // sll x1, x2, x3
        // funct7=0000000 rs2=00011 rs1=00010 f3=001 rd=00001 op=0110011
        inst = 32'b0000000_00011_00010_001_00001_0110011; 
        #1;
        check("sll x1,x2,x3", 1'b1, 1'b0, 1'b0, 4'b0001, 2'b00, 2'b01, 2'b00);
 
        // slt x1, x2, x3
        // funct7=0000000 rs2=00011 rs1=00010 f3=010 rd=00001 op=0110011
        inst = 32'b0000000_00011_00010_010_00001_0110011; 
        #1;
        check("slt x1,x2,x3", 1'b1, 1'b0, 1'b0, 4'b0010, 2'b00, 2'b01, 2'b00);
 
        // sra x1, x2, x3
        // funct7=0100000 rs2=00011 rs1=00010 f3=101 rd=00001 op=0110011
        inst = 32'b0100000_00011_00010_101_00001_0110011; 
        #1;
        check("sra x1,x2,x3", 1'b1, 1'b0, 1'b0, 4'b1101, 2'b00, 2'b01, 2'b00);
 
        // and x1, x2, x3
        // funct7=0000000 rs2=00011 rs1=00010 f3=111 rd=00001 op=0110011
        inst = 32'b0000000_00011_00010_111_00001_0110011; 
        #1;
        check("and x1,x2,x3", 1'b1, 1'b0, 1'b0, 4'b0111, 2'b00, 2'b01, 2'b00);
 
        // I-type: reg_wen=1, a_sel=0(rs1), b_sel=1(imm), wb_sel=01
        $display("\nI-type");
 
        // addi x1, x2, -4
        // imm[11:0]=111111111100 rs1=00010 f3=000 rd=00001 op=0010011
        inst = 32'b111111111100_00010_000_00001_0010011; 
        #1;
        check("addi x1,x2,-4", 1'b1, 1'b0, 1'b1, 4'b0000, 2'b00, 2'b01, 2'b00);
 
        // xori x1, x2, 0xFF
        // imm=000011111111 rs1=00010 f3=100 rd=00001 op=0010011
        inst = 32'b000011111111_00010_100_00001_0010011; 
        #1;
        check("xori x1,x2,0xFF", 1'b1, 1'b0, 1'b1, 4'b0100, 2'b00, 2'b01, 2'b00);
 
        // srai x1, x2, 5
        // funct7=0100000 shamt=00101 rs1=00010 f3=101 rd=00001 op=0010011
        inst = 32'b0100000_00101_00010_101_00001_0010011; 
        #1;
        check("srai x1,x2,5", 1'b1, 1'b0, 1'b1, 4'b1101, 2'b00, 2'b01, 2'b00);

        // Load: reg_wen=1, a_sel=0, b_sel=1, alu=ADD, mem_rw=01, wb_sel=00
        $display("\nLoad");
 
        // lw x1, 8(x2)
        // imm=000000001000 rs1=00010 f3=010 rd=00001 op=0000011
        inst = 32'b000000001000_00010_010_00001_0000011; 
        #1;
        check("lw x1,8(x2)", 1'b1, 1'b0, 1'b1, 4'b0000, 2'b01, 2'b00, 2'b00);
 
        // lb x3, 0(x4)
        // imm=000000000000 rs1=00100 f3=000 rd=00011 op=0000011
        inst = 32'b000000000000_00100_000_00011_0000011; 
        #1;
        check("lb x3,0(x4)", 1'b1, 1'b0, 1'b1, 4'b0000, 2'b01, 2'b00, 2'b00);
 
        // Store: reg_wen=0, a_sel=0, b_sel=1, alu=ADD, mem_rw=10
        $display("\nStore");
 
        // sw x5, 8(x2)
        // imm[11:5]=0000000 rs2=00101 rs1=00010 f3=010 imm[4:0]=01000 op=0100011
        inst = 32'b0000000_00101_00010_010_01000_0100011; 
        #1;
        check("sw x5,8(x2)", 1'b0, 1'b0, 1'b1, 4'b0000, 2'b10, 2'b01, 2'b00);
 
        // sb x3, -4(x1)
        // imm[11:5]=1111111 rs2=00011 rs1=00001 f3=000 imm[4:0]=11100 op=0100011
        inst = 32'b1111111_00011_00001_000_11100_0100011; 
        #1;
        check("sb x3,-4(x1)", 1'b0, 1'b0, 1'b1, 4'b0000, 2'b10, 2'b01, 2'b00);
 
        // Branch: reg_wen=0, a_sel=1(PC), b_sel=1(imm), alu=ADD, ctrl_type=01
        $display("\nBranch");
 
        // beq x0, x0, +16
        // imm[12|10:5]=0_000000 rs2=00000 rs1=00000 f3=000 imm[4:1|11]=1000_0 op=1100011
        inst = 32'b0000000_00000_00000_000_10000_1100011; 
        #1;
        check("beq x0,x0,+16", 1'b0, 1'b1, 1'b1, 4'b0000, 2'b00, 2'b01, 2'b01);
        if (br_un === 1'b0) begin
            $display("PASS: beq sets br_un = 0, signed");
            num_pass = num_pass + 1;
        end
        else begin
            $display("FAIL: beq br_un = %b (exp 0)", br_un);
            num_fail = num_fail + 1;
        end
 
        // bltu x1, x2, +8
        // imm[12|10:5]=0_000000 rs2=00010 rs1=00001 f3=110 imm[4:1|11]=0100_0 op=1100011
        inst = 32'b0000000_00010_00001_110_01000_1100011; 
        #1;
        check("bltu x1,x2,+8", 1'b0, 1'b1, 1'b1, 4'b0000, 2'b00, 2'b01, 2'b01);
        if (br_un === 1'b1) begin
            $display("PASS: bltu sets br_un = 1 unsigned)");
            num_pass = num_pass + 1;
        end
        else begin
            $display("FAIL: bltu br_un = %b (exp 1)", br_un);
            num_fail = num_fail + 1;
        end
 
        // bgeu x1, x2, +8
        // f3=111 br_un should also be 1
        inst = 32'b0000000_00010_00001_111_01000_1100011; 
        #1;
        check("bgeu x1,x2,+8", 1'b0, 1'b1, 1'b1, 4'b0000, 2'b00, 2'b01, 2'b01);
        if (br_un === 1'b1) begin
            $display("PASS: bgeu sets br_un = 1 unsigned");
            num_pass = num_pass + 1;
        end
        else begin
            $display("  FAIL: bgeu br_un = %b (exp 1)", br_un);
            num_fail = num_fail + 1;
        end
 
        // JAL: reg_wen=1, a_sel=1(PC), b_sel=1(imm), wb_sel=10(PC+4), ctrl_type=10
        $display("\nJAL");
 
        // jal x1, +32
        // imm[20|10:1|11|19:12] = 0_0000010000_0_00000000 rd=00001 op=1101111
        inst = 32'b00000000001000000000_00001_1101111; 
        #1;
        check("jal x1,+32", 1'b1, 1'b1, 1'b1, 4'b0000, 2'b00, 2'b10, 2'b10);
 
        // JALR: reg_wen=1, a_sel=0(rs1), b_sel=1(imm), wb_sel=10(PC+4), ctrl_type=11
        $display("\nJALR");
 
        // jalr x1, x2, 0
        // imm=000000000000 rs1=00010 f3=000 rd=00001 op=1100111
        inst = 32'b000000000000_00010_000_00001_1100111; 
        #1;
        check("jalr x1,x2,0", 1'b1, 1'b0, 1'b1, 4'b0000, 2'b00, 2'b10, 2'b11);
 
        // LUI: reg_wen=1, b_sel=1(imm), alu=ADD, wb_sel=01(ALU)
        $display("\nLUI");
 
        // lui x1, 0x12345
        // imm[31:12]=00010010001101000101 rd=00001 op=0110111
        inst = 32'b00010010001101000101_00001_0110111; 
        #1;
        check("lui x1,0x12345", 1'b1, 1'b0, 1'b1, 4'b0000, 2'b00, 2'b01, 2'b00);
 
        // AUIPC: reg_wen=1, a_sel=1(PC), b_sel=1(imm), wb_sel=01(ALU)
        $display("\nAUIPC");
 
        // auipc x1, 0x12345
        // imm[31:12]=00010010001101000101 rd=00001 op=0010111
        inst = 32'b00010010001101000101_00001_0010111; #1;
        check("auipc x1,0x12345", 1'b1, 1'b1, 1'b1, 4'b0000, 2'b00, 2'b01, 2'b00);
 
        // CSR: reg_wen=1, csr_wen=1, wb_sel=11(CSR)
        $display("\nCSR");
 
        // csrrw x1, 0x51E, x2
        // csr=010100011110 rs1=00010 f3=001 rd=00001 op=1110011
        inst = 32'b010100011110_00010_001_00001_1110011; 
        #1;
        if (csr_wen === 1'b1 && wb_sel === 2'b11 && reg_wen === 1'b1) begin
            $display("PASS: csrrw: csr_wen = 1, wb_sel = 11, reg_wen = 1");
            num_pass = num_pass + 1;
        end
        else begin
            $display("FAIL: csrrw: csr_wen = %b wb_sel = %02b reg_wen = %b", csr_wen, wb_sel, reg_wen);
            num_fail = num_fail + 1;
        end
 
        // csrrsi x1, 0x51E, uimm=5
        // csr=010100011110 uimm=00101 f3=110 rd=00001 op=1110011
        inst = 32'b010100011110_00101_110_00001_1110011; 
        #1;
        if (csr_wen === 1'b1 && wb_sel === 2'b11 && reg_wen === 1'b1) begin
            $display("PASS: csrrsi: csr_wen = 1, wb_sel = 11, reg_wen = 1");
            num_pass = num_pass + 1;
        end
        else begin
            $display("FAIL: csrrsi: csr_wen = %b wb_sel = %02b reg_wen = %b", csr_wen, wb_sel, reg_wen);
            num_fail = num_fail + 1;
        end

        // NOP: addi x0, x0, 0
        $display("\nNOP");
 
        // addi x0, x0, 0
        // imm=000000000000 rs1=00000 f3=000 rd=00000 op=0010011
        inst = 32'b000000000000_00000_000_00000_0010011; #1;
        check("nop (addi x0,x0,0)", 1'b1, 1'b0, 1'b1, 4'b0000, 2'b00, 2'b01, 2'b00);
 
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