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
	if previous.has("river_jobs"):
		columns.merge({"fishways":["name","zone","initial","ladder"],"river_jobs":["npc","condition","ref"],"fisheries":["zone","sun","moon"],"exhibits":["name","zone","species"]})
		if previous.has("ruins"):
			columns.merge({"ruins":["name","zone","needs"],"strata":["name","zone","pattern"],"relics":["npc","species","condition"],"echoes":["name","zone"]})
			assert(previous.forms.size()==786 and previous.learn.size()==8420)
		else:assert(previous.forms.size()==642 and previous.learn.size()==6387)
	else:assert(previous.forms.size()==514 and previous.learn.size()==4561)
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
	dir=dir.path_join("saves/transfer-19-20")
	var version=ProjectSettings.get_setting("application/config/version")
	var creating=version in ["1.7.0","1.8.0","1.9.0"]
	var sand=version=="1.9.0" or (not creating and FileAccess.file_exists(dir.path_join("windbell19.json")))
	var water=sand or version=="1.8.0" or (not creating and FileAccess.file_exists(dir.path_join("windbell18.json")))
	var old=dir.path_join("windbell19.json" if sand else "windbell18.json" if water else "windbell17.json")
	var current=dir.path_join("windbell20.json")
	var families=409 if sand else 337 if water else 273
	if not creating and version!="2.0.0":
		printerr("The upgrade sources must be from V1.7, V1.8 or V1.9")
		quit(1)
		return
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
		assert(g.mode=="map" and g.db.d.spirits.size()==families)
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
		if water:
			var data=g.river.serialize().duplicate(true)
			for r in g.db.d.fishways:
				if r.duel:g.realm.defeated.append(r.zone)
				data.met|=1<<r.id
				data.opened|=1<<r.id
				data.levels[r.id]=r.ladder
				data.turns[r.id]=g.river.pool.distance(r.initial,r.ladder)
				data.best[r.id]=data.turns[r.id]
				data.fishing[r.id]=3
			data.returned=true
			g.river.restore(g,data)
			g.guide.tracked=44
			g.zone=37
			g.realm.room=37
			g.pos=g.post.arrive(g,-g.zone,"X")
			g.museum.stages.fill(g.museum.SEALED)
			g.bag[127]=9
			g.records.pin=641
			g.work.ready[47]=g.records.steps+22
			g.work.plan=59
			g.work.batches=2
		if sand:
			for row in g.db.d.ruins:
				if row.duel:g.realm.defeated.append(row.zone)
				g.sand.met|=1<<row.id
				g.sand.opened|=1<<row.id
				g.sand.boards[row.id]=g.db.d.strata[row.id].pattern
			g.sand.ending=2
			g.zone=45
			g.realm.room=45
			g.guide.tracked=53
			g.pos=g.post.arrive(g,-g.zone,"X")
			g.bag[155]=3
			g.records.pin=785
			g.work.ready[71]=g.records.steps+23
			g.work.plan=79
		assert(g.save_game() and g.Saves.read(g,old)!=null)
		assert(g.Saves.write(g,old+".slot2",g.Saves.snapshot(g)))
		if sand:
			g.league.open(g)
			g.league.dispatch(g,"local")
			g.league.start_session()
			g.league.book.medals[2]=1
			assert(g.league.book.edit(2,g.league.rosters[0]))
			assert(FileAccess.file_exists(old+".league"))
	else:
		if not compatible(JSON.parse_string(FileAccess.get_file_as_string(index)),g.db):
			g.free()
			quit(1)
			return
		print("PASS UPGRADE-INDEX ", "786 forms, 8420 learn entries and 21 identity tables" if sand else "642 forms, 6387 learn entries and 17 identity tables" if water else "514 forms, 4561 learn entries and 13 identity tables")
		var source=g.Saves.parse(old)
		var slot_text=FileAccess.get_file_as_string(old+".slot2")
		var manual=g.Saves.read(g,old+".slot2")
		assert(g.mode=="map" and g.rail.returned and manual and "旧版" in g.recovery)
		assert(not FileAccess.file_exists(current) and not g.tour.played and not g.tour.met)
		assert(g.work.ready.size()==90 and g.work.ready[23]==g.records.steps+12)
		assert(g.bag.size()==184 and g.bag[99]==7 and g.bag.slice(156).count(0)==28)
		assert(g.units.size()==families and source.version==(9 if sand else 8 if water else 7))
		if not sand:assert(not g.sand.opened and not g.sand.met)
		if water:
			assert(g.river.returned and g.river.fishing_count()==16 and g.river.opened==255)
			assert(g.work.batches==2 and g.work.ready[47]==g.records.steps+22)
			assert(g.bag[127]==9 and manual.exhibits.size()==30)
			if sand:
				assert(g.zone==45 and g.realm.room==45 and g.guide.tracked==53 and g.records.pin==785)
				assert(g.sand.opened==255 and g.sand.ending==2)
				assert(g.museum.count()==24 and manual.exhibits.slice(24).count(0)==6)
				assert(g.work.plan==79 and g.bag[155]==3 and g.work.ready[71]==g.records.steps+23)
				assert(manual.work.ready.slice(72).count(0)==18 and manual.tour.songs.size()==6)
				var book_file=old+".league"
				var original=FileAccess.get_sha256(book_file)
				var rules=load("res://systems/league_rules.gd").new(g.db)
				var storage=load("res://systems/league_book.gd")
				var book=storage.new(rules,current+".league",book_file)
				assert(not book.locked and book.medals==[0,0,1,0] and rules.valid_team(book.rows[2],false))
				for entry in book.rows[2]:assert(entry.style==0)
				assert(book.edit(3,book.rows[2]) and original and original==FileAccess.get_sha256(book_file))
				var again=storage.new(rules,current+".league",book_file)
				assert(again.rows[2]==again.rows[3] and again.rows[2]==book.rows[2])
			else:
				assert(g.zone==37 and g.realm.room==37 and g.guide.tracked==44 and g.records.pin==641)
				assert(g.work.plan==59 and g.museum.count()==16 and g.bag.slice(128).count(0)==56)
				assert(manual.exhibits.slice(16).count(0)==14 and manual.work.ready.slice(48).count(0)==42)
		else:
			assert(g.zone==29 and g.guide.tracked==35 and not g.river.opened and g.records.pin==513)
			assert(g.work.plan==-1 and not g.work.batches and not g.museum.count())
			assert(g.bag.slice(100).count(0)==84)
		for i in g.units.size():
			var u=g.units[i]
			var before=source.units[i]
			assert(before.uid==u.uid and u.id==i and u.favorite==before.favorite)
			assert(before.moves==u.moves and before.iv==u.iv and before.gear==u.gear)
		assert(g.save_game() and g.Saves.read(g,current).version==10 and g.Saves.read(g,current).tour.jobs.count(0)==6)
		assert(g.Saves.parse(old)==source and FileAccess.get_file_as_string(old+".slot2")==slot_text)
	g.free()
	await create_timer(0.12).timeout
	print("PASS UPGRADE ",version," ",families," families, all loadouts, manual slot, harvest timers, ", "sand museum #786 and arena roster" if sand else "river museum #642" if water else "rail terminus #514")
	quit()
