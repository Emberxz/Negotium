#!/bin/bash
# Runs every test file at once and prints only failures, then a line per file. Run: tests/run_all.sh
cd "$(dirname "$0")/.."
GODOT=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
"$GODOT" --headless --path . --import > /dev/null 2>&1  # Learns new class names. Without them a test hangs.
logs=$(mktemp -d)
for file in tests/test_*.gd; do
	name=$(basename "$file" .gd)
	[ "$name" = test_base ] && continue
	# A test that hasn't finished in 60 seconds is stuck, so it's stopped and counts as failed.
	perl -e 'alarm 60; exec @ARGV' "$GODOT" --headless --fixed-fps 60 --path . -s "$file" > "$logs/$name" 2>&1 &
done
wait
failed=0
for log in "$logs"/*; do
	grep -E "^FAIL|ERROR|Parse Error" "$log"
	if tail -5 "$log" | grep -q "ALL PASSED" && ! grep -q "SCRIPT ERROR" "$log"; then
		echo "$(basename "$log"): ALL PASSED ($(grep -c ^PASS "$log") checks)"
	else
		echo "$(basename "$log"): FAILED"; failed=1
	fi
done
rm -r "$logs"
[ $failed = 0 ] && echo "ALL PASSED"
exit $failed
