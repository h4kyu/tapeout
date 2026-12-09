# Game logic

`project.v` connects the player controls, PRNG, poker core, and VGA renderer.
All logic uses the same 25 MHz clock and active-low asynchronous reset.

## Round flow

| State | Code | Behavior |
| --- | ---: | --- |
| IDLE | 0 | Wait for Deal with at least five credits. |
| DEALING | 1 | Deduct the wager on entry. Fill five card slots. |
| HOLD | 2 | Show the completed hand and track the hold switches. |
| DRAWING | 3 | Capture the hold mask on entry. Replace unheld slots. |
| EVALUATE | 4 | Use the completed draw's category to credit the award once. |
| RESULT | 5 | Keep the final hand and award. An affordable Deal starts the next round. |

The held mask stays fixed through the draw and result. Holding all five
finishes the draw without consuming a candidate. Button events during busy
states are ignored. Reset clears the round and restores 100 credits. The
balance saturates at 65,535. A balance below five blocks the next deal.

The decimal wallet exposes the new balance immediately and commits the display
digits five clocks later. With short simulation debounce settings, a deal press
received during an award waits for that commit before starting the next round.

## Cards and controls

- `poker_inputs.v` synchronizes the switches and emits one pulse per debounced
  press. A debounced release rearms the button.
- `prng.v` samples the seed on the first rising edge after reset. Zero maps to
  one. The eight-bit LFSR then advances every clock with a period of 255.
  Replays require the same seed and cycle timing.
- `poker_dealer.v` takes candidates when both ready signals are high. It
  rejects invalid ranks and cards already used that round. The original hand
  stays in the used set during the draw, including discarded cards. Each held
  or newly accepted card advances the slot and supplies a scoring step.
- A card packs a two-bit suit above a four-bit rank. Suits 0–3 are clubs,
  diamonds, hearts, and spades. Ranks 2–14 run from two through ace. The first
  card occupies bits 5–0, and hold bit 0 controls that slot.
- `poker_evaluator.v` updates the score as each slot advances. The score is
  ready when the fifth card is processed, for both the initial deal and the
  draw. Ace is high except in A-2-3-4-5. The evaluator also looks up the award,
  and the core exposes the final payout during RESULT.

## Payouts

| Hand | Code | Credits |
| --- | ---: | ---: |
| Royal flush | 9 | 4000 |
| Straight flush | 8 | 250 |
| Four of a kind | 7 | 125 |
| Full house | 6 | 45 |
| Flush | 5 | 30 |
| Straight | 4 | 20 |
| Three of a kind | 3 | 15 |
| Two pair | 2 | 10 |
| Jacks or better | 1 | 5 |
| All other hands | 0 | 0 |

For example, two pair on the first round leaves `100 - 5 + 10 = 105`
credits. See [the VGA guide](vga-renderer.md) for the display and
[verification](testing.md) for the test suites.
