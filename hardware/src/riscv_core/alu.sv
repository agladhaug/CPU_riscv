// Thoughts: 
// We can choose to not differentiate between func7 and func3 in the case 
// scenarios and just hard code all codes
// Or we can split up alu_sel into func7 and func3 as two inputs instead of one
// Or we can make he decoder give us a much more digestible format
// The ALU should be a generic arithmetic block, not an instruction decoder.

module alu #(
    parameter WIDTH = 32,
    parameter CONTROL_SIGNAL_WIDTH = 4,
    parameter LOG_WIDTH = $clog2(WIDTH)
)(
    input logic [WIDTH-1 : 0] A, 
    input logic [WIDTH-1 : 0] B,
    input logic [CONTROL_SIGNAL_WIDTH-1 : 0] alu_sel,
    output logic [WIDTH-1 : 0] alu_out
);
// TODO: Implement an ALU by matching the alu_sel signal to its corresponding 
// arithmetic function 
// Make both signed and unsigned numbers

    logic signed [WIDTH-1:0] s_A, s_B;
    assign s_A = A;
    assign s_B = B;

    always_comb begin
        alu_out = 32'd0;
        case (alu_sel)
            4'b0000: alu_out = A + B;                       // add
            4'b0001: alu_out = A << B[4:0];                  // sll
            4'b0010: alu_out = (s_A < s_B) ? 32'd1 : 32'd0; // slt
            4'b0011: alu_out = (A < B) ? 32'd1 : 32'd0;     // sltu
            4'b0100: alu_out = A ^ B;                       // xor
            4'b0101: alu_out = A >> B[4:0];                 // srl
            4'b0110: alu_out = A | B;                        // or
            4'b0111: alu_out = A & B;                       // and
            4'b1000: alu_out = A - B;                        // sub
            4'b1101: alu_out = s_A >>> B[4:0];               // sra
 
            default: alu_out = 32'd0;
        endcase
    end

endmodule
// We will name these bit stuff later

// Notice how theres no ##1 because this is in the same cycle. 
/*
assert property (@(posedge clk) disable iff (rst)
(alu_sel == ADD_ALU)|-> (alu_out == A + B)
);

assert property (@(posedge clk) disable iff (rst)
(alu_sel == SUB_ALU)|-> (alu_out == A - B)
);
*/
// sll verification I want to verify that as long as B is withing reach sll can be done.
// 
// assert property (@(posedge clk) disable iff(rst)
// (alu_sel == )

//endproperty 

