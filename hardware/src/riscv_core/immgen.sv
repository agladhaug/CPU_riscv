//TODO: make immgen. It should extract an immediate from the isa
// First we decode the opcode to know which bits to extract, to then 
// order them accordingly as a 32 bit output!

module immgen #(
    parameter WIDTH = 32
)
(   
    input  logic [WIDTH-1:0] inst,
    output logic [WIDTH-1:0] imm
);

        // lowkey this can both decode and execute.
    always_comb begin 
        imm = 32'b0;
        case(inst[6:0])
            7'b0110011: begin 
                imm = 32'd0; // R-type, don't care
            end
            // I-type (ALU imm) or I-type (loads) or I-type (JALR)
            7'b0010011, 7'b0000011, 7'b1100111: begin imm = {{20{inst[31]}}, inst[31:20]}; 
            end 
            // S-type
            7'b0100011: begin 
                imm = {{20{inst[31]}}, inst[31:25], inst[11:7]}; 
            end
            // B-type for branches
            7'b1100011: begin 
                imm = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'd0}; 
            end
            // U-type (AUIPC or LUI)
            7'b0110111, 7'b0010111: begin 
                imm = {inst[31:12], 12'd0}; 
            end
            // J-type: JAL
            7'b1101111: begin 
                imm = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'd0};
            end
            // CSR for CSRRWI, CRRSI, CSRRCI
            7'b1110011: begin
                    imm = {27'd0, inst[19:15]};
            end
            default: imm = 32'b0;
        endcase
    end

endmodule