"""All hand names, centered geometry, state visibility, and white/yellow stages."""

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def hand_message_requests(dut):
    names = {
        1: "JACKS OR BETTER",
        2: "TWO PAIR",
        3: "THREE OF A KIND",
        4: "STRAIGHT",
        5: "FLUSH",
        6: "FULL HOUSE",
        7: "FOUR OF A KIND",
        8: "STRAIGHT FLUSH",
        9: "ROYAL FLUSH",
    }
    characters = " 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

    async def pixel(x, y):
        dut.message_x.value = x
        dut.message_y.value = y
        await Timer(1, unit="ns")
        return (
            int(dut.message_active.value),
            int(dut.message_glyph_id.value),
            int(dut.message_glyph_col.value),
            int(dut.message_glyph_row.value),
        )

    for state in (2, 4, 5):
        dut.message_state.value = state
        for category, name in names.items():
            dut.message_hand_type.value = category
            left = 320 - len(name) * 16
            for column, character in enumerate(name):
                glyph_left = left + column * 32
                assert await pixel(glyph_left, 88) == (
                    1,
                    characters.index(character),
                    0,
                    4,
                )
                assert (await pixel(glyph_left + 24, 88))[0] == 0
                assert int(dut.message_yellow.value) == (state != 2)
            for x, y in ((63, 80), (576, 80), (left, 79), (left, 104)):
                assert (await pixel(x, y))[0] == 0

    # Each glyph pixel covers two columns and two rows on screen.
    dut.message_state.value = 2
    dut.message_hand_type.value = 1
    left = 320 - len(names[1]) * 16
    for y in range(24):
        for x in range(24):
            assert await pixel(left + x, 80 + y) == (
                1,
                characters.index("J"),
                x // 2,
                y // 2,
            )

    for state in (0, 1, 3, 6, 7):
        dut.message_state.value = state
        dut.message_hand_type.value = 9
        assert (await pixel(144, 80))[0] == 0
    for state in (2, 4, 5):
        dut.message_state.value = state
        for category in (0, 10, 11, 12, 13, 14, 15):
            dut.message_hand_type.value = category
            assert (await pixel(160, 80))[0] == 0
