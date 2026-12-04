extends Node
# Stable launcher. The game is only loaded after verified overlays are mounted.
const REPO="wesleyrpntrabalho-hub/Eryndor"
const ABI=1
const MAX_PACK=256*1024*1024
const META="user://eryndor-content.cfg"
var label: Label
var skipped=false
var build_number=0
var cfg=ConfigFile.new()
var request: HTTPRequest
func _ready() -> void:
	var ui=CanvasLayer.new()
	add_child(ui)
	var back=ColorRect.new();back.color=Color("#081721")
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);ui.add_child(back)
	var v=VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left=26;v.offset_right=-26;v.offset_top=100;v.offset_bottom=-100
	v.alignment=BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation",23)
	ui.add_child(v)
	var title=Label.new()
	title.text="E R Y N D O R";title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",39);v.add_child(title)
	label=Label.new();label.text="Inicializando sistema de missão..."
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;v.add_child(label)
	var b=Button.new()
	b.text="JOGAR OFFLINE";b.custom_minimum_size.y=58;v.add_child(b)
	b.pressed.connect(func():skipped=true)
	if FileAccess.file_exists("res://build_info.json"):
		var info=JSON.parse_string(FileAccess.get_file_as_string("res://build_info.json"))
		if info is Dictionary:build_number=int(info.get("build",0))
	if "--smoke" in OS.get_cmdline_user_args():
		open_game()
		return
	mount_previous()
	var auth=ConfigFile.new()
	if auth.load("user://update_config.cfg")==OK:
		var token=str(auth.get_value("github","token","")).strip_edges()
		if not token.is_empty():
			await check_update(token)
	open_game()
func mount_previous() -> void:
	if cfg.load(META)==OK:
		var build=int(cfg.get_value("pack","build",0))
		var hash=str(cfg.get_value("pack","sha256",""))
		var pack=pack_path(build)
		if build>build_number and hash.length()==64 and FileAccess.file_exists(pack) and FileAccess.get_sha256(pack)==hash and int(cfg.get_value("pack","abi",0))==ABI:
			if ProjectSettings.load_resource_pack(pack,true):
				build_number=build
				label.text="Conteúdo atualizado carregado."
func pack_path(build: int) -> String:
	return "user://eryndor-content-%d.pck"%build
func fetch(url: String, headers: PackedStringArray, limit: int, timeout: float, download: String="") -> Dictionary:
	# Follow redirects manually: private credentials are never forwarded to storage domains.
	var current=url
	var curheaders=headers
	for _redirect in range(4):
		if skipped:return {}
		if not current.begins_with("https://"):return {}
		var cut=current.substr(8).find("/")
		if cut<0:return {}
		var host=current.substr(8,cut)
		var path=current.substr(8+cut)
		if not (host=="api.github.com" or host=="github.com" or host.ends_with(".githubusercontent.com")):return {}
		var http=HTTPClient.new()
		var err=http.connect_to_host(host,443,TLSOptions.client())
		if err!=OK:return {}
		var deadline=Time.get_ticks_msec()+int(timeout*1000)
		while http.get_status() in [HTTPClient.STATUS_RESOLVING,HTTPClient.STATUS_CONNECTING]:
			if skipped or Time.get_ticks_msec()>deadline:
				http.close();return {}
			http.poll();await get_tree().process_frame
		if http.get_status()!=HTTPClient.STATUS_CONNECTED:
			http.close();return {}
		err=http.request(HTTPClient.METHOD_GET,path,curheaders)
		if err!=OK:http.close();return {}
		while http.get_status()==HTTPClient.STATUS_REQUESTING:
			if skipped or Time.get_ticks_msec()>deadline:
				http.close();return {}
			http.poll();await get_tree().process_frame
		if not http.has_response():
			http.close();return {}
		var code=http.get_response_code()
		var response_headers=http.get_response_headers_as_dictionary()
		if code in [301,302,303,307,308]:
			var location=""
			for key in response_headers.keys():
				if str(key).to_lower()=="location":location=str(response_headers[key])
			http.close()
			if location.is_empty():return {}
			current=location;curheaders=PackedStringArray(["User-Agent: Eryndor-Launcher"])
			continue
		if code!=200:
			http.close();return {}
		var length=http.get_response_body_length()
		if length>limit:
			http.close();return {}
		var file: FileAccess
		var buffer=PackedByteArray()
		if not download.is_empty():
			file=FileAccess.open(download,FileAccess.WRITE)
			if not file:http.close();return {}
		var received=0
		while http.get_status()==HTTPClient.STATUS_BODY:
			if skipped or Time.get_ticks_msec()>deadline:
				http.close()
				if file:file.close()
				return {}
			http.poll()
			var chunk=http.read_response_body_chunk()
			if chunk.size()>0:
				received+=chunk.size()
				if received>limit:
					http.close()
					if file:file.close()
					return {}
				if file:
					file.store_buffer(chunk)
					label.text="Baixando conteúdo verificado... %d MB"%int(received/1048576)
				else:buffer.append_array(chunk)
			else:await get_tree().process_frame
		http.close()
		if file:file.close()
		if length>=0 and received!=length:return {}
		return {"bytes":buffer,"size":received}
	return {}
func check_update(token: String) -> void:
	label.text="Verificando versões do GitHub..."
	var auth=PackedStringArray(["Authorization: Bearer "+token,"Accept: application/vnd.github+json","X-GitHub-Api-Version: 2022-11-28","User-Agent: Eryndor-Launcher"])
	var response=await fetch("https://api.github.com/repos/"+REPO+"/releases/latest",auth,1024*1024,7.0)
	if response.is_empty():
		label.text="Sem conexão ou autorização. Iniciando offline."
		return
	var data=JSON.parse_string(response.bytes.get_string_from_utf8())
	if not data is Dictionary:return
	var manifest=JSON.parse_string(str(data.get("body","")))
	if not manifest is Dictionary:return
	var build=int(manifest.get("build",0))
	var hash=str(manifest.get("sha256","")).to_lower()
	if build<=build_number or int(manifest.get("abi",0))!=ABI or hash.length()!=64:
		return
	var asset_id=0
	for asset in data.get("assets",[]):
		if asset.get("name")=="eryndor-patch.pck" and int(asset.get("size",MAX_PACK+1))<=MAX_PACK:
			asset_id=int(asset.get("id",0))
	if asset_id<=0:return
	var headers=PackedStringArray(["Authorization: Bearer "+token,"Accept: application/octet-stream","X-GitHub-Api-Version: 2022-11-28","User-Agent: Eryndor-Launcher"])
	var pending="user://eryndor-incoming.pck"
	var result=await fetch("https://api.github.com/repos/"+REPO+"/releases/assets/"+str(asset_id),headers,MAX_PACK,110.0,pending)
	if result.is_empty() or not FileAccess.file_exists(pending) or FileAccess.get_sha256(pending)!=hash:
		DirAccess.remove_absolute(pending);label.text="Atualização incompleta. Usando a versão local.";return
	var destination=pack_path(build)
	if DirAccess.rename_absolute(pending,destination)!=OK:return
	if not ProjectSettings.load_resource_pack(destination,true):
		DirAccess.remove_absolute(destination);return
	# Keep the previous valid pack until at least the next boot.
	var meta=ConfigFile.new()
	meta.set_value("pack","build",build);meta.set_value("pack","sha256",hash);meta.set_value("pack","abi",ABI)
	if meta.save(META+".tmp")==OK:
		DirAccess.rename_absolute(META+".tmp",META)
	label.text="Conteúdo "+str(build)+" instalado."
func open_game() -> void:
	# Load dynamically so mounted assets/scripts take precedence.
	get_tree().change_scene_to_file.call_deferred("res://main.tscn")
