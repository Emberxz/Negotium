#!/bin/bash
# Plays many bot runs at skills 0.4, 0.7 and 1.0, a few processes at a time, and prints one summary: win rate per
# skill, where runs end, and which items turn up in winning and losing runs.
# Run: tests/sim_all.sh [runs per skill] [title] [overtime]   (JOBS=4 sets how many processes at once, SEED=1 plays
# the same seeds every time, to compare two versions of the game. UNLOCKED=1 plays with every item unlocked, and then
# CONTRACT="Part Time" on that contract)
cd "$(dirname "$0")/.."
GODOT=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
runs=${1:-40}
title=${2:-0}
overtime=${3:-0}
jobs=${JOBS:-4}
each=$(( (runs + jobs - 1) / jobs ))
logs=$(mktemp -d)
for skill in 0.4 0.7 1.0; do for i in $(seq "$jobs"); do echo "$skill $i"; done; done |
	xargs -P "$jobs" -n 2 sh -c '"$0" --headless --fixed-fps 60 --path . -s tests/sim.gd -- "$1" "$5" "$2" 1.5 1 1 0 - "$3" "$((${SEED:-0} ? ${SEED:-0} + $6 * 1000 : 0))" > "$4/$5-$6" 2>&1' \
		"$GODOT" "$each" "$title" "$overtime" "$logs"
grep -h -E "SCRIPT ERROR|^ERROR: [^0-9]" "$logs"/* | sort | uniq -c | head
grep -h '^RESULT' "$logs"/* | awk -F'|' '
{
	skill = $2; n[skill]++; won[skill] += $3; all++; wins += $3
	if ($3) lasted[skill] += $5; else ends[skill, int($4 / 5) + 1]++
	if ($5 > best[skill]) best[skill] = $5
	m = split($7, t, ","); for (i = 1; i <= m; i++) { if ($3) w[t[i]]++; else l[t[i]]++; item[t[i]] = 1 }
	if ($4 >= 10) { reached++; rwins += $3; m = split($6, t, ","); for (i = 1; i <= m; i++) { early[t[i]]++; earlywon[t[i]] += $3 } }
}
END {
	print "\nskill  runs  won month  runs lost in week 1 2 3 4   Overtime weeks (average of winners, best)"
	for (i = 1; i <= 3; i++) {
		s = (i == 1 ? "0.4" : i == 2 ? "0.7" : "1.0")
		printf "%-6s %4d  %7.0f%%   %14d %3d %3d %3d          %.1f, %d\n", s, n[s], 100 * won[s] / (n[s] ? n[s] : 1),
				ends[s, 1], ends[s, 2], ends[s, 3], ends[s, 4], lasted[s] / (won[s] ? won[s] : 1), best[s]
	}
	printf "\nItems, all skills. in wins / in losses: share of those runs that had it. early: month win rate of runs that had\n"
	printf "it by week 2, against %.0f%% for every run that got that far (%d runs). The bot picks by its own list, so rare\n", 100 * rwins / (reached ? reached : 1), reached
	printf "items are ones it rates low. had: win rate of runs that took it at any time.\n%-24s %8s %9s %7s %6s %8s %6s\n", "item", "in wins", "in losses", "early", "runs", "had: won", "runs"
	for (name in item) printf "%-24s %7.0f%% %8.0f%% %6.0f%% %6d %7.0f%% %6d\n", name, 100 * w[name] / (wins ? wins : 1),
			100 * l[name] / (all - wins ? all - wins : 1), 100 * earlywon[name] / (early[name] ? early[name] : 1), early[name], 100 * w[name] / (w[name] + l[name]), w[name] + l[name] | "sort -b -t\"%\" -k3 -rn"
}' 
rm -r "$logs"
