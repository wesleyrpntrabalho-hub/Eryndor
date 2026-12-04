extends SceneTree
const M=preload("res://src/model.gd")
const P=preload("res://src/pose.gd")
var fails=0
func _initialize() -> void:
	call_deferred("run")
func expect(ok: bool,description: String) -> void:
	if not ok:
		fails+=1;push_error("ANIMATION TEST: "+description)
func finite_pose(node: Node3D) -> bool:
	if not node.transform.is_finite():return false
	for child in node.get_children():
		if child is Node3D and not finite_pose(child):return false
	return true
func run() -> void:
	var cfg={"suit":1,"color":2,"helmet":1,"build":1,"skin":3,"hair":2,"visor":3,"shoulder":2,"pack":2,"attachment":3}
	# Every weapon and body variant retains the same model and functional muzzle.
	for w in range(4):
		cfg.weapon=w;cfg.build=w%3
		var n=M.soldier(cfg)
		root.add_child(n)
		for i in range(40):P.soldier(n,.016,Vector3.ZERO,true)
		var r=P.soldier_rig(n)
		var gun:Node3D=r.gun
		expect(n.get_node_or_null("Body/LegL/Knee/Ankle")!=null and n.get_node_or_null("Body/ArmR/Elbow/Hand")!=null,"joint rig weapon "+str(w))
		expect(n.get_node_or_null("Body/Gun/Muzzle")!=null,"muzzle retained")
		expect(r.arms[1].hand.global_position.distance_to(r.grip_r.global_position)<.09,"right hand grips gun")
		expect(r.arms[0].hand.global_position.distance_to(r.grip_l.global_position)<.16,"left hand supports gun")
		var base=n.transform
		var stride_start=r.legs[0].hip.quaternion
		var ankle_start=r.legs[0].ankle.global_position
		for i in range(13):P.soldier(n,.016,Vector3.FORWARD*5.6,true)
		expect(absf(stride_start.dot(r.legs[0].hip.quaternion))<.999,"hip stride")
		expect(r.legs[0].ankle.global_position.distance_to(ankle_start)>.035,"actual foot stride")
		expect(n.transform.is_equal_approx(base),"locomotion only moves visual pivots")
		for i in range(13):P.soldier(n,.016,Vector3.RIGHT*5.0,true)
		expect(r.dir.x>.5,"independent lateral gait")
		expect(n.transform.is_equal_approx(base),"strafing leaves collision root untouched")
		P.prepare_fire(n)
		var z=gun.position.z
		P.kick(n);P.soldier(n,.016,Vector3.ZERO,true)
		expect(gun.position.z>z+.02,"visual recoil")
		for i in range(30):P.soldier(n,.016,Vector3.ZERO,true)
		expect(absf(gun.position.z-r.gun_base.z)<.01,"recoil settles")
		P.soldier(n,.03,Vector3.ZERO,false,.32)
		if w==1:expect(r.pump!=null and r.mag.visible,"shotgun reload uses shell pose")
		else:
			expect(r.mag.position.y<r.mag_base.y-.10,"magazine extracted")
			P.soldier(n,.03,Vector3.ZERO,false,.47)
			expect(not r.mag.visible,"magazine exchange")
		P.soldier(n,.03,Vector3.ZERO,false,.94)
		expect(r.mag.visible,"magazine inserted")
		P.soldier(n,.03,Vector3.ZERO,true,-1)
		expect(r.mag.position.is_equal_approx(r.mag_base),"magazine seated")
		P.trigger(n,"melee",.52)
		for i in range(8):P.soldier(n,.016)
		expect(r.arms[1].blade.visible,"thermal blade appears during slash")
		for i in range(32):P.soldier(n,.016)
		expect(not r.arms[1].blade.visible,"thermal blade stowed")
		P.hit(n);P.soldier(n,.04)
		expect(r.hit>0,"visible hit reaction")
		for i in range(30):P.soldier(n,.016,Vector3.ZERO,false,-1,true)
		expect(r.body.rotation.z>1.2,"downed collapse")
		expect(n.transform.is_equal_approx(base),"downed still has original collision root")
		for i in range(35):P.soldier(n,.016)
		expect(absf(r.body.rotation.z)<.1,"rescued stands")
		expect(finite_pose(n),"all weapon pose transforms finite")
		n.queue_free()
		await process_frame
	# Civilian arms use relaxed/swinging gait without invisible weapon.
	cfg.helmet=2
	var civ=M.soldier(cfg,true);root.add_child(civ)
	for i in range(20):P.soldier(civ,.016,Vector3.FORWARD*4.5)
	var civ_r=P.soldier_rig(civ)
	expect(civ_r.gun==null and civ_r.arms[0].hand!=null,"civilian arm pose")
	P.trigger(civ,"support",.72)
	for i in range(20):P.soldier(civ,.016)
	expect(civ_r.action=="support" and finite_pose(civ),"support gesture")
	civ.queue_free()
	# Six limbs and paired jaws move with all five creature types.
	for kind in range(5):
		var e=M.alien(kind);root.add_child(e)
		var e_r=P.alien_rig(e)
		expect(e_r.legs.size()==6,"six articulated limbs")
		var rest=e_r.legs[0].hip.rotation
		for i in range(20):P.alien(e,kind,.016,"pursue",4.0,0)
		expect(e_r.legs[0].hip.rotation.distance_to(rest)>.02,"creature steps or tucks legs")
		for i in range(20):P.alien(e,kind,.016,"windup",0,0)
		expect(e_r.jaw_l.rotation.y>.35 and e_r.jaw_r.rotation.y<-.35,"warning opens jaws")
		for i in range(20):P.alien(e,kind,.016,"strike",3.0,0)
		expect(absf(e_r.jaw_l.rotation.y)<.15,"strike closes jaws")
		for i in range(28):P.alien_collapse(e,float(i+1)/28.0)
		expect(e_r.body.rotation.z>.8 and finite_pose(e),"creature collapse")
		e.queue_free()
		await process_frame
	# Integrated reload timing stays identical to the gameplay weapon stats.
	var game=load("res://main.tscn").instantiate();root.add_child(game)
	await process_frame
	game.set_process(false);game.profile.sound=false;game.start_stage(0)
	game.ammo=1
	var initial=game.reserve
	var reload_duration=float(game.weapon.reload)
	game.reload_weapon()
	var frames=ceili(reload_duration/.05)
	for i in range(maxi(1,frames-2)):game._process(.05)
	expect(game.ammo==1 and game.reload_time>0,"no early completion during animation")
	for i in range(4):game._process(.05)
	expect(game.ammo==game.weapon.mag and game.reserve==initial-int(game.weapon.mag)+1,"original reload ammunition accounting")
	# Strike/damage and animation occur together, without new damage or cooldown.
	game.fire_cd=0.0;game.melee_cd=0.0
	game.spawn_enemy(1,game.actor.position+Vector3.FORWARD*1.4)
	var hp_before=game.enemies[0].hp
	game.melee()
	expect(game.enemies[0].hp==hp_before-46 and game.melee_cd==.88,"original melee damage and cooldown")
	expect(P.soldier_rig(game.actor).action=="melee","melee hooked to gameplay")
	game.show_menu()
	await process_frame
	print("ERYNDOR_ANIMATION: "+("PASS" if fails==0 else "FAIL")+" · articulated soldiers, 4 weapons, 5 creatures, original mechanics")
	quit(0 if fails==0 else 1)
