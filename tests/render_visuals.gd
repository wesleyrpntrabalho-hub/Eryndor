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
	for i in range(3):
		game.start_stage(i)
		game.actor.position=game.target_point()+Vector3(0,0,2.0)
		game.track_camera(game.actor.position,1,true)
		game.spawn_wave()
		await capture("Eryndor-Fase-%d.png"%(i+1))
	game.start_stage(1)
	game.stage_progress=3
	game.actor.position=game.target_point()+Vector3(0,0,4.0)
	game.track_camera(game.actor.position,1,true)
	game.spawn_wave()
	await capture("Eryndor-Rainha.png")
	game.show_map()
	await capture("Eryndor-Mapa-Tatico.png")
	game.show_interlude(1)
	game.cut_index=3
	game.show_cut_page()
	await capture("Eryndor-Historia.png")
	print("ERYNDOR_VISUALS_DONE")
	quit()
