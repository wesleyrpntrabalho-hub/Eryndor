extends RefCounted
# Original geometry, no third-party meshes or textures.
const COLORS = [Color("#49616a"),Color("#263b4a"),Color("#67734b"),Color("#b4b2a9"),Color("#77483e"),Color("#303336")]
const SUITS = ["Reconhecimento","Assalto pesado","Proteção ambiental","Operações noturnas"]
const PALETTES = ["Aço","Azul orbital","Oliva","Ártico","Ferrugem","Carbono"]
const HELMETS = ["Visor panorâmico","Capacete blindado","Sem capacete"]
const WEAPONS = ["Fuzil V-17","Escopeta H-9","Submetralhadora K-4","Carabina M-8"]
const BUILDS = ["Atlético","Robusto","Esguio"]
const SKINS = ["Clara","Dourada","Bronze","Castanha","Escura","Muito escura"]
const HAIR = ["Curto","Raspado","Crista","Comprido preso"]
const VISORS = ["Ciano","Âmbar","Verde","Violeta","Vermelho","Branco"]
const SHOULDER = ["Leve","Reforçada","Blindagem modular"]
const PACKS = ["Patrulha","Expedição","Comunicações"]
const ATTACHMENTS = ["Mira holográfica","Óptica telescópica","Lanterna","Supressor"]
const SKIN_COLORS = ["#dabeaa","#c69b77","#ad7955","#986543","#704a35","#493129"]
const VISOR_COLORS = ["#9dfbf2","#ffc16b","#a9fa96","#d6aaff","#ff7765","#e8f3fc"]
const STATS = [
	{"mag":30,"reserve":180,"damage":20,"delay":0.17,"spread":0.012,"pellets":1,"reload":1.5,"range":23.0},
	{"mag":8,"reserve":64,"damage":19,"delay":0.56,"spread":0.155,"pellets":5,"reload":1.8,"range":13.0},
	{"mag":40,"reserve":240,"damage":13,"delay":0.10,"spread":0.039,"pellets":1,"reload":1.35,"range":18.0},
	{"mag":18,"reserve":108,"damage":36,"delay":0.33,"spread":0.006,"pellets":1,"reload":1.65,"range":29.0}
]
static var materials: Dictionary = {}
static var meshes: Dictionary = {}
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
	var key = "box:"+str(size)
	if not meshes.has(key):
		var s = BoxMesh.new()
		s.size = size
		meshes[key] = s
	return shape(p,meshes[key],pos,m)

# Chamfered hard-surface mesh, baked once. Flat faces and bevels catch light.
static func bevel(p: Node3D,pos: Vector3,size: Vector3,m: Material) -> MeshInstance3D:
	if not meshes.has("chamfer"):
		var points = [Vector2(-.35,-.5),Vector2(.35,-.5),Vector2(.5,-.35),Vector2(.5,.35),Vector2(.35,.5),Vector2(-.35,.5),Vector2(-.5,.35),Vector2(-.5,-.35)]
		var bands: Array=[]
		for j in range(4):
			var ring: Array=[]
			var factor=.82 if j==0 or j==3 else 1.0
			var y=[-.5,-.36,.36,.5][j]
			for v in points:ring.append(Vector3(v.x*factor,y,v.y*factor))
			bands.append(ring)
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		for j in range(3):
			for i in range(8):
				var k=(i+1)%8
				for v in [bands[j][i],bands[j][k],bands[j+1][i],bands[j][k],bands[j+1][k],bands[j+1][i]]:st.add_vertex(v)
		for i in range(1,7):
			for v in [bands[0][0],bands[0][i+1],bands[0][i],bands[3][0],bands[3][i],bands[3][i+1]]:st.add_vertex(v)
		st.generate_normals()
		meshes["chamfer"]=st.commit()
	var n=shape(p,meshes["chamfer"],pos,m)
	n.scale=size
	return n

static func ellipsoid(p: Node3D, pos: Vector3, size: Vector3, m: Material, segments: int = 10) -> MeshInstance3D:
	var key = "sphere:%d"%segments
	if not meshes.has(key):
		var s = SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = segments
		s.rings = maxi(5,segments/2)
		meshes[key] = s
	var n = shape(p,meshes[key],pos,m)
	n.scale = size
	return n

static func tube(p: Node3D, pos: Vector3, top: float, bottom: float, height: float, m: Material, sides: int = 9) -> MeshInstance3D:
	var ratio = snappedf(top/maxf(bottom,.001),.025)
	var key = "tube:%.3f:%d"%[ratio,sides]
	if not meshes.has(key):
		var s = CylinderMesh.new()
		s.top_radius = ratio
		s.bottom_radius = 1.0
		s.height = 1.0
		s.radial_segments = sides
		s.rings = 1
		meshes[key] = s
	var n = shape(p,meshes[key],pos,m)
	n.scale = Vector3(bottom,height,bottom)
	return n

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
	var armor = mat(col.lightened(.12),0.30,0,.53)
	var edge = mat(col.lightened(0.36),0.35,0,.44)
	var straps = mat(Color("#3b3c35"))
	var glass = mat(Color(VISOR_COLORS[int(config.get("visor",0))]),0.48,0.58,.17)
	var steel = mat(Color("#76858a"),.63,0,.28)
	var shoulders=int(config.get("shoulder",1))
	var pack=int(config.get("pack",0))
	var hair=int(config.get("hair",0))
	var attachment=int(config.get("attachment",0))
	var skin = mat(Color(SKIN_COLORS[int(config.get("skin",1))]),0,0,.85)
	var pants = mat(col.darkened(0.42))
	var bulk = 1.17 if suit == 1 else (0.94 if suit == 3 else 1.0)
	bulk *= [1.0,1.13,.88][int(config.get("build",0))]
	if civilian:
		bulk *= 0.84
		armor = mat(col.lightened(.22))
	# Facing -Z; detailed segmented body.
	ellipsoid(body,Vector3(0,1.13,0),Vector3(.35*bulk,.42,.235),dark)
	bevel(body,Vector3(0,1.25,-.19),Vector3(.56*bulk,.45,.15),armor)
	box(body,Vector3(0,1.33,-.28),Vector3(.30,.17,.035),edge)
	for i in [-1,1]:
		var plate=bevel(body,Vector3(i*.18,1.32,-.268),Vector3(.25*bulk,.28,.095),armor)
		plate.rotation.z = i*.13
		box(body,Vector3(i*.225,1.25,-.325),Vector3(.06,.16,.026),dark)
		box(body,Vector3(i*.17,1.42,-.326),Vector3(.095,.034,.023),edge)
	for k in range(3):
		box(body,Vector3(0,1.025+k*.058,-.291),Vector3(.31,.027,.07),dark)
	box(body,Vector3(0,1.36,-.338),Vector3(.085,.04,.035),glass)
	box(body,Vector3(0,1.05,-.23),Vector3(.49,.11,.10),straps)
	bevel(body,Vector3(0,.93,0),Vector3(.58,.14,.31),dark)
	for i in [-1,1]:
		var leg = Node3D.new()
		leg.name = "LegL" if i == -1 else "LegR"
		leg.position = Vector3(i*.17,.89,0)
		body.add_child(leg)
		limb(leg,Vector3.ZERO,Vector3(0,-.38,0),.145,pants)
		var knee=Node3D.new();knee.name="Knee";knee.position=Vector3(0,-.38,0);leg.add_child(knee)
		ellipsoid(knee,Vector3(0,.02,-.075),Vector3(.125,.16,.12),armor)
		limb(knee,Vector3(0,-.03,0),Vector3(0,-.35,0),.115,dark)
		bevel(knee,Vector3(0,-.27,-.07),Vector3(.20,.28,.16),armor)
		var ankle=Node3D.new();ankle.name="Ankle";ankle.position=Vector3(0,-.37,0);knee.add_child(ankle)
		bevel(ankle,Vector3(0,-.06,-.085),Vector3(.24,.16,.42),dark)
		box(ankle,Vector3(0,0,-.21),Vector3(.20,.045,.19),edge)
		var arm = Node3D.new()
		arm.name="ArmL" if i==-1 else "ArmR"
		arm.position = Vector3(i*.39*bulk,1.42,0)
		body.add_child(arm)
		ellipsoid(arm,Vector3.ZERO,Vector3(.21*bulk,.195,.22),armor,14)
		var pauldron = bevel(arm,Vector3(i*.07,.055,-.055),Vector3((.23+shoulders*.055)*bulk,.16+shoulders*.035,.31+shoulders*.04),edge)
		if shoulders==2 and not civilian:
			bevel(arm,Vector3(i*.17,-.10,-.02),Vector3(.14,.21,.30),armor)
		bevel(leg,Vector3(0,-.17,-.09),Vector3(.24,.25,.15),armor)
		pauldron.rotation.z = -i*.26
		box(arm,Vector3(i*.18,.02,-.04),Vector3(.035,.09,.20),dark)
		if not civilian:
			box(arm,Vector3(i*.19,.035,-.05),Vector3(.025,.04,.10),glass)
		var elbow=Node3D.new();elbow.name="Elbow";elbow.position=Vector3(i*.03,-.26,-.12);arm.add_child(elbow)
		limb(arm,Vector3(0,-.06,0),elbow.position,.105,pants)
		limb(elbow,Vector3.ZERO,Vector3(-i*.14,-.01,-.31),.106,armor)
		bevel(elbow,Vector3(-i*.015,-.01,-.11),Vector3(.19,.18,.25),armor)
		var hand=Node3D.new();hand.name="Hand";hand.position=Vector3(-i*.14,-.01,-.31);elbow.add_child(hand)
		ellipsoid(hand,Vector3.ZERO,Vector3(.105,.09,.12),dark)
		if i==1 and not civilian:
			var blade=Node3D.new();blade.name="Blade";hand.add_child(blade)
			bevel(blade,Vector3(0,0,-.12),Vector3(.105,.12,.26),dark)
			bevel(blade,Vector3(0,0,-.26),Vector3(.23,.075,.075),steel)
			var core=bevel(blade,Vector3(0,0,-.53),Vector3(.10,.045,.46),mat(Color("#ffc771"),.15,1.8))
			bevel(blade,Vector3(0,0,-.78),Vector3(.055,.032,.10),mat(Color("#fff0be"),.1,2.2))
			blade.visible=false
		bevel(body,Vector3(i*.24,.98,.04),Vector3(.14,.19,.22),straps)
	# Power pack, status strips, collar and helmet.
	bevel(body,Vector3(0,1.27,.27),Vector3(.49+pack*.025,.51+pack*.045,.26+pack*.06),dark)
	bevel(body,Vector3(0,1.30,.43+pack*.025),Vector3(.32,.32,.085),armor)
	box(body,Vector3(0,1.30,.485+pack*.025),Vector3(.14,.06,.023),edge)
	if pack==1:
		for i in [-1,1]:bevel(body,Vector3(i*.27,1.14,.35),Vector3(.20,.39,.25),straps)
	elif pack==2:
		var antenna=tube(body,Vector3(.23,1.74,.31),.018,.028,.63,steel,8)
		antenna.rotation.z=-.15
		tube(body,Vector3(.27,2.04,.31),.026,.026,.09,glass,8)
	for i in [-1,1]:
		bevel(body,Vector3(i*.16,1.25,.42),Vector3(.12,.36,.08),armor)
		box(body,Vector3(i*.15,1.39,.47),Vector3(.07,.09,.018),glass)
		for k in range(3):
			box(body,Vector3(i*.16,1.13+k*.055,.465),Vector3(.095,.018,.02),straps)
		box(body,Vector3(i*.25,1.05,.29),Vector3(.12,.26,.20),armor)
	tube(body,Vector3(0,1.55,0),.18,.22,.11,dark)
	if not civilian:
		for i in [-1,1]:
			var strap=bevel(body,Vector3(i*.23,1.44,.055),Vector3(.10,.19,.48),straps)
			strap.rotation.x=.23
			box(body,Vector3(i*.22,1.31,-.34),Vector3(.075,.065,.025),steel)
	var head=Node3D.new();head.name="Head";body.add_child(head)
	ellipsoid(head,Vector3(0,1.77,0),Vector3(.201,.245,.19),skin if helmet == 2 or civilian else armor,24)
	if helmet != 2 and not civilian:
		ellipsoid(head,Vector3(0,1.79,-.035),Vector3(.228,.236,.22),armor,24)
		bevel(head,Vector3(0,1.79,-.19),Vector3(.394,.20,.14),dark)
		bevel(head,Vector3(0,1.81,-.262),Vector3(.327,.095,.035),glass)
		bevel(head,Vector3(0,1.894,-.19),Vector3(.35,.065,.13),edge)
		box(head,Vector3(0,1.85,-.282),Vector3(.25,.013,.009),steel)
		for i in [-1,1]:
			box(head,Vector3(i*.18,1.79,-.146),Vector3(.06,.11,.14),dark)
			box(head,Vector3(i*.14,1.93,.01),Vector3(.07,.045,.19),edge)
		bevel(head,Vector3(0,1.66,-.14),Vector3(.27,.11,.13),edge)
		if helmet == 1:
			for i in [-1,1]:
				bevel(head,Vector3(i*.20,1.78,.02),Vector3(.10,.20,.24),dark)
	else:
		var hairmat=mat(Color("#302a26") if hair!=3 else Color("#50382c"))
		ellipsoid(head,Vector3(0,1.67,-.045),Vector3(.158,.114,.145),skin,18)
		for i in [-1,1]:
			ellipsoid(head,Vector3(i*.198,1.76,0),Vector3(.032,.057,.04),skin,14)
			ellipsoid(head,Vector3(i*.079,1.79,-.176),Vector3(.040,.022,.013),mat(Color("#d6d5c7")),14)
			ellipsoid(head,Vector3(i*.079,1.79,-.188),Vector3(.016,.017,.005),mat(Color("#382e29")),12)
			var brow=bevel(head,Vector3(i*.077,1.825,-.177),Vector3(.078,.017,.020),hairmat)
			brow.rotation.z=i*.08
		ellipsoid(head,Vector3(0,1.75,-.189),Vector3(.037,.059,.045),skin,14)
		bevel(head,Vector3(0,1.685,-.173),Vector3(.088,.012,.016),mat(Color("#825449")))
		if hair==0:
			ellipsoid(head,Vector3(0,1.914,.025),Vector3(.202,.105,.185),hairmat,24)
		elif hair==1:
			ellipsoid(head,Vector3(0,1.931,.019),Vector3(.169,.063,.162),hairmat,20)
		elif hair==2:
			ellipsoid(head,Vector3(0,1.963,.018),Vector3(.09,.12,.176),hairmat,20)
		else:
			ellipsoid(head,Vector3(0,1.916,.035),Vector3(.21,.118,.195),hairmat,24)
			ellipsoid(head,Vector3(0,1.76,.20),Vector3(.095,.18,.095),hairmat,20)
	for part in head.get_children():part.position-=Vector3(0,1.56,0)
	head.position=Vector3(0,1.56,0)
	if suit == 2:
		for i in [-1,1]:
			tube(body,Vector3(i*.28,1.29,.34),.105,.105,.56,edge)
		box(body,Vector3(0,1.19,-.31),Vector3(.28,.08,.08),glass)
	if not civilian:
		var gun = Node3D.new()
		gun.name = "Gun"
		body.add_child(gun)
		gun.position = Vector3(.14,1.15,-.42)
		gun.set_meta("weapon_kind",weapon)
		var length = [.70,.76,.44,.92][weapon]
		bevel(gun,Vector3(0,0,-length*.25),Vector3(.18,.16,length*.8),dark)
		box(gun,Vector3(0,.085,-.10),Vector3(.15,.06,length*.50),edge)
		bevel(gun,Vector3(0,-.01,.16),Vector3(.15,.13,.29),armor)
		for k in range(4):
			box(gun,Vector3(0,.105,-.11-k*.064),Vector3(.16,.035,.035),dark)
		for i in [-1,1]:
			box(gun,Vector3(i*.093,0,-length*.27),Vector3(.018,.09,length*.42),armor)
		var barrel = tube(gun,Vector3(0,0,-length*.76),.043,.053,length*.57,dark)
		barrel.rotation.x = PI/2
		var mag=bevel(gun,Vector3(0,-.14,-.10),Vector3(.13,.24 if weapon!=1 else .11,.165),armor)
		mag.name="Magazine";mag.rotation.x=.19 if weapon==0 else 0
		if weapon==1:
			var lower=tube(gun,Vector3(0,-.065,-.44),.048,.048,.37,steel,12)
			lower.name="MagazineTube";lower.rotation.x=PI/2
			var slide=bevel(gun,Vector3(0,-.05,-.40),Vector3(.20,.14,.22),dark);slide.name="Pump"
		elif weapon==3:
			bevel(gun,Vector3(0,.02,.26),Vector3(.13,.17,.30),dark)
		if attachment==1:
			var scope=tube(gun,Vector3(0,.15,-.14),.055,.065,.32,steel,14)
			scope.rotation.x=PI/2
			bevel(gun,Vector3(0,.15,-.30),Vector3(.07,.07,.025),glass)
		elif attachment==2:
			var lamp=tube(gun,Vector3(.13,.005,-length*.58),.056,.056,.20,steel,14)
			lamp.rotation.x=PI/2
			ellipsoid(gun,Vector3(.13,.005,-length*.58-.10),Vector3(.043,.043,.017),glass,12)
		elif attachment==3:
			var suppressor=tube(gun,Vector3(0,0,-length*1.04),.068,.068,.32,dark,14)
			suppressor.rotation.x=PI/2
			for k in range(3):
				var band=tube(gun,Vector3(0,0,-length*1.04+.10-k*.09),.072,.072,.022,steel,14)
				band.rotation.x=PI/2
		box(gun,Vector3(0,.12,-.18),Vector3(.09,.07,.19),dark)
		box(gun,Vector3(0,.12,-.27),Vector3(.055,.035,.025),glass)
		box(gun,Vector3(.10,-.04,-length*.53),Vector3(.10,.11,.20),edge)
		var muzzle = Marker3D.new()
		muzzle.name = "Muzzle"
		muzzle.position = Vector3(0,0,-length*1.07-(.15 if attachment==3 else 0.0))
		gun.add_child(muzzle)
		var grip_right=Marker3D.new();grip_right.name="GripR";grip_right.position=Vector3(.045,-.065,.075);gun.add_child(grip_right)
		var grip_left=Marker3D.new();grip_left.name="GripL";grip_left.position=Vector3(-.16,-.025,.015 if weapon!=1 else -.035);gun.add_child(grip_left)
	# Feet and ring help readability with camera high above.
	return root

static func alien(kind: int) -> Node3D:
	var root = Node3D.new()
	var scale_factor = [0.64,0.9,1.24,5.5,0.80][kind]
	var shell = mat([Color("#a58b5d"),Color("#8e6348"),Color("#95745f"),Color("#86514d"),Color("#7a8c74")][kind],.23,0,.42)
	var black = mat(Color("#252027"),.12)
	var gem = mat(Color("#e56d35") if kind != 4 else Color("#b7f37e"),.2,1.1)
	var body = Node3D.new()
	body.name = "Body"
	root.add_child(body)
	var h = .64 if kind != 0 else .97
	ellipsoid(body,Vector3(0,h,.12),Vector3(.48,.32,.78),shell,16)
	var ridge = mat(Color("#d09a66") if kind != 4 else Color("#a0bf89"),.22,0,.48)
	for i in range(5):
		var z = -.28+i*.235
		for side in [-1,1]:
			var rib=ellipsoid(body,Vector3(side*.29,h+.195,z),Vector3(.23,.13,.14),ridge,10)
			rib.rotation.y=side*.44
			limb(body,Vector3(side*.27,h+.22,z),Vector3(side*.53,h+.38,z+.10),.043,black)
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
			var leg=Node3D.new();leg.name="Limb%s%d"%["L" if side<0 else "R",i];leg.position=a;body.add_child(leg)
			limb(leg,Vector3.ZERO,b-a,.105,shell)
			var joint=Node3D.new();joint.name="Joint";joint.position=b-a;leg.add_child(joint)
			limb(joint,Vector3.ZERO,c-b,.07,black)
		ellipsoid(body,Vector3(side*.22,h+.02,-.80),Vector3(.09,.08,.09),gem)
		var jaw=Node3D.new();jaw.name="JawL" if side<0 else "JawR";jaw.position=Vector3(side*.18,h-.11,-.67);body.add_child(jaw)
		limb(jaw,Vector3.ZERO,Vector3(side*.22,-.05,-.44),.085,shell)
		limb(jaw,Vector3(side*.22,-.05,-.44),Vector3(side*.05,-.01,-.65),.055,black)
		ellipsoid(body,Vector3(side*.33,h+.10,-.59),Vector3(.10,.09,.12),gem,10)
		if kind == 0 or kind == 3:
			var wing = ellipsoid(body,Vector3(side*.87,h+.16,.16),Vector3(.86,.04,.53),mat(Color("#997a5b"),.28,0,.36))
			wing.name = "WingL" if side == -1 else "WingR"
			wing.rotation.z = side*.22
	if kind == 3:
		for side in ["WingL","WingR"]:
			var w=body.get_node_or_null(side)
			if w:
				w.scale.x*=1.75
				w.position.x*=1.6
		for i in range(5):
			ellipsoid(body,Vector3(0,h+.15,.58+i*.22),Vector3(.39+.06*i,.29,.31),shell,14)
			for side in [-1,1]:
				limb(body,Vector3(side*.31,h+.27,.48+i*.22),Vector3(side*.62,h+.60,.60+i*.24),.065,ridge)
		for side in [-1,1]:
			var crest=Node3D.new();crest.name="CrestL" if side<0 else "CrestR";crest.position=Vector3(side*.27,h+.16,-.65);body.add_child(crest)
			limb(crest,Vector3.ZERO,Vector3(side*.42,.49,-.20),.11,shell)
			limb(crest,Vector3(side*.42,.49,-.20),Vector3(side*.64,.22,-.63),.065,black)
		root.scale = Vector3.ONE * scale_factor
		root.scale.y = 2.5
	else:
		root.scale = Vector3.ONE * scale_factor
	return root
