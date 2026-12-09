# Verification

Install Python 3.11, Make, and Icarus Verilog for the chip suite. The simulator
suite also needs Verilator and a C++ compiler. Use the repository's dev container
or install the Python dependencies in a virtual environment.

From the repository root, with the environment active:

```sh
python -m pip install -r test/requirements.txt
make -C test
make -C test test-sim
```

| Command | Use it to check |
| --- | --- |
| `make -C test` | Gameplay from the chip pins, plus standalone RTL tests for debounce, PRNG, game logic, and display elements. |
| `make -C test test-sim` | Verilator and Icarus agreement, VGA captures, simulator controls, and exhaustive credits and wallet arithmetic. |

CI runs both suites. Cocotb writes to `test/results.xml`. The simulator suite
also saves its Cocotb report as `test/output/sim-results.xml`. See the
[test coverage map](test-cases.md) to find the tests for a particular block.

## Local commands

Run these from `test/`.

| Command | Purpose |
| --- | --- |
| `make COCOTB_TEST_FILTER=seed_and_hold_coverage` | Run one named Cocotb test. |
| `make COCOTB_PLUSARGS=+NO_WAVES` | Run the chip suite without writing `tb.fst`. |
| `make play` | Play in the terminal. |
| `make play-vga` | Play in the browser with Verilator. |
| `make capture-vga` | Capture a frame to `output/vga.png` with an accompanying JSON file. |
| `make GATES=yes` | Check the hardened netlist and run standalone RTL tests. |

For gate-level tests, place the hardened netlist at
`test/gate_level_netlist.v` and set `PDK_ROOT` to the directory containing
`gf180mcuD`. The netlist smoke test checks that external outputs are defined
across reset. The full pin-driven gameplay suite runs in RTL.

For viewer keys, live pin behavior, and scripted inputs, see the
[simulator controls guide](../test/sim/SWITCHES.md).

## VGA fixtures

The [VGA fixtures](../test/sim/fixtures/vga/) include five PNGs and their input
schedule. The replay covers reset, deal, held cards, a win, and a loss. Icarus
and Verilator both decode RGB and sync from the chip pins. The tests compare
the pixels, game snapshots, accepted presses, and clock counts.

After an intentional display change, run from `test/`:

```sh
python3 -m sim.tests.vga_golden --update
```

Review the changed images and schedule, then rerun `make test-sim`.

## GDS development and tapeout signoff

| Workflow mode | What it checks |
| --- | --- |
| Default push or manual run | Builds a fresh layout from `src/` using `info.yaml` and runs Tiny Tapeout precheck and gate-level tests. The development flow uses the 1×1 GF180 floorplan, a 40 ns clock, and nine timing corners. Green development jobs can still report electrical violations. |
| Manual run with **checkpoint signoff** enabled | Replays the saved tapeout layout with its archived RTL and verifies its physical reports against the signoff limits. |

To inspect a fresh build, open `GDS_logs` and read `final/metrics.csv`. When
comparing revisions, use the same flow settings and check both mapped cell area
in `synthesis-stats.txt` and routed standard-cell utilization in `metrics.csv`.
To publish a fresh GDS viewer, manually run the workflow on `main` with
**checkpoint signoff** disabled. See the [GDS workflow](../.github/workflows/gds.yaml).

Before submitting a new fabrication candidate, run full physical signoff and
archive its routed layout, matching RTL, and reports. See the
[archived checkpoint](../signoff-backup/README.md) and
[historical area measurements](combined-area-results.md#redundancy-layout-follow-up).

Optional synthesis and equivalence tools live in
[`test/sim/synthesis/`](../test/sim/synthesis/). The
[VGA area experiment](vga-area-experiment.md#reproduce) documents the historical
runs and their reproduction commands.
