extends Control
var move_id = -1
var aim_id = -1
var move_origin = Vector2.ZERO
var aim_origin = Vector2.ZERO
var move_vector = Vector2.ZERO
var aim_vector = Vector2.ZERO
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
	aim_vector = Vector2.ZERO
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
		stick(aim_origin,aim_vector,Color("#e8b273"))
	if reticle_visible:
		for quadrant in 4:
			var begin=float(quadrant)*PI*.5+.28
			draw_arc(reticle,reticle_size,begin,begin+PI*.5-.56,12,Color(reticle_color,.90),1.7,true)
		draw_arc(reticle,reticle_size+3,0,TAU,32,Color(reticle_color,.16),1,true)
		for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			draw_line(reticle+v*(reticle_size+3),reticle+v*(reticle_size+8),reticle_color,1.7,true)
		draw_circle(reticle,2.0,reticle_color)
	if hit_timer>0:
		var col=Color("#ffd175") if hit_kill or hit_critical else Color("#effff3")
		col.a=clampf(hit_timer/.14,0,1)
		for v in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
			draw_line(hit_at+v*5,hit_at+v*13,col,2.4,true)
		if hit_kill:draw_arc(hit_at,14,0,TAU,28,Color(col,.70),1.8,true)

func stick(origin: Vector2, direction: Vector2, color: Color) -> void:
	draw_circle(origin,63,Color(.018,.045,.062,.30))
	draw_arc(origin,63,0,TAU,64,Color(color,.24),1,true)
	for q in 4:
		var angle=float(q)*PI*.5
		draw_arc(origin,63,angle+.10,angle+PI*.5-.10,20,Color(color,.74),2,true)
		var v=Vector2(cos(angle),sin(angle))
		draw_line(origin+v*50,origin+v*58,Color(color,.70),1.2,true)
	draw_arc(origin,44,0,TAU,48,Color(color,.18),1,true)
	draw_circle(origin,3,Color(color,.40))
	var knob=origin+direction*46
	if direction.length()>.13:
		var heading=direction.angle()
		draw_arc(origin,57,heading-.38,heading+.38,16,Color(color,.95),3,true)
		draw_line(origin,knob,Color(color,.38),1.4,true)
	draw_circle(knob,23,Color(.025,.07,.09,.66))
	draw_circle(knob,19,Color(color,.21))
	draw_arc(knob,23,0,TAU,36,Color(color,.95),2,true)
	draw_arc(knob,16,0,TAU,26,Color(color,.30),1,true)
	draw_line(knob+Vector2(-6,0),knob+Vector2(6,0),Color(color,.75),1.7,true)
	draw_line(knob+Vector2(0,-6),knob+Vector2(0,6),Color(color,.75),1.7,true)
