"""Card geometry and centered rank and suit glyphs."""

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def card_faces_and_indices(dut):
    # Sample x, y
    async def sample(x, y):
        dut.card_x.value = x
        dut.card_y.value = y
        await Timer(1, unit="ns")
        return tuple(
            int(signal.value)
            for signal in (
                dut.card_active,
                dut.card_text_active,
                dut.card_glyph_id,
                dut.card_glyph_col,
                dut.card_glyph_row,
                dut.card_red,
            )
        )

    # Check card boundaries are correct
    dut.card_values.value = 0
    for slot in range(5):
        left = 128 * slot
        for x, y, inside in (
            (8, 163, False),
            (9, 163, True),
            (118, 316, True),
            (119, 316, False),
            (64, 162, False),
            (64, 317, False),
        ):
            assert (await sample(left + x, y))[:2] == (int(inside), 0)

    # Check all possible rank + suit combinations
    rank_glyphs = {
        **{rank: rank + 1 for rank in range(2, 10)},
        11: 20,
        12: 27,
        13: 21,
        14: 11,
    }
    for slot in range(5):
        left = 128 * slot
        for suit in range(4):
            red = int(suit in (1, 2))
            for rank in range(2, 15):
                dut.card_values.value = ((suit << 4) | rank) << (6 * slot)
                rank_cells = (
                    ((16, 2), (64, 1)) if rank == 10 else ((40, rank_glyphs[rank]),)
                )
                # Check that top-left and bottom-right pixels of rank are marked as correct glyph
                for x, glyph in rank_cells:
                    assert await sample(left + x, 184) == (1, 1, glyph, 0, 0, red)
                    assert await sample(left + x + 47, 231) == (
                        1,
                        1,
                        glyph,
                        11,
                        11,
                        red,
                    )
                # Check that top-left and bottom-right pixels of suit are marked as correct glyph
                assert await sample(left + 40, 248) == (1, 1, 37 + suit, 0, 0, red)
                assert await sample(left + 87, 295) == (1, 1, 37 + suit, 11, 11, red)
                # Check that pixels outside of rank and suit regions are not marked as glyphs
                for x, y in ((12, 170), (64, 183), (64, 232), (88, 248), (64, 296)):
                    assert (await sample(left + x, y))[:2] == (1, 0)
