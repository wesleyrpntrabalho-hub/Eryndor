extends Control
var world
var visited: Array = []
var surveyed: Array=[]
var player = Vector3.ZERO
var objective = Vector3.ZERO

func configure(map,seen:Array,at:Vector3,target:Vector3,charted:Array=[]) -> void:
	world=map
	visited=seen.duplicate();surveyed=charted.duplicate()
	player=at
	objective=target
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(world):return
	var bounds: Rect2i=world.map_bounds
	var scale_factor=minf((size.x-24)/float(bounds.size.x),(size.y-18)/float(bounds.size.y))
	if scale_factor<=0:return
	var origin=(size-Vector2(bounds.size)*scale_factor)*.5
	var route=world.route(player,objective)
	var explored_cells={}
	for r in world.rooms:
		if int(r.id) in visited:
			explored_cells[int(r.id)]=true
	for cell in world.cells:
		var rid=int(world.cells[cell])
		var c=Color("#20333c") if rid>=0 else Color("#283c44")
		if rid in visited:c=Color("#487c79")
		elif rid in surveyed:c=Color("#38595a")
		elif rid in world.optional_rooms:c=Color("#323e3d")
		if world.cover_cells.has(cell):c=Color("#a7997e") if rid in visited else Color("#514b48")
		var xy=origin+(Vector2(cell-bounds.position))*scale_factor
		draw_rect(Rect2(xy,Vector2.ONE*(scale_factor+.25)),c)
	# Connected sections are visible, but rooms only reveal names after exploration.
	for r in world.rooms:
		var pos=origin+(Vector2(r.cell-bounds.position)+Vector2(.5,.5))*scale_factor
		var marker="%02d"%(int(r.id)+1) if int(r.id) in visited else ("R" if int(r.id) in surveyed else "?")
		var font=ThemeDB.fallback_font
		var fs=12
		draw_circle(pos,8.0,Color("#10252d"))
		draw_string(font,pos-Vector2(font.get_string_size(marker,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x*.5,-4),marker,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("#d4e9e4"))
	for obj in world.story_objects:
		if obj.used or (int(obj.room) not in visited and int(obj.room) not in surveyed):continue
		var pos=origin+(Vector2(world.rooms[obj.room].cell-bounds.position)+Vector2(.5,.5))*scale_factor+Vector2(9,-9)
		draw_colored_polygon(PackedVector2Array([pos+Vector2(0,-4),pos+Vector2(4,0),pos+Vector2(0,4),pos+Vector2(-4,0)]),Color("#e9bd77"))
	for i in range(1,route.size()):
		var a=origin+(Vector2(route[i-1]-bounds.position)+Vector2(.5,.5))*scale_factor
		var b=origin+(Vector2(route[i]-bounds.position)+Vector2(.5,.5))*scale_factor
		draw_line(a,b,Color("#91d1c5"),1.5,true)
	var target_pos=origin+(Vector2(world.world_cell(objective)-bounds.position)+Vector2(.5,.5))*scale_factor
	draw_arc(target_pos,9.0,0,TAU,28,Color("#e9bb65"),2.5,true)
	var player_pos=origin+(Vector2(world.world_cell(player)-bounds.position)+Vector2(.5,.5))*scale_factor
	draw_circle(player_pos,5.5,Color("#ecfff8"))
	draw_arc(player_pos,8.0,0,TAU,24,Color("#69d5bf"),1.8,true)
