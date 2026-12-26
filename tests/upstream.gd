extends "res://tests/voyage.gd"
# Leave home with one badge, choosing different branches with each starter.
# No direct grants, teleports into locked districts, scripted weather or RNG
# changes. Earn the second badge at the confluence. Re-enter on a real save.
var route_steps=0
var badges_at_confluence=0
var wait_count=0
var purchases=0

func state():
	return str([g.mode,g.zone,g.pos,g.guide.follow_id,g.guide.destination,g.river.serialize(),g.note])

func finish_water():
	for tick in 4000:
		if g.playing():
			g._process(0.18)
			continue
		match g.mode:
			"battle":battle()
			"dialog","result":press(KEY_ENTER)
			"identify":return
			"fishway":
				press(KEY_F)
				assert(g.river.pool.direction,state())
				press(KEY_UP if g.river.pool.direction>0 else KEY_DOWN)
			"cast":press(KEY_E)
			"fish":
				if g.t<g.sea.until:g._process(0.15)
				else:press(KEY_E)
			"river_prompt":
				if g.river.prompt=="supply":
					press(KEY_ENTER)
					assert(g.mode=="shop")
					var job=g.db.d.river_jobs[g.zone-g.db.river.origin]
					assert(g.choice==job.ref)
					for n in job.goal:
						if g.bag[job.ref]<job.goal:press(KEY_ENTER)
					purchases+=1
					press(KEY_ESCAPE)
				else:
					if g.river.prompt in ["watch","wait"]:wait_count+=1
					press(KEY_ENTER)
			"map":
				if not g.ui.busy and not g.guide.waiting:return
				var old=g.pos
				g._process(0.16)
				if old!=g.pos:
					steps+=1
					route_steps+=1
			_:assert(false,state());return
		assert(not g.save_error,state())
	assert(false,"Stalled "+state())

func stop_at(i):
	var row=g.db.d.fishways[i]
	var z=row.zone
	var cfg=g.db.river
	rest()
	arrive(z,"N")
	assert(g.zone==z and g.river.met&(1<<i),state())
	arrive(z,"a")
	outfit()
	var start=g.units[0].lv
	for retry in 6:
		if z in g.realm.defeated:break
		rest()
		arrive(z,"T")
		if z not in g.realm.defeated:
			train(z,mini(g.db.d.growth.size(),maxi(g.db.d.regions[z].rank,g.units[0].lv+2)))
			outfit()
	assert(z in g.realm.defeated,"Lost 6 times "+state())
	if g.party().any(func(u):return not u.hp):rest()
	g.guide.start(g,[z,"W"])
	finish_water()
	assert(g.river.open(i),state())
	arrive(z,"B")
	assert(z in g.story.chests,state())
	var goal=cfg.task+i+1
	for retry in 5:
		if g.river.jobs[i]==2:break
		rest()
		g.guide.track(g,goal)
		finish_water()
	assert(g.river.jobs[i]==2,state())
	for phase in 2:
		if g.river.fishing[i]&(1<<phase):continue
		rest()
		press(KEY_L)
		assert(g.mode=="journal" and g.river.page==i,state())
		press(KEY_1 if phase==0 else KEY_2)
		finish_water()
	assert(g.river.fishing[i]==3,state())
	if not g.river.stones&(1<<i):arrive(z,"O")
	assert(g.river.stones&(1<<i),state())
	arrive(z,"H")
	assert(g.zone==z and g.save_game())
	log_stage("River %d entry Lv.%d"%[z,start])
	g.free()
	boot()
	g.ui.effects=false
	assert(g.zone==z and g.river.jobs[i]==2 and g.river.open(i),state())

func upstream(starter):
	fresh_bay(starter)
	assert(g.badges==1 and not g.rail.stops and not g.post.stamps)
	route_steps=0
	wait_count=0
	purchases=0
	for i in ([0,1,2] if starter!=1 else [0,2,1]):stop_at(i)
	assert(g.post.gate(g,g.db.river.origin+3) and g.river.opened==7)
	badges_at_confluence=g.units[0].lv
	reach_lake()
	assert(not g.post.gate(g,g.db.river.origin+3) and g.river.opened==7)
	for i in ([3,5,4,6,7] if starter!=0 else [3,4,5,6,7]):stop_at(i)
	finish_story()
	assert(not g.story.finished and not g.post.stamps and not g.rail.stops)
	print("PASS UPSTREAM starter ",starter," at lake Lv.",badges_at_confluence,", final party ",g.party().map(func(u):return u.lv),", ",battles," battles, ",losses," losses, ",route_steps," auto steps, ",wait_count," waits, ",purchases," shop trips")
	g.free()

func finish_story():
	# Delivering the last letter passes through the keeper, which also
	# settles the main quest if all eight locks have already opened.
	if not g.river.returned:
		g.guide.track(g,g.db.river.task)
		finish_water()
	assert(g.river.returned and g.river.jobs.count(2)==8 and g.river.stones==255)
	assert(g.river.perfect(g)==8 and g.river.fishing_count()==16)

func visit_gallery(id):
	var row=g.db.d.exhibits[id]
	assert(not g.museum.stages[id])
	for mark in [g.museum.OBJECT,g.museum.READY,g.museum.SEALED]:
		press(KEY_O)
		assert(g.mode=="album")
		var p=g.Layout.stamp(id).get_center()
		click(p.x,p.y)
		assert(g.museum.page==id)
		press(KEY_ENTER)
		finish_water()
		if mark==g.museum.SEALED:
			assert(g.mode=="identify" and row.species in g.museum.options,state())
			press(KEY_1+g.museum.options.find(row.species))
			finish_water()
		assert(g.mode=="map" and g.realm.room==row.zone and g.museum.stages[id]==mark,state())

func tour():
	# A returning player with a completed story should be able to add all
	# three itineraries to one save, then move between slots and history.
	voyage(0)
	boot()
	g.ui.effects=false
	assert(g.story.finished and g.post.delivered and g.rail.returned)
	assert(not g.river.opened and not g.museum.count())
	var money=g.coins
	for k in [KEY_F6,KEY_F5,KEY_ENTER,KEY_ESCAPE]:press(k)
	assert(g.mode=="map" and g.slots.rows[0].valid)
	for i in [0,2,1,3,4,5,6,7]:stop_at(i)
	finish_story()
	var stops=g.db.d.railstops.size()
	for i in stops:
		visit_gallery(i)
		visit_gallery(i+stops)
	for q in g.db.d.quests:
		if q.condition not in ["集印","岭馆","河馆"]:continue
		press(KEY_O)
		press(KEY_J)
		assert(g.mode=="quests" and g.choice==q.id)
		press(KEY_ENTER)
		assert(q.id in g.claimed)
		press(KEY_ESCAPE)
	var count=g.db.d.exhibits.size()
	assert(g.museum.count()==count and g.river.returned and not g.save_error)
	var earned=g.coins
	var inventory=g.Inventory.totals(g).duplicate(true)
	var gallery=g.realm.room
	for k in [KEY_F6,KEY_F9,KEY_ENTER]:press(k)
	assert(g.mode=="map" and not g.river.opened and not g.museum.count() and g.coins==money)
	assert(g.rail.returned and g.post.delivered)
	for k in [KEY_F6,KEY_TAB,KEY_F9,KEY_ENTER]:press(k)
	assert(g.mode=="map" and g.realm.room==gallery and g.museum.count()==count)
	g.free()
	boot()
	assert(g.river.returned and g.river.perfect(g)==8 and g.river.fishing_count()==16)
	assert(g.museum.count()==count and g.realm.room==gallery and g.coins==earned)
	assert(g.Inventory.totals(g)==inventory and g.post.delivered and g.post.letters.size()==8)
	assert(g.story.finished and g.rail.returned and g.rail.stops==stops)
	assert(not g.save_error and g.river.jobs.count(2)==8 and g.post.jobs.count(2)==8)
	print("PASS TOUR main story + eight islands + rail + river + 16 galleries in one save, ",battles," battles, ",steps," steps, manual rewind + indoor history recovery")
	g.free()

func go():
	var args=OS.get_cmdline_user_args()
	var ran=0
	for i in 3:
		if not args or str(i) in args:
			upstream(i)
			ran+=1
	if ran==3:print("PASS UPSTREAM campaign from one badge, both fork orders, day/night records, jobs, all 8 trainers and 8 reloads per starter")
	if not args or "tour" in args:tour()
	else:assert(ran>0,"Choose a starter index or tour")
	await create_timer(0.25).timeout
	quit()
