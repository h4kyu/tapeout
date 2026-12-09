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
| Standalone RTL | Debounce, input synchronization, PRNG reset and sequence, balance limits, and individual display elements. Controlled candidates exercise deck rejection, hand categories, and payout through the gameplay core. |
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

## GDS development and tapeout signoff

The [GDS workflow](../.github/workflows/gds.yaml) builds a fresh layout from
`src/` on pushes, including pushes to `main` using the source list in `info.yaml`.
The [development build script](../.github/scripts/run-development-gds.sh)
uses the pinned LibreLane image, the existing GF180 1×1 floorplan, the 40 ns
clock, and all nine timing corners. It inserts filler cells before detailed
routing and still runs the Tiny Tapeout precheck and gate-level jobs on the
generated submission. Read the timing and utilization metrics in the
`GDS_logs` or `tt_submission` artifact. A green development run can include
electrical warnings.

Use the workflow's manual **checkpoint signoff** option to replay the
[archived tapeout layout](../signoff-backup/README.md). This mode checks the
archived layout and publishes logs. Current `src/` can evolve independently.
To publish the GDS viewer for a fresh build, manually run the workflow on
`main` with **checkpoint signoff** disabled.

Before submitting a new fabrication candidate, run full physical signoff and
archive the routed layout with its matching RTL and reports. The manual
checkpoint replay retains its zero-violation requirements.

### Redundancy branch observations

- Fresh local builds of `f3ea649` and `0b973be` using the same original physical
  configuration both had zero router DRC errors, but both failed full
  signoff. The original RTL had 859 Magic DRC errors and 35 LVS mismatches.
  The redundancy RTL had 792 Magic DRC errors and 34 LVS mismatches. The
  saved checkpoint replayed successfully in the same Docker image.
- Inserting fillers before detailed routing cleared the Magic DRC and LVS
  failures and preserved power connectivity. A separate trial that also split
  an overloaded clock buffer cleared fanout and still reported 8 setup and
  144 slew violations. That trial stayed in scratch space.
- Earlier [development CI results](combined-area-results.md#ci-outcomes) record
  green jobs with negative setup slack. For example, `9547201` was green with
  worst-case setup slack of −4.381 ns. Earlier [physical experiments](vga-area-experiment.md#display-alternatives-measured-outside-the-branch)
  also reported slew violations. These observations explain why a GDS build
  can be useful during development even while tapeout timing work remains.

### Baseline for future RTL edits

Both revisions completed the development build locally with no layout-rule
or LVS errors. These figures use the same build configuration.

| RTL revision | Mapped cell area (µm²) | Routed standard-cell utilization | Worst setup slack (ns) | Setup violations | Slew violations | Fanout violations |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Before cleanup, `f3ea649` | 36,185.68 | 87.62% | −1.60 | 19 | 277 | 1 |
| Redundancy changes, `0b973be` | 35,713.71 | 88.06% | −2.68 | 22 | 209 | 1 |

Use `0b973be` as the starting point for readability edits. Compare each
revision's `synthesis-stats.txt` and `design__instance__utilization__stdcell`
in `metrics.csv` under the same development flow. The initial cleanup
saved 471.97 µm² of mapped cell area and added 0.44 percentage points of
routed utilization, so track both when simplifying the code. Keep the RTL
and gate-level tests passing as you make changes.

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
