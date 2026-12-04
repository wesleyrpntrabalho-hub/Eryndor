extends Node3D
const M = preload("res://src/model.gd")
const V = preload("res://src/visuals.gd")
const FieldStory = preload("res://src/field_story.gd")
var rng = RandomNumberGenerator.new()
var barriers: Array = []
var stage: int = 0
var end_z: float = -110.0
var landmarks: Array[Vector3] = []
var resupplies: Array = []
var story_objects: Array[Dictionary]=[]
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
const Layout = preload("res://src/map_layout.gd")
const TILE = 2.0
const ROOM_SPACING = 12
var cells: Dictionary = {}
var cover_cells: Dictionary = {}
var rooms: Array = []
var room_links: Array = []
var objective_rooms: Array = []
var optional_rooms: Array = []
var start_pos: Vector3
var exit_pos: Vector3
var astar = AStarGrid2D.new()
var path_cache: Dictionary = {}
var map_bounds = Rect2i()
var beacon_target: Vector3
var route_tick = 0.0

func cell_world(c: Vector2i) -> Vector3:
	return Vector3(c.x*TILE,0,c.y*TILE)

func world_cell(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x/TILE),roundi(p.z/TILE))

func room_at(p: Vector3) -> int:
	return int(cells.get(world_cell(p),-1))

func room_name(id: int) -> String:
	return str(rooms[id].name) if id>=0 and id<rooms.size() else "Ligação entre setores"

func room_position(id: int) -> Vector3:
	return cell_world(rooms[id].cell)

func center(z: float) -> float:
	# Kept for compatibility with earlier test scripts.
	if absf(z-end_z)<12.0:return exit_pos.x
	return start_pos.x

func carve_room(spec: Array,id: int) -> void:
	var c: Vector2i=spec[0]*ROOM_SPACING
	var size: Vector2i=spec[1]
	var rect=Rect2i(c-Vector2i(size.x/2,size.y/2),size)
	rooms.append({"id":id,"cell":c,"rect":rect,"name":spec[2],"log":spec[3]})
	for x in range(rect.position.x,rect.end.x):
		for y in range(rect.position.y,rect.end.y):
			cells[Vector2i(x,y)]=id

func carve_corridor(a: int,b: int) -> void:
	var p: Vector2i=rooms[a].cell
	var q: Vector2i=rooms[b].cell
	var d=Vector2i(signi(q.x-p.x),signi(q.y-p.y))
	var side=Vector2i(-d.y,d.x)
	for i in range(p.distance_to(q)+1):
		for width in range(-1,2):
			var c=p+d*i+side*width
			if not cells.has(c):cells[c]=-1

func make_grid() -> void:
	var low=Vector2i(10000,10000)
	var high=Vector2i(-10000,-10000)
	for c in cells:
		low=low.min(c);high=high.max(c)
	map_bounds=Rect2i(low,high-low+Vector2i.ONE)
	astar.region=map_bounds
	astar.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for x in range(low.x,high.x+1):
		for y in range(low.y,high.y+1):
			var c=Vector2i(x,y)
			if not passable_cell(c):astar.set_point_solid(c,true)

func passable_cell(c: Vector2i) -> bool:
	return cells.has(c) and not cover_cells.has(c)

func is_open(p: Vector3,radius: float=.0) -> bool:
	if not passable_cell(world_cell(p)):return false
	if radius<=0:return true
	for k in range(8):
		var angle=k*TAU/8
		if not passable_cell(world_cell(p+Vector3(cos(angle)*radius,0,sin(angle)*radius))):return false
	return true

func nearest_open(p: Vector3,radius: float=.35) -> Vector3:
	if is_open(p,radius):return p
	var from=world_cell(p)
	# Most corrections are on a doorway edge. Search nearby first, not the entire map.
	for ring in range(0,6):
		var best_local=INF
		var found=Vector3.ZERO
		for dx in range(-ring,ring+1):
			for dz in range(-ring,ring+1):
				if maxi(absi(dx),absi(dz))!=ring:continue
				var c=from+Vector2i(dx,dz)
				if not cells.has(c):continue
				var pos=cell_world(c)
				var dist=p.distance_squared_to(pos)
				if dist<best_local and is_open(pos,radius):best_local=dist;found=pos
		if best_local<INF:return found
	# Old checkpoints or malformed positions may be well outside the new map.
	var nearest=start_pos
	var best=INF
	for c in cells:
		var pos=cell_world(c)
		var dist=p.distance_squared_to(pos)
		if dist<best and is_open(pos,radius):best=dist;nearest=pos
	return nearest

func line_clear(a: Vector3,b: Vector3,radius: float=.25) -> bool:
	var dist=a.distance_to(b)
	var steps=maxi(1,ceili(dist/.9))
	for i in range(steps+1):
		if not is_open(a.lerp(b,float(i)/steps),radius):return false
	return true

func shot_limit(origin: Vector3,direction: Vector3,reach: float) -> float:
	# Exact XZ grid traversal, including diagonal corners. No tunnelling through
	# thin wall edges and no arbitrary .42 m ray samples.
	var d=Vector2(direction.x,direction.z).normalized()
	if d.length_squared()<.000001 or reach<=0:return 0.0
	var pos=Vector2(origin.x,origin.z)
	var c=Vector2i(floori((pos.x+TILE*.5)/TILE),floori((pos.y+TILE*.5)/TILE))
	if not passable_cell(c):return 0.0
	var step=Vector2i(signi(int(signf(d.x))),signi(int(signf(d.y))))
	var tx=INF;var tz=INF;var dx=INF;var dz=INF
	if absf(d.x)>.000001:
		tx=maxf(0.0,(float(c.x)*TILE+float(step.x)*TILE*.5-pos.x)/d.x)
		dx=TILE/absf(d.x)
	if absf(d.y)>.000001:
		tz=maxf(0.0,(float(c.y)*TILE+float(step.y)*TILE*.5-pos.y)/d.y)
		dz=TILE/absf(d.y)
	for _i in range(ceili(reach/TILE)*3+6):
		var t=minf(tx,tz)
		if t>=reach:return reach
		if absf(tx-tz)<.00001:
			if not passable_cell(c+Vector2i(step.x,0)) or not passable_cell(c+Vector2i(0,step.y)):
				return maxf(0.0,t-.025)
			c+=step;tx+=dx;tz+=dz
		elif tx<tz:
			c.x+=step.x;tx+=dx
		else:
			c.y+=step.y;tz+=dz
		if not passable_cell(c):return maxf(0.0,t-.025)
	return reach

func route(from: Vector3,to: Vector3) -> Array:
	var a=world_cell(nearest_open(from))
	var b=world_cell(nearest_open(to))
	if not cells.has(a) or not cells.has(b):return []
	var key=Vector4i(a.x,a.y,b.x,b.y)
	if not path_cache.has(key):
		if path_cache.size()>2400:path_cache.clear()
		path_cache[key]=Array(astar.get_id_path(a,b))
	return path_cache[key]

func navigate(from: Vector3,destination: Vector3,radius: float=.35) -> Vector3:
	var to=nearest_open(destination,radius)
	if line_clear(from,to,radius):return to
	var path=route(from,to)
	if path.size()<2:return to
	# Follow the furthest visible grid point, including turns through doorways.
	var next=cell_world(path[1])
	for i in range(2,mini(path.size(),6)):
		var p=cell_world(path[i])
		if line_clear(from,p,radius):next=p
		else:break
	return next

func build(which: int, _menu: bool = false) -> void:
	stage=which
	rng.seed=7638+which*690
	var design=Layout.expanded(stage)
	room_links=design.links
	objective_rooms=design.objectives
	optional_rooms=design.optional
	for i in design.rooms.size():carve_room(design.rooms[i],i)
	for link in room_links:carve_corridor(link[0],link[1])
	# Keep cover away from door axes, objective centres, extraction and terminals.
	for r in rooms:
		if int(r.id)==0 or int(r.id)==int(design.exit):continue
		var c:Vector2i=r.cell+Vector2i(-2,-1)
		if r.rect.has_point(c) and cells.get(c,-1)==r.id:cover_cells[c]=r.id
	make_grid()
	start_pos=room_position(0)
	exit_pos=room_position(int(design.exit))
	end_z=exit_pos.z
	for id in objective_rooms:landmarks.append(room_position(id))
	landmarks[-1]=exit_pos+Vector3(0,0,5.0)
	var bg=PlaneMesh.new()
	bg.size=Vector2(map_bounds.size)*TILE+Vector2(40,40)
	var bgpos=cell_world(map_bounds.position+map_bounds.size/2)
	bgpos.y=-.18
	M.shape(self,bg,bgpos,M.mat([Color("#1b2c25"),Color("#201c25"),Color("#101820")][stage],0,0,.99))
	var floor_tile=PlaneMesh.new()
	floor_tile.size=Vector2(TILE+.003,TILE+.003)
	var floor_mat=V.ground_material(stage)
	floor_mat.set_shader_parameter("room_layout",true)
	for c in cells:
		var pos=cell_world(c);pos.y=-.025
		M.shape(self,floor_tile,pos,floor_mat)
	var sides=[Vector2i(0,-1),Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0)]
	for c in cells:
		for side in sides:
			if not cells.has(c+side): boundary(c,side)
	for c in cover_cells:decorate_cover(cell_world(c))
	for r in rooms:
		decorate_room(r)
		if int(r.id) in optional_rooms:
			supply(room_position(r.id)+Vector3(0,0,2.4))
	for id in objective_rooms:
		var p=room_position(id)
		if id!=objective_rooms[-1]:supply(p+Vector3(3.5,0,3.3))
	if stage==0:
		outpost(exit_pos+Vector3(0,0,-5))
		outpost(start_pos+Vector3(0,0,5),true)
	elif stage==1:queen_arena()
	else:android_chamber()
	var excluded: Array=[]
	for s in resupplies:excluded.append(s.node)
	V.batch_static(self,excluded)
	build_story_objects()
	beacon=Node3D.new()
	add_child(beacon)
	var ring=TorusMesh.new()
	ring.inner_radius=.9;ring.outer_radius=1.05
	M.shape(beacon,ring,Vector3(0,.065,0),M.mat(Color("#8be7d5"),0,1.0))
	M.box(beacon,Vector3(0,1.0,0),Vector3(.055,2,.055),M.mat(Color("#8be7d5"),0,1.0))
	goal=beacon
	if stage==0:add_rain()

func boundary(c: Vector2i,side: Vector2i) -> void:
	var edge=cell_world(c)+Vector3(side.x,0,side.y)*(TILE*.5)
	var cross=Vector3(-side.y,0,side.x)
	var hash_value=posmod(c.x*19+c.y*31+side.x*7+side.y*3,7)
	if stage==2:
		var wall=M.mat(Color("#465c69"),.4,0,.58)
		var trim=M.mat(Color("#a5b0ae"),.4,0,.43)
		var dark=M.mat(Color("#202b33"),.35)
		var dim=Vector3(.44,2.1,TILE+.03) if side.x!=0 else Vector3(TILE+.03,2.1,.44)
		M.box(self,edge+Vector3(0,1.05,0),dim,wall)
		M.box(self,edge+Vector3(0,2.10,0),Vector3(dim.x+.12,.16,dim.z+.12),trim)
		M.box(self,edge-Vector3(side.x,0,side.y)*.25+Vector3(0,.18,0),Vector3(dim.x+.09,.32,dim.z+.03),dark)
		if hash_value%3==0:
			var n=M.box(self,edge+Vector3(0,1.15,0),Vector3(.55,1.1,.24) if side.x!=0 else Vector3(.24,1.1,.55),dark)
			M.box(self,edge-Vector3(side.x,0,side.y)*.27+Vector3(0,1.77,0),Vector3(.045,.07,.6) if side.x!=0 else Vector3(.6,.07,.045),M.mat(Color("#86b7bd"),.1,.65))
		if hash_value==0:
			M.limb(self,edge-cross*.88+Vector3(0,.36,0),edge+cross*.88+Vector3(0,.36,0),.07,trim)
	elif stage==0:
		var p=edge+Vector3(side.x,0,side.y)*1.05
		var rock=M.mat(Color("#46564a"),.03,0,.93)
		if hash_value%3==0:
			tree(p,rng.randf_range(.76,1.17))
		elif hash_value%3==1:
			bush(p,rng.randf_range(.75,1.18));fern(edge+Vector3(side.x,0,side.y)*.40,.78)
		else:
			stone(p,rng.randf_range(.60,1.05),rock,false)
		M.box(self,edge+Vector3(side.x,0,side.y)*.30+Vector3(0,-.06,0),Vector3(1.05,.20,TILE+.10) if side.x!=0 else Vector3(TILE+.10,.20,1.05),M.mat(Color("#283c30")))
	else:
		var p=edge+Vector3(side.x,0,side.y)*.92
		var rock=M.mat(Color("#584953"),.08,0,.9)
		stone(p,rng.randf_range(1.1,1.65),rock,true)
		if hash_value%2==0:
			stone(p+Vector3(side.x,0,side.y)*1.6,rng.randf_range(1.4,2.1),M.mat(Color("#3d323e"),.05),false)
		if hash_value==0:crystals(edge+Vector3(side.x,0,side.y)*.10)

# One real 2 m obstruction; its navigation, movement and ray bounds share the
# same tile. Adjacent tiles remain open so allies and enemies can flank it.
# Field evidence is placed separately from navigation and the existing supply
# caches. These lightweight models remain independent so their indicators
# can be turned off when an interaction has been completed.
func build_story_objects() -> void:
	for spec in FieldStory.OBJECTS[stage]:
		var room=int(spec[1])
		var p=nearest_open(room_position(room)+Vector3(-2.65,0,2.85),.35)
		var kind:String=spec[2]
		var node=Node3D.new()
		node.position=p;add_child(node)
		var steel=M.mat(Color("#475b61"),.43)
		var casing=M.mat(Color("#24363c"),.30)
		var accent=Color("#d9b67c")
		if kind=="relay":accent=Color("#7ed3d7")
		elif kind=="medical":accent=Color("#92d5ad")
		elif kind=="repair":accent=Color("#95b8dd")
		if kind=="sample":
			M.bevel(node,Vector3(0,.20,0),Vector3(.87,.40,.77),steel)
			M.tube(node,Vector3(0,.55,0),.24,.24,.52,M.mat(Color(.39,.62,.60,.38),.1,.15),16)
			V.crag(node,Vector3(0,.53,0),Vector3(.17,.24,.18),M.mat(Color("#b3976b"),.04),3)
			M.tube(node,Vector3(0,.83,0),.27,.27,.11,steel,16)
		elif kind=="relay":
			M.bevel(node,Vector3(0,.30,0),Vector3(.90,.60,.78),steel)
			M.bevel(node,Vector3(0,.66,0),Vector3(.68,.16,.62),casing)
			M.tube(node,Vector3(0,1.14,0),.035,.065,.86,steel,8)
			M.ellipsoid(node,Vector3(0,1.58,0),Vector3(.09,.08,.09),M.mat(accent,0,.8),10)
			for side in [-1,1]:M.box(node,Vector3(side*.28,.42,-.39),Vector3(.09,.26,.045),casing)
		elif kind in ["repair","medical"]:
			M.bevel(node,Vector3(0,.30,0),Vector3(1.02,.60,.82),casing)
			M.bevel(node,Vector3(0,.61,0),Vector3(1.05,.13,.85),steel)
			for side in [-1,1]:M.box(node,Vector3(side*.33,.32,-.43),Vector3(.10,.57,.045),M.mat(accent,.25))
			M.box(node,Vector3(0,.69,0),Vector3(.37,.025,.09),M.mat(accent,.1,.35))
			if kind=="medical":M.box(node,Vector3(0,.70,0),Vector3(.09,.025,.37),M.mat(accent,.1,.35))
		else:
			M.bevel(node,Vector3(0,.31,0),Vector3(.86,.62,.77),steel)
			var screen=M.bevel(node,Vector3(0,.70,-.06),Vector3(.68,.11,.49),casing)
			screen.rotation.x=-.24
			M.box(node,Vector3(0,.77,-.06),Vector3(.50,.035,.27),M.mat(accent,0,.5))
		var light=M.box(node,Vector3(0,.45,-.445),Vector3(.18,.055,.025),M.mat(accent,0,.9))
		var ring=TorusMesh.new();ring.inner_radius=.78;ring.outer_radius=.88;ring.rings=24;ring.ring_segments=6
		var marker=M.shape(node,ring,Vector3.UP*.045,M.mat(Color(accent,.72),0,.65))
		marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var tag=Label3D.new()
		tag.position=Vector3(0,1.84 if kind=="relay" else 1.32,0)
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED;tag.font_size=27;tag.pixel_size=.017;tag.outline_size=7
		tag.modulate=accent;tag.text=str(spec[3]);tag.visible=false
		node.add_child(tag)
		story_objects.append({"key":str(spec[0]),"room":room,"kind":kind,"title":spec[3],"text":spec[4],"lines":spec[5],"position":p,"node":node,"marker":marker,"tag":tag,"light":light,"used":false})

func nearby_story_object(p: Vector3,max_distance: float=2.75) -> Dictionary:
	var found: Dictionary={}
	var best=max_distance
	for item in story_objects:
		if item.used:continue
		var d=p.distance_to(item.position)
		if d<best and line_clear(p,item.position,.05):
			best=d;found=item
	return found

func mark_story_used(key: String) -> void:
	for item in story_objects:
		if item.key!=key:continue
		item.used=true;item.marker.hide();item.tag.hide()
		item.light.material_override=M.mat(Color("#405455"),.10)
		return

func update_story_objects(p: Vector3) -> void:
	for item in story_objects:
		item.tag.visible=not item.used and p.distance_squared_to(item.position)<64.0

func decorate_cover(p: Vector3) -> void:
	var color=[Color("#536255"),Color("#635363"),Color("#526a76")][stage]
	var trim=[Color("#9aab8d"),Color("#b29a85"),Color("#92bbbf")][stage]
	if stage==2:
		M.box(self,p+Vector3.UP*.59,Vector3(1.98,1.18,1.98),M.mat(color,.45))
		M.bevel(self,p+Vector3.UP*1.15,Vector3(1.98,.27,1.98),M.mat(trim,.42))
		for side in [-1,1]:
			M.box(self,p+Vector3(side*.76,.61,0),Vector3(.12,1.25,1.99),M.mat(Color("#293944"),.52))
	else:
		M.box(self,p+Vector3.UP*.44,Vector3(1.98,.88,1.98),M.mat(color,0,0,.92))
		V.crag(self,p+Vector3.UP*.99,Vector3(1.0,.48,1.0),M.mat(color.lightened(.11),0,0,.9),3)
		V.crag(self,p+Vector3(-.35,1.18,.25),Vector3(.58,.41,.63),M.mat(trim.darkened(.18),0,0,.91),5)
	# Corner accents distinguish usable cover from purely decorative scenery.
	for side in [-1,1]:
		M.box(self,p+Vector3(side*.78,1.31,.78),Vector3(.16,.07,.16),M.mat(trim,0,.17))

func near_cover(p: Vector3) -> bool:
	for c in cover_cells:
		if cell_world(c).distance_squared_to(Vector3(p.x,0,p.z))<7.29:return true
	return false

func decorate_room(r: Dictionary) -> void:
	var p=room_position(int(r.id))
	var size: Vector2i=r.rect.size
	var dx=size.x*TILE*.5-2.0
	var dz=size.y*TILE*.5-2.0
	var accent=[Color("#83d2b8"),Color("#d4a576"),Color("#8bcaca")][stage]
	for side in [-1,1]:
		var corner=p+Vector3(side*dx*.76,0,dz*.65)
		lamp(corner+Vector3(0,.7,0),accent,7.5)
		if stage==0:
			fern(corner+Vector3(0,0,-1.5),.9)
			bush(corner+Vector3(-side*1.3,0,.5),.85)
			stone(p+Vector3(side*dx*.72,0,-dz*.64),.58,M.mat(Color("#536756")),false)
		elif stage==1:
			crystals(corner+Vector3(0,0,-1.3))
			if int(r.id)!=0:eggs(p+Vector3(side*dx*.66,0,-dz*.65))
		else:
			var equipment=p+Vector3(side*dx*.70,0,-dz*.68)
			M.box(self,equipment+Vector3(0,.58,0),Vector3(2.4,1.16,1.4),M.mat(Color("#40515d"),.45))
			M.box(self,equipment+Vector3(0,1.22,0),Vector3(2.55,.15,1.55),M.mat(Color("#94a6aa"),.4))
			for j in range(3):
				M.box(self,equipment+Vector3(-.6+j*.6,.98,.73),Vector3(.31,.20,.045),M.mat(accent,.15,.5))
			if int(r.id)>0 and (int(r.id)+side)%3==0:eggs(corner+Vector3(-side*1.3,0,-1.4))
	if stage==2:
		# Floor legends and lane marks orient the player in cutaway rooms.
		for side in [-1,1]:
			M.box(self,p+Vector3(side*dx*.82,.017,0),Vector3(.08,.035,dz*1.3),M.mat(Color("#b89957"),.25,.1))
		var lab=Label3D.new()
		lab.text="%02d  /  "%int(r.id+1)+str(r.name).to_upper()
		lab.font_size=32;lab.pixel_size=.026
		lab.rotation.x=-PI/2
		lab.position=p+Vector3(0,.048,-dz*.70)
		lab.modulate=Color("#9fb9bc")
		add_child(lab)
	if int(r.id) in optional_rooms:
		var terminal=p+Vector3(2.5,0,-2.3)
		M.box(self,terminal+Vector3(0,.45,0),Vector3(.9,.9,.85),M.mat(Color("#455c63"),.35))
		M.box(self,terminal+Vector3(0,.94,0),Vector3(.65,.06,.60),M.mat(accent,0,1.0))
		var mark=TorusMesh.new()
		mark.inner_radius=.64;mark.outer_radius=.76
		M.shape(self,mark,terminal+Vector3(0,.025,0),M.mat(accent,0,.75))
		r["terminal"]=terminal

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

func queen_arena() -> void:
	var p = exit_pos
	for i in range(9):
		var a = i*TAU/9
		eggs(p+Vector3(cos(a)*10.0,0,sin(a)*9.0))
	lamp(p+Vector3(0,1,-4),Color("#dd854c"),12)

func android_chamber() -> void:
	var p = exit_pos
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
	var p=old
	p.y=0
	if not is_open(p,radius):p=nearest_open(p,radius)
	var target=Vector3(desired.x,0,desired.z)
	if p.distance_to(target)<.001:return p
	# Small substeps prevent tunneling when a frame stalls.
	var steps=maxi(1,ceili(p.distance_to(target)/.40))
	var offset=(target-p)/steps
	for i in range(steps):
		var candidate=p+offset
		if is_open(candidate,radius):
			p=candidate
		else:
			var px=p+Vector3(offset.x,0,0)
			var pz=p+Vector3(0,0,offset.z)
			if is_open(px,radius):p=px
			if is_open(pz,radius):p.z=pz.z
	return p

func tick(player: Vector3, target: Vector3, delta: float) -> void:
	route_tick-=delta
	if is_instance_valid(beacon):
		if route_tick<=0:
			route_tick=.22
			beacon_target=navigate(player,target,.4)
		beacon.position=beacon_target
		beacon.rotation.y+=delta*.8
	if is_instance_valid(rain):rain.position=player+Vector3(0,10,-2)
