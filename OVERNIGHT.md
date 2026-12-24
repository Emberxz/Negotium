# Overnight work

Everything here is on the branch `overnight-unlocks`. Nothing has been pushed or put live. The pictures are in `test_screenshots/overnight/`, with a one minute clip, `gameplay.mp4`.

After you looked at it I made five changes: box 3 is the Archive box, the cat is gone, a computer mouse replaced the real one, the locked contracts show from the start, and the drawer shows ??? until the mail is opened. The pictures of those start with `final_`. The clip and pictures 03, 11, 12, 14, 19 and 20 are from before that.

Ratings are my own opinion of how much each idea adds, out of 10.

## For you to decide

1. Take all of it, or only parts. The table under "Taking only parts" says what goes together.
2. Whether you want the contracts to change the game this much. Play Freelance and Hot Desk before you decide.

## What's new

### Items you unlock
Commits: `942c6cb`, `40212d9`, `1bad030`, `46696a6`. Rating: 9. Pictures 01 to 10 and 17.

There are 14 new items, and each one comes from an award. After the day an old office envelope drops onto the page with everyone's name crossed off but yours. Tap it and the item comes out, usually straight into that day's drawer. Its place in the drawer shows ??? from the moment the drawer opens, and nothing in there can be taken until you've opened the envelope (`b838bc3`, pictures `final_drawer_before` and `final_drawer_after`). The first one comes after the second day of a run, then every other night at most.

| Item | What it does | How you get it |
|---|---|---|
| Yo-yo | Your first miss each day comes back to your hand | Meet a quota |
| Fax Machine | When a chain reaches 4, a 4 drops into the bin | Reach a chain of 5 |
| Carbon Paper | One paper a day: the ball it merges into gets a copy | Make a 64 |
| Dartboard | +0.05 Synergy for each paper in a row that goes in, up to +1 | A week without a miss |
| Gold Watch | x2 Synergy on days with a boss | Score 5 times a quota |
| Rubber Band Ball | Every chain of 5 adds +0.2 Synergy for the rest of the run, up to +2 | Reach a chain of 10 |
| Filing Cabinet | Tomorrow starts with your biggest ball, at half its number (64 at most) | Make a 256 |
| Long Lunch | Clocking out saves up to 9 papers, up from 6 | Clock out with 6 or more left |
| Origami Frog | One paper a day hops to its match, up to 3 times | Finish 5 side projects |
| Vending Machine | +0.25 Synergy for each thing you've bought from the closet this run | Buy 10 things from the closet |
| Sick Note | A memo: go home, and today counts, but nothing from the drawer | Lose a run to a boss |
| Desk Lamp, Goldfish, Lucky Dice | Find out | Secret goals with a hint |

Locked items are grey outlines in the Hall of fame. Tapping one shows its goal and how far along you are. After a lost run, the report suggests the next goal.

Nobody loses anything. All 53 items and upgrades from the live game are still free for everyone. I tested saves in the live format: none at all, only settings, only a title, and a full one. Awards someone already has bring their items too, one envelope at a time. The daily assignment uses every item for everyone.

### The box
Commits: `0fc4d48`, `471c12a`, `21b4a3c`, `b2e1f56`. Rating: 7. Pictures `final_box` and `final_box_lid`.

You picked box 3, the open one with flaps, "THIS WAY UP" and "FRAGILE". It's the Archive box now, and the drawings of the other three are deleted. The Mandatory Meeting boss closes it with its own cardboard lid. It works with Bigger Bin too.

### Contracts
Commits: `4af79f0`, `4b63e91`, `4e62405`. Rating: 9. Pictures 13 and `final_contracts_new_player`.

Four other ways to play a whole run, picked from a note beside Clock in. All four are locked for a new player, and each takes an award. Only Full Time, the normal game, is free.

- Part Time: 3 fewer papers a day, x1.75 Synergy. Beat a Friday boss.
- Double Shift: a boss every Wednesday too, and every boss gives an upgrade. Quotas +10%. Survive the month.
- Freelance: no drawer. The supply closet opens every night. Fill every slot on your desk.
- Hot Desk: you start with 3 random items, and every Monday they turn into others. Beat a boss with nothing on your desk.

The note is there from the first run, so the locked cards and their goals can be seen. An unlocked card names the award that earned it. There's no progress bar on the locked ones, because all four goals happen in one go and the game has nothing to count.

Each contract has its own climb from Intern to CEO. A title from the live game counts as Full Time, so nobody loses it.

### Hallway keepsakes
Commits: `db1dae5`, `da6a9ca`, `81d0194`. Rating: 7. Pictures `final_hallway` and `final_mouse_1` to `final_mouse_3`, and the clip `final_mouse.mp4`.

Four awards that had no prize now put something in the hallway: a computer mouse, a paper crane, a paper planet and a team photo of the bosses.

The computer mouse gets dragged across the floor like a small mouse, with its cord for a tail. It dashes, stops twice, and is gone in under 3 seconds. It crosses once soon after the hallway opens, then every 40 seconds. The end of its cord stays in view at the edge, and tapping that sends it back the other way. It stops when you open a page, and nothing is drawn between runs. It took the place of the mouse hole, and the same secret award brings it.

The cat and its sayings are gone, and its spot on the floor is empty. Its award, Spotless, is still there without a prize.

### An ending for the CEO
Commit: `6955b4c`. Rating: 6. Picture 15.

Winning as CEO used to say the same as replaying an easy title. Now it says "The company is yours!" and earns the Own boss award. The chandelier it used to bring is gone. Someone who already won as CEO has to win once more, because old saves don't record it.

### Office events
Commit: `bcab2b9`. Rating: 7. Picture 18.

9 of the 11 events had a second choice that did nothing. Each now has a small reward or a gamble.

### Small things
Commit: `30b4291`. Rating: 5.

Chains of small balls now buzz lightly, a bit more with each step. Settings has a line about silent mode for people who hear nothing.

Tips at the bottom of the page used to run over the corner labels, and now they fit between them (`af2d999`, picture 21). In long Overtime runs the "Week 26 Wed is waiting" line in the hallway shrinks to stay clear of the bin (`44bdac4`).

## A new player's first two runs

I had a bot with imperfect aim play two runs from an empty save, four times over, and logged everything that popped up. The first version was too busy: an envelope came on nearly every night of week 1, starting in the middle of the first drawer, and award slips ran out unseen behind it. Now the first night has no mail, there's a night off after each envelope, and slips wait their turn (`46696a6`). Week 1 brings two envelopes.

## Things I was asked to check

- Rubber Band Ball had no limit. In long runs it reached +8 Synergy, so it now stops at +2.
- Sick Note can't be farmed. A skipped day scores nothing, so it pays no clips and earns no awards, and you lose that night's drawer. It did count as a day without a miss for the side project, which I fixed.
- Goldfish picks its mood a day ahead and is the same for everyone in the daily. Closing the app doesn't change it.
- Box 1's bottom edge was curved like a round bin, so I made it straight. Box 3 has the curved bottom you saw in its picture. The floor the balls feel is the same in every bin.

## Balance

No quota changed. The bot's win rate for a month as Intern:

| | Wins | Runs |
|---|---|---|
| New player, nothing unlocked | 60% | 180 |
| Everything unlocked, final version | 57% | 240 |
| Part Time | 58% | 120 |
| Double Shift | 46% | 120 |
| Freelance | 53% | 120 |
| Hot Desk | 58% | 240 |

Hot Desk is two rounds together, 50% and then 67%, which shows how much these numbers can move by luck.

Every contract can be won higher up too. These are 60 runs each with everything unlocked:

| | Manager | CEO |
|---|---|---|
| Full Time | 30% | 13% |
| Part Time | 22% | 7% |
| Double Shift | 32% | 10% |
| Freelance | 27% | 8% |
| Hot Desk | 23% | 8% |

I first thought Lucky Dice and Long Lunch were weak. So I gave the bot one item at the start of each month and played 120 months per item. Lucky Dice won 56% and Long Lunch 61%, against 54% with no extra item. The Stapler won 48% and the Coffee Mug 63%, so both prizes are ordinary good items and I left them alone.

Overtime can go further than before. Three of 120 bot runs reached weeks 14 to 26, with a few days thousands of times over the quota. The longest of 80 runs on the live version ended in week 14. All of them still lost in the end, so I left it alone.

The fuzzer, which taps and throws at random, played 24 runs of 80 days on every title and contract and found nothing. After the box, cat, contract and drawer changes it played 60 more with the mail switched on, closing and reopening the app on mail nights. It found nothing there either, and no ??? was ever left behind.

## Speed

Measured in the browser at phone size, against the live version:

| | Live | This branch |
|---|---|---|
| Engine memory | 95.8 MB | 95.8 MB |
| Pictures in memory | 30.4 MB | 31.8 MB |
| Game data to download | 7.06 MB | 7.99 MB |
| First picture | 0.6 s | 0.5 to 0.7 s |
| Longest freeze in 4 minutes | 11 ms | 11 ms |

Still screens draw nothing, as before. The extra data is the drawings for everything new. I also played a run in the live version in the browser and opened the same save in this one. The save and the half-finished run were both there.

## Taking only parts

I tried each revert, but didn't run the tests on what was left, so run `tests/run_all.sh` after.

| Leave out | Commits to revert, in this order |
|---|---|
| Event choices | `bcab2b9` |
| Buzz and silent mode line | `30b4291` |
| CEO ending | `6955b4c` |
| The ??? in the drawer | `b838bc3` |
| The slower mail | `b838bc3`, `46696a6` |
| Mail waiting for the party | `b838bc3`, `46696a6`, `40212d9` |
| Keepsakes, with the ending | `81d0194`, `b838bc3`, `da6a9ca`, `6955b4c`, `46696a6`, `40212d9`, `db1dae5` |
| Contracts, with all of the above | `81d0194`, `b838bc3`, `4e62405`, `da6a9ca`, `6955b4c`, `46696a6`, `40212d9`, `db1dae5`, `4b63e91`, `4af79f0` |
| The new box | `b2e1f56`, `21b4a3c`, `471c12a`, `0fc4d48` |

For the ending, keepsakes, contracts and box, the only conflict is the shared picture sheet, `game/art/ink.png` and `game/ink_map.gd`. Keep either side, then run `tools/bake_ink.gd -- sheet`. `DESIGN.md` can conflict too, which only affects the text.

The items themselves (`942c6cb`) can't come out alone, because contracts, keepsakes and the ending are built on them.

## Dropped

- Locking some of the old items for new players. Some live saves are nearly empty, so I couldn't always tell an old player from a new one, and a wrong guess would take something away.
- A Night Shift contract name. There's already a perfect pair called that, so it's Double Shift.
- More bosses. The 12 we have already vary the weeks, and the contracts add more than a 13th boss would.

## Not checked

- A real iPhone or any phone. The buzz can only be felt there.
- Whether a person finds the new things as fun as I do. The bot only counts wins.
