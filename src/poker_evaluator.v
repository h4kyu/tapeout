`default_nettype none

// combinational five-card evaluator. Category increases with hand strength:
// 0 loss, 1 jacks+, 2 two pair, 3 trips, 4 straight, 5 flush,
// 6 full house, 7 quads, 8 straight flush, 9 royal flush
module poker_evaluator #(parameter DEALER_VALIDATED=0) (
    input wire [29:0] cards,
    output reg [3:0] category,
    output wire [11:0] payout
);
    wire [3:0] rank [0:4];
    wire [1:0] suit [0:4];
    wire [4:0] rank_equal [0:4];
    reg valid_hand, flush, straight;
    integer i, j;
    reg pair_found, trips_found, quads_found, two_pairs_found;
    reg high_pair;

    genvar a, b;
    generate
        for (a = 0; a < 5; a = a + 1) begin : card_fields
            assign rank[a] = cards[a * 6 +: 4];
            assign suit[a] = cards[a * 6 + 4 +: 2];
            for (b = 0; b < 5; b = b + 1) begin : comparisons
                // Only the ten unique pairs need rank comparators.
                if (a < b) begin : unique_pair
                    assign rank_equal[a][b] = (rank[a] == rank[b]);
                end else begin : unused_pair
                    assign rank_equal[a][b] = 1'b0;
                end
            end
        end
    endgenerate

    always @* begin
        valid_hand = 1'b1;
        flush = 1'b1;
        straight = 1'b0;
        pair_found = 1'b0;
        trips_found = 1'b0;
        quads_found = 1'b0;
        two_pairs_found = 1'b0;
        high_pair = 1'b0;
        for (i = 0; i < 5; i = i + 1) begin
            if (!DEALER_VALIDATED && (rank[i] < 2 || rank[i] > 14)) valid_hand = 1'b0;

            if (suit[i] != cards[5:4]) flush = 1'b0;
        end
        for (i = 0; i < 5; i = i + 1) begin
            for (j = i + 1; j < 5; j = j + 1) begin
                if (rank_equal[i][j]) begin
                    pair_found = 1'b1;
                    if (rank[i] >= 11) high_pair = 1'b1;
                    if (!DEALER_VALIDATED && suit[i] == suit[j]) valid_hand = 1'b0;
                end
            end
        end
        trips_found = trips_found | (rank_equal[0][1] & rank_equal[0][2]);
        trips_found = trips_found | (rank_equal[0][1] & rank_equal[0][3]);
        trips_found = trips_found | (rank_equal[0][1] & rank_equal[0][4]);
        trips_found = trips_found | (rank_equal[0][2] & rank_equal[0][3]);
        trips_found = trips_found | (rank_equal[0][2] & rank_equal[0][4]);
        trips_found = trips_found | (rank_equal[0][3] & rank_equal[0][4]);
        trips_found = trips_found | (rank_equal[1][2] & rank_equal[1][3]);
        trips_found = trips_found | (rank_equal[1][2] & rank_equal[1][4]);
        trips_found = trips_found | (rank_equal[1][3] & rank_equal[1][4]);
        trips_found = trips_found | (rank_equal[2][3] & rank_equal[2][4]);
        quads_found = quads_found | (rank_equal[0][1] & rank_equal[0][2] & rank_equal[0][3]);
        two_pairs_found = two_pairs_found | (rank_equal[0][1] & rank_equal[2][3]);
        two_pairs_found = two_pairs_found | (rank_equal[0][2] & rank_equal[1][3]);
        two_pairs_found = two_pairs_found | (rank_equal[0][3] & rank_equal[1][2]);
        quads_found = quads_found | (rank_equal[0][1] & rank_equal[0][2] & rank_equal[0][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][1] & rank_equal[2][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][2] & rank_equal[1][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][4] & rank_equal[1][2]);
        quads_found = quads_found | (rank_equal[0][1] & rank_equal[0][3] & rank_equal[0][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][1] & rank_equal[3][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][3] & rank_equal[1][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][4] & rank_equal[1][3]);
        quads_found = quads_found | (rank_equal[0][2] & rank_equal[0][3] & rank_equal[0][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][2] & rank_equal[3][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][3] & rank_equal[2][4]);
        two_pairs_found = two_pairs_found | (rank_equal[0][4] & rank_equal[2][3]);
        quads_found = quads_found | (rank_equal[1][2] & rank_equal[1][3] & rank_equal[1][4]);
        two_pairs_found = two_pairs_found | (rank_equal[1][2] & rank_equal[3][4]);
        two_pairs_found = two_pairs_found | (rank_equal[1][3] & rank_equal[2][4]);
        two_pairs_found = two_pairs_found | (rank_equal[1][4] & rank_equal[2][3]);
        straight = !pair_found && (((rank[0] >= 2 && rank[0] <= 6) && (rank[1] >= 2 && rank[1] <= 6) && (rank[2] >= 2 && rank[2] <= 6) && (rank[3] >= 2 && rank[3] <= 6) && (rank[4] >= 2 && rank[4] <= 6)) ||
            ((rank[0] >= 3 && rank[0] <= 7) && (rank[1] >= 3 && rank[1] <= 7) && (rank[2] >= 3 && rank[2] <= 7) && (rank[3] >= 3 && rank[3] <= 7) && (rank[4] >= 3 && rank[4] <= 7)) ||
            ((rank[0] >= 4 && rank[0] <= 8) && (rank[1] >= 4 && rank[1] <= 8) && (rank[2] >= 4 && rank[2] <= 8) && (rank[3] >= 4 && rank[3] <= 8) && (rank[4] >= 4 && rank[4] <= 8)) ||
            ((rank[0] >= 5 && rank[0] <= 9) && (rank[1] >= 5 && rank[1] <= 9) && (rank[2] >= 5 && rank[2] <= 9) && (rank[3] >= 5 && rank[3] <= 9) && (rank[4] >= 5 && rank[4] <= 9)) ||
            ((rank[0] >= 6 && rank[0] <= 10) && (rank[1] >= 6 && rank[1] <= 10) && (rank[2] >= 6 && rank[2] <= 10) && (rank[3] >= 6 && rank[3] <= 10) && (rank[4] >= 6 && rank[4] <= 10)) ||
            ((rank[0] >= 7 && rank[0] <= 11) && (rank[1] >= 7 && rank[1] <= 11) && (rank[2] >= 7 && rank[2] <= 11) && (rank[3] >= 7 && rank[3] <= 11) && (rank[4] >= 7 && rank[4] <= 11)) ||
            ((rank[0] >= 8 && rank[0] <= 12) && (rank[1] >= 8 && rank[1] <= 12) && (rank[2] >= 8 && rank[2] <= 12) && (rank[3] >= 8 && rank[3] <= 12) && (rank[4] >= 8 && rank[4] <= 12)) ||
            ((rank[0] >= 9 && rank[0] <= 13) && (rank[1] >= 9 && rank[1] <= 13) && (rank[2] >= 9 && rank[2] <= 13) && (rank[3] >= 9 && rank[3] <= 13) && (rank[4] >= 9 && rank[4] <= 13)) ||
            ((rank[0] >= 10 && rank[0] <= 14) && (rank[1] >= 10 && rank[1] <= 14) && (rank[2] >= 10 && rank[2] <= 14) && (rank[3] >= 10 && rank[3] <= 14) && (rank[4] >= 10 && rank[4] <= 14)) ||
            ((rank[0] <= 5 || rank[0] == 14) && (rank[1] <= 5 || rank[1] == 14) && (rank[2] <= 5 || rank[2] == 14) && (rank[3] <= 5 || rank[3] == 14) && (rank[4] <= 5 || rank[4] == 14)));
        category = 4'd0;
        if (valid_hand) begin
            if (flush && straight && rank[0] >= 10 && rank[1] >= 10 && rank[2] >= 10 && rank[3] >= 10 && rank[4] >= 10) begin
                category = 4'd9;
            end else if (flush && straight) begin
                category = 4'd8;
            end else if (quads_found) begin
                category = 4'd7;
            end else if (trips_found && two_pairs_found) begin
                category = 4'd6;
            end else if (flush) begin
                category = 4'd5;
            end else if (straight) begin
                category = 4'd4;
            end else if (trips_found) begin
                category = 4'd3;
            end else if (two_pairs_found) begin
                category = 4'd2;
            end else if (pair_found && high_pair) begin
                category = 4'd1;
            end
        end
    end

    poker_payout award(.category(category), .payout(payout));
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
