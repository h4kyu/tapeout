/*
 * Glyph data: Copyright 2012 The Press Start 2P Project Authors (cody@zone38.net).
 * SPDX-License-Identifier: OFL-1.1
 * See docs/press-start-2p-OFL.txt for the font license.
 * Source: https://github.com/google/fonts/tree/main/ofl/pressstart2p
 * TTF SHA256: 034c77f1f05ec89421e4a63f0e3a4ca1ecf852cc6d2bf611f126f275728e017d
 * Suit masks (IDs 37..40) are original 12px glyphs.
 * Letters/digits rasterized at 12 px with Pillow/FreeType in monochrome mode, origin (0, 0).
 */
`default_nettype none

module font_ink(input wire [5:0] glyph_id,input wire [3:0] glyph_row,glyph_col,output wire ink);
wire x0 = glyph_col >= 8 && glyph_col < 11;
wire x1 = glyph_col >= 5 && glyph_col < 8;
wire x2 = glyph_col >= 2 && glyph_col < 5;
wire y0 = glyph_row >= 1 && glyph_row < 3;
wire y1 = glyph_row >= 3 && glyph_row < 5;
wire y2 = glyph_row >= 5 && glyph_row < 7;
wire y3 = glyph_row >= 7 && glyph_row < 9;
wire y4 = glyph_row >= 9 && glyph_row < 11;
wire p1 = x2;
wire p2 = x1;
wire p3 = x1 || x2;
wire p4 = x0;
wire p5 = x0 || x2;
wire p6 = x0 || x1;
wire p7 = x0 || x1 || x2;
wire letter=(glyph_id == 6'd1 && ((p5 && (y1 || y2 || y3)) || (p7 && (y0 || y4)))) ||
(glyph_id == 6'd2 && ((p2 && (y0 || y2 || y3)) || (p6 && (y1)) || (p7 && (y4)))) ||
(glyph_id == 6'd3 && ((p1 && (y1)) || (p4 && (y3)) || (p7 && (y0 || y2 || y4)))) ||
(glyph_id == 6'd4 && ((p1 && (y1 || y3)) || (p7 && (y0 || y2 || y4)))) ||
(glyph_id == 6'd5 && ((p1 && (y3 || y4)) || (p5 && (y0 || y1)) || (p7 && (y2)))) ||
(glyph_id == 6'd6 && ((p1 && (y3)) || (p4 && (y1)) || (p7 && (y0 || y2 || y4)))) ||
(glyph_id == 6'd7 && ((p4 && (y1)) || (p5 && (y3)) || (p7 && (y0 || y2 || y4)))) ||
(glyph_id == 6'd8 && ((p1 && (y1)) || (p2 && (y2 || y3 || y4)) || (p7 && (y0)))) ||
(glyph_id == 6'd9 && ((p5 && (y1 || y3)) || (p7 && (y0 || y2 || y4)))) ||
(glyph_id == 6'd10 && ((p1 && (y3)) || (p5 && (y1)) || (p7 && (y0 || y2 || y4)))) ||
(glyph_id == 6'd11 && ((p2 && (y0)) || (p5 && (y1 || y3 || y4)) || (p7 && (y2)))) ||
(glyph_id == 6'd12 && ((p5 && (y1 || y3)) || (p6 && (y0 || y2 || y4)))) ||
(glyph_id == 6'd13 && ((p4 && (y1 || y2 || y3)) || (p7 && (y0 || y4)))) ||
(glyph_id == 6'd14 && ((p5 && (y1 || y2 || y3)) || (p6 && (y0 || y4)))) ||
(glyph_id == 6'd15 && ((p4 && (y1 || y3)) || (p6 && (y2)) || (p7 && (y0 || y4)))) ||
(glyph_id == 6'd16 && ((p4 && (y1 || y3 || y4)) || (p6 && (y2)) || (p7 && (y0)))) ||
(glyph_id == 6'd17 && ((p4 && (y1)) || (p5 && (y2 || y3)) || (p7 && (y0 || y4)))) ||
(glyph_id == 6'd18 && ((p5 && (y0 || y1 || y3 || y4)) || (p7 && (y2)))) ||
(glyph_id == 6'd19 && ((p2 && (y1 || y2 || y3)) || (p7 && (y0 || y4)))) ||
(glyph_id == 6'd20 && ((p1 && (y0 || y1 || y2)) || (p5 && (y3)) || (p7 && (y4)))) ||
(glyph_id == 6'd21 && ((p5 && (y0 || y1 || y3 || y4)) || (p6 && (y2)))) ||
(glyph_id == 6'd22 && ((p4 && (y0 || y1 || y2 || y3)) || (p7 && (y4)))) ||
(glyph_id == 6'd23 && ((p5 && (y0 || y3 || y4)) || (p7 && (y1 || y2)))) ||
(glyph_id == 6'd24 && ((p5 && (y0 || y4)) || (p7 && (y1 || y2 || y3)))) ||
(glyph_id == 6'd25 && ((p5 && (y1 || y2 || y3)) || (p7 && (y0 || y4)))) ||
(glyph_id == 6'd26 && ((p4 && (y3 || y4)) || (p5 && (y1)) || (p7 && (y0 || y2)))) ||
(glyph_id == 6'd27 && ((p3 && (y4)) || (p5 && (y1 || y2)) || (p7 && (y0 || y3)))) ||
(glyph_id == 6'd28 && ((p5 && (y1 || y3 || y4)) || (p6 && (y2)) || (p7 && (y0)))) ||
(glyph_id == 6'd29 && ((p1 && (y3)) || (p2 && (y2)) || (p4 && (y1)) || (p7 && (y0 || y4)))) ||
(glyph_id == 6'd30 && ((p2 && (y1 || y2 || y3 || y4)) || (p7 && (y0)))) ||
(glyph_id == 6'd31 && ((p5 && (y0 || y1 || y2 || y3)) || (p7 && (y4)))) ||
(glyph_id == 6'd32 && ((p2 && (y4)) || (p5 && (y0 || y1 || y2 || y3)))) ||
(glyph_id == 6'd33 && ((p5 && (y0 || y1 || y2 || y4)) || (p7 && (y3)))) ||
(glyph_id == 6'd34 && ((p2 && (y2)) || (p5 && (y0 || y1 || y3 || y4)))) ||
(glyph_id == 6'd35 && ((p2 && (y2 || y3 || y4)) || (p5 && (y0 || y1)))) ||
(glyph_id == 6'd36 && ((p1 && (y1)) || (p2 && (y2)) || (p4 && (y3)) || (p7 && (y0 || y4))));
assign ink=(letter) || (glyph_id==6'd37 && ((((16'h00f0 >> glyph_col) & 1'b1) && (glyph_row==4'd0 || glyph_row==4'd3 || glyph_row==4'd10)) || (((16'h01f8 >> glyph_col) & 1'b1) && (glyph_row==4'd1 || glyph_row==4'd2 || glyph_row==4'd11)) || (((16'h036c >> glyph_col) & 1'b1) && (glyph_row==4'd4 || glyph_row==4'd8)) || (((16'h07fe >> glyph_col) & 1'b1) && (glyph_row==4'd5 || glyph_row==4'd6 || glyph_row==4'd7)) || (((16'h0060 >> glyph_col) & 1'b1) && (glyph_row==4'd9)))) || (glyph_id==6'd38 && ((((16'h0060 >> glyph_col) & 1'b1) && (glyph_row==4'd0 || glyph_row==4'd9)) || (((16'h00f0 >> glyph_col) & 1'b1) && (glyph_row==4'd1 || glyph_row==4'd8)) || (((16'h01f8 >> glyph_col) & 1'b1) && (glyph_row==4'd2 || glyph_row==4'd7)) || (((16'h03fc >> glyph_col) & 1'b1) && (glyph_row==4'd3 || glyph_row==4'd6)) || (((16'h07fe >> glyph_col) & 1'b1) && (glyph_row==4'd4 || glyph_row==4'd5)))) || (glyph_id==6'd39 && ((((16'h039c >> glyph_col) & 1'b1) && (glyph_row==4'd0 || glyph_row==4'd1)) || (((16'h07fe >> glyph_col) & 1'b1) && (glyph_row==4'd2 || glyph_row==4'd3 || glyph_row==4'd4)) || (((16'h03fc >> glyph_col) & 1'b1) && (glyph_row==4'd5 || glyph_row==4'd6)) || (((16'h01f8 >> glyph_col) & 1'b1) && (glyph_row==4'd7)) || (((16'h00f0 >> glyph_col) & 1'b1) && (glyph_row==4'd8)) || (((16'h0060 >> glyph_col) & 1'b1) && (glyph_row==4'd9)))) || (glyph_id==6'd40 && ((((16'h0060 >> glyph_col) & 1'b1) && (glyph_row==4'd0 || glyph_row==4'd9)) || (((16'h00f0 >> glyph_col) & 1'b1) && (glyph_row==4'd1 || glyph_row==4'd10)) || (((16'h01f8 >> glyph_col) & 1'b1) && (glyph_row==4'd2 || glyph_row==4'd3 || glyph_row==4'd11)) || (((16'h03fc >> glyph_col) & 1'b1) && (glyph_row==4'd4)) || (((16'h07fe >> glyph_col) & 1'b1) && (glyph_row==4'd5 || glyph_row==4'd6 || glyph_row==4'd7)) || (((16'h036c >> glyph_col) & 1'b1) && (glyph_row==4'd8))));
endmodule
