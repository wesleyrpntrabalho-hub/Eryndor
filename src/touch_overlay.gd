extends Control
var move_id = -1
var aim_id = -1
var move_origin = Vector2.ZERO
var aim_origin = Vector2.ZERO
var move_vector = Vector2.ZERO
var aim_vector = Vector2.ZERO
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func reset() -> void:
	move_id = -1
	aim_id = -1
	move_vector = Vector2.ZERO
	aim_vector = Vector2.ZERO
	queue_redraw()
func _draw() -> void:
	if move_id >= 0:
		stick(move_origin,move_vector,Color("#8ec4c6"))
	if aim_id >= 0:
		stick(aim_origin,aim_vector,Color("#e8b273"))
func stick(origin: Vector2, direction: Vector2, color: Color) -> void:
	draw_circle(origin,63,Color(.02,.07,.09,.45))
	draw_arc(origin,63,0,TAU,64,Color(color,.56),2,true)
	draw_arc(origin,44,0,TAU,48,Color(color,.22),1,true)
	draw_circle(origin + direction*46,23,Color(color,.45))
	draw_arc(origin+direction*46,23,0,TAU,40,Color(color,.95),2,true)
