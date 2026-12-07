extends SceneTree
const S=preload("res://src/squad_tactics.gd")
var fails=0
func _initialize() -> void:call_deferred("run")
func expect(ok:bool,msg:String) -> void:
	if not ok:fails+=1;push_error("SQUAD TEST: "+msg)
func settle() -> void:
	for i in range(4):await process_frame
func descendants(node:Node,klass:String) -> Array:
	var a=[]
	if node.is_class(klass):a.append(node)
	for child in node.get_children():a.append_array(descendants(child,klass))
	return a
func find_button(node:Node,caption:String) -> Button:
	for b in descendants(node,"Button"):
		if b.text==caption:return b
	return null
func touch(g,index:int,pos:Vector2,pressed:bool) -> void:
	var ev=InputEventScreenTouch.new();ev.index=index;ev.position=pos;ev.pressed=pressed
	Input.parse_input_event(ev);Input.flush_buffered_events()
func run() -> void:
	root.size=Vector2i(540,960)
	var g=load("res://main.tscn").instantiate();root.add_child(g)
	await settle()
	g.set_process(false);g.profile.sound=false;g.start_stage(1)
	var center:Vector3=g.world.room_position(1);g.actor.position=center
	for t in g.team:t.node.position=g.world.nearest_open(center+Vector3.RIGHT*(float(t.id)-2.5),.35)
	await settle()
	# Real gameplay touch: modal must stop both analogues and simulation.
	var old_ammo=g.ammo
	touch(g,0,Vector2(100,700),true)
	var pos:Vector2=g.team_button.get_global_rect().get_center()
	touch(g,1,pos,true);touch(g,1,pos,false)
	await settle()
	expect(g.mode=="command" and is_instance_valid(g.command_panel),"team button opens modal")
	expect(g.touch.move_id==-1 and g.touch.aim_id==-1,"modal releases both sticks")
	var time=g.elapsed;g._process(.05)
	expect(g.elapsed==time and g.ammo==old_ammo,"no simulation or fire while commanding")
	var choices=descendants(g.command_panel,"OptionButton")
	expect(choices.size()==4,"four individual selectors")
	# A real selector signal changes only Brek, and checkpoints retain choice.
	choices[0].item_selected.emit(S.choices(1).find(S.HOLD))
	await settle()
	var brek=g.ally_record(1);var galen=g.ally_record(2);var neris=g.ally_record(3);var sorin=g.ally_record(4)
	expect(brek.order==S.HOLD and galen.order==S.AUTO,"independent order from UI")
	expect(g.profile.checkpoint.crew_orders["1"]==S.HOLD,"order stored in checkpoint")
	expect(not g.set_ally_order(4,S.FOCUS),"unsupported command rejected")
	expect(g.set_ally_order(3,S.SUPPORT),"technician support order")
	g.squad_order=2
	expect(S.effective(brek.order,g.squad_order)==S.HOLD and S.effective(galen.order,g.squad_order)==S.FOCUS,"individual override and global fallback")
	# Test active skill via the actual menu button, execution only on resume.
	var skill=find_button(g.command_panel,"SOLICITAR HABILIDADE")
	expect(skill!=null,"skill button exposed")
	if skill:skill.pressed.emit()
	await settle()
	expect(brek.pending>0 and brek.special_time==0,"skill is queued not active while paused")
	var back=find_button(g.command_panel,"VOLTAR À MISSÃO")
	expect(back!=null,"return control present")
	if back:back.pressed.emit()
	expect(g.mode=="play","return to mission")
	g.update_team(.01)
	expect(brek.special_time>0 and brek.special_cd>30 and brek.skill_ring.visible,"suppression activated on return")
	expect(not g.request_ally_skill(1),"no cooldown exploitation")
	# Suppression increases actual firing cadence and staggers an ordinary foe.
	brek.node.position=center
	for direction in [Vector3.FORWARD,Vector3.BACK,Vector3.LEFT,Vector3.RIGHT]:
		if g.world.line_clear(center,center+direction*4,.55):
			g.spawn_enemy(1,center+direction*4)
			break
	expect(g.enemies.size()==1,"open lane for suppression test")
	if not g.enemies.is_empty():
		var foe=g.enemies[0]
		g.squad_order=0
		g.set_ally_order(1,S.FOCUS);g.aim_target=foe
		expect(g.combat_ally_target(brek,16)==foe,"individual focus prioritizes aimed enemy")
		var before_hp=foe.hp
		brek.cd=0;brek.mag=10;galen.cd=100
		g.update_team(.01)
		expect(brek.mag==9 and foe.hp<before_hp and foe.stagger>=.19,"suppression affects real shot")
		var fast=brek.cd
		brek.special_time=0;brek.cd=0
		g.update_team(.01)
		expect(brek.cd>fast,"suppression increases fire rate")
		g.clear_warning(foe);foe.node.queue_free();g.enemies.clear();g.aim_target={}
		g.set_ally_order(1,S.HOLD)
	# Galen: bounded visible cover with real damage modifier.
	galen.node.position=center;g.actor.position=center+Vector3.RIGHT
	expect(g.request_ally_skill(2),"Galen order accepted")
	g.update_team(.01);expect(galen.special_time>0 and g.covered_by_galen(g.actor.position),"Galen provides nearby cover")
	g.shield=0;g.hp=100;g.hurt(20)
	expect(is_equal_approx(g.hp,84.0),"cover reduces real incoming damage")
	g.actor.position=g.world.start_pos;g.hp=100;g.hurt(20)
	expect(is_equal_approx(g.hp,80.0),"no distant cover")
	g.actor.position=center;galen.special_time=0
	# Engineer repairs, then cooldown blocks repeated requests.
	neris.node.position=center+Vector3.BACK;neris.support_cd=0;g.shield=10
	expect(g.request_ally_skill(3),"engineer request")
	g.update_team(.01)
	expect(is_equal_approx(g.shield,30.0) and neris.support_cd>30,"real armor repair")
	expect(not g.request_ally_skill(3),"repair cooldown")
	# Medic prioritizes nearest downed ally, not the plot injury.
	sorin.node.position=center;sorin.support_cd=0;brek.node.position=center+Vector3.LEFT
	brek.down=true;brek.hp=0
	neris.injured=true;neris.hp=20
	expect(not g.set_ally_order(3,S.FOLLOW) and not g.request_ally_skill(3),"plot injury blocks commands")
	expect(g.request_ally_skill(4),"medical order")
	g.update_team(.01)
	expect(not brek.down and brek.hp==30 and neris.injured and neris.hp==20 and sorin.support_cd>25,"revive only eligible ally")
	# Acid safe-path response: movement goal is a walkable safe point.
	g.actor.position=center;sorin.node.position=center
	g.spawn_acid(center)
	var safe:Vector3=g.evade_hazard(sorin,center)
	expect(safe.distance_to(center)>2.45 and g.world.is_open(safe,.35) and not g.squad_hazard(safe),"acid avoidance selects safe reachable point")
	var old:Vector3=sorin.node.position
	g.update_team(.05)
	expect(sorin.node.position.distance_to(old)>.01 and sorin.node.position.distance_to(old)<.5,"avoidance moves physically")
	expect(g.squad_events.size()<=5 and not g.squad_events.is_empty(),"bounded feedback")
	# Restore through checkpoint, avoid carrying pending and active effects.
	g.save_checkpoint();g.start_stage(1,true)
	expect(g.ally_record(1).order==S.HOLD and g.ally_record(3).order==S.SUPPORT,"checkpoint order restoration")
	expect(g.ally_record(1).special_time==0 and g.ally_record(1).special_cd>0,"cooldown preserved, active effect not duplicated")
	# Old saves remain accepted; all three rosters reflect established story.
	g.profile.checkpoint.erase("crew_orders");g.profile.checkpoint.erase("crew_cooldowns")
	g.start_stage(1,true)
	expect(g.ally_record(1).order==S.AUTO,"legacy checkpoint defaults")
	g.start_stage(0)
	expect(g.ally_record(2).is_empty() and g.team.size()==3,"first chapter does not add Galen")
	for resolution in [Vector2i(540,960),Vector2i(540,1200),Vector2i(360,800),Vector2i(486,864)]:
		root.size=resolution;await settle()
		g.show_team_command();await settle()
		var panel=g.command_panel.get_global_rect()
		var footer=find_button(g.command_panel,"VOLTAR À MISSÃO")
		expect(footer!=null and panel.encloses(footer.get_global_rect()),"return button inside panel "+str(resolution))
		expect(descendants(g.command_panel,"ScrollContainer").size()==1,"scrollable crew cards")
		for label in descendants(g.command_panel,"Label"):
			if label.text=="ORDEM":expect(label.get_line_count()==1 and label.size.x>=50,"order label stays horizontal")
		expect(is_instance_valid(g.command_shade) and g.command_shade.mouse_filter==Control.MOUSE_FILTER_STOP,"modal isolates game HUD touches")
		g.close_team_command()
	if fails==0:print("ERYNDOR_SQUAD_COMMAND: PASS")
	else:print("ERYNDOR_SQUAD_COMMAND: FAIL ",fails)
	quit(1 if fails else 0)
