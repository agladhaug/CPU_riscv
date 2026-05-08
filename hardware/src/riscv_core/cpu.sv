
`include "opcode.vh"

module cpu #(
    parameter CPU_CLOCK_FREQ = 50_000_000,
    parameter SYSTEM_CLOCK_FREQ = 100_000_000,
    parameter RESET_PC = 32'h4000_0000,
    parameter BAUD_RATE = 115200
) (
    input logic clk,
    input logic rst,
    input logic system_clk,
    input logic bp_enable,
    input logic serial_in,
    output logic serial_out,
    output logic [2:0] errors
);

    // NOP instruction used to flush the pipeline
    localparam NOP = 32'h0000_0013; // addi x0, x0, 0
    
    // BIOS Memory
    // Synchronous read: read takes one cycle
    // Synchronous write: write takes one cycle
    logic [11:0] bios_addra, bios_addrb;
    logic [31:0] bios_douta, bios_doutb;
    logic bios_ena, bios_enb;
    bios_mem bios_mem (
      .clk(clk),
      .ena(bios_ena),
      .addra(bios_addra),
      .douta(bios_douta),
      .enb(bios_enb),
      .addrb(bios_addrb),
      .doutb(bios_doutb)
    );

    // Data Memory
    // Synchronous read: read takes one cycle
    // Synchronous write: write takes one cycle
    // Write-byte-enable: select which of the four bytes to write
    logic [14:0] dmem_addr;
    logic [31:0] dmem_din, dmem_dout;
    logic [3:0] dmem_we;
    logic dmem_en;
    dmem dmem (
      .clk(clk),
      .en(dmem_en),
      .we(dmem_we),
      .addr(dmem_addr),
      .din(dmem_din),
      .dout(dmem_dout)
    );

    // Instruction Memory
    // Synchronous read: read takes one cycle
    // Synchronous write: write takes one cycle
    // Write-byte-enable: select which of the four bytes to write
    logic [31:0] imem_dina, imem_doutb;
    logic [14:0] imem_addra, imem_addrb;
    logic [3:0] imem_wea;
    logic imem_ena;
    imem imem (
      .clk(clk),
      .ena(imem_ena),
      .wea(imem_wea),
      .addra(imem_addra),
      .dina(imem_dina),
      .addrb(imem_addrb),
      .doutb(imem_doutb)
    );

    // Register file
    // Asynchronous read: read data is available in the same cycle
    // Synchronous write: write takes one cycle
    logic we;
    logic [4:0] ra1, ra2, wa;
    logic [31:0] wd;
    logic [31:0] rd1, rd2;
    reg_file rf (
        .clk(clk),
        .we(we),
        .ra1(ra1), .ra2(ra2), .wa(wa),
        .wd(wd),
        .rd1(rd1), .rd2(rd2)
    );

    // On-chip UART
    //// UART Receiver
    logic [7:0] uart_rx_data_out;
    logic uart_rx_data_out_valid;
    logic uart_rx_data_out_ready;
    //// UART Transmitter
    logic [7:0] uart_tx_data_in;
    logic uart_tx_data_in_valid;
    logic uart_tx_data_in_ready;
    uart #(
        .CLOCK_FREQ(CPU_CLOCK_FREQ),
        .SYSTEM_CLOCK_FREQ(SYSTEM_CLOCK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) on_chip_uart (
        .clk(clk),
        .reset(rst),
        .system_clk(system_clk),

        .serial_in(serial_in),
        .data_out(uart_rx_data_out),
        .data_out_valid(uart_rx_data_out_valid),
        .data_out_ready(uart_rx_data_out_ready),

        .serial_out(serial_out),
        .data_in(uart_tx_data_in),
        .data_in_valid(uart_tx_data_in_valid),
        .data_in_ready(uart_tx_data_in_ready)
    );

    // CSR registers
    logic [31:0] csr_read_val;
 
    // CSR storage
    logic [63:0] csr_mcycle;
    logic [63:0] csr_minstret;
    logic [31:0] tohost_csr;
    logic [31:0] csr_mstatus;
    logic [31:0] csr_mie;
    logic [31:0] csr_mtvec;
    logic [31:0] csr_mscratch;
    logic [31:0] csr_mepc;
    logic [31:0] csr_mcause;
    logic [31:0] csr_mip;
 
    // CSR addresses
    localparam CSR_MHARTID = 12'hF14;
    localparam CSR_MISA = 12'h301;
    localparam CSR_MSTATUS = 12'h300;
    localparam CSR_MIE = 12'h304;
    localparam CSR_MTVEC = 12'h305;
    localparam CSR_MSCRATCH = 12'h340;
    localparam CSR_MEPC = 12'h341;
    localparam CSR_MCAUSE = 12'h342;
    localparam CSR_MIP = 12'h344;
    localparam CSR_TOHOST = 12'h51E;
    localparam CSR_MCYCLE = 12'h800;
    localparam CSR_MINSTRET = 12'h802;
    localparam CSR_MCYCLEH = 12'hB80;
    localparam CSR_MINSTRETH = 12'hB82;

    //logic [31:0] tohost_csr = 0;

    // Illegal instruction / trap aggregation (stub: tie low until core reports faults)
    assign errors[0] = 1'b0; // uart_rx_overflow // input buffer overflowed
    // Optional TODO: errors[1] is raised when PC is invalid (ie. not in IMEM or BIOS)
    assign errors[1] = 1'b0;
    // Optional TODO: errors[2] is raised when a memory access is invalid (ie. outside of IMEM, DMEM, BIOS, MMIO etc.)
    assign errors[2] = 1'b0;

    //Check 3 Interrupts begin: $$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
    // MTIME & MTIMECMP
    // mtime: auto inc, readable at 0x0200_BFF8 / 0x0200_BFFC
    // mtimecmp: writable at 0x0200_4000 / 0x0200_4004
    logic [63:0] mtime;
    logic [63:0] mtimecmp;
    logic timer_interrupt_pending;

    always_ff @(posedge clk) begin
        if (rst)
            mtime <= 64'd0;
        else
            mtime <= mtime + 64'd1;
    end

    // mtimecmp: written from MMIO stores
    // Initialize to max
    assign timer_interrupt_pending = (mtime >= mtimecmp);
    //Check 3 Interrupts end: $$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
    

    // ILA 

    logic [31:0] pc;

    `ifdef SYNTHESIS
    ila_0 ila (
        .clk(clk),
        .probe0(pc) // 
    );
    `endif

    // TODO: Your code to implement a fully functioning RISC-V core
    // Add as many modules as you want
    // Feel free to move the memory modules around

    // STAGE 1: INSTRUCTION FETCH
 
    // PC register
    // pc mentioned earlier
    logic [31:0] pc_next;
    logic stall; //check3

    always_ff @(posedge clk) begin
        if (rst) begin
            pc <= RESET_PC;
        end
        else if (!stall) begin //check3:added stall for mult and div
            pc <= pc_next;
        end
    end
 
    // PC + 4
    logic [31:0] pc_plus_4;
    assign pc_plus_4 = pc + 32'd4;

    // Instruction fetch from BIOS or IMEM
    // pc[30] = 1 -> BIOS (addresses 0x4xxxxxxx)
    // pc[30] = 0 -> IMEM (addresses 0x1xxxxxxx)
    //check3:added stall for mult/div
    assign bios_addra = rst ? RESET_PC[13:2] : (stall ? pc[13:2] : pc_next[13:2]);
    assign bios_ena = 1'b1;
    assign imem_addrb = rst ? RESET_PC[16:2] : (stall ? pc[16:2] : pc_next[16:2]);
 
    //  IF/EX pipeline register
    logic [31:0] if_ex_inst;
    logic [31:0] if_ex_pc;
    logic [31:0] if_ex_pc_plus_4;
    logic if_ex_valid;
 
    // kill signal to flush IF/EX when branch taken or jump
    logic kill;
    
    always_ff @(posedge clk) begin
        if (rst || (kill && !stall)) begin //check3:added stall for mult and div
            if_ex_inst <= NOP;
            if_ex_pc <= 32'd0;
            if_ex_pc_plus_4 <= 32'd0;
            if_ex_valid <= 1'b0;
        end
        else if (!stall) begin //check3:added stall for mult and div
            if_ex_inst <= pc[30] ? bios_douta : imem_doutb;
            if_ex_pc <= pc;
            if_ex_pc_plus_4 <= pc + 32'd4;
            if_ex_valid <= 1'b1;
        end
    end

    // STAGE 2: DECODE + EXECUTE
 
    // Instruction fields
    logic [4:0] ex_rs1, ex_rs2, ex_rd;
    logic [2:0] ex_funct3;
    assign ex_rs1 = if_ex_inst[19:15];
    assign ex_rs2 = if_ex_inst[24:20];
    assign ex_rd  = if_ex_inst[11:7];
    assign ex_funct3 = if_ex_inst[14:12];
 
    // Control unit
    logic ctrl_reg_wen;
    logic ctrl_br_un;
    logic ctrl_a_sel;
    logic ctrl_b_sel;
    logic [3:0] ctrl_alu_sel;
    logic [1:0] ctrl_mem_rw;
    logic [1:0] ctrl_wb_sel;
    logic ctrl_csr_wen;
    logic [1:0] ctrl_type;
    // Check3
    logic ctrl_mul_op;
    logic ctrl_div_op;
    logic ctrl_ecall_op;
    logic ctrl_mret_op;

    control ctrl (
        .inst(if_ex_inst),
        .reg_wen(ctrl_reg_wen),
        .br_un(ctrl_br_un),
        .a_sel(ctrl_a_sel),
        .b_sel(ctrl_b_sel),
        .alu_sel(ctrl_alu_sel),
        .mem_rw(ctrl_mem_rw),
        .wb_sel(ctrl_wb_sel),
        .csr_wen(ctrl_csr_wen),
        .ctrl_type(ctrl_type),
        //check3
        .mul_op(ctrl_mul_op),
        .div_op(ctrl_div_op),
        .ecall_op(ctrl_ecall_op),
        .mret_op(ctrl_mret_op)
    );
 
    // Immgen
    logic [31:0] imm;
    immgen imm_gen_inst (
        .inst(if_ex_inst),
        .imm(imm)
    );
 
    // regfile read
    assign ra1 = ex_rs1;
    assign ra2 = ex_rs2;
 
    // Forwarding muxes
    logic [31:0] fwd_rs1, fwd_rs2;
 
    // signals come from the EX/MEM and MEM/WB stages
    logic [31:0] ex_mem_alu_out;
    logic [4:0] ex_mem_rd;
    logic ex_mem_reg_wen;
    logic [31:0] wb_data;       // final writeback data from Stage 3 WB mux
    logic [4:0] wb_rd;         // rd from the instruction leaving Stage 3
    logic wb_reg_wen;    // reg_wen from the instruction leaving Stage 3
 
    // MEM/WB latch: capture writeback data from the past cycle's
    // Stage 3 so we can forward it to the current cycle's Stage 2
    logic [31:0] mem_wb_data;
    logic [4:0] mem_wb_rd;
    logic mem_wb_reg_wen;
 
    always_ff @(posedge clk) begin
        if (rst) begin
            mem_wb_data <= 32'd0;
            mem_wb_rd <= 5'd0;
            mem_wb_reg_wen <= 1'b0;
        end
        else if (!stall) begin //check3:added stall for mult and div
            mem_wb_data <= wb_data;
            mem_wb_rd <= wb_rd;
            mem_wb_reg_wen <= wb_reg_wen;
        end
    end
 
    always_comb begin
        // mux for rs1
        if (ex_mem_reg_wen && ex_mem_rd != 5'd0 && ex_mem_rd == ex_rs1) begin
            fwd_rs1 = wb_data; // forward from Stage 3 WB mux output
        end
        else if (mem_wb_reg_wen && mem_wb_rd != 5'd0 && mem_wb_rd == ex_rs1) begin 
            fwd_rs1 = mem_wb_data; // forward from MEM/WB
        end
        else begin
            fwd_rs1 = rd1; // no hazard, use register file
        end
 
        // Forward mux for rs2
        if (ex_mem_reg_wen && ex_mem_rd != 5'd0 && ex_mem_rd == ex_rs2) begin
            fwd_rs2 = wb_data;
        end
        else if (mem_wb_reg_wen && mem_wb_rd != 5'd0 && mem_wb_rd == ex_rs2) begin
            fwd_rs2 = mem_wb_data;
        end
        else begin
            fwd_rs2 = rd2;
        end
    end
 
    // Branch comparator
    logic br_eq, br_lt;
    branch_comp branch_comp_inst (
        .rs1_data(fwd_rs1),
        .rs2_data(fwd_rs2),
        .br_un(ctrl_br_un),
        .br_eq(br_eq),
        .br_lt(br_lt)
    );
 
    // Branch taken logic
    logic branch_taken;
    always_comb begin
        branch_taken = 1'b0;
        if (ctrl_type == 2'b01) begin // branch instruction
            case (ex_funct3)
                `FNC_BEQ: branch_taken = br_eq;
                `FNC_BNE: branch_taken = ~br_eq;
                `FNC_BLT: branch_taken = br_lt;
                `FNC_BGE: branch_taken = ~br_lt;
                `FNC_BLTU: branch_taken = br_lt;
                `FNC_BGEU: branch_taken = ~br_lt;
                default: branch_taken = 1'b0;
            endcase
        end
    end
 
    // ALU
    // A: rs1 (fwd_rs1) or PC, depending on a_sel
    // B: rs2 (fwd_rs2) or immediate, depending on b_sel
    // Special case: LUI needs A=0 (imm passes through via 0 + imm)
    logic [31:0] alu_a, alu_b, alu_out;
    logic is_lui;
    assign is_lui = (if_ex_inst[6:0] == `OPC_LUI);
 
    always_comb begin
        if (is_lui) begin
            alu_a = 32'd0;
        end
        else if (ctrl_a_sel) begin
            alu_a = if_ex_pc;
        end
        else begin
            alu_a = fwd_rs1;
        end
    end
 
    assign alu_b = ctrl_b_sel ? imm : fwd_rs2;
 
    alu alu_inst (
        .A(alu_a),
        .B(alu_b),
        .alu_sel(ctrl_alu_sel),
        .alu_out(alu_out)
    );

    //$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
    // CHECK 3 Begin
    // M-EXTENSION: MULTIPLY
    logic [31:0] mul_result;
    logic signed [63:0] mul_signed_signed;
    logic signed [63:0] mul_signed_unsigned;
    logic [63:0] mul_unsigned_unsigned;

    assign mul_signed_signed = $signed({{32{fwd_rs1[31]}}, fwd_rs1}) * $signed({{32{fwd_rs2[31]}}, fwd_rs2});
    assign mul_signed_unsigned = $signed({{32{fwd_rs1[31]}}, fwd_rs1}) * $signed({1'b0, fwd_rs2});
    assign mul_unsigned_unsigned = {32'd0, fwd_rs1} * {32'd0, fwd_rs2};

    always_comb begin
        case (ex_funct3)
            `FNC_MUL: mul_result = mul_signed_signed[31:0];
            `FNC_MULH: mul_result = mul_signed_signed[63:32];
            `FNC_MULHSU: mul_result = mul_signed_unsigned[63:32];
            `FNC_MULHU: mul_result = mul_unsigned_unsigned[63:32];
            default: mul_result = 32'd0;
        endcase
    end

    // M-EXTENSION: DIVIDER
    /* Behavioral for Sim
    localparam DIV_LATENCY = 30; //Picked a number that seemsed reasonable online

    logic div_start, div_busy, div_done;
    logic [31:0] div_quotient, div_remainder;
    logic [31:0] div_dividend, div_divisor;
    logic div_signed;

    // Divider state
    logic div_cnt_active;
    logic [$clog2(DIV_LATENCY + 1) - 1:0] div_cnt;
    logic [31:0] div_saved_dividend, div_saved_divisor;
    logic div_saved_signed;

    always_ff @(posedge clk) begin
        if (rst) begin
            div_cnt_active <= 1'b0;
            div_cnt <= '0;
            div_done <= 1'b0;
            div_quotient <= 32'd0;
            div_remainder <= 32'd0;
        end
        else begin
            div_done <= 1'b0;

            if (div_start && !div_cnt_active) begin
                div_cnt_active <= 1'b1;
                div_cnt <= DIV_LATENCY[$clog2(DIV_LATENCY + 1) - 1:0] - 1;
                div_saved_dividend <= div_dividend;
                div_saved_divisor <= div_divisor;
                div_saved_signed <= div_signed;
            end
            else if (div_cnt_active) begin
                if (div_cnt == 0) begin
                    div_cnt_active <= 1'b0;
                    div_done <= 1'b1;
                    if (div_saved_signed) begin
                        div_quotient <= $signed(div_saved_dividend) / $signed(div_saved_divisor);
                        div_remainder <= $signed(div_saved_dividend) % $signed(div_saved_divisor);
                    end
                    else begin
                        div_quotient <= div_saved_dividend / div_saved_divisor;
                        div_remainder <= div_saved_dividend % div_saved_divisor;
                    end
                end
                else begin
                    div_cnt <= div_cnt - 1;
                end
            end
        end
    end

    assign div_busy = div_cnt_active;
    */

    // Implementing IP Block
    // M-EXTENSION: DIVIDER
    // Single unsigned divider IP to save space.Signed ops get converted at end
    logic div_start, div_busy, div_done;
    logic [31:0] div_quotient, div_remainder;
    logic [31:0] div_dividend, div_divisor;
    logic div_signed;
    logic div_edge_case;
    logic div_in_ex;
    logic div_launched_reg;

    // Sign tracking for Signed divides
    logic div_neg_quotient_reg, div_neg_remainder_reg;

    // Absolute values for signed division
    logic [31:0] div_abs_dividend, div_abs_divisor;
    assign div_abs_dividend = (div_signed && div_dividend[31]) ? (~div_dividend + 1) : div_dividend;
    assign div_abs_divisor = (div_signed && div_divisor[31]) ? (~div_divisor + 1) : div_divisor;

    // Divider IP signals
    logic div_ip_dividend_tvalid;
    logic div_ip_dividend_tready;
    logic [31:0] div_ip_dividend_tdata;
    logic div_ip_divisor_tvalid;
    logic div_ip_divisor_tready;
    logic [31:0] div_ip_divisor_tdata;
    logic div_ip_dout_tvalid;
    logic [63:0] div_ip_dout_tdata;
    logic [0:0] div_ip_dout_tuser;

    // Initializing the  Vivado divider IP
    div_gen_0 divider_inst (
        .aclk (clk),
        .aresetn (~rst),
        .s_axis_dividend_tvalid (div_ip_dividend_tvalid),
        .s_axis_dividend_tready (div_ip_dividend_tready),
        .s_axis_dividend_tdata (div_ip_dividend_tdata),
        .s_axis_divisor_tvalid (div_ip_divisor_tvalid),
        .s_axis_divisor_tready (div_ip_divisor_tready),
        .s_axis_divisor_tdata (div_ip_divisor_tdata),
        .m_axis_dout_tvalid (div_ip_dout_tvalid),
        .m_axis_dout_tdata (div_ip_dout_tdata),
        .m_axis_dout_tuser (div_ip_dout_tuser)
    );

    //abs values into our unsigned divider
    assign div_ip_dividend_tdata = div_abs_dividend;
    assign div_ip_divisor_tdata = div_abs_divisor;

    // Handshake that gives  valid when we want to start - IP then accepts when its ready
    assign div_ip_dividend_tvalid = div_in_ex && !div_edge_case && !div_launched_reg;
    assign div_ip_divisor_tvalid = div_in_ex && !div_edge_case && !div_launched_reg;

    logic div_input_accepted;
    assign div_input_accepted = div_ip_dividend_tvalid && div_ip_dividend_tready
                              && div_ip_divisor_tvalid && div_ip_divisor_tready;

    // Have we sent inputs to the IP for the current instruction?
    always_ff @(posedge clk) begin
        if (rst)
            div_launched_reg <= 1'b0;
        else if (div_done)
            div_launched_reg <= 1'b0;
        else if (div_input_accepted)
            div_launched_reg <= 1'b1;
    end

    //Saves  sign info when inputs are accepted
    always_ff @(posedge clk) begin
        if (rst) begin
            div_neg_quotient_reg <= 1'b0;
            div_neg_remainder_reg <= 1'b0;
        end
        else if (div_input_accepted) begin
            // Quotient is negative if operand signs differ
            div_neg_quotient_reg <= div_signed && (div_dividend[31] ^ div_divisor[31]);
            // Remainder sign follows dividend
            div_neg_remainder_reg <= div_signed && div_dividend[31];
        end
    end

    assign div_start = div_input_accepted;
    assign div_done = div_ip_dout_tvalid;
    assign div_busy = div_launched_reg && !div_done;

    // results: quotient in upper 32, remainder in lower 32
    logic [31:0] div_raw_quotient, div_raw_remainder;
    assign div_raw_quotient = div_ip_dout_tdata[63:32];
    assign div_raw_remainder = div_ip_dout_tdata[31:0];

    // sign correction for signed operations
    assign div_quotient = div_neg_quotient_reg ? (~div_raw_quotient + 1) : div_raw_quotient;
    assign div_remainder = div_neg_remainder_reg ? (~div_raw_remainder + 1) : div_raw_remainder;

    // End of block for IP DIvider Install $$$$$$$$$$

    // Detect div instruction in EX stage
    assign div_in_ex = ctrl_div_op && if_ex_valid && !rst;

    // Edge cases - div-by-zero and signed overflow
    logic [31:0] div_edge_quotient, div_edge_remainder;

    always_comb begin
        div_edge_case = 1'b0;
        div_edge_quotient = 32'd0;
        div_edge_remainder = 32'd0;

        if (div_in_ex) begin
            if (fwd_rs2 == 32'd0) 
            begin
                // Division by zero
                div_edge_case = 1'b1;
                div_edge_quotient = 32'hFFFF_FFFF;
                div_edge_remainder = fwd_rs1;
            end
            else if ((ex_funct3 == `FNC_DIV || ex_funct3 == `FNC_REM) && fwd_rs1 == 32'h8000_0000 && fwd_rs2 == 32'hFFFF_FFFF) 
            begin
                // Signed overflow which means INT_MIN / -1
                div_edge_case = 1'b1;
                div_edge_quotient = 32'h8000_0000;
                div_edge_remainder = 32'd0;
            end
        end
    end
    /* Not needed because now using IP 
    // track if divider already launched for  current instruction
    always_ff @(posedge clk) begin
        if (rst)
            div_launched_reg <= 1'b0;
        else if (div_done)
            div_launched_reg <= 1'b0;
        else if (div_start)
            div_launched_reg <= 1'b1;
    end

    assign div_start = div_in_ex && !div_edge_case && !div_busy && !div_launched_reg;
    */ 

    // Divider operands
    always_comb begin
        div_signed = (ex_funct3 == `FNC_DIV) || (ex_funct3 == `FNC_REM);
        div_dividend = fwd_rs1;
        div_divisor = fwd_rs2;
    end

    // Pipeline stall
    assign stall = div_in_ex && !div_edge_case && !div_done;

    // Select final div/rem result
    logic [31:0] div_final;
    always_comb begin
        if (div_edge_case) begin
            case (ex_funct3)
                `FNC_DIV, `FNC_DIVU: div_final = div_edge_quotient;
                `FNC_REM, `FNC_REMU: div_final = div_edge_remainder;
                default: div_final = 32'd0;
            endcase
        end
        else begin
            case (ex_funct3)
                `FNC_DIV, `FNC_DIVU: div_final = div_quotient;
                `FNC_REM, `FNC_REMU: div_final = div_remainder;
                default: div_final = 32'd0;
            endcase
        end
    end

    //Mux to pick ALU, MUL, or DIV result for EX stage output
    logic [31:0] ex_result;
    always_comb begin
        if (ctrl_mul_op)
            ex_result = mul_result;
        else if (ctrl_div_op)
            ex_result = div_final;
        else
            ex_result = alu_out;
    end

    // INTERRUPT & EXCEPTION LOGIC
    logic take_ecall;
    logic take_timer_interrupt;
    logic take_interrupt; // ecall or timer interrupt
    logic take_mret;

    assign take_ecall = ctrl_ecall_op && if_ex_valid && !rst && !stall;

    assign take_timer_interrupt = timer_interrupt_pending
                                && csr_mstatus[3] // MIE enabled
                                && csr_mie[7] // MTIE enabled
                                && if_ex_valid && !rst
                                && !take_ecall // ecall has priority
                                && !stall;

    assign take_mret = ctrl_mret_op && if_ex_valid && !rst && !stall;

    assign take_interrupt = take_ecall || take_timer_interrupt;

    // CHECK 3 END
    //$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

    // kill signal: flush IF/EX on branch taken, JAL, or JALR
    assign kill = branch_taken
               || (ctrl_type == 2'b10) // JAL
               || (ctrl_type == 2'b11) // JALR
               //Check3 Addition for interrupts
               || take_interrupt //Interrupt
               || take_mret; //mret

 
    // PC next logic
    // JALR target: (rs1 + imm) & ~1 (clear bit 0)
    logic [31:0] jalr_target;
    assign jalr_target = alu_out & 32'hFFFF_FFFE;
 
    always_comb begin
        if (take_interrupt) begin //check3
            pc_next = {csr_mtvec[31:2], 2'b00};
        end
        else if (take_mret) begin //check3
            pc_next = csr_mepc;
        end
        else if (branch_taken) begin
            pc_next = alu_out;  // PC + B-imm
        end
        else if (ctrl_type == 2'b10) begin
            pc_next = alu_out; // PC + J-imm
        end
        else if (ctrl_type == 2'b11) begin
            pc_next = jalr_target;// (rs1 + imm) & ~1
        end
        else begin
            pc_next = pc_plus_4; // default: PC+4
        end
    end
 
    // Store data and write mask (sb, sh, sw)
    logic [31:0] store_data;
    logic [3:0] store_mask;
    logic [1:0] store_offset;
    assign store_offset = alu_out[1:0];
 
    always_comb begin
        store_data = 32'd0;
        store_mask = 4'b0000;
        case (ex_funct3)
            `FNC_SB: begin
                case (store_offset)
                    2'b00: begin store_data = {24'd0, fwd_rs2[7:0]};
                                 store_mask = 4'b0001; end
                    2'b01: begin store_data = {16'd0, fwd_rs2[7:0], 8'd0};
                                 store_mask = 4'b0010; end
                    2'b10: begin store_data = {8'd0, fwd_rs2[7:0], 16'd0};
                                 store_mask = 4'b0100; end
                    2'b11: begin store_data = {fwd_rs2[7:0], 24'd0};
                                 store_mask = 4'b1000; end
                    default: ;
                endcase
            end
            `FNC_SH: begin
                case (store_offset[1])
                    1'b0: begin store_data = {16'd0, fwd_rs2[15:0]};
                                store_mask = 4'b0011; end
                    1'b1: begin store_data = {fwd_rs2[15:0], 16'd0};
                                store_mask = 4'b1100; end
                    default: ;
                endcase
            end
            `FNC_SW: begin
                store_data = fwd_rs2;
                store_mask = 4'b1111;
            end
            default: ;
        endcase
    end
 
    // CSR address from instruction
    logic [11:0] csr_addr;
    assign csr_addr = if_ex_inst[31:20];
 
    // CSR write data - rs1 or zero-extended uimm for CSRxI variants
    logic [31:0] csr_write_data;
    assign csr_write_data = (ex_funct3[2]) ? {27'd0, ex_rs1} : fwd_rs1;
 
    // CSR read
    always_comb begin
        case (csr_addr)
            CSR_MHARTID: csr_read_val = 32'd0; // read-only, 1 core
            CSR_MISA: csr_read_val = 32'h4000_0100; // read-only, RV32I
            CSR_MCYCLE: csr_read_val = csr_mcycle[31:0];
            CSR_MCYCLEH: csr_read_val = csr_mcycle[63:32];
            CSR_MINSTRET: csr_read_val = csr_minstret[31:0];
            CSR_MINSTRETH: csr_read_val = csr_minstret[63:32];
            CSR_TOHOST: csr_read_val = tohost_csr;
            CSR_MSTATUS: csr_read_val = csr_mstatus;
            CSR_MIE: csr_read_val = csr_mie;
            CSR_MTVEC: csr_read_val = csr_mtvec;
            CSR_MSCRATCH: csr_read_val = csr_mscratch;
            CSR_MEPC: csr_read_val = csr_mepc;
            CSR_MCAUSE: csr_read_val = csr_mcause;
            CSR_MIP: csr_read_val = {24'd0, timer_interrupt_pending, 7'd0}; //echeck3 change from csr_mip
            default: csr_read_val = 32'd0; // unsupported CSR
        endcase
    end
 
    // CSR new value for writes (CSRRW/S/C logic)
    logic [31:0] csr_new_val;
    always_comb begin
        case (ex_funct3[1:0])
            2'b01: csr_new_val = csr_write_data; // CSRRW / CSRRWI
            2'b10: csr_new_val = csr_read_val | csr_write_data; // CSRRS / CSRRSI
            2'b11: csr_new_val = csr_read_val & ~csr_write_data; // CSRRC / CSRRCI
            default: csr_new_val = csr_read_val;
        endcase
    end
 
    logic inst_valid;
    assign inst_valid = if_ex_valid && !rst && !stall; //check3:added stall for mult/div
 
    // CSR sequential write + auto-increment
    always_ff @(posedge clk) begin
        if (rst) begin
            csr_mcycle <= 64'd0;
            csr_minstret <= 64'd0;
            tohost_csr <= 32'd0;
            csr_mstatus <= 32'd0;
            csr_mie <= 32'd0;
            csr_mtvec <= 32'd0;
            csr_mscratch <= 32'd0;
            csr_mepc <= 32'd0;
            csr_mcause <= 32'd0;
            csr_mip <= 32'd0;
        end
        else begin
            // increment cycle counter every cycle
            csr_mcycle <= csr_mcycle + 64'd1;

            // Always reflect timer_interrupt_pending into mip[7]
            csr_mip[7] <= timer_interrupt_pending; //check3

            // increment instruction counter for committed instructions
            if (inst_valid && !take_interrupt) begin //echeck 3 added !take_interrupt
                csr_minstret <= csr_minstret + 64'd1;
            end

            //check3 begin: $$$$$$$$$$$$$
            if (take_interrupt) begin
                // Trap entry for ecall or timer interrupt
                csr_mepc <= if_ex_pc; // save interrupted PC
                csr_mstatus[7] <= csr_mstatus[3]; // MPIE = MIE
                csr_mstatus[3] <= 1'b0; // MIE = 0
                if (take_ecall)
                    csr_mcause <= 32'h0000_000B; // ecall from M-mode
                else
                    csr_mcause <= 32'h8000_0007; // timer interrupt
            end
            else if (take_mret) begin
                // Return from trap
                csr_mstatus[3] <= csr_mstatus[7]; // MIE = MPIE
                csr_mstatus[7] <= 1'b1; // MPIE = 1
            end
            //check3 end: $$$$$$$$$$$$
            // CSR explicit writes to override autoincrement //check3:added stall for mult/div
            else if (ctrl_csr_wen && !stall) begin
                case (csr_addr)
                    CSR_MCYCLE: csr_mcycle[31:0] <= csr_new_val;
                    CSR_MCYCLEH: csr_mcycle[63:32] <= csr_new_val;
                    CSR_MINSTRET: csr_minstret[31:0] <= csr_new_val;
                    CSR_MINSTRETH: csr_minstret[63:32] <= csr_new_val;
                    CSR_TOHOST: tohost_csr <= csr_new_val;
                    CSR_MSTATUS: csr_mstatus <= csr_new_val;
                    CSR_MIE: csr_mie  <= csr_new_val;
                    CSR_MTVEC: csr_mtvec <= csr_new_val;
                    CSR_MSCRATCH: csr_mscratch <= csr_new_val;
                    CSR_MEPC: csr_mepc <= csr_new_val;
                    CSR_MCAUSE: csr_mcause <= csr_new_val;
                    CSR_MIP: csr_mip <= csr_new_val;
                    default: ; // unsupported CSR
                endcase
            end
        end
    end


    //Check3 Begin: $$$$$$$$$$$$
    // mtimecmp MMIO writes 0x0200_4000 lowhalf, 0x0200_4004 upoer half
    always_ff @(posedge clk) begin
        if (rst) begin
            mtimecmp <= 64'hFFFF_FFFF_FFFF_FFFF;
        end
        else if (ctrl_mem_rw == 2'b10 && alu_out[31:16] == 16'h0200 && !stall && !take_interrupt) begin
            case (alu_out[15:0])
                16'h4000: mtimecmp[31:0] <= store_data;
                16'h4004: mtimecmp[63:32] <= store_data;
                default: ;
            endcase
        end
    end
 
    //Check3 Done: $$$$$$$$$$$$


    // Address decode
    logic [3:0] addr_top_nibble;
    assign addr_top_nibble = alu_out[31:28];
 
    // DMEM
    assign dmem_addr = alu_out[16:2];
    assign dmem_din = store_data;
    assign dmem_en = !stall;
    //check3:added stall for mult/div
    assign dmem_we = (ctrl_mem_rw == 2'b10 && addr_top_nibble[0] && !stall && !take_interrupt) ? store_mask : 4'b0000;

    // IMEM write port A — only writable from BIOS if_ex_pc[30]=1
    assign imem_addra = alu_out[16:2];
    assign imem_dina = store_data;
    assign imem_ena = 1'b1;
    //check3:added stall for mult/div
    assign imem_wea = (ctrl_mem_rw == 2'b10 && addr_top_nibble[1] && if_ex_pc[30] && !stall && !take_interrupt) ? store_mask : 4'b0000;

    // BIOS read port B for data
    assign bios_addrb = alu_out[13:2];
    assign bios_enb = !stall;
 
    // UART
    assign uart_tx_data_in = fwd_rs2[7:0];
    assign uart_tx_data_in_valid = (ctrl_mem_rw == 2'b10) 
                                && (addr_top_nibble == 4'b1000)
                                && (alu_out[3:0] == 4'b0000)
                                && !stall //check3:added c=stall for mult/div
                                && !take_interrupt; //check3 added for interrupts, needed to type in xephyr
    
 
    //  EX/MEM PIPELINE REGISTER
    logic [31:0] ex_mem_pc_plus_4;
    
    logic [31:0] ex_mem_rs2_data;
    logic [1:0] ex_mem_wb_sel;
    logic [1:0]  ex_mem_mem_rw;
    logic [2:0]  ex_mem_funct3;
    logic [3:0] ex_mem_addr_top;
    logic [1:0]  ex_mem_addr_low;
    logic [31:0] ex_mem_csr_read_val;
    logic [31:0] ex_mem_inst;
 
    always_ff @(posedge clk) begin
        if (rst || take_interrupt) begin
            ex_mem_alu_out <= 32'd0;
            ex_mem_pc_plus_4 <= 32'd0;
            ex_mem_rd <= 5'd0;
            ex_mem_reg_wen <= 1'b0;
            ex_mem_rs2_data <= 32'd0;
            ex_mem_wb_sel <= 2'b01;
            ex_mem_mem_rw <= 2'b00;
            ex_mem_funct3 <= 3'd0;
            ex_mem_addr_top <= 4'd0;
            ex_mem_addr_low <= 2'd0;
            ex_mem_csr_read_val <= 32'd0;
            ex_mem_inst <= NOP;
        end
        else if (!stall) begin //check3:added stall for mult and div
            ex_mem_alu_out <= ex_result; //check3:changed to ex_result from alu_out
            ex_mem_pc_plus_4 <= if_ex_pc_plus_4;
            ex_mem_rd <= ex_rd;
            ex_mem_reg_wen <= ctrl_reg_wen;
            ex_mem_rs2_data <= fwd_rs2;
            ex_mem_wb_sel <= ctrl_wb_sel;
            ex_mem_mem_rw  <= ctrl_mem_rw;
            ex_mem_funct3 <= ex_funct3;
            ex_mem_addr_top <= addr_top_nibble;
            ex_mem_addr_low <= alu_out[1:0];
            ex_mem_csr_read_val <= csr_read_val;
            ex_mem_inst <= if_ex_inst;
        end
    end
 
    //  STAGE 3: MEMORY READ + WRITEBACK
    
    // UART RX
    assign uart_rx_data_out_ready = (ex_mem_mem_rw == 2'b01)
                                && (ex_mem_addr_top == 4'b1000)
                                && (ex_mem_alu_out[3:0] == 4'b0000)
                                && !stall;
                                
    // Memory output mux
    // Select which memory's output to use based on address top
    logic [31:0] mem_read_data;
    always_comb begin
        case (ex_mem_addr_top)
            4'b0001, 4'b0011: mem_read_data = dmem_dout; // DMEM
            4'b0100: mem_read_data = bios_doutb; // BIOS
            4'b1000: begin
                // UART MMIO
                if (ex_mem_alu_out[3:0] == 4'b0000) begin
                    mem_read_data = {24'd0, uart_rx_data_out}; // RX data
                end
                else begin
                    // Status register at offset 0x14
                    mem_read_data = {26'd0, uart_tx_data_in_ready, 4'd0, uart_rx_data_out_valid};
                end
            end
            default: mem_read_data = 32'd0;
        endcase
        //check3 addition:
        //MMIO reads0x0200_xxxx
        if (ex_mem_alu_out[31:16] == 16'h0200) begin
            case (ex_mem_alu_out[15:0])
                16'hBFF8: mem_read_data = mtime[31:0];
                16'hBFFC: mem_read_data = mtime[63:32];
                16'h4000: mem_read_data = mtimecmp[31:0];
                16'h4004: mem_read_data = mtimecmp[63:32];
                default: ;
            endcase
        end
    end
 
    // Load extend
    logic [31:0] load_data;
    load_extend load_ext (
        .mem_data(mem_read_data),
        .byte_offset(ex_mem_addr_low),
        .funct3(ex_mem_funct3),
        .load_out(load_data)
    );
 
    // Writeback mux
    // wb_data is also used by the forwarding logic
    always_comb begin
        case (ex_mem_wb_sel)
            2'b00: wb_data = load_data; // memory load
            2'b01: wb_data = ex_mem_alu_out; // ALU result
            2'b10: wb_data = ex_mem_pc_plus_4; // PC + 4
            2'b11: wb_data = ex_mem_csr_read_val; // CSR read value
            default: wb_data = ex_mem_alu_out;
        endcase
    end
 
    // Write to regfile
    assign wb_rd = ex_mem_rd;
    assign wb_reg_wen = ex_mem_reg_wen;
    assign we = ex_mem_reg_wen;
    assign wa = ex_mem_rd;
    assign wd = wb_data;

    //  ASSERTIONS
    
    // 1. Upon reset, PC should become RESET_PC
    assert property (@(posedge clk)
        rst |=> (pc == RESET_PC)
    );
 
    // 2. x0 register should always be 0
    assert property (@(posedge clk) disable iff (rst)
        rf.mem[0] == 32'd0
    );
    // 3. For store instructions, write enable mask should have appropriate number of ones: sb=1, sh=2, sw=4
    assert property (@(posedge clk) disable iff (rst)
        (ctrl_mem_rw == 2'b10) |-> (
            (ex_funct3[1:0] == 2'b00 && $countones(store_mask) == 1) || // sb
            (ex_funct3[1:0] == 2'b01 && $countones(store_mask) == 2) || // sh
            (ex_funct3[1:0] == 2'b10 && $countones(store_mask) == 4)    // sw
        )
    );
    // 4. For LB, upper 24 bits of wb_data should be all 0s or all 1s
    assert property (@(posedge clk) disable iff (rst)
        (ex_mem_mem_rw == 2'b01 && ex_mem_funct3 == 3'b000) |-> (wb_data[31:8] == 24'hFFFFFF || wb_data[31:8] == 24'h000000)
    );
 
    // 5. For LH, upper 16 bits of wb_data should be all 0s or all 1s
    assert property (@(posedge clk) disable iff (rst)
        (ex_mem_mem_rw == 2'b01 && ex_mem_funct3 == 3'b001) |-> (wb_data[31:16] == 16'hFFFF || wb_data[31:16] == 16'h0000)
    );

    // EXECUTE STATE

    // Regfile

    // Branch comparator
    /*
    // ALU
    input [31 : 0] alu_A, 
    input [31 : 0] alu_B,
    input [9 : 0] alu_sel,
    output logic [31 : 0] alu_out

    alu alu(
        .rst(rst),
        .clk(clk), 
        .A(alu_A),
        .B(alu_B),
        .alu_sel(alu_sel),
        .alu_out(alu_out)
    );

    // Immgen
    
    logic [31:0] immgen_isa_in;
    logic [31:0] immgen_imm;

    immgen immgen(
        .rst(rst),
        .clk(clk),
        .isa_in(immgen_isa_in),
        .imm(immgen_imm)
    );
    */

endmodule
