extends RefCounted
# Eryndor original interface system. Small vector artwork, cached textures and
# passive CanvasItems, so the combat UI adds no heavy rendering pass.
const INK=Color("#07121c")
const SURFACE=Color("#101f2a")
const LINE=Color("#385360")
const TEXT=Color("#e7f2f0")
const MUTED=Color("#90a9b3")
const CYAN=Color("#83d9cb")
const AMBER=Color("#e9b675")
const DANGER=Color("#e38472")
static var icons: Dictionary={}
static var title_font: Font

static func typography() -> Font:
	if title_font==null:
		# Embedded Godot font with geometric spacing; no system font dependency.
		var f=FontVariation.new()
		f.base_font=ThemeDB.fallback_font
		f.variation_embolden=.36
		f.spacing_glyph=1
		title_font=f
	return title_font

static func box(bg: Color,border: Color,width: int=1,radius: int=3) -> StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=bg;s.border_color=border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.content_margin_left=12;s.content_margin_right=12
	s.content_margin_top=7;s.content_margin_bottom=7
	return s

static func skin(b: Button,primary: bool=false,compact: bool=false) -> void:
	var normal=box(Color("#193e43") if primary else Color(.045,.085,.120,.96),Color("#79bfb5") if primary else LINE,1,3)
	if primary:normal.border_width_left=4
	var hover=box(Color("#28565a") if primary else Color("#192e3b"),Color("#a5ded4"),1,3)
	hover.border_width_left=3
	var pressed=box(Color("#102833"),CYAN,1,3)
	pressed.border_width_left=4
	var disabled=box(Color(.045,.065,.088,.88),Color("#293d47"),1,3)
	for item in [["normal",normal],["hover",hover],["pressed",pressed],["disabled",disabled]]:
		if compact:
			item[1].content_margin_left=5;item[1].content_margin_right=5
			item[1].content_margin_top=3;item[1].content_margin_bottom=3
		b.add_theme_stylebox_override(item[0],item[1])
	b.add_theme_color_override("font_color",TEXT)
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_pressed_color",CYAN)
	b.add_theme_color_override("font_disabled_color",Color("#738892"))
	b.add_theme_color_override("font_outline_color",Color(0,0,0,.45))
	b.add_theme_constant_override("outline_size",1)
	b.add_theme_constant_override("h_separation",9 if not compact else 4)
	b.add_theme_constant_override("icon_max_width",24 if not compact else 17)
	b.focus_mode=Control.FOCUS_NONE

static func icon(key: String,col: Color=CYAN) -> Texture2D:
	var id=key+col.to_html(false)
	if icons.has(id):return icons[id]
	var paths={
		"play":"<path d='M12 8L25 16 12 24Z' fill='currentColor' stroke='none'/>",
		"new":"<path d='M16 8v16M8 16h16'/><path d='M5 10V5h5m12 0h5v5m0 12v5h-5m-12 0H5v-5'/>",
		"arsenal":"<path d='M16 4l10 5v9c0 5-6 8-10 11-4-3-10-6-10-11V9z'/><path d='M11 16h10m-5-5v10'/>",
		"chapters":"<rect x='6' y='6' width='20' height='20' rx='2'/><path d='M11 11h10m-10 5h10m-10 5h6'/>",
		"archive":"<path d='M5 10h22v17H5zM7 5h18l2 5H5zM12 15h8m-8 5h8'/>",
		"settings":"<circle cx='16' cy='16' r='5'/><path d='M16 3v5m0 16v5m13-13h-5M8 16H3m22-9-4 4M11 21l-4 4m18 0-4-4M11 11 7 7'/>",
		"map":"<path d='M4 8l8-4 8 4 8-4v20l-8 4-8-4-8 4zM12 4v20M20 8v20'/>",
		"pause":"<path d='M11 7v18m10-18v18' stroke-width='4'/>",
		"reload":"<path d='M26 13A10 10 0 1 0 24 23M26 13V5m0 8h-8'/><rect x='13' y='12' width='5' height='10' rx='1'/>",
		"blade":"<path d='M7 25l7-7 9-14 5 5-14 9m-5-2 7 7M8 24l-4 4'/>",
		"grenade":"<path d='M12 11V7h8v4l4 5v8l-4 4h-8l-4-4v-8zm7-4V4h6v5M8 18h16m-12-7v17m8-17v17'/>",
		"field":"<path d='M16 4l11 6v12l-11 6-11-6V10zm0 6 6 3v6l-6 3-6-3v-6z'/>",
		"boost":"<path d='M18 3L7 19h9l-2 10 12-17h-9z'/>",
		"health":"<path d='M16 27L5 16a7 7 0 0 1 11-8 7 7 0 0 1 11 8z'/><path d='M9 16h4l2-5 3 9 2-4h4'/>",
		"shield":"<path d='M16 4l11 6-2 10-9 8-9-8-2-10zM16 8v15'/>",
		"squad":"<circle cx='16' cy='10' r='4'/><path d='M7 26v-4c0-4 4-7 9-7s9 3 9 7v4zM7 7a4 4 0 0 0 0 8m18-8a4 4 0 0 1 0 8'/>",
		"radio":"<path d='M9 10a8 8 0 0 0 0 12M23 10a8 8 0 0 1 0 12M5 6a14 14 0 0 0 0 20M27 6a14 14 0 0 1 0 20'/><circle cx='16' cy='16' r='3'/>",
		"aim":"<circle cx='16' cy='16' r='9'/><path d='M16 2v8m0 12v8M2 16h8m12 0h8'/>",
		"lock":"<rect x='7' y='14' width='18' height='14' rx='2'/><path d='M11 14V9a5 5 0 0 1 10 0v5M16 19v4'/>",
		"back":"<path d='M23 7l-10 9 10 9M13 16h14'/>",
		"chevron":"<path d='M11 7l10 9-10 9'/>",
		"interact":"<path d='M16 3v6m0 14v6M3 16h6m14 0h6M16 9l7 7-7 7-7-7z'/>",
		"ammo":"<path d='M8 26V12l4-7 4 7v14zm8 0V12l4-7 4 7v14zM8 23h16'/>"
	}
	if not paths.has(key):return null
	var svg="<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'><g fill='none' stroke='#%s' color='#%s' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'>%s</g></svg>"%[col.to_html(false),col.to_html(false),paths[key].replace("currentColor","#"+col.to_html(false))]
	var image=Image.new()
	if image.load_svg_from_string(svg,1.5)!=OK:return null
	var tex=ImageTexture.create_from_image(image)
	icons[id]=tex
	return tex

static func attach_icon(b: Button,key: String,col: Color=CYAN) -> Button:
	b.icon=icon(key,col)
	b.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.expand_icon=true
	return b

class Chrome extends Panel:
	var accent=Color("#83d9cb")
	var cut=8.0
	var opacity=.88
	func _ready() -> void:
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
		add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	func _draw() -> void:
		var w=size.x;var h=size.y
		if w<20 or h<14:return
		var c=minf(cut,h*.23)
		var path=PackedVector2Array([Vector2(c,0),Vector2(w-c,0),Vector2(w,c),Vector2(w,h-c),Vector2(w-c,h),Vector2(c,h),Vector2(0,h-c),Vector2(0,c)])
		draw_colored_polygon(path,Color(.025,.055,.082,opacity))
		var closed=path.duplicate();closed.append(path[0])
		draw_polyline(closed,Color(.24,.38,.45,.83),1.0,true)
		draw_polyline(PackedVector2Array([Vector2(0,c+12),Vector2(0,c),Vector2(c,0),Vector2(c+26,0)]),Color(accent,.90),2,true)
		draw_polyline(PackedVector2Array([Vector2(w,h-c-12),Vector2(w,h-c),Vector2(w-c,h),Vector2(w-c-26,h)]),Color(accent,.55),1.5,true)

class SegmentBar extends ProgressBar:
	var tone=Color("#83d9cb")
	var segment_count=10
	func _ready() -> void:
		show_percentage=false
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_theme_stylebox_override("fill",StyleBoxEmpty.new())
		add_theme_stylebox_override("background",StyleBoxEmpty.new())
		value_changed.connect(func(_v):queue_redraw())
		resized.connect(queue_redraw)
	func _draw() -> void:
		var gap=2.0
		var step=(size.x+gap)/float(segment_count)
		var ratio=clampf(value/maxf(.001,max_value),0,1)*segment_count
		for i in segment_count:
			var w=maxf(1.0,step-gap)
			var x=float(i)*step
			draw_rect(Rect2(x,0,w,size.y),Color("#263b45"))
			var fill=clampf(ratio-float(i),0,1)
			if fill>0:
				draw_rect(Rect2(x,0,w*fill,size.y),tone)
				draw_rect(Rect2(x,0,w*fill,1),tone.lightened(.35))

class ActionKey extends Button:
	var glyph: Texture2D
	var active_glow=false
	var cooldown_ratio=0.0
	func _ready() -> void:
		for key in ["font_color","font_hover_color","font_pressed_color","font_disabled_color","font_focus_color","font_outline_color"]:
			add_theme_color_override(key,Color.TRANSPARENT)
		resized.connect(queue_redraw)
		mouse_entered.connect(queue_redraw);mouse_exited.connect(queue_redraw)
	func display_lines() -> PackedStringArray:
		var parts=text.split("\n",true,1)
		return PackedStringArray([parts[0],parts[1] if parts.size()>1 else ""])
	func _draw() -> void:
		var idle=Color("#83d9cb") if not disabled else Color("#637b85")
		if active_glow:idle=Color("#f0c283")
		var lines=display_lines()
		var title=lines[0]
		var detail=lines[1]
		var font=ThemeDB.fallback_font
		var ic=minf(21.0,maxf(12.0,size.y*.40))
		var pos=Vector2((size.x-ic)*.5,5.0)
		if glyph:draw_texture_rect(glyph,Rect2(pos,Vector2.ONE*ic),false,idle)
		var fs=11 if size.x>=75 else 10
		var title_width=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		var y=minf(size.y-7,ic+17)
		if detail!="":y=minf(size.y-15,ic+15)
		draw_string(font,Vector2((size.x-title_width)*.5,y),title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,idle.lightened(.23))
		if detail!="":
			var small=11
			var dw=font.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,small).x
			draw_string(font,Vector2((size.x-dw)*.5,size.y-4),detail,HORIZONTAL_ALIGNMENT_LEFT,-1,small,Color("#edc17f") if not disabled or active_glow else Color("#8da6ae"))
		draw_rect(Rect2(3,size.y-2,maxf(0,(size.x-6)*(1.0-clampf(cooldown_ratio,0,1))),1),idle)
	func set_cooldown(ratio: float,active: bool=false) -> void:
		if absf(cooldown_ratio-ratio)>.01 or active!=active_glow:
			cooldown_ratio=ratio;active_glow=active;queue_redraw()

class Wordmark extends Control:
	# Original geometric lettering, independent of device fonts.
	const GLYPHS={
		"E":[[Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)],[Vector2(0,.5),Vector2(.76,.5)]],
		"R":[[Vector2(0,1),Vector2(0,0),Vector2(.74,0),Vector2(1,.2),Vector2(1,.42),Vector2(.74,.5),Vector2(0,.5)],[Vector2(.48,.5),Vector2(1,1)]],
		"Y":[[Vector2(0,0),Vector2(.5,.50),Vector2(1,0)],[Vector2(.5,.50),Vector2(.5,1)]],
		"N":[[Vector2(0,1),Vector2(0,0),Vector2(1,1),Vector2(1,0)]],
		"D":[[Vector2(0,1),Vector2(0,0),Vector2(.65,0),Vector2(1,.27),Vector2(1,.73),Vector2(.65,1),Vector2(0,1)]],
		"O":[[Vector2(.23,0),Vector2(.77,0),Vector2(1,.22),Vector2(1,.78),Vector2(.77,1),Vector2(.23,1),Vector2(0,.78),Vector2(0,.22),Vector2(.23,0)]]
	}
	func _ready() -> void:
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
	func _draw() -> void:
		var letters="ERYNDOR"
		var w=minf(size.x*.89,455)
		var gap=w*.037
		var gw=(w-gap*6)/7.0
		var gh=minf(size.y*.67,gw*1.13)
		var start=Vector2((size.x-w)*.5,(size.y-gh)*.5)
		for i in letters.length():
			for line in GLYPHS[letters[i]]:
				var pts=PackedVector2Array()
				for p in line:pts.append(start+Vector2(i*(gw+gap),0)+Vector2(p.x*gw,p.y*gh))
				draw_polyline(pts,Color(.15,.40,.42,.4),7.5,true)
				draw_polyline(pts,Color("#e0f3ee"),3.5,true)
		var y=start.y+gh+8
		draw_line(Vector2(start.x,y),Vector2(start.x+w*.41,y),Color("#64b8ae"),1,true)
		draw_line(Vector2(start.x+w*.59,y),Vector2(start.x+w,y),Color("#64b8ae"),1,true)
		var center=Vector2(size.x*.5,y)
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-4),center+Vector2(4,0),center+Vector2(0,4),center+Vector2(-4,0)]),Color("#e9b675"))

class Ornament extends Control:
	var scan=false
	func _ready() -> void:
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
	func _draw() -> void:
		var c=Color(.40,.70,.73,.29)
		var w=size.x;var h=size.y
		for sign in [-1,1]:
			var x=14.0 if sign<0 else w-14.0
			var direction=1 if sign<0 else -1
			draw_polyline(PackedVector2Array([Vector2(x,52),Vector2(x,16),Vector2(x+direction*36,16)]),c,1.2,true)
			draw_polyline(PackedVector2Array([Vector2(x,h-52),Vector2(x,h-16),Vector2(x+direction*36,h-16)]),c,1.2,true)
			for i in 8:
				draw_line(Vector2(x,h*.42+i*7),Vector2(x+direction*(8 if i%4==0 else 3),h*.42+i*7),c,1,true)
		if scan:
			for i in range(1,5):
				draw_line(Vector2(0,h*float(i)/5.0),Vector2(w,h*float(i)/5.0),Color(.4,.7,.73,.05),1)
