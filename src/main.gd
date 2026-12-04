extends Node3D
const M = preload("res://src/model.gd")
const W = preload("res://src/world.gd")
const Touch = preload("res://src/touch_overlay.gd")
const V = preload("res://src/visuals.gd")
const Updater = preload("res://src/update_service.gd")
const MapView = preload("res://src/map_view.gd")
const Story = preload("res://src/story.gd")
const VERSION = "0.5.0"
const CREW = ["Darian Voss","Brek Anvar","Galen Rusk","Neris Tavon","Sorin Edras","Toren Malk","Tessa Korr","Lysara Vael","Veyra Ossen"]
const ROLES = ["Força de Exploração e Combate","Suporte tático","Comandante","Engenharia","Medicina e biologia","Piloto e navegador","Logística e comunicações","Cronista","Registro e apoio"]
const TITLES = ["KARETH · A TEMPESTADE","VELDRAN · O NINHO","A NAVE ABANDONADA"]
const TEASERS = ["Escolta científica • Eryndor","Missão B • planeta 12","Missão A • localização desconhecida"]
const CODEX = [
	["ERYNDOR","Sistema Saeryn, planeta 4. O mundo natal dos Eryndorianos é vasto, com gravidade elevada, natureza perigosa e tecnologia avançada. A elite concentra poder e riqueza; profissionais modificados biomecanicamente trabalham em regiões hostis.",0],
	["FORÇA DE EXPLORAÇÃO E COMBATE","Instituição responsável por operações de proteção, exploração e combate. Darian e Brek atuam juntos, com armaduras, armas e aprimoramentos biomecânicos.",0],
	["KARETH","Região de floresta próxima a instalações de pesquisa fortificadas. Tempestades de deterioração exigem isolamento e protocolos de retorno.",0],
	["PARASITAS DE KARETH","Organismos parasitas voadores nativos que se deslocam em grupos ao fugir das tempestades. São uma ameaça direta a pesquisadores durante a retirada.",0],
	["VARKESS","Cargueiro interplanetário independente de aproximadamente 120 metros, adquirido e adaptado pelos sete integrantes oficiais. Possui nave auxiliar inferior de cerca de 30 metros, engenharia, arsenal, ambulatório, ponte e área de carga. Não possui dobra.",1],
	["SISTEMA SAERYN","Sistema de 12 planetas. A rota da missão B atravessa Nymara, Orvak, Sethyr e Ithar até Veldran. As viagens e a sociedade de outros mundos serão expandidas futuramente.",1],
	["NYMARA","Planeta oceânico com ilhas portuárias. Criaturas gigantes coexistem com os habitantes. Lysara e Veyra embarcam clandestinamente durante a escala.",1],
	["ORVAK","Gigante gasoso acobreado, com anéis e 34 luas. Kharon é seu maior polo minerador.",1],
	["SETHYR","Gigante gasoso e polo industrial e energético. Nhalis é uma grande cidade orbital de reabastecimento e estaleiros.",1],
	["ITHAR","Mundo congelado, com pequenas colônias penais subterrâneas e metalurgia especializada.",1],
	["VELDRAN","Planeta 12. Sua única pequena base de superfície, Arken, é ameaçada por um ninho de criaturas nativas. A missão de categoria B exige eliminar a colônia próxima à instalação.",1],
	["RHAEN","Planeta 11. Base avançada de pesquisa e exploração, de onde parte a missão experimental de reconhecimento interestelar.",2],
	["DOBRA EXPERIMENTAL","Tecnologia recente e limitada de viagem interestelar. A missão A deve observar um sistema novo sem pousar em seus planetas.",2],
	["EMBARCAÇÃO DESCONHECIDA","Uma nave colossal aparentemente apagada, detectada pelos sensores após o desvio experimental. A tripulação investiga a estrutura e os organismos que nela se instalaram.",2],
	["ANDROIDE DETERIORADO","Unidade antiga encontrada na embarcação. Seu funcionamento, origem e registros permanecem desconhecidos.",3]
]
var profile: Dictionary = {}
var active_stage: int = 0
var mode: String = "menu"
var unlocked: int = 0
var picked: int = 0
var stage_progress: int = 0
var scene_world: Node3D
var world
var camera: Camera3D
var environment: Environment
var sun: DirectionalLight3D
var actor: Node3D
var actor_cfg: Dictionary
var preview: Node3D
var aim = Vector3(0,0,-1)
var hp: float = 100.0
var shield: float = 70.0
var max_shield: float = 70.0
var ammo: int = 30
var reserve: int = 180
var weapon: Dictionary
var reload_time: float = 0
var fire_cd: float = 0
var melee_cd: float = 0
var flash_time: float = 0
var hits: int = 0
var elapsed: float = 0
var wave_active: bool = false
var wave_round: int = 0
var wave_limit: int = 0
var reinforcement_delay: float = -1.0
var campaign_kills: int = 0
var enemies: Array = []
var team: Array = []
var effects: Array = []
var squad_hp: float = 100.0
var queen_injured: bool = false
var charges: Array = []
var blast_timer: float = 0.0
var charge_nodes: Array = []
var checkpoint: Dictionary = {}
var visited_rooms: Array = []
var recorded_rooms: Array = []
var cleared_optional: Array = []
var side_active=false
var side_room=-1
var last_room = -2
var map_panel: Panel
var aiming_light: SpotLight3D
var aim_laser: MeshInstance3D
var canvas: CanvasLayer
var ui: Control
var touch: Control
var headline: Label
var objective: Label
var status: Label
var ammo_label: Label
var hint: Label
var hp_bar: ProgressBar
var armor_bar: ProgressBar
var squad_bar: ProgressBar
var boss_bar: ProgressBar
var flash_rect: ColorRect
var pause_panel: Control
var update_label: Label
var manual_update: Node
var update_button: Button
var preview_text: Label
var options_box: VBoxContainer
var wardrobe_tab=0
var wardrobe_tabs: Array[Button]=[]
var preview_yaw=PI
var preview_zoom=7.7
var preview_drag=-1
var preview_mouse=false
var preview_auto=false
const CHARACTER_OPTIONS = [["suit",4,0],["color",6,0],["helmet",3,0],["weapon",4,0],["build",3,0],["skin",6,1],["hair",4,0],["visor",6,0],["shoulder",3,1],["pack",3,0],["attachment",4,0]]
var rng = RandomNumberGenerator.new()
var mouse_fire: bool = false
var mouse_pos: Vector2 = Vector2.ZERO
var next_stage: int = 1
var cut_index: int = 0
var cut_pages: Array = []
var audio: AudioStreamPlayer
var sound_cache: Dictionary = {}
var hit_sounds: Array = []
var last_fps_label = 0.0

func _ready() -> void:
	rng.randomize()
	load_profile()
	canvas = CanvasLayer.new()
	add_child(canvas)
	audio = AudioStreamPlayer.new()
	audio.volume_db = -13
	add_child(audio)
	create_sounds()
	show_menu()
	if not OS.has_feature("editor") and not get_tree().root.has_meta("eryndor_auto_update_checked") and not "--smoke" in OS.get_cmdline_user_args():
		legacy_update.call_deferred()
	if "--smoke" in OS.get_cmdline_user_args():
		run_smoke.call_deferred()

func default_profile() -> Dictionary:
	var people: Array = []
	for i in range(CREW.size()):
		people.append({"suit": 0 if i<3 else 2,"color": i%M.COLORS.size(),"helmet":0 if i<3 else 2,"weapon":i%M.WEAPONS.size()})
	people[0] = {"suit":0,"color":1,"helmet":0,"weapon":0}
	people[1] = {"suit":1,"color":2,"helmet":1,"weapon":0}
	for i in people.size():
		for option in CHARACTER_OPTIONS:
			if not people[i].has(option[0]):people[i][option[0]]=option[2]
		people[i].skin=i%6
		people[i].hair=i%4
		people[i].build=i%3
	return {"characters":people,"unlocked":0,"finished":false,"checkpoint":{},"sound":true,"journal":{},"campaign_backup":{}}
func load_profile() -> void:
	profile = default_profile()
	if FileAccess.file_exists("user://profile.json"):
		var raw = JSON.parse_string(FileAccess.get_file_as_string("user://profile.json"))
		if raw is Dictionary:
			for key in profile.keys():
				if raw.has(key): profile[key] = raw[key]
	if not profile.characters is Array or profile.characters.size()!=CREW.size():
		profile = default_profile()
	for ch in profile.characters:
		if not ch is Dictionary:
			profile = default_profile()
			break
		for pair in CHARACTER_OPTIONS:
			ch[pair[0]] = clampi(int(ch.get(pair[0],pair[2])),0,pair[1]-1)
	if not profile.journal is Dictionary:profile.journal={}
	if not profile.campaign_backup is Dictionary:profile.campaign_backup={}
	unlocked = clampi(int(profile.get("unlocked",0)),0,2)
func save_profile() -> void:
	profile.unlocked = unlocked
	var f = FileAccess.open("user://profile.json.tmp",FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(profile))
		f.close()
		DirAccess.rename_absolute("user://profile.json.tmp","user://profile.json")
func reset_ui() -> void:
	if is_instance_valid(ui):
		canvas.remove_child(ui)
		ui.queue_free()
	ui = Control.new()
	canvas.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch = null
	pause_panel = null
func reset_world() -> void:
	if is_instance_valid(scene_world):
		remove_child(scene_world)
		scene_world.queue_free()
	scene_world = Node3D.new()
	add_child(scene_world)
	enemies.clear()
	effects.clear()
	team.clear()
	charge_nodes.clear()
	world = null
	actor = null
	preview = null
func setup_light(which: int, showcase: bool = false) -> void:
	environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#0b1720") if which==0 else Color("#080b13")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = [Color("#b4cbd0"), Color("#c8b2ba"), Color("#acc2db")][which]
	environment.ambient_light_energy = .75 if which==0 else .64
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	# Fog is supported by the chosen GL compatibility renderer.
	environment.fog_enabled = not showcase
	environment.fog_light_color = [Color("#4f7173"),Color("#533e43"),Color("#344e61")][which]
	environment.fog_density = [.009,.007,.005][which]
	var env = WorldEnvironment.new()
	env.environment = environment
	scene_world.add_child(env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-49,-38,0)
	sun.light_color = [Color("#b7dcdd"),Color("#d9b7c8"),Color("#b7d0e9")][which]
	sun.light_energy = 1.15 if which==0 or showcase else .78
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 44
	sun.shadow_bias = .055
	sun.shadow_normal_bias = .8
	scene_world.add_child(sun)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 32.5
	camera.near = .1
	camera.far = 130
	scene_world.add_child(camera)
	camera.current = true
func track_camera(target: Vector3, delta: float, instant: bool = false) -> void:
	# Broad, elevated view centered on the player rather than pointed down a corridor.
	var focus = target+Vector3(0,0,-1.2)
	var offset=Vector3(0,31,13)
	var pos=focus+offset
	camera.position=pos if instant else camera.position.lerp(pos,minf(delta*8,1))
	var zoom=40.0 if active_stage==1 and is_instance_valid(world) and stage_progress>=world.objective_rooms.size()-1 else 32.5
	camera.size=zoom if instant else lerpf(camera.size,zoom,minf(delta*4,1))
	camera.look_at(camera.position-offset,Vector3.UP)

func text_label(parent: Control, value: String, size: int = 20, color: Color = Color("#dce9e9"), align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l = Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l
func style(bg: Color, border: Color, width: int=1, radius: int=7) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s
func button(parent: Control, caption: String, action: Callable, primary: bool = false, height: float = 52) -> Button:
	var b = Button.new()
	b.text = caption
	b.custom_minimum_size.y = height
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_color_override("font_color",Color("#def4ee"))
	b.add_theme_stylebox_override("normal",style(Color("#244b50") if primary else Color(0.04,.09,.13,.92),Color("#80c7bd") if primary else Color("#37505d"),1,5))
	b.add_theme_stylebox_override("hover",style(Color("#365f60"),Color("#a5d9c9"),1,5))
	b.add_theme_stylebox_override("pressed",style(Color("#152f38"),Color("#b1e4dd"),2,5))
	b.add_theme_stylebox_override("disabled",style(Color("#1c262d"),Color("#37464c"),1,5))
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(action)
	parent.add_child(b)
	return b
func layout(parent: Control, x1: float,y1: float,x2: float,y2: float, margins: Vector4=Vector4.ZERO) -> VBoxContainer:
	var v = VBoxContainer.new()
	v.anchor_left=x1; v.anchor_top=y1; v.anchor_right=x2; v.anchor_bottom=y2
	v.offset_left=margins.x; v.offset_top=margins.y; v.offset_right=margins.z; v.offset_bottom=margins.w
	v.add_theme_constant_override("separation",10)
	parent.add_child(v)
	return v
func panel(parent: Control, x1: float,y1: float,x2: float,y2: float, offsets: Vector4=Vector4.ZERO, opacity: float=.82) -> Panel:
	var p = Panel.new()
	p.anchor_left=x1; p.anchor_top=y1; p.anchor_right=x2; p.anchor_bottom=y2
	p.offset_left=offsets.x; p.offset_top=offsets.y; p.offset_right=offsets.z; p.offset_bottom=offsets.w
	p.add_theme_stylebox_override("panel",style(Color(.025,.06,.085,opacity),Color(.22,.38,.43,.8),1,7))
	parent.add_child(p)
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return p
func gradient_overlay() -> void:
	var rect = TextureRect.new()
	var g=Gradient.new()
	g.offsets=PackedFloat32Array([0,.25,.52,.77,1])
	g.colors=PackedColorArray([Color(.015,.035,.06,.98),Color(.015,.035,.06,.65),Color(.015,.035,.06,0),Color(.015,.035,.06,.63),Color(.015,.035,.06,1)])
	var tex=GradientTexture2D.new()
	tex.gradient=g
	tex.width=16; tex.height=512
	tex.fill_from=Vector2(0,0); tex.fill_to=Vector2(0,1)
	rect.texture=tex
	rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(rect)
func showcase(which: int = 0) -> void:
	reset_world()
	setup_light(which,true)
	camera.size=9.85
	var floor_mesh=PlaneMesh.new()
	floor_mesh.size=Vector2(24,24)
	M.shape(scene_world,floor_mesh,Vector3.ZERO,V.ground_material(2))
	var disc=CylinderMesh.new()
	disc.top_radius=2.75; disc.bottom_radius=2.95; disc.height=.22
	M.shape(scene_world,disc,Vector3(0,.11,0),M.mat(Color("#50616b"),.42,0,.46))
	var rim=TorusMesh.new()
	rim.inner_radius=2.60;rim.outer_radius=2.73
	M.shape(scene_world,rim,Vector3(0,.23,0),M.mat(Color("#83c9c7"),.25,.65))
	for i in range(16):
		var a=i*TAU/16
		var trim=M.box(scene_world,Vector3(cos(a)*2.23,.24,sin(a)*2.23),Vector3(.14,.035,.10),M.mat(Color("#aebdc0"),.4))
		trim.rotation.y=-a
	for i in range(12):
		var a=i*TAU/12
		M.box(scene_world,Vector3(cos(a)*2.62,.25,sin(a)*2.62),Vector3(.2,.05,.2),M.mat(Color("#72c4c1"),.35,1.3))
	for side in [-1,1]:
		M.box(scene_world,Vector3(side*4.4,1.5,-3),Vector3(1.1,3,1),M.mat(Color("#354b54"),.5))
		var l=OmniLight3D.new()
		l.position=Vector3(side*4,2.8,1)
		l.light_color=Color("#8ad2cc") if side<0 else Color("#df975b")
		l.light_energy=3
		l.omni_range=8
		scene_world.add_child(l)
	preview = M.soldier(profile.characters[picked],picked>=3)
	preview.scale=Vector3.ONE*1.7
	preview.position=Vector3(0,.23,0)
	preview.rotation.y=PI*.7
	scene_world.add_child(preview)
	camera.position=Vector3(0,4.5,8.7)
	camera.look_at(Vector3(0,1.65,0))
func show_menu() -> void:
	mode="menu"
	picked=0
	reset_ui()
	showcase()
	gradient_overlay()
	var title=layout(ui,0,0,1,.29,Vector4(28,42,-28,0))
	text_label(title,"ARQUIVO DE MISSÃO  ·  SAERYN",15,Color("#80c6c1"),HORIZONTAL_ALIGNMENT_CENTER)
	text_label(title,"E R Y N D O R",45,Color("#e1f3ed"),HORIZONTAL_ALIGNMENT_CENTER)
	text_label(title,"PRIMEIRO CONTATO",19,Color("#c4b084"),HORIZONTAL_ALIGNMENT_CENTER)
	text_label(title,"RPG DE AÇÃO • HORROR CÓSMICO",13,Color("#9caeb4"),HORIZONTAL_ALIGNMENT_CENTER)
	var actions=layout(ui,.055,.59,.945,1,Vector4(0,0,0,-18))
	actions.add_theme_constant_override("separation",7)
	var cp=profile.get("checkpoint",{})
	if cp is Dictionary and not cp.is_empty():
		button(actions,"CONTINUAR CAMPANHA",func(): continue_campaign(),true)
	else:
		button(actions,"INICIAR CAMPANHA" if not profile.finished else "REJOGAR CAMPANHA",show_new_campaign,true)
	if not cp.is_empty():
		button(actions,"NOVA CAMPANHA",show_new_campaign,false,48)
	button(actions,"ARSENAL & PERSONALIZAÇÃO",show_wardrobe)
	button(actions,"CAPÍTULOS",show_chapters)
	button(actions,"ARQUIVO DO UNIVERSO",show_codex)
	button(actions,"CONFIGURAÇÕES  /  ATUALIZAÇÕES",show_settings,false,47)
	text_label(actions,"V"+VERSION+"  •  ATUALIZAÇÃO AUTOMÁTICA",13,Color("#8199a4"),HORIZONTAL_ALIGNMENT_CENTER)
func campaign_snapshot() -> Dictionary:
	return {"unlocked":unlocked,"finished":profile.finished,"checkpoint":profile.checkpoint.duplicate(true),"journal":profile.journal.duplicate(true)}

func restart_campaign() -> void:
	if not profile.checkpoint.is_empty() or profile.finished or unlocked>0:
		profile.campaign_backup=campaign_snapshot()
	unlocked=0
	profile.finished=false
	profile.checkpoint={}
	profile.journal={}
	save_profile()
	show_interlude(0)

func restore_campaign() -> void:
	if profile.campaign_backup.is_empty():return
	var backup=profile.campaign_backup.duplicate(true)
	profile.campaign_backup=campaign_snapshot()
	unlocked=clampi(int(backup.unlocked),0,2)
	profile.finished=backup.finished
	profile.checkpoint=backup.checkpoint
	profile.journal=backup.journal
	save_profile()
	show_menu()

func show_new_campaign() -> void:
	if profile.checkpoint.is_empty() and not profile.finished and unlocked==0 and profile.campaign_backup.is_empty():
		restart_campaign()
		return
	mode="menu"
	reset_ui()
	gradient_overlay()
	var p=panel(ui,.045,.24,.955,.78,Vector4.ZERO,.98)
	var v=layout(p,0,0,1,1,Vector4(20,20,-20,-20))
	text_label(v,"NOVA CAMPANHA",32,Color("#d9eee8"))
	text_label(v,"Recomeçar pelo Capítulo 1? Seu arsenal, aparência e configurações serão mantidos. O progresso atual será substituído; uma cópia da campanha anterior ficará disponível aqui.",19)
	button(v,"CONFIRMAR NOVA CAMPANHA",restart_campaign,true,57)
	if not profile.campaign_backup.is_empty():
		button(v,"RESTAURAR CAMPANHA ANTERIOR",restore_campaign,false,53)
	button(v,"CANCELAR",show_menu,false,48)

func show_chapters() -> void:
	mode="menu"
	reset_ui()
	gradient_overlay()
	var v=layout(ui,.06,.06,.94,.95)
	text_label(v,"CAMPANHA",37,Color("#d5ebe7"))
	text_label(v,"CAPÍTULOS DE ERYNDOR",15,Color("#75c5bf"))
	for i in range(3):
		var idx=i
		var b=button(v,"%02d   %s" % [i+1,TITLES[i]],func(): show_interlude(idx),i<=unlocked,71)
		b.disabled=i>unlocked
		text_label(v,TEASERS[i] if i<=unlocked else "Conclua o capítulo anterior.",17,Color("#a9bac0"))
	button(v,"VOLTAR",show_menu)
func show_wardrobe() -> void:
	mode="wardrobe"
	wardrobe_tab=0;preview_yaw=PI;preview_zoom=7.7;preview_drag=-1;preview_mouse=false;preview_auto=false
	reset_ui()
	showcase()
	camera.position=Vector3(0,3.4,9)
	camera.look_at(Vector3(0,.32,0))
	camera.size=preview_zoom
	# The 3D viewport stays unobstructed; only the top and bottom controls are opaque.
	var top=layout(ui,.055,.018,.945,.175)
	top.add_theme_constant_override("separation",4)
	text_label(top,"ARSENAL  /  360°",30,Color("#e1f3ed"))
	text_label(top,"PERSONALIZAÇÃO  ·  TRIPULAÇÃO",13,Color("#83bcb8"))
	var roster=HBoxContainer.new()
	top.add_child(roster)
	button(roster,"‹",func(): picked=posmod(picked-1,CREW.size()); refresh_preview(),false,44)
	preview_text=text_label(roster,"",18,Color("#e2efeb"),HORIZONTAL_ALIGNMENT_CENTER)
	preview_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button(roster,"›",func(): picked=posmod(picked+1,CREW.size()); refresh_preview(),false,44)
	var viewport_area=Control.new()
	ui.add_child(viewport_area)
	viewport_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_area.anchor_top=.175;viewport_area.anchor_bottom=.525
	viewport_area.mouse_filter=Control.MOUSE_FILTER_STOP
	viewport_area.gui_input.connect(preview_input)
	var hint_box=layout(ui,.05,.51,.95,.60)
	hint_box.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hint_box.add_theme_constant_override("separation",2)
	text_label(hint_box,"ARRASTE PARA GIRAR  •  RODA / + E − PARA ZOOM",12,Color("#b8d9d4"),HORIZONTAL_ALIGNMENT_CENTER)
	var controls=HBoxContainer.new();hint_box.add_child(controls)
	for item in [["FRENTE",func(): set_preview_angle(PI)],["COSTAS",func():set_preview_angle(0.0)],["−",func():zoom_preview(.65)],["+",func():zoom_preview(-.65)],["↻",func():preview_auto=not preview_auto]]:
		var btn=button(controls,item[0],item[1],false,34)
		btn.add_theme_font_size_override("font_size",15)
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var bottom=panel(ui,.035,.608,.965,.985,Vector4.ZERO,.97)
	var lower=layout(bottom,0,0,1,1,Vector4(12,10,-12,-10))
	lower.add_theme_constant_override("separation",6)
	var tabs=HBoxContainer.new();lower.add_child(tabs)
	wardrobe_tabs.clear()
	for i in range(3):
		var index=i
		var btn=button(tabs,["CORPO","ARMADURA","ARMA / KIT"][i],func():wardrobe_tab=index;refresh_preview(),i==0,38)
		btn.add_theme_font_size_override("font_size",15)
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		wardrobe_tabs.append(btn)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	lower.add_child(scroll)
	options_box=VBoxContainer.new()
	options_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	options_box.add_theme_constant_override("separation",3)
	scroll.add_child(options_box)
	button(lower,"SALVAR E VOLTAR",func():save_profile();show_menu(),true,42)
	refresh_preview()

func set_preview_angle(angle: float) -> void:
	preview_auto=false
	preview_yaw=angle
	if is_instance_valid(preview):preview.rotation.y=preview_yaw

func zoom_preview(change: float) -> void:
	preview_zoom=clampf(preview_zoom+change,6.4,10.5)
	camera.size=preview_zoom

func preview_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:preview_drag=event.index
		elif event.index==preview_drag:preview_drag=-1
	elif event is InputEventScreenDrag and event.index==preview_drag:
		set_preview_angle(preview_yaw+event.relative.x*.012)
	elif event is InputEventMouseButton and not OS.has_feature("mobile"):
		if event.button_index==MOUSE_BUTTON_LEFT:preview_mouse=event.pressed
		elif event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom_preview(-.5)
		elif event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom_preview(.5)
	elif event is InputEventMouseMotion and preview_mouse and not OS.has_feature("mobile"):
		set_preview_angle(preview_yaw+event.relative.x*.012)

func refresh_preview() -> void:
	if is_instance_valid(preview):preview.queue_free()
	preview=M.soldier(profile.characters[picked],picked>=3)
	preview.position=Vector3(0,.23,0)
	preview.scale=Vector3.ONE*1.45
	preview.rotation.y=preview_yaw
	scene_world.add_child(preview)
	preview_text.text=CREW[picked]+"\n"+ROLES[picked]
	for child in options_box.get_children():
		options_box.remove_child(child); child.queue_free()
	for i in wardrobe_tabs.size():
		wardrobe_tabs[i].add_theme_stylebox_override("normal",style(Color("#244b50") if i==wardrobe_tab else Color(0.04,.09,.13,.92),Color("#80c7bd") if i==wardrobe_tab else Color("#37505d"),1,5))
	var p=profile.characters[picked]
	if wardrobe_tab==0:
		add_option("BIOTIPO",M.BUILDS,"build",p,3)
		add_option("TOM DE PELE",M.SKINS,"skin",p,6)
		add_option("CABELO",M.HAIR,"hair",p,4)
		if picked<3:add_option("CAPACETE",M.HELMETS,"helmet",p,3)
		if picked<3 and int(p.helmet)!=2:text_label(options_box,"Retire o capacete para conferir o rosto.",13,Color("#8eafb7"))
	elif wardrobe_tab==1:
		add_option("UNIFORME",M.SUITS,"suit",p,4)
		add_option("COR DO EQUIPAMENTO",M.PALETTES,"color",p,6)
		add_option("OMBROS",M.SHOULDER,"shoulder",p,3)
		add_option("COR DO VISOR / LUZES",M.VISORS,"visor",p,6)
	else:
		add_option("MOCHILA TÁTICA",M.PACKS,"pack",p,3)
		if picked<3:
			add_option("ARMA PRINCIPAL",M.WEAPONS,"weapon",p,4)
			add_option("ACESSÓRIO DA ARMA",M.ATTACHMENTS,"attachment",p,4)
			var stats=M.STATS[int(p.weapon)]
			text_label(options_box,"%d tiros  /  %d reserva  ·  dano %d" % [stats.mag,stats.reserve,stats.damage],14,Color("#8eafb7"))
			text_label(options_box,"Acessórios e aparência são cosméticos.",13,Color("#8eafb7"))
		else:text_label(options_box,"Função de apoio · equipamento não combatente",15,Color("#8eafb7"))

func add_option(name: String, values: Array, key: String, p: Dictionary, count: int) -> void:
	text_label(options_box,name,12,Color("#81aeb4"))
	var row=HBoxContainer.new()
	options_box.add_child(row)
	button(row,"−",func(): p[key]=posmod(int(p[key])-1,count);save_profile();refresh_preview(),false,35)
	var l=text_label(row,str(values[int(p[key])]),18,Color("#dcece9"),HORIZONTAL_ALIGNMENT_CENTER)
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button(row,"+",func(): p[key]=posmod(int(p[key])+1,count);save_profile();refresh_preview(),false,35)
func show_codex() -> void:
	mode="codex"
	reset_ui()
	gradient_overlay()
	var v=layout(ui,.055,.04,.945,.96)
	text_label(v,"ARQUIVO DO UNIVERSO",32,Color("#e0edeb"))
	text_label(v,"Registros desbloqueados com a campanha",16,Color("#83b3b1"))
	var sc=ScrollContainer.new()
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	var list=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",14)
	sc.add_child(list)
	var tier=3 if profile.get("finished",false) else unlocked
	for item in CODEX:
		if item[2]>tier: continue
		text_label(list,item[0],20,Color("#8ed9d0"))
		text_label(list,item[1],19,Color("#c5d4d6"))
	for i in CREW.size():
		if i>1 and tier<1: continue
		text_label(list,CREW[i].to_upper(),19,Color("#8ed9d0"))
		text_label(list,ROLES[i],17)
	if not profile.journal.is_empty():
		text_label(list,"REGISTROS DE EXPLORAÇÃO",23,Color("#e6c17f"))
		for record in profile.journal.values():
			if record is Dictionary:
				text_label(list,str(record.get("title","Registro")).to_upper(),18,Color("#8ed9d0"))
				text_label(list,str(record.get("text","")),17)
	button(v,"VOLTAR",show_menu)
func show_settings() -> void:
	mode="settings"
	reset_ui()
	gradient_overlay()
	var p=panel(ui,.04,.09,.96,.9,Vector4.ZERO,.96)
	var v=layout(p,0,0,1,1,Vector4(20,20,-20,-20))
	text_label(v,"CONFIGURAÇÕES",30,Color("#def4ed"))
	text_label(v,"Áudio e atualização do jogo",18,Color("#a4b8bc"))
	button(v,"SOM: "+("LIGADO" if profile.sound else "DESLIGADO"),func(): profile.sound=not profile.sound; save_profile(); show_settings())
	text_label(v,"ATUALIZAÇÕES AUTOMÁTICAS  ·  ATIVADAS",17,Color("#83c3ba"))
	text_label(v,"O jogo procura novas versões ao abrir, baixa apenas o conteúdo necessário e mantém sua campanha e seus equipamentos.",17)
	var running=Updater.installed_build()
	text_label(v,"VERSÃO INSTALADA  •  "+VERSION+"  /  BUILD "+str(running),15,Color("#b6d3c9"))
	var waiting=int(Updater.best_cache().get("build",0))
	update_label=text_label(v,"Atualização baixada; reabra o jogo para aplicar." if waiting>running else "Você pode jogar mesmo sem internet.",16,Color("#b6d3c9"))
	update_button=button(v,"VERIFICAR NOVIDADES AGORA",check_for_update,true)
	update_button.disabled=is_instance_valid(manual_update) and manual_update.busy
	if FileAccess.file_exists("user://update_config.cfg"):
		button(v,"REMOVER TOKEN ANTIGO",func():
			DirAccess.remove_absolute("user://update_config.cfg")
			update_label.text="Token antigo removido. As atualizações públicas não precisam de login."
		)
	button(v,"VOLTAR",show_menu)

func legacy_update() -> void:
	# This runs only for copies of the original embedded launcher.
	if is_instance_valid(manual_update):
		return
	manual_update=Updater.new()
	add_child(manual_update)
	await manual_update.download_latest(Updater.installed_build())
	if mode=="settings" and is_instance_valid(update_button):
		update_button.disabled=false
		if int(Updater.best_cache().get("build",0))>Updater.installed_build():
			update_label.text="Atualização baixada; reabra o jogo para aplicar."

func check_for_update() -> void:
	if is_instance_valid(manual_update) and manual_update.busy:
		return
	if is_instance_valid(manual_update):
		manual_update.queue_free()
	manual_update=Updater.new()
	add_child(manual_update)
	update_button.disabled=true
	manual_update.status_changed.connect(func(message: String):
		if mode=="settings" and is_instance_valid(update_label):
			update_label.text=message
	)
	manual_update.progress_changed.connect(func(downloaded: int,total: int):
		if mode=="settings" and is_instance_valid(update_label):
			update_label.text="Baixando conteúdo... %d%%"%int(float(downloaded)*100.0/float(maxi(1,total)))
	)
	var result=await manual_update.download_latest(Updater.installed_build())
	if mode=="settings" and is_instance_valid(update_label):
		if result.state=="downloaded" or int(Updater.best_cache().get("build",0))>Updater.installed_build():
			update_label.text="Novidade baixada! Feche e reabra o jogo para aplicar sem perder seu progresso."
		if is_instance_valid(update_button):
			update_button.disabled=false


func bar(parent: Control, col: Color, max_value: float, height: float=10) -> ProgressBar:
	var b=ProgressBar.new()
	b.max_value=max_value; b.value=max_value
	b.show_percentage=false
	b.custom_minimum_size.y=height
	b.add_theme_stylebox_override("background",style(Color(.025,.055,.07,.8),Color("#324653"),1,2))
	b.add_theme_stylebox_override("fill",style(col,col,0,2))
	parent.add_child(b)
	return b

func init_hud() -> void:
	reset_ui()
	var top=panel(ui,.025,.015,.975,.195,Vector4.ZERO,.87)
	var v=layout(top,0,0,1,1,Vector4(13,8,-13,-8))
	v.add_theme_constant_override("separation",4)
	headline=text_label(v,TITLES[active_stage],21,Color("#dbeae7"))
	var row=HBoxContainer.new(); v.add_child(row)
	var lead=VBoxContainer.new();lead.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(lead)
	text_label(lead,"DARIAN   •   INTEGRIDADE",12,Color("#8eafb4"))
	hp_bar=bar(lead,Color("#69b99c"),100,10)
	armor_bar=bar(lead,Color("#6e9dce"),max_shield,7)
	button(row,"MAPA",show_map,false,44).add_theme_font_size_override("font_size",14)
	button(row,"Ⅱ",pause_game,false,44)
	objective=text_label(v,"",17,Color("#c7dfd7"))
	status=text_label(v,"",13,Color("#dbb876"))
	squad_bar=bar(v,Color("#b59c62"),100,6)
	var bottom=panel(ui,.025,.875,.975,.985,Vector4.ZERO,.88)
	var br=HBoxContainer.new()
	br.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	br.offset_left=11;br.offset_right=-11;br.offset_top=10;br.offset_bottom=-10
	bottom.add_child(br)
	var ammo_box=VBoxContainer.new()
	ammo_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	br.add_child(ammo_box)
	text_label(ammo_box,M.WEAPONS[int(actor_cfg.weapon)].to_upper(),14,Color("#a2bbbf"))
	ammo_label=text_label(ammo_box,"",30,Color("#d7eee8"))
	button(br,"RECARREGAR",reload_weapon,false,51).add_theme_font_size_override("font_size",13)
	button(br,"LÂMINA",melee,false,51).add_theme_font_size_override("font_size",15)
	var h=panel(ui,.09,.785,.91,.865,Vector4.ZERO,.63)
	hint=text_label(h,"",16,Color("#d8dfd3"),HORIZONTAL_ALIGNMENT_CENTER)
	hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint.offset_left=11;hint.offset_right=-11;hint.offset_top=7;hint.offset_bottom=-6
	var boss_panel=panel(ui,.08,.20,.92,.26,Vector4.ZERO,.9)
	var bv=layout(boss_panel,0,0,1,1,Vector4(12,4,-12,-4))
	text_label(bv,"RAINHA DO NINHO",14,Color("#e3b295"),HORIZONTAL_ALIGNMENT_CENTER)
	boss_bar=bar(bv,Color("#cb7657"),100,10)
	boss_panel.hide()
	flash_rect=ColorRect.new()
	flash_rect.color=Color(0.9,.17,.11,0)
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(flash_rect)
	touch=Touch.new()
	ui.add_child(touch)
	update_hud()

func start_stage(which: int, restore: bool = false) -> void:
	mode="loading"
	active_stage=clampi(which,0,2)
	reset_world()
	setup_light(active_stage)
	world=W.new()
	scene_world.add_child(world)
	world.build(active_stage)
	actor_cfg=profile.characters[0].duplicate()
	weapon=M.STATS[int(actor_cfg.weapon)]
	actor=M.soldier(actor_cfg)
	V.contact(actor,.74)
	var selector=TorusMesh.new()
	selector.inner_radius=.64;selector.outer_radius=.69;selector.rings=24;selector.ring_segments=8
	var player_ring=M.shape(actor,selector,Vector3(0,.055,0),M.mat(Color("#7cc9ce"),0,.45))
	player_ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	actor.position=world.start_pos
	scene_world.add_child(actor)
	max_shield=[70.,100.,85.,60.][int(actor_cfg.suit)]
	hp=100;shield=max_shield;ammo=weapon.mag;reserve=weapon.reserve
	reload_time=0;fire_cd=0;melee_cd=0;elapsed=0;flash_time=0;hits=0
	stage_progress=0;wave_active=false;wave_round=0;wave_limit=0;reinforcement_delay=-1;campaign_kills=0;squad_hp=100;queen_injured=false;blast_timer=0;charges=[]
	visited_rooms=[0];recorded_rooms=[];cleared_optional=[];side_active=false;side_room=-1;last_room=-2
	aim=Vector3(0,0,-1);mouse_fire=false
	aiming_light=SpotLight3D.new()
	aiming_light.spot_range=17
	aiming_light.spot_angle=30
	aiming_light.light_energy=1.25 if active_stage==0 else 2.4
	aiming_light.light_color=Color("#c9e1e4")
	aiming_light.shadow_enabled=false
	scene_world.add_child(aiming_light)
	aim_laser=M.box(scene_world,Vector3.ZERO,Vector3(.035,.025,5),M.mat(Color(.48,.9,.81,.55),0,1))
	var roster=[1,3,4] if active_stage==0 else [1,2,3,4]
	for i in range(roster.size()):
		var id=roster[i]
		var n=M.soldier(profile.characters[id],id>=3)
		V.contact(n,.68)
		n.position=world.nearest_open(actor.position+Vector3((i%2*2-1)*1.4,0,2.0+i*.36))
		scene_world.add_child(n)
		team.append({"node":n,"id":id,"cd":0.0,"injured":false})
	if restore:
		var cp=profile.get("checkpoint",{})
		if cp is Dictionary and int(cp.get("stage",-1))==active_stage:
			var revision=int(cp.get("map_rev",0))
			var old_progress=clampi(int(cp.get("progress",0)),0,4)
			if revision>=3:
				stage_progress=clampi(int(cp.get("progress",0)),0,world.objective_rooms.size())
				elapsed=maxf(0,float(cp.get("elapsed",0)))
				campaign_kills=maxi(0,int(cp.get("kills",0)))
			else:
				# Preserve the old objective completion in the extended route.
				var old_route=[1,2,5,8] if active_stage==2 else [1,5,7,8]
				stage_progress=0 if old_progress==0 else world.objective_rooms.find(old_route[old_progress-1])+1
			if revision>=2:
				var saved=Vector3(float(cp.get("x",world.start_pos.x)),0,float(cp.get("z",world.start_pos.z)))
				actor.position=world.nearest_open(saved)
				if cp.get("visited") is Array:visited_rooms=cp.visited.duplicate()
				if cp.get("recorded") is Array:recorded_rooms=cp.recorded.duplicate()
				if cp.get("cleared_optional") is Array:cleared_optional=cp.cleared_optional.duplicate()
				var taken=cp.get("supplies",[])
				# The order of supply caches changed: old caches respawn safely.
				if revision>=3 and taken is Array:
					for idx in taken:
						if int(idx)>=0 and int(idx)<world.resupplies.size():
							world.resupplies[int(idx)].taken=true
							world.resupplies[int(idx)].node.queue_free()
			else:
				actor.position=world.start_pos if stage_progress==0 else world.landmarks[stage_progress-1]
				for j in range(stage_progress):
					if world.objective_rooms[j] not in visited_rooms:visited_rooms.append(world.objective_rooms[j])
			for i in team.size():
				team[i].node.position=world.nearest_open(actor.position+Vector3((i%2*2-1)*1.3,0,1.9+i*.3))
			hp=100;shield=max_shield;reserve=maxi(int(cp.get("reserve",reserve)),weapon.mag*3)
	init_hud()
	mode="play"
	track_camera(actor.position,1,true)
	save_checkpoint()
	var begin=["COMUNICADOR · Alerta de tempestade de deterioração. Retornem à instalação imediatamente.","GALEN · A colônia Arken está ameaçada. Desçam até o ninho e eliminem a origem dos ataques.","TOREN · Sensores detectaram a estrutura. Não há sinal de socorro. Mantenham a formação."][active_stage]
	hint.text=begin
func save_checkpoint() -> void:
	if not is_instance_valid(actor) or not is_instance_valid(world):return
	var used: Array=[]
	for i in world.resupplies.size():
		if world.resupplies[i].taken:used.append(i)
	profile.checkpoint={"stage":active_stage,"progress":stage_progress,"x":actor.position.x,"z":actor.position.z,"reserve":reserve,"map_rev":3,"elapsed":elapsed,"kills":campaign_kills,"visited":visited_rooms.duplicate(),"recorded":recorded_rooms.duplicate(),"cleared_optional":cleared_optional.duplicate(),"supplies":used}
	save_profile()

func target_point() -> Vector3:
	if stage_progress<world.landmarks.size():
		return world.landmarks[stage_progress]
	return world.exit_pos

func update_exploration() -> void:
	var id=world.room_at(actor.position)
	if id<0:return
	if id!=last_room:
		last_room=id
		if id not in visited_rooms:
			visited_rooms.append(id)
			hint.text="SETOR DESCOBERTO  ·  "+world.room_name(id)
			save_checkpoint()
	var room=world.rooms[id]
	if not wave_active and not side_active and id in world.optional_rooms and id not in cleared_optional and actor.position.distance_to(world.room_position(id))<4.0:
		side_active=true;side_room=id
		wave_round=1;wave_limit=2 if id%3==0 else 1;reinforcement_delay=-1
		spawn_group(world.room_position(id),id,5+id%3,true)
		hint.text="AMEAÇA SECUNDÁRIA  ·  "+world.room_name(id)
	if id in world.optional_rooms and id not in recorded_rooms and room.has("terminal") and actor.position.distance_to(room.terminal)<2.0:
		recorded_rooms.append(id)
		profile.journal["%d:%d"%[active_stage,id]]={"title":room.name,"text":room.log}
		hint.text="REGISTRO RECUPERADO  ·  "+str(room.name)+" — Consulte o Arquivo do Universo."
		save_checkpoint()

func show_map() -> void:
	if mode!="play":return
	mode="map"
	touch.reset();mouse_fire=false
	map_panel=panel(ui,.035,.055,.965,.945,Vector4.ZERO,.98)
	map_panel.mouse_filter=Control.MOUSE_FILTER_STOP
	var header=layout(map_panel,.045,.030,.955,.18)
	text_label(header,"MAPA TÁTICO",27,Color("#dfeee8"))
	text_label(header,"%s  •  %d/%d setores visitados"%[TITLES[active_stage],visited_rooms.size(),world.rooms.size()],14)
	var map=MapView.new()
	map.anchor_left=.04;map.anchor_top=.18;map.anchor_right=.96;map.anchor_bottom=.73
	map_panel.add_child(map)
	map.configure(world,visited_rooms,actor.position,target_point())
	var footer=layout(map_panel,.045,.745,.955,.98)
	text_label(footer,"LOCAL: "+world.room_name(world.room_at(actor.position)),18,Color("#a2d8cf"))
	text_label(footer,"DESTINO: "+world.room_name(world.room_at(target_point())),17,Color("#e1bc72"))
	text_label(footer,"● Você    ◯ Objetivo    ? Área não visitada
Linha turquesa: caminho recomendado",13,Color("#adc1c7"))
	button(footer,"VOLTAR À MISSÃO",func():
		mode="play";map_panel.queue_free()
	,true,50)

func objective_text() -> String:
	if active_stage==1 and queen_injured and charges.size()<2: return "Neris ferida! Instale as duas cargas (%d/2)"%charges.size()
	if active_stage==1 and charges.size()==2 and blast_timer>0: return "Afaste-se! Cargas prestes a detonar"
	if stage_progress>=world.objective_rooms.size():return "Setor seguro · alcance a extração"
	var name=world.room_name(world.objective_rooms[stage_progress])
	return ["Escoltar · ","Eliminar · ","Investigar · "][active_stage]+name
func update_hud() -> void:
	if not is_instance_valid(objective):return
	hp_bar.value=hp;armor_bar.value=shield
	squad_bar.value=squad_hp
	ammo_label.text="%02d  /  %03d" %[ammo,reserve] if reload_time<=0 else "RECARREGANDO"
	var total=world.objective_rooms.size()
	objective.text="%d/%d  ·  "%[mini(stage_progress+1,total),total]+objective_text()
	var remaining=int(actor.position.distance_to(target_point())) if is_instance_valid(actor) else 0
	var clock="%02d:%02d"%[int(elapsed)/60,int(elapsed)%60]
	if wave_active or side_active:
		status.text="ONDA %d/%d · %d AMEAÇAS · EQUIPE %d%% · %s"%[wave_round,wave_limit,enemies.size(),int(squad_hp),clock]
	else:status.text="%s · %d/%d setores · %s"%[world.room_name(world.room_at(actor.position)),visited_rooms.size(),world.rooms.size(),clock]
	if active_stage==1:
		boss_bar.get_parent().get_parent().hide()
		for e in enemies:
			if int(e.kind)==3:
				boss_bar.get_parent().get_parent().show()
				boss_bar.value=100*float(e.hp)/float(e.max_hp)
	flash_rect.color.a=flash_time*.5
func _unhandled_input(event: InputEvent) -> void:
	if mode!="play" or not is_instance_valid(touch):return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x<get_viewport().get_visible_rect().size.x*.5 and touch.move_id<0:
				touch.move_id=event.index;touch.move_origin=event.position
			elif event.position.x>=get_viewport().get_visible_rect().size.x*.5 and touch.aim_id<0:
				touch.aim_id=event.index;touch.aim_origin=event.position
				var d=event.position-camera.unproject_position(actor.position+Vector3(0,.7,0))
				if d.length()>14:
					aim=Vector3(d.x,0,d.y*1.08).normalized()
				fire_weapon()
		else:
			if event.index==touch.move_id:
				touch.move_id=-1;touch.move_vector=Vector2.ZERO
			if event.index==touch.aim_id:
				touch.aim_id=-1;touch.aim_vector=Vector2.ZERO
		touch.queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index==touch.move_id:
			touch.move_vector=((event.position-touch.move_origin)/64).limit_length(1)
		if event.index==touch.aim_id:
			touch.aim_vector=((event.position-touch.aim_origin)/59).limit_length(1)
			var d=touch.aim_vector
			if d.length()>.15: aim=Vector3(d.x,0,d.y*1.08).normalized()
		touch.queue_redraw()
	elif event is InputEventMouseMotion:
		mouse_pos=event.position
	elif event is InputEventMouseButton and not OS.has_feature("mobile"):
		if event.button_index==MOUSE_BUTTON_LEFT:
			mouse_fire=event.pressed
			mouse_pos=event.position
		elif event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			melee()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_R:reload_weapon()
		if event.keycode==KEY_SPACE:melee()
		if event.keycode==KEY_ESCAPE:pause_game()
		if event.keycode==KEY_M:show_map()
func _process(delta: float) -> void:
	if mode=="wardrobe":
		if preview_auto:set_preview_angle(preview_yaw+delta*.6);preview_auto=true
		return
	if mode in ["menu","codex","settings"]:
		if is_instance_valid(preview): preview.rotation.y+=delta*.30
		return
	if mode=="interlude":
		if is_instance_valid(preview):preview.rotation.y+=delta*.17
		return
	if mode!="play":return
	delta=minf(delta,.05)
	elapsed+=delta
	fire_cd=maxf(0,fire_cd-delta);melee_cd=maxf(0,melee_cd-delta)
	flash_time=maxf(0,flash_time-delta*2)
	if reload_time>0:
		reload_time-=delta
		if reload_time<=0:
			var amount=mini(weapon.mag-ammo,reserve)
			ammo+=amount;reserve-=amount
	# WASD / arrows on desktop, dynamic left joystick on phones.
	var d=touch.move_vector
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):d.y-=1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):d.y+=1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):d.x-=1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):d.x+=1
	var movement=Vector3(d.x,0,d.y).limit_length(1)
	var speed=[5.8,5.0,5.4,6.5][int(actor_cfg.suit)]
	var pos=actor.position
	actor.position=world.move_pos(pos,pos+movement*speed*delta)
	if mouse_fire:
		var ray_origin=camera.project_ray_origin(mouse_pos)
		var ray_normal=camera.project_ray_normal(mouse_pos)
		if absf(ray_normal.y)>.001:
			var target=ray_origin+ray_normal*(-ray_origin.y/ray_normal.y)
			var diff=target-actor.position
			diff.y=0
			if diff.length()>.2:aim=diff.normalized()
	elif touch.aim_id<0 and movement.length()>.15:
		aim=movement.normalized()
	actor.rotation.y=atan2(-aim.x,-aim.z)
	animate_walk(actor,elapsed,movement.length())
	if touch.aim_id>=0 or mouse_fire or Input.is_physical_key_pressed(KEY_F):
		fire_weapon()
	aiming_light.position=actor.position+Vector3(0,1.65,0)
	aiming_light.look_at(aiming_light.position+aim*6+Vector3(0,-1.05,0),Vector3.UP)
	aim_laser.position=actor.position+aim*2.6+Vector3(0,.08,0)
	aim_laser.rotation.y=atan2(aim.x,aim.z)
	aim_laser.visible=touch.aim_id>=0 or mouse_fire
	track_camera(actor.position,delta)
	world.tick(actor.position,target_point(),delta)
	update_exploration()
	update_team(delta)
	update_enemies(delta)
	update_effects(delta)
	update_mission(delta)
	if mode=="play":
		update_hud()
		if hp<=0 or squad_hp<=0: mission_failed()
func animate_walk(n: Node3D,t: float,m: float) -> void:
	var body=n.get_node_or_null("Body")
	if not is_instance_valid(body):return
	var left=body.get_node_or_null("LegL")
	var right=body.get_node_or_null("LegR")
	if left and right:
		left.rotation.x=sin(t*12)*.64*m
		right.rotation.x=-sin(t*12)*.64*m
		body.position.y=absf(sin(t*12))*.05*m
func reload_weapon() -> void:
	if mode=="play" and reload_time<=0 and ammo<weapon.mag and reserve>0:
		reload_time=weapon.reload
		play_sound("reload")
func fire_weapon() -> void:
	if mode!="play" or fire_cd>0 or reload_time>0:return
	if ammo<=0:
		reload_weapon()
		if reserve==0: hint.text="Sem munição. Use a lâmina térmica ou recolha suprimentos."
		return
	ammo-=1;fire_cd=weapon.delay
	play_sound("shot")
	for i in range(int(weapon.pellets)):
		var dir=aim.rotated(Vector3.UP,rng.randf_range(-weapon.spread,weapon.spread))
		shoot(actor.position+Vector3(0,1.12,0)+aim*.72,dir,float(weapon.range),float(weapon.damage),false)
	muzzle_flash(actor.position+aim*1.15+Vector3(0,1.2,0))
func shoot(origin: Vector3, dir: Vector3, reach: float, damage: float, ally: bool) -> void:
	var chosen: Dictionary={}
	var nearest=world.shot_limit(origin,dir,reach)
	for e in enemies:
		if not is_instance_valid(e.node) or e.hp<=0:continue
		var offset=e.node.position-origin
		offset.y=0
		var along=offset.dot(dir)
		if along<0 or along>nearest:continue
		var radius=4.1 if e.kind==3 else (.63 if e.kind==0 else .78)
		if (offset-dir*along).length()<radius:
			chosen=e;nearest=along
	var end=origin+dir*maxf(nearest,.04)
	var beam=M.limb(scene_world,origin,end,.028 if ally else .045,M.mat(Color("#f4c477") if not ally else Color("#83d6ce"),0,2.0))
	effects.append({"node":beam,"time":.085})
	if not chosen.is_empty():
		damage_enemy(chosen,damage)
		sparks(end)
func damage_enemy(e: Dictionary, damage: float) -> void:
	if e.kind==3 and not queen_injured:damage*=.54
	if e.kind==3 and queen_injured and charges.size()<2:damage*=.12
	if e.kind==3 and charges.size()==2 and blast_timer>0:damage*=.35
	e.hp-=damage
	if e.kind==3 and (not queen_injured or charges.size()<2 or blast_timer>0):e.hp=maxf(26,e.hp)
	if e.kind==3 and e.hp<=e.max_hp*.55 and not queen_injured:
		queen_injured=true
		for t in team:
			if t.id==3:t.injured=true
		hint.text="Neris: minhas pernas!  ·  Brek: Precisamos das cargas. Eu distraio a rainha!"
		create_charges()
	if e.hp<=0:
		hits+=1;campaign_kills+=1
		sparks(e.node.position+Vector3(0,.55,0),Color("#b97256"))
		e.node.hide();e.node.queue_free()
		e["dead"]=true
func melee() -> void:
	if mode!="play" or melee_cd>0:return
	melee_cd=.88
	play_sound("blade")
	for e in enemies:
		if e.hp>0 and actor.position.distance_to(e.node.position)<(3.6 if e.kind==3 else 2.35) and world.line_clear(actor.position,e.node.position,.1):
			damage_enemy(e,46)
	var mesh=TorusMesh.new()
	mesh.inner_radius=1.4;mesh.outer_radius=1.62
	var fx=M.shape(scene_world,mesh,actor.position+Vector3(0,.9,0),M.mat(Color("#f5aa55"),0,1.4))
	effects.append({"node":fx,"time":.18})
func muzzle_flash(at: Vector3) -> void:
	var fx=M.ellipsoid(scene_world,at,Vector3(.19,.20,.33),M.mat(Color("#fff1c4"),0,2.8),8)
	effects.append({"node":fx,"time":.065,"expand":1.8})
	var halo=M.ellipsoid(scene_world,at,Vector3(.33,.30,.48),M.mat(Color(1.0,.52,.15,.32),0,1.3),8)
	effects.append({"node":halo,"time":.05,"expand":3.0})
	var l=OmniLight3D.new();l.position=at;l.light_color=Color("#ffe0ac");l.light_energy=2.3;l.omni_range=4
	scene_world.add_child(l);effects.append({"node":l,"time":.06})
func sparks(at: Vector3,col: Color=Color("#ffbb76")) -> void:
	for i in range(4):
		var vel=Vector3(rng.randf_range(-2.7,2.7),rng.randf_range(.55,3.4),rng.randf_range(-2.7,2.7))
		var fx=M.limb(scene_world,at,at+vel.normalized()*.21,.033,M.mat(col,0,1.45))
		effects.append({"node":fx,"time":rng.randf_range(.12,.27),"velocity":vel})

func update_effects(delta: float) -> void:
	for i in range(effects.size()-1,-1,-1):
		effects[i].time-=delta
		if effects[i].time>0 and is_instance_valid(effects[i].node):
			var fx=effects[i]
			if fx.has("velocity"):
				fx.node.position+=fx.velocity*delta
				fx.velocity.y-=delta*9.0
			if fx.has("expand"):
				fx.node.scale*=1.0+float(fx.expand)*delta
		if effects[i].time<=0:
			if is_instance_valid(effects[i].node):effects[i].node.queue_free()
			effects.remove_at(i)
func update_team(delta: float) -> void:
	for i in team.size():
		var t=team[i]
		var n:Node3D=t.node
		if t.injured:
			n.rotation.z=PI/2
			continue
		var desired=actor.position+Vector3((i%2*2-1)*(1.6+.4*int(i/2)),0,2.4+i*.45)
		if not world.line_clear(actor.position,desired,.35):desired=actor.position
		var dst=world.navigate(n.position,desired,.35)
		var diff=dst-n.position
		diff.y=0
		if diff.length()>.65:
			var v=diff.normalized()
			n.position=world.move_pos(n.position,n.position+v*minf(6.4*delta,diff.length()))
			n.rotation.y=atan2(-v.x,-v.z)
			animate_walk(n,elapsed+i*.6,1)
		else:animate_walk(n,elapsed,0)
		t.cd=maxf(0,float(t.cd)-delta)
		if t.id<=2 and t.cd<=0 and (wave_active or side_active):
			var enemy:Dictionary={}
			var dis=12.0
			for e in enemies:
				if e.hp>0 and n.position.distance_to(e.node.position)<dis and world.line_clear(n.position,e.node.position,.1):
					dis=n.position.distance_to(e.node.position);enemy=e
			if not enemy.is_empty():
				var dir=(enemy.node.position-n.position).normalized()
				n.rotation.y=atan2(-dir.x,-dir.z)
				var ally_weapon=M.STATS[int(profile.characters[t.id].weapon)]
				shoot(n.position+Vector3(0,1.12,0),dir,float(ally_weapon.range),float(ally_weapon.damage)*(.4 if enemy.kind!=3 else .25),true)
				t.cd=maxf(.24,float(ally_weapon.delay)*2.6)+rng.randf_range(0,.16)
func spawn_enemy(kind: int,position_at: Vector3, elite: bool=false) -> void:
	var n=M.alien(kind)
	V.contact(n,.83 if kind!=3 else .88)
	n.position=world.nearest_open(position_at,1.45 if kind==3 else .55)
	scene_world.add_child(n)
	var h=[48.,68.,130.,860.,96.][kind]
	if elite and kind!=3:
		n.scale*=1.18
		h*=1.7
		var mark=M.ellipsoid(n,Vector3(0,.9,0),Vector3(.23,.11,.23),M.mat(Color("#ed784b"),.2,.7),10)
		mark.name="EliteMarker"
	enemies.append({"node":n,"kind":kind,"hp":h,"max_hp":h,"cd":rng.randf_range(.6,1.5),"phase":rng.randf_range(0,TAU),"dead":false,"elite":elite})

func spawn_group(point: Vector3,room_id: int,count: int,secondary: bool=false) -> void:
	var angle_offset=rng.randf_range(0,TAU)
	for i in range(count):
		var a=i*TAU/maxi(count,1)+angle_offset
		var radius=5.6+float(i%3)*1.6
		var p=point+Vector3(cos(a)*radius,0,sin(a)*radius)
		if world.room_at(p)!=room_id:p=point+Vector3(cos(a)*4.2,0,sin(a)*4.2)
		var kind=0 if active_stage==0 else (1 if active_stage==1 and (i%3!=0 or stage_progress<2) else (2 if active_stage==1 else 4))
		var elite=not secondary and wave_round>1 and i%5==0
		spawn_enemy(kind,p,elite)

func spawn_round() -> void:
	reinforcement_delay=-1
	var room_id=side_room if side_active else int(world.objective_rooms[stage_progress])
	var point=world.room_position(room_id)
	if not side_active and active_stage==1 and stage_progress==world.objective_rooms.size()-1 and wave_round==wave_limit:
		spawn_enemy(3,world.exit_pos)
		spawn_group(point,room_id,6)
		hint.text="RAINHA · Vigie as mandíbulas e as investidas. Proteja Neris."
		return
	var count=6+int(stage_progress/3)+wave_round*2
	if side_active:count=5+room_id%3+wave_round
	spawn_group(point,room_id,count,side_active)
	hint.text=("REFORÇOS · " if wave_round>1 else "CONTATO · ")+world.room_name(room_id)+" • onda %d/%d"%[wave_round,wave_limit]

func spawn_wave() -> void:
	wave_active=true
	wave_round=1
	wave_limit=3 if stage_progress<2 else 4
	spawn_round()

func reward_group(final_group: bool=false) -> void:
	# Combat attrition remains significant; supplies keep long missions viable.
	reserve=mini(weapon.reserve*2,reserve+int(weapon.mag*(1.8 if final_group else 1.25)))
	shield=minf(max_shield,shield+(25 if final_group else 12))
	hp=minf(100,hp+(15 if final_group else 5))
	squad_hp=minf(100,squad_hp+(18 if final_group else 7))
func update_enemies(delta: float) -> void:
	for i in range(enemies.size()-1,-1,-1):
		var e=enemies[i]
		if e.dead or e.hp<=0:
			enemies.remove_at(i);continue
		var n:Node3D=e.node
		var kind=int(e.kind)
		var focus=actor.position
		var civilian=false
		if kind!=3 and int(e.phase*10)%3==0 and not team.is_empty():
			var ally=team[int(e.phase*100)%team.size()]
			if not ally.injured and ally.id>=3:
				focus=ally.node.position;civilian=true
		var direct=focus-n.position
		direct.y=0
		var dist=direct.length()
		var waypoint=world.navigate(n.position,focus,.55 if kind!=3 else 1.45)
		var diff=waypoint-n.position
		diff.y=0
		var dir=diff.normalized()
		var speed=[4.0,3.5,2.9,2.0,4.05][kind]*(1.1 if e.get("elite",false) else 1.0)
		if kind!=3:
			# Keep packs from stacking in one spot; they surround the squad.
			var separation=Vector3.ZERO
			for other in enemies:
				if other==e or other.dead or other.kind==3:continue
				var apart=n.position-other.node.position
				apart.y=0
				var gap=apart.length()
				if gap>.01 and gap<1.4:separation+=apart.normalized()*(1.4-gap)
			if separation.length()>.01:dir=(dir+separation.limit_length(.65)).normalized()
		var reach=5.2 if kind==3 else 1.15
		if kind==3 and sin(elapsed*1.5)>.72:speed=5.7
		if dist>reach:
			var moved=world.move_pos(n.position,n.position+dir*minf(speed*delta,diff.length()),.55 if kind!=3 else 1.45)
			if kind!=3 or world.room_at(moved)==world.objective_rooms[-1]:n.position=moved
		n.rotation.y=atan2(-dir.x,-dir.z)
		var body=n.get_node_or_null("Body")
		if kind==0:
			body.position.y=.38+sin(elapsed*7+e.phase)*.21
			for name in ["WingL","WingR"]:
				var wing=body.get_node_or_null(name)
				if wing:wing.rotation.z=sin(elapsed*25)*(1 if name=="WingL" else -1)*.62
		else:body.position.y=sin(elapsed*10+e.phase)*.06
		e.cd=maxf(0,float(e.cd)-delta)
		if dist<reach+.35 and e.cd<=0 and world.line_clear(n.position,focus,.1):
			var damage=[8,10,17,33,13][kind]*(1.20 if e.get("elite",false) else 1.0)
			if civilian: squad_hp=maxf(0,squad_hp-damage*.60)
			else: hurt(damage)
			e.cd=1.15 if kind!=3 else 1.8
func hurt(amount: float) -> void:
	var absorbed=minf(shield,amount*.77)
	shield-=absorbed
	hp=maxf(0,hp-(amount-absorbed))
	flash_time=.38
	play_sound("hit")
func create_charges() -> void:
	var p=world.exit_pos+Vector3(0,0,4)
	for pos in [p+Vector3(-6.0,0,-2),p+Vector3(6.0,0,-4)]:
		var n=Node3D.new()
		scene_world.add_child(n);n.position=pos
		M.box(n,Vector3(0,.2,0),Vector3(.7,.4,.7),M.mat(Color("#b17d47"),.35))
		M.box(n,Vector3(0,.45,0),Vector3(.13,.12,.13),M.mat(Color("#efbf63"),0,2))
		charge_nodes.append(n)
func update_mission(delta: float) -> void:
	for s in world.resupplies:
		if not s.taken and actor.position.distance_to(s.position)<1.2:
			s.taken=true;s.node.queue_free()
			reserve+=int(weapon.mag*2.4);hp=minf(100,hp+18);shield=minf(max_shield,shield+25);squad_hp=minf(100,squad_hp+10)
			hint.text="Suprimentos recuperados: munição, reparo e suporte médico."
			save_checkpoint()
	if queen_injured:
		for i in charge_nodes.size():
			if i not in charges and is_instance_valid(charge_nodes[i]) and actor.position.distance_to(charge_nodes[i].position)<1.8:
				charges.append(i);charge_nodes[i].hide()
				hint.text="Carga armada (%d/2)"%charges.size()
				if charges.size()==2:blast_timer=2.5
		if blast_timer>0:
			blast_timer-=delta
			if blast_timer<=0:
				hint.text="Cargas detonadas. Finalize a rainha!"
				for e in enemies:
					if e.kind==3:
						damage_enemy(e,230)
						sparks(e.node.position+Vector3(0,2,0),Color("#ffb36c"))
						muzzle_flash(e.node.position+Vector3(0,2,0))
				play_sound("blast")
	var total=world.objective_rooms.size()
	if (side_active or wave_active) and enemies.is_empty():
		if wave_round<wave_limit:
			if reinforcement_delay<0:
				reward_group()
				reinforcement_delay=4.5 if side_active else 6.5
				hint.text="REFORÇOS A CAMINHO · Recarregue e proteja a equipe."
			else:
				reinforcement_delay-=delta
				if reinforcement_delay<=0:
					wave_round+=1
					spawn_round()
			return
		reward_group(true)
		reinforcement_delay=-1
		if side_active:
			side_active=false
			if side_room not in cleared_optional:cleared_optional.append(side_room)
			hint.text="Área secundária segura · suprimentos recuperados."
			save_checkpoint()
		else:
			wave_active=false
			stage_progress+=1
			save_checkpoint()
			hint.text="Setor seguro · reagrupe-se e siga para o próximo sinal." if stage_progress<total else "Setor seguro · avance até a extração."
	if stage_progress<total and not wave_active and not side_active and actor.position.distance_to(target_point())<5.4 and world.room_at(actor.position)==world.objective_rooms[stage_progress]:
		spawn_wave()
	if stage_progress>=total and not wave_active and not side_active and actor.position.distance_to(world.exit_pos)<5:
		finish_stage()
func finish_stage() -> void:
	if active_stage>=2:
		profile.finished=true;profile.checkpoint={};save_profile();show_end()
	else:
		unlocked=maxi(unlocked,active_stage+1)
		profile.checkpoint={"stage":active_stage+1,"progress":0,"z":5,"reserve":M.STATS[int(profile.characters[0].weapon)].reserve}
		save_profile()
		show_interlude(active_stage+1)
func pause_game() -> void:
	if mode!="play":return
	save_checkpoint()
	mode="pause"
	touch.reset();mouse_fire=false
	pause_panel=panel(ui,.06,.25,.94,.74,Vector4.ZERO,.97)
	pause_panel.mouse_filter=Control.MOUSE_FILTER_STOP
	var v=layout(pause_panel,0,0,1,1,Vector4(20,20,-20,-20))
	text_label(v,"MISSÃO PAUSADA",30,Color("#d9eee8"))
	button(v,"CONTINUAR",func():mode="play";pause_panel.queue_free(),true)
	button(v,"REINICIAR CHECKPOINT",func():start_stage(active_stage,true))
	button(v,"MENU PRINCIPAL",show_menu)
	text_label(v,"Celular: arraste à esquerda para andar; toque e arraste à direita para mirar e disparar. PC: WASD, mouse, R e Espaço.",17)
func mission_failed() -> void:
	mode="failed"
	mouse_fire=false
	touch.reset()
	var p=panel(ui,.045,.30,.955,.75,Vector4.ZERO,.98)
	p.mouse_filter=Control.MOUSE_FILTER_STOP
	var v=layout(p,0,0,1,1,Vector4(18,20,-18,-20))
	text_label(v,"MISSÃO INTERROMPIDA",29,Color("#e4a589"))
	text_label(v,"A equipe não conseguiu prosseguir. O último ponto de controle foi preservado.",19)
	button(v,"TENTAR NOVAMENTE",func():start_stage(active_stage,true),true)
	button(v,"MENU PRINCIPAL",show_menu)
func continue_campaign() -> void:
	var cp=profile.get("checkpoint",{})
	if cp.get("story_pending",false):
		show_interlude(int(cp.get("stage",0)),true)
	else:
		start_stage(int(cp.get("stage",0)),true)

func show_interlude(which: int,resume: bool=false) -> void:
	next_stage=clampi(which,0,2)
	cut_pages=Story.PAGES[next_stage]
	cut_index=clampi(int(profile.checkpoint.get("story_page",0)),0,cut_pages.size()-1) if resume else 0
	profile.checkpoint={"stage":next_stage,"progress":0,"story_pending":true,"story_page":cut_index,"reserve":M.STATS[int(profile.characters[0].weapon)].reserve}
	save_profile()
	mode="interlude"
	reset_world()
	show_cut_page()

func story_background() -> void:
	var bg=ColorRect.new()
	bg.color=Color("#08151d");bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(bg)

func story_art(key: String,top: float=.18,bottom: float=.555) -> TextureRect:
	var art=TextureRect.new()
	art.texture=load("res://assets/story/%s.jpg"%key)
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.anchor_left=.025;art.anchor_right=.975;art.anchor_top=top;art.anchor_bottom=bottom
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(art)
	return art

func show_cut_page() -> void:
	mode="interlude"
	reset_ui()
	story_background()
	profile.checkpoint.story_page=cut_index
	save_profile()
	var page=cut_pages[cut_index]
	var top=layout(ui,.055,.035,.945,.17)
	text_label(top,"LIVRO I   /   CAPÍTULO %02d   /   %02d DE %02d"%[next_stage+1,cut_index+1,cut_pages.size()],14,Color("#79c7c2"))
	text_label(top,page[0],28,Color("#e5f0e9"))
	story_art(page[2])
	var caption=layout(ui,.055,.555,.945,.595)
	text_label(caption,page[3],13,Color("#b1c4c6"),HORIZONTAL_ALIGNMENT_CENTER)
	var card=panel(ui,.038,.60,.962,.98,Vector4.ZERO,.96)
	var v=layout(card,0,0,1,1,Vector4(16,12,-16,-12))
	v.add_theme_constant_override("separation",9)
	var sc=ScrollContainer.new()
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	var narrative=VBoxContainer.new()
	narrative.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	sc.add_child(narrative)
	text_label(narrative,page[1],20,Color("#d9e6e2"))
	var row=HBoxContainer.new()
	v.add_child(row)
	if cut_index>0:button(row,"‹",func():cut_index-=1;show_cut_page(),false,47)
	var skip=button(row,"PULAR",func():start_stage(next_stage),false,47)
	skip.add_theme_font_size_override("font_size",15)
	var more=button(row,"ENTRAR NA MISSÃO" if cut_index==cut_pages.size()-1 else "CONTINUAR  ›",func():
		cut_index+=1
		if cut_index>=cut_pages.size():start_stage(next_stage)
		else:show_cut_page()
	,true,47)
	more.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	more.add_theme_font_size_override("font_size",16)
	if cut_index==0:
		button(v,"MENU PRINCIPAL",show_menu,false,39).add_theme_font_size_override("font_size",14)

func show_end() -> void:
	mode="end"
	reset_world()
	reset_ui()
	story_background()
	var top=layout(ui,.055,.045,.945,.18)
	text_label(top,"LIVRO I  ·  REGISTRO FINAL",15,Color("#7fc8c3"))
	text_label(top,"O SILÊNCIO DA ARCA",30,Color("#e1eee8"))
	story_art("ark",.17,.51)
	var p=panel(ui,.042,.53,.958,.97,Vector4.ZERO,.96)
	var v=layout(p,0,0,1,1,Vector4(18,16,-18,-16))
	var sc=ScrollContainer.new()
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	var prose=VBoxContainer.new();prose.size_flags_horizontal=Control.SIZE_EXPAND_FILL;sc.add_child(prose)
	text_label(prose,"A equipe atravessa os compartimentos infestados até uma câmara isolada. Ali encontra uma unidade de androide original, obsoleta e extremamente deteriorada. Sua tecnologia é diferente de tudo o que os Eryndorianos conhecem.",19)
	text_label(prose,"Nenhuma resposta explica a origem da nave, a interferência ou o motivo de a unidade estar ali. O registro da descoberta encerra este primeiro arco — a exploração efetiva e suas consequências pertencem ao Livro II.",19,Color("#c3d2ce"))
	text_label(v,"CAMPANHA CONCLUÍDA  ·  REGISTROS DESBLOQUEADOS",13,Color("#dfb978"))
	button(v,"ARQUIVO DO UNIVERSO",show_codex,true,50)
	button(v,"MENU PRINCIPAL",show_menu,false,46)

func create_sounds() -> void:
	var specs={"shot":[.12,105.,.65],"reload":[.19,560.,.18],"blade":[.24,300.,.20],"hit":[.13,70.,.55],"blast":[.52,48.,.75]}
	for key in specs:
		var s=specs[key]
		var stream=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=22050
		var samples=PackedByteArray()
		var count=int(float(s[0])*22050)
		samples.resize(count*2)
		for i in count:
			var t=float(i)/22050
			var env=pow(1-float(i)/count,3)
			var freq=float(s[1])
			var value=(sin(TAU*(freq*t-freq*.7*t*t))*.32+rng.randf_range(-1,1)*float(s[2]))*env
			samples.encode_s16(i*2,int(clampf(value,-1,1)*24500))
		stream.data=samples
		sound_cache[key]=stream
func play_sound(which: String) -> void:
	if profile.get("sound",true) and sound_cache.has(which):
		audio.stream=sound_cache[which];audio.play()
func run_smoke() -> void:
	# Headless integration: every mandatory encounter and each group's transition.
	var ok=true
	show_wardrobe()
	profile.characters[0].weapon=1
	profile.characters[0].skin=4
	profile.characters[0].attachment=3
	set_preview_angle(1.0);zoom_preview(-.5)
	refresh_preview()
	if not is_instance_valid(preview) or absf(preview.rotation.y-1.0)>.01 or camera.size>=7.7:ok=false
	save_profile()
	load_profile()
	if int(profile.characters[0].weapon)!=1 or int(profile.characters[0].skin)!=4 or int(profile.characters[0].attachment)!=3:ok=false
	profile.characters[0].weapon=0
	for i in range(3):
		start_stage(i)
		await get_tree().process_frame
		var total=world.landmarks.size()
		if not is_instance_valid(actor) or total!=12:ok=false
		var groups=0;var foe_count=0
		for j in range(total):
			actor.position=target_point()
			update_mission(.01)
			if not wave_active or enemies.is_empty():ok=false;break
			var rounds=wave_limit
			for r in range(rounds):
				if enemies.is_empty() or wave_round!=r+1:ok=false;break
				groups+=1;foe_count+=enemies.size()
				if j==0 and r==0:
					aim=(enemies[0].node.position-actor.position).normalized()
					var old_ammo=ammo
					fire_weapon()
					if ammo!=old_ammo-1:ok=false
					reload_weapon()
					if reload_time<=0:ok=false
					reload_time=0
				for e in enemies:
					if e.kind!=3 and not e.dead:damage_enemy(e,10000)
					elif e.kind==3:
						damage_enemy(e,1000)
						if not queen_injured:ok=false
						for n in charge_nodes:
							actor.position=n.position
							update_mission(.01)
						if charges.size()!=2:ok=false
						update_mission(3.0)
						if not e.dead:damage_enemy(e,10000)
				update_enemies(.01)
				if j==total-1 and r==rounds-1:actor.position=world.exit_pos
				update_mission(.01)
				if r<rounds-1:
					update_mission(7.0)
				await get_tree().process_frame
			if j<total-1 and stage_progress!=j+1:ok=false
		if i<2 and mode!="interlude":ok=false
		if i==2 and mode!="end":ok=false
		print("ERYNDOR_STAGE_",i+1,": ",mode," / ",groups," enemy groups / ",foe_count," foes")
		show_menu()
		await get_tree().process_frame
	if not profile.get("finished",false):ok=false
	var kit=profile.characters.duplicate(true)
	restart_campaign()
	if unlocked!=0 or profile.finished or profile.characters!=kit or mode!="interlude" or profile.campaign_backup.is_empty():ok=false
	restore_campaign()
	if not profile.finished or unlocked!=2 or profile.characters!=kit:ok=false
	show_codex()
	show_settings()
	start_stage(0)
	pause_game()
	if mode!="pause":ok=false
	start_stage(0,true)
	if mode!="play":ok=false
	show_menu()
	await get_tree().process_frame
	print("ERYNDOR_SMOKE: "+("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)
