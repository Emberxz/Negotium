# The notepad look

The `claude/notepad-look` branch draws the whole game in ballpoint, as if someone bored at work had drawn it on their notepad. How it plays hasn't changed. It starts from `e4e4054`, the end of the expansion branch, and isn't merged.

## The test for every mark

Could someone have made this mark with what's on their desk? Pens in blue, black, red and green pass, and so do pencil, highlighter, correction fluid, a ruler, rubber stamps, sticky notes, tape and a coffee ring. Painted walls, sunlight, soft shadows, shiny balls and paper cutouts don't.

## The rules

- Ink: outlines are navy ballpoint, thicker where the pen presses and thin where it lifts. Red pen is for bosses, warnings and points. Pencil is only for faint doodles in the margin and empty slots.
- Shading: hatching, never a gradient. More lines or crossed lines make it darker. A shadow is a patch of slanted lines down and to the right.
- Color: highlighter or a light scribble of colored pen under the ink. Yellow marks the thing you picked or should notice, and green is the main button.
- Balls: each number keeps its highlighter color, with a heavy outline and a clear middle, so the number always sits on something plain. Balls of 128 and up are hatched around the edge.
- Bin: its outline is the heaviest on the page. The mesh is thin and pale, so the balls in front of it stand out.
- Words: handwriting in navy, at least 20 px high. The number that matters most on a screen is the biggest thing on it. The gold NEGOTIUM title is unchanged.
- Paper: the notepad's lines, margin and holes run past the page on every side, so a tall phone shows more paper and no black bars.

## How it's drawn

`tools/draw_*.gd` hold the detailed drawings. `tools/bake_ink.gd` draws each one once, at twice the size, and packs them into `game/art/ink.png`. The bins and the hallway door have their own files. `game/ink.gd` places those pictures and draws the loose marks: lines, boxes, highlighter and words. A ball's hatching turns with the ball because it's one picture.

After changing a drawing, or adding an item, boss or upgrade:

```bash
godot --path . -s tools/bake_ink.gd
```

```bash
godot --headless --path . --import
```

`tests/test_ink.gd` fails if an item, upgrade, boss or bin has no drawing.

## What changed on each screen

| Commit | Screens |
|---|---|
| `8bc9b26` | Tall phones and wide windows show more notepad |
| `5b3f3dd` | The bin, balls, score, shelf, calendar, side project note, tips and all five bins |
| `e167163` | Drawer, supply closet, item cards, all office events, boss memos, job postings |
| `8e87adb` | Hallway, Hall of fame, bins screen, settings |
| `60e0b4d` | Win and loss reports |
| `988ff74` | Spacing fixes in the drawer and the reports, found in a full run |
| `9215e07` | A long chain's points stay below the banners, and big scores stay clear of the boss's name |
| `8f8637c` | "Hall of fame" in fat notebook letters |
| `d507b29` | Item pairs are no longer hinted at, and unfound ones show as "???" |
| `c0739df` | The new chain counter, the "almost full!" warning and the cool S, which now hangs only on the hallway wall. The stick figure is gone from the bin, events and reports |

The Rubber Stamp prints straight onto the ball in deep red ink, with no paper behind it. The x3 is left out of the ink, so the ball's own color shows through and it reads the same on orange, pink and red. The number moves up a little to make room. The paper that carries the stamp wears the same print.

The chain counter is a worn sticker, drawn in `tools/draw_sticker.gd`. It sits in the left margin, off the bin and out of the throw's way. It goes from yellow to orange at x5 and pink at x10, and its time bar turns red near the end.

The score is now the biggest thing on the bin screen, and "papers left" is written out. The door has no label, and a gear on the wall box replaces "settings". Hall of fame tabs with only a few things show them two or three times bigger.

## Speed

Web build in a 393 x 852 window at double resolution on an M3 Pro Mac, before (`cbc06e4`) and after (`94c6285`). CPU is the average per frame. No phone has run this version, so these numbers only compare the two builds.

| | Before | After |
|---|---|---|
| Engine memory after loading | 145.9 MB | 95.8 MB |
| Textures | 57.8 MB | 30.4 MB |
| Data file | 9.44 MB | 7.06 MB |
| First picture on the screen | 1.8 s | 0.6 s |
| Longest freeze in four minutes of play | 2,551 ms | 11 ms |

| Screen | CPU ms before | after | Draws while still, before | after |
|---|---|---|---|---|
| Hallway | 0.28 | 0.00 | 60 a second | none |
| Bin, waiting | 1.01 | 0.20 | 60 a second | none |
| Closet | 1.57 | 0.09 | 60 a second | none |
| Report | 1.78 | 0.04 | 60 a second | none |
| Hall of fame, Items | 23.29 | 2.05 | 60 a second | 60 a second |
| Bin, throwing | 2.22 | 1.72 | | |
| 45 moving balls and a chain | 4.62 | 3.98 | | |

Memory stayed flat over those four minutes in both builds. Three screen buffers make up 15 MB of the textures. They belong to the engine and the browser, and they grow with the screen.

What keeps it fast:

- The game draws only when something moves (`low_processor_mode` in `project.godot`). A wild ball's stripes always turn, so it draws all the time while one is on the screen. A script that waits for `frame_post_draw` hangs unless it turns this off, as `tools/bake_ink.gd` does.
- `Game._place_sides` moves the bin's walls on the physics server every step, even when they stay put. Moving the nodes would draw the screen again, and leaving the walls alone lets balls fall asleep sooner, which changes how runs play out.
- The art is compressed for the graphics chip (Basis Universal), so its sides have to divide by 4. `tools/bake_ink.gd` checks that.
- The handwriting font ships with its letters already built. That adds 0.9 MB to the data file and removes the freezes at the first use of each letter.

Hatching doesn't shimmer: rolling six balls at phone size for 40 frames, no ball's average brightness moved by more than 0.44% between two frames. That was measured before the art was compressed.

## Tried and dropped

- Cut paper, on `claude/look-cut-paper`. It covered every screen, and the user turned it down as "way too much".
- Pale patches behind the balls' numbers. The user could see them, most of all on the 256. Now each ball's drawing keeps its middle clear: 128 and up have pale highlighter in the middle and scribble only round the edge.
- "Hall of fame" and "BINS" as an outlined font with an even shadow. They looked printed next to the door and the frames. Now each letter is built from pen strokes in `tools/draw_hall.gd`, hatched and colored in unevenly, and no two match.
- Two other notepad mockups, felt tip with highlighter and pencil shading. The user picked ballpoint. All three are in `test_screenshots/overhaul/`.
- The stick figure in the margin, which the user didn't like. Three ideas to replace it are in `test_screenshots/overhaul/` as `guy_option_1.png` to `guy_option_3.png`, waiting for a pick.
- A CHAIN banner on the bin's rim. It was thin red writing over the busiest part of the page.
- Drawing the hatching live, line by line. It needed far too many draw calls, so it's baked.
- The "Meeting in progress" words on the bin's lid. The old CHAIN banner covered them, so they hang on a sign under the rim.

## Known issues

- Never tried on a phone, in Safari, or with sound checked by ear.
- An award slip covers the edge of the bin for a moment when it slides in over the drawer.
- With five desk items, long names are squeezed a little narrower to fit.
- Adding art means running the bake step above.
