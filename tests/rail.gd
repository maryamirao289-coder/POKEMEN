extends "res://tests/harness.gd"
var turns=0
var pauses=0
func state():
	return str([g.zone,g.pos,g.guide.tracked,g.guide.destination,g.guide.follow_id,g.ui.busy,g.guide.waiting,g.rail.serialize(),g.mode,g.note])
func run_line(interrupt=false):
	var hops=0
	var last=g.zone
	for tick in 2100:
		if last!=g.zone:
			last=g.zone
			hops+=1
			if hops>30:assert(false,"Portal loop "+state());return
		match g.mode:
			"dialog","result":
				if interrupt and g.rail.stage==2:
					clear_text()
					return
				clear_text()
			"battle":
				if g.picker=="替补":key(KEY_ENTER)
				var u=g.lead()
				g.choice=u.moves.find(g.Combat.ai(g.db,u,g.enemy))
				key(KEY_ENTER)
				g._process(1.7)
				turns+=1
			"map":
				if not g.ui.busy and not g.guide.waiting:
					pauses+=1
					return
				g.delay=0
				g._process(0.10)
			_:assert(false,state());return
		assert(not g.save_error,state())
	assert(false,state())
func go():
	seed(2367)
	boot()
	key(KEY_ENTER)
	clear_text()
	var cfg=g.db.rail
	g.story.quiet=true
	g.guide.track(g,cfg.task)
	assert(not g.ui.busy and "徽章" in g.note)
	g.badges=2
	assert(g.post.gate(g,cfg.origin,true)!="" and g.post.gate(g,cfg.origin+1)!="")
	assert(g.guide.point(g,cfg.entry,"R")==Vector2i(25,12))
	g.units.clear()
	for id in [154,149,195,173,174,148]:
		var u=g.db.create(id,50,g.next_uid)
		g.next_uid+=1
		u.moves=g.db.suggested(u)
		g.units.append(u)
	g.heal()
	g.guide.tracked=0
	key(KEY_V)
	for i in 3:key(KEY_TAB)
	assert(g.choice==cfg.task)
	key(KEY_ENTER)
	run_line(true)
	assert(g.zone==cfg.origin and g.rail.stage==2,state())
	assert(g.save_game())
	var version=g.Saves.parse(file)
	g.free()
	boot()
	assert(g.rail.stage==2 and g.guide.tracked==cfg.task and g.mode=="map",state())
	g.guide.track(g,cfg.task)
	run_line()
	for retry in 3:
		if g.rail.returned:break
		resume_from_camp(cfg.task)
		run_line()
	assert(g.rail.returned and g.rail.stops==8 and g.zone==cfg.entry,state())
	assert(g.post.stamps==0 and g.guide.progress(g,cfg.task)==[9,9])
	assert(g.Progress.goal(g,g.db.d.quests[35])==8 and g.Progress.goal(g,g.db.d.quests[36])==3)
	assert(g.Progress.goal(g,g.db.d.quests[30])==6 and g.Progress.goal(g,g.db.d.quests[37])==0)
	for row in g.db.d.railstops:
		assert(row.zone in g.records.visited)
		if row.duel:assert(row.zone in g.realm.defeated)
		assert(g.guide.next(g,cfg.task+row.id+1).is_empty())
		assert(not g.post.gate(g,row.zone,true))
		g.guide.start(g,[row.zone,"B"])
		run_line()
		assert(row.zone in g.story.chests,state())
		g.guide.start(g,[row.zone,"H"])
		run_line()
		var snapshot=g.Saves.read(g,file)
		assert(snapshot.zone==row.zone and snapshot.rail.returned)
	g.travel(cfg.origin)
	var stable=g.coins
	g.guide.start(g,[cfg.origin,"N"])
	run_line()
	assert(g.coins==stable)
	g.guide.start(g,[cfg.entry,"R"])
	run_line()
	assert(g.zone==cfg.origin)
	for invalid in [[],null,{"stops":9},{"stops":0,"stage":4},{"stops":4,"returned":true},{"stops":8,"stage":1},{"stops":"2"},{"stops":3,"stage":1}]:
		version.rail=invalid
		assert(not g.rail.valid(g.db,version),str(invalid))
	g.free()
	await create_timer(0.2).timeout
	print("PASS RAIL all 8 lines, interrupted task, 8 chests, 8 camps, 3 duels, ",turns," turns, ",pauses," stops, reload, repeat and invalid records")
	quit()
