`default_nettype none

// Card rectangles, rank indices, center pips, and face-card glyph requests. One card is selected by the
// current pixel; all five cards share the sole font ROM in vga.v.
module card_faces (
    input wire [9:0] x,
    input wire [9:0] y,
    input wire [29:0] cards,
    output reg card_active,
    output reg text_active,
    output reg [5:0] character,
    output wire [3:0] glyph_col,
    output wire [3:0] glyph_row,
    output wire red_suit
);
    reg [5:0] selected_card;
    wire [6:0] column_x;
    wire [2:0] slot;
    wire valid_column;
    card_column_mapper card_column(.x(x), .local_x(column_x), .slot(slot), .valid_column(valid_column));
    always @* begin
        card_active = valid_column && column_x < 7'd110 && y >= 163 && y < 317;
        case (slot)
            0: selected_card=cards[5:0];
            1: selected_card=cards[11:6];
            2: selected_card=cards[17:12];
            3: selected_card=cards[23:18];
            4: selected_card=cards[29:24];
            default: selected_card=0;
        endcase
    end

    wire [3:0] rank = selected_card[3:0];
    wire valid_card = (rank >= 4'd2 && rank <= 4'd14);
    // Suit encoding is C/D/H/S = 0/1/2/3: 1 and 2 are red.
    assign red_suit = selected_card[5] ^ selected_card[4];

    function [5:0] rank_character;
        input [3:0] card_rank;
        begin
            case (card_rank)
                4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7, 4'd8, 4'd9:
                    rank_character = 6'd1 + {2'b00, card_rank};
                4'd11: rank_character = 6'd20; // J
                4'd12: rank_character = 6'd27; // Q
                4'd13: rank_character = 6'd21; // K
                4'd14: rank_character = 6'd11; // A
                default: rank_character = 6'd0;
            endcase
        end
    endfunction

    wire ten = rank == 10;
    // The 48-pixel rank and suit have a 16-pixel gap and equal top/bottom margins.
    wire glyph_region = x[6:0]>=40 && x[6:0]<88;
    wire rank_glyph_region = y>=184 && y<232 && (ten ? x[6:0]>=16 && x[6:0]<112 : glyph_region);
    wire suit_glyph_region = y>=248 && y<296 && glyph_region;
    // For 10 (double digit), whether we're on the first digit
    wire first_digit = x[6:0] < 64;
    always @* begin
        text_active = card_active && valid_card && (rank_glyph_region || suit_glyph_region);
        character = suit_glyph_region ? 37 + selected_card[5:4] :
                    ten ? (first_digit ? 2 : 1) : rank_character(rank);
    end
    assign glyph_col = ten && rank_glyph_region ? (first_digit ? x[5:2]-4'd4 : x[5:2]) : x[5:2]-4'd10;
    assign glyph_row = y[5:2]-4'd14;
endmodule

// Map screen x to one of five 128-pixel slots and offset by the card's left margin.
module card_column_mapper (
    input  wire [9:0] x,
    output wire [6:0] local_x,
    output wire [2:0] slot,
    output wire       valid_column
);
    assign slot = x[9:7];
    assign local_x = x[6:0] - 7'd9;
    assign valid_column = x < 640;
endmodule
