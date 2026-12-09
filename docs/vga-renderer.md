# VGA renderer

## From game state to pixels

[`project.v`](../src/project.v) connects the poker core to the renderer.
The renderer draws from current game state without a framebuffer, so an
update can appear partway through a frame. Tests give the display two full
frame periods to settle before comparing pixels.

```mermaid
flowchart LR
    A["Poker core<br/>Cards, held cards, phase, hand, payout, credits"] --> B["VGA region logic<br/>Cards, HOLD, hand name, footer"]
    B -->|Glyph ID, row, and column| C["Shared font_ink<br/>One pixel of ink"]
    C --> D["Color selection<br/>Ink over card or table"]
    B -->|Background and color flags| D
    D --> E["VGA output stage"]
    E --> G["VGA pins<br/>RGB, HSYNC, VSYNC"]
    F["Raster counters"] -->|Current pixel coordinates| B
    F -->|Sync and blanking| E
```

The region modules (`card_faces`, `hold_labels`, `hand_message`, and
`vga_footer`) identify which glyph covers the current pixel. In
[`vga.v`](../src/vga.v), the selected glyph ID and coordinates feed one shared
[font lookup](font.md). Its ink bit selects the foreground color over the card
or table background.

## Timing

The 25 MHz clock drives an 800×525 raster with a 640×480 visible area.
HSYNC is low at x=656–751 and VSYNC is low at y=490–491. RGB is black
during blanking. RGB and sync pass through two pipeline stages together.

## Screen layout

| Element | Visible layout |
| --- | --- |
| Background | Green table |
| Hand name | Centered at y=80 with 24×24 glyphs. White during HOLD and yellow at the result. |
| HOLD | Above selected cards at y=144 with 12×12 glyphs. Persists through the result. |
| Cards | Five 110×154 rectangles at x=9+128×slot, y=163, centered vertically in the viewport. |
| Card artwork | Centered 48×48 rank over suit. Hearts and diamonds are red. Clubs and spades are black. Reset cards are blank. |
| Footer | Result at y=384 and five-digit CREDITS at y=432, both with 24×24 glyphs. |

The footer shows `WIN` with the award or `GAME OVER` for a zero-payout round.
See the [payout schedule](poker-core.md#payouts) for award amounts.

| Reset | Held | Winning result |
| --- | --- | --- |
| ![Reset](../test/sim/fixtures/vga/reset.png) | ![Held](../test/sim/fixtures/vga/held.png) | ![Win](../test/sim/fixtures/vga/win.png) |

See [verification](testing.md) for fixture checks and
[layout history](vga-area-experiment.md) for the physical experiments.
