# VGA font lookup

The renderer uses `font_ink` in `src/font_ink.v` to read one monochrome pixel
per clock from a shared 12×12 glyph set. Column 11 is leftmost. Rows and
columns 12–15 and unused glyph IDs are blank.

| Glyph ID | Glyph |
| --- | --- |
| 0 | Space |
| 1–10 | Digits 0–9 |
| 11–36 | Letters A–Z |
| 37–40 | Club, diamond, heart, spade |
| 41–63 | Blank |

Letters and digits use Press Start 2P. The suit masks are original. Font
data and rasterization settings are stored in `src/font_ink.v`. The font is
distributed under the [SIL Open Font License](press-start-2p-OFL.txt).

The standalone font test checks every glyph ID, row, and column through `font_ink`. The
[VGA frame tests](testing.md#vga-fixtures) exercise the rendered glyphs.
