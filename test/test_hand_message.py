"""Tests hand-name glyphs, centered positioning, visibility, and text colours."""

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def hand_message_requests(dut):
    # Map each poker hand category to the name displayed on screen.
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

    # Font glyph IDs follow this ordering: space, digits, then letters.
    characters = " 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

    # Set a screen coordinate and read the corresponding text-rendering signals.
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

    # Hand messages should be visible during the deal/result states.
    # Check every supported hand category in each of these states.
    for state in (2, 4, 5):
        dut.message_state.value = state

        for category, name in names.items():
            dut.message_hand_type.value = category

            # Position the text relative to the screen center.
            # Each character advances by 32 pixels horizontally.
            left = 320 - len(name) * 16

            for column, character in enumerate(name):
                glyph_left = left + column * 32

                # Check that each character starts at the correct position
                # and selects the expected font glyph.
                assert await pixel(glyph_left, 88) == (
                    1,
                    characters.index(character),
                    0,
                    4,
                )

                # Each glyph is 24 pixels wide, so the next pixel after
                # its right edge should not activate text rendering.
                assert (await pixel(glyph_left + 24, 88))[0] == 0

                # Messages are white during state 2 and yellow during
                # the result states (4 and 5).
                assert int(dut.message_yellow.value) == (state != 2)

            # Check the outer boundaries of the message rendering area.
            # Pixels outside the allowed horizontal and vertical ranges
            # should not activate the text renderer.
            for x, y in ((63, 80), (576, 80), (left, 79), (left, 104)):
                assert (await pixel(x, y))[0] == 0

    # Verify the internal coordinates of a glyph.
    # Each font pixel is doubled to cover a 2x2 block on the screen.
    dut.message_state.value = 2
    dut.message_hand_type.value = 1

    left = 320 - len(names[1]) * 16

    # Check every screen pixel within the first character (J).
    # Each pair of screen columns/rows maps to one font glyph column/row.
    for y in range(24):
        for x in range(24):
            assert await pixel(left + x, 80 + y) == (
                1,
                characters.index("J"),
                x // 2,
                y // 2,
            )

    # Messages should be hidden in states where no hand name is displayed.
    for state in (0, 1, 3, 6, 7):
        dut.message_state.value = state
        dut.message_hand_type.value = 9
        assert (await pixel(144, 80))[0] == 0

    # Unsupported hand categories should not produce a message,
    # even when the display is in a state where messages are normally visible.
    for state in (2, 4, 5):
        dut.message_state.value = state

        for category in (0, 10, 11, 12, 13, 14, 15):
            dut.message_hand_type.value = category
            assert (await pixel(160, 80))[0] == 0
