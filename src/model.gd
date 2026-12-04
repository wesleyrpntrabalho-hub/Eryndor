extends RefCounted
# Original geometry, no third-party meshes or textures.
const COLORS = [Color("#49616a"),Color("#263b4a"),Color("#67734b"),Color("#b4b2a9"),Color("#77483e"),Color("#303336")]
const SUITS = ["Reconhecimento","Assalto pesado","Proteção ambiental","Operações noturnas"]
const PALETTES = ["Aço","Azul orbital","Oliva","Ártico","Ferrugem","Carbono"]
const HELMETS = ["Visor panorâmico","Capacete blindado","Sem capacete"]
const WEAPONS = ["Fuzil V-17","Escopeta H-9","Submetralhadora K-4","Carabina M-8"]
const STATS = [
	{"mag":30,"reserve":180,"damage":20,"delay":0.17,"spread":0.035,"pellets":1,"reload":1.5,"range":23.0},
	{"mag":8,"reserve":64,"damage":19,"delay":0.56,"spread":0.22,"pellets":5,"reload":1.8,"range":13.0},
	{"mag":40,"reserve":240,"damage":13,"delay":0.10,"spread":0.085,"pellets":1,"reload":1.35,"range":18.0},
	{"mag":18,"reserve":108,"damage":36,"delay":0.33,"spread":0.014,"pellets":1,"reload":1.65,"range":29.0}
]
static var materials: Dictionary = {}
static func mat(color: Color, metal: float = 0.0, emission: float = 0.0, rough: float = 0.82) -> StandardMaterial3D:
	var key = str(color) + str(metal) + str(emission) + str(rough)
	if not materials.has(key):
		var m = StandardMaterial3D.new()
		m.albedo_color = color
		m.metallic = metal
		m.roughness = rough
		if emission > 0:
			m.emission_enabled = true
			m.emission = color
			m.emission_energy_multiplier = emission
		if color.a < 1:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		materials[key] = m
	return materials[key]

static func shape(p: Node3D, mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material
	n.position = pos
	p.add_child(n)
	return n

static func box(p: Node3D, pos: Vector3, size: Vector3, m: Material) -> MeshInstance3D:
	var s = BoxMesh.new()
	s.size = size
	return shape(p,s,pos,m)

static func ellipsoid(p: Node3D, pos: Vector3, size: Vector3, m: Material, segments: int = 10) -> MeshInstance3D:
	var s = SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = segments
	s.rings = 5
	var n = shape(p,s,pos,m)
	n.scale = size
	return n

static func tube(p: Node3D, pos: Vector3, top: float, bottom: float, height: float, m: Material, sides: int = 9) -> MeshInstance3D:
	var s = CylinderMesh.new()
	s.top_radius = top
	s.bottom_radius = bottom
	s.height = height
	s.radial_segments = sides
	s.rings = 1
	return shape(p,s,pos,m)

static func limb(p: Node3D, a: Vector3, b: Vector3, radius: float, m: Material) -> MeshInstance3D:
	var n = tube(p,(a+b)*0.5,radius*0.82,radius,a.distance_to(b),m)
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return n

static func soldier(config: Dictionary, civilian: bool = false) -> Node3D:
	var root = Node3D.new()
	var body = Node3D.new()
	body.name = "Body"
	root.add_child(body)
	var suit = int(config.get("suit",0)) % SUITS.size()
	var col: Color = COLORS[int(config.get("color",0)) % COLORS.size()]
	var helmet = int(config.get("helmet",0)) % HELMETS.size()
	var weapon = int(config.get("weapon",0)) % WEAPONS.size()
	var dark = mat(Color("#172128"),0.12)
	var armor = mat(col,0.35)
	var edge = mat(col.lightened(0.24),0.4)
	var straps = mat(Color("#3b3c35"))
	var glass = mat(Color("#75e2db"),0.4,0.55)
	var skin = mat(Color("#b5917d"))
	var pants = mat(col.darkened(0.42))
	var bulk = 1.17 if suit == 1 else (0.94 if suit == 3 else 1.0)
	if civilian:
		bulk *= 0.8
		armor = mat(col.lightened(.22))
	# Facing -Z; detailed segmented body.
	ellipsoid(body,Vector3(0,1.13,0),Vector3(.35*bulk,.42,.235),dark)
	box(body,Vector3(0,1.25,-.19),Vector3(.56*bulk,.45,.15),armor)
	box(body,Vector3(0,1.33,-.28),Vector3(.30,.17,.035),edge)
	box(body,Vector3(0,1.05,-.23),Vector3(.49,.11,.10),straps)
	box(body,Vector3(0,.93,0),Vector3(.58,.14,.31),dark)
	for i in [-1,1]:
		var leg = Node3D.new()
		leg.name = "LegL" if i == -1 else "LegR"
		leg.position = Vector3(i*.17,.89,0)
		body.add_child(leg)
		limb(leg,Vector3.ZERO,Vector3(0,-.38,0),.145,pants)
		ellipsoid(leg,Vector3(0,-.36,-.075),Vector3(.125,.16,.12),armor)
		limb(leg,Vector3(0,-.41,0),Vector3(0,-.73,0),.115,dark)
		box(leg,Vector3(0,-.65,-.07),Vector3(.20,.28,.16),armor)
		box(leg,Vector3(0,-.81,-.085),Vector3(.24,.16,.42),dark)
		var arm = Node3D.new()
		arm.position = Vector3(i*.39*bulk,1.42,0)
		body.add_child(arm)
		ellipsoid(arm,Vector3.ZERO,Vector3(.19*bulk,.175,.20),armor)
		limb(arm,Vector3(0,-.06,0),Vector3(i*.03,-.26,-.12),.105,pants)
		limb(arm,Vector3(i*.03,-.26,-.12),Vector3(-i*.11,-.27,-.43),.106,armor)
		ellipsoid(arm,Vector3(-i*.11,-.27,-.43),Vector3(.105,.09,.12),dark)
		box(body,Vector3(i*.24,.98,.04),Vector3(.14,.19,.22),straps)
	# Power pack, status strips, collar and helmet.
	box(body,Vector3(0,1.27,.27),Vector3(.49,.51,.26),dark)
	for i in [-1,1]:
		box(body,Vector3(i*.16,1.25,.42),Vector3(.12,.36,.08),armor)
		box(body,Vector3(i*.15,1.39,.47),Vector3(.07,.09,.018),glass)
	tube(body,Vector3(0,1.55,0),.18,.22,.11,dark)
	ellipsoid(body,Vector3(0,1.77,0),Vector3(.215,.25,.205),skin if helmet == 2 or civilian else armor)
	if helmet != 2 and not civilian:
		ellipsoid(body,Vector3(0,1.78,-.165),Vector3(.207,.12,.073),dark)
		box(body,Vector3(0,1.80,-.229),Vector3(.32,.052,.025),glass)
		box(body,Vector3(0,1.66,-.14),Vector3(.27,.11,.13),edge)
		if helmet == 1:
			for i in [-1,1]:
				box(body,Vector3(i*.20,1.78,.02),Vector3(.10,.20,.24),dark)
	else:
		ellipsoid(body,Vector3(0,1.88,.025),Vector3(.219,.14,.20),mat(Color("#38312c")))
	if suit == 2:
		for i in [-1,1]:
			tube(body,Vector3(i*.28,1.29,.34),.105,.105,.56,edge)
		box(body,Vector3(0,1.19,-.31),Vector3(.28,.08,.08),glass)
	if not civilian:
		var gun = Node3D.new()
		gun.name = "Gun"
		body.add_child(gun)
		gun.position = Vector3(.19,1.15,-.45)
		var length = [.70,.76,.44,.92][weapon]
		box(gun,Vector3(0,0,-length*.25),Vector3(.18,.16,length*.8),dark)
		box(gun,Vector3(0,.085,-.10),Vector3(.15,.06,length*.50),edge)
		var barrel = tube(gun,Vector3(0,0,-length*.76),.043,.053,length*.57,dark)
		barrel.rotation.x = PI/2
		box(gun,Vector3(0,-.14,-.10),Vector3(.13,.24,.165),armor)
		box(gun,Vector3(0,.12,-.18),Vector3(.09,.07,.19),dark)
		box(gun,Vector3(0,.12,-.27),Vector3(.055,.035,.025),glass)
		box(gun,Vector3(.10,-.04,-length*.53),Vector3(.10,.11,.20),edge)
		var muzzle = Marker3D.new()
		muzzle.name = "Muzzle"
		muzzle.position = Vector3(0,0,-length*1.07)
		gun.add_child(muzzle)
	# Feet and ring help readability with camera high above.
	return root

static func alien(kind: int) -> Node3D:
	var root = Node3D.new()
	var scale_factor = [0.64,0.9,1.24,5.5,0.80][kind]
	var shell = mat([Color("#645747"),Color("#69604c"),Color("#645b59"),Color("#4e3839"),Color("#57565d")][kind],.18)
	var black = mat(Color("#252027"),.12)
	var gem = mat(Color("#e56d35") if kind != 4 else Color("#b7f37e"),.2,1.1)
	var body = Node3D.new()
	body.name = "Body"
	root.add_child(body)
	var h = .64 if kind != 0 else .97
	ellipsoid(body,Vector3(0,h,.12),Vector3(.48,.32,.78),shell)
	ellipsoid(body,Vector3(0,h-.08,-.56),Vector3(.37,.28,.39),black)
	for i in range(4):
		var z = -.33 + i*.30
		ellipsoid(body,Vector3(0,h+.26,z),Vector3(.39-.024*i,.14,.175),black)
	for side in [-1,1]:
		for i in range(3):
			var z = -.37+i*.38
			var a = Vector3(side*.34,h-.04,z)
			var b = Vector3(side*.78,h+.02,z+.08)
			var c = Vector3(side*1.02,.10,z+.32)
			limb(body,a,b,.105,shell)
			limb(body,b,c,.07,black)
		ellipsoid(body,Vector3(side*.22,h+.02,-.80),Vector3(.09,.08,.09),gem)
		limb(body,Vector3(side*.18,h-.11,-.67),Vector3(side*.40,h-.16,-1.11),.085,shell)
		if kind == 0 or kind == 3:
			var wing = ellipsoid(body,Vector3(side*.87,h+.16,.16),Vector3(.86,.04,.53),mat(Color("#67534b"),.26))
			wing.name = "WingL" if side == -1 else "WingR"
			wing.rotation.z = side*.22
	if kind == 3:
		for side in ["WingL","WingR"]:
			var w=body.get_node_or_null(side)
			if w:
				w.scale.x*=1.75
				w.position.x*=1.6
		for i in range(5):
			ellipsoid(body,Vector3(0,h+.15,.58+i*.22),Vector3(.39+.06*i,.29,.31),shell)
		root.scale = Vector3.ONE * scale_factor
		root.scale.y = 2.5
	else:
		root.scale = Vector3.ONE * scale_factor
	return root
