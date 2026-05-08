/*  control.sv
    Authors: Xander, Andrea
    Date: 04/01/2026
    Description: Instruction decoder, control unit for the 3-stage RISC-V pipeline. 
    Takes the 32-bit instruction, producing all control signals needed by datapath
*/

`include "opcode.vh"

module control (
    input logic [31:0] inst,

    // Regfile
    // reg_wen = 1, write result to rd at end of WB
    //Set for R-type, I-type, loads, LUI, AUIPC, JAL, JALR, CSR
    output logic reg_wen,

    // Branch comparator
    // br_un: 1 = unsigned, 0 = signed
    output logic br_un,

    // ALU input a_sel
    // 1'b0 = rs1 data
    // 1'b1 = PC
    output logic a_sel,

    // ALU input b_sel
    // 1'b0 = rs2 data
    // 1'b1 = immediate
    output logic b_sel,

    // alu_select
    //{inst[30], funct3} as 4-bit ALU control
    output logic [3:0] alu_sel,

    // Memory
    // 2'b00 = no memory access
    // 2'b01 = memory read, load
    // 2'b10 = memory write, store
    output logic [1:0] mem_rw,

    // WB_sel
    // 2'b00 = memory data from load extend
    // 2'b01 = ALU
    // 2'b10 = PC + 4
    // 2'b11 = CSR read value
    output logic [1:0] wb_sel,

    // CSR
    // csr_wen = 1, writes to a CSR register
    output logic csr_wen,

    // Branch or jump type
    // 2'b00 = PC+4
    // 2'b01 = branch which is conditional, solved by the branch comparator
    // 2'b10 = JAL is unconditional goes to PC + J-imm
    // 2'b11 = JALR is unconditional goes to rs1 + I-imm
    output logic [1:0] ctrl_type,

    //Check3
    // M-extension
    output logic mul_op, // MUL/MULH/MULHSU/MULHU
    output logic div_op,  // DIV/DIVU/REM/REMU
    // instructions for interupts
    output logic ecall_op,
    output logic mret_op
);

    // Extract important fields from the inst
    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = inst[6:0];
    assign funct3 = inst[14:12];
    assign funct7 = inst[31:25];

    // Immediate
    // Memory read/write
    localparam [1:0] MEM_NONE = 2'b00;
    localparam [1:0] MEM_READ = 2'b01;
    localparam [1:0] MEM_WRITE = 2'b10;

    // WBsel
    localparam [1:0] WB_MEM = 2'b00;
    localparam [1:0] WB_ALU = 2'b01;
    localparam [1:0] WB_PC4 = 2'b10;
    localparam [1:0] WB_CSR = 2'b11;

    // Control type
    localparam [1:0] CT_NONE = 2'b00;
    localparam [1:0] CT_BRANCH = 2'b01;
    localparam [1:0] CT_JAL = 2'b10;
    localparam [1:0] CT_JALR = 2'b11;

    always_comb begin
        // Default values
        reg_wen = 1'b0;
        br_un = 1'b0;
        a_sel = 1'b0; // rs1
        b_sel = 1'b0; // rs2
        alu_sel = 4'b0000; // ADD
        mem_rw = MEM_NONE;
        wb_sel = WB_ALU;
        csr_wen = 1'b0;
        ctrl_type = CT_NONE;
        //check3
        mul_op = 1'b0;
        div_op = 1'b0;
        ecall_op =1'b0;
        mret_op =1'b0;

        case (opcode)
            // R-type (add, sub, and, or, xor, sll, srl, sra, slt, sltu)
            `OPC_ARI_RTYPE: begin
                reg_wen = 1'b1;
                a_sel = 1'b0; // rs1
                b_sel = 1'b0; // rs2
                //alu_sel = {inst[30], funct3}; from check2
                wb_sel = WB_ALU;
                //check3
                if (funct7 == `FNC7_MUL) begin
                    // M-extension: funct3[2] = 0 multiply, = 1 divide
                    if (funct3[2] == 1'b0)
                        mul_op = 1'b1;
                    else
                        div_op = 1'b1;
                end
                else begin
                    alu_sel = {inst[30], funct3};
                end
            end
            // I-type(addi, andi, ori, xori, slti, sltiu, slli, srli, srai)
            `OPC_ARI_ITYPE: begin
                reg_wen = 1'b1;
                a_sel = 1'b0; // rs1
                b_sel = 1'b1; // immediate
                if (funct3 == 3'b001 || funct3 == 3'b101) begin
                    alu_sel = {inst[30], funct3}; // slli, srli, srai
                end
                else begin
                    alu_sel = {1'b0, funct3}; // addi, slti, etc.
                end
                wb_sel = WB_ALU;
            end
            // Load (lb, lh, lw, lbu, lhu)
            // ALU computes address = rs1 + I-imm
            `OPC_LOAD: begin
                reg_wen = 1'b1;
                a_sel = 1'b0; // rs1
                b_sel = 1'b1; // immediate
                alu_sel = 4'b0000; // ADD for the address calc
                mem_rw = MEM_READ;
                wb_sel = WB_MEM;
            end
            // Store (sb, sh, sw)
            // ALU computes address = rs1 + S-imm
            `OPC_STORE: begin
                reg_wen = 1'b0;
                a_sel = 1'b0; // rs1
                b_sel = 1'b1; // immediate
                alu_sel = 4'b0000; // ADD for the address calc
                mem_rw = MEM_WRITE;
            end
            // Branch (beq, bne, blt, bge, bltu, bgeu)
            // ALU computes address = PC + B-imm
            `OPC_BRANCH: begin
                reg_wen = 1'b0;
                a_sel = 1'b1; // PC for the address calc
                b_sel = 1'b1; // immediate with B-type offset
                alu_sel = 4'b0000; // ADD for PC + imm = branch address
                // br_un set for unsigned branch comparisons
                br_un = (funct3 == `FNC_BLTU) || (funct3 == `FNC_BGEU);
                ctrl_type = CT_BRANCH;
            end
            // JAL
            // rd = PC + 4, PC = PC + J-imm
            `OPC_JAL: begin
                reg_wen = 1'b1;
                a_sel = 1'b1; // PC
                b_sel = 1'b1; // J-type immediate
                alu_sel = 4'b0000; // ADD for PC + imm = jump address
                wb_sel = WB_PC4; // write PC+4 to rd
                ctrl_type = CT_JAL;
            end
            // JALR
            // rd = PC + 4, PC = (rs1 + I-imm) & ~1
            `OPC_JALR: begin
                reg_wen = 1'b1;
                a_sel = 1'b0; // rs1
                b_sel = 1'b1; // I-type immediate
                alu_sel = 4'b0000; // ADD for rs1 + imm = jump address
                wb_sel = WB_PC4; // write PC+4 to rd
                ctrl_type = CT_JALR;
            end
            // LUI
            // rd = U-imm << 12
            `OPC_LUI: begin
                reg_wen = 1'b1;
                b_sel = 1'b1; // immediate
                a_sel = 1'b0;
                alu_sel = 4'b0000; // ADD
                wb_sel = WB_ALU;
            end
            // AUIPC
            // rd = PC + (U-imm << 12)
            `OPC_AUIPC: begin
                reg_wen = 1'b1;
                a_sel = 1'b1; // PC
                b_sel = 1'b1; // immediate
                alu_sel = 4'b0000; // PC + imm
                wb_sel = WB_ALU;
            end
            
            `OPC_CSR: begin
                //added funct3 if statement for check 3
                if (funct3 == 3'b000) begin
                    // ecall or mret, not CSR read/write
                    if (inst[31:20] == 12'h000)
                        ecall_op = 1'b1;
                    else if (inst[31:20] == 12'h302)
                        mret_op = 1'b1;
                end
                else begin
                    // CSR instructions (csrrw, csrrs, csrrc, csrrwi, csrrsi, csrrci)
                    reg_wen   = 1'b1;  // write old CSR value to rd
                    csr_wen   = 1'b1;
                    wb_sel    = WB_CSR;
                end
            end

            default: begin
                // Unknown opcode all outputs stay at default
            end
        endcase
    end

endmodule