extends Node3D
const M = preload("res://src/model.gd")
const V = preload("res://src/visuals.gd")
var rng = RandomNumberGenerator.new()
var barriers: Array = []
var stage: int = 0
var end_z: float = -110.0
var landmarks: Array[Vector3] = []
var resupplies: Array = []
var beacon: Node3D
var weather: Node3D
var rain: GPUParticles3D
var arena: Node3D
var goal: Node3D
var palette = [
	[Color("#21342e"),Color("#374d42"),Color("#2d3430")],
	[Color("#332b35"),Color("#564651"),Color("#443844")],
	[Color("#2c343b"),Color("#43505a"),Color("#202831")]
]
func textured(color: Color, frequency: float, strength: float) -> StandardMaterial3D:
	var noise = FastNoiseLite.new()
	noise.frequency = frequency
	noise.fractal_octaves = 4
	var ramp = Gradient.new()
	ramp.colors = PackedColorArray([color.darkened(strength),color.lightened(strength*.38)])
	var tex = NoiseTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.seamless = true
	tex.noise = noise
	tex.color_ramp = ramp
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.uv1_scale = Vector3(12,34,1)
	mat.roughness = .92
	return mat

func center(z: float) -> float:
	if stage == 2:
		return sin(z*.042)*4.2
	return sin(-z*.053)*4.0 + sin(z*.12)*1.55

func build(which: int, menu: bool = false) -> void:
	stage = which
	rng.seed = 7638 + which*690
	end_z = -111.0 if which == 0 else (-122.0 if which == 1 else -116.0)
	landmarks = [Vector3(center(-17),0,-17),Vector3(center(-43),0,-43),Vector3(center(-70),0,-70),Vector3(center(end_z+6),0,end_z+6)]
	var ground = PlaneMesh.new()
	ground.size = Vector2(52,145)
	M.shape(self,ground,Vector3(0,-.025,-55),V.ground_material(stage))
	if menu:
		end_z = -30.0
	var dark = M.mat(palette[stage][2].lightened(.06),.07,0,.87)
	var rock = M.mat(palette[stage][1].lightened(.12),.06,0,.84)
	for iz in range(0,67 if not menu else 15):
		var z = 12.0 - iz*2.0
		var cx = center(z)
		if stage == 2:
			ship_segment(cx,z,iz)
		elif stage == 0:
			if iz % 2 == 0:
				for side in [-1,1]:
					tree(Vector3(cx+side*rng.randf_range(7.3,10.7),0,z+rng.randf_range(-.8,.8)),rng.randf_range(.8,1.45))
					tree(Vector3(cx+side*rng.randf_range(12,18.5),0,z+rng.randf_range(-1,1)),rng.randf_range(1.2,1.7))
			if iz%3 == 0:
				stone(Vector3(cx+rng.randf_range(-5.6,5.6),0,z),rng.randf_range(.23,.64),rock,false)
			for side in [-1,1]:
				var f = Vector3(cx+side*rng.randf_range(4.5,8),0,z+rng.randf_range(-1,1))
				bush(f,rng.randf_range(.33,.65))
			if iz%2==0:
				for side in [-1,1]:
					fern(Vector3(cx+side*rng.randf_range(5.2,7.4),0,z+rng.randf_range(-.8,.8)),rng.randf_range(.58,1.05))
			if iz%4==0:
				for side in [-1,1]:
					var p=Vector3(cx+side*rng.randf_range(3.8,5.6),0,z)
					stone(p,rng.randf_range(.15,.31),rock,false)
					stone(p+Vector3(side*.55,0,.45),rng.randf_range(.12,.23),dark,false)
			if iz%13==0 and iz>0:
				lamp(Vector3(cx+5.3,.75,z),Color("#76d8ce"),6.0)
		else:
			var room_widen = clampf((end_z+23-z)*.85,0,13)
			for side in [-1,1]:
				stone(Vector3(cx+side*(rng.randf_range(7.0,9.9)+room_widen),0,z),rng.randf_range(1.3,2.6),rock,true)
				stone(Vector3(cx+side*(rng.randf_range(11,15.8)+room_widen),0,z),rng.randf_range(2.2,3.7),dark,true)
			if iz%3 == 0 and z > end_z+18:
				stone(Vector3(cx+rng.randf_range(-5,5),0,z),rng.randf_range(.3,.7),rock,false)
			if iz%5 == 0:
				eggs(Vector3(cx+(-1 if iz%2 == 0 else 1)*4.1,0,z))
			if iz%4==0:
				for side in [-1,1]:
					var spot=Vector3(cx+side*(6.6+room_widen),0,z)
					crystals(spot)
					stone(spot+Vector3(side*1.2,0,-.8),rng.randf_range(.8,1.7),dark,false)
			if iz%7==0 and z>end_z+18:
				lamp(Vector3(cx-5.7,.75,z),Color("#dcb278"),7.0)
		if iz%10 == 0 and not menu and iz>3:
			supply(Vector3(cx+(-3.5 if iz%20 == 0 else 3.5),0,z))
	if not menu:
		if stage == 0:
			outpost(Vector3(center(end_z),0,end_z-2))
			outpost(Vector3(center(13),0,15),true)
		elif stage == 1:
			queen_arena()
		else:
			android_chamber()
		for l in landmarks:
			M.tube(self,l+Vector3(0,.025,0),.32,.32,.04,M.mat(Color("#72bfba"),.4,.8),12)
		beacon = Node3D.new()
		add_child(beacon)
		var ring = TorusMesh.new()
		ring.inner_radius = .9
		ring.outer_radius = 1.03
		M.shape(beacon,ring,Vector3(0,.065,0),M.mat(Color("#8be7d5"),0,1.0))
		M.box(beacon,Vector3(0,1.5,0),Vector3(.075,3,.075),M.mat(Color("#8be7d5"),0,1.0))
		goal = beacon
	var excluded: Array=[]
	for item in resupplies:excluded.append(item.node)
	if is_instance_valid(beacon):excluded.append(beacon)
	V.batch_static(self,excluded)
	if stage == 0:
		add_rain()

func stone(at: Vector3, size: float, material: Material, solid: bool) -> void:
	var n = V.crag(self,at+Vector3(0,size*.48,0),Vector3(size,size*.88,size*.82),material,rng.randi_range(0,8))
	if solid:
		var face = V.crag(self,at+Vector3(rng.randf_range(-.3,.3)*size,size*.73,.24*size),Vector3(size*.62,size*.52,size*.68),M.mat(palette[stage][1].lightened(.12),.04),rng.randi_range(0,8))
		face.rotation.y=rng.randf_range(0,TAU)
	n.rotation = Vector3(rng.randf_range(-.25,.3),rng.randf_range(0,TAU),rng.randf_range(-.2,.3))
	if solid:
		barriers.append([at,size*.74])

func tree(at: Vector3, s: float) -> void:
	var root = Node3D.new()
	root.position = at
	root.rotation.y = rng.randf_range(0,TAU)
	root.scale = Vector3.ONE*s
	add_child(root)
	var bark = M.mat(Color("#514b3a"),.02,0,.93)
	var bark_l = M.mat(Color("#75624a"),.02,0,.96)
	var leaf = M.mat(Color("#34624b"),.0,0,.94)
	var leaf2 = M.mat(Color("#537e58"),.0,0,.94)
	var leaf3 = M.mat(Color("#294f41"),.0,0,.94)
	M.tube(root,Vector3(0,1.75,0),.16,.37,3.5,bark,10)
	for i in range(4):
		var a = i*TAU/4
		var off = Vector3(cos(a),0,sin(a))
		M.limb(root,off*.10+Vector3(0,.52,0),off*.92+Vector3(0,.06,0),.13,bark)
		M.limb(root,off*.30+Vector3(0,.2,0),off*.13+Vector3(0,2.6,0),.044,bark_l)
		var tip = off*(1.0 if i%2==0 else 1.31)+Vector3(0,3.7+i*.23,0)
		M.limb(root,Vector3(0,2.1+i*.26,0),tip,.15,bark)
		var crown=V.crag(root,tip,Vector3(1.45,1.08,1.34),leaf if i%2 == 0 else leaf2,i,true)
		crown.rotation.y=a
		V.crag(root,tip+off*.56+Vector3(0,.29,0),Vector3(.92,.68,1.03),leaf3,i+3,true)
	V.crag(root,Vector3(0,4.81,0),Vector3(1.51,1.0,1.37),leaf,8,true)
	barriers.append([at,.64*s])

func bush(at: Vector3, s: float) -> void:
	for i in range(3):
		var leaf = V.crag(self,at+Vector3((i-1)*s*.60,s*.40,0),Vector3(s*.64,s*.72,s*.48),M.mat(Color("#56865d") if i%2==0 else Color("#325b47")),i+2,true)
		leaf.rotation.z = (i-1)*.4
	if rng.randf()<.25:
		M.ellipsoid(self,at+Vector3(0,s*.72,0),Vector3(.085,.10,.085),M.mat(Color("#9fe2b0"),0,.85),8)

func fern(at: Vector3, s: float) -> void:
	var root=Node3D.new()
	root.position=at
	root.scale=Vector3.ONE*s
	root.rotation.y=rng.randf_range(0,TAU)
	add_child(root)
	var green=M.mat(Color("#659660"),0,0,.88)
	var shade=M.mat(Color("#2d6048"))
	for i in range(5):
		var a=i*TAU/5
		var v=Vector3(cos(a),0,sin(a))
		var blade=V.crag(root,v*.34+Vector3(0,.27,0),Vector3(.085,.43,.51),green if i%2==0 else shade,i+1,true)
		blade.rotation.y=a-PI/2
		blade.rotation.x=.85
		M.limb(root,Vector3(0,.06,0),v*.67+Vector3(0,.29,0),.018,green)

func crystals(at: Vector3) -> void:
	var base=M.mat(Color("#554253"),.22)
	var shard=M.mat(Color("#b77568"),.24,.13,.37)
	for i in range(3):
		var p=at+Vector3((i-1)*.28,.28+.11*i,sin(i*1.5)*.23)
		var n=M.tube(self,p,.015,.22,.7+.23*i,shard if i==1 else base,5)
		n.rotation.z=(i-1)*.32
		n.rotation.y=i
	var plant=M.ellipsoid(self,at+Vector3(.42,.16,.36),Vector3(.26,.19,.26),M.mat(Color("#b98062"),.1,.24),10)
	plant.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func eggs(at: Vector3) -> void:
	var membrane=M.mat(Color("#846657"),.10,0,.40)
	var tissue=M.mat(Color("#653b38"),.1,0,.47)
	var core=M.mat(Color("#e3ad70"),.12,.7,.25)
	for i in range(5):
		var p = at+Vector3(rng.randf_range(-.7,.7),0,rng.randf_range(-.9,.9))
		var n=V.crag(self,p+Vector3(0,.40,0),Vector3(.34,.55,.35),membrane,i)
		n.rotation.z=rng.randf_range(-.22,.22)
		M.ellipsoid(self,p+Vector3(0,.65,-.19),Vector3(.15,.22,.14),core,10)
		for side in [-1,1]:
			M.limb(self,p+Vector3(side*.1,.35,0),p+Vector3(side*.48,.025,.28),.07,tissue)
		M.ellipsoid(self,p+Vector3(0,.055,.04),Vector3(.48,.065,.48),tissue,9)
func lamp(at: Vector3, col: Color, radius: float = 10.0) -> void:
	M.box(self,at,Vector3(.28,1.5,.28),M.mat(Color("#354750"),.35))
	M.box(self,at+Vector3(0,.64,0),Vector3(.4,.17,.4),M.mat(col,.2,1.5))
	var light = OmniLight3D.new()
	light.position = at+Vector3(0,.8,0)
	light.light_color = col
	light.light_energy = 1.55
	light.omni_range = radius
	light.shadow_enabled = false
	add_child(light)

func supply(at: Vector3) -> void:
	var root = Node3D.new()
	root.position = at
	add_child(root)
	M.box(root,Vector3(0,.33,0),Vector3(.9,.66,.75),M.mat(Color("#3b5358"),.42))
	M.box(root,Vector3(0,.68,0),Vector3(.98,.11,.81),M.mat(Color("#677d7e"),.35))
	for x in [-.30,.30]:
		M.box(root,Vector3(x,.34,0),Vector3(.06,.66,.79),M.mat(Color("#212b32"),.55))
	M.box(root,Vector3(0,.40,-.40),Vector3(.32,.10,.025),M.mat(Color("#9fdbc2"),0,.9))
	resupplies.append({"node":root,"position":at,"taken":false})

func outpost(at: Vector3, camp: bool = false) -> void:
	var steel = M.mat(Color("#42525c"),.60)
	var stripe = M.mat(Color("#bd9b60"),.3)
	var w = 8.0 if camp else 12.0
	var z = at.z
	for side in [-1,1]:
		M.box(self,Vector3(at.x+side*(w/2+2),1.9,z),Vector3(4,3.8,8),steel)
		M.box(self,Vector3(at.x+side*(w/2+2),3.84,z),Vector3(4.3,.18,8.3),M.mat(Color("#647c86"),.6))
		M.box(self,Vector3(at.x+side*(w/2+2),1.65,z+4.02),Vector3(2.1,1.4,.10),M.mat(Color("#75adad"),.2,.5))
		barriers.append([Vector3(at.x+side*(w/2+2),0,z),2.1])
		lamp(Vector3(at.x+side*3.7,1,z+4),Color("#6ae2dc"),9)
	M.box(self,Vector3(at.x,3.7,z),Vector3(w,1.3,.7),steel)
	for i in range(8):
		M.box(self,Vector3(at.x-w/2+.55+i*w/9,3.65,z+.37),Vector3(.45,.18,.09),stripe)
	M.box(self,Vector3(at.x,.045,z+1.3),Vector3(w,.07,8.2),M.mat(Color("#657378"),.42))
	var label = Label3D.new()
	label.text = "KARETH  //  POSTO DE CAMPO" if camp else "KARETH  //  PORTÃO DE SEGURANÇA"
	label.position = Vector3(at.x,4.25,z+.42)
	label.pixel_size = .012
	label.font_size = 36
	label.modulate = Color("#d5f6ef")
	add_child(label)

func ship_segment(cx: float,z: float,i: int) -> void:
	var steel = M.mat(Color("#4b626e"),.40,0,.58)
	var edge = M.mat(Color("#94a1a4"),.38,0,.44)
	var black = M.mat(Color("#202a2f"),.28,0,.65)
	for side in [-1,1]:
		var wall_x = cx+side*7.4
		M.box(self,Vector3(wall_x,1.1,z),Vector3(.58,2.2,2.22),steel)
		M.box(self,Vector3(wall_x,2.28,z),Vector3(.75,.18,2.26),edge)
		M.box(self,Vector3(wall_x-side*.36,.18,z),Vector3(.18,.27,2.16),black)
		M.box(self,Vector3(wall_x-side*.33,1.89,z),Vector3(.12,.11,2.15),black)
		M.box(self,Vector3(wall_x-side*.36,2.07,z),Vector3(.09,.065,1.64),M.mat(Color("#7cbbbd"),.15,.25))
		var pipe=M.tube(self,Vector3(wall_x-side*.74,.39,z),.085,.085,2.19,edge,8)
		pipe.rotation.x=PI/2
		if i%4==0:
			for j in range(3):
				M.box(self,Vector3(wall_x-side*.41,.83+j*.21,z),Vector3(.09,.072,.97),black)
			M.box(self,Vector3(wall_x-side*.45,1.46,z+.43),Vector3(.1,.12,.19),M.mat(Color("#da915b"),0,.9))
		if i%8==1:
			var cabinet=Vector3(wall_x-side*.96,.56,z)
			M.box(self,cabinet,Vector3(.85,1.12,1.16),black)
			M.box(self,cabinet+Vector3(-side*.44,.28,0),Vector3(.055,.32,.73),M.mat(Color("#6eb3c3"),.2,.66,.38))
			for j in range(3):
				M.box(self,cabinet+Vector3(-side*.45,-.03,j*.22-.22),Vector3(.063,.065,.12),edge)
		if i%2 == 0:
			M.box(self,Vector3(wall_x-side*.34,1.3,z),Vector3(.13,1.65,.54),black)
		if i%7 == 0:
			lamp(Vector3(wall_x-side*.5,1.1,z),Color("#c87056") if i%14==0 else Color("#7ca6b5"),6.0)
		if i%9 == 0:
			eggs(Vector3(cx+side*5.75,0,z+1))
		if i%5 == 0:
			M.box(self,Vector3(wall_x-side*1.5,.28,z),Vector3(1.3,.55,1.25),black)
			barriers.append([Vector3(wall_x-side*1.5,0,z),.66])
	M.box(self,Vector3(cx,.014,z+.9),Vector3(12,.027,.035),black)
	for side in [-1,1]:
		M.box(self,Vector3(cx+side*4.8,.026,z),Vector3(.065,.05,1.8),M.mat(Color("#ad8559"),.25,.08))
	if i%11 == 0:
		for side in [-1,1]:
			M.box(self,Vector3(cx+side*4.6,1.3,z),Vector3(.35,2.65,.48),edge)
		M.box(self,Vector3(cx,2.72,z),Vector3(9.4,.42,.48),steel)
		M.box(self,Vector3(cx,2.94,z),Vector3(3.4,.04,.19),M.mat(Color("#9bd4d1"),.2,.9))
		for side in [-1,1]:
			M.box(self,Vector3(cx+side*3.9,2.94,z),Vector3(.55,.055,.23),M.mat(Color("#e8a65e"),.1,.65))
	if i%6==2:
		for side in [-1,1]:
			var debris=Vector3(cx+side*rng.randf_range(4.2,5.7),.06,z)
			for k in range(3):
				var n=M.box(self,debris+Vector3(k*.28,0,sin(k)*.3),Vector3(.4,.11,.25),edge if k%2==0 else black)
				n.rotation.y=rng.randf_range(0,TAU)

func queen_arena() -> void:
	var p = Vector3(center(end_z),0,end_z)
	for i in range(9):
		var a = i*TAU/9
		eggs(p+Vector3(cos(a)*13.2,0,sin(a)*7.3))
	lamp(p+Vector3(0,1,-4),Color("#dd854c"),12)

func android_chamber() -> void:
	var p = Vector3(center(end_z),0,end_z)
	M.box(self,p+Vector3(0,.38,0),Vector3(2.8,.76,3.4),M.mat(Color("#66727e"),.50))
	var android = M.soldier({"suit":2,"color":3,"helmet":1,"weapon":3},true)
	android.position = p+Vector3(0,.76,1.0)
	android.rotation.x = -PI/2
	add_child(android)
	lamp(p+Vector3(-3,1,0),Color("#a7d6c6"),8)
	lamp(p+Vector3(3,1,0),Color("#b24a40"),8)

func add_rain() -> void:
	rain = GPUParticles3D.new()
	rain.amount = 540
	rain.lifetime = .8
	rain.visibility_aabb = AABB(Vector3(-17,-10,-17),Vector3(34,25,34))
	var proc = ParticleProcessMaterial.new()
	proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc.emission_box_extents = Vector3(14,.1,12)
	proc.direction = Vector3(-.18,-1,.1)
	proc.spread = 7
	proc.initial_velocity_min = 19
	proc.initial_velocity_max = 25
	proc.gravity = Vector3(0,-6,0)
	rain.process_material = proc
	var drop = BoxMesh.new()
	drop.size = Vector3(.013,.65,.013)
	drop.material = M.mat(Color(0.66,0.86,0.92,.29),0,.3)
	rain.draw_pass_1 = drop
	add_child(rain)

func move_pos(old: Vector3, desired: Vector3, radius: float=.35) -> Vector3:
	var p = desired
	p.y = old.y
	p.z = clampf(p.z,end_z-2,12.0)
	var c = center(p.z)
	var margin = 7.7 if stage != 2 else 6.65
	if stage==1:margin+=clampf((end_z+23-p.z)*.85,0,13)
	p.x = clampf(p.x,c-margin+radius,c+margin-radius)
	for b in barriers:
		var d = Vector2(p.x-b[0].x,p.z-b[0].z)
		var rr = float(b[1])+radius
		if d.length_squared() < rr*rr:
			if d.length_squared() < .0001: d = Vector2.RIGHT
			d = d.normalized()*rr
			p.x = b[0].x+d.x
			p.z = b[0].z+d.y
	return p

func tick(player: Vector3, target: Vector3, delta: float) -> void:
	if is_instance_valid(beacon):
		beacon.position = target
		beacon.rotation.y += delta*.8
	if is_instance_valid(rain):
		rain.position = player+Vector3(0,10,-2)
