"""Native footer results: all awards, zero padding, doubled pixels, and visibility."""

import cocotb
from cocotb.triggers import Timer
from test_core import PAYOUTS


@cocotb.test()
async def win_banner_requests(dut):
    characters = " 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    dut.status_clk.value = 0
    dut.status_rst_n.value = 0
    dut.status_balance.value = 100
    dut.status_state.value = 5
    dut.status_payout.value = 0
    await Timer(1, unit="ns")
    dut.status_rst_n.value = 1

    async def pixel(x, y):
        dut.status_x.value = x
        dut.status_y.value = y
        await Timer(1, unit="ns")
        return (
            int(dut.status_text_active.value),
            int(dut.status_glyph_id.value),
            int(dut.status_glyph_col.value),
            int(dut.status_glyph_row.value),
        )

    for payout in PAYOUTS:
        dut.status_payout.value = payout
        text = f"WIN {payout:04d} " if payout else "GAME OVER"
        for column, character in enumerate(text):
            assert await pixel(192 + 32 * column, 384) == (
                1,
                characters.index(character),
                0,
                0,
            )
            assert await pixel(215 + 32 * column, 407) == (
                1,
                characters.index(character),
                11,
                11,
            )
        for x, y in ((191, 384), (480, 384), (320, 383), (320, 408), (320, 340)):
            assert (await pixel(x, y))[0] == 0

    dut.status_payout.value = 5
    for y in range(24):
        for x in range(24):
            assert await pixel(192 + x, 384 + y) == (
                1,
                characters.index("W"),
                x // 2,
                y // 2,
            )
    for state in (0, 1, 2, 3, 4, 6, 7):
        dut.status_state.value = state
        assert (await pixel(320, 384))[0] == 0
    dut.status_state.value = 5
    for payout in range(4096):
        dut.status_payout.value = payout
        assert (await pixel(320, 384))[0] == int(payout in PAYOUTS)
