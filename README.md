# Video Poker

Five-card draw poker on a 1×1 Tiny Tapeout GF180 tile. Deal five cards,
choose which to keep, then draw replacements. Five switches select the cards
and one button advances the round. The chip drives a 640×480 VGA display
from a 25 MHz clock.

![Winning VGA frame showing two pair, five held cards, and a 10-credit award](test/sim/fixtures/vga/win.png)

## Play in the browser

From the repository root, with Python 3.11, Make, Icarus Verilog, Verilator,
and a C++ compiler installed:

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r test/requirements.txt
make -C test play-vga
```

Open [the VGA viewer](http://localhost:8765) at the address printed by the
simulator. Hold **Space** to Deal, then release it. Toggle cards with
**1–5** and hold **Space** again to Draw. Hold **R** to reset or press **Q**
to stop the viewer.

## Explore the project

- [Hardware wiring and how to play on the chip](docs/info.md)
- [Game states, card encoding, and payouts](docs/poker-core.md)
- [VGA timing, rendering pipeline, and screen layout](docs/vga-renderer.md)
- [Running tests, updating VGA fixtures, and reading GDS results](docs/testing.md)
- [Archived tapeout layout and signoff reports](signoff-backup/README.md)
