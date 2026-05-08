// uart_transmitter.sv
// Author: Xander Steele
// Date: 2026-02-25
// Description: UART transmitter module. Receives 8-bit data via a
//              ready-valid interface and serializes it onto serial_out
//              using the UART protocol (start bit, 8 data bits LSB first,
//              stop bit). Baud rate timing is derived from CLOCK_FREQ
//              and BAUD_RATE parameters.

module uart_transmitter #(
    parameter CLOCK_FREQ = 125_000_000,
    parameter BAUD_RATE = 115_200)
(
    input logic clk,
    input logic reset,

    input logic [7:0] data_in,
    input logic data_in_valid,
    output logic data_in_ready,

    output logic serial_out
);
    // See diagram in the lab guide
    localparam  SYMBOL_EDGE_TIME    =   CLOCK_FREQ / BAUD_RATE;
    localparam  CLOCK_COUNTER_WIDTH =   $clog2(SYMBOL_EDGE_TIME);

    // Internal signals
    logic symbol_edge;
    logic start;
    logic tx_running;

    logic [9:0] tx_shift;
    logic [9:0] tx_shift_next;
    logic [3:0] bit_counter;
    logic [3:0] bit_counter_next;
    logic [CLOCK_COUNTER_WIDTH-1:0] clock_counter;
    logic [CLOCK_COUNTER_WIDTH-1:0] clock_counter_next;

    // Signal assignments

    // Goes high at every symbol edge
    /* verilator lint_off WIDTH */
    assign symbol_edge = (clock_counter == (SYMBOL_EDGE_TIME - 1));
    /* verilator lint_on WIDTH */

    // Goes high when start transmitting a new character
    assign start = data_in_valid && data_in_ready;

    // Goes high while transmitting a character
    assign tx_running = (bit_counter != 4'd0);

    // Outputs
    // When not transmitting, serial_out is high (idle)
    // When transmitting, serial_out is the LSB of shift register
    assign serial_out = tx_running ? tx_shift[0] : 1'b1;

    // Ready when not transmitting
    assign data_in_ready = !tx_running;

    // Next state combinational logic for clock counter
    always_comb begin
        if (reset || start || symbol_edge) begin
            clock_counter_next = '0;
        end
        else begin
            clock_counter_next = clock_counter + 1'b1;
        end
    end

    // Next state combinational logic for bit counter
    always_comb begin
        if (reset) begin
            bit_counter_next = 4'd0;
        end
        else if (start) begin
            bit_counter_next = 4'd10;
        end
        else if (symbol_edge && tx_running) begin
            bit_counter_next = bit_counter - 4'd1;
        end
        else begin
            bit_counter_next = bit_counter;
        end
    end

    // Next state combinational logic for shift register
    always_comb begin
        if (start) begin
            // Load shift register: {stop_bit, data[7:0], start_bit}
            tx_shift_next = {1'b1, data_in[7:0], 1'b0};
        end
        else if (symbol_edge && tx_running) begin
            // Shift right: shift out LSB, fill MSB with 1 (idle)
            tx_shift_next = {1'b1, tx_shift[9:1]};
        end
        else begin
            tx_shift_next = tx_shift;
        end
    end

    // Sequential logic

    // Clock counter register
    always_ff @(posedge clk) begin
        clock_counter <= clock_counter_next;
    end

    // Bit counter register
    always_ff @(posedge clk) begin
        bit_counter <= bit_counter_next;
    end

    // Shift register
    always_ff @(posedge clk) begin
        tx_shift <= tx_shift_next;
    end

    // SystemVerilog Assertions (SVA)

    // Assertion 1: When not transmitting, data_in_ready and serial_out should both be high.
    idle_check: assert property (
        @(posedge clk) disable iff (reset)
        (!tx_running) |-> (data_in_ready && serial_out)
    );

    /* Assertion 2: When transmitting, data_in_ready should be low for
                    exactly (CLOCK_FREQ / BAUD_RATE) * 10 cycles.
                    Check this by verifying that once data_in_ready
                    falls, it stays low for exactly SYMBOL_EDGE_TIME * 10
                    cycles and then goes high. */
    tx_duration_check: assert property (
        @(posedge clk) disable iff (reset)
        $fell(data_in_ready) |->
            (!data_in_ready) [*(SYMBOL_EDGE_TIME * 9 - 1)]
    );

endmodule
