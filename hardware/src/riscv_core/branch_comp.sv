/*  branch_comp.sv
    Authors: Xander, Andrea
    Date: 04/01/2026
    Description: Branch comparator that compares two 32-bit values and produces equality (BrEq) and
    less-than (BrLT) flags. The BrUn input selects between signed
    and unsigned comparison for BrLT
*/

module branch_comp (
    input logic [31:0] rs1_data,
    input logic [31:0] rs2_data,
    input logic br_un,
    output logic br_eq,
    output logic br_lt
);

    // Equality comparison 
    assign br_eq = (rs1_data == rs2_data);

    // Less-than comparison
    // br_un 0 = signed
    // br_un 1 = unsigned
    assign br_lt = br_un ? (rs1_data < rs2_data): ($signed(rs1_data) < $signed(rs2_data));

endmodule