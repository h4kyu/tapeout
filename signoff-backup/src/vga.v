`default_nettype none

module vga #(parameter EXTERNAL_DIGITS=0) (
    input wire [19:0] credit_digits,
    input  wire [29:0] cards,
    input  wire [15:0] balance,
    input  wire [4:0]  held_cards,
    input  wire [2:0]  state,
    input  wire [3:0]  hand_category,
    input  wire [3:0]  result_category,
    input  wire [11:0] result_payout,
    input  wire        clk,
    input  wire        rst_n,
    output reg  [1:0]  red,
    output reg  [1:0]  green,
    output reg  [1:0]  blue,
    output wire        hsync,
    output wire        vsync
);

    reg [9:0] x;
    reg [9:0] y;

    wire h_raw = !((x >= 10'd656) && (x < 10'd752));
    wire v_raw = !((y >= 10'd490) && (y < 10'd492));

    wire visible = (x < 10'd640) && (y < 10'd480);

    wire end_line=x==799;
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) x<=0; else x<=end_line ? 0 : x+1'b1;
    end
    wire line_clock;
    clock_gate line_gate(.clk(clk),.enable(end_line),.gated_clk(line_clock));
    always @(posedge line_clock or negedge rst_n) begin
        if(!rst_n) y<=0; else y<=y==524 ? 0 : y+1'b1;
    end

    wire card_active;
    wire card_text_active;
    wire [5:0] card_glyph_id;
    wire [3:0] card_glyph_col;
    wire [3:0] card_glyph_row;
    wire card_red;

    card_faces hand_cards (
        .x(x), .y(y), .cards(cards), .card_active(card_active),
        .text_active(card_text_active), .glyph_id(card_glyph_id),
        .glyph_col(card_glyph_col), .glyph_row(card_glyph_row), .red_suit(card_red)
    );

    wire hold_text_active;
    wire [5:0] hold_glyph_id;
    wire [3:0] hold_glyph_col;
    wire [3:0] hold_glyph_row;

    hold_labels card_holds (
        .x(x), .y(y), .held_cards(held_cards),
        .text_active(hold_text_active), .glyph_id(hold_glyph_id),
        .glyph_col(hold_glyph_col), .glyph_row(hold_glyph_row)
    );

    wire footer_text_active;
    wire [5:0] footer_glyph_id;
    wire [3:0] footer_glyph_col;
    wire [3:0] footer_glyph_row;

    vga_footer #(.EXTERNAL_DIGITS(EXTERNAL_DIGITS)) footer (
        .credit_digits(credit_digits),
        .clk(clk), .rst_n(rst_n), .x(x), .y(y), .balance(balance),
        .state(state), .payout(result_payout),
        .text_active(footer_text_active), .glyph_id(footer_glyph_id),
        .glyph_col(footer_glyph_col), .glyph_row(footer_glyph_row), .pixel_x(), .pixel_y()
    );

    wire hand_text_active;
    wire hand_yellow;
    wire [5:0] hand_glyph_id;
    wire [3:0] hand_glyph_col;
    wire [3:0] hand_glyph_row;

    wire [3:0] live_category = state == 5 ? result_category : hand_category;

    hand_message hand_label (
        .x(x), .y(y), .state(state), .hand_type(live_category),
        .text_active(hand_text_active), .yellow(hand_yellow),
        .glyph_id(hand_glyph_id), .glyph_col(hand_glyph_col), .glyph_row(hand_glyph_row)
    );

    // Credits and results share the footer text request. All these text regions
    // are spatially separate from the card and hand-name regions.
    wire footer_zone = y >= 320;
    wire card_zone = y >= 163;
    wire hold_zone = y >= 128;
    wire [5:0] font_glyph_id = footer_zone ? footer_glyph_id :
                               card_zone ? card_glyph_id :
                               hold_zone ? hold_glyph_id : hand_glyph_id;
    wire [3:0] font_glyph_row = footer_zone ? footer_glyph_row :
                                card_zone ? card_glyph_row :
                                hold_zone ? hold_glyph_row : hand_glyph_row;
    wire [3:0] font_glyph_col = footer_zone ? footer_glyph_col :
                                card_zone ? card_glyph_col :
                                hold_zone ? hold_glyph_col : hand_glyph_col;
    wire font_active = (footer_text_active || hold_text_active ||
                        hand_text_active || card_text_active);
    wire font_yellow = footer_text_active || (hand_text_active && hand_yellow);
    // The text regions are vertically disjoint, and active glyph coordinates
    // are already bounded to 0..11 by every producer.
    wire font_card = card_text_active;
    // Stage the glyph request, its background, and both sync signals together.
    reg [5:0] glyph_id_q;
    reg [3:0] glyph_row_q, glyph_col_q;
    reg active_q, yellow_q, card_q, red_q, background_q, visible_q;
    reg h1,v1,h2,v2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin

            {active_q,yellow_q,card_q,red_q,background_q} <= 0;
            visible_q <= 1; h1<=1; v1<=1;
        end else begin

            {active_q,yellow_q,card_q,red_q,background_q,visible_q}
              <= {font_active,font_yellow,font_card,card_red,card_active,visible};
            h1<=h_raw; v1<=v_raw;
        end
    end
    always @(posedge clk) begin
        glyph_id_q<=font_glyph_id; glyph_row_q<=font_glyph_row; glyph_col_q<=font_glyph_col;
    end
    wire ink;
    font_ink text_font (
        .glyph_id(glyph_id_q), .glyph_row(glyph_row_q),
        .glyph_col(4'd11 - glyph_col_q), .ink(ink)
    );
    wire text_pixel=active_q && ink;
    reg [1:0] red_d,green_d,blue_d;
    always @* begin
        red_d   = 2'b00;
        green_d = 2'b00;
        blue_d  = 2'b00;

        if (visible_q) begin
            // Green background
            green_d = 2'b10;

            // Card geometry is owned by card_faces.v, even before a deal.
            if (background_q) begin
                red_d   = 2'b11;
                green_d = 2'b11;
                blue_d  = 2'b11;
            end

            // Text is drawn last so glyph pixels overwrite the table panels.
            if (text_pixel) begin
                red_d   = card_q ? (red_q ? 2'b11 : 2'b00) : 2'b11;
                green_d = card_q ? 2'b00 : 2'b11;
                blue_d  = card_q ? 2'b00 : (yellow_q ? 2'b00 : 2'b11);
            end
        end
    end

    assign hsync=h2;
    assign vsync=v2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {red,green,blue}<=6'b001000; h2<=1; v2<=1;
        end else begin
            {red,green,blue}<={red_d,green_d,blue_d}; h2<=h1; v2<=v1;
        end
    end
endmodule
