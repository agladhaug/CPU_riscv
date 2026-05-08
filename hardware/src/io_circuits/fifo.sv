// fifo.sv
// Author: Xander Steele
// Date: 02/25/26
// Description: Synchronous FIFO buffer using circular buffer 
//              with read and write pointers. Uses
//              extra pointer bit to distinguish full from empty.
//              Includes overflow and underflow protection.
module fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 32,
    parameter POINTER_WIDTH = $clog2(DEPTH)
) (
    input logic clk, rst,

    // Write side
    input logic wr_en,
    input logic [WIDTH-1:0] din,
    output logic full,

    // Read side
    input logic rd_en,
    output logic [WIDTH-1:0] dout,
    output logic empty
);

    // Internal storage
    logic [WIDTH-1:0] memory [DEPTH-1:0];

    // Pointers
    // Extra bit to distinguish full from empty:
    // when lower bits match and the MSBs differ => full
    // when pointers are equal => empty
    logic [POINTER_WIDTH:0] wr_ptr;
    logic [POINTER_WIDTH:0] wr_ptr_next;
    logic [POINTER_WIDTH:0] rd_ptr;
    logic [POINTER_WIDTH:0] rd_ptr_next;

    // Address extraction lower bits index into memory
    logic [POINTER_WIDTH-1:0] wr_addr;
    logic [POINTER_WIDTH-1:0] rd_addr;

    assign wr_addr = wr_ptr[POINTER_WIDTH-1:0];
    assign rd_addr = rd_ptr[POINTER_WIDTH-1:0];

    // Full and empty flags
    // Empty: pointers are exactly equal including MSB
    // Full:  lower bits match, but MSBs differ
    assign empty = (wr_ptr == rd_ptr);
    assign full  = (wr_addr == rd_addr) &&
                   (wr_ptr[POINTER_WIDTH] != rd_ptr[POINTER_WIDTH]);

    // Output 
    logic [WIDTH-1:0] dout_reg;
    assign dout = dout_reg;

    // Write enable, overflow protection
    logic do_write;
    assign do_write = wr_en && !full;

    // Read enable, underflow protection
    logic do_read;
    assign do_read = rd_en && !empty;

    // Next state combinational logic for write pointer
    always_comb begin
        if (rst) begin
            wr_ptr_next = '0;
        end
        else if (do_write) begin
            wr_ptr_next = wr_ptr + 1'b1;
        end
        else begin
            wr_ptr_next = wr_ptr;
        end
    end

    // Next state combinational logic for read pointer
    always_comb begin
        if (rst) begin
            rd_ptr_next = '0;
        end
        else if (do_read) begin
            rd_ptr_next = rd_ptr + 1'b1;
        end
        else begin
            rd_ptr_next = rd_ptr;
        end
    end
    //Sequential Logic: 
    // write pointer
    always_ff @(posedge clk) begin
        wr_ptr <= wr_ptr_next;
    end

    // read pointer 
    always_ff @(posedge clk) begin
        rd_ptr <= rd_ptr_next;
    end

    // memory write
    always_ff @(posedge clk) begin
        if (do_write) begin
            memory[wr_addr] <= din;
        end
    end

    // registered read output
    always_ff @(posedge clk) begin
        if (do_read) begin
            dout_reg <= memory[rd_addr];
        end
    end
    //SystemVerilog Assertions

    // Assertion 1: When FIFO is full, the write pointer does not change when wr_en is asserted
    full_no_write: assert property (
        @(posedge clk) disable iff (rst)
        (full && wr_en) |=>
            ($past(wr_ptr) == wr_ptr)
    );

    // Assertion 2: When FIFO is empty, the read pointer does not change when rd_en is asserted
    empty_no_read: assert property (
        @(posedge clk) disable iff (rst)
        (empty && rd_en) |=>
            ($past(rd_ptr) == rd_ptr)
    );

    // Assertion 3: When reset is asserted, the read and write pointers are set to 0, full is deasserted
    reset_check: assert property (
        @(posedge clk)
        rst |=> (rd_ptr == '0) && (wr_ptr == '0) && (!full)
    );
endmodule
