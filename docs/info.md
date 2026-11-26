## How it works

Video Poker is a five-card draw game. You start with 100 credits. Deal costs
five credits. Choose which cards to keep, then draw once. The chip replaces
the other cards and credits any award. The display shows the cards, holds,
hand name, balance, and round result.

A zero-payout round shows `GAME OVER`. You can start another round if at
least five credits remain. Reset starts a new session.

## How to test

Supply a 25 MHz clock and keep `ena` high. Connect five hold switches, a
Deal/Draw button, an eight-bit seed source, and a VGA resistor DAC or
compatible interface.

| Pins | Function |
| --- | --- |
| `clk` | 25 MHz clock, rising edge |
| `rst_n` | Active-low asynchronous reset |
| `ui_in[4:0]` | Active-high hold switches, card 1 on bit 0 |
| `ui_in[5]` | Active-high Deal/Draw button |
| `ui_in[7:6]` | Unused |
| `uio_in[7:0]` | PRNG seed |
| `uo_out[2:0]` | VGA blue, green, red high bits |
| `uo_out[3]` | VGA vertical sync |
| `uo_out[6:4]` | VGA blue, green, red low bits |
| `uo_out[7]` | VGA horizontal sync |

1. Set the seed and release the button. Assert reset, then release it. Keep
   the seed stable through the first rising clock edge after release. Seed 0
   behaves like seed 1. The display should show 100 credits.
2. Press and release Deal/Draw. Check for five cards and 95 credits.
3. Turn on the switches for the cards you want to keep. Check the HOLD labels.
4. Press and release Deal/Draw. Check that held cards stay, the other cards
   change, and the balance increases by the award, if any.
5. Deal again to check that the balance carries over. Reset to restore 100.

The button requires about 20 ms at a stable level to register either a press
or a release. The bidirectional pins are configured as inputs.
