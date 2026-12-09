#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

staging=runs/development/src
mkdir -p "$staging" runs/wokwi "${PDK_ROOT:?Set PDK_ROOT}"
cp signoff-backup/src/{area.abc,tt_block_1x1_pgvdd.def} "$staging/"

python3 - "$staging/config.json" <<'PY'
import json
import sys
from pathlib import Path
from shutil import copyfile

import yaml

target = Path(sys.argv[1])
project = yaml.safe_load(Path("info.yaml").read_text())["project"]
for name in project["source_files"]:
    staged = target.parent / name
    staged.parent.mkdir(parents=True, exist_ok=True)
    copyfile(Path("src") / name, staged)

config = json.loads(Path("signoff-backup/src/config.json").read_text())
config.update(
    DESIGN_NAME=project["top_module"],
    VERILOG_FILES=[f"dir::{name}" for name in project["source_files"]],
    RUN_POST_GRT_DESIGN_REPAIR=True,
    RUN_POST_GRT_RESIZER_TIMING=True,
    GRT_DESIGN_REPAIR_MAX_UTILIZATION=89,
    GRT_RESIZER_SETUP_MAX_UTIL_PCT=92,
    GRT_RESIZER_HOLD_MAX_UTIL_PCT=92,
    GRT_RESIZER_SETUP_SLACK_MARGIN=0.15,
)
# Route around the filler cells. Adding them after routing caused power shorts.
config["meta"] = {
    "flow": "Classic",
    "substituting_steps": {
        "OpenROAD.FillInsertion": None,
        "+OpenROAD.STAMidPNR-3": "OpenROAD.FillInsertion",
    },
}
target.write_text(json.dumps(config, indent=2) + "\n")
PY

librelane --pdk-root "$PDK_ROOT" --pdk gf180mcuD \
    --scl gf180mcu_fd_sc_mcu7t5v0 --run-tag wokwi --force-run-dir runs/wokwi \
    --hide-progress-bar "$staging/config.json"

TT_SYNTHESIS_RUN=runs/wokwi python3 signoff-backup/package-submission.py
