extends SceneTree
const C=preload("res://src/combat_math.gd")
const W=preload("res://src/world.gd")
const M=preload("res://src/model.gd")
var fails=0
func _initialize() -> void:
	call_deferred("run")
func expect(ok: bool,name: String) -> void:
	if not ok:
		fails+=1;push_error("COMBAT TEST: "+name)
func clear_foes(g) -> void:
	for e in g.enemies:
		g.clear_warning(e)
		if is_instance_valid(e.node):e.node.queue_free()
	g.enemies.clear()
	g.aim_target={}
func run() -> void:
	root.size=Vector2i(540,960)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.profile.sound=false
	g.start_stage(0)
	var center: Vector3=g.world.room_position(1)
	g.actor.position=center;g.track_camera(center,1,true)
	await process_frame
	# Exact inverse camera projection, including vertical and horizontal directions.
	for v in [Vector3(2.4,.9,4.9),Vector3(-3.8,.9,-2.2),Vector3(.1,.9,-5.0)]:
		var point=center+v
		var pixel=g.camera.unproject_position(point)
		expect(C.screen_plane(g.camera,pixel,.9).distance_to(point)<.01,"screen/plane projection roundtrip")
	var north=C.screen_direction(g.camera,center+Vector3.UP*.9,Vector2.UP)
	expect(north.dot(Vector3.FORWARD)>.999,"screen up maps to world north")
	# Analytic entry: near-overlap, miss, edge, rotation and first surface.
	expect(absf(C.ellipse_entry(Vector3.ZERO,Vector3.FORWARD,Vector3(0,0,-5),0,Vector2(1,2))-3)<.001,"ellipse entry distance")
	expect(C.ellipse_entry(Vector3.ZERO,Vector3.FORWARD,Vector3.ZERO,0,Vector2(1,1))==0.0,"origin inside target")
	expect(is_inf(C.ellipse_entry(Vector3.ZERO,Vector3.FORWARD,Vector3(3,0,-5),0,Vector2(1,1))),"off-axis misses")
	expect(absf(C.ellipse_entry(Vector3.ZERO,Vector3.FORWARD,Vector3(0,0,-5),PI/2,Vector2(1,2))-4)<.001,"oriented volume")
	var grid=W.new();grid.cells={Vector2i(0,0):0,Vector2i(1,1):0,Vector2i(-1,0):0}
	expect(grid.shot_limit(Vector3.ZERO,Vector3(1,0,1).normalized(),10)<1.42,"corner cannot leak shots")
	expect(absf(grid.shot_limit(Vector3.ZERO,Vector3.LEFT,10)-2.975)<.01,"negative coordinate wall exact")
	grid.free()

	# Every weapon's real muzzle, aimed in all quadrants; closest alien first.
	for w in range(4):
		g.profile.characters[0].weapon=w
		g.start_stage(0)
		g.actor.position=g.world.room_position(1)
		center=g.actor.position
		for dir in [Vector3.FORWARD,Vector3.LEFT,Vector3.RIGHT,Vector3.BACK]:
			clear_foes(g)
			g.spawn_enemy(0,center+dir*5)
			var target=g.enemies[0]
			g.resolve_aim(dir,5,false);g.actor.rotation.y=atan2(-dir.x,-dir.z)
			g.fire_cd=0;g.reload_time=0;g.recoil=0;g.movement_amount=0
			var ray=g.weapon_ray(g.actor,dir,5,float(g.weapon.range))
			expect(ray.enemy==target,"muzzle ray weapon %d direction %s"%[w,dir])
			var old_ammo=g.ammo;var before=target.hp
			g.fire_weapon()
			expect(g.ammo==old_ammo-1 and target.hp<before,"ammo and damage weapon "+str(w))
		clear_foes(g)
		g.spawn_enemy(1,center+Vector3.FORWARD*.45)
		g.resolve_aim(Vector3.FORWARD,.7,false);g.actor.rotation.y=0
		expect(g.weapon_ray(g.actor,g.aim,.7,float(g.weapon.range)).enemy==g.enemies[0],"point blank weapon "+str(w))
		await process_frame
	clear_foes(g)
	g.spawn_enemy(1,center+Vector3.FORWARD*4)
	g.spawn_enemy(2,center+Vector3.FORWARD*7)
	g.resolve_aim(Vector3.FORWARD.rotated(Vector3.UP,.09),5,true)
	expect(g.aim.dot(Vector3.FORWARD)>.999,"narrow touch assistance")
	g.resolve_aim(Vector3.FORWARD.rotated(Vector3.UP,.09),5,false)
	expect(g.aim.dot(Vector3.FORWARD)<.998,"manual aim untouched")
	var ray=g.trace_ray(center+Vector3.UP,Vector3.FORWARD,15)
	expect(ray.enemy==g.enemies[0],"front enemy intercepts behind enemy")
	var saved_cells=g.world.cells
	g.world.cells={Vector2i(0,0):0,Vector2i(0,-2):1}
	g.enemies[0].node.position=Vector3(0,0,-4)
	var wall_ray=g.trace_ray(Vector3.UP,Vector3.FORWARD,20)
	expect(wall_ray.enemy.is_empty() and wall_ray.blocked and wall_ray.distance<1.0,"wall blocks enemy hit")
	g.world.cells=saved_cells
	g.enemies[0].node.position=center+Vector3.FORWARD*4
	var from=center+Vector3.FORWARD*2.9
	var approach=g.actor_move(from,from+Vector3.FORWARD*.5)
	expect(approach.distance_to(from)<.1,"creature body blocks walking through")
	expect(g.actor_move(from,from+Vector3.BACK*.5).distance_to(from)>.4,"retreat always possible")
	g.resolve_aim(Vector3.RIGHT,5,true)
	expect(g.aim.dot(Vector3.RIGHT)>.999,"not automatic targeting outside cone")
	# Both touch fingers can coexist; release is captured even over the HUD.
	clear_foes(g)
	var size=root.get_visible_rect().size
	var press=InputEventScreenTouch.new()
	press.index=0;press.pressed=true;press.position=size*Vector2(.20,.5)
	g._unhandled_input(press)
	press=InputEventScreenTouch.new();press.index=1;press.pressed=true;press.position=size*Vector2(.8,.50)
	g._unhandled_input(press)
	var drag=InputEventScreenDrag.new();drag.index=0;drag.position=g.touch.move_origin+Vector2(50,0)
	g._input(drag)
	drag=InputEventScreenDrag.new();drag.index=1;drag.position=g.touch.aim_origin+Vector2(0,-50)
	g._input(drag)
	expect(g.touch.move_id==0 and g.touch.aim_id==1 and g.touch.move_vector.x>.5 and g.aim.dot(Vector3.FORWARD)>.999,"independent left movement and right stick aim")
	press=InputEventScreenTouch.new();press.index=1;press.position=size*Vector2(.8,.92);press.pressed=false;g._input(press)
	expect(g.touch.aim_id==-1 and g.touch.move_id==0,"fire release over HUD keeps movement")
	press=InputEventScreenTouch.new();press.index=0;press.pressed=false;g._input(press)
	expect(g.touch.move_id==-1,"movement releases")
	# Telegraph before damage; leaving the locked attack area avoids a strike.
	g.actor.position=center
	for t in g.team:t.node.position=center+Vector3(5,0,4)
	g.spawn_enemy(1,center+Vector3.FORWARD*1.25)
	var e=g.enemies[0]
	e.retarget=10.0;e.cd=0.0
	var old_hp=g.hp;var old_shield=g.shield
	g.update_enemies(.01)
	expect(e.state=="windup" and is_instance_valid(e.warning) and g.hp==old_hp and g.shield==old_shield,"attack warning before damage")
	g.actor.position=center+Vector3.RIGHT*4
	g.update_enemies(.5)
	for i in range(20):g.update_enemies(.025)
	expect(g.hp==old_hp and g.shield==old_shield,"dodge avoids locked strike")
	clear_foes(g);g.actor.position=center
	g.spawn_enemy(1,center+Vector3.FORWARD*1.25)
	e=g.enemies[0];e.retarget=10.0;e.cd=0.0
	g.update_enemies(.01);g.update_enemies(.5)
	for i in range(12):g.update_enemies(.025)
	expect(g.shield<old_shield or g.hp<old_hp,"stationary target actually takes hit")
	clear_foes(g)
	# Ranged elite fires travelling projectile instead of an instant hit.
	g.spawn_enemy(4,center+Vector3.FORWARD*5,true)
	e=g.enemies[0];e.retarget=10;e.cd=0
	g.update_enemies(.01)
	expect(e.state=="windup","ranged attack windup")
	g.update_enemies(.85)
	expect(g.projectiles.size()==1,"ranged attack launches projectile")
	for i in range(60):g.update_projectiles(.04)
	expect(g.projectiles.is_empty(),"projectile lifecycle")
	clear_foes(g)
	# Downed ally, nearby rescue, and order changes.
	var ally=g.team[0]
	ally.node.position=g.actor.position+Vector3.RIGHT
	g.hurt_ally(ally,999)
	expect(ally.down and g.squad_hp<100,"individual ally down")
	g.assist_teammate()
	expect(not ally.down and ally.hp==35.0,"nearby ally rescue")
	g.cycle_squad_order()
	expect(g.squad_order==1 and g.hold_position==g.actor.position,"defend anchor")
	g.cycle_squad_order()
	expect(g.squad_order==2,"focus order")
	g.cycle_squad_order()
	expect(g.squad_order==0,"regroup order")
	# Scientist support functions and story-specific wound never auto-revives.
	var medic=g.ally_record(4)
	medic.node.position=g.actor.position+Vector3.LEFT;medic.support_cd=0
	g.hp=50.0
	g.update_team(.01)
	expect(g.hp>50.0 and medic.support_cd>0,"Sorin healing")
	var engineer=g.ally_record(3)
	engineer.node.position=g.actor.position+Vector3.BACK;engineer.support_cd=0
	g.shield=10.0
	g.update_team(.01)
	expect(g.shield>10 and engineer.support_cd>0,"Neris armor repair")
	engineer.injured=true;engineer.down=true
	g.heal_squad(18,true)
	expect(engineer.injured and engineer.down,"story wound preserved")
	# Exercise live updates in each environment (movement, fire, AI and HUD).
	for stage in range(3):
		g.start_stage(stage)
		g.actor.position=g.target_point()
		g.track_camera(g.actor.position,1,true)
		g.spawn_wave()
		g.touch.aim_id=1
		var initial=g.ammo
		for frame in range(160):
			if g.mode!="play" or g.enemies.is_empty():break
			var best: Dictionary={}
			var distance=INF
			for foe in g.enemies:
				if not foe.dead and foe.node.position.distance_to(g.actor.position)<distance:
					distance=foe.node.position.distance_to(g.actor.position);best=foe
			if not best.is_empty():
				var heading=C.flat(best.node.position-g.actor.position).normalized()
				g.touch.move_vector=Vector2(heading.x,heading.z)*.55
				g.touch.aim_vector=Vector2(heading.x,heading.z).normalized()
			g._process(.05)
			if frame%10==0:await process_frame
		expect(g.campaign_kills>0 or g.ammo<initial,"live combat stage "+str(stage))
		print("ERYNDOR_LIVE_COMBAT_",stage+1,": ",g.campaign_kills," kills, ",int(g.hp)," hp")
	g.show_menu()
	await process_frame
	print("ERYNDOR_COMBAT: "+("PASS" if fails==0 else "FAIL")+" · 4 weapons, projection, walls, two fingers, monsters and squad")
	quit(0 if fails==0 else 1)
