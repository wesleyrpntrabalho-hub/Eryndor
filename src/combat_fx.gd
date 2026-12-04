extends Node3D
# Bounded, pooled presentation layer. Does not modify collision, damage, or RNG
# used by game rules. All meshes and textures are generated at startup.
const STAIN_LIMIT = 240
const DROP_LIMIT = 160
const SMOKE_LIMIT = 24
const CORPSE_LIMIT = 10
const BLOOD = [Color("#822522"),Color("#a43b2a"),Color("#913428"),Color("#842139"),Color("#6f8b37")]
const HUMAN_BLOOD = Color("#9e2429")
static var stain_texture: ImageTexture
static var smoke_texture: ImageTexture
var random = RandomNumberGenerator.new()
var ground: MultiMesh
var airborne: MultiMesh
var smoke_mesh: MultiMesh
var stains: Array = []
var drops: Array = []
var smoke: Array = []
var corpses: Array[Node3D] = []
var stain_cursor = 0
var blood_enabled = true
var grid
var stage = 0
var atmosphere_timer=0.0

static func pattern(cloud: bool) -> ImageTexture:
	var img=Image.create(128,128,false,Image.FORMAT_RGBA8)
	var noise=FastNoiseLite.new()
	noise.seed=9418 if cloud else 7214
	noise.frequency=.067
	noise.fractal_octaves=3
	var r=RandomNumberGenerator.new();r.seed=9171
	var satellites: Array=[]
	for i in 18:
		var a=r.randf_range(0,TAU);var d=r.randf_range(.36,.87)
		satellites.append([Vector2(cos(a),sin(a))*d,r.randf_range(.018,.073)])
	for y in 128:
		for x in 128:
			var p=Vector2((x-63.5)/63.5,(y-63.5)/63.5)
			var n=noise.get_noise_2d(float(x),float(y))
			var density=p.length()
			var alpha=0.0
			var tone=1.0
			if cloud:
				alpha=pow(maxf(0.0,1.0-density),1.7)*clampf(.78+n*.9,0.0,1.0)
			else:
				var a=p.angle()
				var edge=.49+sin(a*5.0+.4)*.11+cos(a*9.0)*.063+n*.13
				# Torn-edged central pool, fine splatter around it, mottled surface.
				alpha=1.0-smoothstep(edge-.035,edge+.024,density)
				for s in satellites:
					alpha=maxf(alpha,1.0-smoothstep(float(s[1])*.55,float(s[1]),p.distance_to(s[0])))
				tone=clampf(.68+n*.55+sin(a*6.0)*.06,.38,1.0)
				alpha*=.94
			img.set_pixel(x,y,Color(tone,tone,tone,alpha))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func make_batch(mesh: Mesh,mat: StandardMaterial3D,capacity: int) -> MultiMesh:
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=mesh
	mm.instance_count=capacity
	mm.visible_instance_count=0
	var node=MultiMeshInstance3D.new()
	node.multimesh=mm;node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Explicit bounds avoid stale dynamic instance culling on Compatibility.
	node.custom_aabb=AABB(Vector3(-400,-3,-400),Vector3(800,25,800))
	add_child(node)
	return mm

func setup(map,which: int,enabled: bool) -> void:
	grid=map;stage=which;blood_enabled=enabled
	random.seed=79183+which
	if stain_texture==null:stain_texture=pattern(false)
	if smoke_texture==null:smoke_texture=pattern(true)
	var mat=StandardMaterial3D.new()
	mat.albedo_texture=stain_texture;mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness=.39
	var plane=PlaneMesh.new();plane.size=Vector2(2,2)
	ground=make_batch(plane,mat,STAIN_LIMIT)
	var drop_mat=StandardMaterial3D.new()
	drop_mat.vertex_color_use_as_albedo=true;drop_mat.roughness=.36
	var drop_mesh=SphereMesh.new()
	drop_mesh.radial_segments=6;drop_mesh.rings=3;drop_mesh.radius=.5;drop_mesh.height=1.0
	airborne=make_batch(drop_mesh,drop_mat,DROP_LIMIT)
	var smat=StandardMaterial3D.new()
	smat.vertex_color_use_as_albedo=true;smat.albedo_texture=smoke_texture
	smat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var cloud=PlaneMesh.new();cloud.size=Vector2(2,2)
	smoke_mesh=make_batch(cloud,smat,SMOKE_LIMIT)

func stain(at: Vector3,radius: float,color: Color,dir: Vector3=Vector3.ZERO,organic: bool=true) -> bool:
	if organic and not blood_enabled:return false
	var p=Vector3(at.x,.008,at.z)
	# Keep the entire splatter in traversable floor space, not under walls.
	var r=radius
	while r>.09 and not grid.is_open(p,r*1.24):r*=.57
	if r<=.09:return false
	var angle=random.randf_range(0,TAU)
	if dir.length_squared()>.01:angle=atan2(dir.x,dir.z)+random.randf_range(-.35,.35)
	var basis=Basis(Vector3.UP,angle)*Basis.from_scale(Vector3(r*.78,1,r*1.17))
	# Tiny deterministic height offsets keep intersecting stains from z-fighting.
	p.y+=float(stain_cursor%13)*.0004
	var col=color.darkened(random.randf_range(0,.22))
	var t=Transform3D(basis,p)
	var entry={"position":p,"radius":r,"organic":organic,"color":col}
	var slot=stain_cursor
	if stains.size()<STAIN_LIMIT:
		stains.append(entry)
	else:stains[slot]=entry
	ground.set_instance_transform(slot,t);ground.set_instance_color(slot,col)
	stain_cursor=(stain_cursor+1)%STAIN_LIMIT
	ground.visible_instance_count=stains.size()
	return true

func particle(at: Vector3,vel: Vector3,color: Color,size: Vector3,life: float,organic: bool=false,mark: bool=false) -> void:
	if drops.size()>=DROP_LIMIT or (organic and not blood_enabled):return
	drops.append({"position":at,"velocity":vel,"color":color,"size":size,"life":life,"organic":organic,"mark":mark})

func fluid(at: Vector3,dir: Vector3,color: Color,amount: float,body: Vector3,fatal: bool=false) -> void:
	if not blood_enabled:return
	var vector=Vector3(dir.x,0,dir.z).normalized()
	if vector.length_squared()<.01:vector=Vector3.FORWARD.rotated(Vector3.UP,random.randf_range(0,TAU))
	# Entrance splash and scattered droplets travel along the impact force.
	var strength=clampf(amount/35.0,.40,2.05)
	var center=body+vector*(.32 if not fatal else .14)
	if not grid.line_clear(body,center,0):center=body
	stain(center,(.36+.17*strength)*(1.9 if fatal else 1.0),color,vector)
	var count=clampi(int(4+strength*4)+(6 if fatal else 0),4,17)
	for i in count:
		var heading=vector.rotated(Vector3.UP,random.randf_range(-1.25,1.25))
		var vel=heading*random.randf_range(.8,4.2)*strength+Vector3.UP*random.randf_range(.4,2.6)
		var s=random.randf_range(.055,.115)*minf(1.45,strength+.25)
		particle(at,vel,color.lightened(.08),Vector3(s,s*1.7,s),random.randf_range(.42,.90),true,i%3==0)

func enemy_fluid(kind: int,at: Vector3,dir: Vector3,amount: float,body: Vector3,fatal: bool) -> void:
	fluid(at,dir,BLOOD[clampi(kind,0,4)],amount,body,fatal)
	if fatal:
		stain(body,2.1 if kind==3 else (.92 if kind==2 else .68),BLOOD[kind],dir)

func puff(at: Vector3,vel: Vector3,size: float,color: Color,life: float) -> void:
	if smoke.size()>=SMOKE_LIMIT:return
	smoke.append({"position":at,"velocity":vel,"size":size,"color":color,"life":life,"duration":life,"angle":random.randf_range(0,TAU)})

func metal(at: Vector3,dir: Vector3) -> void:
	var heading=-dir.normalized()
	for i in 5:
		var vel=heading.rotated(Vector3.UP,random.randf_range(-1.3,1.3))*random.randf_range(1.1,4.4)+Vector3.UP*random.randf_range(1.4,3.8)
		particle(at,vel,Color("#f6bd72") if i<3 else Color("#8b938f"),Vector3(.05,.15,.05),.32)
	puff(at,Vector3.UP*.65,.22,Color(.61,.58,.52,.46),.65)

func casing(at: Vector3,dir: Vector3,heavy: bool=false) -> void:
	var side=dir.cross(Vector3.UP).normalized()
	particle(at+Vector3.UP*.10-side*.22,side*random.randf_range(1.6,3.0)+Vector3.UP*1.6,Color("#c9a268"),Vector3(.075,.20 if heavy else .13,.075),.95)
	puff(at+dir*.18,dir*.55+Vector3.UP*.75,.21 if heavy else .13,Color(.68,.67,.63,.34),.50)

func explosion(at: Vector3) -> void:
	stain(at,1.25,Color("#292626"),Vector3.ZERO,false)
	for i in 12:
		var a=random.randf_range(0,TAU)
		var vel=Vector3(cos(a)*3.4,random.randf_range(1,5),sin(a)*3.4)
		particle(at+Vector3.UP*.3,vel,Color("#d39b64"),Vector3(.09,.18,.09),.65)
	for i in 6:
		var a=random.randf_range(0,TAU)
		puff(at+Vector3(cos(a)*.35,.2,sin(a)*.35),Vector3(cos(a)*.7,1.2,sin(a)*.7),.70,Color(.39,.36,.31,.66),1.9)

func gather_parts(node: Node,groups: Dictionary) -> void:
	if node is MeshInstance3D and node.mesh!=null and node.visible:
		var mat:Material=node.material_override
		if not groups.has(mat):groups[mat]=[]
		groups[mat].append(node)
	for child in node.get_children():gather_parts(child,groups)

func freeze_geometry(node: Node3D) -> void:
	# Once the collapse finishes, freeze the articulated parts into grouped
	# meshes. Ten bodies then cost a few draws each, not hundreds of limbs.
	var groups={}
	gather_parts(node,groups)
	for mat in groups:
		var parts:Array=groups[mat]
		if parts.size()<2:continue
		var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part in parts:
			var transform:Transform3D=node.global_transform.affine_inverse()*part.global_transform
			for surface in part.mesh.get_surface_count():st.append_from(part.mesh,surface,transform)
		var combined=st.commit()
		if combined==null:continue
		var batch=MeshInstance3D.new()
		batch.mesh=combined;batch.material_override=mat
		# Static contact shading remains; corpses do not consume dynamic shadows.
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(batch)
		for part in parts:
			part.get_parent().remove_child(part);part.queue_free()

func atmosphere(player: Vector3,delta: float) -> void:
	atmosphere_timer-=delta
	if atmosphere_timer>0:return
	atmosphere_timer=1.7 if stage==0 else 2.5
	var a=random.randf_range(0.0,TAU)
	var at=player+Vector3(cos(a),0,sin(a))*random.randf_range(5.5,10.0)
	if not grid.is_open(at,.5):return
	var tint=[Color(.42,.58,.56,.16),Color(.59,.46,.36,.15),Color(.52,.62,.66,.19)][stage]
	puff(at+Vector3.UP*.25,Vector3(.35,.12,.18),1.35 if stage==0 else .9,tint,3.2)

func retain_corpse(node: Node3D) -> void:
	if not is_instance_valid(node):return
	freeze_geometry(node)
	corpses.append(node)
	# Near bodies preserve battle aftermath. Oldest is retired once the mobile
	# geometry budget is full; stains remain independent of the model.
	if corpses.size()>CORPSE_LIMIT:
		var old=corpses.pop_front()
		if is_instance_valid(old):old.queue_free()

func tick(delta: float) -> void:
	for i in range(drops.size()-1,-1,-1):
		var d=drops[i]
		var prev: Vector3=d.position
		d.velocity.y-=delta*10.5
		d.position+=d.velocity*delta
		d.life-=delta
		var collided=not grid.line_clear(prev,d.position,0.0)
		if collided or d.position.y<=.02 or d.life<=0:
			if d.mark and not collided and d.position.y<=.02:
				stain(d.position,random.randf_range(.11,.23),d.color,d.velocity)
			drops.remove_at(i)
	for i in drops.size():
		var d=drops[i]
		var v:Vector3=d.velocity
		var rotation=Basis(Quaternion(Vector3.UP,v.normalized())) if v.length_squared()>.001 else Basis.IDENTITY
		airborne.set_instance_transform(i,Transform3D(rotation*Basis.from_scale(d.size),d.position))
		airborne.set_instance_color(i,d.color)
	airborne.visible_instance_count=drops.size()
	for i in range(smoke.size()-1,-1,-1):
		var s=smoke[i];s.life-=delta;s.position+=s.velocity*delta;s.size+=delta*.55
		if s.life<=0 or not grid.is_open(s.position):smoke.remove_at(i)
	for i in smoke.size():
		var s=smoke[i];var c:Color=s.color
		c.a*=smoothstep(0.0,.15,1.0-float(s.life)/s.duration)*minf(1.0,float(s.life)/.5)
		smoke_mesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,float(s.angle)).scaled(Vector3(s.size,1,s.size)),s.position))
		smoke_mesh.set_instance_color(i,c)
	smoke_mesh.visible_instance_count=smoke.size()
