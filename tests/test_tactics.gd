extends SceneTree
const C=preload("res://src/combat_math.gd")
const P=preload("res://src/pose.gd")
var fails=0
func _initialize() -> void:call_deferred("run")
func expect(ok: bool,description: String) -> void:
	if not ok:
		fails+=1;push_error("TACTICS TEST: "+description)
func tap(g, index: int, pos: Vector2, pressed: bool) -> void:
	var ev=InputEventScreenTouch.new()
	ev.index=index;ev.position=pos;ev.pressed=pressed
	if pressed:g._unhandled_input(ev)
	else:g._input(ev)
func drag(g,index: int,pos: Vector2) -> void:
	var ev=InputEventScreenDrag.new();ev.index=index;ev.position=pos;g._input(ev)
func clear_foes(g) -> void:
	for e in g.enemies:
		g.clear_warning(e)
		e.node.queue_free()
	g.enemies.clear()
	g.aim_target={}
func run() -> void:
	root.size=Vector2i(540,960)
	var g=load("res://main.tscn").instantiate();root.add_child(g)
	await process_frame
	g.set_process(false)
	g.profile.sound=false
	g.start_stage(0)
	var center:Vector3=g.world.room_position(1)
	g.actor.position=center;g.track_camera(center,1,true)
	var size=root.get_visible_rect().size
	var left=size*Vector2(.20,.47)
	var right=size*Vector2(.85,.47)
	tap(g,0,left,true)
	drag(g,0,left+Vector2(-32,-48))
	var heading=Vector3(-32,0,-48).normalized()
	expect(g.aim.dot(heading)>.9999,"left diagonal controls direction")
	var ammo_before=g.ammo
	tap(g,1,right,true)
	expect(g.ammo==ammo_before-1,"instant shot on right tap")
	expect(g.aim.dot(heading)>.9999,"right location cannot change aim")
	drag(g,1,right+Vector2(0,60))
	expect(g.aim.dot(heading)>.9999,"right drag ignored")
	drag(g,0,left+Vector2(50,0))
	expect(g.aim.dot(Vector3.RIGHT)>.9999,"turn while holding fire")
	tap(g,0,left,false)
	expect(g.aim.dot(Vector3.RIGHT)>.9999 and g.touch.move_vector==Vector2.ZERO,"last direction retained")
	g.fire_cd=0;g._process(.01)
	expect(g.ammo==ammo_before-2 and g.aim.dot(Vector3.RIGHT)>.9999,"held fire continues last heading")
	tap(g,1,Vector2(size.x*.8,size.y*.94),false)
	g.fire_cd=0;g._process(.01)
	expect(g.ammo==ammo_before-2 and g.touch.aim_id<0,"release crossing HUD stops shots")
	# A new tap never changes the saved heading.
	tap(g,2,size*Vector2(.8,.62),true)
	expect(g.ammo==ammo_before-3 and g.aim.dot(Vector3.RIGHT)>.9999,"tap after moving still fires right")
	tap(g,2,right,false)
	clear_foes(g)
	# Real hit on the left while the firing finger is physically on the right.
	g.actor.position=center;g.fire_cd=0;g.recoil=0
	g.spawn_enemy(1,center+Vector3.LEFT*5.0)
	g.spawn_enemy(1,center+Vector3.RIGHT*5.0)
	var aimed=g.enemies[0];var opposite=g.enemies[1]
	var aimed_hp=aimed.hp;var opposite_hp=opposite.hp
	tap(g,0,left,true);drag(g,0,left+Vector2(-54,0))
	tap(g,1,right,true)
	expect(aimed.hp<aimed_hp and opposite.hp==opposite_hp,"shot damages left target, not right tap target")
	tap(g,0,left,false);tap(g,1,right,false)
	clear_foes(g)
	# Obstacles physically share their navigation and line-of-fire bounds.
	for stage in range(3):
		g.start_stage(stage)
		expect(g.world.cover_cells.size()>=20,"cover placed stage "+str(stage))
		var c:Vector2i=g.world.cover_cells.keys()[0]
		var p:Vector3=g.world.cell_world(c)
		var from=p+Vector3.LEFT*2.0
		var to=p+Vector3.RIGHT*2.0
		expect(not g.world.is_open(p,.35),"solid cover")
		expect(g.world.is_open(from,.35) and g.world.is_open(to,.35),"flank points passable")
		expect(g.world.shot_limit(from,Vector3.RIGHT,4.0)<1.1,"cover blocks fire")
		expect(not g.world.line_clear(from,to,.1),"cover blocks attacks and blast")
		var stopped=g.world.move_pos(from,to,.35)
		expect(stopped.x<p.x-1 and g.world.is_open(stopped,.35),"cover stops movement")
		expect(g.world.route(from,to).size()>=3,"pathfind around cover")
		expect(g.world.near_cover(from),"near cover feedback")
	# Grenades stop near walls, damage only within radius and preserve saves.
	g.start_stage(0)
	g.actor.position=g.world.room_position(1)
	center=g.actor.position
	g.resolve_aim(Vector3.FORWARD,8,false)
	g.throw_grenade()
	expect(g.grenade_stock==2 and g.grenades.size()==1 and g.grenade_cd>0,"grenade stock and cooldown")
	g.throw_grenade()
	expect(g.grenade_stock==2 and g.grenades.size()==1,"no grenade spam")
	var target:Vector3=g.grenades[0].target
	g.spawn_enemy(2,target)
	g.spawn_enemy(2,center+Vector3.RIGHT*5.0)
	var near=g.enemies[0];var far=g.enemies[1]
	var hp_before=near.hp;var far_before=far.hp
	for i in range(16):g.update_tactics(.05)
	expect(g.grenades.is_empty() and near.hp<hp_before and far.hp==far_before,"grenade AoE and range")
	var cover:Vector2i=g.world.cover_cells.keys()[0]
	var cover_at:Vector3=g.world.cell_world(cover)
	clear_foes(g)
	g.actor.position=cover_at+Vector3.LEFT*2.0
	g.resolve_aim(Vector3.RIGHT,8,false)
	g.grenade_cd=0
	g.throw_grenade()
	expect(g.grenades[0].target.x<cover_at.x-1.0,"grenade lands before cover")
	g.spawn_enemy(2,cover_at+Vector3.RIGHT*1.7)
	var behind=g.enemies[0]
	hp_before=behind.hp
	g.detonate_grenade(cover_at+Vector3.LEFT*1.45)
	expect(behind.hp==hp_before,"cover blocks explosion damage")
	g.save_checkpoint()
	var stock_saved=g.grenade_stock
	g.start_stage(0,true)
	expect(g.grenade_stock==stock_saved,"grenade stock survives checkpoint")
	# Skills expire, cannot be spammed, protect damage and improve actual movement.
	g.actor.position=g.world.room_position(1)
	g.hp=100;g.shield=0
	g.activate_field();g.hurt(20)
	expect(absf(g.hp-88.0)<.01 and g.field_time>0,"kinetic field reduces 40 percent")
	g.update_tactics(5.0)
	expect(g.field_time==0 and g.field_cd>0 and not g.field_ring.visible,"field expiry")
	g.activate_field();expect(g.field_time==0,"cooldown rejects field reuse")
	g.activate_boost()
	var pos:Vector3=g.actor.position
	g.touch.move_vector=Vector2.RIGHT;g._process(.05)
	expect(g.actor.position.distance_to(pos)>.34,"boost increases real travel")
	g.update_tactics(4.0)
	expect(g.boost_time==0 and g.boost_cd>0,"boost expiry")
	g.update_tactics(40.0)
	expect(g.boost_cd==0 and g.field_cd==0,"cooldowns ready")
	g.save_checkpoint()
	g.show_menu()
	await process_frame
	print("ERYNDOR_TACTICS: "+("PASS" if fails==0 else "FAIL")+" · directional touch, physical cover, grenades, two skills")
	quit(0 if fails==0 else 1)
