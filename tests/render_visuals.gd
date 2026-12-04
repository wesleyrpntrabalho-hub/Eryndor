extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func capture(file: String) -> void:
	for i in range(8):await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if img!=null and not img.is_empty():
		img.save_png("res://dist/"+file)
func run() -> void:
	root.size=Vector2i(540,960)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await capture("Eryndor-Menu.png")
	game.show_wardrobe()
	await capture("Eryndor-Arsenal.png")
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
	game.start_stage(1)
	game.stage_progress=game.world.objective_rooms.size()-1
	game.actor.position=game.target_point()+Vector3(0,0,4.0)
	game.track_camera(game.actor.position,1,true)
	game.wave_active=true;game.wave_round=4;game.wave_limit=4;game.spawn_round()
	await capture("Eryndor-Rainha.png")
	game.show_map()
	await capture("Eryndor-Mapa-Tatico.png")
	game.show_interlude(1)
	game.cut_index=3
	game.show_cut_page()
	await capture("Eryndor-Historia.png")
	print("ERYNDOR_VISUALS_DONE")
	quit()
