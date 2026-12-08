module debounce #(
    parameter integer DEBOUNCE_CYCLES = 500_000 // 20 ms at 25 MHz
) (
    input  wire button_in,
    output reg  button_out,
    input  wire clk,
    input  wire rst_n
);

    // Synchronize the external button before starting the debounce delay.
    reg button_in_sync1;
    reg button_in_sync2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            button_in_sync1 <= 1'b0;
            button_in_sync2 <= 1'b0;
        end else begin
            button_in_sync1 <= button_in;
            button_in_sync2 <= button_in_sync1;
        end
    end

    wire input_changed = button_in_sync2 != button_out;
    localparam USE_LFSR = DEBOUNCE_CYCLES == 500_000;

    if (USE_LFSR) begin : production_lfsr
        // The LFSR replaces a 19-bit decrementer. From zero it reaches
        // LFSR_TERMINAL_STATE after 499,999 shifts.
        localparam [18:0] LFSR_TAPS = 19'h40023;
        localparam [18:0] LFSR_TERMINAL_STATE = 19'h4d962;
        reg [18:0] lfsr;
        wire feedback = ~^(lfsr & LFSR_TAPS);
        wire at_terminal = lfsr == LFSR_TERMINAL_STATE;

        reg running;
        reg accept;
        wire clear_lfsr = !rst_n || !running;

        // accept saves the output signal for the next rising edge.
        // LFSR clears its state immediately, but the next rising edge still
        // uses the saved decision to update button_out.
        always @(negedge clk or negedge rst_n) begin
            if (!rst_n) begin
                running <= 1'b0;
                accept  <= 1'b0;
            end else begin
                running <= input_changed && !at_terminal;
                accept  <= input_changed && at_terminal;
            end
        end

        always @(posedge clk or posedge clear_lfsr) begin
            if (clear_lfsr)
                lfsr <= 19'b0;
            else
                lfsr <= {lfsr[17:0], feedback};
        end

        always @(posedge clk or negedge rst_n) begin
            if (!rst_n)
                button_out <= 1'b0;
            else if (accept)
                button_out <= button_in_sync2;
        end
    end else begin : binary_countdown
        localparam integer COUNTER_WIDTH = (DEBOUNCE_CYCLES > 1) ? $clog2(DEBOUNCE_CYCLES) : 1;
        localparam [COUNTER_WIDTH-1:0] RELOAD_COUNT = COUNTER_WIDTH'(DEBOUNCE_CYCLES - 1);
        reg [COUNTER_WIDTH-1:0] counter;

        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                counter    <= RELOAD_COUNT;
                button_out <= 1'b0;
            end else if (!input_changed) begin
                counter <= RELOAD_COUNT;
            end else if (counter == 0) begin
                counter    <= RELOAD_COUNT;
                button_out <= button_in_sync2;
            end else begin
                counter <= counter - 1'b1;
            end
        end
    end
endmodule
