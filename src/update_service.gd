extends Node
## Shared public update protocol. Never loads game scripts and never touches profile.json.
signal status_changed(message: String)
signal progress_changed(downloaded: int, total: int)

const REPOSITORY = "https://github.com/wesleyrpntrabalho-hub/Eryndor"
const MANIFEST_URL = REPOSITORY + "/releases/latest/download/eryndor-update.json"
const PACK_NAME = "eryndor-patch.pck"
const ABI = 1
const MAX_PACK = 256 * 1024 * 1024
const MANIFEST_LIMIT = 16384
const META = "user://eryndor-content.cfg"
const PREVIOUS_META = "user://eryndor-content.previous.cfg"
const PART = "user://eryndor-incoming.pck"
var request: HTTPRequest
var downloading = false
var busy = false
var canceled = false
var expected_size = 0

func _ready() -> void:
	request = HTTPRequest.new()
	request.max_redirects = 6
	request.timeout = 7.0
	request.body_size_limit = MANIFEST_LIMIT
	add_child(request)
	set_process(false)

static func installed_build() -> int:
	if FileAccess.file_exists("res://build_info.json"):
		var raw = JSON.parse_string(FileAccess.get_file_as_string("res://build_info.json"))
		if raw is Dictionary and valid_integer(raw.get("build"),0,100000000):
			return int(raw.build)
	return 0

static func valid_integer(value: Variant, minimum: int, maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value == floor(float(value)) and value >= minimum and value <= maximum

static func valid_hash(value: Variant) -> bool:
	return value is String and value.length() == 64 and value.is_valid_hex_number(false)

static func valid_manifest(raw: Variant) -> bool:
	if not raw is Dictionary:
		return false
	if raw.get("protocol") != 1 or raw.get("abi") != ABI:
		return false
	return valid_integer(raw.get("build"),1,100000000) and valid_integer(raw.get("size"),1,MAX_PACK) and valid_hash(raw.get("sha256")) and raw.get("version") is String

static func pack_path(build: int) -> String:
	return "user://eryndor-content-%d.pck" % build

static func valid_pack(path: String, sha: String, size: int = 0) -> bool:
	var file = FileAccess.open(path,FileAccess.READ)
	if file == null:
		return false
	var length = file.get_length()
	if length < 32 or length > MAX_PACK or (size > 0 and length != size):
		return false
	# The Godot PCK format starts with the GDPC magic.
	if file.get_buffer(4).get_string_from_ascii() != "GDPC":
		return false
	file.close()
	return FileAccess.get_sha256(path).to_lower() == sha.to_lower()

static func read_cache(path: String = META) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file = FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length() > MANIFEST_LIMIT:
		return {}
	file.close()
	var cfg = ConfigFile.new()
	if cfg.load(path) != OK:
		return {}
	var build = cfg.get_value("pack","build",0)
	var hash_value = cfg.get_value("pack","sha256","")
	var size = cfg.get_value("pack","size",0) # 0.1/0.2 caches did not record size.
	if cfg.get_value("pack","abi",0) != ABI or not valid_integer(build,1,100000000) or not valid_hash(hash_value) or not valid_integer(size,0,MAX_PACK):
		return {}
	if not valid_pack(pack_path(int(build)),hash_value,int(size)):
		return {}
	return {"build":int(build),"sha256":hash_value,"abi":ABI,"size":int(size),"version":str(cfg.get_value("pack","version",""))}

static func best_cache() -> Dictionary:
	var current = read_cache(META)
	var previous = read_cache(PREVIOUS_META)
	return previous if int(previous.get("build",0)) > int(current.get("build",0)) else current

static func write_meta(path: String, manifest: Dictionary) -> bool:
	var cf = ConfigFile.new()
	for key in ["build","abi","sha256","size","version"]:
		cf.set_value("pack",key,manifest.get(key,0 if key == "size" else ""))
	if cf.save(path+".tmp") != OK:
		return false
	return DirAccess.rename_absolute(path+".tmp",path) == OK

static func stage_verified(manifest: Dictionary, part: String = PART) -> bool:
	if not valid_manifest(manifest) or not valid_pack(part,manifest.sha256,int(manifest.size)):
		return false
	var old = best_cache()
	var revision = int(manifest.build)
	if revision <= int(old.get("build",0)):
		return false
	var destination = pack_path(revision)
	# Keep the prior verified cache until the next boot succeeds. An invalid download
	# cannot replace either the current manifest or a saved campaign.
	if not old.is_empty() and not write_meta(PREVIOUS_META,old):
		return false
	if DirAccess.rename_absolute(part,destination) != OK:
		return false
	if not write_meta(META,manifest):
		DirAccess.remove_absolute(destination)
		return false
	return true

static func mount_best(embedded: int) -> int:
	var candidates: Array = [read_cache(META),read_cache(PREVIOUS_META)]
	candidates.sort_custom(func(a,b): return int(a.get("build",0)) > int(b.get("build",0)))
	for item in candidates:
		var build = int(item.get("build",0))
		if build <= embedded:
			continue
		if ProjectSettings.load_resource_pack(pack_path(build),true):
			# Remove only obsolete packs after a valid mount; retain one rollback.
			prune_old(build,int(candidates[1].get("build",0)))
			return build
	return embedded

static func prune_old(current: int, previous: int) -> void:
	var d = DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.begins_with("eryndor-content-") and f.ends_with(".pck"):
			var mid = f.trim_prefix("eryndor-content-").trim_suffix(".pck")
			if mid.is_valid_int() and int(mid) != current and int(mid) != previous:
				d.remove(f)

func _process(_delta: float) -> void:
	if downloading and is_instance_valid(request):
		progress_changed.emit(request.get_downloaded_bytes(),expected_size)

func cancel_download() -> void:
	canceled = true
	if is_instance_valid(request):
		request.cancel_request()
		request.download_file = ""
	downloading = false
	set_process(false)
	DirAccess.remove_absolute(PART)
	busy = false

func report(message: String) -> void:
	status_changed.emit(message)

func download_latest(running_build: int) -> Dictionary:
	# The manifest and pack URLs are built from the known public repository.
	# No login, personal token, arbitrary URLs or API quota dependence.
	if busy:
		return {"state":"busy","build":running_build}
	busy = true
	canceled = false
	var current = maxi(running_build,int(best_cache().get("build",0)))
	request.download_file = ""
	request.timeout = 7.0
	request.body_size_limit = MANIFEST_LIMIT
	report("Verificando novidades...")
	var err = request.request(MANIFEST_URL,["Accept: application/json","User-Agent: Eryndor-Launcher"])
	if err != OK:
		return finish("offline",current,"Sem conexão. Versão local disponível.")
	var response: Array = await request.request_completed
	if canceled:
		return finish("offline",current,"Jogando offline.")
	if response[0] != HTTPRequest.RESULT_SUCCESS or response[1] != 200:
		return finish("offline",current,"Servidor indisponível. Versão local disponível.")
	var remote = JSON.parse_string(response[3].get_string_from_utf8())
	if not valid_manifest(remote):
		return finish("offline",current,"Manifesto incompatível. Versão local disponível.")
	var revision = int(remote.build)
	if revision <= current:
		return finish("current",current,"Você está na versão mais recente.")
	report("Baixando atualização %s..." % remote.version)
	expected_size = int(remote.size)
	DirAccess.remove_absolute(PART)
	request.timeout = 65.0
	request.body_size_limit = MAX_PACK
	request.download_file = PART
	downloading = true
	set_process(true)
	progress_changed.emit(0,expected_size)
	var url = "%s/releases/download/content-%d/%s" % [REPOSITORY,revision,PACK_NAME]
	err = request.request(url,["Accept: application/octet-stream","User-Agent: Eryndor-Launcher"])
	if err != OK:
		return finish("offline",current,"Não foi possível baixar. Versão local disponível.")
	response = await request.request_completed
	request.download_file = ""
	downloading = false
	set_process(false)
	if canceled or response[0] != HTTPRequest.RESULT_SUCCESS or response[1] != 200:
		return finish("offline",current,"Download interrompido. Versão local disponível.")
	report("Verificando integridade do conteúdo...")
	if not stage_verified(remote):
		return finish("offline",current,"Atualização inválida. Versão local preservada.")
	progress_changed.emit(expected_size,expected_size)
	return finish("downloaded",revision,"Atualização %s pronta!" % remote.version)

func finish(state: String, build: int, message: String) -> Dictionary:
	downloading = false
	set_process(false)
	busy = false
	request.download_file = ""
	DirAccess.remove_absolute(PART)
	report(message)
	return {"state":state,"build":build}
