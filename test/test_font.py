"""Tests font glyph IDs, pixel orientation, and blank regions in the font ROM."""

import hashlib

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def font_character_mapping(dut):
    glyphs = {}
    encoded = bytearray()

    # Read every glyph in the font, including unused IDs, to verify that
    # supported characters render correctly and unsupported ones stay blank.
    for glyph_id in range(64):
        rows = []
        dut.font_glyph_id.value = glyph_id

        # Each glyph is queried as a 16x16 grid, although the actual font
        # only uses 12x12 pixels.
        for row in range(16):
            dut.font_glyph_row.value = row
            value = 0

            for col in range(16):
                dut.font_glyph_col.value = col
                await Timer(1, unit="ns")

                ink = dut.font_ink_pixel.value
                assert ink.is_resolvable

                # The four columns beyond the 12-pixel glyph width
                # should never contain ink.
                if col >= 12:
                    assert int(ink) == 0, (glyph_id, row, col)
                else:
                    # Store each pixel in its corresponding bit position.
                    value |= int(ink) << col

            # Add each row to a byte sequence in a consistent order.
            # This is used later to verify the entire font against a known hash.
            encoded.extend(value.to_bytes(2, "big"))

            # Glyph ID 0, IDs above 40, and rows below the 12-pixel
            # glyph height should all be blank.
            if glyph_id == 0 or glyph_id >= 41 or row >= 12:
                assert value == 0, (glyph_id, row, value)

            rows.append(value)

        # Every supported glyph (IDs 1-40) must contain at least one
        # visible pixel. Save its 12 actual rows for further checks.
        if 1 <= glyph_id <= 40:
            assert any(rows), f"Missing glyph for character ID {glyph_id}"
            glyphs[glyph_id] = tuple(rows[:12])

    # The compact font intentionally uses the same bitmap for 0 and O.
    assert glyphs[1] == glyphs[25]

    # There are 40 supported glyph IDs, but only 39 unique bitmaps
    # because 0 and O share the same appearance.
    assert (
        len(set(glyphs.values())) == 39
    ), "All other supported glyphs must be distinct"

    # Check a few known glyphs to catch incorrect character mappings,
    # missing pixels, or changes to the font's pixel layout.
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

    # Suit glyphs use the same C/D/H/S ordering as the card logic.
    # Each row should be horizontally centered.
    for suit in range(37, 41):
        assert all(f"{bits:012b}" == f"{bits:012b}"[::-1] for bits in glyphs[suit])

    # Check important rows of each suit to catch changes to their shapes.
    assert glyphs[37][0] == 0b000011110000  # Club
    assert glyphs[38][0] == 0b000001100000  # Diamond
    assert glyphs[39][0] == 0b001110011100  # Heart
    assert glyphs[40][0] == 0b000001100000  # Spade

    # Diamonds and hearts have no visible pixels in their bottom two rows.
    assert glyphs[38][10:] == (0, 0)
    assert glyphs[39][10:] == (0, 0)

    # The spade has a visible stem at the bottom of its glyph.
    assert glyphs[40][11] == 0b000111111000

    # Verify the complete font bitmap, including blank IDs and unused
    # pixels, against a known checksum. This catches any unexpected
    # change to the font ROM, even if the individual checks still pass.
    assert (
        hashlib.sha256(encoded).hexdigest()
        == "e061f854056bf5acd18a4b654d35960a333aa2c286a5cdc2264afe4356f122ac"
    )
