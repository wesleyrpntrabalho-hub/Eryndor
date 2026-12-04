extends RefCounted
## Planar aiming and hit volumes use the actual projected camera geometry.
const HIT_RADII = [Vector2(.91,1.10),Vector2(.65,1.13),Vector2(.76,1.18),Vector2(.82,1.50),Vector2(.73,1.15)]
static func flat(v: Vector3) -> Vector3:
	return Vector3(v.x,0,v.z)

static func screen_plane(camera: Camera3D,pixel: Vector2,height: float) -> Vector3:
	var origin=camera.project_ray_origin(pixel)
	var ray=camera.project_ray_normal(pixel)
	if absf(ray.y)<.0001:return Vector3(origin.x,height,origin.z)
	return origin+ray*((height-origin.y)/ray.y)

static func screen_direction(camera: Camera3D,at: Vector3,screen_dir: Vector2) -> Vector3:
	var pixel=camera.unproject_position(at)
	return flat(screen_plane(camera,pixel+screen_dir*120.0,at.y)-at).normalized()

# Ray vs oriented ellipse: nearest ENTRY (not centre) and overlapping origins.
static func ellipse_entry(origin: Vector3,dir: Vector3,center: Vector3,yaw: float,radii: Vector2) -> float:
	var o=flat(origin-center).rotated(Vector3.UP,-yaw)
	var d=flat(dir).rotated(Vector3.UP,-yaw)
	var ox=o.x/radii.x;var oz=o.z/radii.y
	var dx=d.x/radii.x;var dz=d.z/radii.y
	var a=dx*dx+dz*dz
	if a<.000001:return INF
	var c=ox*ox+oz*oz-1.0
	if c<=0:return 0.0
	var b=2.0*(ox*dx+oz*dz)
	var disc=b*b-4*a*c
	if disc<0:return INF
	var t=(-b-sqrt(disc))/(2*a)
	return t if t>=0 else INF

static func enemy_entry(origin: Vector3,dir: Vector3,enemy: Dictionary) -> float:
	var n: Node3D=enemy.node
	var base: Vector2=HIT_RADII[int(enemy.kind)]
	return ellipse_entry(origin,dir,n.position,n.rotation.y,base*Vector2(n.scale.x,n.scale.z))
