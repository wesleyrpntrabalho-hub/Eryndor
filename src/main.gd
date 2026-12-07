extends Node3D
const M = preload("res://src/model.gd")
const W = preload("res://src/world.gd")
const Touch = preload("res://src/touch_overlay.gd")
const V = preload("res://src/visuals.gd")
const Updater = preload("res://src/update_service.gd")
const MapView = preload("res://src/map_view.gd")
const Story = preload("res://src/story.gd")
const VERSION = "1.3.1"
const Squad = preload("res://src/squad_tactics.gd")
const Tactics = preload("res://src/enemy_tactics.gd")
const UI = preload("res://src/interface.gd")
const BattleFX = preload("res://src/combat_fx.gd")
const BattleAudio = preload("res://src/combat_audio.gd")
const FieldStory = preload("res://src/field_story.gd")
const Pose = preload("res://src/pose.gd")
const Combat = preload("res://src/combat_math.gd")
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
var directional_input=false
var aim_distance=14.0
var mouse_seen=false
var aim_target: Dictionary={}
var recoil=0.0
var movement_amount=0.0
var formation_heading=Vector3(0,0,-1)
var squad_order=0
var hold_position=Vector3.ZERO
var squad_label: Label
var order_button: Button
var team_button: Button
var command_panel: Control
var command_shade: ColorRect
var squad_events: Array[String]=[]
var assist_button: Button
var combat_radio_cd=0.0
var projectiles: Array=[]
var acid_pools: Array=[]
const GRENADE_MAX=4
const GRENADE_RADIUS=3.6
const FIELD_DURATION=5.0
const FIELD_COOLDOWN=32.0
const BOOST_DURATION=4.0
const BOOST_COOLDOWN=24.0
var grenades: Array=[]
var grenade_stock=3
var grenade_cd=0.0
var field_time=0.0
var field_cd=0.0
var boost_time=0.0
var boost_cd=0.0
var near_cover=false
var grenade_button: Button
var field_button: Button
var boost_button: Button
var hud_buttons: Array[Button]=[]
var hud_touches: Dictionary={}
var action_buttons: Array[Button]=[]
var field_ring: MeshInstance3D
var boost_ring: MeshInstance3D
const ENEMY_NAMES=["Parasita","Skarv juvenil","Skarv adulto","Rainha","Organismo"]
const ORDERS=["FORMAR","DEFENDER","FOCAR"]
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
var inspected_objects: Array=[]
var surveyed_rooms: Array=[]
var dialogue_seen: Array=[]
var dialogue_queue: Array[String]=[]
var dialogue_line=""
var dialogue_left=0.0
var dialogue_total=0.0
var dialogue_hold=0.0
var dialogue_last_hint=""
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
var hp_caption: Label
var armor_caption: Label
var radio_caption: Label
var hp_bar: ProgressBar
var armor_bar: ProgressBar
var squad_bar: ProgressBar
var boss_bar: ProgressBar
var boss_caption: Label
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
var battle_fx
var battle_audio
var step_distance=0.0
var last_fps_label = 0.0

func _ready() -> void:
	rng.randomize()
	load_profile()
	canvas = CanvasLayer.new()
	add_child(canvas)
	battle_audio=BattleAudio.new()
	add_child(battle_audio)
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
	return {"characters":people,"unlocked":0,"finished":false,"checkpoint":{},"sound":true,"blood":true,"journal":{},"campaign_backup":{},"aim_assist":true}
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
	hud_touches.clear();hud_buttons.clear();action_buttons.clear()
	if is_instance_valid(ui):
		canvas.remove_child(ui)
		ui.queue_free()
	ui = Control.new()
	canvas.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch = null
	pause_panel = null
	command_panel = null
	command_shade = null
func reset_world() -> void:
	if is_instance_valid(battle_audio):battle_audio.set_scene(-1,bool(profile.get("sound",true)))
	battle_fx=null
	if is_instance_valid(scene_world):
		remove_child(scene_world)
		scene_world.queue_free()
	scene_world = Node3D.new()
	add_child(scene_world)
	enemies.clear()
	effects.clear()
	projectiles.clear()
	acid_pools.clear()
	grenades.clear()
	dialogue_queue.clear();dialogue_line="";dialogue_left=0.0;dialogue_total=0.0;dialogue_hold=0.0;dialogue_last_hint=""
	team.clear()
	squad_events.clear()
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
	if size>=24:l.add_theme_font_override("font",UI.typography())
	l.add_theme_color_override("font_color",color)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l
func style(bg: Color, border: Color, width: int=1, radius: int=3) -> StyleBoxFlat:
	return UI.box(bg,border,width,radius)

func button(parent: Control, caption: String, action: Callable, primary: bool = false, height: float = 52) -> Button:
	var b = Button.new()
	b.text = caption
	b.custom_minimum_size.y = height
	b.add_theme_font_size_override("font_size",18)
	if primary:b.add_theme_font_override("font",UI.typography())
	UI.skin(b,primary,height<46)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func icon_button(parent: Control, caption: String, key: String, action: Callable, primary: bool=false,height: float=52) -> Button:
	var b=button(parent,caption,action,primary,height)
	UI.attach_icon(b,key)
	return b

func section_tag(parent: Control,caption: String,color: Color=UI.CYAN) -> Label:
	var l=text_label(parent,caption,12,color)
	l.autowrap_mode=TextServer.AUTOWRAP_OFF
	l.add_theme_font_override("font",UI.typography())
	return l

func ornament(parent: Control,scan: bool=false) -> void:
	var frame=UI.Ornament.new()
	frame.scan=scan
	parent.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func anchored_label(parent: Control,caption: String,font_size: int,col: Color,rect: Vector4,centered: bool=false) -> Label:
	var l=text_label(parent,caption,font_size,col,HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT)
	l.anchor_left=rect.x;l.anchor_top=rect.y;l.anchor_right=rect.z;l.anchor_bottom=rect.w
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return l

func layout(parent: Control, x1: float,y1: float,x2: float,y2: float, margins: Vector4=Vector4.ZERO) -> VBoxContainer:
	var v = VBoxContainer.new()
	v.anchor_left=x1; v.anchor_top=y1; v.anchor_right=x2; v.anchor_bottom=y2
	v.offset_left=margins.x; v.offset_top=margins.y; v.offset_right=margins.z; v.offset_bottom=margins.w
	v.add_theme_constant_override("separation",10)
	parent.add_child(v)
	return v
func panel(parent: Control, x1: float,y1: float,x2: float,y2: float, offsets: Vector4=Vector4.ZERO, opacity: float=.82) -> Panel:
	var p=UI.Chrome.new()
	p.opacity=opacity
	p.anchor_left=x1;p.anchor_top=y1;p.anchor_right=x2;p.anchor_bottom=y2
	p.offset_left=offsets.x;p.offset_top=offsets.y;p.offset_right=offsets.z;p.offset_bottom=offsets.w
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

func backdrop_art(key: String,top: float=0.0,bottom: float=1.0,tint: Color=Color.WHITE) -> TextureRect:
	var a=TextureRect.new()
	a.texture=load("res://assets/story/%s.jpg"%key)
	a.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	a.anchor_left=0;a.anchor_top=top;a.anchor_right=1;a.anchor_bottom=bottom
	a.self_modulate=tint
	a.mouse_filter=Control.MOUSE_FILTER_IGNORE;ui.add_child(a)
	return a

func gradient_overlay() -> void:
	if not is_instance_valid(preview):backdrop_art("planet",0,1,Color(.25,.37,.43,.43))
	var rect=TextureRect.new()
	var g=Gradient.new()
	g.offsets=PackedFloat32Array([0,.20,.48,.68,1])
	g.colors=PackedColorArray([Color(.015,.035,.06,.98),Color(.015,.035,.06,.76),Color(.015,.035,.06,.10),Color(.015,.035,.06,.72),Color(.015,.035,.06,1)])
	var tex=GradientTexture2D.new()
	tex.gradient=g;tex.width=16;tex.height=512;tex.fill_from=Vector2(0,0);tex.fill_to=Vector2(0,1)
	rect.texture=tex;rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter=Control.MOUSE_FILTER_IGNORE;ui.add_child(rect)
	ornament(ui)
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
func menu_row_button(row: HBoxContainer,caption: String,key: String,action: Callable) -> Button:
	var b=icon_button(row,caption,key,action,false,61)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",15)
	return b

func show_menu() -> void:
	mode="menu"
	picked=0
	reset_ui()
	reset_world()
	var bg=ColorRect.new()
	bg.color=UI.INK;bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(bg);bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cp=profile.get("checkpoint",{})
	if not cp is Dictionary:cp={}
	var chapter=clampi(int(cp.get("stage",unlocked)),0,2)
	# Original chapter imagery; no new art or external assets are required.
	backdrop_art(["planet","varkess","experimental"][chapter],0,.56)
	var shade=TextureRect.new()
	var gradient=Gradient.new()
	gradient.offsets=PackedFloat32Array([0,.13,.34,.59,.86,1])
	gradient.colors=PackedColorArray([Color(.025,.06,.09,.95),Color(.025,.06,.09,.72),Color(.025,.06,.09,.02),Color(.025,.06,.09,.06),Color(.025,.06,.09,.91),UI.INK])
	var texture=GradientTexture2D.new();texture.gradient=gradient;texture.width=8;texture.height=512
	texture.fill_from=Vector2.ZERO;texture.fill_to=Vector2(0,1)
	shade.texture=texture;shade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.anchor_right=1;shade.anchor_bottom=.56;ui.add_child(shade)
	ornament(ui)
	var eyebrow=anchored_label(ui,"S A E R Y N     /     F O R Ç A   D E   E X P L O R A Ç Ã O",11,UI.CYAN,Vector4(.055,.021,.945,.074),true)
	eyebrow.add_theme_font_override("font",UI.typography())
	var logo=UI.Wordmark.new()
	logo.anchor_left=.045;logo.anchor_top=.075;logo.anchor_right=.955;logo.anchor_bottom=.175
	ui.add_child(logo)
	anchored_label(ui,"P R I M E I R O   C O N T A T O",15,Color("#f3c388"),Vector4(.055,.177,.945,.222),true)
	# An unobstructed visual window across the center of the illustration.
	var telemetry=panel(ui,.055,.423,.945,.525,Vector4.ZERO,.92)
	var info=layout(telemetry,0,0,1,1,Vector4(14,10,-14,-10))
	info.add_theme_constant_override("separation",4)
	var r=HBoxContainer.new();info.add_child(r)
	var state=section_tag(r,"◆  "+("CAMPANHA CONCLUÍDA" if profile.finished else ("CHECKPOINT DISPONÍVEL" if not cp.is_empty() else "SISTEMA PRONTO")),UI.CYAN)
	state.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	section_tag(r,"LIVRO I  /  %02d"%(chapter+1),UI.AMBER)
	text_label(info,TITLES[chapter],19,UI.TEXT)
	var progress=int(cp.get("progress",0))
	text_label(info,("REGISTRO %02d/12  •  "%clampi(progress+1,1,12) if not cp.is_empty() and not cp.get("story_pending",false) else "")+TEASERS[chapter],13,UI.MUTED)
	if not cp.is_empty() and not cp.get("story_pending",false):
		var meter_line=bar(info,UI.CYAN,12,3,12);meter_line.value=clampi(progress,0,12)
	var actions=layout(ui,.055,.548,.945,.936)
	actions.add_theme_constant_override("separation",9)
	section_tag(actions,"01  /  OPERAÇÕES",UI.AMBER)
	var primary=icon_button(actions,"CONTINUAR CAMPANHA" if not cp.is_empty() else ("REJOGAR CAMPANHA" if profile.finished else "INICIAR CAMPANHA"),"play",continue_campaign if not cp.is_empty() else show_new_campaign,true,66)
	primary.add_theme_font_size_override("font_size",20)
	if not cp.is_empty():
		icon_button(actions,"NOVA CAMPANHA","new",show_new_campaign,false,43).add_theme_font_size_override("font_size",15)
	section_tag(actions,"02  /  CENTRAL DE MISSÃO",UI.MUTED)
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",8);actions.add_child(row)
	menu_row_button(row,"ARSENAL","arsenal",show_wardrobe)
	menu_row_button(row,"CAPÍTULOS","chapters",show_chapters)
	row=HBoxContainer.new();row.add_theme_constant_override("separation",8);actions.add_child(row)
	menu_row_button(row,"ARQUIVO","archive",show_codex)
	menu_row_button(row,"AJUSTES","settings",show_settings)
	var footer=anchored_label(ui,"V"+VERSION+"   /   SINCRONIZAÇÃO AUTOMÁTICA   ◆   OFFLINE OK",11,UI.MUTED,Vector4(.04,.948,.96,.987),true)
	footer.add_theme_font_override("font",UI.typography())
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
	section_tag(v,"PROTOCOLO  /  REINÍCIO",UI.AMBER)
	text_label(v,"NOVA CAMPANHA",32,UI.TEXT)
	text_label(v,"Recomeçar pelo Capítulo 1? Seu arsenal, aparência e configurações serão mantidos. O progresso atual será substituído; uma cópia da campanha anterior ficará disponível aqui.",19)
	button(v,"CONFIRMAR NOVA CAMPANHA",restart_campaign,true,57)
	if not profile.campaign_backup.is_empty():
		button(v,"RESTAURAR CAMPANHA ANTERIOR",restore_campaign,false,53)
	button(v,"CANCELAR",show_menu,false,48)

func show_chapters() -> void:
	mode="menu"
	reset_ui()
	gradient_overlay()
	var v=layout(ui,.05,.045,.95,.962)
	v.add_theme_constant_override("separation",12)
	section_tag(v,"ARQUIVO OPERACIONAL  /  LIVRO I")
	text_label(v,"CAPÍTULOS",35,UI.TEXT)
	text_label(v,"%d de 3 capítulos disponíveis"%(unlocked+1),15,UI.MUTED)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var cards=VBoxContainer.new();cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("separation",12);scroll.add_child(cards)
	for i in range(3):
		var idx=i
		var unlocked_now=i<=unlocked
		var card=UI.Chrome.new();card.opacity=.95;card.custom_minimum_size.y=155
		card.accent=UI.CYAN if unlocked_now else UI.MUTED;cards.add_child(card)
		var row=HBoxContainer.new();card.add_child(row);row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left=9;row.offset_top=9;row.offset_right=-9;row.offset_bottom=-9
		row.add_theme_constant_override("separation",12)
		var thumb=TextureRect.new()
		thumb.texture=load("res://assets/story/%s.jpg"%["eryndor","varkess","experimental"][i])
		thumb.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;thumb.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		thumb.custom_minimum_size.x=123;thumb.mouse_filter=Control.MOUSE_FILTER_IGNORE
		if not unlocked_now:thumb.self_modulate=Color(.27,.35,.39,.8)
		row.add_child(thumb)
		var body=VBoxContainer.new();body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		body.add_theme_constant_override("separation",4);row.add_child(body)
		section_tag(body,"CAPÍTULO %02d  //  "%(i+1)+("LIBERADO" if unlocked_now else "BLOQUEADO"),UI.CYAN if unlocked_now else UI.MUTED)
		text_label(body,TITLES[i],18,UI.TEXT)
		text_label(body,TEASERS[i] if unlocked_now else "Conclua o capítulo anterior.",13,UI.MUTED)
		var b=icon_button(body,"ABRIR MISSÃO" if unlocked_now else "INDISPONÍVEL","play" if unlocked_now else "lock",func():show_interlude(idx),unlocked_now,38)
		b.add_theme_font_size_override("font_size",13);b.disabled=not unlocked_now
	icon_button(v,"VOLTAR AO MENU","back",show_menu,false,48)
func show_wardrobe() -> void:
	mode="wardrobe"
	wardrobe_tab=0;preview_yaw=PI;preview_zoom=7.7;preview_drag=-1;preview_mouse=false;preview_auto=false
	reset_ui()
	showcase()
	camera.position=Vector3(0,3.4,9)
	camera.look_at(Vector3(0,.32,0))
	camera.size=preview_zoom
	ornament(ui,true)
	# The 3D viewport stays unobstructed; only the top and bottom controls are opaque.
	var top_card=panel(ui,.033,.012,.967,.172,Vector4.ZERO,.84)
	var top=layout(top_card,0,0,1,1,Vector4(13,8,-13,-8))
	top.add_theme_constant_override("separation",4)
	text_label(top,"ARSENAL  /  360°",26,UI.TEXT)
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
	elif event is InputEventMouseButton and not OS.has_feature("mobile") and event.device!=InputEvent.DEVICE_ID_EMULATION:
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
		UI.skin(wardrobe_tabs[i],i==wardrobe_tab,true)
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
func archive_card(list: Control,title: String,body: String,tag: String="REGISTRO") -> void:
	var panel_box=PanelContainer.new()
	var skin=UI.box(Color(.045,.083,.115,.97),Color("#304b58"),1,3)
	skin.border_width_left=3;skin.content_margin_left=12;skin.content_margin_right=12
	skin.content_margin_top=10;skin.content_margin_bottom=12
	panel_box.add_theme_stylebox_override("panel",skin)
	panel_box.mouse_filter=Control.MOUSE_FILTER_IGNORE;list.add_child(panel_box)
	var content=VBoxContainer.new();content.add_theme_constant_override("separation",5)
	panel_box.add_child(content)
	section_tag(content,tag,UI.AMBER)
	text_label(content,title,18,UI.CYAN)
	text_label(content,body,16,UI.TEXT)

func show_codex() -> void:
	mode="codex"
	reset_ui()
	gradient_overlay()
	var v=layout(ui,.05,.045,.95,.962)
	section_tag(v,"BANCO DE DADOS  /  SAERYN")
	text_label(v,"ARQUIVO DO UNIVERSO",30,UI.TEXT)
	text_label(v,"Registros desbloqueados com a campanha",15,UI.MUTED)
	var sc=ScrollContainer.new()
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL;sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var list=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",11)
	sc.add_child(list)
	var tier=3 if profile.get("finished",false) else unlocked
	section_tag(list,"01  /  CONHECIMENTO DO UNIVERSO")
	for item in CODEX:
		if item[2]>tier:continue
		archive_card(list,item[0],item[1],"CLASSIFICAÇÃO  /  UNIVERSO")
	section_tag(list,"02  /  TRIPULAÇÃO")
	for i in CREW.size():
		if i>1 and tier<1:continue
		archive_card(list,CREW[i].to_upper(),ROLES[i],"PESSOAL  /  %02d"%(i+1))
	if not profile.journal.is_empty():append_journal_records(list,-1)
	icon_button(v,"VOLTAR AO MENU","back",show_menu,false,48)
func show_settings() -> void:
	mode="settings"
	reset_ui()
	gradient_overlay()
	var p=panel(ui,.04,.09,.96,.9,Vector4.ZERO,.96)
	var shell=layout(p,0,0,1,1,Vector4(16,16,-16,-16))
	shell.add_theme_constant_override("separation",10)
	section_tag(shell,"SISTEMA  /  PREFERÊNCIAS")
	text_label(shell,"CONFIGURAÇÕES",30,UI.TEXT)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	shell.add_child(scroll)
	var v=VBoxContainer.new();v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",10);scroll.add_child(v)
	section_tag(v,"01  /  ÁUDIO E VISUAL",UI.AMBER)
	button(v,"SOM: "+("LIGADO" if profile.sound else "DESLIGADO"),func(): profile.sound=not profile.sound; save_profile(); show_settings())
	button(v,"SANGUE E FLUIDOS: "+("LIGADOS" if profile.blood else "DESLIGADOS"),func(): profile.blood=not profile.blood; save_profile(); show_settings(),false,44)
	text_label(v,"CELULAR · DOIS ANALÓGICOS",17,Color("#83c3ba"))
	text_label(v,"Esquerda: andar. Direita: segure para disparar e arraste para girar a mira, sem soltar. Cada analógico funciona independentemente.",15,Color("#a4b8bc"))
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
	icon_button(shell,"VOLTAR","back",show_menu,false,46)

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


func bar(parent: Control,col: Color,max_value: float,height: float=10,segments: int=10) -> ProgressBar:
	var b=UI.SegmentBar.new()
	b.max_value=max_value;b.value=max_value;b.tone=col;b.segment_count=segments
	b.show_percentage=false;b.custom_minimum_size.y=height
	parent.add_child(b)
	return b

func meter(parent: Control,caption: String,glyph: String,color: Color,maximum: float,height: float) -> Dictionary:
	var row=HBoxContainer.new();row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation",5);parent.add_child(row)
	var pic=TextureRect.new();pic.texture=UI.icon(glyph,color);pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;pic.custom_minimum_size=Vector2(15,15);pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var label=text_label(row,caption,12,UI.TEXT)
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var gauge=bar(parent,color,maximum,height)
	return {"label":label,"bar":gauge}

func init_hud() -> void:
	reset_ui()
	var top=panel(ui,.020,.012,.980,.186,Vector4.ZERO,.91)
	var v=layout(top,0,0,1,1,Vector4(11,7,-11,-7))
	v.add_theme_constant_override("separation",4)
	var header=HBoxContainer.new();header.add_theme_constant_override("separation",6);v.add_child(header)
	headline=text_label(header,"%02d  /  %s"%[active_stage+1,TITLES[active_stage]],17,UI.TEXT)
	headline.add_theme_font_override("font",UI.typography());headline.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	headline.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var map_button=icon_button(header,"MAPA","map",show_map,false,31)
	map_button.add_theme_font_size_override("font_size",12)
	hud_buttons.append(map_button)
	var pause_button=icon_button(header,"","pause",pause_game,false,31)
	pause_button.custom_minimum_size.x=40
	hud_buttons.append(pause_button)
	var instruments=HBoxContainer.new()
	instruments.add_theme_constant_override("separation",12);v.add_child(instruments)
	var lead=VBoxContainer.new();lead.add_theme_constant_override("separation",1);lead.size_flags_horizontal=Control.SIZE_EXPAND_FILL;instruments.add_child(lead)
	var health=meter(lead,"DARIAN   //   100%","health",Color("#8cdbb4"),100,7)
	hp_caption=health.label;hp_bar=health.bar
	var armor=meter(lead,"BLINDAGEM   //   70/70","shield",Color("#79b7de"),max_shield,6)
	armor_caption=armor.label;armor_bar=armor.bar
	var ammo_box=VBoxContainer.new()
	ammo_box.custom_minimum_size.x=139
	ammo_box.add_theme_constant_override("separation",1)
	ammo_box.mouse_filter=Control.MOUSE_FILTER_IGNORE;instruments.add_child(ammo_box)
	var ammo_title=text_label(ammo_box,M.WEAPONS[int(actor_cfg.weapon)].to_upper(),11,UI.MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	ammo_title.autowrap_mode=TextServer.AUTOWRAP_OFF
	ammo_label=text_label(ammo_box,"",25,UI.TEXT,HORIZONTAL_ALIGNMENT_CENTER)
	ammo_label.add_theme_font_override("font",UI.typography())
	ammo_label.autowrap_mode=TextServer.AUTOWRAP_OFF
	text_label(ammo_box,"CARREGADOR  /  RESERVA",10,UI.MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	objective=text_label(v,"",15,UI.AMBER)
	objective.add_theme_font_override("font",UI.typography())
	status=text_label(v,"",12,UI.MUTED)
	squad_bar=bar(v,Color("#baac81"),100,4,14)
	var orders=panel(ui,.020,.191,.980,.261,Vector4.ZERO,.90)
	var line=layout(orders,0,0,1,1,Vector4(9,4,-9,-4))
	line.add_theme_constant_override("separation",3)
	squad_label=text_label(line,"",12,UI.TEXT,HORIZONTAL_ALIGNMENT_CENTER)
	var order_row=HBoxContainer.new();order_row.add_theme_constant_override("separation",7);line.add_child(order_row)
	order_button=icon_button(order_row,"FORMAR","squad",cycle_squad_order,false,33)
	order_button.add_theme_font_size_override("font_size",13);order_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	assist_button=icon_button(order_row,"INTERAGIR","interact",interact_context,false,33)
	assist_button.add_theme_font_size_override("font_size",13);assist_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	assist_button.disabled=true
	team_button=icon_button(order_row,"EQUIPE","squad",show_team_command,false,33)
	order_button.add_theme_font_size_override("font_size",12)
	assist_button.add_theme_font_size_override("font_size",12)
	team_button.add_theme_font_size_override("font_size",12)
	team_button.custom_minimum_size.x=96
	hud_buttons.append(order_button);hud_buttons.append(assist_button);hud_buttons.append(team_button)
	# Action keys retain real Button hitboxes and identical touch ownership.
	var bottom=panel(ui,.020,.925,.980,.987,Vector4.ZERO,.94)
	var br=HBoxContainer.new()
	br.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	br.offset_left=5;br.offset_right=-5;br.offset_top=3;br.offset_bottom=-3
	br.add_theme_constant_override("separation",4);br.mouse_filter=Control.MOUSE_FILTER_IGNORE;bottom.add_child(br)
	var entries=[["RECARGA","reload",reload_weapon],["LÂMINA","blade",melee],["GRANADA","grenade",throw_grenade],["CAMPO","field",activate_field],["IMPULSO","boost",activate_boost]]
	for entry in entries:
		var b=UI.ActionKey.new()
		b.text=entry[0];b.custom_minimum_size.y=42
		b.add_theme_font_size_override("font_size",11)
		b.glyph=UI.icon(entry[1],Color.WHITE);b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		UI.skin(b,false,true);b.pressed.connect(entry[2]);br.add_child(b)
		hud_buttons.append(b);action_buttons.append(b)
		if entry[0]=="GRANADA":grenade_button=b
		elif entry[0]=="CAMPO":field_button=b
		elif entry[0]=="IMPULSO":boost_button=b
	var h=panel(ui,.052,.845,.948,.918,Vector4.ZERO,.77)
	h.accent=UI.AMBER
	var radio_area=layout(h,0,0,1,1,Vector4(12,5,-12,-5))
	radio_area.mouse_filter=Control.MOUSE_FILTER_IGNORE;radio_area.add_theme_constant_override("separation",1)
	radio_caption=section_tag(radio_area,"◈  COMUNICADOR  /  CANAL DA EQUIPE",UI.CYAN)
	hint=text_label(radio_area,"",13,UI.TEXT)
	hint.size_flags_vertical=Control.SIZE_EXPAND_FILL;hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var boss_panel=panel(ui,.08,.269,.92,.323,Vector4.ZERO,.93)
	boss_panel.accent=UI.DANGER
	var bv=layout(boss_panel,0,0,1,1,Vector4(12,4,-12,-4));bv.add_theme_constant_override("separation",4)
	boss_caption=text_label(bv,"HOSTIL ALFA  /  RAINHA DO NINHO",13,UI.DANGER,HORIZONTAL_ALIGNMENT_CENTER)
	boss_bar=bar(bv,Color("#d48470"),100,8,20);boss_panel.hide()
	flash_rect=ColorRect.new()
	flash_rect.color=Color(.90,.17,.11,0)
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var vignette=Shader.new()
	vignette.code="shader_type canvas_item; void fragment(){vec2 p=abs(UV*2.0-1.0); float edge=smoothstep(.44,1.0,max(p.x,p.y)); COLOR.a*=edge;}"
	var fm=ShaderMaterial.new();fm.shader=vignette;flash_rect.material=fm
	ui.add_child(flash_rect)
	touch=Touch.new();ui.add_child(touch)
	update_hud()

func start_stage(which: int, restore: bool = false) -> void:
	mode="loading"
	active_stage=clampi(which,0,2)
	reset_world()
	setup_light(active_stage)
	world=W.new()
	scene_world.add_child(world)
	world.build(active_stage)
	battle_fx=BattleFX.new();scene_world.add_child(battle_fx)
	battle_fx.setup(world,active_stage,bool(profile.get("blood",true)))
	battle_audio.set_scene(active_stage,bool(profile.get("sound",true)))
	step_distance=0.0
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
	grenade_stock=3;grenade_cd=0;field_time=0;field_cd=0;boost_time=0;boost_cd=0;near_cover=false
	field_ring=tactical_ring(actor,Vector3.UP*.10,1.0,Color(.30,.78,.94,.78))
	boost_ring=tactical_ring(actor,Vector3.UP*.07,.83,Color(.95,.76,.36,.78))
	field_ring.hide();boost_ring.hide()
	stage_progress=0;wave_active=false;wave_round=0;wave_limit=0;reinforcement_delay=-1;campaign_kills=0;squad_hp=100;queen_injured=false;blast_timer=0;charges=[]
	visited_rooms=[0];recorded_rooms=[];cleared_optional=[];side_active=false;side_room=-1;last_room=-2
	inspected_objects=[];surveyed_rooms=[];dialogue_seen=[]
	aim=Vector3(0,0,-1);mouse_fire=false;mouse_seen=false
	directional_input=false;aim_distance=float(weapon.range)*.82;aim_target={};recoil=0;movement_amount=0
	formation_heading=aim;squad_order=0;hold_position=world.start_pos;combat_radio_cd=0
	aiming_light=SpotLight3D.new()
	aiming_light.spot_range=17
	aiming_light.spot_angle=30
	aiming_light.light_energy=1.25 if active_stage==0 else 2.4
	aiming_light.light_color=Color("#c9e1e4")
	aiming_light.shadow_enabled=false
	scene_world.add_child(aiming_light)
	aim_laser=M.box(scene_world,Vector3.ZERO,Vector3(.039,.021,1),M.mat(Color(.48,.9,.81,.7),0,1))
	aim_laser.visible=false
	aim_laser.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var roster=[1,3,4] if active_stage==0 else [1,2,3,4]
	for i in range(roster.size()):
		var id=roster[i]
		var n=M.soldier(profile.characters[id],id>=3)
		V.contact(n,.68)
		n.position=world.nearest_open(actor.position+Vector3((i%2*2-1)*1.4,0,2.0+i*.36))
		scene_world.add_child(n)
		var tag=Label3D.new()
		tag.position=Vector3(0,2.28,0);tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.font_size=30;tag.pixel_size=.015;tag.outline_size=7
		tag.modulate=Color("#a2e5e3");tag.text=CREW[id].get_slice(" ",0)
		n.add_child(tag)
		var stats=M.STATS[int(profile.characters[id].weapon)]
		var skill_ring=tactical_ring(n,Vector3.UP*.08,.91,Color("#d7b86e") if id==1 else Color("#82d6d3"))
		skill_ring.hide()
		team.append({"node":n,"id":id,"cd":0.0,"injured":false,"hp":100.0,"down":false,"mag":int(stats.mag),"reload":0.0,"support_cd":8.0,"tag":tag,"order":Squad.AUTO,"hold":n.position,"special_cd":0.0,"special_time":0.0,"pending":0.0,"reaction_cd":0.0,"skill_ring":skill_ring,"evade_goal":n.position,"evade_cd":0.0})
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
			var orders=cp.get("crew_orders",{})
			var cooldowns=cp.get("crew_cooldowns",{})
			for t in team:
				if orders is Dictionary:
					var saved_order=str(orders.get(str(t.id),Squad.AUTO))
					if saved_order in Squad.choices(t.id):t.order=saved_order
				t.hold=t.node.position
				if cooldowns is Dictionary:
					var saved_cd=clampf(float(cooldowns.get(str(t.id),0)),0,float(Squad.SKILLS[t.id].cooldown))
					if t.id<=2:t.special_cd=saved_cd
					else:t.support_cd=maxf(t.support_cd,saved_cd)
			grenade_stock=clampi(int(cp.get("grenades",3)),0,GRENADE_MAX)
			field_cd=clampf(float(cp.get("field_cd",0)),0,FIELD_COOLDOWN)
			boost_cd=clampf(float(cp.get("boost_cd",0)),0,BOOST_COOLDOWN)
			if cp.get("inspected_objects") is Array:inspected_objects=cp.inspected_objects.duplicate()
			if cp.get("surveyed_rooms") is Array:surveyed_rooms=cp.surveyed_rooms.duplicate()
			if cp.get("dialogue_seen") is Array:dialogue_seen=cp.dialogue_seen.duplicate()
			else:
				# A player resuming an earlier version should not receive obsolete
				# conversations for sectors already completed.
				if stage_progress>0:dialogue_seen.append("arrive:0")
				for j in range(stage_progress):
					dialogue_seen.append("arrive:%d"%int(world.objective_rooms[j]))
				for milestone in FieldStory.AFTER[active_stage]:
					if int(milestone)<=stage_progress:dialogue_seen.append("after:%d"%int(milestone))
	for key in inspected_objects:world.mark_story_used(str(key))
	world.update_story_objects(actor.position)
	init_hud()
	mode="play"
	track_camera(actor.position,1,true)
	if stage_progress==0 and world.room_at(actor.position)==0:queue_arrival(0)
	save_checkpoint()
	var begin=["COMUNICADOR · Alerta de tempestade de deterioração. Retornem à instalação imediatamente.","GALEN · A colônia Arken está ameaçada. Desçam até o ninho e eliminem a origem dos ataques.","TOREN · Sensores detectaram a estrutura. Não há sinal de socorro. Mantenham a formação."][active_stage]
	hint.text=begin
func save_checkpoint() -> void:
	if not is_instance_valid(actor) or not is_instance_valid(world):return
	var used: Array=[]
	for i in world.resupplies.size():
		if world.resupplies[i].taken:used.append(i)
	var crew_orders={};var crew_cooldowns={}
	for t in team:
		crew_orders[str(t.id)]=t.order
		crew_cooldowns[str(t.id)]=t.special_cd if t.id<=2 else t.support_cd
	profile.checkpoint={"crew_orders":crew_orders,"crew_cooldowns":crew_cooldowns,"stage":active_stage,"progress":stage_progress,"x":actor.position.x,"z":actor.position.z,"reserve":reserve,"map_rev":3,"elapsed":elapsed,"kills":campaign_kills,"visited":visited_rooms.duplicate(),"recorded":recorded_rooms.duplicate(),"cleared_optional":cleared_optional.duplicate(),"supplies":used,"grenades":grenade_stock,"field_cd":field_cd,"boost_cd":boost_cd,"inspected_objects":inspected_objects.duplicate(),"surveyed_rooms":surveyed_rooms.duplicate(),"dialogue_seen":dialogue_seen.duplicate()}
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
		var changed=false
		if id not in visited_rooms:
			visited_rooms.append(id)
			hint.text="SETOR DESCOBERTO  ·  "+world.room_name(id)
			changed=true
		if queue_arrival(id):changed=true
		if changed:save_checkpoint()
	var room=world.rooms[id]
	if not wave_active and not side_active and id in world.optional_rooms and id not in cleared_optional and actor.position.distance_to(world.room_position(id))<4.0:
		side_active=true;side_room=id
		wave_round=1;wave_limit=2 if id%3==0 else 1;reinforcement_delay=-1
		spawn_group(world.room_position(id),id,5+id%3,true)
		hint.text="AMEAÇA SECUNDÁRIA  ·  "+world.room_name(id)
	if id in world.optional_rooms and id not in recorded_rooms and room.has("terminal") and actor.position.distance_to(room.terminal)<2.0:
		recorded_rooms.append(id)
		profile.journal["%d:%d"%[active_stage,id]]=make_journal_entry(room.name,room.log,"evidence")
		hint.text="REGISTRO RECUPERADO  ·  "+str(room.name)+" — Consulte o Arquivo do Universo."
		save_checkpoint()

func show_map() -> void:
	if mode!="play":return
	mode="map"
	clear_play_touches()
	map_panel=panel(ui,.035,.055,.965,.945,Vector4.ZERO,.98)
	map_panel.mouse_filter=Control.MOUSE_FILTER_STOP
	var header=layout(map_panel,.045,.030,.955,.18)
	section_tag(header,"NAVEGAÇÃO  //  CARTOGRAFIA DE CAMPO")
	text_label(header,"MAPA TÁTICO",27,UI.TEXT)
	text_label(header,"%s  •  %d/%d setores visitados"%[TITLES[active_stage],visited_rooms.size(),world.rooms.size()],14)
	var map=MapView.new()
	map.anchor_left=.035;map.anchor_top=.19;map.anchor_right=.965;map.anchor_bottom=.732
	map_panel.add_child(map)
	map.configure(world,visited_rooms,actor.position,target_point(),surveyed_rooms)
	var footer=layout(map_panel,.045,.745,.955,.98)
	text_label(footer,"LOCAL: "+world.room_name(world.room_at(actor.position)),18,Color("#a2d8cf"))
	text_label(footer,"DESTINO: "+world.room_name(world.room_at(target_point())),17,Color("#e1bc72"))
	text_label(footer,"● Você    ◯ Objetivo    ? Desconhecido    R Cartografado
♦ Achado opcional    Linha turquesa: próximo caminho",12,Color("#adc1c7"))
	var map_actions=HBoxContainer.new();footer.add_child(map_actions)
	var journal_button=icon_button(map_actions,"DIÁRIO","archive",show_mission_journal,false,46)
	journal_button.add_theme_font_size_override("font_size",16)
	journal_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var resume_button=button(map_actions,"VOLTAR À MISSÃO",func():
		mode="play";map_panel.queue_free()
	,true,46)
	resume_button.add_theme_font_size_override("font_size",16)
	resume_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func make_journal_entry(title: String,message: String,kind: String) -> Dictionary:
	# JSON may reorder dictionary keys on disk; preserve actual discovery order.
	var sequence=0
	for record in profile.journal.values():
		if record is Dictionary:sequence=maxi(sequence,int(record.get("sequence",0)))
	return {"title":title,"text":message,"kind":kind,"stage":active_stage,"sequence":sequence+1}

func append_journal_records(list: Control,chapter: int=-1) -> void:
	for kind in ["evidence","dialogue"]:
		var records: Array=[]
		for key in profile.journal:
			var record=profile.journal[key]
			if not record is Dictionary or str(record.get("kind","evidence"))!=kind:continue
			var entry_stage=int(record.get("stage",int(str(key).get_slice(":",0))))
			if chapter>=0 and entry_stage!=chapter:continue
			var entry=record.duplicate();entry.stage=entry_stage
			records.append(entry)
		if records.is_empty():continue
		records.sort_custom(func(a,b):
			return int(a.stage)<int(b.stage) if int(a.stage)!=int(b.stage) else int(a.get("sequence",0))<int(b.get("sequence",0))
		)
		text_label(list,"REGISTROS DE EXPLORAÇÃO" if kind=="evidence" else "CONVERSAS DA EQUIPE",23,Color("#e6c17f"))
		for record in records:
			archive_card(list,str(record.get("title","Registro")).to_upper(),str(record.get("text","")),"EVIDÊNCIA" if kind=="evidence" else "COMUNICAÇÃO")

func show_mission_journal() -> void:
	if mode!="map" or not is_instance_valid(map_panel):return
	mode="journal";map_panel.hide()
	var p=panel(ui,.035,.055,.965,.945,Vector4.ZERO,.98)
	p.mouse_filter=Control.MOUSE_FILTER_STOP
	var v=layout(p,0,0,1,1,Vector4(17,16,-17,-16))
	section_tag(v,"ARQUIVO DE CAMPO  //  REGISTRO LOCAL")
	text_label(v,"DIÁRIO DA MISSÃO",28,UI.TEXT)
	text_label(v,"%s  ·  %d/%d achados investigados"%[TITLES[active_stage],inspected_objects.size(),world.story_objects.size()],14,Color("#a2d8cf"))
	var scroll=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;v.add_child(scroll)
	var list=VBoxContainer.new();list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;list.add_theme_constant_override("separation",12);scroll.add_child(list)
	append_journal_records(list,active_stage)
	if list.get_child_count()==0:text_label(list,"Ainda não há registros neste capítulo. Explore e converse com a equipe.",17)
	button(v,"VOLTAR AO MAPA",func():
		p.queue_free();map_panel.show();mode="map"
	,true,48)

func objective_text() -> String:
	if active_stage==1 and queen_injured and charges.size()<2: return "Neris ferida! Instale as duas cargas (%d/2)"%charges.size()
	if active_stage==1 and charges.size()==2 and blast_timer>0: return "Afaste-se! Cargas prestes a detonar"
	if stage_progress>=world.objective_rooms.size():return "Setor seguro · alcance a extração"
	var name=world.room_name(world.objective_rooms[stage_progress])
	return ["Escoltar · ","Eliminar · ","Investigar · "][active_stage]+name
func update_hud() -> void:
	if not is_instance_valid(objective):return
	hp_bar.value=hp;armor_bar.value=shield
	hp_caption.text="DARIAN    //    %d%%"%int(hp)
	hp_caption.modulate=UI.DANGER if hp<30 else UI.TEXT
	armor_caption.text="BLINDAGEM    //    %d/%d"%[int(shield),int(max_shield)]
	var color=UI.DANGER if hp<30 else Color("#8cdbb4")
	if hp_bar.tone!=color:hp_bar.tone=color;hp_bar.queue_redraw()
	squad_bar.value=squad_hp
	if is_instance_valid(squad_label):
		var names=PackedStringArray()
		for t in team:
			names.append(CREW[t.id].get_slice(" ",0)+(" !" if t.injured else (" ↓" if t.down else " %d%%"%int(t.hp))))
		squad_label.text="  ·  ".join(names)
		var action=get_context_action()
		assist_button.text=action.text
		assist_button.disabled=not action.enabled
		order_button.text=ORDERS[squad_order]
		var ready=0
		for t in team:
			if not t.down and not t.injured and ally_skill_cd(t)<=0 and t.pending<=0:ready+=1
		team_button.text="EQUIPE"+(" · %d"%ready if ready>0 else "")
	if is_instance_valid(grenade_button):
		grenade_button.text="GRANADA\n%d"%grenade_stock
		grenade_button.disabled=grenade_stock<=0 or grenade_cd>0 or reload_time>0
		field_button.text="CAMPO\n%.0fs"%ceilf(field_time) if field_time>0 else ("CAMPO\n%ds"%ceili(field_cd) if field_cd>0 else "CAMPO")
		field_button.disabled=field_cd>0
		boost_button.text="IMPULSO\n%.0fs"%ceilf(boost_time) if boost_time>0 else ("IMPULSO\n%ds"%ceili(boost_cd) if boost_cd>0 else "IMPULSO")
		boost_button.disabled=boost_cd>0
		grenade_button.set_cooldown(grenade_cd/1.2)
		field_button.set_cooldown(field_cd/FIELD_COOLDOWN,field_time>0)
		boost_button.set_cooldown(boost_cd/BOOST_COOLDOWN,boost_time>0)
		action_buttons[0].set_cooldown(reload_time/maxf(.01,float(weapon.reload)),reload_time>0)
		action_buttons[1].set_cooldown(melee_cd/.88)
	ammo_label.text="%02d / %03d" %[ammo,reserve] if reload_time<=0 else "REC. %.1fs"%reload_time
	ammo_label.modulate=UI.AMBER if reload_time>0 else (UI.DANGER if ammo<=maxi(1,int(weapon.mag*.15)) else UI.TEXT)
	var total=world.objective_rooms.size()
	objective.text="%d/%d  ·  "%[mini(stage_progress+1,total),total]+objective_text()
	var remaining=int(actor.position.distance_to(target_point())) if is_instance_valid(actor) else 0
	var clock="%02d:%02d"%[int(elapsed)/60,int(elapsed)%60]
	if wave_active or side_active:
		status.text="ONDA %d/%d   ·   %d HOSTIS   ·   %s"%[wave_round,wave_limit,enemies.size(),clock]
	else:status.text="%s   ·   %d/%d SETORES   ·   %s"%[world.room_name(world.room_at(actor.position)),visited_rooms.size(),world.rooms.size(),clock]
	if near_cover:status.text+=" · ABRIGO"
	status.modulate=UI.AMBER if wave_active or side_active else UI.MUTED
	radio_caption.modulate=UI.AMBER if combat_radio_cd>0 else UI.CYAN
	if active_stage==1:
		boss_bar.get_parent().get_parent().hide()
		for e in enemies:
			if int(e.kind)==3:
				boss_bar.get_parent().get_parent().show()
				boss_bar.value=100*float(e.hp)/float(e.max_hp)
				boss_caption.text=queen_caption()
	flash_rect.color.a=flash_time*.95
# Touch ownership is explicit. Only real buttons claim new presses;
# decorative HUD panels, radio captions and read-only indicators never do.
func hud_button_at(point: Vector2) -> Button:
	for b in hud_buttons:
		if is_instance_valid(b) and b.is_visible_in_tree() and b.get_global_rect().has_point(point):
			return b
	return null

func begin_touch(event: InputEventScreenTouch) -> bool:
	if event.index==touch.move_id or event.index==touch.aim_id or hud_touches.has(event.index):return true
	var b=hud_button_at(event.position)
	if is_instance_valid(b):
		hud_touches[event.index]=b if not b.disabled else null
		return true
	directional_input=true;mouse_seen=false;mouse_fire=false
	if event.position.x<get_viewport().get_visible_rect().size.x*.5 and touch.move_id<0:
		touch.move_id=event.index;touch.move_origin=event.position;touch.move_vector=Vector2.ZERO
	elif event.position.x>=get_viewport().get_visible_rect().size.x*.5 and touch.aim_id<0:
		touch.aim_id=event.index;touch.aim_origin=event.position;touch.aim_vector=Vector2.ZERO
		# A press anchors a floating stick, not a target. Fire in the current
		# facing until the thumb deflects, then continuously in that direction.
		aim_distance=float(weapon.range)*.82
		fire_weapon()
	else:return false
	touch.queue_redraw()
	return true

func clear_play_touches() -> void:
	if is_instance_valid(touch):touch.reset()
	hud_touches.clear()
	mouse_fire=false

func _input(event: InputEvent) -> void:
	if mode=="command":
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE,KEY_TAB]:
			close_team_command();get_viewport().set_input_as_handled()
		return
	if mode!="play" or not is_instance_valid(touch):return
	# The gameplay HUD has native multi-touch handling; ignore emulated mouse
	# events to avoid a second press/action from the same finger.
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:
		get_viewport().set_input_as_handled();return
	if event is InputEventMouseButton and not OS.has_feature("mobile") and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
		mouse_fire=false
	if event is InputEventMouseMotion and not OS.has_feature("mobile") and touch.move_id<0 and touch.aim_id<0:
		directional_input=false;mouse_pos=event.position;mouse_seen=true
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			if begin_touch(event):get_viewport().set_input_as_handled()
			return
		if event.index==touch.move_id:
			touch.move_id=-1;touch.move_vector=Vector2.ZERO
			get_viewport().set_input_as_handled()
		if event.index==touch.aim_id:
			touch.aim_id=-1;touch.aim_vector=Vector2.ZERO
			get_viewport().set_input_as_handled()
		if hud_touches.has(event.index):
			var b=hud_touches[event.index]
			hud_touches.erase(event.index)
			get_viewport().set_input_as_handled()
			if not event.canceled and is_instance_valid(b) and not b.disabled and b.is_visible_in_tree() and b.get_global_rect().has_point(event.position):
				b.pressed.emit()
		if is_instance_valid(touch):touch.queue_redraw()
	elif event is InputEventScreenDrag:
		var owned=false
		if event.index==touch.move_id:
			touch.move_vector=((event.position-touch.move_origin)/64).limit_length(1);owned=true
			if touch.aim_id<0:update_move_facing(touch.move_vector)
		if event.index==touch.aim_id:
			touch.aim_vector=((event.position-touch.aim_origin)/55).limit_length(1);owned=true
			update_stick_aim(touch.aim_vector)
		if owned or hud_touches.has(event.index):
			touch.queue_redraw();get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and is_instance_valid(touch):
		clear_play_touches()

func _unhandled_input(event: InputEvent) -> void:
	if mode!="play" or not is_instance_valid(touch):return
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		if begin_touch(event):get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and not OS.has_feature("mobile") and event.device!=InputEvent.DEVICE_ID_EMULATION:
		if event.button_index==MOUSE_BUTTON_LEFT:
			directional_input=false;mouse_fire=event.pressed;mouse_pos=event.position;mouse_seen=true
			if event.pressed:
				aim_at_mouse()
				fire_weapon()
		elif event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:melee()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_R:reload_weapon()
		if event.keycode==KEY_SPACE:melee()
		if event.keycode==KEY_ESCAPE:pause_game()
		if event.keycode==KEY_M:show_map()
		if event.keycode==KEY_Q:cycle_squad_order()
		if event.keycode==KEY_TAB:show_team_command()
		if event.keycode==KEY_E:interact_context()
		if event.keycode==KEY_G:throw_grenade()
		if event.keycode==KEY_C:activate_field()
		if event.keycode==KEY_SHIFT:activate_boost()

func update_move_facing(direction: Vector2) -> void:
	if direction.length()<=.13:return
	var heading=Vector3(direction.x,0,direction.y).normalized()
	resolve_aim(heading,float(weapon.range)*.82,false)
	actor.rotation.y=atan2(-aim.x,-aim.z)

func update_stick_aim(direction: Vector2) -> void:
	if direction.length()<=.13:return
	# Deflection is relative to the initial touch, never an absolute screen
	# coordinate. The camera projection makes the aim follow the thumb.
	var heading=Combat.screen_direction(camera,actor.position+Vector3.UP*.9,direction.normalized())
	resolve_aim(heading,float(weapon.range)*.82,false)
	actor.rotation.y=atan2(-aim.x,-aim.z)

func aim_at_mouse() -> void:
	var diff=Combat.flat(Combat.screen_plane(camera,mouse_pos,.9)-actor.position)
	if diff.length()>.25:resolve_aim(diff.normalized(),diff.length(),false)

func resolve_aim(raw: Vector3,distance: float,assist: bool) -> void:
	if raw.length_squared()<.001:return
	aim=Combat.flat(raw).normalized()
	aim_distance=clampf(distance,.8,float(weapon.range)*2)
	if not assist:return
	# A narrow cone of correction, only for visible nearby targets. Never fire
	# automatically, switch to a rear enemy, or magnetize through a wall.
	var best=INF;var selected: Dictionary={}
	for e in enemies:
		if e.dead or e.hp<=0:continue
		var offset=Combat.flat(e.node.position-actor.position)
		var dist=offset.length()
		if dist<.2 or dist>float(weapon.range)+1.0:continue
		var angle=aim.angle_to(offset.normalized())
		if angle>deg_to_rad(8.0):continue
		if not world.line_clear(actor.position,e.node.position,.03):continue
		var score=angle+dist*.0012
		if score<best:best=score;selected=e
	if not selected.is_empty():
		var offset=Combat.flat(selected.node.position-actor.position)
		aim=offset.normalized()
		aim_distance=offset.length()

func _process(delta: float) -> void:
	if is_instance_valid(battle_audio):battle_audio.sync(bool(profile.get("sound",true)),mode=="play")
	if mode=="wardrobe":
		if preview_auto:set_preview_angle(preview_yaw+delta*.6);preview_auto=true
		if is_instance_valid(preview):Pose.soldier(preview,delta)
		return
	if mode in ["menu","codex","settings"]:
		if is_instance_valid(preview):
			preview.rotation.y+=delta*.30;Pose.soldier(preview,delta)
		return
	if mode=="interlude":
		if is_instance_valid(preview):
			preview.rotation.y+=delta*.17;Pose.soldier(preview,delta)
		return
	if mode=="failed":
		if is_instance_valid(actor) and hp<=0:Pose.soldier(actor,delta,Vector3.ZERO,false,-1.0,true)
		for t in team:
			if t.down or t.injured:Pose.soldier(t.node,delta,Vector3.ZERO,false,-1.0,true)
		return
	if mode!="play":return
	delta=minf(delta,.05)
	elapsed+=delta
	fire_cd=maxf(0,fire_cd-delta);melee_cd=maxf(0,melee_cd-delta)
	flash_time=maxf(0,flash_time-delta*2)
	recoil=maxf(0,recoil-delta*3.2)
	combat_radio_cd=maxf(0,combat_radio_cd-delta)
	touch.hit_timer=maxf(0,touch.hit_timer-delta)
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
	var movement=Vector3(d.x,0,d.y).limit_length(1) if d.length()>.13 else Vector3.ZERO
	var speed=[5.8,5.0,5.4,6.5][int(actor_cfg.suit)]*(1.32 if boost_time>0 else 1.0)
	var pos=actor.position
	actor.position=actor_move(pos,pos+movement*speed*delta)
	step_distance+=actor.position.distance_to(pos)
	if step_distance>=1.5:
		step_distance=fmod(step_distance,1.5);play_sound("foot",-24.0)
	track_camera(actor.position,delta)
	movement_amount=movement.length()
	if movement_amount>.15:formation_heading=movement.normalized()
	if touch.aim_id>=0:
		update_stick_aim(touch.aim_vector)
	elif directional_input or OS.has_feature("mobile") or touch.move_id>=0:
		update_move_facing(d)
	elif mouse_seen:aim_at_mouse()
	elif movement_amount>.13:
		update_move_facing(d)
	actor.rotation.y=atan2(-aim.x,-aim.z)
	var is_aiming=touch.aim_id>=0 or mouse_seen or mouse_fire or Input.is_physical_key_pressed(KEY_F)
	var reload_progress=1.0-reload_time/float(weapon.reload) if reload_time>0 else -1.0
	near_cover=world.near_cover(actor.position)
	Pose.soldier(actor,delta,(actor.position-pos)/maxf(delta,.001),is_aiming,reload_progress,false,near_cover and movement_amount<.13 and not is_aiming)
	if touch.aim_id>=0:fire_weapon()
	elif mouse_fire or Input.is_physical_key_pressed(KEY_F):fire_weapon()
	aiming_light.position=actor.position+Vector3(0,1.65,0)
	aiming_light.look_at(aiming_light.position+aim*6+Vector3(0,-1.05,0),Vector3.UP)
	update_aim_display()
	world.tick(actor.position,target_point(),delta)
	battle_fx.atmosphere(actor.position,delta)
	# Slow light changes suggest cloud cover and unstable ship power without
	# changing readability or introducing abrupt strobing.
	if active_stage==0:sun.light_energy=1.15+.09*sin(elapsed*.42)+.035*sin(elapsed*1.15)
	elif active_stage==2:sun.light_energy=.78+.038*sin(elapsed*.8)
	update_exploration()
	world.update_story_objects(actor.position)
	update_team(delta)
	update_enemies(delta)
	update_projectiles(delta)
	update_tactics(delta)
	update_effects(delta)
	update_mission(delta)
	if mode=="play":
		update_story_radio(delta)
		update_hud()
		if hp<=0 or squad_hp<=0: mission_failed()
func actor_move(from: Vector3,to: Vector3) -> Vector3:
	var proposed=world.move_pos(from,to)
	var step=Combat.flat(proposed-from)
	# Slide along the creature body rather than walk through it. If surrounded,
	# movement away or sideways is always allowed.
	for e in enemies:
		if e.dead:continue
		var center:Vector3=e.node.position
		var radius=.43+e.node.scale.x*.53
		var old=Combat.flat(from-center)
		var next=Combat.flat(from+step-center)
		if old.length()>.025 and next.length()<radius and next.length()<old.length():
			var outward=old.normalized()
			step-=outward*minf(0.0,step.dot(outward))
	return world.move_pos(from,from+step)

func reload_weapon() -> void:
	if mode=="play" and reload_time<=0 and ammo<weapon.mag and reserve>0:
		reload_time=weapon.reload
		play_sound("reload")
# Both HUD and live bullets use these same wall/monster intersection routines.
func trace_ray(origin: Vector3,dir: Vector3,reach: float) -> Dictionary:
	dir=Combat.flat(dir).normalized()
	var wall=world.shot_limit(origin,dir,reach)
	var nearest=wall
	var chosen: Dictionary={}
	for e in enemies:
		if e.dead or e.hp<=0 or not is_instance_valid(e.node):continue
		# Contact uses the actual oriented creature dimensions, including elites.
		var dist=Combat.enemy_entry(origin,dir,e)
		if dist<=nearest and world.line_clear(origin,origin+dir*dist,.0):
			chosen=e;nearest=dist
	return {"start":origin,"end":origin+dir*nearest,"enemy":chosen,"blocked":chosen.is_empty() and wall<reach-.03,"distance":nearest}

func weapon_ray(n: Node3D,facing: Vector3,distance: float,reach: float,spread: float=0.0) -> Dictionary:
	var muzzle_node=n.get_node_or_null("Body/Gun/Muzzle")
	var muzzle: Vector3=muzzle_node.global_position if is_instance_valid(muzzle_node) else n.position+Vector3.UP*1.15+facing*.5
	var center=Vector3(n.position.x,muzzle.y,n.position.z)
	var prefix=Combat.flat(muzzle-center)
	# The arm and barrel may extend around a corner or into a creature.
	# Sweep from the body to the muzzle first, eliminating close-range blind spots.
	if prefix.length()>.02:
		var near=trace_ray(center,prefix.normalized(),prefix.length())
		if near.blocked or not near.enemy.is_empty():return near
	var target=center+facing*maxf(distance,.8)
	var dir=Combat.flat(target-muzzle)
	dir=dir.normalized() if dir.length()>.05 and dir.dot(facing)>.15 else facing
	dir=dir.rotated(Vector3.UP,spread)
	return trace_ray(muzzle,dir,reach)

func update_aim_display() -> void:
	var ray=weapon_ray(actor,aim,aim_distance,float(weapon.range))
	aim_target=ray.enemy
	var active=directional_input or OS.has_feature("mobile") or touch.move_id>=0 or touch.aim_id>=0 or mouse_seen or Input.is_physical_key_pressed(KEY_F)
	aim_laser.visible=active
	if active:
		var begin:Vector3=ray.start;var finish:Vector3=ray.end
		var line=Combat.flat(finish-begin)
		# Keep the sight near the cursor/thumb intent unless an enemy or wall
		# stops it earlier. A shot can still travel farther if the path is open.
		var intended=actor.position+aim*aim_distance
		var showing_impact=true
		if line.length()>.001:
			var along=Combat.flat(intended-begin).dot(line.normalized())
			if along>.25 and along<line.length():
				finish=begin+line.normalized()*along;line=Combat.flat(finish-begin)
				showing_impact=false
		var color=Color("#91dcca") if not ray.enemy.is_empty() and showing_impact else (Color("#efac75") if ray.blocked and showing_impact else Color("#afccc8"))
		aim_laser.position=(begin+finish)*.5;aim_laser.position.y=.115
		aim_laser.scale.z=maxf(.025,line.length())
		aim_laser.rotation.y=atan2(line.x,line.z)
		aim_laser.material_override=M.mat(Color(color,.68),0,.75)
		touch.reticle=camera.unproject_position(finish)
		touch.reticle_color=color;touch.reticle_size=8.0+recoil*4.0
	touch.reticle_visible=active
	touch.queue_redraw()

func fire_weapon() -> void:
	if mode!="play" or fire_cd>0 or reload_time>0:return
	if ammo<=0:
		reload_weapon()
		if reserve==0:hint.text="Sem munição. Use a lâmina térmica ou recolha suprimentos."
		return
	actor.rotation.y=atan2(-aim.x,-aim.z)
	Pose.prepare_fire(actor)
	ammo-=1;fire_cd=float(weapon.delay)
	play_sound(["shot","shotgun","smg","carbine"][int(actor_cfg.weapon)])
	var spread=float(weapon.spread)*(1+movement_amount*.32+recoil*.40)
	var pellets=int(weapon.pellets)
	for i in range(pellets):
		var angle=0.0
		if pellets>1:angle=0.0 if i==0 else (float((i+1)/2)/2.0)*spread*(-1 if i%2==1 else 1)
		elif recoil>.12 or movement_amount>.15:angle=rng.randf_range(-spread,spread)
		var ray=weapon_ray(actor,aim,aim_distance,float(weapon.range),angle)
		var amount=float(weapon.damage)
		apply_shot(ray,amount,false,-1)
	var muzzle=actor.get_node_or_null("Body/Gun/Muzzle")
	if muzzle:
		var start=Vector3(actor.position.x,muzzle.global_position.y,actor.position.z)
		var offset=Combat.flat(muzzle.global_position-start)
		var end=start+offset.normalized()*minf(offset.length(),world.shot_limit(start,offset.normalized(),offset.length()))
		muzzle_flash(end,aim,int(actor_cfg.weapon)==1)
		battle_fx.casing(end,aim,int(actor_cfg.weapon)==1)
	recoil=minf(1.2,recoil+[.29,.72,.20,.40][int(actor_cfg.weapon)])
	Pose.kick(actor)

func apply_shot(ray: Dictionary,damage: float,ally: bool,source: int=-1) -> bool:
	var origin: Vector3=ray.start;var finish: Vector3=ray.end
	var vec=finish-origin
	if vec.length()>.02:
		var beam=M.limb(scene_world,origin,finish,.022 if ally else .033,M.mat(Color("#f6cf91") if not ally else Color("#83d6ce"),0,1.65))
		beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		effects.append({"node":beam,"time":.055})
	if not ray.enemy.is_empty() and ray.enemy.hp>0:
		var e: Dictionary=ray.enemy
		var rel=Combat.flat(finish-e.node.position).rotated(Vector3.UP,-e.node.rotation.y)
		var critical=rel.z<-.48*e.node.scale.z and e.kind!=3
		var factor=Tactics.shot_factor(e.role,rel/e.node.scale)
		if e.role=="guard":
			critical=factor>1.0
			if factor<1.0:battle_fx.metal(finish,vec.normalized())
		damage_enemy(e,damage*factor*(1.18 if critical and e.role!="guard" else 1.0),source,finish,vec.normalized())
		if not profile.get("blood",true):sparks(finish,Color("#ffca78") if critical else Color("#b5e5a2"))
		if not ally and is_instance_valid(touch):
			touch.show_hit(camera.unproject_position(finish),e.dead,critical)
		return true
	if ray.blocked:
		sparks(finish,Color("#b8bdc2"));battle_fx.metal(finish,vec.normalized())
		play_spatial("metal",finish,-23.0)
	return false

func shoot(origin: Vector3,dir: Vector3,reach: float,damage: float,ally: bool) -> void:
	apply_shot(trace_ray(origin,dir,reach),damage,ally)

func damage_enemy(e: Dictionary, damage: float, source: int=-1,impact: Vector3=Vector3.INF,direction: Vector3=Vector3.ZERO) -> void:
	if e.dead:return
	if e.kind==3 and not queen_injured:damage*=.54
	if e.kind==3 and queen_injured and charges.size()<2:damage*=.12
	if e.kind==3 and charges.size()==2 and blast_timer>0:damage*=.35
	var fresh_hit=float(e.hit_time)<=.10
	e.hp-=damage
	e.hit_time=.24;e.target_id=source;e.retarget=1.15
	if e.kind!=3:
		e.stagger=maxf(float(e.stagger),.11 if not e.elite else .05)
		if e.state=="windup" and damage>=40 and not e.elite:
			enemy_recover(e,.40)
	if is_instance_valid(e.tag):
		e.tag.visible=true;e.tag.text="%s  %d%%"%[enemy_title(e.kind,e.role,e.elite),maxi(0,int(100*e.hp/e.max_hp))]
	if e.kind==3 and (not queen_injured or charges.size()<2 or blast_timer>0):e.hp=maxf(26,e.hp)
	if e.kind==3 and e.hp<=e.max_hp*.55 and not queen_injured:
		queen_injured=true
		for t in team:
			if t.id==3:
				t.injured=true;t.tag.text="NERIS · FERIDA"
				if is_instance_valid(battle_fx):battle_fx.fluid(t.node.position+Vector3.UP*.5,t.node.position-e.node.position,BattleFX.HUMAN_BLOOD,45.0,t.node.position,true)
				play_spatial("hit",t.node.position,-15.0)
		hint.text="Neris: minhas pernas!  ·  Brek: Precisamos das cargas. Eu distraio a rainha!"
		create_charges()
	var body:Vector3=e.node.position
	var at=impact if impact.is_finite() else body+Vector3.UP*(.85 if e.kind!=3 else 1.7)
	# Logical hit volumes are evaluated in XZ; place fluids at the actual
	# creature body's height instead of the soldier's muzzle height.
	at.y=clampf(at.y,.18,body.y+(2.45 if e.kind==3 else float(e.node.scale.y)*1.23))
	if direction.length_squared()<.01 and is_instance_valid(actor):direction=body-actor.position
	if is_instance_valid(battle_fx):
		if fresh_hit or e.hp<=0:battle_fx.enemy_fluid(int(e.kind),at,direction,damage,body,e.hp<=0)
		else:battle_fx.particle(at,direction.normalized()*1.7+Vector3.UP, BattleFX.BLOOD[e.kind],Vector3(.08,.14,.08),.35,true,true)
	if fresh_hit or e.hp<=0:play_spatial("flesh",at,-17.5)
	if e.hp<=0:
		hits+=1;campaign_kills+=1
		clear_warning(e)
		e.tag.hide()
		play_spatial("queen" if e.kind==3 else "creature",body,-22.0)
		e["dead"]=true
		# The body collapses and remains as a non-interactive scene prop.
		effects.append({"node":e.node,"time":.70,"collapse":true,"duration":.70})
func melee() -> void:
	if mode!="play" or melee_cd>0:return
	melee_cd=.88
	Pose.trigger(actor,"melee",.52)
	play_sound("blade")
	for e in enemies:
		if e.hp>0 and actor.position.distance_to(e.node.position)<(3.6 if e.kind==3 else 2.35) and world.line_clear(actor.position,e.node.position,.1):
			damage_enemy(e,46,-1,e.node.position+Vector3.UP*.75,e.node.position-actor.position)
	var mesh=TorusMesh.new()
	mesh.inner_radius=1.4;mesh.outer_radius=1.62
	var fx=M.shape(scene_world,mesh,actor.position+Vector3(0,.9,0),M.mat(Color("#f5aa55"),0,1.4))
	effects.append({"node":fx,"time":.18})
func tactical_ring(parent: Node3D,at: Vector3,radius: float,col: Color) -> MeshInstance3D:
	var ring=TorusMesh.new()
	ring.inner_radius=radius*.91;ring.outer_radius=radius;ring.rings=32;ring.ring_segments=6
	var n=M.shape(parent,ring,at,M.mat(col,0,.65))
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func throw_grenade() -> void:
	if mode!="play" or grenade_stock<=0 or grenade_cd>0 or reload_time>0:return
	var dir=Combat.flat(aim).normalized()
	if dir.length_squared()<.1:return
	# Land on the near side of blockers. Neither throw nor blast tunnels through.
	var origin:Vector3=actor.position
	var limit=world.shot_limit(origin,dir,9.0)
	var target=origin+dir*maxf(0.0,limit-.45)
	if not world.is_open(target,.10):target=origin
	grenade_stock-=1;grenade_cd=1.2;fire_cd=maxf(fire_cd,.55)
	Pose.trigger(actor,"grenade",.55)
	var n=M.ellipsoid(scene_world,origin+Vector3.UP*1.25,Vector3(.17,.22,.17),M.mat(Color("#60796c"),.45),12)
	M.box(n,Vector3(0,.13,0),Vector3(.10,.07,.10),M.mat(Color("#ffc27a"),.10,1.5))
	var warning=tactical_ring(scene_world,target+Vector3.UP*.06,GRENADE_RADIUS,Color(.98,.69,.28,.66))
	grenades.append({"node":n,"warning":warning,"origin":origin,"target":target,"time":0.0})
	play_sound("confirm")
	save_checkpoint()
	radio("DARIAN · Granada! Avançando após a explosão.",true)

func activate_field() -> void:
	if mode!="play" or field_cd>0:return
	field_time=FIELD_DURATION;field_cd=FIELD_COOLDOWN
	field_ring.show();play_sound("confirm")
	save_checkpoint()
	radio("BARREIRA CINÉTICA · Impactos reduzidos por 5 segundos.",true)

func activate_boost() -> void:
	if mode!="play" or boost_cd>0:return
	boost_time=BOOST_DURATION;boost_cd=BOOST_COOLDOWN
	boost_ring.show();play_sound("confirm")
	save_checkpoint()
	radio("IMPULSO BIOMECÂNICO · Mobilidade ampliada por 4 segundos.",true)

func update_tactics(delta: float) -> void:
	grenade_cd=maxf(0,grenade_cd-delta)
	field_time=maxf(0,field_time-delta);field_cd=maxf(0,field_cd-delta)
	boost_time=maxf(0,boost_time-delta);boost_cd=maxf(0,boost_cd-delta)
	field_ring.visible=field_time>0;boost_ring.visible=boost_time>0
	for i in range(grenades.size()-1,-1,-1):
		var g=grenades[i]
		g.time+=delta
		var t=clampf(float(g.time)/.72,0,1)
		g.node.position=g.origin.lerp(g.target,t)+Vector3.UP*(1.25*(1.0-t)+2.5*sin(PI*t)+.08)
		g.node.rotation.x+=delta*8.0
		if t>=1.0:
			detonate_grenade(g.target)
			g.node.queue_free();g.warning.queue_free();grenades.remove_at(i)

func detonate_grenade(at: Vector3) -> void:
	for e in enemies:
		if e.dead:continue
		var dist=Combat.flat(e.node.position-at).length()
		if dist<=GRENADE_RADIUS and world.line_clear(at,e.node.position,.05):
			damage_enemy(e,95.0*lerpf(1.0,.38,dist/GRENADE_RADIUS),-1,e.node.position+Vector3.UP*.60,e.node.position-at)
			if not e.dead and e.kind!=3:e.stagger=maxf(float(e.stagger),.6)
	# Conventional damage still passes through the queen's story-state guard.
	var ring=tactical_ring(scene_world,at+Vector3.UP*.10,GRENADE_RADIUS*.50,Color(1.0,.60,.19,.85))
	effects.append({"node":ring,"time":.32,"expand":3.0})
	muzzle_flash(at+Vector3.UP*.42,Vector3.UP,true)
	battle_fx.explosion(at)
	sparks(at+Vector3.UP*.4,Color("#e6a86a"))
	play_spatial("blast",at,-9.0)

func muzzle_flash(at: Vector3,dir: Vector3=Vector3.FORWARD,heavy: bool=false) -> void:
	var facing=dir.normalized()
	if facing.length_squared()<.01:facing=Vector3.FORWARD
	var core=M.ellipsoid(scene_world,at+facing*.17,Vector3(.15,.15,.46)*(1.35 if heavy else 1.0),M.mat(Color("#fff1c4"),0,3.5),8)
	core.quaternion=Quaternion(Vector3.BACK,facing)
	core.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	effects.append({"node":core,"time":.065,"expand":1.8})
	var halo=M.ellipsoid(scene_world,at+facing*.10,Vector3(.31,.27,.55),M.mat(Color(1.0,.52,.15,.32),0,1.5),8)
	halo.quaternion=core.quaternion;halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	effects.append({"node":halo,"time":.05,"expand":3.0})
	var l=OmniLight3D.new();l.position=at;l.light_color=Color("#ffe0ac");l.light_energy=3.1 if heavy else 2.3;l.omni_range=5 if heavy else 3.8
	scene_world.add_child(l);effects.append({"node":l,"time":.075})
func sparks(at: Vector3,col: Color=Color("#ffbb76")) -> void:
	for i in range(4):
		var vel=Vector3(rng.randf_range(-2.7,2.7),rng.randf_range(.55,3.4),rng.randf_range(-2.7,2.7))
		var fx=M.limb(scene_world,at,at+vel.normalized()*.21,.033,M.mat(col,0,1.45))
		fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
			if fx.has("collapse"):
				Pose.alien_collapse(fx.node,clampf(1.0-float(fx.time)/float(fx.duration),0,1))
		if effects[i].time<=0:
			if is_instance_valid(effects[i].node):
				if effects[i].has("collapse") and is_instance_valid(battle_fx):
					Pose.alien_collapse(effects[i].node,1.0);battle_fx.retain_corpse(effects[i].node)
				else:effects[i].node.queue_free()
			effects.remove_at(i)
	if is_instance_valid(battle_fx):battle_fx.tick(delta)
func radio(message: String,urgent: bool=false) -> void:
	if combat_radio_cd>0 and not urgent:return
	if is_instance_valid(hint):hint.text=message
	combat_radio_cd=4.5

# Story dialogue runs on the existing non-interactive communicator. Combat
# messages always take precedence, and the entire transcript is archived.
func queue_story_dialogue(key: String,lines: Array,title: String,priority: bool=false) -> bool:
	if key in dialogue_seen or lines.is_empty():return false
	dialogue_seen.append(key)
	if priority:
		# An explicitly requested exchange comes before background chatter.
		if not dialogue_line.is_empty() and dialogue_left>0 and dialogue_total-dialogue_left<2.3:
			dialogue_queue.append(dialogue_line)
		dialogue_line="";dialogue_left=0.0;dialogue_total=0.0
		for i in range(lines.size()-1,-1,-1):
			dialogue_queue.push_front(str(lines[i][0])+" · "+str(lines[i][1]))
	else:
		for line in lines:dialogue_queue.append(str(line[0])+" · "+str(line[1]))
	profile.journal["talk:%d:%s"%[active_stage,key]]=make_journal_entry(title,FieldStory.transcript(lines),"dialogue")
	return true

func queue_arrival(id: int) -> bool:
	if not FieldStory.ARRIVAL[active_stage].has(id):return false
	return queue_story_dialogue("arrive:%d"%id,FieldStory.ARRIVAL[active_stage][id],world.room_name(id))

func update_story_radio(delta: float) -> void:
	if not is_instance_valid(hint):return
	# All warnings and discoveries already write to hint.text. Detect them
	# without changing their semantics, postpone a cut-off line and hold it.
	if hint.text!=dialogue_last_hint:
		if not dialogue_line.is_empty() and dialogue_left>0 and dialogue_total-dialogue_left<2.3:
			dialogue_queue.push_front(dialogue_line)
		dialogue_line="";dialogue_left=0.0;dialogue_total=0.0
		dialogue_last_hint=hint.text;dialogue_hold=3.0
	dialogue_hold=maxf(0.0,dialogue_hold-delta)
	# Quiet breaks between waves are also useful for short conversations.
	# The next enemy warning interrupts the line, never the other way around.
	var safe_break=not wave_active and not side_active or reinforcement_delay>2.0
	if not safe_break or not enemies.is_empty() or dialogue_hold>0:return
	if dialogue_left>0:
		dialogue_left=maxf(0.0,dialogue_left-delta)
		if dialogue_left>0:return
		dialogue_line=""
	while not dialogue_queue.is_empty():
		var line:String=dialogue_queue.pop_front()
		# Story-specific injury in Veldran is permanent for the chapter.
		var engineer=ally_record(3)
		if line.begins_with("NERIS · ") and not engineer.is_empty() and engineer.injured:continue
		dialogue_line=line
		dialogue_left=clampf(1.7+float(line.length())*.042,3.0,6.4)
		dialogue_total=dialogue_left
		hint.text=line;dialogue_last_hint=line
		break

func nearby_conversation() -> Dictionary:
	var best=2.65
	var result: Dictionary={}
	if wave_active or side_active or not enemies.is_empty():return result
	for t in team:
		if t.down or t.injured or not FieldStory.CREW_TALK[active_stage].has(t.id) or ("crew:%d"%int(t.id)) in dialogue_seen:continue
		var distance=actor.position.distance_to(t.node.position)
		if distance<best and world.line_clear(actor.position,t.node.position,.1):
			best=distance;result=t
	return result

func get_context_action() -> Dictionary:
	if not is_instance_valid(actor) or not is_instance_valid(world):return {"text":"INTERAGIR","enabled":false}
	if not nearby_downed().is_empty():return {"text":"SOCORRER","enabled":true}
	var item=world.nearby_story_object(actor.position)
	if item.is_empty():
		return {"text":"CONVERSAR","enabled":true} if not nearby_conversation().is_empty() else {"text":"INTERAGIR","enabled":false}
	var label={"relay":"MAPEAR","repair":"REPARAR","medical":"TRATAR","sample":"COLETAR","inspect":"EXAMINAR"}.get(item.kind,"EXAMINAR")
	return {"text":label,"enabled":true}

func interact_context() -> void:
	if mode!="play":return
	if not nearby_downed().is_empty():
		assist_teammate();return
	var item=world.nearby_story_object(actor.position)
	if item.is_empty():
		var mate=nearby_conversation()
		if not mate.is_empty():
			var name=CREW[mate.id].get_slice(" ",0)
			queue_story_dialogue("crew:%d"%int(mate.id),FieldStory.CREW_TALK[active_stage][mate.id],"Conversa com "+name,true)
			radio("CONVERSA · "+name,true);save_checkpoint();update_hud()
		return
	if item.kind=="repair" and shield>=max_shield-.01:
		radio("BLINDAGEM COMPLETA · estojo preservado para quando necessário.",true);return
	if item.kind=="medical" and hp>=99.99:
		radio("INTEGRIDADE COMPLETA · material preservado para quando necessário.",true);return
	var title=str(item.title)
	var message="REGISTRO RECUPERADO · "+title
	var lines:Array=item.lines.duplicate(true)
	if item.kind=="relay":
		var added=0
		for link in world.room_links:
			var other=-1
			if int(link[0])==int(item.room):other=int(link[1])
			elif int(link[1])==int(item.room):other=int(link[0])
			if other>=0 and other not in visited_rooms and other not in surveyed_rooms:
				surveyed_rooms.append(other);added+=1
		message="MAPA ATUALIZADO · %d setores adjacentes cartografados."%added
	elif item.kind=="repair":
		shield=minf(max_shield,shield+22.0);message="REPARO DE CAMPO · blindagem parcialmente restaurada."
		var engineer=ally_record(3)
		if not engineer.is_empty() and engineer.injured:lines=[["DARIAN","Reforcei a blindagem com as ferramentas disponíveis."]]
	elif item.kind=="medical":
		hp=minf(100,hp+15.0);message="SUPORTE MÉDICO · integridade parcialmente restaurada."
	inspected_objects.append(str(item.key))
	world.mark_story_used(str(item.key))
	profile.journal["object:%d:%s"%[active_stage,item.key]]=make_journal_entry(title,item.text,"evidence")
	queue_story_dialogue("object:%s"%item.key,lines,"Inspeção · "+title,true)
	Pose.trigger(actor,"order",.58);play_sound("confirm")
	radio(message,true);save_checkpoint();update_hud()

func ally_skill_cd(t: Dictionary) -> float:
	return float(t.special_cd if t.id<=2 else t.support_cd)

func crew_feedback(t: Dictionary,message: String,urgent: bool=false) -> void:
	var line=CREW[t.id].get_slice(" ",0).to_upper()+" · "+message
	squad_events.append(line)
	if squad_events.size()>5:squad_events.pop_front()
	radio(line,urgent)

func set_ally_order(id: int,order: String) -> bool:
	if mode not in ["play","command"]:return false
	var t=ally_record(id)
	if t.is_empty() or t.down or t.injured or order not in Squad.choices(id):return false
	t.order=order;t.hold=t.node.position
	var replies={
		Squad.AUTO:"Entendido. Seguindo a ordem geral.",
		Squad.FOLLOW:"Vou acompanhar você, Darian.",
		Squad.HOLD:"Posição marcada. Estou mantendo o setor.",
		Squad.FOCUS:"Alvo de Darian é a prioridade.",
		Squad.GUARD:"Deixa os especialistas comigo.",
		Squad.SUPPORT:"Ficarei próximo para prestar apoio."
	}
	crew_feedback(t,replies[order],true)
	save_checkpoint()
	return true

func request_ally_skill(id: int) -> bool:
	if mode not in ["play","command"]:return false
	var t=ally_record(id)
	if t.is_empty() or t.down or t.injured or ally_skill_cd(t)>0 or t.pending>0 or t.special_time>0:return false
	t.pending=12.0
	crew_feedback(t,"Solicitação recebida. Preparando "+str(Squad.SKILLS[id].title).to_lower()+".",true)
	return true

func close_team_command() -> void:
	if mode!="command":return
	if is_instance_valid(command_panel):
		ui.remove_child(command_panel);command_panel.queue_free()
	command_panel=null
	if is_instance_valid(command_shade):
		ui.remove_child(command_shade);command_shade.queue_free()
	command_shade=null;mode="play";update_hud()

func show_team_command() -> void:
	if mode!="play":return
	clear_play_touches();mode="command"
	command_shade=ColorRect.new()
	command_shade.color=Color(.025,.05,.08,.83)
	command_shade.mouse_filter=Control.MOUSE_FILTER_STOP
	command_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(command_shade)
	build_team_command()

func build_team_command(scroll_y: int=0) -> void:
	if mode!="command":return
	if is_instance_valid(command_panel):
		ui.remove_child(command_panel);command_panel.queue_free()
	command_panel=panel(ui,.035,.045,.965,.955,Vector4.ZERO,.98)
	command_panel.mouse_filter=Control.MOUSE_FILTER_STOP
	var v=layout(command_panel,0,0,1,1,Vector4(15,13,-15,-13))
	v.add_theme_constant_override("separation",7)
	section_tag(v,"COMANDO  //  CANAL TÁTICO")
	text_label(v,"EQUIPE DE CAMPO",27,UI.TEXT)
	text_label(v,"Operação suspensa · ordens individuais prevalecem sobre a geral.",13,UI.MUTED)
	var group=HBoxContainer.new();group.add_theme_constant_override("separation",5);v.add_child(group)
	for i in range(ORDERS.size()):
		var b=button(group,ORDERS[i],func():
			squad_order=i
			if i==1:hold_position=actor.position
			radio("DARIAN · Ordem geral: "+ORDERS[i].to_lower()+".",true)
			build_team_command()
		,squad_order==i,37)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",12)
	var scroll=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;v.add_child(scroll)
	var list=VBoxContainer.new();list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",11);scroll.add_child(list)
	for t in team:
		var id=int(t.id);var unavailable=t.down or t.injured
		var card=PanelContainer.new();card.add_theme_stylebox_override("panel",style(Color("#172933"),Color("#38555b"),1,5));list.add_child(card)
		var lines=VBoxContainer.new();lines.add_theme_constant_override("separation",5);card.add_child(lines)
		var name_row=HBoxContainer.new();lines.add_child(name_row)
		var photo=TextureRect.new()
		photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;photo.custom_minimum_size=Vector2(48,48);photo.mouse_filter=Control.MOUSE_FILTER_IGNORE
		# Use the established role glyph rather than claiming group artwork is an individual portrait.
		photo.texture=UI.icon("squad" if id<=2 else ("health" if id==4 else "shield"),UI.CYAN)
		photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		name_row.add_child(photo)
		var info=VBoxContainer.new();info.size_flags_horizontal=Control.SIZE_EXPAND_FILL;name_row.add_child(info)
		text_label(info,CREW[id].to_upper(),18,UI.TEXT)
		text_label(info,ROLES[id]+"  •  "+("FERIDA" if t.injured else ("ABATIDO" if t.down else "%d%% VIDA"%int(t.hp))),12,UI.DANGER if unavailable else UI.MUTED)
		var gauge=bar(lines,UI.DANGER if unavailable else Color("#8cdbb4"),100,5);gauge.value=t.hp
		if unavailable:
			text_label(lines,"Ferimento da história: evacuação necessária." if t.injured else "Aproxime-se e use INTERAGIR para socorrer.",13,UI.AMBER)
			continue
		var selector=HBoxContainer.new();selector.add_theme_constant_override("separation",5);lines.add_child(selector)
		var order_caption=text_label(selector,"ORDEM",12,UI.MUTED)
		order_caption.autowrap_mode=TextServer.AUTOWRAP_OFF
		order_caption.custom_minimum_size.x=58
		order_caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var options=OptionButton.new();options.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		options.custom_minimum_size.y=35;options.add_theme_font_size_override("font_size",13)
		var choices=Squad.choices(id)
		for order in choices:options.add_item(Squad.ORDERS[order])
		options.select(choices.find(t.order));selector.add_child(options)
		options.item_selected.connect(func(index):
			var y=scroll.scroll_vertical
			set_ally_order(id,choices[index]);build_team_command.call_deferred(y)
		)
		var skill=Squad.SKILLS[id]
		text_label(lines,skill.title,14,UI.CYAN)
		text_label(lines,skill.desc,12,UI.MUTED)
		var cd=ally_skill_cd(t)
		var label="SOLICITAR HABILIDADE"
		if t.pending>0:label="SOLICITADA"
		elif t.special_time>0:label="ATIVA · %ds"%ceili(t.special_time)
		elif cd>0:label="RECARGA · %ds"%ceili(cd)
		var ability=button(lines,label,func():
			var y=scroll.scroll_vertical
			request_ally_skill(id);build_team_command.call_deferred(y)
		,cd<=0 and t.pending<=0,35)
		ability.add_theme_font_size_override("font_size",13)
		ability.disabled=cd>0 or t.pending>0 or t.special_time>0
	if not squad_events.is_empty():
		section_tag(list,"ÚLTIMAS COMUNICAÇÕES",UI.AMBER)
		for event in squad_events:text_label(list,event,12,UI.MUTED)
	button(v,"VOLTAR À MISSÃO",close_team_command,true,45)
	scroll.set_deferred("scroll_vertical",scroll_y)

# Only living, nearby Galen grants a bounded defensive bonus.
func covered_by_galen(at: Vector3) -> bool:
	var galen=ally_record(2)
	return not galen.is_empty() and not galen.injured and not galen.down and galen.special_time>0 and galen.node.position.distance_to(at)<=5.0 and world.line_clear(galen.node.position,at,.08)

func support_target(t: Dictionary) -> Dictionary:
	var best: Dictionary={};var score=-1.0
	for other in team:
		if other==t or other.injured:continue
		if other.node.position.distance_to(t.node.position)>5.5 or not world.line_clear(t.node.position,other.node.position,.12):continue
		var priority=1000.0 if other.down else 100.0-float(other.hp)
		if (other.down or other.hp<80) and priority>score:score=priority;best=other
	return best

func execute_requested_skill(t: Dictionary) -> bool:
	if t.down or t.injured or t.pending<=0 or ally_skill_cd(t)>0:return false
	var id=int(t.id);var n: Node3D=t.node
	if id<=2:
		t.special_time=5.0 if id==1 else 6.0
		t.special_cd=float(Squad.SKILLS[id].cooldown)
	elif id==3:
		if n.position.distance_to(actor.position)>5.5 or not world.line_clear(n.position,actor.position,.12):return false
		if shield<max_shield-5:shield=minf(max_shield,shield+20)
		elif reserve<int(weapon.mag*3):reserve=mini(int(weapon.reserve*2),reserve+int(weapon.mag))
		else:return false
		t.support_cd=32.0
	elif id==4:
		var target=support_target(t)
		if not target.is_empty() and target.down:
			target.down=false;target.hp=30.0;target.support_cd=maxf(float(target.support_cd),15.0)
			crew_feedback(t,"Estabilizei "+CREW[target.id].get_slice(" ",0)+".",true)
		elif hp<87 and n.position.distance_to(actor.position)<5.5 and world.line_clear(n.position,actor.position,.12):
			hp=minf(100,hp+14)
		elif not target.is_empty():target.hp=minf(100,float(target.hp)+18)
		else:return false
		t.support_cd=28.0;refresh_squad_health()
	t.pending=0.0
	Pose.trigger(n,"support" if id>=3 else "order",.65)
	crew_feedback(t,str(Squad.SKILLS[id].title)+" em execução.",true)
	save_checkpoint()
	return true

func refresh_squad_health() -> void:
	var sum=0.0
	for t in team:sum+=float(t.hp)
	squad_hp=sum/maxi(1,team.size())

func heal_squad(amount: float,final_group: bool=false) -> void:
	for t in team:
		if t.injured:continue
		if final_group and t.down:
			t.down=false;t.hp=30.0
		elif not t.down:t.hp=minf(100,float(t.hp)+amount)
	refresh_squad_health()

func ally_record(id: int) -> Dictionary:
	for t in team:
		if t.id==id:return t
	return {}

func hurt_ally(t: Dictionary,damage: float,from: Vector3=Vector3.INF) -> void:
	if t.is_empty() or t.injured or t.down:return
	if covered_by_galen(t.node.position):damage*=.80
	t.hp=maxf(0,float(t.hp)-damage*(.72 if t.id<=2 else .83))
	Pose.hit(t.node)
	var direction=t.node.position-from if from.is_finite() else Vector3.FORWARD.rotated(Vector3.UP,t.node.rotation.y)
	if is_instance_valid(battle_fx):battle_fx.fluid(t.node.position+Vector3.UP*.87,direction,BattleFX.HUMAN_BLOOD,damage,t.node.position,t.hp<=0)
	play_spatial("hit",t.node.position,-18.0)
	if t.hp<=0:
		t.down=true;t.pending=0.0;t.special_time=0.0
		crew_feedback(t,"Sem mobilidade! Darian, preciso de ajuda!",true)
	elif t.hp<30 and t.reaction_cd<=0:
		t.reaction_cd=12.0;crew_feedback(t,"Integridade crítica. Preciso de cobertura.")
	refresh_squad_health()

func nearby_downed() -> Dictionary:
	var result: Dictionary={};var best=2.6
	if not is_instance_valid(actor):return result
	for t in team:
		if not t.down or t.injured:continue
		var dist=t.node.position.distance_to(actor.position)
		if dist<best and world.line_clear(actor.position,t.node.position,.1):result=t;best=dist
	return result

func assist_teammate() -> void:
	if mode!="play":return
	var t=nearby_downed()
	if t.is_empty():return
	t.down=false;t.hp=35.0;t.support_cd=15.0
	Pose.trigger(actor,"rescue",.65)
	refresh_squad_health()
	crew_feedback(t,"Obrigado, Darian. Estou de volta à formação.",true)

func cycle_squad_order() -> void:
	if mode!="play":return
	squad_order=(squad_order+1)%ORDERS.size()
	Pose.trigger(actor,"order",.58)
	if squad_order==1:hold_position=actor.position
	radio(["BREK · Reagrupando em formação.","BREK · Setor marcado. Protejam os pesquisadores.","GALEN / BREK · Concentrem fogo no alvo de Darian."][squad_order],true)
	if is_instance_valid(order_button):order_button.text=ORDERS[squad_order]

func combat_ally_target(t: Dictionary,reach: float) -> Dictionary:
	var n: Node3D=t.node
	var best: float=INF
	var selected: Dictionary={}
	var focus=aim_target
	if Squad.effective(t.order,squad_order)==Squad.FOCUS and not focus.is_empty() and not focus.dead and n.position.distance_to(focus.node.position)<reach and world.line_clear(n.position,focus.node.position,.08):
		return focus
	for e in enemies:
		if e.dead:continue
		var dist=n.position.distance_to(e.node.position)
		if dist>reach:continue
		if not world.line_clear(n.position,e.node.position,.06):continue
		var score=dist
		# Combatants intercept creatures approaching unarmed teammates.
		for ally in team:
			if ally.id>=3 and not ally.down and not ally.injured:
				if e.node.position.distance_to(ally.node.position)<3.7:score-=6.0 if Squad.effective(t.order,squad_order)==Squad.GUARD else (3.0 if squad_order!=1 else 5.0)
		if e.state=="windup":score-=1.3
		if score<best:best=score;selected=e
	return selected

func update_team(delta: float) -> void:
	if squad_order==1 and actor.position.distance_to(hold_position)>13.0:
		squad_order=0;radio("BREK · Distância excessiva. Voltando à formação.",true)
	var forward=formation_heading
	var right=forward.cross(Vector3.UP).normalized()
	for i in team.size():
		var t=team[i]
		var n: Node3D=t.node
		if t.injured or t.down:
			t.skill_ring.hide();t.pending=0.0;t.special_time=0.0
			t.tag.text=CREW[t.id].get_slice(" ",0)+(" · FERIDA" if t.injured else " · SOCORRO")
			t.tag.modulate=Color("#f7a17e");t.tag.position.y=.64
			Pose.soldier(n,delta,Vector3.ZERO,false,-1.0,true)
			# Preserve rescue: a downed soldier stays until helped or sector secured.
			continue
		var combatant=t.id<=2
		t.special_cd=maxf(0,float(t.special_cd)-delta)
		t.special_time=maxf(0,float(t.special_time)-delta)
		t.reaction_cd=maxf(0,float(t.reaction_cd)-delta)
		t.evade_cd=maxf(0,float(t.evade_cd)-delta)
		if t.order==Squad.HOLD and t.hold.distance_to(actor.position)>13.0:
			t.order=Squad.FOLLOW;crew_feedback(t,"Limite de escolta alcançado. Voltando à formação.")
		var own_order=Squad.effective(t.order,squad_order)
		var anchor=(t.hold if t.order==Squad.HOLD else hold_position) if own_order==Squad.HOLD else actor.position
		t.tag.position.y=2.28
		t.tag.modulate=Color("#9ddbd4") if combatant else Color("#d6c6a0")
		t.tag.text=CREW[t.id].get_slice(" ",0)+(" · REC" if t.reload>0 else (" · %d%%"%int(t.hp) if t.hp<60 else ""))
		var side=-1.0 if t.id==1 or t.id==3 else 1.0
		var desired=anchor+right*side*(2.1 if combatant else 1.45)+forward*(.9 if combatant else -3.1)
		if t.order==Squad.HOLD:desired=t.hold
		elif own_order==Squad.SUPPORT:desired=actor.position-forward*1.4+right*side*.9
		elif own_order==Squad.GUARD:
			var nearest: Dictionary={};var gap=INF
			for other in team:
				if other.id<3 or other.down or other.injured:continue
				var dist=actor.position.distance_to(other.node.position)
				if dist<gap:gap=dist;nearest=other
			if not nearest.is_empty():desired=nearest.node.position+forward*1.2+right*side*.8
		if t.pending>0 and t.id>=3:
			# A requested medical/engineering procedure moves the technician
			# toward the patient; never teleports or crosses a blocked route.
			var patient=actor.position
			if t.id==4:
				for other in team:
					if other.down and not other.injured:patient=other.node.position;break
			if patient.distance_to(actor.position)<13.0:desired=patient+right*side*.8;anchor=patient
		var focus_enemy: Dictionary={}
		var ally_weapon=M.STATS[int(profile.characters[t.id].weapon)]
		if combatant and not enemies.is_empty():
			focus_enemy=combat_ally_target(t,minf(16.0,float(ally_weapon.range)))
			if own_order==Squad.FOCUS and not focus_enemy.is_empty():
				var to_enemy=Combat.flat(focus_enemy.node.position-actor.position)
				desired=actor.position+right*side*1.8+to_enemy.limit_length(2.7)
		if not world.line_clear(anchor,desired,.35):desired=anchor+right*side*.55
		desired=world.nearest_open(desired,.35)
		desired=evade_hazard(t,desired)
		var dst=world.navigate(n.position,desired,.35)
		var diff=Combat.flat(dst-n.position)
		var speed=6.8 if diff.length()>4.0 else 5.3
		var old_position=n.position
		if diff.length()>.55:
			var v=diff.normalized()
			# Maintain separation, especially at corridor mouths.
			var separation=Vector3.ZERO
			for other in team:
				if other==t or other.down or other.injured:continue
				var apart=Combat.flat(n.position-other.node.position)
				if apart.length()>.02 and apart.length()<1.1:separation+=apart.normalized()*(1.1-apart.length())
			v=(v+separation.limit_length(.35)).normalized()
			n.position=world.move_pos(n.position,n.position+v*minf(speed*delta,diff.length()))
			n.rotation.y=atan2(-v.x,-v.z)
		t.cd=maxf(0,float(t.cd)-delta)
		t.support_cd=maxf(0,float(t.support_cd)-delta)
		if t.pending>0:
			if not execute_requested_skill(t):
				t.pending=maxf(0,float(t.pending)-delta)
				if t.pending<=0:crew_feedback(t,"Não consegui executar a solicitação. Aproxime-se ou tente novamente.")
		t.skill_ring.visible=t.special_time>0
		if t.special_time>0:t.tag.text=CREW[t.id].get_slice(" ",0)+(" · SUPRESSÃO" if t.id==1 else " · COBERTURA")
		elif t.pending>0:t.tag.text=CREW[t.id].get_slice(" ",0)+" · APOIO"
		if combatant:
			if t.reload>0:
				t.reload=maxf(0,float(t.reload)-delta)
				if t.reload==0:t.mag=int(ally_weapon.mag)
			if not focus_enemy.is_empty():
				var facing=Combat.flat(focus_enemy.node.position-n.position).normalized()
				n.rotation.y=atan2(-facing.x,-facing.z)
			var progress=1.0-float(t.reload)/(float(ally_weapon.reload)*1.25) if t.reload>0 else -1.0
			Pose.soldier(n,delta,(n.position-old_position)/maxf(delta,.001),not focus_enemy.is_empty(),progress)
			if not focus_enemy.is_empty():
				var dir=Combat.flat(focus_enemy.node.position-n.position).normalized()
				if t.cd<=0 and t.reload<=0:
					if t.mag<=0:
						t.reload=float(ally_weapon.reload)*1.25;play_spatial("reload",n.position,-26.0)
					else:
						var dist=n.position.distance_to(focus_enemy.node.position)
						Pose.prepare_fire(n)
						var ray=weapon_ray(n,dir,dist,float(ally_weapon.range),rng.randf_range(-.012,.012))
						var shot_hit=apply_shot(ray,float(ally_weapon.damage)*(.48 if focus_enemy.kind!=3 else .28),true,t.id)
						if t.id==1 and t.special_time>0 and shot_hit and not ray.enemy.is_empty() and ray.enemy.kind!=3 and not ray.enemy.dead:
							ray.enemy.stagger=maxf(float(ray.enemy.stagger),.20)
						play_spatial(["shot","shotgun","smg","carbine"][int(profile.characters[t.id].weapon)],n.position,-22.5)
						t.mag-=1;t.cd=(maxf(.28,float(ally_weapon.delay)*2.9)+rng.randf_range(0,.12))*(.65 if t.id==1 and t.special_time>0 else 1.0)
						var muzzle=n.get_node_or_null("Body/Gun/Muzzle")
						if muzzle:
							var glow=M.ellipsoid(scene_world,muzzle.global_position,Vector3(.14,.14,.22),M.mat(Color("#fff0c9"),0,2.5),8)
							glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
							effects.append({"node":glow,"time":.05})
							if world.is_open(muzzle.global_position):battle_fx.casing(muzzle.global_position,dir)
						Pose.kick(n)
		elif t.pending<=0 and t.support_cd<=0 and n.position.distance_to(actor.position)<5.5 and world.line_clear(n.position,actor.position,.12):
			if t.id==4 and hp<76:
				hp=minf(100,hp+9);t.support_cd=28.0
				Pose.trigger(n,"support",.72)
				crew_feedback(t,"Darian, apliquei um agente estabilizador.")
			elif t.id==4:
				for ally in team:
					if not ally.down and not ally.injured and ally.hp<55 and ally.node.position.distance_to(n.position)<5.5 and world.line_clear(n.position,ally.node.position,.12):
						ally.hp=minf(100,float(ally.hp)+12);t.support_cd=28.0;refresh_squad_health()
						Pose.trigger(n,"support",.72)
						crew_feedback(t,"Estabilizando "+CREW[ally.id].get_slice(" ",0)+".")
						break
			elif t.id==3 and shield<max_shield*.6:
				shield=minf(max_shield,shield+12);t.support_cd=32.0
				Pose.trigger(n,"support",.72)
				crew_feedback(t,"Reparo de campo na blindagem concluído.")
			elif t.id==3 and reserve<int(weapon.mag*1.5):
				reserve+=int(weapon.mag*.75);t.support_cd=32.0
				Pose.trigger(n,"support",.72)
				crew_feedback(t,"Transferindo munição de emergência.")
		if not combatant:Pose.soldier(n,delta,(n.position-old_position)/maxf(delta,.001))

func enemy_title(kind: int,role: String,elite: bool) -> String:
	return ENEMY_NAMES[kind]+(" · "+Tactics.NAMES[role] if role in Tactics.NAMES else "")+(" · ELITE" if elite else "")

func queen_caption() -> String:
	if not queen_injured:return "RAINHA / CARAPAÇA INTACTA"
	if charges.size()<2:return "RAINHA / CARGAS %d/2"%charges.size()
	if blast_timer>0:return "RAINHA / DETONAÇÃO"
	return "RAINHA / VULNERÁVEL"

func spawn_enemy(kind: int,position_at: Vector3,elite: bool=false,role: String="") -> void:
	if role.is_empty():role="queen" if kind==3 else ("spitter" if kind==4 and elite else "hunter")
	var n=M.alien(kind)
	V.contact(n,.83 if kind!=3 else .88)
	n.position=world.nearest_open(position_at,1.45 if kind==3 else .55)
	scene_world.add_child(n)
	var h=[48.,68.,130.,860.,96.][kind]
	if elite and kind!=3:
		n.scale*=1.18;h*=1.7
		var mark=M.ellipsoid(n,Vector3(0,.9,0),Vector3(.23,.11,.23),M.mat(Color("#ed784b"),.2,.7),10)
		mark.name="EliteMarker"
	var tag=Label3D.new()
	# Place health labels in world units independent of root's creature scale.
	tag.position=Vector3(0,(3.2 if kind==3 else 1.65)/n.scale.y,0)
	tag.scale=Vector3(1.0/n.scale.x,1.0/n.scale.y,1.0/n.scale.z)
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED;tag.font_size=26;tag.pixel_size=.014;tag.outline_size=6
	tag.modulate=Tactics.COLORS.get(role,Color("#f7cb8c"));tag.text=enemy_title(kind,role,elite)+" 100%";tag.visible=false;n.add_child(tag)
	if role in Tactics.COLORS:
		var tone=Tactics.COLORS[role]
		# Small anatomical markings distinguish roles at the tactical zoom.
		for sign_x in [-1,1]:
			var marker=M.ellipsoid(n,Vector3(sign_x*.30,.74,-.1),Vector3(.15,.09,.22),M.mat(tone,.35,.26),8)
			marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	enemies.append({"node":n,"kind":kind,"role":role,"attack_type":"charge","attack_index":0,"attack_target":-1,"hp":h,"max_hp":h,"cd":rng.randf_range(.6,1.4),"phase":rng.randf_range(0,TAU),"dead":false,"elite":elite,
		"state":"pursue","timer":0.0,"target_id":-1,"retarget":0.0,"hit_time":0.0,"stagger":0.0,"tag":tag,
		"warning":null,"attack_dir":Vector3(0,0,-1),"attack_origin":n.position,"attack_point":n.position,"landed":false,"ranged":role in ["spitter","corrosive"],"pose_pos":n.position})
func spawn_group(point: Vector3,room_id: int,count: int,secondary: bool=false) -> void:
	var angle_offset=rng.randf_range(0,TAU)
	for i in range(count):
		var a=i*TAU/maxi(count,1)+angle_offset
		var radius=5.6+float(i%3)*1.6
		var p=point+Vector3(cos(a)*radius,0,sin(a)*radius)
		if world.room_at(p)!=room_id:p=point+Vector3(cos(a)*4.2,0,sin(a)*4.2)
		var kind=0 if active_stage==0 else (1 if active_stage==1 and (i%3!=0 or stage_progress<2) else (2 if active_stage==1 else 4))
		var elite=not secondary and wave_round>1 and i%5==0
		spawn_enemy(kind,p,elite,Tactics.role_for(kind,i,wave_round,stage_progress,elite))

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
	heal_squad(18 if final_group else 7,final_group)
func clear_warning(e: Dictionary) -> void:
	if is_instance_valid(e.warning):e.warning.queue_free()
	e.warning=null

func enemy_recover(e: Dictionary,time: float) -> void:
	clear_warning(e);e.state="recover";e.timer=time;e.cd=.35

func threat_position(id: int) -> Vector3:
	if id<0:return actor.position
	var t=ally_record(id)
	if not t.is_empty() and not t.down and not t.injured:return t.node.position
	return actor.position

func choose_threat(e: Dictionary) -> void:
	var best=e.node.position.distance_to(actor.position)
	var selected=-1
	# Different creatures prefer different prey; guards can intercept them.
	for t in team:
		if t.down or t.injured:continue
		var dist=e.node.position.distance_to(t.node.position)
		if e.kind==3 and t.id>=3:continue
		var preference=-1.5 if t.id>=3 and int(e.phase*10)%3==0 else (1.5 if t.id>=3 else 0.15)
		if e.role=="flanker" and t.id>=3:preference-=3.2
		if e.role=="guard" and t.id>=3:preference+=2.6
		if not world.line_clear(e.node.position,t.node.position,.05):preference+=2.0
		if squad_order==1 and t.id<=2:preference-=1.6
		if dist+preference<best:best=dist+preference;selected=t.id
	e.target_id=selected;e.retarget=1.1

func enemy_move(e: Dictionary,dir: Vector3,distance: float) -> void:
	var n: Node3D=e.node
	var radius=1.45 if e.kind==3 else .55
	var moved=world.move_pos(n.position,n.position+dir*distance,radius)
	if e.kind!=3 or world.room_at(moved)==world.objective_rooms[-1]:n.position=moved

# Limit simultaneous attacks, not the number of enemies or waves.
func attack_slot(e: Dictionary) -> bool:
	if e.kind==3:return true
	var total=0;var same_target=0
	for other in enemies:
		if other==e or other.dead or other.kind==3 or other.state not in ["windup","strike"]:continue
		if other.ranged!=e.ranged:continue
		total+=1
		if other.attack_target==e.target_id:same_target+=1
	return total<(2 if e.ranged else 6) and same_target<(1 if e.ranged else 2)

func ground_warning(at: Vector3,radius: float,tone: Color) -> MeshInstance3D:
	var ring=TorusMesh.new()
	ring.inner_radius=.91;ring.outer_radius=1.0;ring.rings=32;ring.ring_segments=6
	var warning=M.shape(scene_world,ring,at+Vector3.UP*.09,M.mat(tone,0,1.2))
	warning.scale=Vector3(radius,1,radius);warning.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return warning

func charge_warning(at: Vector3,finish: Vector3,dir: Vector3) -> Node3D:
	var node=Node3D.new()
	scene_world.add_child(node);node.position=at
	var length=Combat.flat(finish-at).length()
	var stripe=M.box(node,dir*length*.5+Vector3.UP*.07,Vector3(3.6,.025,maxf(.1,length)),M.mat(Color(1,.23,.07,.32),0,.8))
	stripe.rotation.y=atan2(-dir.x,-dir.z)
	stripe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for pos in [at,finish]:
		var marker=ground_warning(pos,1.8,Color(1,.32,.16,.82))
		marker.reparent(node,true)
	return node

func sector_warning(at: Vector3,dir: Vector3,radius: float) -> Node3D:
	var mesh=ImmediateMesh.new()
	var material=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color=Color(1,.20,.07,.28)
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,material)
	for i in range(20):
		var a=lerpf(-PI/3,PI/3,float(i)/20)
		var b=lerpf(-PI/3,PI/3,float(i+1)/20)
		mesh.surface_add_vertex(Vector3.ZERO)
		mesh.surface_add_vertex(dir.rotated(Vector3.UP,a)*radius)
		mesh.surface_add_vertex(dir.rotated(Vector3.UP,b)*radius)
	mesh.surface_end()
	var node=M.shape(scene_world,mesh,at+Vector3.UP*.065,material)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func start_enemy_attack(e: Dictionary,focus: Vector3) -> void:
	var n: Node3D=e.node
	var dir=Combat.flat(focus-n.position).normalized()
	if dir.length_squared()<.01:dir=Vector3(0,0,-1).rotated(Vector3.UP,n.rotation.y)
	e.attack_dir=dir;e.attack_origin=n.position
	var kind=int(e.kind)
	var reach=[2.8,1.65,3.9,5.8,1.9][kind]
	e.attack_point=world.nearest_open(n.position+dir*minf(reach,Combat.flat(focus-n.position).length()),.1)
	e.timer=[.36,.48,.76,1.02,.45][kind]
	if e.ranged:e.timer=1.05 if e.role=="corrosive" else .8;e.attack_point=focus
	if kind==3:
		e.attack_type=Tactics.queen_attack(e.attack_index);e.attack_index+=1
		if e.attack_type=="charge":
			var reach_limit=world.shot_limit(n.position,dir,minf(5.8,Combat.flat(focus-n.position).length()))
			e.attack_point=n.position+dir*maxf(0,reach_limit-.13)
		elif e.attack_type=="sweep":e.timer=1.18;e.attack_point=n.position
		elif e.attack_type=="stomp":e.timer=1.40
		if queen_injured and charges.size()==2 and blast_timer<=0:e.timer*=.84
	e.state="windup";e.landed=false;e.attack_target=e.target_id
	n.rotation.y=atan2(-dir.x,-dir.z)
	# Each telegraph matches its locked attack; turning away can evade it.
	var radius=2.65 if kind==3 else (1.35 if kind==2 else .92)
	var tone=Color(1,.32,.16,.82)
	if e.ranged:radius=1.15;tone=Color("#b7e974")
	if e.role=="corrosive":radius=2.25
	if kind==3 and e.attack_type=="sweep":
		e.warning=sector_warning(e.attack_origin,dir,6.5)
	elif kind==3 and e.attack_type=="stomp":
		e.warning=ground_warning(e.attack_point,4.0,tone)
	elif kind==3:
		e.warning=charge_warning(e.attack_origin,e.attack_point,dir)
	else:e.warning=ground_warning(e.attack_point,radius,tone)
	if kind==3:
		var callout={"charge":"Investida! Saiam da trajetória!","sweep":"Mandíbulas! Afastem-se da frente!","stomp":"Impacto! Saiam do círculo!"}
		radio("BREK · "+callout[e.attack_type],true)
	play_spatial("queen" if kind==3 else "creature",n.position,-18.0 if kind==3 else -25.0)

func enemy_hit_near(e: Dictionary,at: Vector3,radius: float) -> bool:
	# Check a real swept hit radius and wall visibility, rather than unavoidable
	# damage triggered merely by entering a distance threshold.
	var n: Node3D=e.node
	var victim=-2;var best=radius
	var d=Combat.flat(actor.position-at).length()
	if d<best and world.line_clear(n.position,actor.position,.1):victim=-1;best=d
	for t in team:
		if t.down or t.injured:continue
		d=Combat.flat(t.node.position-at).length()
		if d<best and world.line_clear(n.position,t.node.position,.1):victim=t.id;best=d
	if victim==-2:return false
	var damage=[8.,10.,18.,33.,13.][e.kind]*(1.2 if e.elite else 1.0)
	if victim<0:hurt(damage,n.position)
	else:hurt_ally(ally_record(victim),damage,n.position)
	return true

# Area attacks resolve against the original marker, once, with cover respected.
func queen_danger(e: Dictionary,pos: Vector3) -> bool:
	var hit=false
	if e.attack_type=="charge":
		var along=clampf(Combat.flat(pos-e.attack_origin).dot(e.attack_dir),0,Combat.flat(e.attack_point-e.attack_origin).length())
		hit=Combat.flat(pos-(e.attack_origin+e.attack_dir*along)).length()<=1.8
	elif e.attack_type=="sweep":hit=Tactics.in_sector(e.attack_origin,e.attack_dir,pos,6.5,.5)
	else:hit=Combat.flat(pos-e.attack_point).length()<=4.0
	return hit and world.line_clear(e.attack_origin,pos,.08)

func squad_hazard(at: Vector3) -> bool:
	for p in acid_pools:
		if Combat.flat(at-p.at).length()<2.45 and world.line_clear(p.at,at,.08):return true
	for e in enemies:
		if e.kind==3 and not e.dead and (e.state=="windup" or (e.state=="strike" and not e.landed)) and queen_danger(e,at):return true
	return false

func evade_hazard(t: Dictionary,desired: Vector3) -> Vector3:
	var at:Vector3=t.node.position
	var threatened=squad_hazard(at)
	if not threatened and not squad_hazard(desired):
		t.evade_cd=0.0
		return desired
	if t.evade_cd>0 and world.line_clear(at,t.evade_goal,.35) and not squad_hazard(t.evade_goal):return t.evade_goal
	var best=at;var score=INF
	for radius in [2.8,4.8,6.6]:
		for i in range(12):
			var candidate=at+Vector3.FORWARD.rotated(Vector3.UP,float(i)*TAU/12.0)*radius
			if candidate.distance_to(actor.position)>13 or not world.line_clear(at,candidate,.35) or squad_hazard(candidate):continue
			var cost=radius+candidate.distance_to(desired)*.35
			if cost<score:score=cost;best=candidate
		if score<INF:break
	t.evade_goal=best;t.evade_cd=.35
	if threatened and t.reaction_cd<=0 and score<INF:
		t.reaction_cd=8.0;crew_feedback(t,"Área comprometida. Mudando de posição.")
	return best

func queen_area_attack(e: Dictionary) -> void:
	var targets=[{"id":-1,"node":actor}]
	for t in team:
		if not t.down and not t.injured:targets.append(t)
	for t in targets:
		var pos:Vector3=t.node.position
		if not queen_danger(e,pos):continue
		var damage=28.0 if e.attack_type=="sweep" else (33.0 if e.attack_type=="charge" else 38.0)
		if t.id<0:hurt(damage,e.attack_origin)
		else:hurt_ally(t,damage,e.attack_origin)
	if e.attack_type=="stomp":
		battle_fx.puff(e.attack_point,Vector3.UP*.3,1.2,Color(.65,.34,.22,.6),2.4)
		play_spatial("blast",e.attack_point,-20.0)

func spawn_acid(at: Vector3) -> void:
	at.y=0
	if not world.is_open(at,.1):return
	if acid_pools.size()>=8:
		acid_pools[0].node.queue_free();acid_pools.pop_front()
	var node=ground_warning(at,2.25,Color(.63,.95,.18,.8))
	var disk=CylinderMesh.new()
	disk.top_radius=2.19;disk.bottom_radius=2.19;disk.height=.025;disk.radial_segments=24
	var puddle=M.shape(node,disk,Vector3(0,-.05,0),M.mat(Color(.32,.57,.07,.40),.1,.35))
	puddle.scale=Vector3(1.0/2.25,1,1.0/2.25)
	puddle.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	acid_pools.append({"node":node,"at":at,"life":5.0,"tick":.65})

func update_acid(delta: float) -> void:
	# One hit per victim per tick even across overlapping pools.
	var hit_ids=[]
	for i in range(acid_pools.size()-1,-1,-1):
		var p=acid_pools[i]
		p.life-=delta;p.tick-=delta
		if p.life<=0:
			p.node.queue_free();acid_pools.remove_at(i);continue
		if p.tick>0:continue
		p.tick=.65
		if -1 not in hit_ids and Combat.flat(actor.position-p.at).length()<2.25 and world.line_clear(p.at,actor.position,.08):
			hurt(7.0,p.at);hit_ids.append(-1)
		for t in team:
			if t.down or t.injured or t.id in hit_ids:continue
			if Combat.flat(t.node.position-p.at).length()<2.25 and world.line_clear(p.at,t.node.position,.08):
				hurt_ally(t,7.0,p.at);hit_ids.append(t.id)

func launch_projectile(e: Dictionary) -> void:
	var n: Node3D=e.node
	var dir=Combat.flat(e.attack_point-n.position).normalized()
	if dir.length_squared()<.01:dir=e.attack_dir
	var origin=n.position+Vector3.UP*.65+dir*.65
	var orb=M.ellipsoid(scene_world,origin,Vector3(.22,.20,.22),M.mat(Color("#b7e974"),0,1.6),10)
	projectiles.append({"node":orb,"dir":dir,"life":2.2,"damage":14.0,"corrosive":e.role=="corrosive","remaining":maxf(.1,Combat.flat(e.attack_point-origin).dot(dir)) if e.role=="corrosive" else 23.1})
	play_spatial("acid",origin,-23.0)

func update_projectiles(delta: float) -> void:
	update_acid(delta)
	for i in range(projectiles.size()-1,-1,-1):
		var p=projectiles[i]
		var node:Node3D=p.node
		var old:Vector3=node.position
		var step=minf(10.5*minf(delta,maxf(0,p.life)),p.remaining)
		p.life-=delta
		var limit=world.shot_limit(old,p.dir,step)
		var hit=Combat.ellipse_entry(old,p.dir,actor.position,0,Vector2(.70,.70))
		var victim=-1 if hit<=limit and world.line_clear(old,actor.position,.03) else -2
		var best=hit if victim==-1 else limit
		for t in team:
			if t.down or t.injured:continue
			var entry=Combat.ellipse_entry(old,p.dir,t.node.position,0,Vector2(.65,.65))
			if entry<best and world.line_clear(old,t.node.position,.03):best=entry;victim=t.id
		node.position=old+p.dir*best
		p.remaining-=best
		if victim!=-2:
			if victim<0:hurt(p.damage,old)
			else:hurt_ally(ally_record(victim),p.damage,old)
		if victim!=-2 or limit<step-.01 or p.life<=0 or p.remaining<=.001:
			if p.get("corrosive",false):spawn_acid(node.position-p.dir*.12)
			sparks(node.position,Color("#b6df78"));battle_fx.puff(node.position,Vector3.UP*.45,.36,Color(.45,.64,.24,.45),.9)
			play_spatial("acid",node.position,-24.0);node.queue_free();projectiles.remove_at(i)

func update_enemies(delta: float) -> void:
	for i in range(enemies.size()-1,-1,-1):
		var e=enemies[i]
		if e.dead or e.hp<=0:
			enemies.remove_at(i);continue
		var n:Node3D=e.node
		var kind=int(e.kind)
		e.hit_time=maxf(0,float(e.hit_time)-delta)
		e.stagger=maxf(0,float(e.stagger)-delta)
		e.cd=maxf(0,float(e.cd)-delta)
		e.retarget=maxf(0,float(e.retarget)-delta)
		e.timer=maxf(0,float(e.timer)-delta)
		if e.retarget<=0 and e.state=="pursue":choose_threat(e)
		var focus=threat_position(int(e.target_id))
		var dist=Combat.flat(focus-n.position).length()
		var pose_speed=Combat.flat(n.position-e.pose_pos).length()/maxf(delta,.001)
		e.pose_pos=n.position
		Pose.alien(n,kind,delta,e.state,pose_speed,float(e.hit_time),float(e.phase))
		e.tag.visible=kind!=3 and (e.hit_time>0 or e==aim_target or e.state=="windup")
		if e.state=="windup":
			if is_instance_valid(e.warning):
				e.warning.scale.y=1.0
				e.warning.visible=true
			if e.timer<=0:
				clear_warning(e)
				if e.ranged:
					launch_projectile(e);enemy_recover(e,1.22)
				else:
					e.state="strike";e.timer=[.29,.16,.42,.36,.22][kind]
			continue
		if e.state=="strike":
			if kind==3:
				if not e.landed:queen_area_attack(e);e.landed=true
				if e.attack_type=="charge":
					enemy_move(e,e.attack_dir,minf(9.0*delta,Combat.flat(e.attack_point-n.position).length()))
				if e.timer<=0:enemy_recover(e,1.05 if queen_injured and charges.size()==2 else 1.45)
				continue
			var dir:Vector3=e.attack_dir
			var speed=[8.8,5.4,8.2,4.7,7.0][kind]
			enemy_move(e,dir,speed*delta)
			var impact_at=n.position+dir*(3.15 if kind==3 else .68)
			var hit_radius=3.0 if kind==3 else (1.25 if kind==2 else .95)
			if not e.landed and enemy_hit_near(e,impact_at,hit_radius):e.landed=true
			if e.timer<=0:enemy_recover(e,[.65,.72,1.03,1.35,.68][kind])
			continue
		if e.state=="recover":
			if e.timer<=0:e.state="pursue"
			continue
		if e.stagger>0:continue
		var activation=[3.0,1.75,4.3,5.6,2.0][kind]
		if e.ranged:activation=10.0
		if dist<activation and e.cd<=0 and attack_slot(e) and world.line_clear(n.position,focus,.06):
			start_enemy_attack(e,focus);continue
		var desired=focus
		# Parasites and crawlers approach from off-axis; adults hunt more directly.
		if (kind==0 or kind==4 or e.role=="flanker") and dist>2.6 and dist<12 and world.line_clear(n.position,focus,.12):
			var direct=Combat.flat(focus-n.position).normalized()
			var flank=3.2 if e.role=="flanker" else 1.4
			desired=focus+direct.cross(Vector3.UP)*(flank if int(e.phase*10)%2==0 else -flank)
		var waypoint=world.navigate(n.position,desired,.55 if kind!=3 else 1.45)
		var diff=Combat.flat(waypoint-n.position)
		var dir=diff.normalized()
		var speed=[4.15,3.6,2.85,2.1,4.0][kind]*(1.1 if e.elite else 1.0)
		if e.role=="flanker":speed*=1.14
		if e.ranged and dist<8.0 and world.line_clear(n.position,focus,.06):
			if dist<4.5:enemy_move(e,Combat.flat(n.position-focus).normalized(),speed*.65*delta)
			n.rotation.y=atan2(n.position.x-focus.x,n.position.z-focus.z)
			continue
		if kind!=3:
			var separation=Vector3.ZERO
			for other in enemies:
				if other==e or other.dead or other.kind==3:continue
				var apart=Combat.flat(n.position-other.node.position)
				var gap=apart.length()
				if gap>.01 and gap<1.4:separation+=apart.normalized()*(1.4-gap)
			if separation.length()>.01:dir=(dir+separation.limit_length(.65)).normalized()
		if dist>.9:enemy_move(e,dir,minf(speed*delta,diff.length()))
		if dir.length_squared()>.01:n.rotation.y=atan2(-dir.x,-dir.z)
func hurt(amount: float,from: Vector3=Vector3.INF) -> void:
	if field_time>0:amount*=.60
	if covered_by_galen(actor.position):amount*=.80
	var absorbed=minf(shield,amount*.77)
	shield-=absorbed
	hp=maxf(0,hp-(amount-absorbed))
	Pose.hit(actor)
	flash_time=.38
	var direction=actor.position-from if from.is_finite() else -aim
	if is_instance_valid(battle_fx):
		if absorbed>0:battle_fx.metal(actor.position+Vector3.UP*1.1,direction.normalized())
		if amount-absorbed>.01:battle_fx.fluid(actor.position+Vector3.UP*.94,direction,BattleFX.HUMAN_BLOOD,amount-absorbed,actor.position,hp<=0)
	play_sound("armor" if absorbed>0 else "hit",-12.0)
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
			reserve+=int(weapon.mag*2.4);hp=minf(100,hp+18);shield=minf(max_shield,shield+25);heal_squad(10)
			grenade_stock=mini(GRENADE_MAX,grenade_stock+1)
			hint.text="Suprimentos: munição, granada, reparo e suporte médico."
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
						muzzle_flash(e.node.position+Vector3(0,2,0),Vector3.UP,true)
						battle_fx.explosion(e.node.position)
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
			if FieldStory.AFTER[active_stage].has(stage_progress):
				queue_story_dialogue("after:%d"%stage_progress,FieldStory.AFTER[active_stage][stage_progress],"Após "+world.room_name(world.objective_rooms[stage_progress-1]))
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
	clear_play_touches()
	pause_panel=panel(ui,.06,.25,.94,.74,Vector4.ZERO,.97)
	pause_panel.mouse_filter=Control.MOUSE_FILTER_STOP
	var v=layout(pause_panel,0,0,1,1,Vector4(20,20,-20,-20))
	section_tag(v,"CONTROLE TÁTICO  /  SUSPENSO",UI.AMBER)
	text_label(v,"MISSÃO PAUSADA",30,UI.TEXT)
	icon_button(v,"CONTINUAR","play",func():mode="play";pause_panel.queue_free(),true)
	button(v,"REINICIAR CHECKPOINT",func():start_stage(active_stage,true))
	button(v,"MENU PRINCIPAL",show_menu)
	text_label(v,"Celular: analógico esquerdo anda; segure e arraste o direito para virar e atirar continuamente. PC: WASD, mouse, R, Espaço, E (interagir/socorrer), Q (ordem geral), Tab (equipe), G, C e Shift.",17)
func mission_failed() -> void:
	mode="failed"
	clear_play_touches()
	var p=panel(ui,.045,.30,.955,.75,Vector4.ZERO,.98)
	p.mouse_filter=Control.MOUSE_FILTER_STOP
	var v=layout(p,0,0,1,1,Vector4(18,20,-18,-20))
	p.accent=UI.DANGER
	section_tag(v,"COMUNICAÇÃO  /  SINAL PERDIDO",UI.DANGER)
	text_label(v,"MISSÃO INTERROMPIDA",29,UI.DANGER)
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
	ornament(ui)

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
	text_label(top,page[0],28,UI.TEXT)
	var progress=bar(top,UI.CYAN,float(cut_pages.size()),4,cut_pages.size());progress.value=cut_index+1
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

func play_sound(which: String,volume: float=-13.0) -> void:
	if is_instance_valid(battle_audio) and profile.get("sound",true):battle_audio.play(which,volume)

func play_spatial(which: String,at: Vector3,volume: float) -> void:
	if not is_instance_valid(battle_audio) or not is_instance_valid(actor) or not profile.get("sound",true):return
	var distance=actor.position.distance_to(at)
	if distance>29.0:return
	battle_audio.play(which,volume,distance,not world.line_clear(actor.position,at,0.0))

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
