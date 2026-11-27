# 1×1 VGA signoff handoff

The repository root preserves the experiment branch behind PR #19. The local passing implementation and surviving artifacts are backed up here. The local run used LibreLane 3.1.0.dev6, the GF180 MCU D 7-track library, a 40 ns clock and a 3 ns slew limit. It reached 93.16% utilization with zero violations across nine timing corners.

Continue by restarting the signoff flow from the saved routed OpenDB snapshot. Rebase the absolute paths in any LibreLane state files to the new workspace. Use the matching RTL and configuration under `src/` inside this backup and rerun the Tiny Tapeout precheck before updating PR #19.
