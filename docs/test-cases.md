# Individual tests

[`tb.v`](../test/tb.v) instantiates the chip and standalone RTL units.
[`test.py`](../test/test.py) imports the chip tests. Wrapper tests drive
external controls with [`PokerSim`](../test/sim/poker_sim.py#L132) or direct pin
writes. Core tests inject specific card candidates. VGA tests check glyph
requests at screen coordinates or decode RGB and sync from the external pins.

Each row includes a representative source line. See the
[verification guide](testing.md) for commands and setup.

## Chip suite — `make`

| Test | What it checks | Code excerpt |
| --- | --- | --- |
| [`test_project`](../test/test.py#L43) | Defined VGA outputs and input-only bidirectional pins across reset. | `assert int(dut.uio_oe.value) == 0` |
| [`integrated_rounds`](../test/test.py#L135) | Three hold patterns, bounce rejection, deterministic replay, accounting, and a second deal. | `assert initial == first_hand, "Identical reset seed and timing must replay"` |
| [`seed_and_hold_coverage`](../test/test_gameplay.py#L56) | All 256 seeds and 32 hold masks. Checks valid unique cards, discard exclusion, latched holds, seed zero fallback, and reference payouts. | `assert result.category == category, seed` |
| [`bankruptcy_and_restart_from_pins`](../test/test_gameplay.py#L93) | Twenty losses spend 100 credits. Further deals are blocked until reset. | `assert sim.snapshot() == result` |
| [`reset_interrupts_each_round_stage`](../test/test_gameplay.py#L123) | Reset clears the game immediately in every non-idle round state. A fresh deal then works. | `assert idle.state == 0 and idle.balance == 100, stage` |
| [`test_debounce`](../test/test_debounce.py#L45) | Short glitches, exact press and release acceptance edges, and asynchronous reset. | `assert int(button_out.value) == 0, "Press accepted too early"` |
| [`test_player_inputs`](../test/test_inputs.py#L40) | Two-clock hold synchronization, one pulse per press, release rearming, and reset. | `assert sum(pulses) == 1, "A long press must produce exactly one pulse"` |
| [`test_prng`](../test/test_prng.py#L28) | Full LFSR sequences against a Python model, plus reset, zero fallback, and reseeding. | `assert actual == (state & 0x3F), (` |
| [`basic_deal_draw_round`](../test/test_core.py#L137) | Known deal and draw land two pair and leave 105 credits. | `assert int(dut.balance.value) == 105` |
| [`displayed_payout_from_final_category`](../test/test_core.py#L170) | Every category maps to its latched payout. A new deal clears the old award. | `assert int(dut.result_payout.value) == PAYOUTS[category]` |
| [`hold_switches_do_not_trigger_deal_or_draw`](../test/test_core.py#L196) | Hold switches update selection while only the button advances play. | `assert int(dut.held_cards.value) == holds` |
| [`evaluator_categories_and_reference`](../test/test_core.py#L253) | Categories, straight windows, permutations, and randomized hands against the Python evaluator. | `assert int(dut.category.value) == category, ordered` |
| [`rejection_holds_and_accounting`](../test/test_core.py#L303) | Rejects invalid and duplicate candidates. Checks used-card history and one-time awards. | `assert int(dut.dealt_mask.value) == used(initial + [0x12, 0x1D])` |
| [`used_card_mask_all_codes`](../test/test_core.py#L357) | All 64 encoded card values and the used-card bitmap through deal and draw. | `assert int(dut.dealt_mask.value) == used(initial + replacements[:i])` |
| [`all_hold_masks_and_random_rounds`](../test/test_core.py#L388) | Randomized directed-card rounds across all 32 masks. Checks exact slots and balances. | `assert hand(dut) == expected` |
| [`balance_arithmetic_boundaries`](../test/test_core.py#L403) | Affordability around five credits and award arithmetic around carry and saturation boundaries. | `assert int(dut.can_deal.value) == (starting_balance >= 5)` |
| [`ten_card_round_rejection_and_reuse`](../test/test_core.py#L453) | Ten unique cards in one round, rejection of repeats, and reuse in a new round. | `assert len(consumed) == 10` |
| [`bankruptcy_overflow_and_reset`](../test/test_core.py#L486) | Forced bankruptcy, saturation at 65,535, and reset recovery. | `assert int(dut.balance.value) == 65535` |
| [`font_character_mapping`](../test/test_font.py#L29) | All glyph addresses, blank rows, reference glyphs, and the font digest. | `assert len(set(glyphs.values())) == 40, "Supported glyphs must be distinct"` |
| [`payout_sheet_text`](../test/test_payout.py#L17) | The former payout-sheet area renders solid green. | `assert capture.latest.rgb[:196*640*3] == bytes((0,170,0))*(196*640)` |
| [`hold_label_geometry`](../test/test_hold.py#L34) | HOLD glyph coordinates and visibility for each card and all masks. | `assert int(dut.hold_text_active.value) == bool(mask & (1 << card))` |
| [`credits_bet_readout`](../test/test_status.py#L60) | Five credit digits, footer glyphs, conversion as the balance changes, and reset. | `assert int(dut.status_unit.displayed_digits.value) == 0x65535` |
| [`hand_message_requests`](../test/test_hand_message.py#L34) | Hand-name glyphs, placement, state-dependent color, and blank cases. | `assert int(dut.message_yellow.value) == (state != 2)` |
| [`win_banner_requests`](../test/test_win.py#L44) | WIN and GAME OVER glyphs, result gating, and payout filtering. | `assert (await pixel(320,448))[0] == int(payout in PAYOUTS)` |
| [`card_faces_and_indices`](../test/test_cards.py#L37) | Card bounds, centered rank and suit glyphs, color flags, and blank cards. | `assert await sample(left + 52, 352) == (1, 1, 37 + suit, 0, 0, red)` |

## Auxiliary Cocotb — `make test-sim`

| Test | What it checks | Code excerpt |
| --- | --- | --- |
| [`native_matches_cocotb`](../test/sim/tests/test_native_equivalence.py#L56) | Icarus and Verilator agree on game state and VGA pin traces, including a frame after replacing all five cards. | `assert rgb(rgba) == capture.latest.rgb` |
| [`batched_clock_matches_pixel_driver`](../test/sim/tests/test_native_equivalence.py#L94) | Batched and Python-stepped clocks produce the same snapshots, pin order, and cycle totals. | `assert actual == reference, "Batched clocks changed gameplay or captured pixel order"` |
| [`renderer_matches_golden_frames`](../test/sim/tests/test_native_equivalence.py#L110) | Icarus pin capture matches all five golden images and their input schedule. | `check_fixtures(images, records)` |
| [`terminal_commands`](../test/sim/tests/test_terminal.py#L27) | Scripted terminal commands play a round. Invalid commands leave state and cycle count intact. | `assert sim.snapshot() == before` |
| [`game_screen_and_button_profiles`](../test/sim/tests/test_terminal.py#L84) | Screen text, debounce profiles, accepted presses, reset, and exit keys. | `assert "rejected by debounce" in screen.render()` |
| [`physical_hold_switches`](../test/sim/tests/test_terminal.py#L141) | Physical switch positions and latched holds across gameplay and reset. | `assert snapshot.holds == held` |
| [`raw_board_controls`](../test/sim/tests/test_terminal.py#L211) | Live controls change pin levels without clocking scripted actions. Reset preserves physical inputs. | `assert sim.cycles == cycles, "Live controls must not clock scripted actions"` |

## Host tests — `make test-sim`

| Test | What it checks | Code excerpt |
| --- | --- | --- |
| [`test_native_decoder_matches_reference_and_rejects_bad_sync`](../test/sim/tests/test_native.py#L34) | Native and Python VGA decoders agree on capture, malformed sync, blanking, and reset. | `assert rgb(bytes(buffer)) == reference.latest.rgb` |
| [`test_production_debounce_and_large_advance`](../test/sim/tests/test_native.py#L76) | Production 500,000-clock press and release boundaries through a deal and draw. | `assert sim.accepted_presses == 1 and sim.snapshot().state == 1` |
| [`test_hold_labels_persist_after_draw_and_clear_next_round`](../test/sim/tests/test_native.py#L141) | HOLD pixels match selected slots and persist after draw until the next deal. | `assert sim.snapshot().holds == 0b00101` |
| [`test_credits_track_game_balance_and_wager_label_is_blank`](../test/sim/tests/test_native.py#L178) | Credit pixels follow the balance. The wager region stays blank. | `assert dealt_bet == bet` |
| [`test_hand_message_live_white_final_yellow_and_blank_reset`](../test/sim/tests/test_native.py#L226) | Hand names render white live, yellow at result, and blank on reset. | `assert after == bytes(expected)` |
| [`test_footer_result_shows_win_or_game_over_without_panel`](../test/sim/tests/test_native.py#L269) | Winning and losing footers render without changing the held-all cards or restoring the payout panel. | `assert region(after,0,261,640,154) == region(before,0,261,640,154)` |
| [`test_centered_card_glyphs_use_suit_colors`](../test/sim/tests/test_native.py#L313) | Blank reset cards, centered glyph ink, suit colors, and blank corners. | `assert {glyph[j:j+4] for j in range(0, len(glyph), 4)} == {white, ink}` |
| [`test_renderer_golden_frames`](../test/sim/tests/test_native.py#L322) | Verilator reproduces the five golden images and input schedule. | `check_fixtures(*asyncio.run(native_replay()))` |
| [`test_external_sync_capture_pixel_alignment_and_palette`](../test/sim/tests/test_vga_tools.py#L34) | Synthetic VGA raster checks pixel alignment, channel levels, and reset. | `assert len(capture.latest.rgb) == 640 * 480 * 3` |
| [`test_stub_unknown_pins_and_bad_blanking`](../test/sim/tests/test_vga_tools.py#L49) | Idle sync, unresolved pins, and colored blanking diagnostics. | `assert capture.errors == 1 and "X/Z" in capture.status` |
| [`test_wrong_sync_width_is_rejected`](../test/sim/tests/test_vga_tools.py#L65) | Invalid horizontal sync pulse breaks alignment. | `assert capture.errors and capture.x is None` |
| [`test_short_vertical_sync_is_rejected`](../test/sim/tests/test_vga_tools.py#L75) | Short vertical sync pulse produces a diagnostic. | `assert capture.y is None and "VSYNC width" in capture.status` |
| [`test_png_encoding`](../test/sim/tests/test_vga_tools.py#L92) | PNG signature, checksums, and decompressed RGB bytes. | `assert decoded == b"\0" + rgb` |
| [`test_viewer_transport_and_command_validation`](../test/sim/tests/test_vga_tools.py#L109) | Browser endpoints, valid input queuing, and rejection of invalid commands. | `assert state.inputs.get_nowait() == {"control": "hold", "index": 1}` |
| [`test_raw_frames_png_download_and_occupied_port`](../test/sim/tests/test_vga_tools.py#L132) | Raw and PNG responses, frame polling, and occupied-port fallback. | `assert response.read() == rgba` |
| [`test_physical_input_validation_and_no_game_state_policy`](../test/sim/tests/test_vga_tools.py#L163) | Input validation and independent button, reset, and switch levels using fake pins. | `assert sim.reset_active and sim.deal_pressed and sim.holds == 2` |
| [`test_terminal_keeps_clocking_between_manual_level_changes`](../test/sim/tests/test_vga_tools.py#L229) | A pseudo-terminal keeps the simulation clock running and restores terminal settings. | `assert restored == previous` |

## Verilog sweeps — `make test-sim`

| Test | What it checks | Code excerpt |
| --- | --- | --- |
| [`tb_credits_exhaustive`](../test/tb_credits_exhaustive.v#L25) | All 65,536 generic and 13,108 production balances. Checks digits, glyph IDs, and the 17-clock display commit. | `$fatal(1,"Credits changed before the 17th clock: %d",amount);` |
| [`tb_wallet`](../test/tb_wallet.v#L51) | Every reachable balance and legal wager or award. Checks affordability, arithmetic, and display timing. | `$fatal(1,"balance=%d op=%d clock=%d",prior,op,elapsed);` |
