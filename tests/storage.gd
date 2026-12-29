extends "res://tests/harness.gd"
var root_path
var legacy=""
func put(target,contents):
	var out=FileAccess.open(target,FileAccess.WRITE)
	assert(out!=null)
	out.store_string(contents)
	out.close()

func _finalize():
	super()
	if legacy:
		for tail in ["",".slot1"]:
			if FileAccess.file_exists(legacy+tail):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy+tail))
	if root_path and DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(root_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(root_path))

func box_checks(slot):
	# A normal save changes only the party or the map. Reserve members can
	# still move, learn or be damaged on disk between two saves.
	while g.units.size()<10:
		var u=g.db.create(g.units.size(),6,g.next_uid)
		g.next_uid+=1
		g.units.append(g.db.recruit(u))
	var data=g.Saves.snapshot(g)
	assert(g.Saves.write(g,slot,data))
	var last=data.units.back().uid
	assert(g.saved_box.size()==4 and g.saved_box.has(last))
	data.coins+=1
	assert(g.Saves.write(g,slot,data))
	var good=FileAccess.get_file_as_string(slot)
	var backup=FileAccess.get_file_as_string(slot+".bak")
	var box=g.saved_box.duplicate(true)
	for defect in ["iv","moves","book","favourite","dupe","future","blocked"]:
		var bad=data.duplicate(true)
		match defect:
			"iv":bad.units[-1].iv[5]=g.db.stats.iv_cap+1
			"moves":bad.units[-1].moves[3]=-1
			"book":bad.units[-1].books=[-1]
			"favourite":bad.units[-1].favorite=1
			"dupe":bad.units[-1].uid=bad.units[0].uid
			"future":bad.next_uid=last
			"blocked":bad.units[-1].favorite=true
		var path=slot+"/blocked" if defect=="blocked" else slot
		assert(not g.Saves.write(g,path,bad),defect)
		assert(g.saved_box==box and FileAccess.get_file_as_string(slot)==good)
		assert(FileAccess.get_file_as_string(slot+".bak")==backup)
	data.units.back().favorite=true
	assert(g.Saves.write(g,slot,data))
	assert(g.saved_box[last].favorite)
	data.units.reverse()
	assert(g.Saves.write(g,slot,data) and not g.saved_box.has(last))
	var loaded=g.Saves.read(g,slot)
	assert(loaded.units[0].uid==last and loaded.units[0].favorite)
	assert(loaded.units.all(func(u):return u.has("energy") and u.has("species")))
	data.units[-1].iv[0]=-1
	put(slot,JSON.stringify(data))
	assert(g.Saves.read(g,slot)==null and g.Saves.recover(g,slot)[1]==".bak")
	print("PASS SAVE BOX unchanged, nested edits, duplicate IDs, failed writes, order, disk corruption, backup")

func go():
	seed(2295)
	root_path=file.get_basename()
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root_path))==OK)
	file=root_path+"/windbell21.json"
	legacy=root_path+"/windbell14.json"
	boot()
	key(KEY_SPACE)
	clear_text()
	var version4=g.Saves.parse(file)
	version4.erase("records")
	version4.version=4
	version4.bag.resize(26)
	version4.erase("post")
	version4.erase("work")
	version4.realm.minutes=888.7
	version4.coins=311
	var old=JSON.stringify(version4)
	g.free()
	for ext in ["",".bak"]:
		if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	put(legacy,old)
	put(legacy+".slot1",old)
	boot()
	assert(g.mode=="pick" and not g.units and not g.recovery and not FileAccess.file_exists(file))
	assert(g.Saves.CURRENT_NAME==file.get_file() and g.Saves.VERSION==11)
	assert(g.Saves.read(g,legacy)==null)
	key(KEY_ENTER)
	clear_text()
	g.coins=311
	assert(g.records.bonded.has(1) and g.records.seen.has(1))
	key(KEY_F6)
	assert(g.slots.source_kind()=="slot" and not g.slots.rows[0].exists)
	key(KEY_DELETE)
	assert(g.slots.pending.is_empty())
	key(KEY_F5)
	key(KEY_ENTER)
	var slot=file+".slot1"
	assert(g.slots.rows[0].valid and FileAccess.file_exists(slot))
	key(KEY_ESCAPE)
	g.coins=498
	g.badges=2
	g.Progress.sync_command(g,true)
	g.lead().lv=17
	g.lead().xp=g.db.needed(g.lead())-1
	g.Progress.grant_xp(g,1)
	g.encounter(17,14)
	key(KEY_X)
	assert(g.records.bonded.has(2) and g.records.bonded.has(1))
	assert(g.records.seen.has(g.db.form_start[17]) and not g.records.bonded.has(g.db.form_start[17]))
	g.save_game()
	key(KEY_F6)
	key(KEY_F5)
	key(KEY_ENTER)
	assert(g.Saves.read(g,slot).coins==498 and g.Saves.read(g,slot+".bak").coins==311)
	key(KEY_ESCAPE)
	# A second writer can change a save within the same filesystem tick.
	# Same-size edits must invalidate the small card without trusting it at load.
	var same_size=FileAccess.get_file_as_string(slot).replace('"coins":498','"coins":499')
	put(slot,same_size)
	key(KEY_F6)
	assert("金币 499" in g.slots.rows[0].detail)
	key(KEY_F9)
	put(slot,same_size.replace('"coins":499','"coins":497'))
	key(KEY_ENTER)
	assert(g.coins==497 and g.mode=="map")
	var persisted=g.Saves.parse(file)
	assert(not persisted.units[0].has("energy") and not persisted.units[0].has("state"))
	g.coins=498
	put(slot,"partial")
	key(KEY_F6)
	assert(g.slots.rows[0].backup)
	key(KEY_F9)
	key(KEY_ESCAPE)
	assert(g.coins==498 and g.mode=="slots")
	key(KEY_F9)
	key(KEY_ENTER)
	assert(g.coins==311 and g.lead().lv==g.db.training.starter and g.mode=="map")
	assert(FileAccess.get_file_as_string(legacy)==old and FileAccess.get_file_as_string(legacy+".slot1")==old)
	key(KEY_F6)
	key(KEY_DELETE)
	key(KEY_ESCAPE)
	assert(g.Saves.available(slot))
	key(KEY_DELETE)
	key(KEY_ENTER)
	assert(not g.Saves.available(slot) and g.Saves.available(file))
	key(KEY_ESCAPE)
	g.coins=555
	g.save_game()
	g.coins=556
	g.save_game()
	g.free()
	put(file,"{")
	boot()
	assert(g.coins==555 and g.recovery.contains("备份"))
	g.coins=557
	g.save_game()
	assert(g.Saves.read(g,file+".bak").coins==555)
	var valid=g.Saves.parse(file)
	var normal=FileAccess.get_file_as_string(file)
	for defect in ["uid","species","level","bag","position","duplicate","seen","map","item","book","equipment","energy","trophies","flag","type","nest","clock","single","version"]:
		var test=valid.duplicate(true)
		match defect:
			"uid":test.units[0].uid=0
			"species":test.units[0].id=10000
			"level":test.units[0].lv=51
			"bag":test.bag[2]=-1
			"position":test.pos=[-1,0]
			"duplicate":test.units.append(test.units[0])
			"seen":test.records.seen=[1,1]
			"map":test.realm.room=100
			"item":test.units[0].iv=[0,0,0,0,0,90]
			"book":test.units[0].books=[133]
			"equipment":test.units[0].gear=12
			"energy":test.coins=2.5
			"trophies":test.realm.defeated=[4,4]
			"flag":test.bells=[3,3]
			"type":test.records.steps={}
			"nest":test.records.nest=55
			"clock":test.records.nest_start=test.records.steps+1
			"single":test.records.nest=118
			"version":test.version=99
		assert(not g.Saves.write(g,file,test),defect)
		assert(FileAccess.get_file_as_string(file)==normal)
		assert(g.Saves.read(g,file+".bak").coins==555)
	g.free()
	put(file+".tmp",normal)
	put(file+".bak","")
	put(file,"")
	boot()
	assert(g.coins==557 and g.recovery.contains("备份"))
	box_checks(slot)
	put(file,old)
	assert(not g.save_game() and FileAccess.get_file_as_string(file)==old)
	put(file,'{"version":99}')
	assert(not g.save_game() and g.save_error)
	assert(FileAccess.get_file_as_string(file)=='{"version":99}')
	g.free()
	await create_timer(0.35).timeout
	print("PASS STORAGE v11 isolation, untouched old slots, two generations, 19 malformed inputs, interrupted writes, recovery")
	quit()
