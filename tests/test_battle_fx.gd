extends SceneTree
const FX=preload("res://src/combat_fx.gd")
const Audio=preload("res://src/combat_audio.gd")
var fails=0
func _initialize() -> void:
	call_deferred("run")
func expect(ok: bool,name: String) -> void:
	if not ok:fails+=1;push_error("BATTLE FX TEST: "+name)
func mesh_count(n: Node) -> int:
	var count=1 if n is MeshInstance3D else 0
	for child in n.get_children():count+=mesh_count(child)
	return count
func run() -> void:
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false);g.profile.sound=false
	expect(g.profile.blood==true,"blood default enabled on older profiles")
	for stage in 3:
		g.start_stage(stage)
		var fx=g.battle_fx
		var center:Vector3=g.world.room_position(g.world.objective_rooms[0])
		g.actor.position=center
		var kind=[0,2,4][stage]
		g.spawn_enemy(kind,center+Vector3.FORWARD*3.0)
		var e:Dictionary=g.enemies[0]
		var origin:Vector3=e.node.position
		var old_hp:float=e.hp
		var ray=g.trace_ray(origin+Vector3(0,.7,2.0),Vector3.FORWARD,4)
		expect(ray.enemy==e,"target ray hits stage "+str(stage))
		g.apply_shot(ray,13,false)
		expect(e.hp<old_hp and not e.dead and fx.stains.size()>0 and fx.drops.size()>0,"real hit creates directional organic FX")
		expect(fx.stains[0].color.r>fx.stains[0].color.g if stage<2 else fx.stains[0].color.g>fx.stains[0].color.r,"unique fluid color")
		var old_drops:int=fx.drops.size()
		g.damage_enemy(e,9999)
		expect(e.dead and fx.drops.size()>old_drops,"fatal spray and logical death")
		var before_count=mesh_count(e.node)
		g.update_enemies(.02)
		expect(g.enemies.is_empty(),"corpse excluded from enemy/mission logic")
		for i in 18:g.update_effects(.05)
		expect(fx.corpses.size()==1 and is_instance_valid(e.node),"body remains after collapse")
		expect(mesh_count(e.node)<before_count/2,"corpse body merged into fewer meshes")
		expect(g.trace_ray(origin+Vector3(0,.7,2.0),Vector3.FORWARD,4).enemy.is_empty(),"corpse cannot intercept bullets")
		var marks:int=fx.stains.size()
		g.shield=0
		g.hurt(10,center+Vector3.LEFT)
		expect(g.hp==90 and fx.stains.size()>marks,"player wounds and blood after armor is depleted")
		marks=fx.stains.size()
		g.hurt_ally(g.team[0],22,center+Vector3.LEFT)
		expect(fx.stains.size()>marks,"ally injury shows blood")
		# Impacts and grenades are still non-organic effects on solid surfaces.
		marks=fx.stains.size()
		g.detonate_grenade(center)
		expect(fx.stains.size()>marks and not fx.stains[-1].organic and not fx.smoke.is_empty(),"blast smoke and scorch")
		for j in 350:
			fx.stain(center,.35,FX.BLOOD[kind],Vector3.FORWARD)
			fx.particle(center+Vector3.UP,Vector3.UP,FX.BLOOD[kind],Vector3.ONE*.1,1,true,true)
			fx.puff(center,Vector3.UP,.3,Color(.5,.5,.5,.5),1)
		expect(fx.stains.size()==FX.STAIN_LIMIT and fx.ground.visible_instance_count==FX.STAIN_LIMIT,"stain FIFO bounded")
		expect(fx.drops.size()<=FX.DROP_LIMIT and fx.smoke.size()<=FX.SMOKE_LIMIT,"particle budgets bounded")
		expect(not fx.stain(Vector3(999,0,999),1.0,FX.HUMAN_BLOOD),"no stains outside the map")
		for stain in fx.stains:expect(g.world.is_open(stain.position,stain.radius*1.24),"stains respect floor boundaries")
		for j in 75:g.update_effects(.05)
		expect(fx.drops.is_empty() and fx.smoke.is_empty(),"particles expire and pool recycles")
		# Verify bodies are evicted, not unbounded props after successive waves.
		for j in range(FX.CORPSE_LIMIT+2):
			g.spawn_enemy(kind,center+Vector3.RIGHT*2.5)
			g.damage_enemy(g.enemies[0],9999);g.update_enemies(.02)
			g.update_effects(.75)
			await process_frame
		expect(fx.corpses.size()==FX.CORPSE_LIMIT and not is_instance_valid(e.node),"body FIFO bounded")
		print("ERYNDOR_FX_STAGE_%d: %d stains, %d retained bodies"%[stage+1,fx.stains.size(),fx.corpses.size()])
	# The option is persistent without changing the combat rules or visuals
	# of non-organic effects.
	g.profile.blood=false;g.save_profile();g.load_profile()
	expect(not g.profile.blood,"blood preference persists")
	g.start_stage(0);g.actor.position=g.world.room_position(1)
	g.spawn_enemy(0,g.actor.position+Vector3.FORWARD*3)
	g.damage_enemy(g.enemies[0],9999);g.update_enemies(.01)
	expect(g.battle_fx.stains.is_empty() and g.battle_fx.drops.is_empty(),"disabled blood has no organic effects")
	g.detonate_grenade(g.actor.position)
	expect(not g.battle_fx.smoke.is_empty() and not g.battle_fx.stains.is_empty() and not g.battle_fx.stains[0].organic,"non-blood effects preserved")
	# Audio clips are nonempty and distinct; loop has correct boundaries.
	expect(Audio.cache.size()>=15 and Audio.beds.size()==3,"sound catalog")
	var hashes=[]
	for k in ["shot","shotgun","smg","carbine","blast","flesh","metal","queen"]:
		var stream:AudioStreamWAV=Audio.cache[k]
		var bytes:PackedByteArray=stream.data
		var audible=false
		for i in range(0,bytes.size()-2,64):
			if absi(bytes.decode_s16(i))>1200:audible=true;break
		expect(audible and stream.mix_rate==Audio.RATE,"audible sample "+k)
		var hash_value=hash(bytes)
		expect(hash_value not in hashes,"distinct sound "+k);hashes.append(hash_value)
	for bed in Audio.beds:
		expect(bed.loop_mode==AudioStreamWAV.LOOP_FORWARD and bed.loop_end==bed.data.size()/2,"ambient seamless loop")
	expect(g.battle_audio.voices.size()==Audio.VOICE_LIMIT,"bounded overlapping voices")
	g.show_menu()
	expect(g.battle_audio.stage==-1 and not g.battle_audio.ambient.playing and g.battle_fx==null,"stage transition clears FX and ambience")
	print("ERYNDOR_BATTLE_FX: "+("PASS" if fails==0 else "FAIL")+" · directional wounds, bounded debris, static corpses, three soundscapes")
	quit(0 if fails==0 else 1)
