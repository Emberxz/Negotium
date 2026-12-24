extends SceneTree
## Draws the app icon (a crumpled paper ball on notebook paper) and saves it as icon.png.
## Run (needs a window, not --headless): godot --path . -s tools/make_icon.gd

const SIZE := 1024


func _initialize() -> void:
	OS.low_processor_usage_mode = false  # The game draws only when something moves, and the pictures here wait for the next drawing.
	_run.call_deferred()


func _run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(SIZE, SIZE)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var canvas := Node2D.new()
	canvas.draw.connect(func(): _draw_icon(canvas))
	viewport.add_child(canvas)
	root.add_child(viewport)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://icon.png"))
	quit()


func _draw_icon(canvas: Node2D) -> void:
	canvas.draw_rect(Rect2(0, 0, SIZE, SIZE), Doodle.PAPER)
	for y in range(96, SIZE, 96):
		canvas.draw_line(Vector2(0, y), Vector2(SIZE, y), Doodle.RULED_LINE, 6.0)
	canvas.draw_line(Vector2(150, 0), Vector2(150, SIZE), Doodle.MARGIN_LINE, 8.0)
	Doodle.paper_ball(canvas, Vector2(560, 530), 330, 8, 3, 0.4)
