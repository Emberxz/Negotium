#!/bin/bash
# Builds the web version into build/web, then fixes a memory leak in Godot's web layer.
# Run: tools/build_web.sh
#
# The leak: every shape drawn makes graphics buffers, and Godot's index.js never reuses the slot of a deleted one.
# We redraw everything every frame, so its tables grow by millions of slots until a phone's browser kills the page.
# The fix keeps a list of freed slots and hands those out first. The build stops if a Godot update changes that code.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf build/web
mkdir -p build/web
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "Web" build/web/index.html

python3 - <<'PYTHON'
path = "build/web/index.js"
code = open(path, encoding="utf-8").read()
for old, new in [
	("getNewId:table=>{", "getNewId:table=>{if(table.freed?.length)return table.freed.pop();"),
	("GL.buffers[id]=null;", "GL.buffers[id]=null;(GL.buffers.freed??=[]).push(id);"),
	("GL.vaos[id]=null", "if(GL.vaos[id])(GL.vaos.freed??=[]).push(id);GL.vaos[id]=null"),
]:
	if code.count(old) != 1:
		raise SystemExit(f"Leak fix not applied: expected one '{old}' in {path}, found {code.count(old)}")
	code = code.replace(old, new)
open(path, "w", encoding="utf-8").write(code)
print("Web build ready, leak fix applied")
PYTHON
