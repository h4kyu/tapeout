"""Package a LibreLane run's GDS and powered netlist for the Tiny Tapeout actions."""

import json
import os
from pathlib import Path
from shutil import copyfile

from klayout.db import Layout

run = Path("runs/wokwi")
final = run / "final"
submission = Path("tt_submission")
stats = submission / "stats"
stats.mkdir(parents=True, exist_ok=True)

top = "tt_um_h4kyu_video_poker"
gds = final / "gds" / f"{top}.gds"
layout = Layout()
layout.read(str(gds))
layout.set_property("TT_PDK", "gf180mcuD")
layout.write(str(submission / f"{top}.oas"))

for path in (gds, final / "lef" / f"{top}.lef", run / "resolved.json",
             *sorted((final / "spef").glob("*/*.spef"))):
    copyfile(path, submission / path.name)
copyfile(final / "pnl" / f"{top}.pnl.v", submission / f"{top}.v")
copyfile(final / "metrics.csv", stats / "metrics.csv")
synthesis_run = Path(os.environ.get("TT_SYNTHESIS_RUN", "runs/signoff-synthesis"))
(report,) = synthesis_run.glob("*-yosys-synthesis/reports/stat.rpt")
copyfile(report, stats / "synthesis-stats.txt")

resolved = json.loads((run / "resolved.json").read_text())
pdk_dir = Path(resolved["PDK_ROOT"]) / resolved["PDK"]
pdk_source, pdk_version = (pdk_dir / "SOURCES").read_text().split()
if pdk_version != "792ef67037d74c8c51811eab3ce23cf793491296":
    raise SystemExit(f"Unexpected GF180MCU PDK version: {pdk_version}")
metadata = {
    "pdk.json": {
        "FLOW_NAME": "LibreLane",
        "FLOW_VERSION": "3.1.0.dev6",
        "PDK": "gf180mcuD",
        "PDK_SOURCE": pdk_source,
        "PDK_VERSION": pdk_version,
    },
    "commit_id.json": {
        "app": "Tiny Tapeout",
        "repo": f'{os.environ["GITHUB_SERVER_URL"]}/{os.environ["GITHUB_REPOSITORY"]}',
        "commit": os.environ["GITHUB_SHA"],
        "workflow_url": (f'{os.environ["GITHUB_SERVER_URL"]}/{os.environ["GITHUB_REPOSITORY"]}'
                         f'/actions/runs/{os.environ["GITHUB_RUN_ID"]}'),
    },
}
for filename, data in metadata.items():
    (submission / filename).write_text(json.dumps(data, indent=2) + "\n")

copyfile(final / "render" / f"{top}.png", "gds_render.png")
