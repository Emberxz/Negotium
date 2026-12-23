#!/bin/bash
# Fuzzes many seeds, a few at a time, and prints the ones that failed. Run: tests/fuzz_all.sh [seeds] [days] [first seed]
cd "$(dirname "$0")/.."
GODOT=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
seeds=${1:-40}
days=${2:-60}
first=${3:-1}
logs=$(mktemp -d)
seq "$first" $((first + seeds - 1)) | xargs -P "${JOBS:-4}" -I{} sh -c '"$0" --headless --fixed-fps 60 --path . -s tests/fuzz.gd -- {} "$1" > "$2/{}" 2>&1' "$GODOT" "$days" "$logs"
failed=0
for log in "$logs"/*; do
	if ! grep -q "^OK seed" "$log" || grep -q "SCRIPT ERROR" "$log"; then
		grep -E -A2 "^seed|^FAILED|ERROR" "$log" | head -30
		failed=$((failed + 1))
	fi
done
rm -r "$logs"
echo "$failed of $seeds seeds failed"
[ $failed = 0 ]
