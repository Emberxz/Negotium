# Overnight work

Everything here is on the branch `overnight-unlocks`. Nothing has been pushed or put live. The pictures are in `test_screenshots/overnight/`, with a 49 second clip, `gameplay.mp4`.

Ratings are my own opinion of how much each idea adds, out of 10.

## For you to decide

1. Take all of it, or only parts. The table under "Taking only parts" says what goes together.
2. Which box you like. `box_1` is in. Swapping to another takes a minute.
3. Whether the cat is right for the hallway's empty spot. You saw a coffee pot, a cat and a vine earlier and hadn't picked one.
4. Whether you want the contracts to change the game this much. Play Freelance and Hot Desk before you decide.

## What's new

### Items you unlock
Commits: `942c6cb`, `40212d9`. Rating: 9. Pictures 01 to 10 and 17.

There are 14 new items, and each one comes from an award. After the day an old office envelope drops onto the page with everyone's name crossed off but yours. Tap it and the item comes out, usually straight into that day's drawer. Most players get the first one after their first day.

| Item | What it does | How you get it |
|---|---|---|
| Yo-yo | Your first miss each day comes back to your hand | Meet a quota |
| Fax Machine | When a chain reaches 4, a 4 drops into the bin | Reach a chain of 5 |
| Carbon Paper | One paper a day: the ball it merges into gets a copy | Make a 64 |
| Dartboard | +0.05 Synergy for each paper in a row that goes in, up to +1 | A week without a miss |
| Gold Watch | x2 Synergy on days with a boss | Score 5 times a quota |
| Rubber Band Ball | Every chain of 5 adds +0.2 Synergy for the rest of the run | Reach a chain of 10 |
| Filing Cabinet | Tomorrow starts with your biggest ball, at half its number (64 at most) | Make a 256 |
| Long Lunch | Clocking out saves up to 9 papers, up from 6 | Clock out with 6 or more left |
| Origami Frog | One paper a day hops to its match, up to 3 times | Finish 5 side projects |
| Vending Machine | +0.25 Synergy for each thing you've bought from the closet this run | Buy 10 things from the closet |
| Sick Note | A memo: go home, and today counts, but nothing from the drawer | Lose a run to a boss |
| Desk Lamp, Goldfish, Lucky Dice | Find out | Secret goals with a hint |

Locked items are grey outlines in the Hall of fame. Tapping one shows its goal and how far along you are. After a lost run, the report suggests the next goal.

Nobody loses anything. All 53 items and upgrades from the live game are still free for everyone. I tested saves in the live format: none at all, only settings, only a title, and a full one. Awards someone already has bring their items too, one envelope a day. The daily assignment uses every item for everyone.

### The box
Commits: `0fc4d48`, `471c12a`. Rating: 7. Pictures `box_1` to `box_4`, each in play and in the picker, and 19.

1. A records box with a hand hole and a taped label. This one is in.
2. A reused box, "Q3 FILES" and "PARTY HATS" crossed out, "MISC." written over them.
3. An open box with flaps, "THIS WAY UP" and "FRAGILE".
4. A see-through sketch with measurements.

To swap, change `BOX_STYLE` in `tools/draw_bins.gd` to `"reused"`, `"flaps"` or `"sketch"`, run `tools/bake_ink.gd -- bins sheet`, then import. The Mandatory Meeting boss closes the box with its own cardboard lid, drawn to fit box 1, so another box may need that lid adjusted.

### Contracts
Commits: `4af79f0`, `4b63e91`. Rating: 9. Pictures 11 to 13.

Four other ways to play a whole run, picked from a note beside Clock in. You unlock them with awards too.

- Part Time: 3 fewer papers a day, x1.75 Synergy.
- Double Shift: a boss every Wednesday too, and every boss gives an upgrade. Quotas +10%.
- Freelance: no drawer. The supply closet opens every night.
- Hot Desk: you start with 3 random items, and every Monday they turn into others.

### Hallway keepsakes
Commit: `db1dae5`. Rating: 7. Picture 14.

The awards that had no prize now put something in the hallway: an office cat, a mouse, a paper crane, a paper planet and a team photo of the bosses. The cat and the mouse answer when you tap them.

### An ending for the CEO
Commit: `6955b4c`. Rating: 6. Pictures 15 and 16.

Winning as CEO used to say the same as replaying an easy title. Now it says "The company is yours!" and gets you a chandelier. Someone who already won as CEO has to win once more, because old saves don't record it.

### Office events
Commit: `bcab2b9`. Rating: 7. Picture 18.

9 of the 11 events had a second choice that did nothing. Each now has a small reward or a gamble.

### Small things
Commit: `30b4291`. Rating: 5.

Chains of small balls now buzz lightly, a bit more with each step. Settings has a line about silent mode for people who hear nothing.

## Balance

No quota changed. The bot's win rate for a month as Intern:

| | Wins | Runs |
|---|---|---|
| New player, nothing unlocked | 60% | 180 |
| Everything unlocked | 58% | 180 |
| Part Time | 53% | 126 |
| Double Shift | 49% | 126 |
| Freelance | 52% | 126 |
| Hot Desk | 50% | 120 |
| Manager, everything unlocked | 20% | 60 |
| CEO, everything unlocked | 10% | 60 |

The strongest new item is the Rubber Band Ball: runs that had it by week 2 won 88% of the time (32 runs). Lucky Dice and Long Lunch looked weakest, at 43% and 36%. These are small samples. Before tonight Manager was 5 of 20 and CEO 1 of 10.

The fuzzer, which taps and throws at random, played 24 runs of 80 days on every title and contract and found nothing.

## Speed

Measured in the browser at phone size, against the live version:

| | Live | This branch |
|---|---|---|
| Engine memory | 95.8 MB | 95.8 MB |
| Pictures in memory | 30.4 MB | 31.8 MB |
| Game data to download | 7.06 MB | 7.99 MB |
| First picture | 0.6 s | 0.6 to 0.7 s |
| Longest freeze in 4 minutes | 11 ms | 14 ms, once, while starting |

Still screens draw nothing, as before. The extra data is the drawings for everything new. The box lid came after this measurement and adds one small picture.

## Taking only parts

I tried each revert, but didn't run the tests on what was left, so run `tests/run_all.sh` after.

| Leave out | Commits to revert, in this order |
|---|---|
| Event choices | `bcab2b9` |
| Buzz and silent mode line | `30b4291` |
| CEO ending | `6955b4c` |
| Mail waiting for the party | `40212d9` |
| Keepsakes, with the ending | `6955b4c`, `40212d9`, `db1dae5` |
| Contracts, with all of the above | `6955b4c`, `40212d9`, `db1dae5`, `4b63e91`, `4af79f0` |
| The new box | `471c12a`, `0fc4d48` |

From the ending down, the only conflict is the shared picture sheet, `game/art/ink.png` and `game/ink_map.gd`. Keep either side, then run `tools/bake_ink.gd -- sheet`.

The items themselves (`942c6cb`) can't come out alone, because contracts, keepsakes and the ending are built on them.

## Dropped

- Locking some of the old items for new players. Some live saves are nearly empty, so I couldn't always tell an old player from a new one, and a wrong guess would take something away.
- A Night Shift contract name. There's already a perfect pair called that, so it's Double Shift.
- More bosses. The 12 we have already vary the weeks, and the contracts add more than a 13th boss would.

## Not checked

- A real iPhone or any phone. The buzz can only be felt there.
- Contracts on job titles above Intern. The fuzzer played them, but I don't know how hard they are.
- Boxes 2 to 4 with Bigger Bin or a boss's lid over them.
- Whether a person finds the new things as fun as I do. The bot only counts wins.
