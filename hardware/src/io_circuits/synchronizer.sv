module synchronizer #(parameter int WIDTH = 1) (
    input wire [WIDTH-1:0] async_signal,
    input wire clk,
    output logic [WIDTH-1:0] sync_signal
);
    // TODO: Create your 2 flip-flop synchronizer here
    // This module takes in a vector of WIDTH-bit asynchronous
    // (from different clock domain or not clocked, such as button press) signals
    // and should output a vector of WIDTH-bit synchronous signals
    // that are synchronized to the input clk
    
    // First FlipFlop
    logic [WIDTH-1:0] sync_stage;

    // Sequential Logic for double flipflop sync
    always_ff @(posedge clk) begin
        sync_stage <= async_signal;
        sync_signal <= sync_stage;
    end

    
endmodule
