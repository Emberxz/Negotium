# Expansion menu

Everything added on the `claude/game-expansion-bbd511` branch, one entry per idea, so you can take all of it or only the parts you like. Nothing on `main` was changed.

- "Needs" lists the entries a change can't work without. Pick those first. Commits are listed in the order to pick them, and picking a few out of order may still need a small merge by hand in `game/main.gd`.
- After picking, run `tests/run_all.sh`. It imports new files first, then runs every test.
- Ratings are my own opinion of how much each one adds to the game, out of 10.
- Screenshots are in `test_screenshots/showcase/`, named after the entries.

## Balance

The new items make you stronger, so the quotas for weeks 2 to 4 went up: Mondays are now 50, 190, 620 and 1,750, and were 50, 150, 400 and 900. If you take only the looks and sounds, leave this commit out. If you take most of the new items, take it too.
Commit: `0e86f5f`. Needs: new items, supply closet, pairs, events, side projects.

| Bot runs | Before | Now |
|---|---|---|
| Intern, sensible picks, some to perfect aim | 44 of 90 (49%) | 66 of 120 (55%) |
| Intern, random throws and random picks | 4 of 24 (17%) | 0 of 30 |
| Manager | 4 of 10 | 5 of 20 |
| CEO | 1 of 10 | 1 of 10 |

Playing with no thought at all no longer wins. Aim alone makes no clear difference to the bot: it won 58% when it aimed 4 throws in 10 and 52% when it aimed every one. It never sets up chains on purpose, so play it yourself before trusting that. The random, Manager and CEO rows are small samples.

The strongest item is the Houseplant: runs that had it by week 2 won 81% of the time. It was in the game before, and I left it alone. The weakest for the bot are Newton's Cradle (32%) and Metronome (38%), which pay off through chains.

## New things to do in a run

### Paper clips and the supply closet
Meeting a quota pays 3 paper clips, plus up to 3 more for scoring far past it. On Thursday night you spend them in a cupboard of 5 things, sell desk items back, or re-stock the shelves. Adds the Bulk Discount upgrade from the design doc.
Commits: `41acf76`, `44756a2`, `5b0c0fb`. Needs: merge and landing effects (it plugs into the same place in the code). Rating: 9. It gives high scores a purpose and makes Thursday something to look forward to.

### 15 new items
Ten desk items, three special papers and two memos, built around five builds: tiny dots, chains, one big ball, lots of small balls, and saving clips.
Commits: `9d27bac`, `4ff5065`, `6e5f62a`, `b5e9ee0`, `96f8eb5`, `d8e835a`, `5f7fb9e`. Needs: paper clips, for the clip build only. Rating: 9.

### "Goes with" hints
The drawer and the closet say when an offer fits something you already own.
Commit: `1b8f624`. Needs: supply closet, new items. Rating: 7.

### Perfect pairs
11 pairs of desk items switch on a named bonus when both are on your desk, like Break Room for the Coffee Mug and Water Cooler. The Hall of fame gets a Pairs tab that shows half of each one you haven't found. The notepad look took out the half pictures and the hints that named the other half, so players find pairs themselves.
Commits: `9a60e57`, `0da0b24`. Needs: awards, new items, hints, drawer pictures (second commit only). Rating: 9. This is the one closest to the synergies you like.

### Four more bosses
The Audit, Hiring Freeze, Mandatory Meeting and Red Tape, for 12 in all.
Commit: `cf52171`. Needs: nothing. Rating: 8.

### Office events
After Tuesday's drawer a coworker drops by with a problem and two choices, with the numbers on the buttons. 11 events, none twice in a run.
Commits: `0fe04ec`, `5864fbc`, `5b4dcf9`, `4cbe1be`, `49a4a7f`. Needs: margin coworker, supply closet, drawer pictures. Rating: 8.

### Side projects
Each Monday brings one optional goal for the week that pays clips. Failing costs nothing.
Commits: `33de71f`, `c5e28a0`, `1674980`. Needs: supply closet, awards. Rating: 8.

### Daily assignment
A run dealt from today's date, so the bosses and papers are the same for everyone who plays that day. It keeps today's best and a streak. It plays as Intern and never promotes you. Offers only match while both players make the same picks.
Commits: `1931954`, `839e06d`, `cc58126`. Needs: side projects, office events, supply closet. Rating: 7.

### Overtime
After a won month you can keep going. Quotas keep rising, every Friday has two bosses at once, and your best number of weeks is saved. This is the infinite mode from the design doc.
Commits: `38961ae`, `c5a7666`, `8249946`. Needs: the report, all the content above, and carrying on after closing the app. Rating: 9.

### Carrying on after closing the app
The run is saved every morning. The hallway offers to carry on from that morning or start again.
Commit: `838f757`. Needs: office events, side projects, daily assignment, awards and the report. Rating: 9. On a phone, losing a run to a closed browser tab was the worst thing about the game.

## Progress and learning

### End-of-run report
The run ends on a clipboard with a graph of every day against its quota, your best moments and your desk. A win turns it into a promotion certificate with confetti. A loss shows a packed box.
Commits: `7166967`, `bc9fc48`, `1a508fa`. Needs: nothing for the first; margin coworker and office events for the second. Rating: 8.

### Employee awards
20 awards, 4 of them secret, replace the placeholder Secrets tab.
Commits: `b32b40c`, `92d0483` (after perfect pairs). Needs: the report. Rating: 7.

### Bins to unlock
Awards unlock four looks for the bin: wicker, ribbed can, archive box and golden mesh. You pick one at the little bin on the hallway floor. They are only looks.
Commit: `0c4a24c`. Needs: awards, big ball looks. Rating: 8.

### First-time tips
Short tips under the paper in your hand, each shown once, when it matters.
Commit: `e944c77`. Needs: nothing. Rating: 7.

## How it looks and sounds

### Merge and landing effects
Merges squash and scatter scraps, papers land with a puff, the score bumps and QUOTA MET is stamped on the page. The page nudges on big merges. You passed on screen shake and freeze frames before, so the nudge is small and nothing freezes.
Commits: `864554b`, `e93c4f9`, `c21584d`. Needs: nothing. Rating: 8.

### Margin coworker
The stick figure from the design doc. They sip coffee, cheer chains, wince at misses and panic when the bin fills up. The notepad look took them out again, because the user didn't like them.
Commits: `6291cd8`, `de8f12f`. Needs: nothing. Rating: 9.

### Boss portraits
Each boss has their own red pen caricature. Their memo drops in and gets stamped, and comes back torn with a white flag when you beat them.
Commits: `25be71f`, `d9674e0`, `d9ed69b`. Needs: merge effects, four more bosses. Rating: 9.

### Drawer and upgrade pictures
Every offer shows a picture of the thing. Four offers sit two by two so they can be read. Each office upgrade has its own drawing.
Commits: `1f72e9f`, `d1536bf`. Needs: supply closet, new items. Rating: 8.

### Big ball looks
128 and up get foil, ribbons and a crown, and a new best number is shouted.
Commit: `e02ed03`. Needs: merge effects. Rating: 8.

### Chain banner
It grows from an underline at x3 to rays and shaking at x8, and a chain of 5 or more says what it was worth.
Commits: `dc402cf`, `a30c332`, `21f64bd`. Needs: big ball looks. Rating: 8.

### New day page turn
Yesterday tears off the calendar and the old balls drop out of the bin.
Commit: `98efd82`. Needs: merge effects, sound. Rating: 8.

### Sound, music and vibration
Made in code, and the three switches in Settings now work. You passed on sound before, so it is one commit you can leave out. I could not listen to it: I only checked that the files are the right length and loudness and play at the right moments.
Commit: `f7f31d7`. Needs: nothing else. Rating: 6 until someone has heard it.

### Our own font on the web
Phone browsers fell back to a plain font. The web version now has a handwriting font we made. The gold NEGOTIUM title is unchanged.
Commit: `eca4b2b`. Needs: nothing. Rating: 8.

## Fixes and tools

These are safe to take on their own.

| Commit | What it fixes |
|---|---|
| `99b6ba0` | Gear and Wild are never the first paper (from another branch of yours) |
| `b588d9f` | Far less drawing work when nothing moves, which helps phones |
| `a0881fd` | Visiting the hallway after the last throw ended the day |
| `0f56c0b` | A Rush Order paper in the air could be cut off, and lost runs kept scoring |
| `14e1f1e` | Shred on an empty bin left you unable to throw |
| `1b922c6` | Magnet pushed balls around that could never merge |
| `8b2977f` | Copies of blanks, glitter, gears and dots came out as normal paper |
| `37e35b8` | A spinning Gear could overflow the bin and lose the day |
| `8bb9afd` | A swipe or chain stayed on screen after the day ended |
| `03275c5` | The drawer re-roll froze the run once you owned every upgrade |
| `07170a2` | A new run could start with papers saved in the last one |
| `46520c2` | A spilled ball could sit beside the bin all day |
| `06397f8` | The Mandatory Meeting lid was drawn over notes and the boss's card (needs the new bosses) |
| `7a4bf57` | Golden Parachute's text said boss Fridays, but it skips Wednesday bosses too |
| `c19bc13` | The Hall of fame sign touched the door frame |
| `1cf61ab` | One signal that sound, effects and awards listen to. Many entries above need it, so pick it first |
| `0add8e6` | The test runner stops a stuck test |
| `86f88c0` | Random play to find crashes |
| `ae5f78b` | Bot runs in bulk with an item report (needs Overtime) |

## Tried and cut

- Sharper quotas for week 1. They lost runs in the first week at the high job titles and made no difference at Intern.
- Trophy at x2. It beat Coffee Mug at its own job, so it gives x1.75.
- A bet on making a 32. The bot makes one on about 2 days in 100, so Kim bets on a 16.
- The printer event's first joke, which was a line from a well-known film.
- Ideas you had passed on before, like a landing preview and stars, were left out from the start.

## Known issues

- Nobody has heard the sound or played this on a phone. Vibration, loudness and touch feel need a real try.
- The numbers were set with the balancing bot, which aims well but never plans ahead. Quotas may need another pass after you play.
- With 6 desk items the names on the shelf are too small to read on a phone. Tapping an item still shows its card.
- A Paper Airplane says it can't miss, but the lid in a Mandatory Meeting still stops it.
- Balls that go up a step from a Rubber Stamp or Promotion Letter don't count as merges, so they don't set off Trophy or finish a "Make a 16" side project. Kim's bet does count them.
- A second Deadline Extension on the same day is wasted.
- On an Overtime Friday the second boss name can touch the yellow score highlight.
- The daily assignment gives everyone the same papers and bosses, but how balls bounce can still differ from phone to phone.
- If you close the app on the drawer right after taking Overtime, you carry on from Monday of week 5 without that drawer's upgrade.
- If you already earned enough awards before the bins were added, they unlock without a message.
