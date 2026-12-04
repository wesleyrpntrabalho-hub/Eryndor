extends SceneTree
const U = preload("res://src/update_service.gd")
const PROBE = "res://__eryndor_update_probe.txt"
var failures = 0

func _initialize() -> void:
	call_deferred("run")

func expect(ok: bool, description: String) -> void:
	if not ok:
		failures += 1
		push_error("UPDATE TEST: "+description)

func fixture(build: int, text: String) -> Dictionary:
	var source = FileAccess.open("user://update-probe.txt",FileAccess.WRITE)
	source.store_string(text)
	source.close()
	var p = PCKPacker.new()
	DirAccess.remove_absolute(U.PART)
	expect(p.pck_start(U.PART) == OK,"create fixture pack")
	expect(p.add_file(PROBE,"user://update-probe.txt") == OK,"add fixture resource")
	expect(p.flush() == OK,"flush fixture pack")
	var f=FileAccess.open(U.PART,FileAccess.READ)
	var size=f.get_length()
	f.close()
	return {"protocol":1,"build":build,"abi":1,"size":size,"sha256":FileAccess.get_sha256(U.PART),"version":"test-"+str(build)}

func run() -> void:
	if "--live-update" in OS.get_cmdline_user_args():
		await live_test()
		return
	var profile = '{"unlocked":2,"finished":true,"checkpoint":{"stage":2,"progress":1},"characters":[{"weapon":2}]}'
	var save=FileAccess.open("user://profile.json",FileAccess.WRITE)
	save.store_string(profile)
	save.close()
	var base=fixture(2,"previous")
	# Simulate the old launcher format without size, protocol or version.
	expect(DirAccess.rename_absolute(U.PART,U.pack_path(2))==OK,"old pack exists")
	var old=ConfigFile.new()
	old.set_value("pack","build",2)
	old.set_value("pack","abi",1)
	old.set_value("pack","sha256",base.sha256)
	expect(old.save(U.META)==OK,"legacy manifest")
	expect(int(U.read_cache().get("build",0))==2,"legacy cache readable")
	var next=fixture(3,"new content")
	var bad=next.duplicate()
	bad.sha256="0".repeat(64)
	expect(not U.stage_verified(bad),"wrong hash rejected")
	bad=next.duplicate()
	bad.size=next.size+1
	expect(not U.stage_verified(bad),"wrong size rejected")
	bad=next.duplicate()
	bad.abi=99
	expect(not U.stage_verified(bad),"wrong ABI rejected")
	bad=next.duplicate()
	bad.build=3.5
	expect(not U.stage_verified(bad),"non-integer revision rejected")
	expect(int(U.best_cache().get("build",0))==2,"bad download kept old cache")
	expect(U.stage_verified(next),"valid complete pack staged")
	expect(int(U.read_cache().get("build",0))==3,"new cache")
	expect(int(U.read_cache(U.PREVIOUS_META).get("build",0))==2,"rollback retained")
	expect(U.mount_best(1)==3,"mount highest valid pack")
	expect(FileAccess.get_file_as_string(PROBE)=="new content","new content actually mounted")
	# Simulate an interrupted / corrupted newest cache on next launch.
	var corrupt=FileAccess.open(U.pack_path(3),FileAccess.WRITE)
	corrupt.store_string("corrupt")
	corrupt.close()
	expect(int(U.best_cache().get("build",0))==2,"corrupt newest automatically falls back")
	expect(U.mount_best(1)==2,"previous valid pack mounted")
	expect(FileAccess.get_file_as_string(PROBE)=="previous","previous resource restored")
	var newer=fixture(4,"newer content")
	expect(U.stage_verified(newer),"download after fallback")
	expect(U.mount_best(1)==4,"subsequent update succeeds")
	expect(FileAccess.get_file_as_string(PROBE)=="newer content","latest resource mounted")
	expect(FileAccess.get_file_as_string("user://profile.json")==profile,"profile remains byte-for-byte intact")
	print("ERYNDOR_UPDATES: "+("PASS" if failures==0 else "FAIL"))
	quit(0 if failures==0 else 1)

func live_test() -> void:
	var service=U.new()
	root.add_child(service)
	service.status_changed.connect(func(message): print("UPDATE: ",message))
	var result=await service.download_latest(0)
	expect(result.state=="downloaded","public manifest and public pack downloaded without credentials")
	if result.state=="downloaded":
		expect(U.mount_best(0)==int(result.build),"published pack mounts")
		expect(U.installed_build()==int(result.build),"published pack matches manifest build")
		var repeat=await service.download_latest(int(result.build))
		expect(repeat.state=="current","same revision not downloaded again")
	print("ERYNDOR_PUBLIC_UPDATE: "+("PASS" if failures==0 else "FAIL"))
	quit(0 if failures==0 else 1)
