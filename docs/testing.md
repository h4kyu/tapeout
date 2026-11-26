# Verification

Install Python 3.11 or another version supported by the pinned dependencies,
Icarus Verilog, and Make. Install Verilator and a C++ compiler for the native
simulator checks.

From the repository root, with a Python virtual environment active:

```sh
python -m pip install -r test/requirements.txt
cd test
make
make test-sim
```

Check `test/results.xml` for Cocotb results. `make test-sim` also copies its
Cocotb report to `test/output/sim-results.xml`. CI checks both suites.

## Coverage

See the [individual test index](test-cases.md) for each case, its purpose, and
a representative line linked to the source.

| Suite | Checks |
| --- | --- |
| Wrapper gameplay | Pin-driven deal, hold, draw, and replay. All 256 seed inputs and all 32 hold masks using eight seeds per mask. Valid and unique cards, discard exclusion, latched holds, and payout against a Python reference. Multi-round bankruptcy, rejected deal attempts at zero credits, and asynchronous reset in every round stage. |
| Standalone RTL | Debounce, input synchronization, PRNG reset and sequence, deck rejection and reuse, evaluator categories and randomized hands, balance limits, and individual display elements. |
| VGA and simulator | Five golden frames captured through the external VGA pins. Native and Icarus trace comparison, sync and blanking checks, production debounce boundaries, reset during capture, and terminal controls. |
| Arithmetic sweeps | All 65,536 generic footer balance inputs, 13,108 production balance inputs, and the production wallet arithmetic. |

The normal wrapper bench uses a five-clock debounce to keep gameplay tests
fast. The gameplay cases write external pins and read RTL state. Golden
frame checks decode external RGB and sync independently of the game-state
snapshots.

## Useful commands

Run these from `test/`.

| Command | Purpose |
| --- | --- |
| `make COCOTB_TEST_FILTER=seed_and_hold_coverage` | Run one named Cocotb test. |
| `make COCOTB_PLUSARGS=+NO_WAVES` | Run the chip suite without writing `tb.fst`. |
| `make play` | Play in the terminal simulator. |
| `make play-vga` | Open the native VGA viewer. |
| `make capture-vga` | Capture PNGs without opening a viewer. |
| `make GATES=yes` | Run the netlist smoke test and standalone RTL checks. |

See the [simulator controls guide](../test/sim/SWITCHES.md) for keyboard
controls and script options.

For the gate-level run, provide `test/gate_level_netlist.v` from the hardened
build and set `PDK_ROOT` to the GF180 PDK root. Wrapper gameplay tests run in
RTL. The flattened netlist check covers defined outputs across reset.

## VGA fixtures

The five PNGs and their input schedule live in `test/sim/fixtures/vga/`.
The replay covers reset, deal, holds, a winning result, and a losing result.
It checks decoded pixels, snapshots, accepted presses, and cycle counts.

To refresh fixtures after an intentional display change, run
`python3 -m sim.tests.vga_golden --update` from `test/`, review the images and
schedule diff, and rerun `make test-sim`. Regular tests leave fixtures alone.

Optional synthesis and equivalence tools live in `test/sim/synthesis/`.
See [the area report](vga-area-experiment.md) for the historical runs and
their reproduction commands.
