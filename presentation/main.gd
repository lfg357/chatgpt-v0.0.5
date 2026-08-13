extends Node2D

const P0ScenarioScript = preload("res://tests/p0_scenario.gd")

var sim: Variant
var accumulator := 0.0
var running := true
var font: Font

func _ready() -> void:
	sim = P0ScenarioScript.build()
	font = ThemeDB.fallback_font
	queue_redraw()

func _process(delta: float) -> void:
	if running:
		accumulator += delta
		while accumulator >= 0.1:
			sim.step(); accumulator -= 0.1
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE: running = not running
		elif event.keycode == KEY_N: sim.step()
		elif event.keycode == KEY_ESCAPE: get_tree().quit()

func _draw() -> void:
	var snapshot: Dictionary = sim.state.snapshot()
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color("101522"))
	var organs_by_id := {}
	for organ in snapshot.organs: organs_by_id[int(organ.id)] = organ
	for tube in snapshot.tubes:
		var source: Dictionary = organs_by_id[int(tube.source_id)]; var target: Dictionary = organs_by_id[int(tube.target_id)]
		draw_line(Vector2(source.position[0]+128,source.position[1]+48), Vector2(target.position[0],target.position[1]+48), Color("6b86a5"), 5.0)
	for organ in snapshot.organs:
		var rect := Rect2(organ.position[0],organ.position[1],128,96)
		draw_rect(rect, Color("32445f")); draw_rect(rect, Color("9cc6e8"), false, 2.0)
		draw_circle(Vector2(rect.position.x,rect.get_center().y), 8, Color("ffbd5e")); draw_circle(Vector2(rect.end.x,rect.get_center().y), 8, Color("70e3bf"))
		draw_string(font, rect.position + Vector2(10,25), str(organ.definition_id), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
		for bid in organ.queue:
			draw_circle(rect.get_center() + Vector2(0, 22), 10, Color("e9d76b"))
	var info := "宇宙胃袋 P0  |  tick: %d  |  %s  |  seed: %d\n哈希: %s\nSpace 暂停/继续 · N 单步 · Esc 退出" % [snapshot.tick, "运行中" if running else "暂停", snapshot.seed, snapshot.hash.left(24)]
	draw_string(font, Vector2(48,72), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("dce9f7"))
