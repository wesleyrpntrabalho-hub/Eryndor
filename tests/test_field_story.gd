extends SceneTree
const F=preload("res://src/field_story.gd")
var fails=0
func _initialize() -> void:call_deferred("run")
func expect(ok: bool,description: String) -> void:
	if not ok:
		fails+=1;push_error("FIELD STORY TEST: "+description)
func item_of_kind(g,kind:String) -> Dictionary:
	for item in g.world.story_objects:
		if item.kind==kind:return item
	return {}
func item_by_key(g,key:String) -> Dictionary:
	for item in g.world.story_objects:
		if item.key==key:return item
	return {}
func touch_action(g) -> void:
	var pos=g.assist_button.get_global_rect().get_center()
	for pressed in [true,false]:
		var ev=InputEventScreenTouch.new();ev.index=7;ev.position=pos;ev.pressed=pressed
		Input.parse_input_event(ev);Input.flush_buffered_events()
func run() -> void:
	root.size=Vector2i(540,960)
	var g=load("res://main.tscn").instantiate();root.add_child(g)
	await process_frame
	g.set_process(false);g.profile.sound=false
	# Every chapter covers the entire primary route with original conversations.
	for stage in range(3):
		g.start_stage(stage)
		await process_frame
		expect(g.world.story_objects.size()==8,"eight environmental discoveries chapter "+str(stage))
		expect(F.ARRIVAL[stage].size()==13 and F.AFTER[stage].size()==4,"full route conversations")
		for id in g.world.objective_rooms:
			expect(F.ARRIVAL[stage].has(id),"conversation for every objective")
		var seen={}
		for item in g.world.story_objects:
			expect(not seen.has(item.key),"stable unique object key")
			seen[item.key]=true
			expect(g.world.room_at(item.position)==item.room and g.world.is_open(item.position,.35),"discoverable object inside room")
			expect(g.world.route(g.world.start_pos,item.position).size()>0,"object reachable through map")
			expect(item.marker.visible and not item.used and not item.text.is_empty(),"unclaimed evidence marker")
	# Contextual exploration without mandatory progress or premature records.
	g.start_stage(0)
	await process_frame
	expect(g.profile.journal.has("talk:0:arrive:0"),"opening conversation archived")
	expect(not g.queue_arrival(0),"conversation one-shot")
	g.update_story_radio(3.1)
	expect(g.dialogue_line.begins_with("BREK · ") and g.hint.text==g.dialogue_line,"opening speaker displayed")
	var interrupted:String=g.dialogue_line
	g.radio("ALERTA · INVESTIDA",true);g.wave_active=true;g.update_story_radio(.1)
	expect(g.hint.text=="ALERTA · INVESTIDA" and interrupted in g.dialogue_queue,"urgent warning interrupts and requeues dialogue")
	g.update_story_radio(20)
	expect(g.hint.text=="ALERTA · INVESTIDA","dialogue never overrides live combat")
	g.wave_active=false;g.update_story_radio(.1)
	expect(g.dialogue_line==interrupted,"interrupted line resumes when safe")
	g.update_story_radio(7)
	expect(g.dialogue_line.begins_with("DARIAN · "),"second speaker follows first")
	# A quiet break before reinforcements permits conversation after the warning.
	g.wave_active=true;g.reinforcement_delay=6.5
	g.radio("REFORÇOS A CAMINHO",true);g.update_story_radio(3.1)
	expect(not g.dialogue_line.is_empty() and g.hint.text!="REFORÇOS A CAMINHO","dialogue in a safe gap between waves")
	g.wave_active=false;g.reinforcement_delay=-1
	# Nearby companions can have their own optional conversation, once per chapter.
	g.actor.position=g.world.start_pos
	var brek=g.ally_record(1);brek.node.position=g.actor.position+Vector3.RIGHT*.8
	for t in g.team:
		if t.id!=1:t.node.position=g.actor.position+Vector3.BACK*5
	g.update_hud()
	expect(g.assist_button.text=="CONVERSAR","nearby companion dialogue action")
	g.wave_active=true;g.interact_context()
	expect(not ("crew:1" in g.dialogue_seen),"personal conversation not started during combat")
	g.wave_active=false;touch_action(g)
	expect("crew:1" in g.dialogue_seen and g.profile.journal.has("talk:0:crew:1"),"direct talk recorded")
	expect(g.nearby_conversation().is_empty(),"personal conversation one-shot")
	var relay=item_of_kind(g,"relay")
	g.actor.position=g.world.room_position(1)
	g.interact_context()
	expect(g.inspected_objects.is_empty(),"remote interaction rejected")
	g.actor.position=relay.position
	g.world.update_story_objects(g.actor.position)
	g.update_hud();await process_frame
	expect(g.assist_button.text=="MAPEAR" and not g.assist_button.disabled and relay.tag.visible,"context action appears near relay")
	var visited_before=g.visited_rooms.duplicate()
	touch_action(g)
	expect(relay.used and g.inspected_objects.size()==1 and g.surveyed_rooms.size()>0,"real touch recovers local map")
	expect(g.visited_rooms==visited_before and g.stage_progress==0,"cartography does not mark visited or advance mission")
	expect(g.profile.journal.has("object:0:"+str(relay.key)) and g.profile.journal.has("talk:0:object:"+str(relay.key)),"evidence and dialogue archive")
	expect(not relay.marker.visible and not relay.tag.visible,"used marker hidden")
	var mapped=g.surveyed_rooms.duplicate()
	g.interact_context()
	expect(g.inspected_objects.size()==1 and g.surveyed_rooms==mapped,"relay cannot be farmed")
	# Help a downed squadmate first, even on an interaction marker.
	var sample=item_of_kind(g,"sample")
	g.actor.position=sample.position
	var ally=g.ally_record(1);ally.node.position=g.actor.position+Vector3.RIGHT*.8
	g.hurt_ally(ally,999)
	g.update_hud()
	expect(g.assist_button.text=="SOCORRER","rescue has priority over evidence")
	g.interact_context()
	expect(not ally.down and not sample.used,"rescue does not consume sample")
	g.interact_context()
	expect(sample.used and sample.key in g.inspected_objects,"sample collected after rescue")
	var inspect=item_of_kind(g,"inspect")
	g.actor.position=inspect.position;g.interact_context()
	expect(inspect.used and g.profile.journal.has("object:0:"+str(inspect.key)),"inspect records unique narrative evidence")
	# Limited optional support stations must not be wasted at full health.
	var repair=item_of_kind(g,"repair")
	g.actor.position=repair.position;g.shield=g.max_shield
	g.interact_context()
	expect(not repair.used,"full armor preserves repair station")
	g.shield=10;g.interact_context()
	expect(repair.used and absf(g.shield-32)<.01,"repair restores only 22 armor")
	g.interact_context()
	expect(absf(g.shield-32)<.01,"one-use repair")
	var med=item_of_kind(g,"medical")
	g.actor.position=med.position;g.hp=100;g.interact_context()
	expect(not med.used,"full health preserves medical station")
	g.hp=50;g.interact_context()
	expect(med.used and g.hp==65,"medical station heals 15")
	g.interact_context()
	expect(g.hp==65,"one-use medicine")
	# Discovery and phase milestone are tied to actual journey and objective.
	g.actor.position=g.world.room_position(1)
	g.update_exploration()
	expect(g.profile.journal.has("talk:0:arrive:1"),"sector conversation triggered on arrival")
	var count=g.dialogue_seen.size();g.update_exploration()
	expect(g.dialogue_seen.size()==count,"repeat sector updates do not repeat conversation")
	g.actor.position=g.world.start_pos
	g.stage_progress=2;g.wave_active=true;g.wave_round=1;g.wave_limit=1
	g.update_mission(.01)
	expect(g.stage_progress==3 and "after:3" in g.dialogue_seen,"debrief unlocked only after objective")
	# Persist used object keys, charted sectors, dialogues and journal.
	g.actor.position=repair.position
	g.save_checkpoint()
	var used=g.inspected_objects.duplicate();var seen_dialogues=g.dialogue_seen.duplicate()
	g.start_stage(0,true)
	expect(g.stage_progress==3 and g.inspected_objects==used and g.surveyed_rooms==mapped and g.dialogue_seen==seen_dialogues,"new checkpoint fields restored")
	expect(item_by_key(g,str(repair.key)).used and not item_by_key(g,str(repair.key)).marker.visible,"used object cannot respawn")
	expect(g.dialogue_queue.is_empty(),"restored dialogue not repeated; transcript remains")
	# Map journal can be opened while paused and does not abandon the mission.
	g.show_map()
	await process_frame
	g.show_mission_journal()
	await process_frame
	expect(g.mode=="journal" and not g.map_panel.visible,"journal opens from map")
	var children=g.ui.find_children("*","Button",true,false)
	var returned=false
	for b in children:
		if b.text=="VOLTAR AO MAPA":
			b.pressed.emit();returned=true;break
	expect(returned and g.mode=="map" and g.map_panel.visible,"journal returns to same map")
	g.mode="play";g.map_panel.queue_free()
	# Old version checkpoints retain progress and acquire optional objects.
	g.profile.checkpoint={"stage":1,"progress":4,"map_rev":3,"x":0,"z":0,"reserve":80}
	g.start_stage(1,true)
	expect(g.stage_progress==4 and g.inspected_objects.is_empty() and g.surveyed_rooms.is_empty(),"legacy checkpoint migrates without losing progress")
	expect("after:3" in g.dialogue_seen and "arrive:1" in g.dialogue_seen,"obsolete dialogues suppressed on legacy migration")
	# Permanently injured Neris does not speak or auto-revive after the queen.
	var engineer=g.ally_record(3);engineer.injured=true;engineer.down=true
	g.dialogue_queue.clear();g.dialogue_line="";g.dialogue_left=0;g.dialogue_hold=0;g.dialogue_last_hint=g.hint.text
	g.queue_story_dialogue("test_injury",[["NERIS","line must not play"],["DARIAN","Continuem."]],"Injury check")
	g.update_story_radio(.01)
	expect(g.dialogue_line.begins_with("DARIAN") and engineer.injured and engineer.down,"queen wound respected by dialogue")
	g.show_menu()
	await process_frame
	print("ERYNDOR_FIELD_STORY: "+("PASS" if fails==0 else "FAIL")+" · 24 discoveries, full route dialogue, map journal, context touches and legacy saves")
	quit(0 if fails==0 else 1)
