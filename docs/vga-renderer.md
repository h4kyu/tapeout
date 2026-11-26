# VGA renderer

The 25 MHz clock drives an 800×525 raster with a 640×480 visible area.
HSYNC is low at x=656–751 and VSYNC is low at y=490–491. RGB is black
during blanking. RGB and sync pass through two pipeline stages together.

The renderer draws each pixel from game state without a framebuffer.
A game update can appear partway through a frame. Tests allow two full
frame periods before comparing a settled image.

| Element | Visible layout |
| --- | --- |
| Background | Green table |
| Hand name | Centered near y=216. White during HOLD and yellow at the result. |
| HOLD | Above selected cards at y=246. Persists through the result. |
| Cards | Five 110×154 rectangles at x=9+128×slot, y=261. |
| Card artwork | Centered rank over suit. Hearts and diamonds are red. Clubs and spades are black. Reset cards are blank. |
| Footer | Result and five-digit CREDITS at y=448. |

The footer shows `WIN` with the award or `GAME OVER` for a zero-payout round.
The [payout schedule](poker-core.md#payouts) is in the game guide. The renderer
shares a [glyph lookup](font.md) across cards and text.

| Reset | Held | Winning result |
| --- | --- | --- |
| ![Reset](../test/sim/fixtures/vga/reset.png) | ![Held](../test/sim/fixtures/vga/held.png) | ![Win](../test/sim/fixtures/vga/win.png) |

See [verification](testing.md) for fixture checks and
[layout history](vga-area-experiment.md) for the physical experiments.
