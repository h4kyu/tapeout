"""Character IDs, row orientation, and blank fallbacks for the on-chip font."""

import hashlib
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def font_character_mapping(dut):
    glyphs = {}
    encoded = bytearray()
    for character in range(64):
        rows = []
        dut.font_glyph_id.value = character
        for row in range(16):
            dut.font_glyph_row.value = row
            value = 0
            for col in range(16):
                dut.font_glyph_col.value = col
                await Timer(1, unit="ns")
                ink = dut.font_ink_pixel.value
                assert ink.is_resolvable
                if col >= 12:
                    assert int(ink) == 0, (character, row, col)
                else:
                    value |= int(ink) << col
            encoded.extend(value.to_bytes(2, "big"))
            if character == 0 or character >= 41 or row >= 12:
                assert value == 0, (character, row, value)
            rows.append(value)
        if 1 <= character <= 40:
            assert any(rows), f"Missing glyph for character ID {character}"
            glyphs[character] = tuple(rows[:12])

    # The compact production font shares the 0 and O bitmap.
    assert glyphs[1] == glyphs[25]
    assert (
        len(set(glyphs.values())) == 39
    ), "All other supported glyphs must be distinct"
    # Pin down the live digit/letter ID offsets and pixel order.
    assert glyphs[1] == (
        0,
        2044,
        2044,
        1820,
        1820,
        1820,
        1820,
        1820,
        1820,
        2044,
        2044,
        0,
    )  # 0
    assert glyphs[11] == (
        0,
        224,
        224,
        1820,
        1820,
        2044,
        2044,
        1820,
        1820,
        1820,
        1820,
        0,
    )  # A
    assert glyphs[36] == (
        0,
        2044,
        2044,
        28,
        28,
        224,
        224,
        1792,
        1792,
        2044,
        2044,
        0,
    )  # Z

    # Suit IDs follow the core's C/D/H/S order and are horizontally symmetric.
    for suit in range(37, 41):
        assert all(f"{bits:012b}" == f"{bits:012b}"[::-1] for bits in glyphs[suit])
    assert glyphs[37][0] == 0b000011110000  # Club lobe
    assert glyphs[38][0] == 0b000001100000  # Diamond point
    assert glyphs[39][0] == 0b001110011100  # Heart lobes
    assert glyphs[40][0] == 0b000001100000  # Spade point
    assert glyphs[38][10:] == (0, 0)
    assert glyphs[39][10:] == (0, 0)
    assert glyphs[40][11] == 0b000111111000  # Spade stem base

    assert (
        hashlib.sha256(encoded).hexdigest()
        == "e061f854056bf5acd18a4b654d35960a333aa2c286a5cdc2264afe4356f122ac"
    )
