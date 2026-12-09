`default_nettype none

// Deal and draw five cards. Each card packs a two-bit suit and a rank from 2 to 14.
// The PRNG can offer a candidate whenever both ready signals are high.
module poker_dealer (
    input wire [2:0] core_state,
    input wire [4:0] core_held,
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire draw_mode,
    input wire [5:0] candidate,
    input wire prng_ready,
    output wire dealer_ready,
    output reg done,
    output wire [29:0] cards,
    output reg [2:0] slot,
    output wire slot_ready,
    output wire [5:0] slot_card
);

    // A held slot advances on its own. An open slot needs a usable candidate.
    wire busy = (core_state == 3'd1 || core_state == 3'd3) && !done;
    wire skip = core_held[slot];
    reg candidate_used;
    wire valid_rank = candidate[3:0] >= 4'd2 && candidate[3:0] <= 4'd14;
    wire candidate_usable = prng_ready && valid_rank && !candidate_used;
    assign dealer_ready = busy && !skip;
    wire accept_card = dealer_ready && candidate_usable;
    assign slot_ready = (busy && skip) || accept_card;
    wire [5:0] selected_card [0:4];
    wire [5:0] held_card = selected_card[0] | selected_card[1] | selected_card[2] |
                           selected_card[3] | selected_card[4];
    assign slot_card = skip ? held_card : candidate;

    // Check the current cards and the original hand so discards stay out of play.
    wire [29:0] original_cards;
    wire original_valid = core_state >= 3'd3;
    integer i;
    always @* begin
        candidate_used = 1'b0;
        for (i = 0; i < 5; i = i + 1) begin
            // Empty slots contain zero, which cannot equal an accepted rank.
            if (candidate == cards[i*6 +: 6]) candidate_used = 1'b1;
            if (original_valid) begin
                if (candidate == original_cards[i*6 +: 6]) candidate_used = 1'b1;
            end
        end
    end

    wire start_operation = start && !busy;
    // Snapshot the original hand on draw entry. Cards stay stable for the
    // entire high phase because the first draw slot advances on a later edge.
    stable_bank initial_hand_snapshot (
        .clk(clk), .enable(start_operation && draw_mode),
        .data(cards), .value(original_cards)
    );

    // Clear every slot on a new deal. Otherwise write only the accepted slot.
    wire new_hand = start_operation && !draw_mode;
    generate
        for (genvar bank = 0; bank < 5; bank = bank + 1) begin : card_storage
            wire selected = slot == bank;
            wire bank_clock;
            reg [5:0] card;
            clock_gate bank_gate (
                .clk(clk), .enable(new_hand || (accept_card && selected)),
                .gated_clk(bank_clock)
            );
            always @(posedge bank_clock or negedge rst_n) begin
                if (!rst_n) card <= 6'd0;
                else card <= new_hand ? 6'd0 : candidate;
            end
            assign cards[bank * 6 +: 6] = card;
            assign selected_card[bank] = selected ? card : 6'd0;
        end
    endgenerate

    // Walk slots in order and pulse done when the fifth card is ready.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            done <= 1'b0;
            slot <= 3'b0;
        end else begin
            done <= 1'b0;
            if (start_operation) begin
                slot <= 3'd0;
            end else if (slot_ready) begin
                if (slot == 3'd4) done <= 1'b1;
                else slot <= slot + 3'd1;
            end
        end
    end
endmodule

// Pulse-open storage for a bank whose D input is stable for the entire armed
// high phase. The low-phase enable latch prevents late high-phase pulses.
// Caller must prove input stability; this is not a general flip-flop replacement.
module stable_bank (
    input wire clk, input wire enable, input wire [29:0] data,
    output wire [29:0] value
);
`ifdef SYNTHESIS
    wire armed;
    gf180mcu_fd_sc_mcu7t5v0__latq_1 enable_latch(.D(enable),.E(~clk),.Q(armed));
    for(genvar bit_index=0;bit_index<30;bit_index=bit_index+1) begin:bits
        gf180mcu_fd_sc_mcu7t5v0__latq_1 data_latch(.D(data[bit_index]),.E(clk && armed),.Q(value[bit_index]));
    end
`else
    /* verilator lint_off LATCH */
    reg armed_model;
    reg [29:0] value_model;
    always @* if(!clk) armed_model=enable;
    always @* if(clk && armed_model) value_model=data;
    assign value=value_model;
    /* verilator lint_on LATCH */
`endif
endmodule

// Integrated clock gate: the enable is latched while the root clock is low.
module clock_gate(input wire clk,input wire enable,output wire gated_clk);
`ifdef SYNTHESIS
    gf180mcu_fd_sc_mcu7t5v0__icgtp_1 gate_cell(.CLK(clk),.E(enable),.TE(1'b0),.Q(gated_clk));
`else
    /* verilator lint_off LATCH */
    reg armed;
    always @* if(!clk) armed=enable;
    assign gated_clk=clk && armed;
    /* verilator lint_on LATCH */
`endif
endmodule
