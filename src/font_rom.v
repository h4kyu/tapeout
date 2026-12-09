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

module font_rom(input wire [5:0] glyph_id,input wire [3:0] glyph_row,output wire [11:0] pixels);
wire c1 = glyph_id == 6'd1;
wire c2 = glyph_id == 6'd2;
wire c3 = glyph_id == 6'd3;
wire c4 = glyph_id == 6'd4;
wire c5 = glyph_id == 6'd5;
wire c6 = glyph_id == 6'd6;
wire c7 = glyph_id == 6'd7;
wire c8 = glyph_id == 6'd8;
wire c9 = glyph_id == 6'd9;
wire c10 = glyph_id == 6'd10;
wire c11 = glyph_id == 6'd11;
wire c12 = glyph_id == 6'd12;
wire c13 = glyph_id == 6'd13;
wire c14 = glyph_id == 6'd14;
wire c15 = glyph_id == 6'd15;
wire c16 = glyph_id == 6'd16;
wire c17 = glyph_id == 6'd17;
wire c18 = glyph_id == 6'd18;
wire c19 = glyph_id == 6'd19;
wire c20 = glyph_id == 6'd20;
wire c21 = glyph_id == 6'd21;
wire c22 = glyph_id == 6'd22;
wire c23 = glyph_id == 6'd23;
wire c24 = glyph_id == 6'd24;
wire c25 = glyph_id == 6'd25;
wire c26 = glyph_id == 6'd26;
wire c27 = glyph_id == 6'd27;
wire c28 = glyph_id == 6'd28;
wire c29 = glyph_id == 6'd29;
wire c30 = glyph_id == 6'd30;
wire c31 = glyph_id == 6'd31;
wire c32 = glyph_id == 6'd32;
wire c33 = glyph_id == 6'd33;
wire c34 = glyph_id == 6'd34;
wire c35 = glyph_id == 6'd35;
wire c36 = glyph_id == 6'd36;
wire c37 = glyph_id == 6'd37;
wire c38 = glyph_id == 6'd38;
wire c39 = glyph_id == 6'd39;
wire c40 = glyph_id == 6'd40;
wire r0 = (16'h00f8 >> glyph_row) & 1'b1;
wire r1 = (16'h0300 >> glyph_row) & 1'b1;
wire r2 = (16'h030e >> glyph_row) & 1'b1;
wire r3 = (16'h01e3 >> glyph_row) & 1'b1;
wire r4 = (16'h0060 >> glyph_row) & 1'b1;
wire r5 = (16'h01f8 >> glyph_row) & 1'b1;
wire r6 = (16'h01c0 >> glyph_row) & 1'b1;
wire r7 = (16'h0007 >> glyph_row) & 1'b1;
wire r8 = (16'h00e0 >> glyph_row) & 1'b1;
wire r9 = (16'h007e >> glyph_row) & 1'b1;
wire r10 = (16'h03f8 >> glyph_row) & 1'b1;
wire r11 = (16'h00ee >> glyph_row) & 1'b1;
wire r12 = (16'h0186 >> glyph_row) & 1'b1;
wire r13 = (16'h0303 >> glyph_row) & 1'b1;
wire r14 = (16'h0003 >> glyph_row) & 1'b1;
wire r15 = (16'h03f3 >> glyph_row) & 1'b1;
wire r16 = (16'h03ff >> glyph_row) & 1'b1;
wire r17 = (16'h01ff >> glyph_row) & 1'b1;
wire r18 = (16'h01fe >> glyph_row) & 1'b1;
wire r19 = (16'h003e >> glyph_row) & 1'b1;
wire r20 = (16'h037e >> glyph_row) & 1'b1;
wire r21 = (16'h033e >> glyph_row) & 1'b1;
wire r22 = (16'h01e6 >> glyph_row) & 1'b1;
wire r23 = (16'h003f >> glyph_row) & 1'b1;
wire r24 = (16'h00ff >> glyph_row) & 1'b1;
wire r25 = (16'h0387 >> glyph_row) & 1'b1;
wire r26 = (16'h001f >> glyph_row) & 1'b1;
wire r27 = (16'h0307 >> glyph_row) & 1'b1;
wire r28 = (16'h0030 >> glyph_row) & 1'b1;
wire r29 = (16'h001c >> glyph_row) & 1'b1;
wire r30 = (16'h01f0 >> glyph_row) & 1'b1;
wire r31 = (16'h0078 >> glyph_row) & 1'b1;
wire r32 = (16'h007f >> glyph_row) & 1'b1;
wire r33 = (16'h033f >> glyph_row) & 1'b1;
wire r34 = (16'h03f7 >> glyph_row) & 1'b1;
wire r35 = (16'h03fb >> glyph_row) & 1'b1;
wire r36 = (16'h03ee >> glyph_row) & 1'b1;
wire r37 = (16'h03fe >> glyph_row) & 1'b1;
wire r38 = (16'h0333 >> glyph_row) & 1'b1;
wire r39 = (16'h0033 >> glyph_row) & 1'b1;
wire r40 = (16'h03bf >> glyph_row) & 1'b1;
wire r41 = (16'h03cf >> glyph_row) & 1'b1;
wire r42 = (16'h031f >> glyph_row) & 1'b1;
wire r43 = (16'h09f6 >> glyph_row) & 1'b1;
wire r44 = (16'h00fc >> glyph_row) & 1'b1;
wire r45 = (16'h09fc >> glyph_row) & 1'b1;
wire r46 = (16'h037f >> glyph_row) & 1'b1;
wire r47 = (16'h03ef >> glyph_row) & 1'b1;
wire r48 = (16'h0cef >> glyph_row) & 1'b1;
wire r49 = (16'h0cfe >> glyph_row) & 1'b1;
wire r50 = (16'h037b >> glyph_row) & 1'b1;
wire r51 = (16'h031b >> glyph_row) & 1'b1;
wire r52 = (16'h003b >> glyph_row) & 1'b1;
wire r53 = (16'h0373 >> glyph_row) & 1'b1;
wire r54 = (16'h03b3 >> glyph_row) & 1'b1;
wire r55 = (16'h0067 >> glyph_row) & 1'b1;
wire r56 = (16'h0313 >> glyph_row) & 1'b1;
wire r57 = (16'h000e >> glyph_row) & 1'b1;
wire r58 = (16'h0070 >> glyph_row) & 1'b1;
wire r59 = (16'h0063 >> glyph_row) & 1'b1;
wire r60 = (16'h03e3 >> glyph_row) & 1'b1;
wire r61 = (16'h03f0 >> glyph_row) & 1'b1;
wire r62 = (16'h0fff >> glyph_row) & 1'b1;
wire r63 = (16'h03fc >> glyph_row) & 1'b1;
wire r64 = (16'h033b >> glyph_row) & 1'b1;
wire r65 = (16'h0038 >> glyph_row) & 1'b1;
wire r66 = (16'h0363 >> glyph_row) & 1'b1;
wire r67 = (16'h03e0 >> glyph_row) & 1'b1;
wire r68 = (16'h006f >> glyph_row) & 1'b1;
wire r69 = (16'h0337 >> glyph_row) & 1'b1;
wire r70 = (16'h00fe >> glyph_row) & 1'b1;
wire r71 = (16'h0306 >> glyph_row) & 1'b1;
wire r72 = (16'h006e >> glyph_row) & 1'b1;
wire r73 = (16'h03e7 >> glyph_row) & 1'b1;
wire r74 = (16'h0383 >> glyph_row) & 1'b1;
wire r75 = (16'h039f >> glyph_row) & 1'b1;
wire r76 = (16'h0380 >> glyph_row) & 1'b1;
wire r77 = (16'h03c3 >> glyph_row) & 1'b1;
wire r78 = (16'h0386 >> glyph_row) & 1'b1;
wire r79 = (16'h0180 >> glyph_row) & 1'b1;
wire r80 = (16'h019f >> glyph_row) & 1'b1;
wire r81 = (16'h018e >> glyph_row) & 1'b1;
assign pixels[0] = 1'b0;
assign pixels[1] = (c1 & r0) | (c2 & r1) | (c3 & r2) | (c4 & r3) | (c5 & r4) | (c6 & r5) | (c7 & r6) | (c8 & r7) | (c9 & r8) | (c10 & r9) | (c11 & r10) | (c12 & r11) | (c13 & r12) | (c14 & r0) | (c15 & r13) | (c16 & r14) | (c17 & r15) | (c18 & r16) | (c19 & r13) | (c20 & r17) | (c21 & r13) | (c22 & r1) | (c23 & r16) | (c24 & r16) | (c25 & r18) | (c26 & r19) | (c27 & r20) | (c28 & r21) | (c29 & r22) | (c30 & r14) | (c31 & r17) | (c32 & r23) | (c33 & r24) | (c34 & r25) | (c35 & r26) | (c36 & r27) | (c37 & r8) | (c38 & r28) | (c39 & r29) | (c40 & r8);
assign pixels[2] = (c1 & r0) | (c2 & r1) | (c3 & r2) | (c4 & r3) | (c5 & r4) | (c6 & r5) | (c7 & r6) | (c8 & r7) | (c9 & r8) | (c10 & r9) | (c11 & r10) | (c12 & r11) | (c13 & r12) | (c14 & r0) | (c15 & r13) | (c16 & r14) | (c17 & r15) | (c18 & r16) | (c19 & r13) | (c20 & r17) | (c21 & r13) | (c22 & r1) | (c23 & r16) | (c24 & r16) | (c25 & r18) | (c26 & r19) | (c27 & r20) | (c28 & r21) | (c29 & r22) | (c30 & r14) | (c31 & r17) | (c32 & r23) | (c33 & r24) | (c34 & r25) | (c35 & r26) | (c36 & r27) | (c37 & r30) | (c38 & r31) | (c39 & r32) | (c40 & r30);
assign pixels[3] = (c1 & r18) | (c2 & r1) | (c3 & r33) | (c4 & r34) | (c5 & r16) | (c6 & r35) | (c7 & r15) | (c8 & r26) | (c9 & r36) | (c10 & r17) | (c11 & r37) | (c12 & r16) | (c13 & r25) | (c14 & r18) | (c15 & r38) | (c16 & r39) | (c17 & r15) | (c18 & r16) | (c19 & r13) | (c20 & r16) | (c21 & r25) | (c22 & r1) | (c23 & r16) | (c24 & r16) | (c25 & r16) | (c26 & r32) | (c27 & r17) | (c28 & r40) | (c29 & r34) | (c30 & r14) | (c31 & r16) | (c32 & r32) | (c33 & r16) | (c34 & r41) | (c35 & r23) | (c36 & r42) | (c37 & r43) | (c38 & r44) | (c39 & r24) | (c40 & r45);
assign pixels[4] = (c1 & r16) | (c2 & r16) | (c3 & r46) | (c4 & r16) | (c5 & r16) | (c6 & r35) | (c7 & r15) | (c8 & r23) | (c9 & r16) | (c10 & r16) | (c11 & r16) | (c12 & r16) | (c13 & r25) | (c14 & r16) | (c15 & r38) | (c16 & r39) | (c17 & r15) | (c18 & r16) | (c19 & r16) | (c20 & r16) | (c21 & r47) | (c22 & r1) | (c23 & r16) | (c24 & r16) | (c25 & r16) | (c26 & r32) | (c27 & r16) | (c28 & r16) | (c29 & r34) | (c30 & r16) | (c31 & r16) | (c32 & r17) | (c33 & r16) | (c34 & r16) | (c35 & r16) | (c36 & r33) | (c37 & r48) | (c38 & r18) | (c39 & r17) | (c40 & r49);
assign pixels[5] = (c1 & r27) | (c2 & r16) | (c3 & r50) | (c4 & r33) | (c5 & r16) | (c6 & r51) | (c7 & r38) | (c8 & r52) | (c9 & r53) | (c10 & r54) | (c11 & r55) | (c12 & r56) | (c13 & r13) | (c14 & r27) | (c15 & r38) | (c16 & r39) | (c17 & r38) | (c18 & r28) | (c19 & r16) | (c20 & r1) | (c21 & r36) | (c22 & r1) | (c23 & r57) | (c24 & r58) | (c25 & r13) | (c26 & r59) | (c27 & r60) | (c28 & r15) | (c29 & r38) | (c30 & r16) | (c31 & r1) | (c32 & r30) | (c33 & r8) | (c34 & r0) | (c35 & r61) | (c36 & r33) | (c37 & r62) | (c38 & r16) | (c39 & r63) | (c40 & r62);
assign pixels[6] = (c1 & r13) | (c2 & r16) | (c3 & r53) | (c4 & r64) | (c5 & r55) | (c6 & r51) | (c7 & r38) | (c8 & r15) | (c9 & r53) | (c10 & r38) | (c11 & r59) | (c12 & r56) | (c13 & r13) | (c14 & r13) | (c15 & r38) | (c16 & r39) | (c17 & r13) | (c18 & r28) | (c19 & r16) | (c20 & r1) | (c21 & r5) | (c22 & r1) | (c23 & r0) | (c24 & r65) | (c25 & r13) | (c26 & r59) | (c27 & r66) | (c28 & r3) | (c29 & r38) | (c30 & r16) | (c31 & r1) | (c32 & r67) | (c33 & r24) | (c34 & r28) | (c35 & r61) | (c36 & r35) | (c37 & r62) | (c38 & r16) | (c39 & r63) | (c40 & r62);
assign pixels[7] = (c1 & r13) | (c2 & r16) | (c3 & r15) | (c4 & r64) | (c5 & r68) | (c6 & r51) | (c7 & r69) | (c8 & r15) | (c9 & r50) | (c10 & r38) | (c11 & r55) | (c12 & r56) | (c13 & r25) | (c14 & r13) | (c15 & r38) | (c16 & r39) | (c17 & r27) | (c18 & r28) | (c19 & r16) | (c20 & r1) | (c21 & r5) | (c22 & r16) | (c23 & r70) | (c24 & r19) | (c25 & r13) | (c26 & r59) | (c27 & r66) | (c28 & r3) | (c29 & r38) | (c30 & r16) | (c31 & r1) | (c32 & r61) | (c33 & r24) | (c34 & r0) | (c35 & r16) | (c36 & r35) | (c37 & r48) | (c38 & r18) | (c39 & r17) | (c40 & r49);
assign pixels[8] = (c1 & r13) | (c2 & r71) | (c3 & r15) | (c4 & r38) | (c5 & r72) | (c6 & r51) | (c7 & r69) | (c8 & r60) | (c9 & r64) | (c10 & r38) | (c11 & r55) | (c12 & r56) | (c13 & r25) | (c14 & r13) | (c15 & r38) | (c16 & r39) | (c17 & r27) | (c18 & r28) | (c19 & r13) | (c20 & r1) | (c21 & r58) | (c22 & r16) | (c23 & r57) | (c24 & r57) | (c25 & r13) | (c26 & r59) | (c27 & r13) | (c28 & r59) | (c29 & r38) | (c30 & r14) | (c31 & r1) | (c32 & r30) | (c33 & r8) | (c34 & r0) | (c35 & r23) | (c36 & r60) | (c37 & r43) | (c38 & r44) | (c39 & r24) | (c40 & r45);
assign pixels[9] = (c1 & r18) | (c2 & r1) | (c3 & r73) | (c4 & r74) | (c5 & r31) | (c6 & r75) | (c7 & r37) | (c8 & r7) | (c9 & r33) | (c10 & r33) | (c11 & r37) | (c12 & r16) | (c13 & r18) | (c14 & r16) | (c15 & r16) | (c16 & r16) | (c17 & r18) | (c18 & r16) | (c19 & r13) | (c20 & r76) | (c21 & r16) | (c22 & r16) | (c23 & r16) | (c24 & r16) | (c25 & r16) | (c26 & r16) | (c27 & r16) | (c28 & r16) | (c29 & r40) | (c30 & r14) | (c31 & r16) | (c32 & r32) | (c33 & r16) | (c34 & r41) | (c35 & r26) | (c36 & r77) | (c37 & r30) | (c38 & r31) | (c39 & r32) | (c40 & r30);
assign pixels[10] = (c1 & r18) | (c2 & r1) | (c3 & r73) | (c4 & r74) | (c5 & r31) | (c6 & r75) | (c7 & r37) | (c8 & r7) | (c9 & r16) | (c10 & r33) | (c11 & r37) | (c12 & r16) | (c13 & r18) | (c14 & r16) | (c15 & r16) | (c16 & r16) | (c17 & r18) | (c18 & r16) | (c19 & r13) | (c20 & r76) | (c21 & r16) | (c22 & r16) | (c23 & r16) | (c24 & r16) | (c25 & r16) | (c26 & r16) | (c27 & r16) | (c28 & r16) | (c29 & r40) | (c30 & r14) | (c31 & r16) | (c32 & r32) | (c33 & r16) | (c34 & r41) | (c35 & r26) | (c36 & r77) | (c37 & r8) | (c38 & r28) | (c39 & r29) | (c40 & r8);
assign pixels[11] = (c1 & r0) | (c3 & r78) | (c4 & r79) | (c5 & r58) | (c6 & r80) | (c7 & r5) | (c8 & r7) | (c9 & r11) | (c10 & r57) | (c11 & r10) | (c12 & r16) | (c13 & r0) | (c14 & r16) | (c15 & r16) | (c16 & r16) | (c17 & r0) | (c18 & r16) | (c20 & r79) | (c21 & r16) | (c23 & r16) | (c24 & r16) | (c25 & r18) | (c26 & r16) | (c27 & r18) | (c28 & r16) | (c29 & r81) | (c31 & r17) | (c32 & r23) | (c33 & r24) | (c34 & r25) | (c36 & r13);
endmodule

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
