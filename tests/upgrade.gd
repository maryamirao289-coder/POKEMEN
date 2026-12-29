extends SceneTree
# Optional continuity and isolation tests. Run against the old EXE, then
# against current sources (or a current EXE), within one build workspace.
func _initialize():
	run.call_deferred()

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
	dir=dir.path_join("saves/transfer-21-22")
	var version=ProjectSettings.get_setting("application/config/version")
	var creating=version in ["1.7.0","1.8.0","1.9.0","2.0.0","2.1.0","2.2.0"]
	var carry=version in ["2.1.0","2.2.0"] or (not creating and FileAccess.file_exists(dir.path_join("windbell21.json")))
	var tour=carry or version=="2.0.0" or (not creating and FileAccess.file_exists(dir.path_join("windbell20.json")))
	var sand=tour or version=="1.9.0" or (not creating and FileAccess.file_exists(dir.path_join("windbell19.json")))
	var water=sand or version=="1.8.0" or (not creating and FileAccess.file_exists(dir.path_join("windbell18.json")))
	var old=dir.path_join("windbell21.json" if carry else "windbell20.json" if tour else "windbell19.json" if sand else "windbell18.json" if water else "windbell17.json")
	var current=dir.path_join("windbell21.json")
	var with_tower=version=="2.2.0" or (carry and not creating and load("res://systems/saves.gd").parse(old).has("tower"))
	var families=557 if with_tower else 457 if tour else 409 if sand else 337 if water else 273
	if not creating and version!="2.3.0":
		printerr("Use a trusted release from V1.7 through V2.2")
		quit(1)
		return
	if creating:
		assert(DirAccess.make_dir_absolute(dir)==OK)
		assert(not FileAccess.file_exists(old))
	else:assert(FileAccess.file_exists(old) and FileAccess.file_exists(current)==carry)
	var originals={}
	if not creating:
		for ext in ["",".slot2",".bak",".league"]:
			if FileAccess.file_exists(old+ext):originals[old+ext]=FileAccess.get_sha256(old+ext)
	var g=load("res://Main.tscn").instantiate()
	g.path=old if creating else current
	root.add_child(g)
	g.set_process_input(false)
	g.set_process(false)
	g.ui.effects=false
	if creating:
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
			if tour:
				for row in g.db.d.exhibits:
					if row.zone>=g.db.tour.origin:g.museum.stages[row.id]=0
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
		if with_tower:
			g.tower.best=2
			g.tower.visits=3
			g.tower.memories=3
			g.tower.choices=[1,3]
			g.work.ready[89]=g.records.steps+7
			g.bag[183]=4
		assert(g.save_game() and g.Saves.read(g,old)!=null)
		assert(g.Saves.write(g,old+".slot2",g.Saves.snapshot(g)))
		if sand:
			g.league.open(g)
			g.league.dispatch(g,"local")
			g.league.start_session()
			g.league.book.medals[2]=1
			assert(g.league.book.edit(2,g.league.rosters[0]))
			assert(FileAccess.file_exists(old+".league"))
	elif carry:
		# Both layouts share v11. Keep all prior progress, including a partial tower.
		# Expansion is in memory until explicitly saving the active slot.
		assert(g.mode=="map" and not g.recovery and g.units.size()==families)
		assert(g.zone==45 and g.realm.room==45 and g.sand.ending==2)
		assert(g.rail.returned and g.river.returned and g.guide.tracked==53)
		assert(g.bag[155]==3 and g.records.pin==785 and g.work.plan==79)
		assert(g.units.back().id==families-1 and g.units.back().lv==50)
		assert(not g.Saves.parse(current).has("monsoon") and not g.monsoon.met)
		assert(g.bag.size()==212 and g.museum.stages.size()==38 and g.work.ready.size()==114)
		assert(not g.bag[184] and not g.museum.stages[30] and not g.work.ready[90])
		if with_tower:
			assert(g.tower.best==2 and g.tower.choices.slice(0,2)==[1,3])
			assert(g.work.ready[89]==g.records.steps+7 and g.bag[183]==4)
		else:assert(not g.tower.best)
		assert(g.Saves.read(g,current+".slot2").units.size()==families)
		g.league.open(g)
		assert(not g.league.book.locked and g.league.book.medals[2]==1 and g.league.book.rows[2])
		for path in originals:assert(originals[path] and FileAccess.get_sha256(path)==originals[path])
		assert(g.save_game())
		var after=g.Saves.read(g,current)
		assert(after.monsoon==g.monsoon.serialize() and after.version==11 and after.units.size()==families and after.tower==g.tower.serialize())
		assert(FileAccess.get_sha256(current+".slot2")==originals[current+".slot2"])
	else:
		# V2.0 and earlier must stay isolated from the active profile.
		assert(g.mode=="pick" and g.units.is_empty() and not g.recovery)
		assert(not FileAccess.file_exists(current) and not g.tour.played and not g.tour.met)
		assert(g.Saves.read(g,old)==null and g.Saves.read(g,old+".slot2")==null)
		g.ui.title(g)
		g.slots.open(g)
		assert(g.slots.sources.size()==1 and g.slots.rows.all(func(row):return not row.exists))
		assert(g.Saves.start_new(g,g.starters[0]))
		assert(g.units.size()==1 and not g.badges and not g.rail.returned)
		assert(g.Saves.read(g,current).version==11 and g.Saves.read(g,current).tour.jobs.count(0)==6)
		assert(g.Saves.write(g,current+".slot2",g.Saves.snapshot(g)))
		for path in originals:assert(originals[path] and FileAccess.get_sha256(path)==originals[path])
	g.free()
	await create_timer(0.12).timeout
	print("PASS UPGRADE ",version," ",families," old families, ","generated" if creating else "v11 expanded, tower, party and roster intact" if carry else "isolated + v11 fresh start")
	quit()
