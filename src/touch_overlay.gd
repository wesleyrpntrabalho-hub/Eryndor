extends Control
var move_id = -1
var aim_id = -1
var move_origin = Vector2.ZERO
var aim_origin = Vector2.ZERO
var move_vector = Vector2.ZERO
var reticle_visible=false
var reticle=Vector2.ZERO
var reticle_color=Color("#cde3df")
var reticle_size=10.0
var hit_at=Vector2.ZERO
var hit_timer=0.0
var hit_kill=false
var hit_critical=false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func reset() -> void:
	move_id = -1
	aim_id = -1
	move_vector = Vector2.ZERO
	reticle_visible=false
	hit_timer=0
	queue_redraw()
func show_hit(at: Vector2,killed: bool,critical: bool) -> void:
	hit_at=at;hit_timer=.24;hit_kill=killed;hit_critical=critical
	queue_redraw()
func _draw() -> void:
	if move_id >= 0:
		stick(move_origin,move_vector,Color("#8ec4c6"))
	if aim_id >= 0:
		var col=Color("#e8b273")
		draw_circle(aim_origin,39,Color(col,.19))
		draw_arc(aim_origin,39,0,TAU,48,Color(col,.85),2.2,true)
		draw_arc(aim_origin,15,0,TAU,28,col,2,true)
		for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			draw_line(aim_origin+v*19,aim_origin+v*28,col,2,true)
	if reticle_visible:
		draw_arc(reticle,reticle_size,0,TAU,32,Color(reticle_color,.85),1.7,true)
		for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			draw_line(reticle+v*(reticle_size+3),reticle+v*(reticle_size+8),reticle_color,1.7,true)
		draw_circle(reticle,2.0,reticle_color)
	if hit_timer>0:
		var col=Color("#ffd175") if hit_kill or hit_critical else Color("#effff3")
		col.a=clampf(hit_timer/.14,0,1)
		for v in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
			draw_line(hit_at+v*5,hit_at+v*12,col,2.4,true)

func stick(origin: Vector2, direction: Vector2, color: Color) -> void:
	draw_circle(origin,63,Color(.02,.07,.09,.35))
	draw_arc(origin,63,0,TAU,64,Color(color,.56),2,true)
	draw_arc(origin,44,0,TAU,48,Color(color,.22),1,true)
	draw_circle(origin + direction*46,23,Color(color,.40))
	draw_arc(origin+direction*46,23,0,TAU,40,Color(color,.95),2,true)
