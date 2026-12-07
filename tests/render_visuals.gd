extends SceneTree
const P=preload("res://src/pose.gd")
func _initialize() -> void:
	call_deferred("run")
func capture(file: String) -> void:
	for i in range(8):await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if img!=null and not img.is_empty():
		img.save_png("res://dist/"+file)
		if "--qa-images" in OS.get_cmdline_user_args() and file in ["Eryndor-Menu.png","Eryndor-Menu-Campanha.png","Eryndor-Interface.png","Eryndor-Arsenal.png","Eryndor-Mapa-Tatico.png","Eryndor-Capitulos.png","Eryndor-Rainha-Varredura.png","Eryndor-Acido.png","Eryndor-Comando-Equipe.png","Eryndor-Especialidades.png"]:
			var small=img.duplicate()
			small.resize(270,480,Image.INTERPOLATE_LANCZOS)
			print("ERYNDOR_QA_IMAGE ",file," ",Marshalls.raw_to_base64(small.save_jpg_to_buffer(.76)))
func run() -> void:
	root.size=Vector2i(540,960)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await capture("Eryndor-Menu.png")
	game.profile.checkpoint={"stage":1,"progress":5}
	game.unlocked=1;game.show_menu()
	await capture("Eryndor-Menu-Campanha.png")
	game.show_chapters()
	await capture("Eryndor-Capitulos.png")
	game.show_settings()
	await capture("Eryndor-Ajustes.png")
	game.profile.checkpoint={};game.unlocked=0
	game.show_wardrobe()
	await capture("Eryndor-Arsenal.png")
	game.set_process(false)
	game.set_preview_angle(PI*.75)
	var run_dir=Vector3.FORWARD.rotated(Vector3.UP,game.preview.rotation.y)*5.5
	for j in range(18):P.soldier(game.preview,.016,run_dir,true)
	await capture("Eryndor-Animacao-Corrida.png")
	for j in range(24):P.soldier(game.preview,.016,Vector3.ZERO,false,.35)
	await capture("Eryndor-Animacao-Recarga.png")
	P.trigger(game.preview,"melee",.52)
	for j in range(11):P.soldier(game.preview,.016)
	await capture("Eryndor-Animacao-Lamina.png")
	game.set_process(true)
	game.wardrobe_tab=1
	game.profile.characters[0].visor=1
	game.profile.characters[0].shoulder=2
	game.set_preview_angle(PI*.75)
	game.refresh_preview()
	await capture("Eryndor-Arsenal-Armamento.png")
	game.wardrobe_tab=2
	game.profile.characters[0].pack=2
	game.set_preview_angle(.4)
	game.refresh_preview()
	await capture("Eryndor-Arsenal-Costas.png")
	for i in range(3):
		game.start_stage(i)
		game.actor.position=game.target_point()+Vector3(0,0,2.0)
		game.track_camera(game.actor.position,1,true)
		game.spawn_wave()
		await capture("Eryndor-Fase-%d.png"%(i+1))
	# Deterministic preview of a live aim line, a warned attack and squad rescue.
	game.start_stage(0)
	game.set_process(false)
	game.actor.position=game.target_point()
	game.track_camera(game.actor.position,1,true)
	game.spawn_wave()
	var center=game.actor.position
	game.enemies[0].node.position=center+Vector3(.9,0,-5.2)
	var dir=(game.enemies[0].node.position-center).normalized()
	game.resolve_aim(dir,5.3,false)
	game.actor.rotation.y=atan2(-dir.x,-dir.z)
	game.touch.aim_id=1;game.touch.aim_origin=Vector2(410,730);game.touch.aim_vector=Vector2(.16,-.85)
	game.touch.move_id=0;game.touch.move_origin=Vector2(132,730);game.touch.move_vector=Vector2(-.56,.45)
	game.update_aim_display()
	game.start_enemy_attack(game.enemies[1],center)
	game.update_hud()
	await capture("Eryndor-Combate.png")
	await capture("Eryndor-Interface.png")
	game.team[0].node.position=center+Vector3(1.8,0,1.0)
	game.hurt_ally(game.team[0],999)
	for j in range(18):P.soldier(game.team[0].node,.025,Vector3.ZERO,false,-1,true)
	game.update_team(.01)
	game.cycle_squad_order()
	game.update_hud()
	await capture("Eryndor-Equipe.png")
	game.set_process(true)
	game.start_stage(1)
	game.set_process(false)
	game.set_ally_order(1,"guard")
	game.set_ally_order(2,"focus")
	game.set_ally_order(3,"support")
	game.request_ally_skill(1)
	game.show_team_command()
	await capture("Eryndor-Comando-Equipe.png")
	var scroller=game.command_panel.find_children("*","ScrollContainer",true,false)[0]
	scroller.scroll_vertical=600
	await capture("Eryndor-Especialidades.png")
	game.close_team_command()
	game.set_process(true)
	game.stage_progress=game.world.objective_rooms.size()-1
	game.actor.position=game.target_point()+Vector3(0,0,4.0)
	game.track_camera(game.actor.position,1,true)
	game.wave_active=true;game.wave_round=4;game.wave_limit=4;game.spawn_round()
	await capture("Eryndor-Rainha.png")
	game.set_process(false)
	for e in game.enemies:
		if e.kind!=3:continue
		e.attack_index=1
		game.start_enemy_attack(e,game.actor.position)
		game.update_hud()
		await capture("Eryndor-Rainha-Varredura.png")
		game.enemy_recover(e,.6)
		break
	game.show_map()
	await capture("Eryndor-Mapa-Tatico.png")
	game.start_stage(2)
	game.set_process(false)
	var c:Vector2i=game.world.cover_cells.keys()[0]
	var p:Vector3=game.world.cell_world(c)
	game.actor.position=p+Vector3.LEFT*2.1
	game.track_camera(game.actor.position,1,true)
	game.directional_input=true
	game.resolve_aim(Vector3.FORWARD,9,false)
	game.actor.rotation.y=0
	game.near_cover=true
	game.activate_field();game.activate_boost();game.throw_grenade()
	game.update_tactics(.36)
	for j in range(12):P.soldier(game.actor,.016)
	game.update_aim_display();game.update_hud()
	await capture("Eryndor-Taticas.png")
	var acid_center=game.world.room_position(1)
	game.actor.position=acid_center
	game.track_camera(acid_center,1,true)
	game.spawn_acid(game.world.nearest_open(acid_center+Vector3.FORWARD*2.6,.4))
	game.spawn_enemy(4,acid_center+Vector3.FORWARD*6,false,"corrosive")
	var hostile=game.enemies.back()
	game.start_enemy_attack(hostile,acid_center)
	hostile.tag.visible=true
	game.update_hud()
	await capture("Eryndor-Acido.png")
	game.start_stage(0)
	game.set_process(false)
	var sensor=game.world.story_objects[0]
	game.actor.position=sensor.position+Vector3.RIGHT*1.5
	game.track_camera(game.actor.position,1,true)
	game.world.update_story_objects(game.actor.position)
	game.update_story_radio(3.1)
	game.update_hud()
	await capture("Eryndor-Investigacao.png")
	game.interact_context()
	game.update_story_radio(3.1)
	await capture("Eryndor-Conversa.png")
	game.show_map()
	await capture("Eryndor-Mapa-Exploracao.png")
	game.show_mission_journal()
	await capture("Eryndor-Diario.png")
	# Actual battle aftermath at each biome with organic and metal effects.
	for stage in 3:
		game.start_stage(stage)
		game.set_process(false)
		var origin:Vector3=game.world.room_position(game.world.objective_rooms[0])
		game.actor.position=origin+Vector3(0,0,4.0)
		game.track_camera(game.actor.position,1,true)
		var kind=[0,2,4][stage]
		for i in range(5):
			var pos=origin+Vector3((i%3-1)*2.5,0,-float(i/3)*2.5)
			game.spawn_enemy(kind,pos)
			var e=game.enemies[0]
			var old:Vector3=e.node.position
			game.damage_enemy(e,9999,-1,old+Vector3.UP*.6,old-game.actor.position)
			game.update_enemies(.01)
			for j in 16:game.update_effects(.05)
		game.spawn_enemy(kind,origin+Vector3.FORWARD*4.5)
		var pos:Vector3=game.enemies[0].node.position
		game.resolve_aim((pos-game.actor.position).normalized(),7,false)
		game.fire_weapon()
		game.detonate_grenade(origin+Vector3.LEFT*3.6)
		game.update_effects(.05)
		game.update_aim_display();game.update_hud()
		await capture("Eryndor-Combate-Realista-%d.png"%(stage+1))
	game.set_process(true)
	game.show_interlude(1)
	game.cut_index=3
	game.show_cut_page()
	await capture("Eryndor-Historia.png")
	print("ERYNDOR_VISUALS_DONE")
	quit()
