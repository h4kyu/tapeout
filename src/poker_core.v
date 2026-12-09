`default_nettype none

// core digital logic implementation
module poker_core #(parameter SPACED_CREDITS=0) (
    output wire [3:0] hand_type,
    output wire [19:0] credit_digits,
    input wire clk,
    input wire rst_n,
    input wire deal_draw_pulse, 
    input wire [4:0] hold_mask, 
    input wire [5:0] candidate,
    input wire prng_ready,
    output wire dealer_ready,
    output wire [29:0] cards,
    output reg [4:0] held_cards,
    output reg [2:0] state,
    output wire [15:0] balance,
    output wire [11:0] result_payout,
    output wire can_deal
);

    localparam IDLE = 3'd0, 
               DEALING = 3'd1, 
               HOLD = 3'd2,
               DRAWING = 3'd3, 
               EVALUATE = 3'd4, 
               RESULT = 3'd5;

    wire dealer_done;
    wire funded;
    assign can_deal = (state == IDLE || state == RESULT) && funded;
    wire start_draw = deal_draw_pulse && state == HOLD;
    wire wallet_pending;
    wire start_deal;

    generate
        if (SPACED_CREDITS) begin : spaced_deal
            assign start_deal = deal_draw_pulse && can_deal;
        end else begin : fast_deal
            // A fast button pulse may arrive before the previous award commits.
            // Remember that deal and start it once the wallet is ready.
            wire deal_requested = deal_draw_pulse && can_deal;
            reg pending_deal;
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) pending_deal <= 1'b0;
                else pending_deal <= wallet_pending && (deal_requested || pending_deal);
            end
            assign start_deal = !wallet_pending && (deal_requested || pending_deal);
        end
    endgenerate

    // The dealer emits one scoring step for each held or newly accepted card.
    wire [2:0] slot;
    wire slot_ready;
    wire [5:0] slot_card;
    poker_dealer dealer (
        .core_state(state), .core_held(held_cards),
        .clk(clk), .rst_n(rst_n), .start(start_deal || start_draw),
        .draw_mode(start_draw),
        .candidate(candidate), .prng_ready(prng_ready),
        .dealer_ready(dealer_ready),
        .done(dealer_done), .cards(cards),
        .slot(slot), .slot_ready(slot_ready), .slot_card(slot_card)
    );

    // The evaluator has scored all five slots in HOLD, EVALUATE, and RESULT.
    wire [11:0] award_amount;
    poker_stream_evaluator evaluator (
        .clk(clk), .slot_ready(slot_ready), .slot(slot), .slot_card(slot_card),
        .cards(cards), .category(hand_type), .payout(award_amount)
    );
    assign result_payout = (state == RESULT) ? award_amount : 12'd0;

    // Keep the wallet instance under the decimal account hierarchy.
    generate
        begin : decimal_account
            wire [15:0] observed_balance;
            poker_wallet wallet (
                .clk(clk), .rst_n(rst_n), .bet(start_deal),
                .award(state == EVALUATE), .hand_type(hand_type), .result(state == RESULT),
                .funded(funded), .balance(observed_balance), .displayed(credit_digits),
                .pending(wallet_pending)
            );
            assign balance = observed_balance;
        end
    endgenerate

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            held_cards <= 5'b0;

        end else begin
            case (state)
                IDLE, RESULT: if (start_deal) begin
                    held_cards <= 5'b0;
        
                    state <= DEALING;
                end
                DEALING: if (dealer_done) state <= HOLD;
                HOLD: begin
                    held_cards <= hold_mask;
                    if (start_draw) state <= DRAWING;
                end
                DRAWING: if (dealer_done) state <= EVALUATE;
                EVALUATE: begin

                    state <= RESULT;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

// Keep the committed balance in the same decimal representation used on screen.
// An action takes effect immediately for gameplay. The displayed amount
// commits as a unit five clocks later.
module poker_wallet(
    input wire clk, rst_n, bet, award,
    input wire [3:0] hand_type, input wire result,
    output wire funded, output wire [15:0] balance, output wire [19:0] displayed,
    output wire pending
);
    localparam [2:0] TENS = 3'd5,
                     HUNDREDS = 3'd4,
                     THOUSANDS = 3'd3,
                     TEN_THOUSANDS = 3'd2,
                     COMMIT = 3'd1;

    reg [2:0] remaining;
    wire [3:0] operation = result ? hand_type : 4'd10;
    reg [16:0] account; // Four full decimal digits plus the 0/5 units bit
    wire spend = operation == 10;
    wire units = spend || operation == 1 || operation == 3 ||
                 operation == 6 || operation == 7;
    // Returns the requested decimal digit of the payout defined in poker_payout.
    function automatic [3:0] award_digit(input [3:0] award_code, input [2:0] digit_step);
        begin
            award_digit = 4'd0;
            case (digit_step)
                TENS: case (award_code)
                    4'd2, 4'd3: award_digit = 4'd1;
                    4'd4, 4'd7: award_digit = 4'd2;
                    4'd5: award_digit = 4'd3;
                    4'd6: award_digit = 4'd4;
                    4'd8: award_digit = 4'd5;
                    default: award_digit = 4'd0;
                endcase
                HUNDREDS: case (award_code)
                    4'd7: award_digit = 4'd1;
                    4'd8: award_digit = 4'd2;
                    default: award_digit = 4'd0;
                endcase
                THOUSANDS: if (award_code == 4'd9) award_digit = 4'd4;
                default: award_digit = 4'd0;
            endcase
        end
    endfunction

    reg [3:0] src_digit,increment;
    always @* begin
        case (remaining)
            TENS:          src_digit = account[4:1];
            HUNDREDS:      src_digit = account[8:5];
            THOUSANDS:     src_digit = account[12:9];
            TEN_THOUSANDS: src_digit = account[16:13];
            default:       src_digit = 4'd0;
        endcase
        if (spend) increment = 4'd9;
        else increment = award_digit(operation, remaining);
    end

    reg carry;
    wire [4:0] raw = {1'b0, src_digit} + increment
                     + ((remaining == TENS) ? account[0] && units : carry);
    wire spill=raw>=10;
    wire [3:0] prepared=raw[3:0]+(spill ? 4'd6 : 4'd0);
    always @(posedge clk) carry<=spill;
    // Reuse the BCD adder for four clocks, then commit all digits together.
    reg [15:0] temp;
    wire work_clock;
    clock_gate add_gate(.clk(clk), .enable(remaining >= TEN_THOUSANDS && remaining <= TENS),
                        .gated_clk(work_clock));
    always @(posedge work_clock)
        temp <= {prepared, temp[15:4]};
    localparam [16:0] MAX_CREDITS={16'h6553,1'b1};
    wire [16:0] trial={temp,account[0]^units};
    wire [16:0] adjusted=(trial>MAX_CREDITS) ? MAX_CREDITS : trial;

    assign pending = remaining != 0;
    assign funded = !pending ? |account : !spend || (|account[16:1]);
    // The immediate binary balance is an observation port. In the production
    // netlist only the decimal display and affordability predicate have loads.
    wire [15:0] committed_binary = account[16:13] * 16'd10000 + account[12:9] * 16'd1000
                       + account[8:5] * 16'd100 + account[4:1] * 16'd10
                       + (account[0] ? 16'd5 : 0);
    reg [15:0] delta;
    always @* begin
        if (spend) delta = 16'hfffb;
        else begin
            delta = award_digit(operation, THOUSANDS) * 16'd1000
                  + award_digit(operation, HUNDREDS) * 16'd100
                  + award_digit(operation, TENS) * 16'd10;
            if (units) delta = delta + 16'd5;
        end
    end
    wire [16:0] pending_balance = {1'b0, committed_binary} + {1'b0, delta};
    // binary value exposed for testing
    assign balance = !pending ? committed_binary :
                     (!spend && pending_balance[16]) ? 16'hffff : pending_balance[15:0];
    assign displayed = {account[16:1],1'b0,account[0],1'b0,account[0]};
    
    wire commit_clock;
    clock_gate account_gate(.clk(clk), .enable(remaining == COMMIT), .gated_clk(commit_clock));
    always @(posedge commit_clock or negedge rst_n) begin
        if (!rst_n) account <= {16'h0010,1'b0};
        else account <= adjusted;
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) remaining <= 3'd0;
        else if (bet || (award && hand_type != 0)) begin
            remaining <= TENS;
        end else if (pending) remaining <= remaining - 1'b1;
    end
endmodule
