`default_nettype none

// Gameplay evaluator. Reuse one scoring step on each completed slot so the
// final category is ready on the same edge as the fifth card.
module poker_stream_evaluator (
    input wire clk,
    input wire slot_ready,
    input wire [2:0] slot,
    input wire [5:0] slot_card,
    input wire [29:0] cards,
    output wire [3:0] category,
    output wire [11:0] payout
);
    reg [15:0] score;
    wire [15:0] next_score;
    poker_score_step step (
        .cards(cards), .slot(slot), .card(slot_card),
        .previous_score(score), .next_score(next_score)
    );

    // Slot zero starts a fresh score on both a deal and a draw, even if held.
    // The controller only uses the score after all five slots have advanced.
    wire score_clock;
    clock_gate score_gate (.clk(clk), .enable(slot_ready), .gated_clk(score_clock));
    always @(posedge score_clock)
        score <= next_score;

    poker_hand_category classify (.score(score), .category(category));
    poker_payout award (.category(category), .payout(payout));
endmodule

// Extend the score by one card. Earlier slots in cards already hold their
// final values for this pass. The current slot arrives directly from the dealer.
module poker_score_step (
    input wire [29:0] cards,
    input wire [2:0] slot,
    input wire [5:0] card,
    input wire [15:0] previous_score,
    output wire [15:0] next_score
);
    wire [9:0] previous_runs;
    wire flush, quads, trips, two_pairs, high_pair, pair_seen;
    assign {previous_runs, flush, quads, trips, two_pairs, high_pair, pair_seen} = previous_score;

    wire first = slot == 3'd0;
    wire [3:0] rank = card[3:0];

    // Only earlier slots can contribute to this card's matching rank group.
    wire [3:0] rank_matches;
    generate
        for (genvar i = 0; i < 4; i = i + 1) begin : match_rank
            localparam [2:0] EARLIER_SLOT = i;
            assign rank_matches[i] = (slot > EARLIER_SLOT) && (rank == cards[i*6 +: 4]);
        end
    endgenerate
    wire any_match = |rank_matches;
    wire first_half_match = |rank_matches[1:0];
    wire last_half_match = |rank_matches[3:2];
    wire first_half_both = &rank_matches[1:0];
    wire last_half_both = &rank_matches[3:2];
    wire two_matches = first_half_both || last_half_both || (first_half_match && last_half_match);
    wire three_matches = (first_half_both && last_half_match) || (last_half_both && first_half_match);

    // Exactly one earlier match creates a new pair. Matching an existing
    // pair instead promotes that rank to three or four of a kind.
    wire next_pair = any_match || (!first && pair_seen);
    wire next_two_pairs = !first && (two_pairs || (any_match && !two_matches && pair_seen));
    wire next_trips = two_matches || (!first && trips);
    wire next_quads = three_matches || (!first && quads);
    wire next_high_pair = (any_match && rank >= 4'd11) || (!first && high_pair);
    wire next_flush = first || (flush && card[5:4] == cards[5:4]);

    // Track each possible straight window. Window zero is A-2-3-4-5.
    // A repeated rank disqualifies a straight when the score is classified.
    wire [9:0] next_runs;
    generate
        for (genvar i = 0; i < 10; i = i + 1) begin : straight_window
            localparam [3:0] LOW = i + 1;
            localparam [3:0] HIGH = i + 5;
            wire inside_run = (i == 0) ? (rank <= 4'd5 || rank == 4'd14) :
                                             (rank >= LOW && rank <= HIGH);
            assign next_runs[i] = inside_run && (first || previous_runs[i]);
        end
    endgenerate

    assign next_score = {next_runs, next_flush, next_quads, next_trips,
                         next_two_pairs, next_high_pair, next_pair};
endmodule

// Select the strongest category. Window nine is 10-J-Q-K-A.
module poker_hand_category (
    input wire [15:0] score,
    output wire [3:0] category
);
    wire [9:0] runs;
    wire flush, quads, trips, two_pairs, high_pair, pair_seen;
    assign {runs, flush, quads, trips, two_pairs, high_pair, pair_seen} = score;

    wire straight = (|runs) && !pair_seen;
    assign category = (straight && flush && runs[9]) ? 4'd9 :
                      (straight && flush)           ? 4'd8 :
                      quads                         ? 4'd7 :
                      (trips && two_pairs)          ? 4'd6 :
                      flush                         ? 4'd5 :
                      straight                      ? 4'd4 :
                      trips                         ? 4'd3 :
                      two_pairs                     ? 4'd2 :
                      high_pair                     ? 4'd1 : 4'd0;
endmodule

// Fixed awards for the five-credit wager.
module poker_payout (
    input wire [3:0] category,
    output reg [11:0] payout
);
    always @* begin
        case (category)
            4'd1: payout = 12'd5;
            4'd2: payout = 12'd10;
            4'd3: payout = 12'd15;
            4'd4: payout = 12'd20;
            4'd5: payout = 12'd30;
            4'd6: payout = 12'd45;
            4'd7: payout = 12'd125;
            4'd8: payout = 12'd250;
            4'd9: payout = 12'd4000;
            default: payout = 12'd0;
        endcase
    end
endmodule
