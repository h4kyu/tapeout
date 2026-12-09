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
    wire [4:0] hand_pixel_x;
    wire [4:0] hand_pixel_y;

    wire [3:0] live_category = state == 5 ? result_category : hand_category;
    wire odd_name = live_category == 1 || live_category == 3 || live_category == 5 || live_category == 9;
    wire [3:0] name_px={x[4] ^ odd_name,x[3:1]};
    assign hand_pixel_x={1'b0,name_px};
    assign hand_pixel_y={1'b0,~y[4],y[3:1]};
    assign hand_yellow=state==4 || state==5;
    assign hand_text_active=live_category>=1 && live_category<=9 && (state==2 || state==4 || state==5) && y>=80 && y<104 && x>=64 && x<576 && name_px<12;
    wire [5:0] hand_glyph_id;
    // The name decoder uses the original 16-slot address space. Rebase it
    // around x=320 with 32-pixel slots and a half-slot offset for odd lengths.
    wire [3:0] name_slot=x[8:5] + (odd_name && !x[4] ? 4'd9 : 4'd10);
    wire name_wire0=live_category[2] ? 1'b1 : 1'b0;
    wire name_wire1=live_category[1] ? name_wire0 : 1'b1;
    wire name_wire2=live_category[2] ? 1'b0 : 1'b1;
    wire name_wire3=live_category[0] ? name_wire2 : name_wire1;
    wire name_wire4=live_category[1] ? name_wire0 : name_wire2;
    wire name_wire5=live_category[1] ? 1'b1 : 1'b0;
    wire name_wire6=live_category[0] ? name_wire5 : name_wire4;
    wire name_wire7=name_slot[3] ? name_wire6 : name_wire3;
    wire name_wire8=live_category[1] ? 1'b0 : name_wire0;
    wire name_wire9=name_slot[3] ? 1'b0 : name_wire8;
    wire name_wire10=name_slot[2] ? name_wire9 : name_wire7;
    wire name_wire11=live_category[3] ? 1'b0 : 1'b1;
    wire name_wire12=live_category[2] ? 1'b0 : name_wire11;
    wire name_wire13=live_category[1] ? 1'b1 : name_wire12;
    wire name_wire14=live_category[0] ? name_wire13 : name_wire2;
    wire name_wire15=name_slot[3] ? 1'b0 : name_wire14;
    wire name_wire16=live_category[1] ? 1'b0 : name_wire2;
    wire name_wire17=live_category[0] ? name_wire16 : name_wire5;
    wire name_wire18=live_category[1] ? name_wire0 : name_wire12;
    wire name_wire19=live_category[0] ? name_wire18 : 1'b0;
    wire name_wire20=name_slot[3] ? name_wire19 : name_wire17;
    wire name_wire21=name_slot[2] ? name_wire20 : name_wire15;
    wire name_wire22=name_slot[1] ? name_wire21 : name_wire10;
    wire name_wire23=live_category[3] ? 1'b1 : 1'b0;
    wire name_wire24=live_category[2] ? 1'b0 : name_wire23;
    wire name_wire25=live_category[1] ? 1'b0 : name_wire24;
    wire name_wire26=live_category[0] ? name_wire25 : name_wire2;
    wire name_wire27=live_category[1] ? 1'b0 : name_wire12;
    wire name_wire28=live_category[0] ? name_wire27 : name_wire16;
    wire name_wire29=name_slot[3] ? name_wire28 : name_wire26;
    wire name_wire30=live_category[1] ? 1'b1 : name_wire0;
    wire name_wire31=live_category[0] ? name_wire5 : name_wire30;
    wire name_wire32=name_slot[3] ? name_wire28 : name_wire31;
    wire name_wire33=name_slot[2] ? name_wire32 : name_wire29;
    wire name_wire34=live_category[1] ? name_wire0 : 1'b0;
    wire name_wire35=live_category[1] ? 1'b1 : name_wire24;
    wire name_wire36=live_category[0] ? name_wire35 : name_wire34;
    wire name_wire37=live_category[1] ? 1'b1 : name_wire2;
    wire name_wire38=live_category[0] ? name_wire37 : 1'b0;
    wire name_wire39=name_slot[3] ? name_wire38 : name_wire36;
    wire name_wire40=name_slot[2] ? name_wire39 : name_wire9;
    wire name_wire41=name_slot[1] ? name_wire40 : name_wire33;
    wire name_wire42=name_slot[0] ? name_wire41 : name_wire22;
    assign hand_glyph_id[0]=name_wire42;
    wire name_wire43=live_category[1] ? name_wire2 : name_wire24;
    wire name_wire44=live_category[0] ? name_wire43 : name_wire37;
    wire name_wire45=live_category[0] ? name_wire37 : name_wire4;
    wire name_wire46=name_slot[3] ? name_wire45 : name_wire44;
    wire name_wire47=live_category[0] ? 1'b0 : 1'b1;
    wire name_wire48=live_category[1] ? name_wire2 : 1'b0;
    wire name_wire49=live_category[0] ? name_wire48 : 1'b0;
    wire name_wire50=name_slot[3] ? name_wire49 : name_wire47;
    wire name_wire51=name_slot[2] ? name_wire50 : name_wire46;
    wire name_wire52=live_category[2] ? 1'b1 : name_wire23;
    wire name_wire53=live_category[1] ? 1'b0 : name_wire52;
    wire name_wire54=live_category[0] ? name_wire53 : name_wire34;
    wire name_wire55=live_category[0] ? name_wire5 : name_wire16;
    wire name_wire56=name_slot[3] ? name_wire55 : name_wire54;
    wire name_wire57=live_category[0] ? name_wire16 : name_wire30;
    wire name_wire58=live_category[0] ? 1'b0 : name_wire16;
    wire name_wire59=name_slot[3] ? name_wire58 : name_wire57;
    wire name_wire60=name_slot[2] ? name_wire59 : name_wire56;
    wire name_wire61=name_slot[1] ? name_wire60 : name_wire51;
    wire name_wire62=live_category[0] ? name_wire25 : name_wire1;
    wire name_wire63=live_category[0] ? name_wire27 : 1'b0;
    wire name_wire64=name_slot[3] ? name_wire63 : name_wire62;
    wire name_wire65=live_category[1] ? 1'b1 : name_wire52;
    wire name_wire66=live_category[0] ? name_wire65 : name_wire48;
    wire name_wire67=live_category[1] ? name_wire2 : name_wire12;
    wire name_wire68=live_category[0] ? name_wire67 : 1'b0;
    wire name_wire69=name_slot[3] ? name_wire68 : name_wire66;
    wire name_wire70=name_slot[2] ? name_wire69 : name_wire64;
    wire name_wire71=live_category[1] ? 1'b0 : 1'b1;
    wire name_wire72=live_category[0] ? name_wire8 : name_wire71;
    wire name_wire73=name_slot[3] ? 1'b0 : name_wire72;
    wire name_wire74=live_category[0] ? name_wire27 : name_wire71;
    wire name_wire75=live_category[0] ? name_wire5 : 1'b0;
    wire name_wire76=name_slot[3] ? name_wire75 : name_wire74;
    wire name_wire77=name_slot[2] ? name_wire76 : name_wire73;
    wire name_wire78=name_slot[1] ? name_wire77 : name_wire70;
    wire name_wire79=name_slot[0] ? name_wire78 : name_wire61;
    assign hand_glyph_id[1]=name_wire79;
    wire name_wire80=live_category[0] ? name_wire13 : name_wire30;
    wire name_wire81=live_category[0] ? name_wire27 : name_wire4;
    wire name_wire82=name_slot[3] ? name_wire81 : name_wire80;
    wire name_wire83=live_category[0] ? name_wire8 : name_wire16;
    wire name_wire84=name_slot[3] ? name_wire68 : name_wire83;
    wire name_wire85=name_slot[2] ? name_wire84 : name_wire82;
    wire name_wire86=live_category[0] ? name_wire53 : name_wire0;
    wire name_wire87=live_category[0] ? name_wire13 : 1'b0;
    wire name_wire88=name_slot[3] ? name_wire87 : name_wire86;
    wire name_wire89=live_category[0] ? name_wire16 : name_wire34;
    wire name_wire90=live_category[0] ? name_wire2 : name_wire16;
    wire name_wire91=name_slot[3] ? name_wire90 : name_wire89;
    wire name_wire92=name_slot[2] ? name_wire91 : name_wire88;
    wire name_wire93=name_slot[1] ? name_wire92 : name_wire85;
    wire name_wire94=live_category[0] ? 1'b0 : name_wire0;
    wire name_wire95=name_slot[3] ? name_wire28 : name_wire94;
    wire name_wire96=live_category[0] ? name_wire16 : 1'b0;
    wire name_wire97=name_slot[3] ? name_wire58 : name_wire96;
    wire name_wire98=name_slot[2] ? name_wire97 : name_wire95;
    wire name_wire99=live_category[2] ? 1'b1 : name_wire11;
    wire name_wire100=live_category[1] ? 1'b0 : name_wire99;
    wire name_wire101=live_category[0] ? name_wire100 : 1'b0;
    wire name_wire102=name_slot[3] ? 1'b0 : name_wire101;
    wire name_wire103=live_category[0] ? name_wire37 : 1'b1;
    wire name_wire104=live_category[0] ? name_wire13 : name_wire16;
    wire name_wire105=name_slot[3] ? name_wire104 : name_wire103;
    wire name_wire106=name_slot[2] ? name_wire105 : name_wire102;
    wire name_wire107=name_slot[1] ? name_wire106 : name_wire98;
    wire name_wire108=name_slot[0] ? name_wire107 : name_wire93;
    assign hand_glyph_id[2]=name_wire108;
    wire name_wire109=live_category[0] ? name_wire13 : 1'b1;
    wire name_wire110=name_slot[3] ? name_wire81 : name_wire109;
    wire name_wire111=live_category[0] ? name_wire8 : name_wire2;
    wire name_wire112=name_slot[3] ? name_wire49 : name_wire111;
    wire name_wire113=name_slot[2] ? name_wire112 : name_wire110;
    wire name_wire114=live_category[1] ? name_wire2 : name_wire0;
    wire name_wire115=live_category[0] ? name_wire13 : name_wire114;
    wire name_wire116=name_slot[3] ? name_wire87 : name_wire115;
    wire name_wire117=live_category[0] ? name_wire37 : name_wire16;
    wire name_wire118=name_slot[3] ? name_wire117 : name_wire89;
    wire name_wire119=name_slot[2] ? name_wire118 : name_wire116;
    wire name_wire120=name_slot[1] ? name_wire119 : name_wire113;
    wire name_wire121=live_category[0] ? name_wire25 : name_wire8;
    wire name_wire122=name_slot[3] ? name_wire104 : name_wire121;
    wire name_wire123=live_category[0] ? name_wire13 : name_wire5;
    wire name_wire124=name_slot[3] ? name_wire28 : name_wire123;
    wire name_wire125=name_slot[2] ? name_wire124 : name_wire122;
    wire name_wire126=live_category[0] ? name_wire100 : name_wire8;
    wire name_wire127=name_slot[3] ? 1'b0 : name_wire126;
    wire name_wire128=live_category[0] ? name_wire35 : name_wire16;
    wire name_wire129=name_slot[3] ? name_wire128 : name_wire57;
    wire name_wire130=name_slot[2] ? name_wire129 : name_wire127;
    wire name_wire131=name_slot[1] ? name_wire130 : name_wire125;
    wire name_wire132=name_slot[0] ? name_wire131 : name_wire120;
    assign hand_glyph_id[3]=name_wire132;
    wire name_wire133=live_category[0] ? name_wire18 : name_wire30;
    wire name_wire134=name_slot[3] ? name_wire117 : name_wire133;
    wire name_wire135=live_category[0] ? name_wire53 : 1'b1;
    wire name_wire136=name_slot[3] ? name_wire68 : name_wire135;
    wire name_wire137=name_slot[2] ? name_wire136 : name_wire134;
    wire name_wire138=name_slot[3] ? name_wire28 : 1'b1;
    wire name_wire139=live_category[0] ? name_wire25 : 1'b1;
    wire name_wire140=name_slot[3] ? name_wire128 : name_wire139;
    wire name_wire141=name_slot[2] ? name_wire140 : name_wire138;
    wire name_wire142=name_slot[1] ? name_wire141 : name_wire137;
    wire name_wire143=live_category[0] ? name_wire8 : name_wire1;
    wire name_wire144=name_slot[3] ? name_wire55 : name_wire143;
    wire name_wire145=name_slot[3] ? name_wire55 : name_wire86;
    wire name_wire146=name_slot[2] ? name_wire145 : name_wire144;
    wire name_wire147=live_category[1] ? 1'b1 : name_wire99;
    wire name_wire148=live_category[0] ? name_wire147 : name_wire16;
    wire name_wire149=name_slot[3] ? 1'b0 : name_wire148;
    wire name_wire150=name_slot[3] ? name_wire4 : name_wire103;
    wire name_wire151=name_slot[2] ? name_wire150 : name_wire149;
    wire name_wire152=name_slot[1] ? name_wire151 : name_wire146;
    wire name_wire153=name_slot[0] ? name_wire152 : name_wire142;
    assign hand_glyph_id[4]=name_wire153;
    wire name_wire154=live_category[0] ? name_wire25 : 1'b0;
    wire name_wire155=name_slot[3] ? 1'b0 : name_wire154;
    wire name_wire156=name_slot[2] ? 1'b0 : name_wire155;
    wire name_wire157=name_slot[1] ? 1'b0 : name_wire156;
    wire name_wire158=live_category[0] ? 1'b0 : name_wire48;
    wire name_wire159=name_slot[3] ? 1'b0 : name_wire158;
    wire name_wire160=name_slot[2] ? 1'b0 : name_wire159;
    wire name_wire161=name_slot[1] ? 1'b0 : name_wire160;
    wire name_wire162=name_slot[0] ? name_wire161 : name_wire157;
    assign hand_glyph_id[5]=name_wire162;
    function [3:0] scale20;
        input [4:0] pixel;
        begin
            case (pixel)
                5'd0, 5'd1: scale20 = 4'd0;
                5'd2, 5'd3: scale20 = 4'd1;
                5'd4: scale20 = 4'd2;
                5'd5, 5'd6: scale20 = 4'd3;
                5'd7, 5'd8: scale20 = 4'd4;
                5'd9: scale20 = 4'd5;
                5'd10, 5'd11: scale20 = 4'd6;
                5'd12, 5'd13: scale20 = 4'd7;
                5'd14: scale20 = 4'd8;
                5'd15, 5'd16: scale20 = 4'd9;
                5'd17, 5'd18: scale20 = 4'd10;
                5'd19: scale20 = 4'd11;
                default: scale20 = 4'd0;
            endcase
        end
    endfunction
    wire [3:0] hand_glyph_col=hand_pixel_x[3:0];
    wire [3:0] hand_glyph_row=hand_pixel_y[3:0];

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
