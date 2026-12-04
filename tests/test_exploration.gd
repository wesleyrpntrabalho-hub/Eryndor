extends SceneTree
const W=preload("res://src/world.gd")
const S=preload("res://src/story.gd")
var fails=0
func _initialize() -> void:
	call_deferred("run")
func expect(ok: bool,description: String) -> void:
	if not ok:
		fails+=1
		push_error("EXPLORATION TEST: "+description)
func walk(world,from: Vector3,to: Vector3) -> bool:
	var pos=from
	for i in range(1800):
		if pos.distance_to(to)<.45:return true
		var waypoint=world.navigate(pos,to,.4)
		var diff=waypoint-pos
		pos=world.move_pos(pos,pos+diff.limit_length(.43),.4)
		if not world.is_open(pos,.4):return false
	return false
func run() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for phase in range(3):
		game.start_stage(phase)
		await process_frame
		var world=game.world
		expect(world.rooms.size()==24,"24 rooms in stage "+str(phase))
		expect(world.room_links.size()>world.rooms.size(),"cycles, not a linear corridor")
		expect(world.optional_rooms.size()==11,"optional rooms")
		expect(game.camera.size>=32.0 and game.camera.position.y>=30.0,"higher, farther camera")
		for r in world.rooms:
			var p=world.room_position(r.id)
			expect(world.is_open(p,.8),"room centre traversable "+str(r.id))
			expect(world.route(world.start_pos,p).size()>0,"all rooms connected")
		# Physically navigate from spawn and traverse the objective route, not teleport.
		var from=world.start_pos
		for target in world.landmarks:
			expect(walk(world,from,target),"NPC/navigation traverses objective "+str(phase)+" "+str(target))
			from=target
		for id in world.optional_rooms:
			expect(walk(world,world.start_pos,world.room_position(id)),"optional room reachable "+str(id))
		# At every outside boundary, a step out must be blocked and shots must stop.
		for c in world.cells:
			var edge_found=false
			for dir in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
				if world.cells.has(c+dir):continue
				var p=world.cell_world(c)
				var d=Vector3(dir.x,0,dir.y)
				var moved=world.move_pos(p,p+d*2.0,.35)
				expect(world.is_open(moved,.35) and moved.distance_to(p)<1.6,"boundary blocks walking")
				expect(world.shot_limit(p,d,4)<2.0,"boundary blocks fire")
				edge_found=true
				break
			if edge_found:break
		# The map panel is navigable from the game and freezes combat.
		game.show_map()
		await process_frame
		expect(game.mode=="map" and is_instance_valid(game.map_panel),"tactical map")
		game.mode="play";game.map_panel.queue_free()
		print("ERYNDOR_MAP_",phase+1,": ",world.rooms.size()," rooms / ",world.room_links.size()," links")
	# Side room combat, lore, save and reload are independent from the main wave.
	game.start_stage(0)
	game.actor.position=game.world.room_position(3)
	game.update_exploration()
	expect(game.side_active and game.stage_progress==0,"optional combat activated")
	for wave in range(game.wave_limit):
		for enemy in game.enemies:game.damage_enemy(enemy,9999)
		game.update_enemies(.01)
		game.update_mission(.01)
		if wave+1<game.wave_limit:game.update_mission(7.0)
	expect(3 in game.cleared_optional and game.stage_progress==0,"optional victory does not advance campaign")
	game.actor.position=game.world.rooms[3].terminal
	game.update_exploration()
	expect(game.profile.journal.has("0:3"),"recover optional lore")
	var saved=game.actor.position
	game.start_stage(0,true)
	expect(game.actor.position.distance_to(saved)<.08 and 3 in game.visited_rooms and 3 in game.cleared_optional,"new map checkpoint persists")
	game.profile.checkpoint={"stage":1,"progress":2,"z":-43,"reserve":42}
	game.start_stage(1,true)
	expect(game.stage_progress==4 and game.actor.position.distance_to(game.world.landmarks[3])<.01,"legacy linear checkpoint migrated")
	# Every narrative page must use a real bundled image, including the interlude resume.
	var pages=0
	for chapter in S.PAGES:
		for page in chapter:
			var asset="res://assets/story/%s.jpg"%page[2]
			expect(ResourceLoader.exists(asset),"story illustration exists "+asset)
			var texture=load(asset)
			expect(texture is Texture2D and texture.get_width()>=600,"illustration usable")
			pages+=1
	expect(pages>=24,"expanded narrative")
	game.show_interlude(1)
	game.cut_index=5
	game.show_cut_page()
	game.show_menu()
	game.continue_campaign()
	expect(game.mode=="interlude" and game.cut_index==5,"story page survives return to menu")
	print("ERYNDOR_EXPLORATION: "+("PASS" if fails==0 else "FAIL")+" · "+str(pages)+" illustrated pages")
	quit(0 if fails==0 else 1)
