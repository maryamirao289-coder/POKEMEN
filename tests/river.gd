extends "res://tests/harness.gd"
# Real keyboard dispatch, including the route across each waterway fork.
var turns=0
var casts=0
var moves=0
var prompts=[]
var transitions=0
var previous=-1
var saved=false
var interrupted=false

func context():
	return str([g.zone,g.pos,g.mode,g.guide.destination,g.guide.follow_id,g.ui.busy,g.guide.waiting,g.river.serialize(),g.note])

func adjust():
	var pool=g.river.pool
	key(KEY_F)
	assert(pool.direction,context())
	key(KEY_UP if pool.direction>0 else KEY_DOWN)
	moves+=1
	if interrupted and not saved:
		saved=true
		key(KEY_ESCAPE)
		assert(g.mode=="map" and g.save_game())
		var state=g.Saves.read(g,file)
		assert(state and state.river.turns[0]==1,context())
		var q=pool.level
		g.free()
		boot()
		assert(g.mode=="map" and g.river.levels[0]==q and g.guide.tracked==g.db.river.task,context())
		g.guide.track(g,g.db.river.task)

func step():
	if previous!=g.zone:
		previous=g.zone
		transitions+=1
	match g.mode:
		"dialog","result":clear_text()
		"fishway":adjust()
		"cast":
			key(KEY_ENTER)
			assert(g.mode=="fish")
			g.t=g.sea.until+0.05
			var expected=g.sea.fish_id(g)
			key(KEY_ENTER)
			assert(g.mode=="battle" and g.enemy.id==expected,context())
			casts+=1
		"battle":
			if g.picker=="替补":key(KEY_ENTER)
			var u=g.lead()
			g.choice=7 if g.realm.trainer<0 else u.moves.find(g.Combat.ai(g.db,u,g.enemy))
			key(KEY_ENTER)
			g._process(1.7)
			turns+=1
		"map":
			g.delay=0
			g._process(0.10)
		_:assert(false,context())
	assert(not g.save_error,context())

func follow(pause=false):
	for tick in 2400:
		if g.mode=="map" and not g.ui.busy and not g.guide.waiting:return
		if g.mode=="river_prompt":
			prompts.append(g.river.prompt)
			if pause:return
			key(KEY_ENTER)
			continue
		step()
	assert(false,"Navigation did not finish "+context())

func visit_stop(z,code):
	g.guide.start(g,[z,code])
	follow()
	assert(g.zone==z and not g.save_error,context())

func jobs():
	for a in g.db.d.river_jobs:
		var id=g.db.river.task+1+a.id
		if a.condition=="送物":g.bag[a.ref]=0
		if a.condition=="夜晚":g.realm.minutes=520
		if a.condition=="风":
			g.realm.minutes=520
			while g.realm.weather(g.db.river.origin+a.id)=="风":g.realm.day+=1
		g.guide.track(g,id)
		follow(a.condition=="送物")
		if a.condition=="送物":
			if a.ref in g.db.by_product:
				assert(g.mode=="river_prompt" and g.river.prompt=="supply",context())
				key(KEY_C)
				assert(g.mode=="workshop" and g.choice==g.db.by_product[a.ref].id)
				key(KEY_ESCAPE)
				g.guide.track(g,id)
				follow(true)
				key(KEY_ENTER)
				assert(g.mode=="shop" and g.choice==a.ref,context())
				key(KEY_ENTER)
				key(KEY_ENTER)
				key(KEY_ESCAPE)
				assert(g.bag[a.ref]==a.goal,context())
				g.guide.track(g,id)
				follow(true)
			assert(g.mode=="river_prompt" and g.river.prompt=="delivery",context())
			var amount=g.bag[a.ref]
			key(KEY_ESCAPE)
			follow()
			assert(g.bag[a.ref]==amount and g.river.jobs[a.id]==1)
			g.guide.track(g,id)
			follow()
			assert(g.bag[a.ref]==amount-a.goal)
		assert(g.river.jobs[a.id]==2 and not g.guide.next(g,id),context())
		assert(g.guide.progress(g,id)==[a.goal+2,a.goal+2])
		var total=g.coins
		visit_stop(g.db.river.origin+a.id,"Q")
		assert(g.coins==total)
	assert(prompts.count("wait")==2 and "watch" in prompts and casts==2,str(prompts))

func go():
	seed(78206)
	boot()
	key(KEY_ENTER)
	clear_text()
	var cfg=g.db.river
	g.story.quiet=true
	g.guide.track(g,cfg.task)
	assert(not g.ui.busy and "徽章" in g.note)
	g.badges=1
	assert(not g.post.gate(g,cfg.origin) and g.post.gate(g,cfg.origin,true))
	assert(g.post.gate(g,cfg.origin+1) and g.post.gate(g,cfg.origin+2))
	g.units.clear()
	for id in [154,149,195,173,174,148]:
		var u=g.db.create(id,50,g.next_uid)
		g.next_uid+=1
		u.moves=g.db.suggested(u)
		g.units.append(u)
	g.heal()
	g.guide.tracked=0
	key(KEY_V)
	for i in 4:key(KEY_TAB)
	assert(g.choice==cfg.task,context())
	interrupted=true
	key(KEY_ENTER)
	follow()
	assert(saved and g.river.opened==7 and "徽章" in g.note,context())
	g.badges=2
	assert(not g.post.gate(g,cfg.origin+3) and g.post.gate(g,cfg.origin+6))
	g.guide.track(g,cfg.task)
	follow()
	for retry in 3:
		if g.river.returned:break
		resume_from_camp(cfg.task)
		follow()
	assert(g.river.returned and g.guide.progress(g,cfg.task)==[9,9] and g.zone==cfg.origin,context())
	assert(not g.rail.stops and not g.post.stamps and g.river.perfect(g)==8)
	var before=g.coins
	visit_stop(cfg.origin,"N")
	assert(g.coins==before)
	jobs()
	for row in g.db.d.fishways:
		assert(row.zone in g.records.visited)
		if row.duel:assert(row.zone in g.realm.defeated)
		assert(not g.post.gate(g,row.zone,true))
		visit_stop(row.zone,"B")
		assert(row.zone in g.story.chests,context())
		visit_stop(row.zone,"O")
		assert(g.river.stones&(1<<row.id))
		visit_stop(row.zone,"H")
		var check=g.Saves.read(g,file)
		assert(check and check.zone==row.zone and check.river.jobs==g.river.jobs,context())
		before=g.coins
		visit_stop(row.zone,"W")
		assert(g.coins==before and g.river.pool.replay and g.river.perfect(g)==8)
	assert(g.river.stones==255)
	var checkpoint=g.river.serialize().duplicate(true)
	g.free()
	boot()
	assert(g.river.serialize()==checkpoint)
	g.travel(cfg.origin)
	visit_stop(cfg.origin,"H")
	g.guide.start(g,[cfg.origin,"X"])
	follow()
	assert(g.zone==cfg.entry)
	g.free()
	await create_timer(0.15).timeout
	print("PASS RIVER 2 forks, 8 fishways + replays, 8 jobs, 8 chests, 8 camps, 8 stones, 3 duels, ",turns," turns, ",transitions," crossings, ",moves," moves, 2 reloads")
	quit()
