extends "res://tests/river.gd"
# Exercise the live route planner, including both forks, timed clues, forced
# duels and all museum doors. No overrides for badge gates or puzzle answers.
var pits=[]
var resumed=false
var recovered=[]
var waits=0

func context():
	return str([g.zone,g.pos,g.mode,g.guide.destination,g.guide.follow_id,g.ui.busy,g.guide.waiting,g.sand.met,g.sand.opened,g.sand.jobs,g.note,g.realm.room,g.realm.trainer])

func tap(rect):
	var p=rect.get_center()
	click(p.x,p.y)

func reload_sand():
	var state=g.sand.serialize()
	var z=g.guide.node(g)
	var loaded=g.Saves.read(g,file)
	assert(loaded and loaded.sand==state,context())
	g.free()
	boot()
	assert(g.sand.serialize()==state and g.guide.node(g)==z,context())

func party():
	g.units.clear()
	for id in [154,149,195,173,174,148]:
		var u=g.db.create(id,50,g.next_uid)
		g.next_uid+=1
		u.moves=g.db.suggested(u)
		g.units.append(u)
	g.heal()
	g.story.quiet=true

func solve():
	var d=g.sand.excavation
	var id=d.id
	if not id and not resumed:
		key(KEY_E)
		key(KEY_F)
		assert(d.preview==[0,".",-1])
		key(KEY_F)
		assert(d.board[0]==".")
		key(KEY_Z)
		assert(d.board[0]=="#")
		key(KEY_R)
		assert(d.reset_confirm and d.board[0]=="#")
		key(KEY_R)
		assert(d.board[0]==".")
		key(KEY_X)
		assert(d.board[0]=="x")
		key(KEY_ESCAPE)
		assert(g.mode=="map" and not g.save_error)
		reload_sand()
		assert(g.sand.boards[0][0]=="x" and g.guide.tracked==g.db.sand.task)
		resumed=true
		g.guide.track(g,g.db.sand.task)
		return
	assert(not d.replay)
	for n in d.board.length():
		if g.mode!="dig":break
		var old=d.board
		key(KEY_F)
		assert(d.preview and d.board==old,d.board)
		key(KEY_F)
		assert(d.board!=old)
	assert(g.mode=="dialog" and d.Logic.solved(d.puzzle,d.board),context())
	pits.append(id)

func route(until=""):
	for tick in 3400:
		if g.mode==until:return
		if g.mode=="map" and not g.ui.busy and not g.guide.waiting:return
		match g.mode:
			"dig":solve()
			"sand_prompt":
				match g.sand.ask:
					"ending":key(KEY_2)
					"strata":key(KEY_2)
					"wait":
						var when=g.sand.deadline
						key(KEY_T)
						waits+=1
						assert(g.realm.day==when[0] and g.realm.minutes==when[1])
					_:assert(false)
			"revive":
				var i=g.sand.revived
				assert(i not in recovered)
				recovered.append(i)
				key(KEY_E)
			_:step()
		assert(not g.save_error,context())
	assert(false,"Route stalled "+context())

func journey():
	var cfg=g.db.sand
	var nav=g.guide
	key(KEY_G)
	tap(g.Layout.ATLAS_SAND)
	assert(nav.sand_page and nav.chart_ids(g)==range(38,46))
	tap(nav.cell(g,38))
	assert(g.mode=="atlas" and "徽章" in g.note)
	tap(Rect2(274,7,54,27))
	assert(g.choice==nav.SAND_LOG and g.mode=="journal")
	tap(g.Layout.river_row(7))
	tap(g.Layout.river_action(0))
	assert(g.mode=="journal" and "徽章" in g.note)
	key(KEY_ESCAPE)
	g.badges=1
	party()
	key(KEY_V)
	for i in 5:key(KEY_TAB)
	assert(g.choice==cfg.task and not g.post.gate(g,cfg.origin))
	key(KEY_ENTER)
	route()
	nav=g.guide
	assert(resumed and g.sand.opened==7 and "徽章" in g.note,context())
	assert(g.post.gate(g,41) and g.post.gate(g,45))
	g.badges=2
	key(KEY_L)
	tap(g.Layout.river_row(7))
	key(KEY_E)
	assert(nav.follow_id==nav.WATER_ROUTE,context())
	key(KEY_ESCAPE)
	assert(not nav.water_goal and not nav.waiting and not g.ui.busy)
	key(KEY_L)
	tap(g.Layout.river_row(7))
	tap(g.Layout.river_action(0))
	route()
	# Resume the selected journal site after a loss, without auto-delivering
	# the ending that a full route would also track.
	for retry in 3:
		if g.sand.opened==255:break
		assert(g.mode=="map" and "营地恢复" in g.note,context())
		key(KEY_L)
		tap(g.Layout.river_row(7))
		tap(g.Layout.river_action(0))
		route()
	assert(g.sand.opened==255 and g.zone==45 and not g.sand.ending,context())
	assert(nav.next(g,cfg.task)==[38,"N","把信交还杏姑"])
	nav.track(g,cfg.task)
	route("sand_prompt")
	assert(g.sand.ask=="ending" and not g.sand.ending)
	var before=g.coins
	key(KEY_ESCAPE)
	route()
	assert(not g.sand.ending and g.coins==before)
	nav.track(g,cfg.task)
	route()
	assert(g.sand.ending==2 and g.coins==before+cfg.coins and not nav.next(g,cfg.task),context())
	assert(nav.progress(g,cfg.task)==[9,9])
	reload_sand()
	nav.start(g,[cfg.origin,"N"])
	route()
	assert(g.coins==before+cfg.coins)
	assert(not g.river.opened and not g.post.stamps and not g.rail.stops)

func relics():
	for r in g.db.d.relics:
		g.heal()
		var i=r.id
		var z=g.db.sand.origin+i
		var task=g.db.sand.task+1+i
		assert(g.sand.jobs[i]==0 and g.db.form_start[r.species] not in g.records.bonded)
		g.realm.minutes=720
		if r.condition=="白天":g.realm.minutes=1250
		for n in 365:
			if not g.realm.matches(z,r.condition,g.realm.day,g.realm.minutes):break
			g.realm.day+=1
		var count=g.units.size()
		key(KEY_L)
		tap(g.Layout.river_row(i))
		if i%2:
			tap(g.Layout.river_action(3))
			assert(g.mode=="tracking" and g.choice==task)
			key(KEY_ENTER)
		else:
			tap(g.Layout.river_action(1))
			assert(g.mode=="dex" and g.panels.pending=="folio" and g.db.dex[g.choice].family==r.species)
			key(KEY_G)
		route()
		assert(g.sand.jobs[i]==3 and not g.guide.next(g,task) and g.guide.progress(g,task)==[4,4],context())
		assert(g.realm.room==z and g.units.size()==count+1 and g.units[-1].id==r.species)
		assert(g.units[-1].lv==r.level and g.db.form_start[r.species] in g.records.bonded)
		assert(not g.guide.waiting and not g.ui.busy)
		reload_sand()
		var coins=g.coins
		assert(g.sand.ending==2)
		g.guide.start(g,[-z,"D"])
		route()
		assert(g.units.size()==count+1 and g.coins==coins)
		key(KEY_L)
		tap(g.Layout.SAND_VISIT)
		route("dialog")
		var echo=g.db.d.echoes[i]
		assert(g.story.lines==[echo.intro,echo.reunion,echo.letter],context())
		route()
		var material=g.db.d.ruins[i].material
		var stock=g.bag[material]
		key(KEY_L)
		tap(g.Layout.river_action(0))
		route()
		assert(g.bag[material]==stock+g.db.d.strata[i+g.sand.jobs.size()].samples)
		assert(g.sand.solved(i) and g.zone==z and not g.realm.room,context())
		if z not in g.realm.defeated:
			key(KEY_L)
			tap(g.Layout.river_action(2))
			route()
			assert(z in g.realm.defeated,context())
		for code in ["H","a","b","c","B"]:
			var amount=g.bag[128+i]
			g.guide.start(g,[z,code])
			route()
			if code in ["a","b","c"]:assert(g.bag[128+i]==amount+g.db.mail.harvest,context())
		assert(z in g.story.chests)
	assert(recovered.size()==8 and waits>=4 and g.sand.deep==255)
	var stock_before=g.bag.duplicate()
	var z0=g.zone
	g.guide.start(g,[z0,"W"])
	route("dig")
	var replay=g.sand.excavation
	assert(replay.replay)
	for i in replay.board.length():
		if g.mode!="dig":break
		key(KEY_F)
		key(KEY_F)
	clear_text()
	assert(g.bag==stock_before and g.sand.deep==255 and g.mode=="map")
	assert(pits==range(16),str(pits))
	var before=g.Saves.snapshot(g)
	assert(g.sand.valid(g.db,before))
	for field in ["met","deep","opened","boards","jobs","ending","badges","claimed"]:
		var copy=before.duplicate(true)
		match field:
			"met":copy.sand.met=127
			"deep":copy.sand.deep=511
			"opened":copy.sand.opened=127
			"boards":copy.sand.boards[5]="."
			"jobs":copy.sand.jobs[2]=4
			"ending":copy.sand.ending=-1
			"badges":copy.badges=1
			"claimed":
				copy.sand.jobs[0]=2
				copy.claimed.append(61)
		assert(not g.sand.valid(g.db,copy),field)
	for id in [54,56,57,58,60,61]:
		g.menu("quests")
		g.panels.move_to(g,id)
		key(KEY_ENTER)
		assert(id in g.claimed and not g.save_error)
		key(KEY_ESCAPE)
	reload_sand()

func go():
	seed(120719)
	boot()
	key(KEY_ENTER)
	clear_text()
	journey()
	relics()
	g.free()
	print("PASS SAND 16 solved by hints, 8 recoveries, ",waits," waits, ",turns," turns, ",transitions," crossings, replay protection, indoor reloads, all harvests")
	quit()
