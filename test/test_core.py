"""Game tests supply candidates directly: no LFSR implementation or dependency."""

from collections import Counter
from itertools import permutations
import random

import cocotb
from cocotb.triggers import Timer

PAYOUTS = [0, 5, 10, 15, 20, 30, 45, 125, 250, 4000]
DECK = [(s << 4) | r for s in range(4) for r in range(2, 15)]
WALLET_UPDATE_CYCLES = 5


def hand(dut):
    bits = int(dut.cards.value)
    return [(bits >> (6 * i)) & 63 for i in range(5)]


def reference(cards):
    ranks = [c & 15 for c in cards]
    if len(set(cards)) != 5 or any(r < 2 or r > 14 for r in ranks):
        return 0
    counts = Counter(ranks)
    groups = sorted(counts.values(), reverse=True)
    flush = len({c >> 4 for c in cards}) == 1
    straight = len(counts) == 5 and (
        max(ranks) - min(ranks) == 4 or set(ranks) == {14, 2, 3, 4, 5}
    )
    if straight and flush:
        return 9 if min(ranks) == 10 else 8
    if groups == [4, 1]:
        return 7
    if groups == [3, 2]:
        return 6
    if flush:
        return 5
    if straight:
        return 4
    if groups == [3, 1, 1]:
        return 3
    if groups == [2, 2, 1]:
        return 2
    if any(n == 2 and r >= 11 for r, n in counts.items()):
        return 1
    return 0


async def tick(dut, count=1):
    for _ in range(count):
        dut.clk.value = 0
        await Timer(20, unit="ns")
        dut.clk.value = 1
        await Timer(20, unit="ns")
        dut.clk.value = 0


async def reset(dut):
    dut.deal_draw_pulse.value = 0
    dut.hold_mask.value = 0
    dut.prng_ready.value = 0
    dut.rst_n.value = 0
    await Timer(1, unit="ns")
    assert int(dut.balance.value) == 100
    assert int(dut.cards.value) == 0
    assert int(dut.state.value) == 0
    assert int(dut.result_payout.value) == 0
    dut.rst_n.value = 1
    await tick(dut)


async def press_deal_draw(dut, holds=0):
    if int(dut.state.value) == 5 and int(dut.result_payout.value):
        await tick(dut, WALLET_UPDATE_CYCLES)
    dut.hold_mask.value = holds
    dut.deal_draw_pulse.value = 1
    await tick(dut)
    dut.deal_draw_pulse.value = 0


async def wait_state(dut, state):
    for _ in range(16):
        if int(dut.state.value) == state:
            return
        await tick(dut)
    assert False, f"Timed out waiting for state {state}: {dut.state.value}"


async def offer(dut, card):
    dut.prng_ready.value = 0
    for _ in range(8):
        if int(dut.dealer_ready.value):
            break
        await tick(dut)
    else:
        assert False, "Dealer did not request a candidate"
    dut.candidate.value = card
    dut.prng_ready.value = 1
    await tick(dut)
    dut.prng_ready.value = 0


async def reject_candidate(dut, card):
    before = hand(dut)
    await offer(dut, card)
    assert hand(dut) == before, f"Rejected candidate {card:#04x} changed the hand"
    assert (
        int(dut.dealer_ready.value) == 1
    ), f"Dealer stopped requesting cards after {card:#04x}"


async def deal(dut, cards, holds=0):
    await press_deal_draw(dut, holds)
    for card in cards:
        await offer(dut, card)
    await wait_state(dut, 2)
    assert hand(dut) == cards
    assert int(dut.hand_type.value) == reference(cards)


@cocotb.test()
async def basic_deal_draw_round(dut):
    """Reset, deal five cards, replace two, and credit two pair exactly once."""
    dut = dut.core_unit
    await reset(dut)
    assert int(dut.can_deal.value) == 1
    initial = [2, 0x15, 0x29, 0x3B, 13]
    await deal(dut, initial)
    assert int(dut.balance.value) == 95
    assert int(dut.can_deal.value) == 0

    await press_deal_draw(dut, 0b10101)  # Keep cards 1, 3, and 5.
    await offer(dut, 0x12)  # Pair of twos.
    await offer(dut, 0x1D)  # First king scored in this pass.
    assert int(dut.hand_type.value) == 0
    # The held king completes two pair on the next clock without a candidate.
    await tick(dut)
    assert int(dut.state.value) == 3
    assert int(dut.hand_type.value) == 2
    await tick(dut)
    assert int(dut.state.value) == 4
    assert int(dut.hand_type.value) == 2
    assert int(dut.result_payout.value) == 0
    assert int(dut.balance.value) == 95
    await tick(dut)
    assert int(dut.state.value) == 5
    assert hand(dut) == [2, 0x12, 0x29, 0x1D, 13]
    assert int(dut.hand_type.value) == 2
    assert int(dut.result_payout.value) == 10
    assert int(dut.balance.value) == 105
    assert int(dut.can_deal.value) == 1

    # A raw fast-mode press is remembered while the award is still committing.
    dut.deal_draw_pulse.value = 1
    await tick(dut)
    dut.deal_draw_pulse.value = 0
    for _ in range(WALLET_UPDATE_CYCLES - 1):
        assert int(dut.state.value) == 5
        assert int(dut.balance.value) == 105
        assert int(dut.credit_digits.value) == 0x00095
        await tick(dut)
    assert int(dut.state.value) == 5
    assert int(dut.balance.value) == 105
    assert int(dut.credit_digits.value) == 0x00105
    await tick(dut)
    assert int(dut.state.value) == 1
    assert int(dut.balance.value) == 100


@cocotb.test()
async def hold_switches_do_not_trigger_deal_or_draw(dut):
    """Changing hold levels only selects cards; Deal/Draw requires its pulse."""
    dut = dut.core_unit
    await reset(dut)
    for holds in [1, 0b10101, 31, 0]:
        dut.hold_mask.value = holds
        await tick(dut, 2)
        assert int(dut.state.value) == 0
        assert int(dut.balance.value) == 100
        assert int(dut.cards.value) == 0
        assert int(dut.dealer_ready.value) == 0

    # Hold switches must not prevent any of the five initial cards being dealt.
    initial = [2, 0x15, 0x29, 0x3B, 13]
    await deal(dut, initial, holds=31)
    for holds in [31, 0b10101, 0, 0b01010]:
        dut.hold_mask.value = holds
        await tick(dut, 2)
        assert int(dut.state.value) == 2
        assert int(dut.held_cards.value) == holds
        assert hand(dut) == initial
        assert int(dut.balance.value) == 95
        assert int(dut.dealer_ready.value) == 0

    # A separate Deal/Draw pulse starts the draw. With all cards held, no
    # candidate is required, and subsequent switch changes cannot alter it.
    await press_deal_draw(dut, 31)
    dut.hold_mask.value = 0
    await wait_state(dut, 5)
    assert hand(dut) == initial
    assert int(dut.held_cards.value) == 31
    assert int(dut.balance.value) == 95
    dut.hold_mask.value = 0b01010
    await tick(dut, 2)
    assert int(dut.state.value) == 5
    assert int(dut.held_cards.value) == 31
    assert int(dut.balance.value) == 95


# feed known and random 5 card hands to verify scoring and payout,
# crosscheck against known score and PAYOUT table.
@cocotb.test()
async def scoring_and_payout_through_core(dut):
    """Drive the production dealer and evaluator with controlled candidates."""
    dut = dut.core_unit
    await reset(dut)

    async def check_round(initial, category, draw=None):
        if not int(dut.can_deal.value):
            await reset(dut)
        balance_before = int(dut.balance.value)
        await deal(dut, initial)
        assert int(dut.result_payout.value) == 0

        # Hold the directed hand or replace every slot with a randomized draw.
        await press_deal_draw(dut, 31 if draw is None else 0)
        if draw is not None:
            for card in draw:
                await offer(dut, card)
        await wait_state(dut, 5)

        final_hand = initial if draw is None else draw
        assert hand(dut) == final_hand
        payout = PAYOUTS[category]
        balance = min(balance_before - 5 + payout, 65535)
        for _ in range(2):
            assert int(dut.hand_type.value) == category, final_hand
            assert int(dut.result_payout.value) == payout, final_hand
            assert int(dut.balance.value) == balance, final_hand
            await tick(dut)

    # Start with a win followed by a loss to check that a new deal clears the award.
    cases = [
        ([10, 11, 12, 13, 14], 9),
        ([2, 0x15, 0x29, 0x3B, 13], 0),
        ([11, 0x1B, 0x22, 0x35, 9], 1),
        ([10, 0x1A, 0x22, 0x35, 9], 0),
        ([2, 0x12, 0x2D, 0x3D, 9], 2),
        ([7, 0x17, 0x27, 0x3B, 14], 3),
        ([2, 5, 8, 11, 14], 5),
        ([7, 0x17, 0x27, 0x3E, 14], 6),
        ([7, 0x17, 0x27, 0x37, 14], 7),
        ([12, 0x1D, 0x2E, 0x32, 3], 0),  # Ace cannot wrap through king and two.
    ]
    for low in range(1, 11):
        ranks = [14, 2, 3, 4, 5] if low == 1 else list(range(low, low + 5))
        cases.append(([r | ((i % 4) << 4) for i, r in enumerate(ranks)], 4))
        for suit in range(4):
            if low == 10 and suit == 0:
                continue  # The opening royal flush is already covered.
            cases.append(([r | (suit << 4) for r in ranks], 9 if low == 10 else 8))
    for cards, category in cases:
        for ordered in permutations(cards):
            await check_round(list(ordered), category)

    # Compare randomized deals and complete redraws with the Python reference.
    rng = random.Random(298)
    for _ in range(3000):
        cards = rng.sample(DECK, 10)
        initial, draw = cards[:5], cards[5:]
        await check_round(initial, reference(draw), draw)


# check card rejection, change the hold switches after Draw starts
# and verify the original holds still apply.
@cocotb.test()
async def rejection_holds_and_accounting(dut):
    dut = dut.core_unit
    await reset(dut)
    await press_deal_draw(dut)
    assert int(dut.balance.value) == 95
    await tick(dut, 4)  # No valid candidate: must stall.
    assert int(dut.cards.value) == 0
    await reject_candidate(dut, 0)
    initial = [2, 0x15, 0x29, 0x3B, 13]
    await offer(dut, initial[0])
    await press_deal_draw(dut)  # Busy actions do not restart or debit again.
    await reject_candidate(dut, initial[0])
    assert hand(dut) == [initial[0], 0, 0, 0, 0]
    for card in initial[1:]:
        await offer(dut, card)
    await wait_state(dut, 2)
    assert int(dut.balance.value) == 95
    await press_deal_draw(dut, 0b10101)
    dut.hold_mask.value = 0  # Snapshot must survive subsequent switch changes.
    await reject_candidate(dut, initial[1])  # Discarded cards cannot return.
    await offer(dut, 0x12)
    await reject_candidate(dut, initial[3])
    await offer(dut, 0x1D)
    await wait_state(dut, 5)
    assert hand(dut) == [2, 0x12, 0x29, 0x1D, 13]
    assert int(dut.held_cards.value) == 0b10101
    assert int(dut.hand_type.value) == 2
    assert int(dut.result_payout.value) == 10
    assert int(dut.balance.value) == 105
    await tick(dut, 10)
    assert int(dut.balance.value) == 105  # Award exactly once.
    royal = [10, 11, 12, 13, 14]
    await deal(dut, royal)
    await press_deal_draw(dut, 31)
    await wait_state(dut, 5)  # Hold all needs no RNG candidate.
    assert int(dut.balance.value) == 4100
    assert int(dut.hand_type.value) == 9


# test dealer candidate validity for all 6-bit card codes
@cocotb.test()
async def dealer_candidate_codes(dut):
    """Check all 64 candidate codes through the dealer's card interface."""
    dut = dut.core_unit
    await reset(dut)
    invalid_codes = [(s << 4) | r for s in range(4) for r in (0, 1, 15)]
    for rank in range(2, 15):
        # Every valid code is accepted in an initial hand across these rounds.
        initial = [(s << 4) | rank for s in range(4)]
        initial.append(2 if rank == 14 else rank + 1)
        replacements = [c for c in DECK if c not in initial][:5]
        await press_deal_draw(dut)
        expected = [0] * 5
        assert hand(dut) == expected

        # A valid code is ignored until the PRNG asserts ready.
        dut.candidate.value = initial[0]
        await tick(dut)
        assert hand(dut) == expected
        for slot, card in enumerate(initial):
            await offer(dut, card)
            expected[slot] = card
            assert hand(dut) == expected
            if slot == 0:
                for rejected in invalid_codes + [card]:
                    await reject_candidate(dut, rejected)
        await wait_state(dut, 2)
        assert hand(dut) == initial

        await press_deal_draw(
            dut
        )  # Replace all five while excluding the initial cards.
        for rejected in initial + invalid_codes:
            await reject_candidate(dut, rejected)
        for slot, card in enumerate(replacements):
            await offer(dut, card)
            expected[slot] = card
            assert hand(dut) == expected
        await wait_state(dut, 5)
        assert hand(dut) == replacements
    await reset(dut)


@cocotb.test()
async def all_hold_masks_and_random_rounds(dut):
    dut = dut.core_unit
    rng = random.Random(52)
    await reset(dut)
    expected_balance = 100
    for holds in range(32):
        # Reset each scenario to avoid bankruptcy hiding a hold-mask case.
        await reset(dut)
        expected_balance = 95
        selected = rng.sample(DECK, 10)
        initial, replacements = selected[:5], iter(selected[5:])
        await deal(dut, initial)
        await press_deal_draw(dut, holds)
        expected = initial[:]
        for i in range(5):
            if not (holds >> i) & 1:
                replacement = next(replacements)
                await tick(dut, rng.randrange(3))
                await offer(dut, replacement)
                expected[i] = replacement
        await wait_state(dut, 5)
        category = reference(expected)
        assert hand(dut) == expected
        assert int(dut.hand_type.value) == category
        assert int(dut.balance.value) == expected_balance + PAYOUTS[category]


# zero blocks a deal, five buys a deal, awards saturate correctly,
# and committed display digits match the balance.
@cocotb.test()
async def balance_arithmetic_boundaries(dut):
    """Check reachable credit boundaries and the decimal display commit."""
    dut = dut.core_unit

    async def seed_balance(amount):
        # Seed the committed decimal digits, whose units digit is either 0 or 5.
        digits = int(str(amount), 16)
        dut.wallet.account.value = ((digits >> 4) << 1) | (digits & 1)
        await Timer(1, unit="ns")

    for starting_balance in [0, 5, 10, 65535]:
        await reset(dut)
        await seed_balance(starting_balance)
        assert int(dut.can_deal.value) == (starting_balance >= 5)
        await press_deal_draw(dut)
        assert int(dut.state.value) == (1 if starting_balance >= 5 else 0)
        assert int(dut.balance.value) == (
            starting_balance - 5 if starting_balance >= 5 else starting_balance
        )

    hands = [
        ([2, 0x15, 0x29, 0x3B, 13], 0),
        ([11, 0x1B, 0x22, 0x35, 9], 5),
        ([10, 11, 12, 13, 14], 4000),
    ]
    for cards, payout in hands:
        for starting_balance in sorted({0, 65530 - payout, 65535 - payout, 65535}):
            await reset(dut)
            await deal(dut, cards)
            await seed_balance(starting_balance)
            await press_deal_draw(dut, 31)
            await wait_state(dut, 5)
            expected = min(65535, starting_balance + payout)
            assert int(dut.result_payout.value) == payout
            assert int(dut.balance.value) == expected
            await tick(dut, WALLET_UPDATE_CYCLES)
            assert int(dut.balance.value) == expected
            assert int(dut.credit_digits.value) == int(str(expected), 16)


@cocotb.test()
async def ten_card_round_rejection_and_reuse(dut):
    """Reject every earlier card while filling a round, then reuse them next round."""
    dut = dut.core_unit
    await reset(dut)
    initial = [2, 0x12, 0x22, 0x32, 14]
    replacements = [0x1E, 0x2E, 0x3E, 13, 0x1D]
    await deal(dut, initial)
    await press_deal_draw(dut, 0)
    consumed = initial[:]
    expected = initial[:]
    for slot, replacement in enumerate(replacements):
        # Exercise every occupied entry, including replacements and discards.
        for duplicate in consumed:
            await reject_candidate(dut, duplicate)
        await offer(dut, replacement)
        consumed.append(replacement)
        expected[slot] = replacement
        assert hand(dut) == expected
    await wait_state(dut, 5)

    # A fresh deal must ignore every stale entry from the full previous round.
    await deal(dut, replacements)
    await press_deal_draw(dut, 0)
    for card in initial:
        await offer(dut, card)
    await wait_state(dut, 5)
    assert hand(dut) == initial


@cocotb.test()
async def bankruptcy_overflow_and_reset(dut):
    dut = dut.core_unit
    await reset(dut)
    losing = [2, 0x15, 0x29, 0x3B, 13]
    for round_number in range(20):
        await deal(dut, losing)
        await press_deal_draw(dut, 31)
        await wait_state(dut, 5)
        assert int(dut.balance.value) == 100 - 5 * (round_number + 1)
    assert int(dut.can_deal.value) == 0
    await press_deal_draw(dut)
    assert int(dut.state.value) == 5
    assert int(dut.balance.value) == 0
    await reset(dut)
    royal = [10, 11, 12, 13, 14]
    for _ in range(18):
        await deal(dut, royal)
        await press_deal_draw(dut, 31)
        await wait_state(dut, 5)
    assert int(dut.balance.value) == 65535
    # Asynchronous reset while filling both an initial hand and a draw.
    await press_deal_draw(dut)
    await offer(dut, 2)
    await reset(dut)
    await deal(dut, losing)
    await press_deal_draw(dut)
    await offer(dut, 3)
    await reset(dut)
    await deal(dut, royal)
    await press_deal_draw(dut, 31)
    await wait_state(dut, 5)
    assert int(dut.balance.value) == 4095
