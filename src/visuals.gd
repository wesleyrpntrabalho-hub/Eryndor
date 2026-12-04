extends RefCounted
# Shared procedural rendering assets. No external images or licensed meshes.
const M = preload("res://src/model.gd")
const Ground = preload("res://assets/ground.gdshader")
static var ground_noise: NoiseTexture2D
static var rocks: Dictionary = {}
static var foliage: Dictionary = {}
static var contact_material: StandardMaterial3D

static func ground_material(stage: int) -> ShaderMaterial:
	if ground_noise == null:
		var noise = FastNoiseLite.new()
		noise.seed = 7332
		noise.frequency = .045
		noise.fractal_octaves = 4
		ground_noise = NoiseTexture2D.new()
		ground_noise.width = 256
		ground_noise.height = 256
		ground_noise.seamless = true
		ground_noise.generate_mipmaps = true
		ground_noise.noise = noise
	var mat = ShaderMaterial.new()
	mat.shader = Ground
	mat.set_shader_parameter("biome",stage)
	mat.set_shader_parameter("detail_noise",ground_noise)
	return mat

# Irregular silhouettes built once from a sphere's tessellation, then instanced.
static func irregular(seed: int, leaves: bool = false) -> ArrayMesh:
	var cache = foliage if leaves else rocks
	if cache.has(seed): return cache[seed]
	var source = SphereMesh.new()
	source.radius = 1
	source.height = 2
	source.radial_segments = 12 if leaves else 10
	source.rings = 7 if leaves else 5
	var arrays = source.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var noise = FastNoiseLite.new()
	noise.seed = seed * 1031 + 987
	noise.frequency = 1.7 if leaves else 1.2
	for i in verts.size():
		var p = verts[i]
		var a = noise.get_noise_3dv(p*2.7)
		var b = noise.get_noise_3dv(p*5.4+Vector3(13,5,7))
		verts[i] = p * (1.0 + a*.29 + b*.12)
		if not leaves:
			verts[i].y *= 1.0 + a*.18
	arrays[Mesh.ARRAY_VERTEX] = verts
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	cache[seed] = mesh
	return mesh

static func crag(parent: Node3D, pos: Vector3, scale: Vector3, material: Material, seed: int, leaves: bool = false) -> MeshInstance3D:
	var n = M.shape(parent,irregular(posmod(seed,9),leaves),pos,material)
	n.scale = scale
	return n

# Contact shading keeps moving characters grounded even with low-cost shadow settings.
static func contact(parent: Node3D, radius: float = .68) -> void:
	if contact_material == null:
		var image = Image.create(64,64,false,Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var d = Vector2((x-31.5)/31.5,(y-31.5)/31.5).length()
				image.set_pixel(x,y,Color(.014,.022,.027,.54*pow(maxf(0.0,1.0-d),1.25)))
		contact_material = StandardMaterial3D.new()
		contact_material.albedo_texture = ImageTexture.create_from_image(image)
		contact_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		contact_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		contact_material.no_depth_test = false
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(radius*2.8,radius*2.8)
	var n = M.shape(parent,mesh,Vector3(0,.034,0),contact_material)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Batch only static scenery, in small chunks for frustum culling.
# Supplies, moving objective markers and the actors are deliberately excluded.
static func collect_static(node: Node, groups: Dictionary, skip: Array) -> void:
	if skip.has(node): return
	if node is MeshInstance3D:
		var mi = node as MeshInstance3D
		if mi.mesh != null and mi.material_override != null:
			var p = mi.global_position
			var key = "%s:%s:%d:%d:%d" % [mi.mesh.get_rid(),mi.material_override.get_rid(),floori(p.x/12.0),floori(p.z/12.0),mi.cast_shadow]
			if not groups.has(key): groups[key] = []
			groups[key].append(mi)
	for child in node.get_children():
		collect_static(child,groups,skip)

static func batch_static(world: Node3D, skip: Array) -> void:
	var groups = {}
	collect_static(world,groups,skip)
	for key in groups:
		var nodes: Array = groups[key]
		if nodes.size() < 3: continue
		var first: MeshInstance3D = nodes[0]
		var batch = MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = first.mesh
		batch.instance_count = nodes.size()
		var inst = MultiMeshInstance3D.new()
		inst.multimesh = batch
		inst.material_override = first.material_override
		inst.cast_shadow = first.cast_shadow
		world.add_child(inst)
		for i in nodes.size():
			var part: MeshInstance3D = nodes[i]
			batch.set_instance_transform(i,world.global_transform.affine_inverse()*part.global_transform)
			part.get_parent().remove_child(part)
			part.queue_free()
