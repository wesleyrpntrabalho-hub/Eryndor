extends SceneTree
const UI=preload("res://src/interface.gd")
var fails=0
func _initialize() -> void:call_deferred("run")
func expect(ok: bool,name: String) -> void:
	if not ok:fails+=1;push_error("INTERFACE TEST: "+name)
func settle() -> void:
	for i in 4:await process_frame
func controls(n: Node,klass: String) -> Array:
	var out=[]
	if n.is_class(klass) and n is Control and n.is_visible_in_tree():out.append(n)
	for child in n.get_children():out.append_array(controls(child,klass))
	return out
func find_button(n: Node,caption: String) -> Button:
	for b in controls(n,"Button"):
		if b.text==caption:return b
	return null
func fits(rect: Rect2,outer: Rect2,epsilon: float=1.0) -> bool:
	return rect.position.x>=outer.position.x-epsilon and rect.position.y>=outer.position.y-epsilon and rect.end.x<=outer.end.x+epsilon and rect.end.y<=outer.end.y+epsilon
func screen_buttons(n: Node,screen: Rect2,name: String) -> void:
	var buttons=controls(n,"Button")
	for i in buttons.size():
		var b=buttons[i]
		expect(fits(b.get_global_rect(),screen),name+" button inside screen "+b.text)
		for j in range(i+1,buttons.size()):
			var intersection=b.get_global_rect().intersection(buttons[j].get_global_rect())
			expect(intersection.get_area()<=2,name+" separate touch targets "+b.text+" / "+buttons[j].text)
func check_telemetry(g) -> void:
	var card=controls(g.ui,"Panel")[0]
	for l in controls(card,"Label"):
		expect(fits(l.get_global_rect(),card.get_global_rect(),1),"telemetry text within the card: "+l.text)
		expect(l.get_line_count()<=2,"telemetry label is not one letter per line")
		for b in controls(g.ui,"Button"):
			expect(l.get_global_rect().intersection(b.get_global_rect()).get_area()<2,"telemetry cannot overlap menu action")
func run() -> void:
	root.size=Vector2i(540,960)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await settle()
	g.set_process(false)
	g.profile.sound=false
	# No user-specific assets or font lookups; icons are available on every UI.
	for k in ["play","new","arsenal","chapters","archive","settings","map","pause","reload","blade","grenade","field","boost","health","shield","squad","interact","lock","back"]:
		expect(UI.icon(k)!=null and UI.icon(k).get_width()>=32,"bundled vector icon "+k)
	for viewport_size in [Vector2i(540,960),Vector2i(540,1200),Vector2i(360,800),Vector2i(486,864)]:
		root.size=viewport_size;await settle()
		g.profile.checkpoint={};g.profile.finished=false;g.unlocked=0
		g.show_menu();await settle()
		var screen=root.get_visible_rect()
		expect(find_button(g.ui,"INICIAR CAMPANHA")!=null,"new game CTA")
		expect(find_button(g.ui,"ARSENAL")!=null and find_button(g.ui,"CAPÍTULOS")!=null and find_button(g.ui,"ARQUIVO")!=null and find_button(g.ui,"AJUSTES")!=null,"all main menu destinations")
		screen_buttons(g.ui,screen,"new menu "+str(viewport_size));check_telemetry(g)
		g.profile.checkpoint={"stage":1,"progress":8}
		g.unlocked=1;g.show_menu();await settle()
		expect(find_button(g.ui,"CONTINUAR CAMPANHA")!=null and find_button(g.ui,"NOVA CAMPANHA")!=null,"resume and replay")
		screen_buttons(g.ui,screen,"resume menu "+str(viewport_size));check_telemetry(g)
		find_button(g.ui,"CAPÍTULOS").pressed.emit();await settle()
		var chapter_buttons=controls(g.ui,"Button")
		expect(chapter_buttons.size()==4 and chapter_buttons[0].disabled==false and chapter_buttons[1].disabled==false and chapter_buttons[2].disabled==true,"chapter card locking")
		g.show_menu();await settle()
		find_button(g.ui,"AJUSTES").pressed.emit();await settle()
		expect(g.mode=="settings" and is_instance_valid(g.update_button),"settings navigation and updater")
		expect(find_button(g.ui,"VOLTAR")!=null,"settings pinned back button")
		g.show_menu();await settle()
		find_button(g.ui,"ARSENAL").pressed.emit();await settle()
		expect(g.mode=="wardrobe" and is_instance_valid(g.preview),"arsenal keeps 3D model")
		var old_yaw=g.preview_yaw;g.set_preview_angle(.4)
		expect(absf(g.preview.rotation.y-.4)<.001 and old_yaw!=g.preview_yaw,"360 degree modeling")
		var bottom=g.ui.get_children().filter(func(x):return x is Panel)[-1]
		expect(fits(bottom.get_global_rect(),screen),"arsenal bottom card")
		g.show_menu();await settle()
		find_button(g.ui,"ARQUIVO").pressed.emit();await settle()
		expect(g.mode=="codex" and controls(g.ui,"ScrollContainer").size()==1,"codex navigable scroll")
		# Long chapter title, low health and empty mag, all active skills.
		g.start_stage(2);await settle()
		g.hp=21;g.shield=7;g.ammo=1;g.reserve=123;g.field_cd=24;g.field_time=2;g.boost_cd=16
		g.update_hud();await settle()
		expect(g.hp_caption.text.contains("21%") and g.armor_caption.text.contains("7/") and g.ammo_label.text.contains("01"),"instrument values")
		expect(g.hp_bar.tone==UI.DANGER and g.ammo_label.modulate==UI.DANGER,"critical visual status")
		expect(g.field_button.active_glow and g.field_button.cooldown_ratio>0 and g.boost_button.disabled,"skill status")
		expect(g.hud_buttons.size()==10,"only one new team button in upper rail")
		expect(g.action_buttons[0].display_lines()[1]=="" and g.action_buttons[1].display_lines()[1]=="","no repeated one-line key label")
		expect(g.grenade_button.display_lines()[1]==str(g.grenade_stock),"grenade count separate from title")
		expect(g.field_button.display_lines()[1]=="2s","active field timer separate from title")
		screen_buttons(g.ui,screen,"combat HUD "+str(viewport_size))
		expect(g.ammo_label.get_global_rect().position.y<screen.size.y*.18 and g.ammo_label.mouse_filter==Control.MOUSE_FILTER_IGNORE,"ammo read only at top")
		for b in g.action_buttons:
			expect(b.get_global_rect().position.y>=screen.size.y*.92 and b.glyph!=null,"five icon keys at bottom")
		var header=g.hp_caption.get_parent().get_parent().get_parent().get_parent()
		var hudtop=header.get_parent()
		expect(fits(g.status.get_global_rect(),hudtop.get_global_rect(),3),"status inside header "+str(viewport_size))
		expect(g.hud_button_at(screen.size*Vector2(.25,.75))==null and g.hud_button_at(screen.size*Vector2(.75,.75))==null,"two thumb zones free")
		g.show_map();await settle()
		expect(g.mode=="map" and is_instance_valid(g.map_panel),"map still opens")
		find_button(g.map_panel,"DIÁRIO").pressed.emit();await settle()
		expect(g.mode=="journal","diary accessible")
		find_button(g.ui,"VOLTAR AO MAPA").pressed.emit();await settle()
		expect(g.mode=="map" and g.map_panel.visible,"back to map")
		find_button(g.map_panel,"VOLTAR À MISSÃO").pressed.emit();await settle()
		expect(g.mode=="play","resume")
		g.pause_game();await settle()
		expect(g.mode=="pause" and find_button(g.pause_panel,"CONTINUAR")!=null,"pause context")
		find_button(g.pause_panel,"CONTINUAR").pressed.emit();await settle()
		expect(g.mode=="play","pause resume")
		print("ERYNDOR_UI_VIEWPORT: ",viewport_size," / logical ",screen.size)
	g.show_menu()
	await settle()
	print("ERYNDOR_INTERFACE: "+("PASS" if fails==0 else "FAIL")+" · four screen shapes, menu cards, icon actions, live HUD and navigation")
	quit(0 if fails==0 else 1)
