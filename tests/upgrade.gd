extends SceneTree
# Optional cross-build compatibility test. Run against the old EXE, then
# against current sources (or a current EXE), within one build workspace.
func _initialize():
	run.call_deferred()

# Old saves refer to database rows by ID. Merely loading a valid number
# will not detect an ID that now points at a different item or creature.
func compatible(previous,db):
	var columns={
		"spirits":["name","evolved"], "forms":["family","advanced","name"],
		"skills":["name"], "items":["name"], "zones":["name"], "scores":["name"],
		"omens":["species"], "trainers":["zone","npc"], "recipes":["item"],
		"itinerary":["name","kind","ref"], "quests":["npc","condition"],
		"isles":["name","zone"], "railstops":["name","zone"]
	}
	assert(previous.forms.size()==514 and previous.learn.size()==4561)
	for key in columns:
		assert(db.d[key].size()>=previous[key].size(),key)
		for i in previous[key].size():
			var old=previous[key][i]
			var now=db.d[key][i]
			assert(old.id==now.id,"%s row %d"%[key,i])
			for column in columns[key]:
				assert(old[column]==now[column],"%s row %d changed %s"%[key,i,column])
	# Different ordering is harmless for learnsets, a removed move can
	# invalidate an otherwise legitimate loadout in a player's old save.
	var moves={}
	for m in db.d.learn:moves[Vector3i(m.species,m.level,m.move)]=true
	for m in previous.learn:
		assert(moves.has(Vector3i(m.species,m.level,m.move)),str(m))
	return true

func run():
	var args=OS.get_cmdline_user_args()
	var id=OS.get_environment("WINDBELL_RUN_ID")
	if args.size()!=1 or not args[0].is_absolute_path() or id.length()!=32 or not id.is_valid_hex_number(false):
		printerr("Run through tools/release.py with an isolated workspace")
		quit(1)
		return
	var dir=args[0].replace("\\","/")
	if dir.get_file()!="wb-"+id or not FileAccess.file_exists(dir.path_join(".windbell-run")):
		printerr("Missing test marker")
		quit(1)
		return
	var index=dir.path_join("upgrade-index.json")
	dir=dir.path_join("saves/transfer-17-18")
	var old=dir.path_join("windbell17.json")
	var current=dir.path_join("windbell18.json")
	var version=ProjectSettings.get_setting("application/config/version")
	var creating=version=="1.7.0"
	if creating:
		assert(DirAccess.make_dir_absolute(dir)==OK)
		assert(not FileAccess.file_exists(old))
	else:assert(FileAccess.file_exists(old) and not FileAccess.file_exists(current))
	var g=load("res://Main.tscn").instantiate()
	g.path=old if creating else current
	root.add_child(g)
	g.set_process_input(false)
	g.set_process(false)
	g.ui.effects=false
	if creating:
		assert(not FileAccess.file_exists(index))
		var f=FileAccess.open(index,FileAccess.WRITE)
		assert(f!=null)
		f.store_string(FileAccess.get_file_as_string("res://data/balance.json"))
		f.close()
		var input=InputEventKey.new()
		input.pressed=true
		input.keycode=KEY_ENTER
		for i in 10:
			if g.mode=="map":break
			g.delay=0
			g._input(input)
		assert(g.mode=="map" and g.db.d.spirits.size()==273)
		g.units.clear()
		for s in g.db.d.spirits:
			var u=g.db.create(s.id,50,g.next_uid)
			g.next_uid+=1
			u.moves=g.db.suggested(u)
			u.favorite=s.id%5==0
			g.units.append(u)
		g.heal()
		g.guide.tracked=35
		g.zone=29
		g.badges=2
		g.pos=g.post.arrive(g,29,"X")
		g.rail.stops=8
		g.rail.returned=true
		for r in g.db.d.railstops:
			if r.duel:g.realm.defeated.append(r.zone)
		g.bag[99]=7
		g.records.pin=513
		g.work.harvested=10
		g.work.ready[23]=g.records.steps+12
		assert(g.save_game() and g.Saves.read(g,old)!=null)
	else:
		if not compatible(JSON.parse_string(FileAccess.get_file_as_string(index)),g.db):
			g.free()
			quit(1)
			return
		print("PASS UPGRADE-INDEX 514 forms, 4561 learn entries and 13 identity tables")
		assert(g.mode=="map" and g.zone==29 and g.guide.tracked==35)
		assert(g.rail.returned and not g.river.opened and g.records.pin==513)
		assert(g.work.plan==-1 and not g.work.batches and not g.museum.count())
		assert(g.bag.size()==128 and g.bag[99]==7 and g.bag.slice(100).count(0)==28)
		assert(g.work.ready.size()==48 and g.work.ready[23]==g.records.steps+12)
		var source=g.Saves.parse(old)
		assert(g.units.size()==273 and source.version==7)
		for i in g.units.size():
			var u=g.units[i]
			var before=source.units[i]
			assert(before.uid==u.uid and u.id==i and u.favorite==before.favorite)
			assert(before.moves==u.moves and before.iv==u.iv and before.gear==u.gear)
		assert(g.save_game() and g.Saves.read(g,current).version==8)
		assert(g.Saves.parse(old)==source)
	g.free()
	await create_timer(0.12).timeout
	print("PASS UPGRADE ",version," 273 families, all loadouts, rail terminus, #514 and harvest timer")
	quit()
