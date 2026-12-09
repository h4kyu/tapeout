"""Pin-driven gameplay checks with read-only RTL snapshots."""

import cocotb
from cocotb.triggers import Timer

from sim.poker_sim import PokerSim
from test_core import PAYOUTS, reference


def check_hand(cards):
    assert len(set(cards)) == 5, cards
    assert all(2 <= (card & 15) <= 14 for card in cards), cards


# run all 256 seeds and all 32 hold masks.
# check that held cards stay put, discards stay out of play,
# and the payout matches the Python reference.
@cocotb.test()
async def seed_and_hold_coverage(dut):
    if int(dut.GATE_LEVEL.value):
        return

    sim = PokerSim(dut)
    zero_seed_round = None
    for seed in range(256):
        # Eight seeds exercise each mask, while zero and one use the same mask
        # and input timing to check the zero-seed fallback.
        mask = seed // 8
        await sim.reset(seed)
        await sim.press_deal_draw()
        dealt = await sim.wait_for_state(2)
        check_hand(dealt.cards)
        assert dealt.balance == 95 and sim.accepted_presses == 1, seed

        sim.set_switches(mask)
        await sim.advance(3)
        assert sim.snapshot().holds == mask, (seed, mask)
        assert sim.snapshot().cards == dealt.cards, seed

        # Change switches one cycle after the action. The latched mask must
        # still govern any replacements and the final hold indicators.
        sim.set_deal_level(True)
        for _ in range(sim.debounce_cycles + 4):
            await sim.advance()
            if sim.snapshot().state == 3:
                break
        else:
            assert False, f"Draw did not start for seed {seed}"
        sim.set_switches(mask ^ 31)
        result = await sim.wait_for_state(5)
        check_hand(result.cards)
        assert result.holds == mask, (seed, mask)
        for slot, card in enumerate(result.cards):
            if mask & (1 << slot):
                assert card == dealt.cards[slot], (seed, slot)
            else:
                assert card not in dealt.cards, (seed, slot, card)
        category = reference(result.cards)
        assert result.category == category, seed
        assert result.payout == PAYOUTS[category], seed
        assert result.balance == 95 + result.payout, seed
        assert sim.accepted_presses == 2, seed

        if seed == 0:
            zero_seed_round = (dealt, result)
        elif seed == 1:
            assert (dealt, result) == zero_seed_round


@cocotb.test()
async def bankruptcy_and_restart_from_pins(dut):
    if int(dut.GATE_LEVEL.value):
        return

    sim = PokerSim(dut)
    await sim.reset(1)
    for round_index in range(20):
        start = sim.cycles
        await sim.press_deal_draw()
        dealt = await sim.wait_for_state(2)
        assert dealt.balance == 95 - 5 * round_index
        assert reference(dealt.cards) == 0

        await sim.set_holds(1, 2, 3, 4, 5)
        await sim.press_deal_draw()
        result = await sim.wait_for_state(5)
        assert result.cards == dealt.cards
        assert result.payout == 0 and result.balance == dealt.balance

        # Repeat the losing deal by aligning each press to the same LFSR phase.
        await sim.advance(255 - (sim.cycles - start))

    assert sim.accepted_presses == 40
    for profile in ("bounce", "long"):
        await sim.press_deal_draw(profile)
        assert sim.snapshot() == result
    assert sim.accepted_presses == 42

    idle = await sim.reset(1)
    assert idle.state == 0 and idle.balance == 100 and idle.cards == (0,) * 5
    await sim.press_deal_draw()
    assert (await sim.wait_for_state(2)).balance == 95


# resets the game in every non-idle state, checks that it clears immediately,
# and verifies a fresh deal works.
@cocotb.test()
async def reset_interrupts_each_round_stage(dut):
    if int(dut.GATE_LEVEL.value):
        return

    sim = PokerSim(dut)
    for stage in (1, 2, 3, 4, 5):
        await sim.reset(42)
        sim.set_deal_level(True)
        await sim.wait_for_state(min(stage, 2))
        if stage >= 3:
            sim.set_deal_level(False)
            await sim.advance(sim.debounce_cycles + 4)
            await sim.set_holds(1, 3)
            sim.set_deal_level(True)
            await sim.wait_for_state(stage)

        sim.set_deal_level(False)
        sim.set_reset_level(True)
        await Timer(1, unit="ns")  # Check asynchronous reset without clocking.
        idle = sim.snapshot()
        assert idle.state == 0 and idle.balance == 100, stage
        assert idle.cards == (0,) * 5 and idle.holds == 0, stage
        assert idle.category == 0 and idle.payout == 0, stage
        await sim.advance(3)
        sim.set_reset_level(False)
        await sim.advance(32)
        assert sim.snapshot().state == 0, stage
        await sim.press_deal_draw()
        assert (await sim.wait_for_state(2)).balance == 95, stage
