# Test coverage map

Use this map to find the tests for a block or behavior. The
[verification guide](testing.md) shows how to run the suites.

## Chip suite

`make` runs the Cocotb chip tests. The wrapper tests drive external pins
through a five-clock debounce testbench. Standalone tests also exercise
individual RTL units and can inject specific card candidates.

| Area | What the tests exercise | Source |
| --- | --- | --- |
| Gameplay from the pins | Deal, hold, draw, deterministic replay, reset in each round stage, and bankruptcy. Covers all 256 seed inputs and all 32 hold masks using eight seeds per mask. Checks cards and payouts against a Python reference. | [Chip tests](../test/test.py), [gameplay](../test/test_gameplay.py) |
| Input and randomness | Switch synchronization, press and release debounce, short glitches, reset, and PRNG sequences including zero-seed fallback. | [Inputs](../test/test_inputs.py), [debounce](../test/test_debounce.py), [PRNG](../test/test_prng.py) |
| Poker core | Directed and randomized hands, each category, invalid and duplicate cards, discard exclusion, held card positions, payout, and balance limits. | [Core tests](../test/test_core.py) |
| VGA element logic | Card geometry, held labels, credit digits, hand names and colors, and the WIN / GAME OVER footer. | [Cards](../test/test_cards.py), [holds](../test/test_hold.py), [credits](../test/test_status.py), [hand names](../test/test_hand_message.py), [results](../test/test_win.py) |
| Font lookup | Every glyph ID and coordinate, blank regions, reference glyphs, and font digest. | [Font tests](../test/test_font.py) |

## Simulator and exhaustive suites

`make test-sim` runs host tests, auxiliary Cocotb tests, and Verilog sweeps.

| Area | What the tests exercise | Source |
| --- | --- | --- |
| Cross-simulator replay | Icarus and Verilator agree on game state, pin traces, and completed frames. Batched clocks match single-clock advancement. | [Equivalence tests](../test/sim/tests/test_native_equivalence.py) |
| VGA output and transport | Both simulators match the five golden frames. Checks also cover production debounce, reset during capture, malformed sync, blanking, PNG encoding, and viewer input and frame endpoints. | [Native tests](../test/sim/tests/test_native.py), [viewer tools](../test/sim/tests/test_vga_tools.py), [golden frame helper](../test/sim/tests/vga_golden.py) |
| Terminal and controls | Scripted rounds and button profiles, physical switch positions, raw pin levels, and clock advancement between live inputs. | [Terminal tests](../test/sim/tests/test_terminal.py), [viewer tools](../test/sim/tests/test_vga_tools.py) |
| Arithmetic sweeps | All 65,536 generic footer balance inputs. The production wallet sweep covers 13,108 reachable balances and every legal wager and award, including display update timing and reset. | [Footer sweep](../test/tb_credits_exhaustive.v), [wallet sweep](../test/tb_wallet.v) |
