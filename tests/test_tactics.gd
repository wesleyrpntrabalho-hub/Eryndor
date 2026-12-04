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
	Input.parse_input_event(ev);Input.flush_buffered_events()
func drag(g,index: int,pos: Vector2) -> void:
	var ev=InputEventScreenDrag.new();ev.index=index;ev.position=pos;Input.parse_input_event(ev);Input.flush_buffered_events()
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
	await process_frame
	var size=root.get_visible_rect().size
	# Real viewport dispatch rather than bypassing GUI input. The old tactical
	# strip at y=.74 and old radio region must both accept thumb touches.
	var left=size*Vector2(.20,.75)
	var right=size*Vector2(.81,.75)
	var ammo_before=g.ammo
	tap(g,0,left,true)
	drag(g,0,left+Vector2(-32,-48))
	var heading=Vector3(-32,0,-48).normalized()
	expect(g.aim.dot(heading)>.9999,"normal movement faces heading before firing")
	tap(g,1,right,true)
	expect(g.ammo==ammo_before-1 and g.touch.aim_id==1,"instant shot on right hold in former skill strip")
	expect(g.aim.dot(heading)>.9999,"right press anchors stick, not world target")
	drag(g,1,right+Vector2(0,55))
	expect(g.aim.dot(Vector3.BACK)>.9999,"right drag turns while held")
	drag(g,0,left+Vector2(64,0))
	expect(g.aim.dot(Vector3.BACK)>.9999 and g.touch.move_vector.x>.9,"left movement cannot override right aim")
	var pos_before:Vector3=g.actor.position
	g.fire_cd=0;g._process(.05)
	expect(g.ammo==ammo_before-2 and g.aim.dot(Vector3.BACK)>.9999 and g.actor.position.x>pos_before.x+.20,"move right while firing back")
	drag(g,1,right+Vector2(-55,0))
	g.fire_cd=0;g._process(.01)
	expect(g.ammo==ammo_before-3 and g.aim.dot(Vector3.LEFT)>.9999,"continuous fire rotates without releasing")
	drag(g,1,right)
	expect(g.aim.dot(Vector3.LEFT)>.9999,"right dead zone preserves last aim")
	tap(g,0,left,false)
	expect(g.touch.move_id==-1 and g.touch.aim_id==1,"left release does not stop firing")
	g.fire_cd=0;g._process(.01)
	expect(g.ammo==ammo_before-4 and g.aim.dot(Vector3.LEFT)>.9999,"stationary held fire continues")
	# A stick may cross the midline, radio and buttons without activating them.
	var stock=g.grenade_stock
	var grenade_pos=g.grenade_button.get_global_rect().get_center()
	drag(g,1,grenade_pos)
	tap(g,1,grenade_pos,false)
	g.fire_cd=0;g._process(.01)
	expect(g.ammo==ammo_before-4 and g.touch.aim_id<0 and g.grenade_stock==stock,"release over action button stops fire without activating it")
	# New gesture in lower radio area: read-only captions never intercept it.
	var radio_left=size*Vector2(.24,.88)
	var radio_right=size*Vector2(.76,.88)
	tap(g,3,radio_left,true);tap(g,4,radio_right,true)
	expect(g.touch.move_id==3 and g.touch.aim_id==4,"both touches start over read-only radio")
	tap(g,3,radio_left,false);tap(g,4,radio_right,false)
	clear_foes(g)
	# Right stick rotates the live gun toward a left target while the left
	# movement stick points right. No damage to the opposite target.
	g.actor.position=center;g.fire_cd=0;g.recoil=0
	g.spawn_enemy(1,center+Vector3.LEFT*5.0)
	g.spawn_enemy(1,center+Vector3.RIGHT*5.0)
	var aimed=g.enemies[0];var opposite=g.enemies[1]
	var aimed_hp=aimed.hp;var opposite_hp=opposite.hp
	g.resolve_aim(Vector3.FORWARD,17,false)
	tap(g,1,right,true);drag(g,1,right+Vector2(-55,0))
	tap(g,0,left,true);drag(g,0,left+Vector2(54,0))
	g.fire_cd=0;g.recoil=0;g.fire_weapon()
	expect(aimed.hp<aimed_hp and opposite.hp==opposite_hp,"right stick aims independently of left stick and touch position")
	tap(g,0,left,false);tap(g,1,right,false)
	clear_foes(g)
	# HUD layout: five actual buttons only at the bottom, ammo read-only above,
	# no button overlaps center/lower movement zones. Check tall phone too.
	for viewport_size in [Vector2i(540,960),Vector2i(540,1200),Vector2i(360,800)]:
		root.size=viewport_size
		await process_frame
		await process_frame
		var screen=root.get_visible_rect().size
		expect(g.action_buttons.size()==5,"five compact action buttons")
		var last_end=0.0
		for button in g.action_buttons:
			var rect=button.get_global_rect()
			expect(rect.position.y>=screen.y*.92 and rect.end.y<=screen.y+.5 and rect.position.x>=last_end-.5 and rect.end.x<=screen.x+.5,"bottom rail fits without overlap "+str(viewport_size)+" "+button.text)
			last_end=rect.end.x
		for btn in g.hud_buttons:
			var button_bounds=btn.get_global_rect()
			expect(button_bounds.position.x>=-.5 and button_bounds.end.x<=screen.x+.5 and button_bounds.position.y>=-.5 and button_bounds.end.y<=screen.y+.5,"all HUD controls fit "+str(viewport_size))
		var ar=g.ammo_label.get_global_rect()
		expect(ar.position.y<screen.y*.18 and ar.end.x<=screen.x and g.ammo_label.mouse_filter==Control.MOUSE_FILTER_IGNORE,"ammo top indicator fits "+str(viewport_size))
		expect(g.hud_button_at(screen*Vector2(.25,.75))==null and g.hud_button_at(screen*Vector2(.75,.75))==null,"old tactical area cleared")
	root.size=Vector2i(540,960)
	await process_frame
	await process_frame
	# A third touch on a real button can trigger a skill without taking either
	# analog stick; only release inside the same button activates it.
	stock=g.grenade_stock
	g.grenade_cd=0;g.reload_time=0;g.field_cd=0;g.update_hud()
	tap(g,0,left,true);tap(g,1,right,true)
	var field_pos=g.field_button.get_global_rect().get_center()
	tap(g,2,field_pos,true);tap(g,2,field_pos,false)
	expect(g.field_time>0 and g.touch.move_id==0 and g.touch.aim_id==1,"third finger activates field without stealing either stick")
	tap(g,0,left,false);tap(g,1,right,false)
	g.update_tactics(40.0)
	# A cancelled event clears its ownership and never activates a button.
	tap(g,2,grenade_pos,true)
	var cancel=InputEventScreenTouch.new();cancel.index=2;cancel.position=grenade_pos;cancel.pressed=false;cancel.canceled=true
	Input.parse_input_event(cancel);Input.flush_buffered_events()
	expect(g.grenade_stock==stock and not g.hud_touches.has(2),"cancelled button touch does not throw")
	# Continuous fire also works with no drag and real cooldown elapsed.
	g.start_stage(0)
	await process_frame
	var start_ammo=g.ammo
	tap(g,5,right,true)
	expect(g.ammo==start_ammo-1,"neutral held stick begins firing")
	for frame in range(4):g._process(.01)
	expect(g.ammo==start_ammo-1,"hold respects weapon cadence")
	for frame in range(20):g._process(.01)
	expect(g.ammo==start_ammo-2,"hold automatically fires again after cadence")
	var cancel_stick=InputEventScreenTouch.new();cancel_stick.index=5;cancel_stick.position=right;cancel_stick.canceled=true
	Input.parse_input_event(cancel_stick);Input.flush_buffered_events()
	var final_ammo=g.ammo
	for frame in range(25):g._process(.01)
	expect(g.touch.aim_id<0 and g.ammo==final_ammo,"cancelled fire finger cannot leave shooting stuck")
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
	print("ERYNDOR_TACTICS: "+("PASS" if fails==0 else "FAIL")+" · independent twin sticks, compact HUD, physical cover, grenades, two skills")
	quit(0 if fails==0 else 1)
