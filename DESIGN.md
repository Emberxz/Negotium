# Negotium design doc

This file lists every decision made for the game so far and the reason for each one. It gets updated each time we make a new choice.

Last updated: December 23, 2026

## The game in one paragraph

Negotium is a 2D roguelike about throwing paper into a trash can. You work at an office called Negotium Inc. You flick numbered paper balls into the bin, and matching numbers merge into bigger ones. Hit the day's quota before the bin overflows, then spend your earnings on desk items that change the rules for the next day.

## How we decide things

Every decision needs three things before it is locked:

1. The real options, side by side.
2. A score for each option on the things that matter for this game.
3. A short reason the winner beats the runner-up.

We also don't copy any existing game's name, art, or levels. Other games can inspire the genre and mechanics, but everything we make is our own.

## Decisions

### 1. Structure

Locked: one core mechanic, made deep by upgrades.

We turned down a mix of several small games. Upgrades are fun when they combine with each other, and they only combine well when they all change the same game. One mechanic also keeps the project small enough to finish.

### 2. Core mechanic

Locked: toss and merge.

- Flick numbered paper balls into a bin that uses real physics.
- Two balls with the same number merge into one with double the value. Numbers go 1, 2, 4, 8, 16, 32, and so on.
- Merges in a row build a multiplier.
- You win the round by reaching the target score. You lose if the bin overflows.
- Between rounds you visit a shop and buy upgrades.

Inspiration: old phone games like paper toss and 2048, plus the upgrade systems in Balatro, Peglin, and Ballionaire.

Why: it beat four other pitches because aim and merging feed each other. Where a ball lands decides what it merges with, and upgrades can change either part.

### 3. 2D or 3D

Locked: 2D.

Why: every game that inspired this one is 2D, 2D physics is easier to predict (which matters when players plan combos), and the art costs much less.

### 4. Art style

Locked: blue ballpoint pen doodles on notebook paper.

| Part | How it looks |
|---|---|
| Paper | White lined paper with a red margin line |
| Blue pen | Everything in play: the bin, the balls, the numbers |
| Yellow highlighter | Combos and multipliers |
| Red pen | Scores, warnings, and bosses |
| Gray pencil | The aiming line (drawn like a geometry sketch, with an angle mark), previews, and anything disabled |
| Desk items | Each one is its own pen-and-pencil drawing of the real object (a mug, a stapler, a houseplant) standing on a shelf, with its name on a small label |
| Memos | Small white memos with a red "MEMO" heading, a paper clip, and a folded corner |
| Sticky notes | The shop is still a stack of them |
| Movement | Lines wobble a little all the time, merges scribble together, and doodles in the margin react to what happens |

Remodel picks (Dec 18, 2026, on the remodel branch): desk items became drawn objects instead of sticky notes, memos became real memos, the bin became a wire mesh office bin with a metal band at the top and bottom, and the day shows on a tear-off desk calendar (the week on a red band, the day under it, red on Fridays). The user liked how the pencil-style objects stay in theme, and said the calendar makes it easier to follow the days and weeks. The mesh bin beat a ribbed metal can and a wicker basket, which are saved for later, maybe as bin upgrades. Plain objects with name labels beat polaroid photos of the same objects (picked Dec 18, 2026). A wooden desk across the bottom of the screen was turned down because it didn't look good. The bottom stays plain notebook paper: the wire in-tray on the left, a pencil circle under the paper in your hand, and the next paper on the right. The user picked the circle over paired IN and NEXT trays, a doodled hand holding the paper, pen clutter on the desk, a yellow legal pad, and a loose paper pile. The items stand on a wooden shelf held to the wall by two curved wooden brackets with screws, with a soft shadow on the page under it. It beat a plank drawn only in pen, a pen-drawn desk top, and the same wooden plank hung by ropes or a picture wire.

Rules for anything added from now on:

- Every new desk item needs its own drawing in `game/desk_doodles.gd`: a small pen-and-pencil doodle of the real object, standing on the shelf, in the same style as the others (blue ink outline, soft fills, a little wobble). Add its title to the list in `desk_item()`. Without one it falls back to a yellow sticky note, which should only ever be temporary.
- Keep each drawing readable at about 60 px wide, since Bigger Desk shrinks the slots. Use the soft fills already there (metal gray, soft red, clay, leaf green, water blue, manila) and the highlighter colors. Save red pen for scores, bosses and stamps.
- The item's name goes on a white label on the shelf's front edge. A desk item that shows a count, like Org Chart, puts it in its label.
- New memos use the memo look automatically: white sheet, red "MEMO" heading, paper clip, folded corner.
- The bin stays a wire mesh office bin. The ribbed metal can and wicker basket from the remodel (commit 47c8ad8) are saved for later, maybe as a bin upgrade or a boss.
- The day and week show on the desk calendar. Anything new about the day goes there or next to the score, not in a new spot.

Why: it scored highest of ten styles. It is made of paper like the game itself, it is cheap to draw, numbers stay easy to read on a phone, and the ink colors double as signals (blue is normal, yellow is good, red is danger). Two ideas came from runner-up styles: sticky notes for items and a pencil line for aiming.

### 5. World

Locked: an office.

| Game part | Office version |
|---|---|
| One run | One month at Negotium Inc. |
| One round | One workday |
| Target score | The daily quota, written in red pen |
| Merge ladder (small to big) | Sticky note, memo, report, binder, archive box |
| The bin | Called "File 13", old office slang for the trash can |
| Money | Paper clips (may change later) |
| Shop | The supply closet |
| Items | Desk things: a fan adds wind, a stapler pins a ball in place, a mug adds to the multiplier |
| Bosses | The audit, the manager's "SEE ME" note, an IT outage, the merger |
| Margin doodle | A stick figure coworker who cheers your combos and panics when the bin gets full |
| Progress | Job titles from Intern to CEO, which work as difficulty levels (see 25) |

Why: an office already has quotas, workdays, and performance reviews, which is exactly the shape a roguelike needs. School came a close second. It fits the notebook look slightly better, but a school notebook doodle game feels too familiar.

### 6. Name

Locked: Negotium.

Negotium is Latin for "business". Romans built the word from "nec otium", which means "not leisure", so to them work was the absence of free time. That is the joke of the game: you work at a company whose name means "no leisure".

Why: the name has a hidden meaning you discover, the same way Balatro (Latin for jester) and Schedule I (a drug classification) do. Our first working title, Paper Trail, was dropped because a well-known 2024 game already uses it.

Name check (December 14, 2026): no video game or App Store app called Negotium turned up. The closest game is "Pax Negotium", a small tabletop RPG zine. Several businesses use the name, though:

- A US trademark application for NEGOTIUM, filed in 2021 for business consulting. Its current status is unclear.
- Negotium Technologies, a Montreal company, reportedly has a registered trademark in the class for electrical and scientific equipment. That class (Class 9) also covers downloadable software, and games fall under it, so this one matters most.

To do: search the US (USPTO) and Canadian (CIPO) trademark databases directly, and ask a trademark lawyer before launch. Using the name for a game may be fine because these businesses work in other fields, but only a lawyer can say for sure.

### 7. Platform

Locked: iPhone first.

Why: we already have a Mac and an iPhone, which is everything needed to build and test an iPhone game. The game was also inspired by old phone games and is played with one thumb, so a phone is its natural home. Other platforms can come later.

Note: testing on our own iPhone is free. Putting the game on the App Store needs a paid Apple Developer account, which costs $99 a year, even for a free game.

### 8. Price

Locked: completely free, with no ads and no in-app purchases.

Why: for now the only goal is to make the game as fun as possible. We can look at ways to earn money later.

### 9. Engine

Locked: Godot 4, written in GDScript.

Why: it scored highest of five engines (Godot, Unity, Defold, SpriteKit, and Phaser). Our art is ink lines that wobble, and Godot draws lines in code better than the others, so most art can be made in code instead of drawn by hand. It is also free forever (MIT license), has a fast editor, has a big community, and can later export to Android and Steam. GDScript is Godot's main language and the most reliable one for iPhone builds.

Installed: Godot 4.8 (December 14, 2026), in the Mac's Applications folder.

Runner-up: Unity. Its physics is stronger out of the box, but its editor is slower and its license has changed suddenly before.

Known risk: Godot's 2D physics can shake when many objects are stacked. The first thing we build is a test with about 40 balls in a bin, run on the iPhone. If the balls shake, we raise the physics update rate. If that fails, we try Rapier, a free physics add-on for Godot. If that also fails, we switch to Unity, which would cost about a day.

What we need installed: Godot 4 and Xcode on the Mac. Xcode is what puts the game on the iPhone. A free Apple ID can run test builds on our own phone, but each build stops working after 7 days.

### 10. Screen shape

Locked: tall (portrait), changed from wide on Dec 15, 2026.

The bin sits straight in front of you, near the middle of the screen, tilted a little so you can see its oval mouth. You throw into it from the bottom. A tall screen gives that throw the most distance and fits one-handed play, the way Pokemon GO is held. The top of the screen shows the day, Output out of the quota, and your upgrades on sticky notes (5 desk items and 2 memos). The bottom shows the paper in your hand, the next paper, and an office inbox tray holding your papers left. Its stack sinks as you throw, and a tag shows the count.

### 11. Controls

Locked: flick to throw. You swipe the ball toward the bin, the way you throw a ball to catch a creature in Pokemon GO. The speed and direction of the swipe decide the throw.

Locked on Dec 15, 2026: bank off the back wall. The paper flies straight into the bin's open mouth, with no rising up and over the rim, and smacks the inside of the back wall. Then it drops onto the pile.

- Direction of the swipe picks where it goes.
- Speed picks how hard it hits. A harder throw hits higher on the back wall and slams down onto the pile faster, which can knock balls into each other and cause merges.
- A swipe that bends curves the paper the same way, like a curveball.
- Throws are forgiving, so getting paper in is consistent. You can't throw too hard: any hard throw still goes in and just hits the back wall harder. A throw aimed a little past the side of the mouth is pulled back inside. Only a really bad throw misses: a very weak one lands on the floor in front of the bin, and one far off to the side goes wide.

We picked this over a spin curve, drawing the path, and office wind. You found the old up-and-over arc didn't feel good. Office wind may come back as the Desk Fan boss.

### 12. Scoring

Locked: two scores. Points come from landing paper and from merging it.

- Landing points (added Dec 15, 2026): every paper that goes in the bin scores its own number right away. A 2 that goes in adds 2. This makes every good throw feel rewarding, not just the ones that cause a merge.
- Merge points: every time two balls merge, the new ball's number is added to the score. Two 4s make an 8, so the score goes up by 8. Two 1s make a 2 and add 2. Bigger merges are worth more, and a chain of merges adds each step. This is exactly how the original 2048 does it (its source code says `score += merged.value`).
- Chains (added Dec 18, 2026): merges that come close together multiply. See section 27.
- Output is landing points plus merge points. Final score is Output times Synergy, the bonuses from your items and upgrades.

### 13. Run length

Locked: about 3 to 4 minutes per boss, and about 15 minutes for a winning run.

| Part of a week | Time |
|---|---|
| Four workdays, about 45 seconds each | 3 minutes |
| Sticky note picks and the Thursday supply closet | Under 1 minute |
| Friday boss day | About 1 minute |
| One week | About 4 to 5 minutes |
| Three weeks, a winning run | About 14 to 15 minutes |

A run that loses at the first boss takes about 4 minutes.

### 14. When content gets made

Locked:

- Items, the shop, bosses, and unlocks get designed after the physics test runs on the iPhone.
- Sound, fonts, and screen layout come after that.
- New bosses and items can arrive later in updates, so the first version doesn't need all of them.

### 15. Winning and infinite mode

Locked:

- A run is one month: four work weeks, with a boss every Friday.
- You win by beating all four bosses in a row. Losing to any boss ends the run.
- After a win you can keep playing in Overtime, an infinite mode. Each week the quotas rise and bosses return in harder combinations. Overtime ends when you lose, and your score is how many weeks you lasted.

### 16. How you get upgrades

Locked: a free pick every workday, plus one shop before each boss.

- After each workday (Monday to Thursday), you pick 1 of 3 sticky notes for free. It takes a few seconds.
- On Thursday night you visit the supply closet once and spend the paper clips you've saved.
- You see Friday's boss on Monday, so you can save and shop with that fight in mind.

Why: a shop after every day would eat over a minute of each week, and free picks alone would leave paper clips with nothing to buy. This mix stays quick and gives the week a goal.

### 17. Types of upgrades

Locked: three types, each changing a different part of the game.

| Type | How long it lasts | What it changes | Slots | Examples |
|---|---|---|---|---|
| Desk items | The whole run | Your score | 5 sticky notes in the margin | Coffee mug: merges of 8 or more score 1.5 times as much. Rubber band: bank shots off a wall score double |
| Memos | Used once, at any time during a day | The bin | 2 | Shred: remove one ball. Reorg: shake the bin. Rush order: 3 extra papers today |
| Special paper | Shuffled into your stack of papers | The throw | No limit | Cardstock: heavy, sinks to the bottom. Wild sticky note: merges with any number |

Why: between them, the three types cover the score, the bin, and the throw, so every part of a day can be upgraded. Using only desk items would leave nothing to do during a day, and building a deck of balls would feel too much like Balatro's card deck.

### 18. Bosses

Locked: eight bosses. Each one is a manager drawn in red pen, like a teacher grading a test, who changes one rule for Friday.

| Boss | Rule | What it tests |
|---|---|---|
| Budget Cuts | You get 4 fewer papers today | Making every throw count |
| Reply All | Every throw also drops a 1 as big as a 16 into the bin | Clearing clutter before the bin fills up |
| Paper Jam | You can't see a ball's number until it lands in the bin | Reading the bin and adapting on the fly |
| The Merger | Halfway through the day, both sides of the bin push in 40 px | Keeping the pile low before it gets squeezed |
| Desk Fan | Wind pushes every throw 90 px to one side, the same way all day | Aiming into the wind |
| IT Outage | No aiming line while you swipe | Throwing by feel |
| Coffee Spill | The bin is sticky, so balls stay where they land | Placing each throw instead of letting balls roll together |
| Paperwork Pileup | The day starts with 3 blank scraps, each as big as an 8, that never merge | Working around junk (Shred can clear one) |

Random bosses (locked Dec 17, 2026): each run picks 4 different bosses at random, one for each Friday, in any order. The user picked fully random over random sorted from easy to hard, so every run plays differently. The top right corner names Friday's boss all week, so you can still plan for it. The user picked the five new bosses from a list of twelve.

Beating a boss gives you a free office upgrade (see section 22) and progress toward a promotion. Bosses get harder through bigger quotas, not extra rules.

How a boss shows up (locked Dec 15, 2026): Friday opens with a red pen memo from the manager, showing their face, their name, and the rule. Tap it away to start. All week, the top right corner names Friday's boss in red, so you can plan for it. Hovering over or holding the name shows the rule. The memo beat a manager peeking in from the edge all day, which covered the bin, and a red-inked page, which gave the boss no face.

Starting numbers, to tune by playing: Budget Cuts takes 4 of your 12 papers. Reply All drops a 1 at a random spot along the mouth with every throw, even a miss. Paper Jam shows a blank ball with a "?" in your hand, in the next slot, and in the air, all the size of a 1, so the size can't give the number away.

Reply All change (locked Dec 17, 2026): its 1s are now as big as a 16. Playtesters found the plain 1s made the day easier, since every throw got a free 1 to merge. A big 1 merges only with your own 1s, not with another big 1, and the result is a normal-sized 2. Until then it takes up the room of a 16 and pushes the pile toward the rim.

Paper Jam has one risk: hidden numbers can feel random instead of fair. To keep it fair, every number shows as soon as its ball lands, so you can always see the whole bin.

Ideas saved for later bosses: The Micromanager (the bin slides back and forth), "SEE ME" (a note blocks part of the bin), Mandatory Meeting (a lid covers the bin now and then), Hot Desking (the bin moves after every throw), The Audit (merges score half), Hiring Freeze (your desk items are off), and Performance Review (Friday's quota is x1.5).

### 19. Adding new items and bosses

Locked: every item and boss is its own small file.

The game announces a fixed set of moments: a ball is thrown, a ball lands, two balls merge, a day starts, a day ends, and the score is counted. Each item or boss is a small Godot file that reacts to one or more of these moments. Bosses use the same moments as items, but their effects work against you.

Why: we plan to add items and bosses in updates. With this setup, adding one means adding a file, without changing the core game code, so it's less likely to break anything.

### 20. The first 10 items

Locked: 10 items. Half change how you play, and half build your score, the same mix that makes Balatro's Jokers fun.

Items that change how you play:

| Item | Type | What it does |
|---|---|---|
| Magnet | Desk item | Balls with the same number pull toward each other |
| Copy Machine | Desk item | Every 4th paper that goes in drops in a copy of itself |
| Org Chart | Desk item | Every 3rd time you make the same number, it jumps a step further (the 3rd 4 becomes an 8) |
| Wild Sticky Note | Special paper | Merges with any number |
| Paper Airplane | Special paper | Flies straight with no curve and can't fall short or go wide |

Items that build your score:

| Item | Type | What it does |
|---|---|---|
| Coffee Mug | Desk item | ×1.5 Synergy |
| Stapler | Desk item | +5 Output on every merge |
| Houseplant | Desk item | ×1.1 Synergy, growing by 0.1 every day it's on your desk |
| Shred | Memo | Tap a ball to remove it |
| Rush Order | Memo | +3 papers today |

The second batch (locked Dec 17, 2026), picked to round out the basics the way Balatro has plain, steady jokers next to the build pieces:

| Item | Type | What it does |
|---|---|---|
| Calculator | Desk item | Merges score x1.5 |
| Newton's Cradle | Desk item | Chains last 5 seconds instead of 3 (changed Dec 18, 2026, see section 27) |
| Hole Punch | Desk item | Making a 16 drops a tiny paper dot |
| Neat Freak | Desk item | x2 Synergy while 5 or fewer balls are in the bin |
| Closing Time | Desk item | The last paper of the day scores x5 |
| Overtime Slip | Desk item | +1 paper every day |
| Water Cooler | Desk item | Every 5th merge of the day gives +1 paper |
| Deadline Extension | Memo | Today's quota is 25% lower |
| Budget Approval | Memo | +1 Synergy today |
| Happy Hour | Memo | Your next 3 papers are 4s |
| Clean Sweep | Memo | Removes every 1 in the bin |
| Confetti | Special paper | Bursts into 4 tiny dots across the bin |
| Glitter Paper | Special paper | When it merges, +0.5 Synergy today |
| Envelope of 1s | Special paper | Spills three 1s across the bin |
| Gear | Special paper | Grabs the balls it lands on and spins them around itself -AW |

Tiny dots were the user's idea for a build route. A dot is less than half the size of a normal ball, merges only with other dots, and scores a tenth of its number, rounded up, at least 1. Hole Punch and Confetti make them. On their own they are clutter, but a dot build can grow them into big numbers that take up almost no room.

Glitter Paper is drawn in gold foil (locked Dec 17, 2026): the whole ball is shiny gold with a highlight streak and a darker gold edge. No number ball is gold, so it reads as special even in a crowded bin. The user picked it over gold flecks, a holographic ball, a star shape, a gold halo, a gold ribbon, and the first version's sparkles around a normal ball.

The Gear came from the user's friend AW, so its description ends in "-AW". When it lands it grabs only the balls touching it and carries them around itself. A merge among them, or one full turn (3 seconds) with no merge, stops it: it lets them go and becomes a plain ball of its number. The user turned down a gear that spins all day, because waiting would let every ball merge eventually. A gear that turns into a plain ball can also start a chain: in testing, a gear 8 swung a 4 into another 4, and the new 8 merged with the gear for a 16.

Every boss has at least two answers. Copy Machine, Rush Order, and Coffee Mug help against Budget Cuts. Magnet, Org Chart, Shred, and Wild Sticky Note help against Reply All. Magnet and Wild Sticky Note help against Paper Jam.

Synergy starts at 1. Training adds to it, and Coffee Mug and Houseplant multiply it, so they stack: both together make ×1.65 on the first day. These are starting guesses, to be tuned by playing.

Score pop-ups count up (locked Dec 17, 2026). Points scored at the same moment, like a merge plus its Stapler and Training bonuses, used to pop up on top of each other. Now they pop one after another into three spots stacked above the ball, a quarter second apart, with a 4th reusing the 1st spot, then the total shows. The user picked this over a stack with the total underneath, a single total, bonuses popping on their own sticky notes, and a tally by the score.

The day waits for the bin to settle (locked Dec 17, 2026). It used to end exactly 3 seconds after the last throw, and merges stopped right then, so a chain still rolling never finished. Now it waits at least 3 seconds and then until nothing is moving, no gear is spinning, and nothing has merged for a second, up to 15 seconds. Late merges count, which matters when you've already met the quota and are chasing a high score.

Ball numbers shrink to fit inside the ball, so 3- and 4-digit numbers like 256 and 1024 stay readable.

Copy Machine's copy now lands across the bin (locked Dec 17, 2026). It used to drop right on top of the paper it copied, so the two always merged at once.

Counts start over every day (locked Dec 17, 2026). Copy Machine's every 4th paper and Org Chart's every 3rd merge count from zero each morning, so a day can't start halfway to a bonus. This holds for every "every Nth" item from now on: the game clears these counts at the start of each day. Houseplant is the exception on purpose, because growing day after day is its whole effect.

Org Chart's first rule (three matching balls touching) almost never fired, because two matching balls merge the instant they touch. In a test, a 2 dropped between two 2s merged with one of them every time. The every-3rd-merge rule always works, and its sticky note shows the count, like "8s 1/3".

Each special paper you own swaps one plain paper in every day's stack, so it shows up once a day. The wild one is striped in every highlighter color and slowly turns, so it never looks like a plain number. That beat a square sticky note shape, a gold glow, and a red pen star. Gear and Wild Sticky Note are never the first paper in hand, because they only do something next to other balls: one that would come first trades places with the nearest plain paper in the stack.

Working names for the score: Output is the base score from merges, Synergy is the multiplier, and Output times Synergy is your score. Synergy is the corporate word for two things being worth more together, which is what merging does.

Ideas saved for updates: Swivel Chair (move your throwing spot), Corkboard Walls (bouncy walls), Recycling Bin (a second bin), Pencil Sharpener, Name Plate, Desk Lamp, Piggy Bank, Reorg, Approved, Peek, Bonus Check, and Cardstock.

### 21. Training

Locked: three Training courses that level up merges of a certain size, like Planet cards in Balatro.

| Course | Affects merges that make | Each level gives |
|---|---|---|
| Filing 101 | 2s and 4s | +2 Output per merge |
| Spreadsheet Training | 8s and 16s | +5 Output per merge |
| Leadership Seminar | 32s and up | +10 Output and +0.5 Synergy (for that day) per merge |

Training shows up in the free picks and in the supply closet. Each pick raises that course by one level, and every level doubles its bonus: Filing 101 gives +2, then +4, +8, +16. The numbers are starting guesses.

Why: there are only 6 desk items, so they would run out of the free picks by about week 2. Training never runs out, and it makes the core mechanic, merging, stronger.

Offers never show a desk item you already own. Training fills those spots instead.

### 22. Office upgrades

Locked: permanent upgrades, like Vouchers in Balatro. They last for the rest of the run.

| Upgrade | Effect |
|---|---|
| Bigger Desk | One more desk item slot |
| Second Inbox | One more memo slot |
| Paper Supply Contract | Two more papers every day |
| Bulk Discount | Supply closet items cost 25% less |
| Window Office | See the numbers of your next 2 papers, even during Paper Jam |
| Expense Account | The drawer offers 4 things, not 3. The sticky notes shrink to fit |
| Golden Parachute | Once a run, missing a quota doesn't end it. Not on boss Fridays, and its description says so |
| Personal Assistant | A free random memo every Monday, if you have room |
| Bigger Bin | The bin is 15% wider. The Merger still pushes 40 px in from there |
| Supply Closet | Re-roll the drawer once a day |

The last five were added Dec 17, 2026. Mail Room and Labor Union were turned down, along with Corner Office, Ergonomic Chair, Seniority, and Standing Desk.

You can buy one per visit to the supply closet. Beating a boss also gives you one for free: the drawer offers 2 you don't own yet, and you pick 1 (locked Dec 15, 2026). Two beat three because with only 5 upgrades at the time, three would show most of them every time.

Bigger Desk and Second Inbox add a slot, and the sticky notes shrink a little so the row still fits. Bulk Discount waits until the supply closet is built, because until then it would do nothing.

Why: they give the supply closet something big to save paper clips for, and a free one after each boss makes reaching the next week feel like a step up.

Left out of the base game: making a desk item stronger by picking it twice, unlocks between runs, and special versions of items. These can come in updates.

### 23. The desk drawer

Locked: after you meet a day's quota, a desk drawer slides up from the bottom with three offers on sticky notes. Tap one to take it, or tap skip. The bin stays visible above the drawer, so you can plan around your pile while you choose.

The three offers are mixed at random, but never all the same kind. Desk items come up most often, then Training and memos, then special paper. The drawer leaves out desk items you already own, and leaves out desk items or memos when those slots are full. A course you already have is offered again at its next level.

The score at the top reads "Score 28 / 45", with "Output x Synergy" in pencil underneath. A pencil underline shows progress, and the yellow highlighter only goes on once the quota is met.

Hovering over any desk item, memo, or name on the Training line shows an index card with what it does. A tap keeps the card open until you tap the item (or the card) again (locked Dec 18, 2026). This replaced press and hold, which was hard on a phone: you had to keep holding while reading. A tapped memo shows a Use button on its card, so memos are never used by accident.

Why: the drawer won a tie with sticky notes on the page because you can see your bin while choosing. The mix was picked over fixed slots (always one of each kind) because a fixed pattern gets predictable, and over fully random because that could offer three Training courses at once.

### 24. How the numbers grow

Locked: the game starts small and grows to big numbers, like Balatro.

The quota jumps at the start of each week and climbs a little each day within a week. Friday's quota is twice Monday's.

| Week | Monday | Friday |
|---|---|---|
| 1 | 50 | 100 |
| 2 | 150 | 300 |
| 3 | 400 | 800 |
| 4 | 900 | 1,800 |

Re-tuned Dec 18, 2026, after chains went in. The old quotas jumped 5 times a week (20, 100, 500, 2,500). The balancing bot's scores grow only about 2.2 times a week, so it never won a run: 0 of 90 runs at Intern, nearly all lost in weeks 3 and 4. Each option below got 30 bot runs at three skill levels, with chains on and the bot picking good drawer items.

| Option | Mondays | Bot wins | Where runs end |
|---|---|---|---|
| Old | 20, 100, 500, 2,500 | 0% | Weeks 3 and 4 |
| Gentle | 30, 75, 190, 470 | 63 to 73% | Weeks 3 and 4 |
| Middle | 30, 90, 250, 650 | 33 to 47% | Mostly weeks 3 and 4, never week 1 |
| Tight | 40, 110, 280, 700 | 27 to 37% | Every week, even week 1 |

Why the middle: week 1 is safe for learning, and runs are mostly decided in weeks 3 and 4, where the bosses are. A person plans merges better than the bot, so real players should win more often than it does. Temp and VP raise quotas by a quarter and a half, which takes those titles close to the tight curve, so there's still a climb. Gentle was too easy at Intern, and tight ended runs in week 1. These numbers test the shape of the curve, and playing will fine-tune it.

Adjusted the same day, after fixing the bot's skill setting. A skilled bot used to aim at the highest matching ball, which stacked balls up to the rim, so more skill meant fewer wins. Now it aims at the lowest matching ball, or the lowest spot in the bin. With that fix, weeks 1 to 3 on the middle quotas were too easy: the bot scored about 1.85 times the quota and every run was decided in week 4. Weeks 1 to 3 went up by about a fifth, to Mondays of 35, 110, 300 and 650. Over 20 runs at each skill level, the bot now wins 25% at skill 0.4, 40% at 0.7 and 45% at 1.0, and runs end across weeks 2, 3 and 4.

Raised again the same day, when chains went from 1 second to 3 (section 27). The longer window let the bot chain off its own next throw, and on the 35, 110, 300, 650 quotas it won 70% at skill 0.4, 70% at 0.7 and 85% at 1.0. Mondays went up to 50, 150, 400 and 900, which brought it back to 35%, 35% and 50% over 20 runs each, with runs still ending across weeks 2, 3 and 4.

Week 4 (locked Dec 17, 2026): a run is now a month, so there's a 4th week.

Your score keeps up through the two things Balatro uses: multipliers that stack (Coffee Mug and Houseplant multiply Synergy) and levels that double (Training).

Why: weekly jumps scored 19 out of 20, against 17 for ×10 jumps and 15 for a smooth ×1.35 a day. Jumps feel like Balatro's antes: each week is calm, then the next Monday is a big step. For the player's side, × items plus doubling Training tied with × items alone. It was picked because it matches Balatro's ×Mult Jokers plus Planet levels. "Promotions" (bigger new papers each week) was left out because the big balls would fill the bin.

Week 1 is easy on purpose. Weeks 3 and 4 need a good build and good throws.

### 25. Job titles (difficulty)

Locked Dec 18, 2026: eight job titles, each harder than the last. A run starts on a clipboard of job postings. Surviving the month at a title unlocks the next one ("Promoted to Temp!"), and you can always pick any title you've unlocked, so an easier one is there when you want it. Beaten titles get a red check and locked ones a padlock.

Rules stack: each title adds one and keeps every rule below it, so CEO has them all. The user picked this over quotas only, one rule per title, and stacking with a perk at each title.

| Title | Adds |
|---|---|
| Intern | The normal game |
| Temp | Quotas +25% |
| Associate | A junk scrap (as big as an 8, never merges) falls into the bin every morning |
| Senior Associate | 2 blank 1s a day. They merge with any 1 like a normal 1 but score nothing when they land |
| Manager | A mini-boss every Wednesday: a boss that isn't on a Friday that month. It gives the normal drawer, not an office upgrade |
| Director | The bin is 10% narrower |
| VP | Quotas +50% instead of 25% |
| CEO | 2 scraps and 4 blanks a day |

VP and CEO are harsher versions of the earlier rules, so the climb has eight steps without adding filler rules.

Progress is saved on the device, in the app on iPhone and in the browser on the web, so it lasts through refreshes and updates without any account. It doesn't move between devices, and on the web it's lost if site data is cleared (Safari also clears it after 7 days without a visit). The save has a version number, so an update can fill in anything an older save is missing instead of wiping it. Accounts could come later with the App Store version.

Web builds are made with `tools/build_web.sh`, never with a plain Godot export. Godot's web version never reuses the memory slots of shapes it has deleted, and we redraw everything every frame, so a long game used up memory until the phone's browser reloaded the page and the run was lost. The script fixes that in each build. Found and fixed Dec 21, 2026.

The picker was chosen from four looks: a clipboard, an org chart, elevator buttons, and an ID badge. The clipboard won because all eight titles show at once with room to explain each rule.

### 26. Home screen

Locked Dec 18, 2026: the game opens in a hallway outside your office door, drawn in pen on the notebook paper, with the same wood as the shelf. The user picked this door idea (design B) from the home screen ideas.

- The door has a frosted glass window with "NEGOTIUM" lettered in gold, kept inside the glass, and nothing under it for now. The user cut the "suite 2048" and "toss it · merge it · get promoted" lines. A brass nameplate says "You," with the title you picked last on a line of its own.
- A sign above the door, like an elevator's floor number, shows your best title.
- The handle is a brass lever on a tall back plate, with a keyhole in the plate under it. Nothing on it says to tap: the user found the door clear enough without a label, and had the time card taken off. The user picked the lever over a round knob and a tall pull bar.
- Tap the door, or swipe down on it, to clock in. The door squashes for a moment, then the job title clipboard opens and the run starts.
- The plaques on the left wall are the Hall of fame. The thermostat on the right wall opens the settings. It is a metal dial with a gear in the middle, so it plainly reads as settings. It beat a dial showing 72° and a digital wall box. The doormat, plant and crumpled ball are only decoration.
- The note at the end of a run has a link back to the hallway, under "Tap to pick a title".
- Mid-run, the bottom-left corner of the notebook page is peeled up, with "hallway" written on the desk under it. The user picked this so the game feels like it's all played on a notepad at work. It beat an EXIT door, a "back in 5" door hanger and a lunch clock, and moved from the bottom right to the bottom left. Tapping the corner asks "Head to the hallway?" first, so a stray tap can't pull you out. "go" opens the hallway over the run, which waits paused. Clocking in from the door then carries on with the same run instead of starting a new one. Closing the app goes back to that morning's save. The corner only shows while you're throwing, not on the title clipboard, a boss memo or the end-of-day drawer.

Settings is a "Building maintenance" clipboard with three light switches: Sound, Music and Vibration. A switch flipped up is on. All three work, and they are saved. The user removed a Left-handed switch. An old save that still has it loads fine and just ignores it. A red fire alarm resets the save after an "Are you sure?" note. It forgets everything you've earned or started: titles, finds, awards, your bin, the tips you've seen and any run in progress. It keeps your switches, and today's daily stays used. A sticky note holds the credits, including "Gear idea -AW".

The Hall of fame has tabs for Items, Bosses, Titles and Secrets, with a count like "49 of 57 found". Each thing is a picture frame. A found frame shows its drawing and opens its description when tapped. A title you haven't reached is gray with a padlock, and a secret stays covered with a "?". For now everything in the game counts as found, titles count up to your best, and the 4 secrets are placeholders. Real unlocks are saved as one list, so new unlocks and achievements only need new entries.

Settings and finds live in the same save file as your career, each in its own section.

### 27. Chains

Locked Dec 18, 2026: merges that come quickly one after another build a chain, and the chain multiplies each merge's points.

- The first merge scores x1. A merge within 3 seconds of the last one carries the chain on: the 2nd scores x2, the 3rd x3, and so on.
- After 3 seconds with no merge, the chain is over and the next merge starts again at x1.
- While a chain is going, "CHAIN x3" shows above the bin in red pen, over a yellow highlighter bar that shrinks as the time runs out.
- The chain multiplies the merge's own points. Landing points and flat bonuses like Stapler's +5 are not multiplied. Calculator's half again comes after the chain, so it grows with it.
- Newton's Cradle used to give +10 Output for a quick second merge. Now it makes chains last 5 seconds instead of 3.
- The window was 1 second at first (2 with Newton's Cradle). Raised to 3 (5) on Dec 18, 2026, because a thrown paper takes longer than a second to land, so a chain could only come from merges setting off other merges, never from your next throw. Picked over a streak of throws with no timer, a timer that pauses during throws, and merges that add time, as the smallest change to try first.

Why: Synergy mostly comes from items you own, so it stays the same all day. A chain is a multiplier you earn while you play, and it rewards setting up cascades. It beat a chain that adds Synergy for the day (too slow to feel), a flat bonus that grows each step (it stops mattering once quotas reach the hundreds), and a chain that multiplies the whole score (too swingy, and it drowns out items). The idea came from the ground-up rebuild experiment.

In bot runs, chains about double the score. The bot's middle score in week 1 went from 2.6 times the quota to 5.2 times, and it missed far fewer days in week 2. Quotas are unchanged for now, because the bot picks drawer items at random and doesn't build toward anything.

### 28. Clock Out early

Locked Dec 18, 2026: once you've met the day's quota, a Clock Out time card shows under the right side of the bin. Tap it to end the day right away. Papers you haven't thrown, up to 6, go into tomorrow's stack as plain papers. They only last one day.

Why: it's a choice at the end of every good day. You can bank papers for Friday's boss, or keep throwing for a higher score. It also cuts the wait when you're already well ahead. It beat turning unthrown papers into paper clips (the supply closet isn't built yet), ending the day by itself at the quota (that would undo the rule that late merges count), and a button that saves time but gives nothing.

The cap of 6 keeps it from making Budget Cuts too easy.

### 29. The balancing bot

Locked Dec 18, 2026: `tests/sim.gd` plays whole runs by itself, as fast as the computer can, and prints every day's score against its quota. It aims for twins as often as you tell it to, picks drawer items at random, and clocks out at a score you choose. It can also turn chains off, to compare. Ten runs take about a minute.

Run it with `godot --headless --fixed-fps 60 --path . -s tests/sim.gd -- 10 0.7`. The numbers after `--` are runs, skill (0 to 1), title, the score (as a multiple of the quota) to clock out at, chains (1 on, 0 off), picks (1 takes the best drawer item and uses memos, 0 picks at random), and keep going (1 plays the whole month even after a miss, to see how scores grow).

Why: every number in this doc is marked "to tune by playing", and playing by hand is slow. The bot uses its own save file, so it never touches your real job titles.

## The December 2026 expansion

Locked Dec 23, 2026: the whole expansion went into the game, after the user played it. Where this part disagrees with a decision above, this part is newer. `EXPANSION.md` lists every change with its commit.

### Paper clips and the supply closet

This builds what sections 16 and 22 planned.

- Meeting a quota earns 3 paper clips, plus 1 for each full extra quota you scored, up to 3 more. The count sits by the score.
- After Thursday's drawer the supply closet opens: a wooden cupboard with 2 desk items, a memo or Training course, a special paper, and an office upgrade.
- Desk items cost 6, memos 3, special papers 4, Training 5 and office upgrades 12. You can buy one office upgrade a visit.
- You can sell a desk item back for 3, and re-stock the shelves for 2 (1 more each time in the same visit).
- Bulk Discount takes 25% off.

Why: scoring far past the quota had no reward before. Clips give you a reason to keep throwing, which pulls against clocking out early.

### More items

| Item | Type | What it does |
|---|---|---|
| Magnifying Glass | Desk item | Dot merges score their full number, plus 10 |
| Paper Shredder | Desk item | Making an 8 or more drops 2 tiny dots |
| Metronome | Desk item | Every merge's chain multiplier is 1 higher |
| Stress Ball | Desk item | A chain of 3 gives Synergy for the day |
| Paperweight | Desk item | Synergy for each doubling of your biggest ball |
| Trophy | Desk item | Make a 16 or more and Synergy is x1.75 for the rest of the day |
| Rolodex | Desk item | Synergy for each different number in the bin |
| Abacus | Desk item | Synergy for each 1 and 2 in the bin |
| Piggy Bank | Desk item | Paper clips every day |
| Penny Jar | Desk item | Synergy for each paper clip you've saved, up to 30 |
| Receipt | Special paper | Gives paper clips when it merges |
| Rubber Stamp | Special paper | Stamps the ball it lands on "approved". That ball's next merge scores x3, once |
| Bubble Wrap | Special paper | Pops when it lands and pushes balls away once |
| Reorg | Memo | Shakes up the bin once |
| Promotion Letter | Memo | Doubles a ball of 16 or lower you tap, for no points. A bigger one is refused and you keep the memo |

They fill out five builds: dots, chains, one big ball, lots of small balls, and saving clips. Nothing in the game says which items go together. Players find that out.

Nothing here keeps balls moving. Bubble Wrap and Reorg push once and stop, because waiting should never do the merging for you.

### Perfect pairs

Some desk items form a pair. With both on your desk, a named bonus switches on. It takes no slot, and nothing hints at it: players find pairs by owning both halves, which is announced the first time. There are 11:

| Pair | Needs | Bonus |
|---|---|---|
| Break Room | Coffee Mug, Water Cooler | +2 papers every day |
| Heavy Duty | Magnet, Stapler | +10 Output on every merge |
| Number Crunchers | Calculator, Abacus | Merges score half again |
| Perfect Rhythm | Newton's Cradle, Metronome | Chains last 2 seconds longer |
| Fine Print | Magnifying Glass, Hole Punch | +0.2 Synergy today for every dot merge |
| Savings Plan | Piggy Bank, Penny Jar | The first 16 each day gives 2 clips |
| Zen Garden | Houseplant, Paperweight | x1.25 Synergy |
| Employee of the Month | Trophy, Org Chart | Making a 32 or more gives +1 paper |
| Night Shift | Copy Machine, Overtime Slip | The last 3 papers score x4 when they land |
| People Person | Rolodex, Stress Ball | The first chain of 3 each day gives 2 papers |
| Clean Exit | Neat Freak, Closing Time | Clocking out early gives 2 clips |

To add one, make a file in `game/pairs` and list it in `Catalog.PAIRS`. The Hall of fame has a Pairs tab where a pair you haven't found is just "???".

### Four more bosses

| Boss | Rule |
|---|---|
| The Audit | Merges score half |
| Hiring Freeze | Your newest desk items don't work today |
| Mandatory Meeting | A lid closes the bin now and then, and paper thrown at it is lost |
| Red Tape | Tape blocks half the bin until you make enough merges |

The first three come from the saved list in section 18. Every boss also has their own red pen portrait, and their memo drops in and gets stamped.

### Office events

After Tuesday's drawer a coworker drops by with a problem and two choices, each with its numbers on the button. There are 11, and none repeats in a run. Examples: fix the printer for extra papers and a scrap in the bin, or take tomorrow's overtime for a higher quota and two drawer picks.

Why: the drawer is always a gift. An event is the one moment in the week with a real trade-off.

Both choices do something. In the first version 9 of the 11 second choices only said no, so there was nothing to weigh up. Each now has a small reward or a small gamble, always worth less than the first choice. You can also back Gary in the lottery for one clip, or haggle Kim's bet down to an 8.

### Employee awards and bins

24 awards take over the Secrets tab in the Hall of fame. Four stay hidden until earned, with a hint. They unlock four new looks for the bin: wicker basket, ribbed can, archive box and golden mesh. The bins change nothing about play, so the looks never make the game easier.

The archive box used to be the same round bin in brown. It's now an open moving box with its flaps out, "THIS WAY UP" and a red "FRAGILE" stamp. The user picked it from four drawings. The others were a records box with a taped label, a reused box with crossed out labels and a see-through sketch, and they're deleted.

### Things to unlock

Almost every award brings something. Most bring one of 14 new items, four bring a contract, and five bring something for the hallway. Spotless brings nothing.

- An award puts its prize in the inter-office mail. After the day, an old envelope drops onto the page with everyone's name crossed off but yours. You tap it open, and if the item fits, it's in that same day's drawer.
- An item that will be in the drawer has its place there from the start, as a card that says ???. Opening the envelope fills it in. Before, the item replaced an offer you had already seen, which looked like losing one. Until the envelope is open you can't take anything, skip or re-roll.
- An envelope comes every other night at most, and never on the first night of a run. New players earn awards quickly, and in testing they had an envelope almost every night of week 1. The others wait their turn, and the end of a run always brings one.
- In the Hall of fame a locked item is a grey outline. Tap it to see how to get it and how far along you are. Secret ones only give a hint. The report after a lost run suggests the next one to aim for.
- The daily assignment uses every item for everyone, unlocked or not, so nobody has an edge.

Why only new things are locked: people already play the live game. We could have locked part of the old set for new players and tried to tell the two kinds of save apart, but some saves only hold a setting or a title, and some players have no save yet. A wrong guess would take something away from someone. With only new things locked, nobody can lose anything, and awards earned earlier still bring their prize.

### Contracts

A contract changes how a whole run works. A note beside Clock in opens the list. A new player only has Full Time. The other four show a padlock and how to unlock them, and once earned they name their award. The note used to stay hidden until you had one, so nobody could see the goals. A red check marks the ones you've survived a month on.

Each contract has its own climb from Intern to CEO. Winning a month promotes you on that contract only, and each card shows your title there. Titles earned before contracts existed count as Full Time. The sign over the door shows your best title on any of them. They shared one ladder at first, but then a Full Time CEO could start Part Time as CEO and skip its climb. The user picked separate ladders.

| Contract | What changes | How to get it |
|---|---|---|
| Full Time | The usual job | You have it |
| Part Time | 3 fewer papers a day, x1.75 Synergy | Beat a Friday boss |
| Double Shift | A boss every Wednesday too, every boss gives an upgrade, quotas +10% | Survive the month |
| Freelance | No drawer. The supply closet opens every night, and quotas pay 2 more clips | Fill every slot on your desk |
| Hot Desk | Start with 3 random desk items. Every Monday they turn into others, with 1 more and +0.4 Synergy | Beat a boss with an empty desk |

Why: job titles make the game harder, but every run still played the same way. More titles would only have added more numbers. The daily is always Full Time.

### The hallway fills up

Four awards put something in the hallway: a computer mouse, a paper crane, a paper planet and a team photo of the bosses. They do nothing in a run.

The computer mouse was the user's idea, in place of a real mouse in a hole. It's dragged across the floor with its cord for a tail: a dash, two short stops, and out the other side in under 3 seconds. It crosses once soon after the hallway opens, then every 40 seconds, or when you tap the end of its cord at the edge. It never runs all the time, because the user doesn't like things that keep moving. There was an office cat and a chandelier too, but the user didn't want them.

Surviving a month as CEO now has its own ending, "The company is yours!"

### Christmas

The user asked for Christmas decorations that come down on their own. They're up from December 1 to 25 by the date on the player's phone, and gone from December 26 without an update. They come back the next December.

They're doodles someone at work would add to their notepad. The hallway gets a string of lights, a wreath on the door, a Santa hat on the clock, a present on the floor, and the houseplant done up as a tree with paper clips for ornaments. In a run there are small lights along the shelf, a hat on the calendar and correction fluid snow on the rim of the bin, and three of the margin doodles turn into a candy cane, a tree and a snowflake. A won month drops red and green confetti.

It's only a look. The rules, the odds, the daily and the save are the same, and nothing blinks or falls, because the user doesn't like things that keep moving. The date is checked when a screen opens and each morning of a run, so an app left open past midnight changes all at once.

The code is in `game/season.gd` and the drawings are in `tools/draw_christmas.gd`. They're baked into their own small picture, which is only loaded while the decorations are up. Reverting the one commit takes it all out.

### Look and feel

- The stick figure coworker from section 5 was built, then taken out because the user didn't like it. Red pen around the rim warns when the bin is nearly full.
- Merges squash and throw off scraps, balls land with a puff, and meeting the quota stamps the page.
- Balls of 128 and up get their own foil looks. Plain gold is still only for Glitter Paper.
- The chain counter is an old, scuffed sticker in the left margin with a peeling corner, and a bar for the time left at the bottom of it. It grows and changes color as the chain climbs, and a chain of 5 or more says what it was worth.
- Each new day tears a page off the desk calendar.
- Sound effects, a quiet office tune and phone buzzes, all made in code. The three switches in Settings now work.
- The web version uses our own handwriting font, because most phones' browsers don't have the one we use on Mac and iPhone. The gold title is unchanged.
- The end of a run shows a report with your best day, longest chain, biggest ball and build.
- First-time tips explain throwing, merging, chains and clocking out, one at a time, once each.

### The notepad look

Locked Dec 23, 2026, together with the expansion. The user picked ballpoint hatching from three mockups in December 2026, after turning down a cut paper version as "way too much".

- The game looks like someone bored at work drew it on their notepad. Every mark has to be possible with a pen, a pencil or something else on an office desk.
- Shading is hatching, and color is highlighter or colored pen. There are no painted rooms or shiny balls.
- The bin and the balls have the heaviest outlines, and the mesh behind them is pale, so the numbers read at once.
- Each ball keeps its highlighter color, and the gold title stays as it is.
- The bottom right corner of the page, smaller than the hallway's, says "new run". Pull it up and the page curls after your finger, with the run paused. Let go early and it falls back. Pull it far enough and the page tears off to a clean sheet and a new run with the same job title, which replaces the saved run. It never opens from a throw, or while a note, a memo or the drawer is up.
- Tearing off a daily assignment counts it as played up to yesterday and starts a normal run at your last job title, so it can't be used to deal the same day again.
- The pointed "cool S" from school notebooks is on the hallway wall, under the settings gear.
- Drawings are made in code once and saved as pictures, which made the web version faster. A new item needs a drawing in `tools/` and a run of `tools/bake_ink.gd`.

`VISUALS.md` has the full rules, the speed numbers and the before and after for each screen.

### Side projects

Every Monday a small note by the bin gives you one optional goal for the week, like "Make a 16" or "Clock out early twice". Finishing it pays 4 to 8 paper clips. Failing costs nothing. A finished note stays up for the rest of the day, comes off the page the next morning, and leaves its spot empty until Monday. The harder goals start in week 3, and a goal only turns up if you can do it.

### Daily assignment

A button under Clock in starts a run dealt from today's date. Everyone who plays that day gets the same bosses and papers, and the same offers as long as they make the same picks. It plays as Intern, never promotes you, and keeps today's result and a streak on the device. It needs no account or internet.

You get one try a day, and starting it uses it up. An unfinished one waits in the morning save, and tapping the button again carries on with it. Starting another run over it asks first, and then it counts with the days you'd finished. Once it's over, the button shows your result and says a new one comes tomorrow. One that runs past midnight counts for the day it started, and the new day still has its own try.

### Carrying on after closing the app

The run is saved every morning, and the hallway offers to carry on from that morning or start a new one. The papers dealt are saved too, so closing the app isn't a way to re-shuffle a bad day.

### Quotas

The new items, clips, events and side projects make you stronger, so the later weeks ask for more. Week 1 stays the same.

| Mondays | Bot wins at Intern | Notes |
|---|---|---|
| 50, 150, 400, 900 | 40 of 48 (83%) | The old quotas with the new items |
| 50, 170, 500, 1,250 | 26 of 36 (72%) | |
| 50, 190, 620, 1,750 | 21 of 42 (50%) | Picked |
| 55, 200, 700, 2,100 | 13 of 36 (36%) | |
| 60, 220, 800, 2,700 | 7 of 36 (19%) | |

The bot won 44 of 90 runs (49%) before any of this. Over 120 runs of the finished expansion it won 66 (55%), so Intern is about as hard as it was.

Aiming better doesn't win the bot more runs: it won 58% at skill 0.4 and 52% at 1.0. With random throws and random picks together it won 0 of 30, where the old game let it win 4 of 24. The bot never sets up chains on purpose, so how much a person gains from aiming still needs play testing.

### Overtime

This builds the infinite mode from section 15. The report after a won month has a Work overtime button. The run carries on into week 5 and beyond, quotas keep rising, and every Friday has two bosses at once. It ends when you lose, and your best number of weeks is saved. The promotion counts before Overtime starts, so there is nothing to lose by trying it.

## Still to decide

These are in order. Each step depends on the ones before it.

### Step 1: setup (tasks, not decisions)

Done so far:

- Godot 4.8 is installed.
- The Godot project is set up in this folder, and git ignores Godot's cache folder.
- The physics test (40 balls in a bin, in `stress_test/`) passed on the Mac on December 14, 2026. The pile settled with no shaking at 60 and 120 physics updates per second, even with the "sleep" setting off. Sleep freezes balls that stop moving, so turning it off is the harder test.

Still to do:

1. Install Godot's iPhone export templates (a 1.35 GB download).
2. Run the physics test in the iPhone simulator. Xcode 16.4 can do this now.
3. Update the Mac and Xcode, then run the test on the real iPhone.

### Step 2: the first playable version

5. Bin and ball sizes.
6. Which number you get next (always 1, random small numbers, or shown in advance).
7. How many papers you get each day, and how fast the quota grows from day to day.

We pick a starting answer for each, build a rough version, then change the answers based on how it feels to play.

### Step 3: content (after the iPhone test)

8. Exact numbers for each item (tuned by playing).
9. Prices in the supply closet and how many paper clips you earn each day.
10. Exact numbers for each boss: how many papers Budget Cuts takes away, and how big each week's quota is.
11. Exact numbers for Training and office upgrades (tuned by playing).

### Step 4: look and sound (later)

12. Sound and music style.
13. Handwriting font for numbers and text.
14. Screen layout: where the score, quota, and sticky notes sit.

### Step 5: production

15. Milestones: rough version, one polished level, then the full game.
16. Full trademark check on the name "Negotium" (see the name section).
