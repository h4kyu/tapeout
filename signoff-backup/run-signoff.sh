#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
checkpoint=runs/checkpoint
mkdir -p "$checkpoint" "$PDK_ROOT" runs/wokwi
tar -xzf signoff-backup/routed-checkpoint.tar.gz -C "$checkpoint"
python3 - "$checkpoint" <<'PY'
import json
import sys
from pathlib import Path

for source in Path("signoff-backup/src").glob("*.v"):
    if source.read_bytes() != (Path("src") / source.name).read_bytes():
        raise SystemExit(f"Checkpoint is stale: src/{source.name}")

checkpoint = Path(sys.argv[1]).resolve()
routing = checkpoint / "04-openroad-detailedrouting"
previous_state = json.loads((routing / "state_out.json").read_text())
state = {view: str(routing / Path(previous_state[view]).name)
         for view in ("nl", "odb", "def", "sdc", "pnl")}
# Keep routing counters from the checkpoint. The resumed flow must produce
# its own timing, power, antenna and manufacturability results.
state["metrics"] = {
    key: value for key, value in previous_state["metrics"].items()
    if not key.startswith(("timing__", "design__max_", "design__power_grid_", "route__antenna_",
                            "magic__", "design__lvs_"))
}
(checkpoint / "initial.json").write_text(json.dumps(state))
PY

librelane --pdk-root "${PDK_ROOT:?Set PDK_ROOT}" --pdk gf180mcuD \
    --scl gf180mcu_fd_sc_mcu7t5v0 --run-tag wokwi --force-run-dir runs/wokwi \
    --hide-progress-bar --with-initial-state "$checkpoint/initial.json" \
    --from Odb.RemoveRoutingObstructions --skip OpenROAD.FillInsertion \
    signoff-backup/src/config.json

python3 - <<'PY'
import csv
import json
from pathlib import Path

metrics_path = Path("runs/wokwi/final/metrics.csv")
with metrics_path.open() as stream:
    metrics = dict(row for row in csv.reader(stream) if len(row) == 2)

checks = ("timing__setup_vio__count", "timing__hold_vio__count",
          "design__max_slew_violation__count", "design__max_cap_violation__count",
          "design__max_fanout_violation__count", "route__antenna_violation__count",
          "route__drc_errors", "magic__drc_error__count", "design__lvs_error__count")
config = json.loads(Path("signoff-backup/src/config.json").read_text())
corner_checks = ("timing__setup_vio__count", "timing__hold_vio__count",
                 "design__max_slew_violation__count", "design__max_cap_violation__count",
                 "design__max_fanout_violation__count")
checks += tuple(f"{key}__corner:{corner}" for corner in config["STA_CORNERS"] for key in corner_checks)
failures = {key: metrics.get(key) for key in checks if float(metrics.get(key, "nan")) != 0}
if failures:
    raise SystemExit(f"Signoff metrics must be present and zero: {failures}")
# At this stage LibreLane checks the routed power grid in IRDropReport.
# The earlier floorplanning power-grid counter is not recomputed here.
(power_log,) = Path("runs/wokwi").glob("*-openroad-irdropreport/*.log")
for rail in ("VPWR", "VGND"):
    if f"All shapes on net {rail} are connected" not in power_log.read_text():
        raise SystemExit(f"Missing routed power connectivity result for {rail}")
print("Routed checkpoint passed electrical and layout checks.")
PY

# Tiny Tapeout's submission includes technology-mapping statistics for the RTL.
mkdir -p runs/signoff-synthesis
librelane --pdk-root "$PDK_ROOT" --pdk gf180mcuD \
    --scl gf180mcu_fd_sc_mcu7t5v0 --force-run-dir runs/signoff-synthesis \
    --hide-progress-bar --only Yosys.Synthesis signoff-backup/src/config.json
python3 signoff-backup/package-submission.py
