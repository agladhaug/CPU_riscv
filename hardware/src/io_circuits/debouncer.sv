module debouncer #(
    parameter int WIDTH              = 1,
    parameter int SAMPLE_CNT_MAX     = 62500,
    parameter int PULSE_CNT_MAX      = 200,
    parameter int WRAPPING_CNT_WIDTH = $clog2(SAMPLE_CNT_MAX),
    parameter int SAT_CNT_WIDTH      = $clog2(PULSE_CNT_MAX) + 1
) (
    input wire clk,
    input wire [WIDTH-1:0] glitchy_signal,
    output logic [WIDTH-1:0] debounced_signal
);
    // TODO: fill in neccesary logic to implement the wrapping counter and the saturating counters
    // Some initial code has been provided to you, but feel free to change it however you like
    // One wrapping counter is required, one saturating counter is needed for each bit of glitchy_signal
    // You need to think of the conditions for reseting, clock enable, etc. those registers
    // Refer to the block diagram in the spec

    
    // Wrapping counter for sample pulse generation
    logic [WRAPPING_CNT_WIDTH-1:0] wrapping_counter;

    // Sample pulse signal
    logic sample_pulse;

    // Saturating counter for each input bit
    logic [SAT_CNT_WIDTH-1:0] saturating_counter [WIDTH-1:0];

    // Sample pulse is high when wrapping counter reaches max
    // We make SAMPLE_CNT_MAX - 1, WRAPPING_CNT_WIDTH bits wide 
    assign sample_pulse = (wrapping_counter == WRAPPING_CNT_WIDTH'(SAMPLE_CNT_MAX - 1)); 

    // Debounced signal is high when saturating counter reaches max
    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : debounce_output
            assign debounced_signal[i] = (saturating_counter[i] == SAT_CNT_WIDTH'(PULSE_CNT_MAX));
        end
    endgenerate

    // Wrapping counter logic
    always @(posedge clk) begin
        if (sample_pulse) begin
            wrapping_counter <= '0;
        end
        else begin
            wrapping_counter <= wrapping_counter + 1'b1;
        end
    end

    // Saturating counter logic for each input bit
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : sat_counter_logic
            always @(posedge clk) begin
                if (sample_pulse) begin
                    if (glitchy_signal[i]) begin
                        // Increment if not saturated
                        if (saturating_counter[i] < SAT_CNT_WIDTH'(PULSE_CNT_MAX)) begin
                            saturating_counter[i] <= saturating_counter[i] + 1'b1;
                        end
                    end
                    else begin
                        // Reset counter when input is low
                        saturating_counter[i] <= '0;
                    end
                end
            end
        end
    endgenerate

    // Initialize counters for simulation
    initial begin
        wrapping_counter = '0;
        for (int j = 0; j < WIDTH; j = j + 1) begin
            saturating_counter[j] = '0;
        end
    end

// Assertions Andrea prep interview:
// If sample is low, saturatting counter should stay stable
generate
    for (genvar k = 0; k < WIDTH; k++) begin : sva_hold_when_no_sample
        assert property (@(posedge clk)
            !sample_pulse |=> $stable(saturating_counter[k])
        );
    end
endgenerate

// Output is only high when saturation counter is at max
generate
    for (genvar k = 0; k < WIDTH; k=k+1) begin : ouput_high_when_sat_cnt_max
        assert property (@(posedge clk) 
            debounced_signal[k] |-> (saturating_counter[k] == SAT_CNT_WIDTH'(PULSE_CNT_MAX))
        );
    end
endgenerate

// Sample_cnt resets at SAMPLE_CNT_MAX
assert property (@(posedge clk) 
    (wrapping_counter == WRAPPING_CNT_WIDTH'(SAMPLE_CNT_MAX-1)) |=> (wrapping_counter == 0)
);

    
endmodule
