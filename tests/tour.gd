extends "res://tests/sand.gd"
# Use keyboard and pointer actions all the way through the new route. In
# particular never set a solved flag to get past a performance or a duel.
var order=[]
var rehearsal=false
var prompts_seen=[]
var choice=1
var clues=0

func context():
	return str([g.zone,g.pos,g.mode,g.guide.destination,g.guide.follow_id,g.ui.busy,g.guide.waiting,g.note,g.realm.room,g.tour.met,g.tour.played,g.tour.encores,g.tour.jobs,g.tour.ask_mode])

func resume():
	var state=g.tour.serialize()
	var current=g.guide.node(g)
	assert(g.save_game() and g.Saves.read(g,file).tour==state,context())
	g.free()
	boot()
	g.ui.effects=false
	assert(g.tour.serialize()==state and g.guide.node(g)==current,context())

func perform():
	var d=g.tour.desk
	assert(not d.custom)
	var id=d.piece
	if not id and not rehearsal:
		var original=d.phase.duplicate()
		key(KEY_ENTER)
		assert(d.notice and g.mode=="score_desk")
		tap(d.button(0))
		assert(d.playing and not d.pulse)
		g._process(float(g.db.tour.beat_ms)*0.0011)
		assert(d.pulse==1)
		tap(d.arrow(0,-1))
		assert(not d.playing and original!=d.phase)
		key(KEY_Z)
		assert(d.phase==original)
		tap(d.cell(1,2))
		assert(d.lane==1 and d.phase[1]==2)
		var changed=d.phase.duplicate()
		tap(d.BACK)
		assert(g.mode=="map" and g.tour.parts[id]==changed)
		assert(g.Saves.read(g,file).tour.parts[id]==changed)
		resume()
		rehearsal=true
		g.guide.track(g,g.db.tour.task)
		return
	if id not in order and not d.replay:order.append(id)
	if not id and not d.replay:
		key(KEY_R)
		key(KEY_DOWN)
		key(KEY_UP)
		key(KEY_RIGHT)
	else:
		for n in d.width*3:
			if d.matches():break
			var old=d.phase.duplicate()
			if n%2:key(KEY_F)
			else:tap(d.button(1))
			assert(d.phase!=old)
	assert(d.matches(),str([id,d.phase]))
	tap(d.button(4))
	assert(g.mode=="dialog" and not g.save_error,context())

func route(until=""):
	for tick in 4800:
		if g.mode==until:return
		if g.mode=="map" and not g.ui.busy and not g.guide.waiting:return
		match g.mode:
			"score_desk":perform()
			"concert_prompt":
				var mode=g.tour.ask_mode
				prompts_seen.append(mode)
				match mode:
					"repeat":tap(g.tour.RIGHT)
					"ending":key(KEY_1+choice)
					"wait":key(KEY_T)
					"give":tap(g.tour.LEFT)
					_:assert(false,str(mode))
			"identify":
				clues+=1
				var row=g.museum.row_at(g)
				assert(row.id==26)
				tap(g.Layout.candidate(g.museum.options.find(row.species)))
			_:step()
		assert(not g.save_error,context())
	assert(false,"Route stalled "+context())

func compose(v):
	key(KEY_L)
	assert(g.choice==g.guide.TOUR_LOG)
	tap(g.Layout.river_row(v.id))
	tap(g.Layout.river_action(1))
	route("score_desk")
	var d=g.tour.desk
	assert(d.custom and g.realm.room==v.zone and d.piece==v.id,context())
	tap(d.button(1))
	assert(d.playing)
	key(KEY_Z)
	assert(not d.playing and "".join(d.lines)==".".repeat(d.width*3))
	tap(d.cell(2,d.width-1))
	key(KEY_3)
	assert(d.cursor==0 and d.lane==2)
	key(KEY_UP)
	key(KEY_2)
	tap(d.cell(0,1))
	var notes="".join(d.lines)
	assert(notes[1]=="1" and notes[d.width]=="2" and notes[-1]=="3")
	key(KEY_ESCAPE)
	assert(d.discard_armed)
	key(KEY_ENTER)
	assert(g.mode=="map" and g.Saves.read(g,file).tour.songs[v.id]==notes)
	key(KEY_E)
	assert(g.mode=="score_desk" and "".join(d.lines)==notes)
	key(KEY_R)
	tap(d.BACK)
	assert(d.discard_armed)
	tap(d.BACK)
	assert(g.mode=="map" and g.tour.songs[v.id]==notes)
	resume()

func good(data):
	return g.tour.valid(g.db,data)

func invalid():
	var sample=g.Saves.snapshot(g)
	assert(good(sample))
	for key in sample.tour:
		var other=sample.duplicate(true)
		other.tour.erase(key)
		assert(not good(other),str(key))
	for key in ["met","played","encores","heard","ending"]:
		for x in [-1,256,0.25,[],{},"2",false,null]:
			var other=sample.duplicate(true)
			other.tour[key]=x
			assert(not good(other),str(key))
	for x in [null,[],{},"34",false,".".repeat(23)+"4"]:
		var other=sample.duplicate(true)
		other.tour.songs[1]=x
		assert(not good(other))
	for x in [null,[],[0,0,0,0],[0,"2",0],[0,1,0],[-1,2,0],[0,1,0.2]]:
		var other=sample.duplicate(true)
		other.tour.parts[0]=x
		assert(not good(other))
	for k in ["played","encores","heard","met"]:
		var other=sample.duplicate(true)
		other.tour[k]=0
		assert(not good(other),str(k))

func go():
	seed(83020)
	boot()
	key(KEY_ENTER)
	clear_text()
	party()
	g.ui.effects=false
	key(KEY_G)
	tap(g.Layout.ATLAS_TOUR)
	assert(g.guide.tour_page and g.guide.chart_ids(g)==range(46,52))
	tap(g.guide.cell(g,46))
	assert(g.mode=="atlas" and "徽章" in g.note,context())
	key(KEY_L)
	assert(g.mode=="journal" and g.choice==g.guide.TOUR_LOG,context())
	tap(g.Layout.river_action(0))
	assert(g.mode=="journal" and "徽章" in g.note)
	key(KEY_ESCAPE)
	g.badges=1
	key(KEY_V)
	for i in 6:key(KEY_TAB)
	assert(g.choice==g.db.tour.task,context())
	key(KEY_ENTER)
	route()
	assert(rehearsal and g.tour.played==7 and "徽章" in g.note,context())
	assert(g.post.gate(g,49) and g.post.gate(g,51))
	g.badges=2
	g.guide.track(g,g.db.tour.task)
	route("concert_prompt")
	for retry in 3:
		if g.mode=="concert_prompt":break
		resume_from_camp(g.db.tour.task)
		route("concert_prompt")
	assert(g.mode=="concert_prompt" and g.tour.ask_mode=="ending",context())
	assert(g.tour.played==63 and not g.tour.ending and order==range(6))
	key(KEY_ESCAPE)
	assert(g.mode=="map" and not g.tour.ending)
	var before=g.Saves.snapshot(g).duplicate(true)
	for ending in [0,1]:
		if ending:g.Saves.restore(g,before)
		choice=ending
		g.guide.track(g,g.db.tour.task)
		route()
		assert(g.tour.ending==ending+1 and not g.tour.route(g) and not g.guide.waiting)
		assert(g.coins==before.coins+g.db.tour.coins and g.guide.progress(g,g.db.tour.task)==[7,7])
		var coins=g.coins
		g.guide.start(g,[51,"N"])
		route()
		assert(g.coins==coins)
		resume()
	for v in g.db.d.venues:
		var i=v.id
		var task=g.db.tour.task+1+i
		if i==1:g.bag[v.material]=0
		if i==4:g.realm.minutes=720
		if i==0:
			for n in 12:
				if not g.realm.matches(v.zone,"风",g.realm.day,g.realm.minutes):break
				g.realm.day+=1
		key(KEY_L)
		tap(g.Layout.river_row(i))
		tap(g.Layout.river_action(3))
		assert(g.mode=="tracking" and g.choice==task)
		key(KEY_ENTER)
		route()
		assert(g.tour.jobs[i]==3 and not g.guide.next(g,task) and g.guide.progress(g,task)==[4,4],context())
		if not g.tour.solved(i):
			key(KEY_L)
			tap(g.Layout.river_row(i))
			tap(g.Layout.river_action(0))
			route()
		assert(g.tour.solved(i),context())
		if v.zone not in g.realm.defeated:
			g.guide.start(g,[v.zone,"T"])
			route()
		assert(v.zone in g.realm.defeated)
		for code in ["H","B"]:
			g.guide.start(g,[v.zone,code])
			route()
		assert(v.zone in g.story.chests)
		compose(v)
	assert(order==range(12) and g.tour.heard==63 and g.tour.encores==63)
	assert(clues==1 and "wait" in prompts_seen and "give" in prompts_seen)
	for v in g.db.d.venues:
		var coins=g.coins
		var bag=g.bag.duplicate()
		g.guide.start(g,[v.zone,"K"])
		route("dialog")
		assert(v.reunion in g.story.lines)
		route()
		g.guide.start(g,[v.zone,"W"])
		route()
		assert(coins==g.coins and bag==g.bag)
	invalid()
	g.guide.start(g,[46,"X"])
	route()
	assert(g.zone==4 and not g.blocked(g.pos) and not g.guide.waiting,context())
	print("PASS TOUR ",order.size()," concerts, 6 errands, 6 recordings, 6 compositions, both endings, ",turns," combat rounds, ",transitions," area transitions and replay reward guards")
	g.free()
	quit()
