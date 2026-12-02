# 1×1 VGA signoff

This directory holds the routed OpenDB checkpoint and exact source for the 1×1 GF180 MCU D 7-track layout. The local LibreLane 3.1.0.dev6 run used a 40 ns clock and a 3 ns slew limit. It reached 93.16% utilization with zero violations across nine timing corners.

The GDS workflow resumes from the routed checkpoint. It extracts parasitics, reruns timing and layout checks, and produces the Tiny Tapeout submission from that run. Routing DRC results come from the saved detailed-routing step. The workflow checks the RTL against the checkpoint's matching source. RTL changes require a new routed checkpoint.

The saved timing report, metrics, GDS and gate verification logs record the original local run. GitHub Actions publishes the rerun's reports and submission.

Two RTL declaration blocks were moved ahead of their first use for Icarus Verilog 13 compatibility. The checkpoint preserves the original routed logic.
