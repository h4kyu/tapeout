"""Compare combinational rendering logic to a Git baseline with Yosys SAT.

Run from test/: python3 -m sim.synthesis.prove --reference 5b52905
Footer proof covers address logic with valid BCD digits; conversion/storage is
checked separately by tb_credits_exhaustive.v. This is not sequential signoff.
"""

from pathlib import Path
import subprocess, re
import argparse, shutil, tempfile

parser = argparse.ArgumentParser(
    description="SAT-check combinational behavior against the reviewed renderer baseline"
)
parser.add_argument("--reference", default="5b52905")
parser.add_argument(
    "--reference-dir", type=Path, help="Optional exported baseline tree"
)
parser.add_argument("--output", type=Path, default=Path("output/equivalence"))
args = parser.parse_args()
if not shutil.which("yosys"):
    parser.error("yosys is required")
root = Path(__file__).resolve().parents[3]
out = args.output.resolve()
out.mkdir(parents=True, exist_ok=True)
workspace = tempfile.TemporaryDirectory(prefix="vga-equivalence-")
specs = [
    (
        "card_faces",
        [("x", 10), ("y", 10), ("cards", 30)],
        [
            ("active", 1),
            ("text_active", 1),
            ("character", 6),
            ("glyph_x", 4),
            ("glyph_y", 4),
            ("red_suit", 1),
        ],
    ),
    (
        "hold_labels",
        [("x", 10), ("y", 10), ("held_cards", 5)],
        [("text_active", 1), ("character", 6), ("glyph_x", 4), ("glyph_y", 4)],
    ),
    ("font_ink", [("character", 6), ("row", 4), ("col", 4)], [("ink", 1)]),
    (
        "vga_footer",
        [
            ("x", 10),
            ("y", 10),
            ("state", 3),
            ("payout", 12),
            ("balance", 16),
            ("clk", 1),
            ("rst_n", 1),
            ("displayed_digits", 20),
        ],
        [
            ("text_active", 1),
            ("character", 6),
            ("glyph_x", 4),
            ("glyph_y", 4),
            ("pixel_x", 5),
            ("pixel_y", 5),
        ],
    ),
]
for name, ins, outs in specs:
    # Keep miter signals in the reference vocabulary and translate candidate ports.
    glyph_ports = {
        "character": "glyph_id",
        "glyph_x": "glyph_col",
        "glyph_y": "glyph_row",
    }
    candidate_ports = {
        "card_faces": dict(glyph_ports, active="card_active"),
        "hold_labels": glyph_ports,
        "vga_footer": glyph_ports,
        "font_ink": {"character": "glyph_id", "row": "glyph_row", "col": "glyph_col"},
    }.get(name, {})
    # The historical baseline has a row lookup and the old footer name.
    reference_name = {"vga_footer": "credits_bet", "font_ink": "font_rom"}.get(
        name, name
    )
    old = (
        (args.reference_dir / "src" / f"{reference_name}.v").read_text()
        if args.reference_dir
        else subprocess.check_output(
            ["git", "show", f"{args.reference}:src/{reference_name}.v"], cwd=root
        ).decode()
    )
    candidate_file = "font_rom" if name == "font_ink" else name
    new = (root / f"src/{candidate_file}.v").read_text()
    if name == "vga_footer":
        for which, text in [("old", old), ("new", new)]:
            start = text.index("    // Serial double-dabble")
            end = (
                text.index("    function [5:0] credits_character")
                if which == "old"
                else text.index("    wire [19:0] digits =")
            )
            text = text[:start] + text[end:]
            loc = text.index("    input wire [2:0] state,")
            text = text[:loc] + "    input wire [19:0] displayed_digits,\n" + text[loc:]
            if which == "old":
                old = text
            else:
                new = text
    if name == "font_ink" and not re.search(r"\bmodule\s+font_ink\b", old):
        print("font_ink SKIP: reference only has the historical row font", flush=True)
        continue
    reference_module = name if name == "font_ink" else reference_name
    old = re.sub(
        r"\bmodule\s+" + reference_module + r"\b", "module gold_" + name, old, count=1
    )
    decl = lambda k, w: f'{"["+str(w-1)+":0] " if w>1 else ""}{k}'
    wrap = (
        "module miter("
        + ",".join("input wire " + decl(k, w) for k, w in ins)
        + ",output wire ok);\n"
    )
    for p in ["a", "b"]:
        wrap += "\n".join("wire " + decl(p + "_" + k, w) + ";" for k, w in outs) + "\n"
        ports = candidate_ports if p == "b" or name == "font_ink" else {}
        wrap += (
            (("gold_" + name) if p == "a" else name)
            + " "
            + p
            + "("
            + ",".join("." + ports.get(k, k) + "(" + k + ")" for k, w in ins)
            + ","
            + ",".join("." + ports.get(k, k) + "(" + p + "_" + k + ")" for k, w in outs)
            + ");\n"
        )
    comparisons = []
    for k, w in outs:
        test = f"(a_{k}==b_{k})"
        if name in ["card_faces", "hold_labels", "vga_footer"] and k not in [
            "active",
            "text_active",
        ]:
            test = "(!a_text_active || " + test + ")"
        comparisons.append(test)
    if any(k == "glyph_x" for k, w in outs):
        comparisons += ["(!a_text_active || (b_glyph_x<12 && b_glyph_y<12))"]
    if name == "vga_footer":
        valid = " && ".join(f"(displayed_digits[{i*4} +:4]<=9)" for i in range(5))
        wrap += "assign ok= !(" + valid + ") || (" + " && ".join(comparisons) + ");\n"
    else:
        wrap += "assign ok=" + " && ".join(comparisons) + ";\n"
    wrap += "endmodule\n"
    files = {"gold.v": old, "new.v": new, "miter.v": wrap}
    if name == "hold_labels":
        files["deps.v"] = (root / "src/card_faces.v").read_text()
    target = Path(workspace.name) / name
    target.mkdir()
    for filename, content in files.items():
        (target / filename).write_text(content)
    command = "read_verilog -sv *.v; hierarchy -top miter; proc; flatten; opt; memory_map; opt; sat -verify -prove ok 1 -set-def-inputs -show-inputs"
    result = subprocess.run(
        ["yosys", "-Q", "-T", "-p", command],
        cwd=target,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
    )
    (out / ("proof-" + name + ".log")).write_bytes(result.stdout)
    print(name, "PASS" if result.returncode == 0 else "FAIL", flush=True)
    if result.returncode:
        raise SystemExit(f'See {out/("proof-"+name+".log")}')
workspace.cleanup()
