`default_nettype none

// Request glyph pixels for the centered, 2x hand name above the cards.
module hand_message (
    input wire [9:0] x,
    input wire [9:0] y,
    input wire [2:0] state,
    input wire [3:0] hand_type,
    output wire text_active,
    output wire yellow,
    output wire [5:0] glyph_id,
    output wire [3:0] glyph_col,
    output wire [3:0] glyph_row
);
    localparam [2:0] HOLD = 3'd2, EVALUATE = 3'd4, RESULT = 3'd5;

    wire odd_name = hand_type == 1 || hand_type == 3 || hand_type == 5 || hand_type == 9;
    assign glyph_col = {x[4] ^ odd_name, x[3:1]};
    assign glyph_row = {~y[4], y[3:1]};
    assign yellow = state == EVALUATE || state == RESULT;
    assign text_active = hand_type >= 1 && hand_type <= 9 && (state == HOLD || yellow)
                         && y >= 80 && y < 104 && x >= 64 && x < 576 && glyph_col < 12;

    // The name decoder uses the original 16-slot address space. Rebase it
    // around x=320 with 32-pixel slots and a half-slot offset for odd lengths.
    wire [3:0] name_slot=x[8:5] + (odd_name && !x[4] ? 4'd9 : 4'd10);
    wire name_wire0=hand_type[2] ? 1'b1 : 1'b0;
    wire name_wire1=hand_type[1] ? name_wire0 : 1'b1;
    wire name_wire2=hand_type[2] ? 1'b0 : 1'b1;
    wire name_wire3=hand_type[0] ? name_wire2 : name_wire1;
    wire name_wire4=hand_type[1] ? name_wire0 : name_wire2;
    wire name_wire5=hand_type[1] ? 1'b1 : 1'b0;
    wire name_wire6=hand_type[0] ? name_wire5 : name_wire4;
    wire name_wire7=name_slot[3] ? name_wire6 : name_wire3;
    wire name_wire8=hand_type[1] ? 1'b0 : name_wire0;
    wire name_wire9=name_slot[3] ? 1'b0 : name_wire8;
    wire name_wire10=name_slot[2] ? name_wire9 : name_wire7;
    wire name_wire11=hand_type[3] ? 1'b0 : 1'b1;
    wire name_wire12=hand_type[2] ? 1'b0 : name_wire11;
    wire name_wire13=hand_type[1] ? 1'b1 : name_wire12;
    wire name_wire14=hand_type[0] ? name_wire13 : name_wire2;
    wire name_wire15=name_slot[3] ? 1'b0 : name_wire14;
    wire name_wire16=hand_type[1] ? 1'b0 : name_wire2;
    wire name_wire17=hand_type[0] ? name_wire16 : name_wire5;
    wire name_wire18=hand_type[1] ? name_wire0 : name_wire12;
    wire name_wire19=hand_type[0] ? name_wire18 : 1'b0;
    wire name_wire20=name_slot[3] ? name_wire19 : name_wire17;
    wire name_wire21=name_slot[2] ? name_wire20 : name_wire15;
    wire name_wire22=name_slot[1] ? name_wire21 : name_wire10;
    wire name_wire23=hand_type[3] ? 1'b1 : 1'b0;
    wire name_wire24=hand_type[2] ? 1'b0 : name_wire23;
    wire name_wire25=hand_type[1] ? 1'b0 : name_wire24;
    wire name_wire26=hand_type[0] ? name_wire25 : name_wire2;
    wire name_wire27=hand_type[1] ? 1'b0 : name_wire12;
    wire name_wire28=hand_type[0] ? name_wire27 : name_wire16;
    wire name_wire29=name_slot[3] ? name_wire28 : name_wire26;
    wire name_wire30=hand_type[1] ? 1'b1 : name_wire0;
    wire name_wire31=hand_type[0] ? name_wire5 : name_wire30;
    wire name_wire32=name_slot[3] ? name_wire28 : name_wire31;
    wire name_wire33=name_slot[2] ? name_wire32 : name_wire29;
    wire name_wire34=hand_type[1] ? name_wire0 : 1'b0;
    wire name_wire35=hand_type[1] ? 1'b1 : name_wire24;
    wire name_wire36=hand_type[0] ? name_wire35 : name_wire34;
    wire name_wire37=hand_type[1] ? 1'b1 : name_wire2;
    wire name_wire38=hand_type[0] ? name_wire37 : 1'b0;
    wire name_wire39=name_slot[3] ? name_wire38 : name_wire36;
    wire name_wire40=name_slot[2] ? name_wire39 : name_wire9;
    wire name_wire41=name_slot[1] ? name_wire40 : name_wire33;
    wire name_wire42=name_slot[0] ? name_wire41 : name_wire22;
    assign glyph_id[0]=name_wire42;
    wire name_wire43=hand_type[1] ? name_wire2 : name_wire24;
    wire name_wire44=hand_type[0] ? name_wire43 : name_wire37;
    wire name_wire45=hand_type[0] ? name_wire37 : name_wire4;
    wire name_wire46=name_slot[3] ? name_wire45 : name_wire44;
    wire name_wire47=hand_type[0] ? 1'b0 : 1'b1;
    wire name_wire48=hand_type[1] ? name_wire2 : 1'b0;
    wire name_wire49=hand_type[0] ? name_wire48 : 1'b0;
    wire name_wire50=name_slot[3] ? name_wire49 : name_wire47;
    wire name_wire51=name_slot[2] ? name_wire50 : name_wire46;
    wire name_wire52=hand_type[2] ? 1'b1 : name_wire23;
    wire name_wire53=hand_type[1] ? 1'b0 : name_wire52;
    wire name_wire54=hand_type[0] ? name_wire53 : name_wire34;
    wire name_wire55=hand_type[0] ? name_wire5 : name_wire16;
    wire name_wire56=name_slot[3] ? name_wire55 : name_wire54;
    wire name_wire57=hand_type[0] ? name_wire16 : name_wire30;
    wire name_wire58=hand_type[0] ? 1'b0 : name_wire16;
    wire name_wire59=name_slot[3] ? name_wire58 : name_wire57;
    wire name_wire60=name_slot[2] ? name_wire59 : name_wire56;
    wire name_wire61=name_slot[1] ? name_wire60 : name_wire51;
    wire name_wire62=hand_type[0] ? name_wire25 : name_wire1;
    wire name_wire63=hand_type[0] ? name_wire27 : 1'b0;
    wire name_wire64=name_slot[3] ? name_wire63 : name_wire62;
    wire name_wire65=hand_type[1] ? 1'b1 : name_wire52;
    wire name_wire66=hand_type[0] ? name_wire65 : name_wire48;
    wire name_wire67=hand_type[1] ? name_wire2 : name_wire12;
    wire name_wire68=hand_type[0] ? name_wire67 : 1'b0;
    wire name_wire69=name_slot[3] ? name_wire68 : name_wire66;
    wire name_wire70=name_slot[2] ? name_wire69 : name_wire64;
    wire name_wire71=hand_type[1] ? 1'b0 : 1'b1;
    wire name_wire72=hand_type[0] ? name_wire8 : name_wire71;
    wire name_wire73=name_slot[3] ? 1'b0 : name_wire72;
    wire name_wire74=hand_type[0] ? name_wire27 : name_wire71;
    wire name_wire75=hand_type[0] ? name_wire5 : 1'b0;
    wire name_wire76=name_slot[3] ? name_wire75 : name_wire74;
    wire name_wire77=name_slot[2] ? name_wire76 : name_wire73;
    wire name_wire78=name_slot[1] ? name_wire77 : name_wire70;
    wire name_wire79=name_slot[0] ? name_wire78 : name_wire61;
    assign glyph_id[1]=name_wire79;
    wire name_wire80=hand_type[0] ? name_wire13 : name_wire30;
    wire name_wire81=hand_type[0] ? name_wire27 : name_wire4;
    wire name_wire82=name_slot[3] ? name_wire81 : name_wire80;
    wire name_wire83=hand_type[0] ? name_wire8 : name_wire16;
    wire name_wire84=name_slot[3] ? name_wire68 : name_wire83;
    wire name_wire85=name_slot[2] ? name_wire84 : name_wire82;
    wire name_wire86=hand_type[0] ? name_wire53 : name_wire0;
    wire name_wire87=hand_type[0] ? name_wire13 : 1'b0;
    wire name_wire88=name_slot[3] ? name_wire87 : name_wire86;
    wire name_wire89=hand_type[0] ? name_wire16 : name_wire34;
    wire name_wire90=hand_type[0] ? name_wire2 : name_wire16;
    wire name_wire91=name_slot[3] ? name_wire90 : name_wire89;
    wire name_wire92=name_slot[2] ? name_wire91 : name_wire88;
    wire name_wire93=name_slot[1] ? name_wire92 : name_wire85;
    wire name_wire94=hand_type[0] ? 1'b0 : name_wire0;
    wire name_wire95=name_slot[3] ? name_wire28 : name_wire94;
    wire name_wire96=hand_type[0] ? name_wire16 : 1'b0;
    wire name_wire97=name_slot[3] ? name_wire58 : name_wire96;
    wire name_wire98=name_slot[2] ? name_wire97 : name_wire95;
    wire name_wire99=hand_type[2] ? 1'b1 : name_wire11;
    wire name_wire100=hand_type[1] ? 1'b0 : name_wire99;
    wire name_wire101=hand_type[0] ? name_wire100 : 1'b0;
    wire name_wire102=name_slot[3] ? 1'b0 : name_wire101;
    wire name_wire103=hand_type[0] ? name_wire37 : 1'b1;
    wire name_wire104=hand_type[0] ? name_wire13 : name_wire16;
    wire name_wire105=name_slot[3] ? name_wire104 : name_wire103;
    wire name_wire106=name_slot[2] ? name_wire105 : name_wire102;
    wire name_wire107=name_slot[1] ? name_wire106 : name_wire98;
    wire name_wire108=name_slot[0] ? name_wire107 : name_wire93;
    assign glyph_id[2]=name_wire108;
    wire name_wire109=hand_type[0] ? name_wire13 : 1'b1;
    wire name_wire110=name_slot[3] ? name_wire81 : name_wire109;
    wire name_wire111=hand_type[0] ? name_wire8 : name_wire2;
    wire name_wire112=name_slot[3] ? name_wire49 : name_wire111;
    wire name_wire113=name_slot[2] ? name_wire112 : name_wire110;
    wire name_wire114=hand_type[1] ? name_wire2 : name_wire0;
    wire name_wire115=hand_type[0] ? name_wire13 : name_wire114;
    wire name_wire116=name_slot[3] ? name_wire87 : name_wire115;
    wire name_wire117=hand_type[0] ? name_wire37 : name_wire16;
    wire name_wire118=name_slot[3] ? name_wire117 : name_wire89;
    wire name_wire119=name_slot[2] ? name_wire118 : name_wire116;
    wire name_wire120=name_slot[1] ? name_wire119 : name_wire113;
    wire name_wire121=hand_type[0] ? name_wire25 : name_wire8;
    wire name_wire122=name_slot[3] ? name_wire104 : name_wire121;
    wire name_wire123=hand_type[0] ? name_wire13 : name_wire5;
    wire name_wire124=name_slot[3] ? name_wire28 : name_wire123;
    wire name_wire125=name_slot[2] ? name_wire124 : name_wire122;
    wire name_wire126=hand_type[0] ? name_wire100 : name_wire8;
    wire name_wire127=name_slot[3] ? 1'b0 : name_wire126;
    wire name_wire128=hand_type[0] ? name_wire35 : name_wire16;
    wire name_wire129=name_slot[3] ? name_wire128 : name_wire57;
    wire name_wire130=name_slot[2] ? name_wire129 : name_wire127;
    wire name_wire131=name_slot[1] ? name_wire130 : name_wire125;
    wire name_wire132=name_slot[0] ? name_wire131 : name_wire120;
    assign glyph_id[3]=name_wire132;
    wire name_wire133=hand_type[0] ? name_wire18 : name_wire30;
    wire name_wire134=name_slot[3] ? name_wire117 : name_wire133;
    wire name_wire135=hand_type[0] ? name_wire53 : 1'b1;
    wire name_wire136=name_slot[3] ? name_wire68 : name_wire135;
    wire name_wire137=name_slot[2] ? name_wire136 : name_wire134;
    wire name_wire138=name_slot[3] ? name_wire28 : 1'b1;
    wire name_wire139=hand_type[0] ? name_wire25 : 1'b1;
    wire name_wire140=name_slot[3] ? name_wire128 : name_wire139;
    wire name_wire141=name_slot[2] ? name_wire140 : name_wire138;
    wire name_wire142=name_slot[1] ? name_wire141 : name_wire137;
    wire name_wire143=hand_type[0] ? name_wire8 : name_wire1;
    wire name_wire144=name_slot[3] ? name_wire55 : name_wire143;
    wire name_wire145=name_slot[3] ? name_wire55 : name_wire86;
    wire name_wire146=name_slot[2] ? name_wire145 : name_wire144;
    wire name_wire147=hand_type[1] ? 1'b1 : name_wire99;
    wire name_wire148=hand_type[0] ? name_wire147 : name_wire16;
    wire name_wire149=name_slot[3] ? 1'b0 : name_wire148;
    wire name_wire150=name_slot[3] ? name_wire4 : name_wire103;
    wire name_wire151=name_slot[2] ? name_wire150 : name_wire149;
    wire name_wire152=name_slot[1] ? name_wire151 : name_wire146;
    wire name_wire153=name_slot[0] ? name_wire152 : name_wire142;
    assign glyph_id[4]=name_wire153;
    wire name_wire154=hand_type[0] ? name_wire25 : 1'b0;
    wire name_wire155=name_slot[3] ? 1'b0 : name_wire154;
    wire name_wire156=name_slot[2] ? 1'b0 : name_wire155;
    wire name_wire157=name_slot[1] ? 1'b0 : name_wire156;
    wire name_wire158=hand_type[0] ? 1'b0 : name_wire48;
    wire name_wire159=name_slot[3] ? 1'b0 : name_wire158;
    wire name_wire160=name_slot[2] ? 1'b0 : name_wire159;
    wire name_wire161=name_slot[1] ? 1'b0 : name_wire160;
    wire name_wire162=name_slot[0] ? name_wire161 : name_wire157;
    assign glyph_id[5]=name_wire162;
endmodule
