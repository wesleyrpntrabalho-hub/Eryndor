extends Node
# Keep the bootstrap independent of game resources: content mounts before main.tscn.
const Updater = preload("res://src/update_service.gd")
var service: Node
var label: Label
var progress: ProgressBar
var skip_button: Button
var started = false
var embedded_build = 0

func _ready() -> void:
	var ui=CanvasLayer.new()
	add_child(ui)
	var back=ColorRect.new()
	back.color=Color("#081721")
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(back)
	var v=VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left=30; v.offset_right=-30; v.offset_top=100; v.offset_bottom=-100
	v.alignment=BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation",19)
	ui.add_child(v)
	var eyebrow=Label.new()
	eyebrow.text="PROTOCOLO DE SINCRONIZAÇÃO  //  SAERYN"
	eyebrow.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_color_override("font_color",Color("#78c1bc"))
	eyebrow.add_theme_font_size_override("font_size",15)
	v.add_child(eyebrow)
	var title=Label.new()
	title.text="E R Y N D O R"
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",39)
	v.add_child(title)
	label=Label.new()
	label.text="Inicializando sistema de missão..."
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",19)
	v.add_child(label)
	progress=ProgressBar.new()
	progress.custom_minimum_size.y=16
	progress.max_value=100
	progress.show_percentage=true
	progress.hide()
	v.add_child(progress)
	skip_button=Button.new()
	skip_button.text="JOGAR OFFLINE"
	skip_button.custom_minimum_size.y=58
	v.add_child(skip_button)
	skip_button.pressed.connect(skip)
	embedded_build=Updater.installed_build()
	# Editor and tests run the local source. Exported APK/exe update automatically.
	if OS.has_feature("editor") or "--smoke" in OS.get_cmdline_user_args():
		open_game()
		return
	service=Updater.new()
	add_child(service)
	service.status_changed.connect(func(message: String): label.text=message)
	service.progress_changed.connect(func(downloaded: int,total: int):
		progress.show()
		progress.value=100.0*float(downloaded)/float(maxi(1,total))
	)
	await service.download_latest(embedded_build)
	if not started:
		launch_content()

func skip() -> void:
	if started:
		return
	if is_instance_valid(service):
		service.cancel_download()
	launch_content()

func launch_content() -> void:
	if started:
		return
	skip_button.disabled=true
	var build=Updater.mount_best(embedded_build)
	if build>embedded_build:
		label.text="Conteúdo atualizado carregado."
	get_tree().root.set_meta("eryndor_auto_update_checked",true)
	open_game()

func open_game() -> void:
	if started:
		return
	started=true
	# Dynamic load avoids caching game scripts from the embedded pack.
	get_tree().change_scene_to_file.call_deferred("res://main.tscn")
