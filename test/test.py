# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer

from test_debounce import test_debounce
from test_prng import test_prng
from test_inputs import test_player_inputs
from test_font import font_character_mapping
from test_payout import payout_sheet_text
from test_hold import hold_label_geometry
from test_status import credits_bet_readout
from test_hand_message import hand_message_requests
from test_win import win_banner_requests
from test_cards import card_faces_and_indices
from test_gameplay import (
    bankruptcy_and_restart_from_pins,
    reset_interrupts_each_round_stage,
    seed_and_hold_coverage,
)
from test_core import (
    basic_deal_draw_round,
    displayed_payout_from_final_category,
    hold_switches_do_not_trigger_deal_or_draw,
    evaluator_categories_and_reference,
    rejection_holds_and_accounting,
    used_card_mask_all_codes,
    balance_arithmetic_boundaries,
    all_hold_masks_and_random_rounds,
    ten_card_round_rejection_and_reuse,
    bankruptcy_overflow_and_reset,
)


@cocotb.test()
async def test_project(dut):
    """Check defined outputs and VGA pin packing across reset."""
    def check_outputs():
        assert dut.uo_out.value.is_resolvable
        assert int(dut.uio_out.value) == 0
        assert int(dut.uio_oe.value) == 0
        if not int(dut.GATE_LEVEL.value):
            vga = dut.user_project.game_vga_renderer
            r, g, b = (int(channel.value) for channel in (vga.red, vga.green, vga.blue))
            expected = (int(vga.hsync.value) << 7 | (b & 1) << 6
                        | (g & 1) << 5 | (r & 1) << 4
                        | int(vga.vsync.value) << 3 | (b >> 1) << 2
                        | (g >> 1) << 1 | r >> 1)
            assert int(dut.uo_out.value) == expected

    clock = Clock(dut.clk, 40, unit="ns")
    cocotb.start_soon(clock.start())
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 42
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    await Timer(1, unit="ns")
    check_outputs()
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 10)
    await Timer(1, unit="ns")
    check_outputs()


@cocotb.test()
async def integrated_rounds(dut):
    """Drive only external controls; inspect the resulting RTL game state."""
    if int(dut.GATE_LEVEL.value):
        dut._log.info("RTL state inspection is unavailable in flattened gate-level netlists")
        return

    from test_core import hand, reference, PAYOUTS

    game = dut.user_project

    async def tick(count=1):
        for _ in range(count):
            dut.clk.value = 0
            await Timer(20, unit="ns")
            dut.clk.value = 1
            await Timer(20, unit="ns")

    async def reset():
        dut.clk.value = 0
        dut.ena.value = 1
        dut.ui_in.value = 0
        dut.uio_in.value = 42
        dut.rst_n.value = 0
        await Timer(1, unit="ns")
        assert int(game.balance.value) == 100
        assert int(game.cards.value) == 0
        assert int(game.state.value) == 0
        await tick(3)
        dut.rst_n.value = 1
        await tick(3)

    async def wait_state(expected):
        for _ in range(300):
            if int(game.state.value) == expected:
                return
            await tick()
        assert False, f"Timed out waiting for state {expected}"

    async def press(holds):
        dut.ui_in.value = holds | 32
        await tick(10)

    async def release(holds):
        dut.ui_in.value = holds
        await tick(10)

    first_hand = None
    for mask in (0, 31, 5):
        await reset()
        # Switches alone cannot deal, and a short button bounce is ignored.
        dut.ui_in.value = 31
        await tick(4)
        assert int(game.state.value) == 0
        dut.ui_in.value = 32
        await tick(2)
        await release(0)
        assert int(game.state.value) == 0
        await press(0)
        await wait_state(2)
        initial = hand(game)
        assert len(set(initial)) == 5
        assert all(2 <= (c & 15) <= 14 for c in initial)
        assert int(game.balance.value) == 95
        if first_hand is None:
            first_hand = initial
        else:
            assert initial == first_hand, "Identical reset seed and timing must replay"
        # Holding the button through deal completion cannot initiate a draw.
        await tick(300)
        assert int(game.state.value) == 2
        await release(mask)
        assert int(game.held_cards.value) == mask
        assert int(game.state.value) == 2
        await press(mask)
        await wait_state(5)
        final = hand(game)
        assert len(set(final)) == 5
        assert all(2 <= (c & 15) <= 14 for c in final)
        for i in range(5):
            if mask & (1 << i):
                assert final[i] == initial[i]
            else:
                assert final[i] not in initial, "Discarded cards cannot be redealt"
        category = reference(final)
        assert int(game.result_category.value) == category
        assert int(game.result_payout.value) == PAYOUTS[category]
        assert int(game.balance.value) == 95 + PAYOUTS[category]
        await tick(300)
        assert int(game.state.value) == 5
        assert int(game.balance.value) == 95 + PAYOUTS[category]
        await release(0)
        await press(0)
        await wait_state(2)
        assert int(game.balance.value) == 90 + PAYOUTS[category]
        assert int(game.result_payout.value) == 0

    # Reset an in-progress deal through the actual reset pin.
    await reset()
    dut.ui_in.value = 32
    await wait_state(1)
    await reset()
