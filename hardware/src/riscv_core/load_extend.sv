/*  load_extend.sv
    Authors: Xander, Andrea
    Date: 04/01/2026
    Description: Extracts bytes from 32 bit memory read output
    and sign-extends or zero-extends to 32 bits. Purely combinational.

    funct3 encoding:
    3'b000 = LB (load byte, sign-extend)
    3'b001 = LH (load halfword, sign-extend)
    3'b010 = LW (load word, no extension)
    3'b100 = LBU (load byte, zero-extend)
    3'b101 = LHU (load halfword, zero-extend)
*/

`include "opcode.vh"

module load_extend (
    // full 32-bit word read from memory
    input logic [31:0] mem_data,

    // byte_offset: the bottom 2 bits of the ALU-computed address - addr[1:0]
    // Tells us which bytes within the 32-bit word we actually want
    // 2'b00 -> bits [7:0] or [15:0]
    // 2'b01 -> bits [15:8]
    // 2'b10 -> bits [23:16] or [31:16]
    // 2'b11 -> bits [31:24]
    input logic [1:0] byte_offset,

    // funct3: load type from inst[14:12], carried through the pipeline
    // Determines the size (byte/half/word) and extension (sign/zero)
    input logic [2:0] funct3,

    // load_out: final 32 bit value written to regfile
    output logic [31:0] load_out
);

    // first extract raw byte or halfword based on byte_offset then extend based on funct3
    logic [7:0] selected_byte;
    logic [15:0] selected_half;

    // Byte selection
    always_comb begin
        case (byte_offset)
            2'b00: selected_byte = mem_data[7:0];
            2'b01: selected_byte = mem_data[15:8];
            2'b10: selected_byte = mem_data[23:16];
            2'b11: selected_byte = mem_data[31:24];
            default: selected_byte = 8'd0;
        endcase
    end

    // Halfword selection
    always_comb begin
        case (byte_offset[1])
            1'b0: selected_half = mem_data[15:0];
            1'b1: selected_half = mem_data[31:16];
            default: selected_half = 16'd0;
        endcase
    end

    // Extension
    // LB (000): sign-extend byte
    // LH (001): sign-extend half
    // LW (010): pass through
    // LBU (100): zero-extend byte
    // LHU (101): zero-extend half
    always_comb begin
        case (funct3)
            `FNC_LB: load_out = {{24{selected_byte[7]}}, selected_byte};
            `FNC_LH: load_out = {{16{selected_half[15]}}, selected_half};
            `FNC_LW: load_out = mem_data;
            `FNC_LBU: load_out = {24'd0, selected_byte};
            `FNC_LHU: load_out = {16'd0, selected_half};
            default: load_out = mem_data;
        endcase
    end

endmodule