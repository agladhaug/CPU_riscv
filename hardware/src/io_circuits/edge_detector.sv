module edge_detector #(
    parameter int WIDTH = 1
)(
    input wire clk,
    input wire [WIDTH-1:0] signal_in,
    output logic [WIDTH-1:0] edge_detect_pulse
);
    // TODO: implement a multi-bit edge detector that detects a rising edge of 'signal_in[x]'
    // and outputs a one-cycle pulse 'edge_detect_pulse[x]' at the next clock edge

    // Register to hold previous value of signal_in
    logic [WIDTH-1:0] signal_in_prev;

    // Combinational logic for edge detection (Rising edge)
    assign edge_detect_pulse = signal_in & ~signal_in_prev;

    // Sequential logic to store previous value
    always_ff @(posedge clk) begin
        signal_in_prev <= signal_in;
    end

endmodule
