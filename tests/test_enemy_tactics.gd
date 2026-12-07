extends SceneTree
const T=preload("res://src/enemy_tactics.gd")
var fails=0
func _initialize() -> void:call_deferred("run")
func expect(ok: bool,msg: String) -> void:
	if not ok:fails+=1;push_error("ENEMY TACTICS: "+msg)
func safe_heading(g,at:Vector3,dist:float) -> Vector3:
	for i in range(16):
		var dir=Vector3.FORWARD.rotated(Vector3.UP,i*TAU/16)
		if g.world.line_clear(at,at+dir*dist,.75):return dir
	return Vector3.ZERO
func clear_foes(g) -> void:
	for e in g.enemies:
		g.clear_warning(e);e.node.queue_free()
	g.enemies.clear()
func run() -> void:
	root.size=Vector2i(540,960)
	var g=load("res://main.tscn").instantiate();root.add_child(g)
	await process_frame
	g.set_process(false);g.profile.sound=false
	g.start_stage(0)
	var roles={}
	for kind in range(5):
		for i in range(20):roles[T.role_for(kind,i,3,4,i%5==0)]=true
	for role in ["hunter","flanker","guard","spitter","corrosive","queen"]:
		expect(roles.has(role),"role available "+role)
	expect(T.shot_factor("guard",Vector3.FORWARD)==.65 and T.shot_factor("guard",Vector3.BACK)>1.0,"armored front, exposed rear")
	var center:Vector3=g.world.room_position(1)
	g.actor.position=center
	for t in g.team:t.node.position=g.world.start_pos
	# Swarms keep the same number of enemies; active melee slots cap pressure.
	g.spawn_group(center,1,12)
	expect(g.enemies.size()==12,"unchanged group size")
	var e=g.enemies[0];var b=g.enemies[1];var c=g.enemies[2]
	g.start_enemy_attack(e,center);g.start_enemy_attack(b,center)
	expect(not g.attack_slot(c),"two melee attacks per target")
	e.target_id=99
	expect(not g.attack_slot(c),"damage retarget does not change locked attack slot")
	g.enemy_recover(b,.5)
	expect(g.attack_slot(c),"cooldown opens slot for next creature")
	clear_foes(g)
	# Damage modifiers through real shot handling, not just arithmetic.
	g.spawn_enemy(2,center,false,"guard")
	e=g.enemies[0];e.node.rotation.y=0
	var p:Vector3=e.node.position
	var f:Vector3=p+Vector3.FORWARD*.7*e.node.scale.z+Vector3.UP*.8
	var rear:Vector3=p+Vector3.BACK*.7*e.node.scale.z+Vector3.UP*.8
	var before:float=e.hp
	g.apply_shot({"start":f+Vector3.FORWARD*3,"end":f,"enemy":e,"blocked":false},20,false)
	var front_loss:float=before-e.hp;before=e.hp
	g.apply_shot({"start":rear+Vector3.BACK*3,"end":rear,"enemy":e,"blocked":false},20,false)
	expect(is_equal_approx(front_loss,13.0) and is_equal_approx(before-e.hp,24.4),"shot-based armor difference")
	clear_foes(g)
	g.start_stage(1)
	var at:Vector3=g.world.exit_pos
	g.spawn_enemy(3,at)
	e=g.enemies[0];at=e.node.position
	var dir=safe_heading(g,at,5.0)
	expect(dir!=Vector3.ZERO,"queen arena open approach")
	g.actor.position=at+dir*4
	for t in g.team:t.node.position=g.world.start_pos
	var initial_hp:float=g.hp+g.shield
	for attack in ["charge","sweep","stomp"]:
		e.node.position=at
		g.start_enemy_attack(e,at+dir*4)
		expect(e.attack_type==attack and is_instance_valid(e.warning),"distinct warning "+attack)
		expect(is_equal_approx(g.hp+g.shield,initial_hp),"telegraph is harmless "+attack)
		# Test a safe location and then the original attack position.
		g.actor.position=g.world.start_pos
		g.queen_area_attack(e)
		expect(is_equal_approx(g.hp+g.shield,initial_hp),"escape avoids "+attack)
		g.actor.position=at+dir*4
		g.queen_area_attack(e)
		expect(g.hp+g.shield<initial_hp,"marked region takes damage "+attack)
		g.hp=100;g.shield=g.max_shield;initial_hp=g.hp+g.shield
		g.enemy_recover(e,.1)
	expect(g.queen_caption().contains("INTACTA"),"armor phase")
	g.damage_enemy(e,1000)
	expect(g.queen_injured and g.charge_nodes.size()==2 and e.hp>0 and g.queen_caption().contains("0/2"),"canonical injury triggers charge objectives")
	g.damage_enemy(e,100000)
	expect(e.hp>=26 and not e.dead,"queen immune to premature kill")
	g.charges=[0,1];g.blast_timer=2.0
	expect(g.queen_caption().contains("DETONAÇÃO"),"detonation phase")
	g.damage_enemy(e,10000);expect(not e.dead,"detonation protection")
	g.blast_timer=0
	expect(g.queen_caption().contains("VULNERÁVEL"),"exposed phase")
	g.damage_enemy(e,1000);expect(e.dead,"queen can be finished after charges")
	g.start_stage(2)
	center=g.world.room_position(1)
	dir=safe_heading(g,center,6.0)
	expect(dir!=Vector3.ZERO,"ship open projectile corridor")
	g.actor.position=center+dir*4
	for t in g.team:t.node.position=g.world.start_pos
	g.spawn_enemy(4,center,false,"corrosive");e=g.enemies[0]
	g.start_enemy_attack(e,g.actor.position)
	g.launch_projectile(e)
	var old:float=g.hp+g.shield
	g.update_projectiles(.7)
	expect(g.projectiles.is_empty() and g.hp+g.shield<old and g.acid_pools.size()==1,"swept projectile creates acid at impact")
	g.actor.position=g.acid_pools[0].at
	g.spawn_acid(g.actor.position)
	old=g.hp+g.shield
	g.update_acid(.7)
	expect(is_equal_approx(old-g.hp-g.shield,7.0),"overlapping simultaneous pools do not double damage")
	g.actor.position=g.world.start_pos
	old=g.hp+g.shield
	g.update_acid(.7)
	expect(is_equal_approx(g.hp+g.shield,old),"safe outside acid")
	for i in range(12):g.spawn_acid(center)
	expect(g.acid_pools.size()==8,"pool resources bounded")
	g.update_acid(6.0);expect(g.acid_pools.is_empty(),"pool expiration")
	g.spawn_acid(center);g.start_stage(0)
	expect(g.acid_pools.is_empty() and g.projectiles.is_empty(),"transition clears hazards")
	if fails==0:print("ERYNDOR_ENEMY_TACTICS: PASS")
	else:print("ERYNDOR_ENEMY_TACTICS: FAIL ",fails)
	quit(1 if fails else 0)
