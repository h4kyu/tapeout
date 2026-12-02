# Video Poker

Five-card draw poker on Tiny Tapeout GF180. Play with five hold switches and
one button. The chip drives a 640×480 VGA display from a 25 MHz clock.

The branch contains the playable RTL and a compact VGA layout that was routed
as a 1×1 tile proof of concept. Physical signoff remains open. See the
[layout and area history](docs/vga-area-experiment.md).

- [Hardware connections and how to play](docs/info.md)
- [Game logic and payouts](docs/poker-core.md)
- [VGA timing and layout](docs/vga-renderer.md)
- [Verification and simulator commands](docs/testing.md)
