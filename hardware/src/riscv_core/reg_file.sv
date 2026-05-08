module reg_file (
    input logic clk,
    input logic we,
    input logic [4:0] ra1, ra2, wa,
    input logic [31:0] wd,
    output logic [31:0] rd1, rd2
);
    parameter DEPTH = 32;
    logic [31:0] mem [0:31];
    //intialize to 0
    integer k;
    initial begin
        for (k = 0; k < DEPTH; k = k + 1) begin
            mem[k] = 32'd0;
        end
    end
    // Async Reads, assigns 0 if accessing x0
    assign rd1 = (ra1 == 5'd0) ? 32'd0 : mem[ra1];
    assign rd2 = (ra2 == 5'd0) ? 32'd0 : mem[ra2];
    
    // Sync Writes
    // Checks we as that is what tells us whether the control unit says this instruction writes to rd
    // wa check to never write to reg x0
    always @(posedge clk) begin
        if (we && wa != 5'd0) begin
            mem[wa] <= wd;
        end
    end
endmodule
