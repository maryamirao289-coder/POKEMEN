extends "res://tests/south.gd"
# Walk both optional forks in reverse. Enter side quests from the bestiary,
# with no progress in those quests, so a missing return path cannot be hidden
# by fast travel or by visiting an already completed objective.
func steer(i):
	var family=g.db.d.slopes[i].family+7
	g.menu("dex")
	g.panels.move_to(g,g.db.form_start[family]-1)
	key(KEY_R)
	assert(g.panels.pending=="folio")
	tap(g.Layout.folio_key(3))
	assert(g.mode=="map" and g.guide.destination,context())

func decline_watch(i):
	assert(g.monsoon.jobs[i]==3,context())
	assert(g.mode=="rain_prompt" and g.monsoon.pending in ["meet","watch"],context())
	var before=g.records.bonded.size()
	tap(g.monsoon.RIGHT)
	route()
	assert(g.mode=="map" and not g.guide.waiting and not g.ui.busy,context())
	assert(not g.monsoon.bonded(g,i) and before==g.records.bonded.size())
	assert(g.zone==g.db.monsoon.origin+i)
	restore_south()

func watch_route(i):
	steer(i)
	for tick in 8000:
		route("rain_prompt")
		assert(g.mode=="rain_prompt",context())
		if g.monsoon.pending in ["watch","meet"]:break
		tap(g.monsoon.LEFT)
	decline_watch(i)

func tower_notes():
	var jobs=g.db.d.itinerary.filter(func(a):return a.kind=="钟塔")
	for job in jobs:
		g.guide.track(g,job.id)
		assert(g.mode=="tower" and g.tower.page=="select" and g.tower.cursor==0)
		key(KEY_ENTER)
		assert(g.tower.page=="select" and "徽章" in g.tower.notice)
		key(KEY_ESCAPE)
		assert(g.mode=="map")
	g.badges=2
	g.story.finished=true
	g.tower.best=20
	g.tower.visits=(1<<20)-1
	g.tower.memories=g.tower.visits
	g.tower.choices.resize(20)
	g.tower.choices.fill(1)
	g.tower.choices[7]=0
	assert(not g.guide.next(g,jobs[0].id))
	assert(g.guide.next(g,jobs[1].id)[3]==7)
	g.tower.choices[7]=2
	for job in jobs:
		assert(g.guide.progress(g,job.id)==[20,20])
		g.guide.track(g,job.id)
		assert(g.mode=="quests" and g.choice==job.ref and job.ref not in g.claimed)
		var before=g.coins
		key(KEY_ENTER)
		clear_text()
		assert(job.ref in g.claimed and g.coins==before+g.db.d.quests[job.ref].coins,context())
		g.guide.track(g,job.id)
		assert(g.mode=="quests" and g.choice==job.ref)
		key(KEY_ENTER)
		assert(g.coins==before+g.db.d.quests[job.ref].coins)
		key(KEY_ESCAPE)

func trail_checks():
	var old=g.realm.minutes
	var seen=g.records.bonded.size()
	var pin=g.records.pin
	var samples=0
	for row in g.db.d.migration:
		var i=row.zone-g.db.monsoon.origin
		var trail=g.monsoon.Migration.trace(row,g.realm.ground_map[row.zone])
		assert(trail.size()==row.route.length()+1)
		for k in 2:
			var previous=null
			for tick in 8*(trail.size()+3)*2+1:
				var pose=g.monsoon.Migration.position_at(trail,tick/8.0,k*1.6)
				var spot=Vector2i(pose[0]/16)
				assert(spot in trail)
				if previous!=null:assert(pose[0].distance_to(previous)<=2.001)
				previous=pose[0]
				samples+=1
		g.realm.minutes=g.db.d.field[0].dawn if row.condition=="白天" else g.db.d.field[0].dusk
		g.guide.open_south_log(g)
		g.monsoon.page=i
		if row.id%2:tap(g.Layout.SOUTH_TRAIL)
		else:key(KEY_I)
		assert(g.mode=="dex" and g.db.dex[g.choice].family==row.species,context())
		key(KEY_ESCAPE)
		assert(g.mode=="map")
	g.realm.minutes=old
	assert(g.records.bonded.size()==seen and g.records.pin==pin)
	print("PASS MIGRATION ",g.db.d.migration.size()," day/night dex links, ",samples," trail positions")

func go():
	seed(413682)
	boot()
	key(KEY_ENTER)
	clear_text()
	var start=g.Saves.snapshot(g).duplicate(true)
	tower_notes()
	g.Saves.restore(g,start)
	party()
	g.ui.effects=false
	g.badges=2
	g.Progress.sync_command(g)
	for u in g.units:g.db.recruit(u)
	assert(g.db.command_limit==23 and g.db.battle_level(g.lead())==23)
	g.bag[196]=10
	paused_once=true
	var order=[0,2,1,3,5,4,6,7]
	for i in order:
		var v=g.db.d.slopes[i]
		var goal=[v.zone,"W"]
		g.guide.water_trip(g,goal)
		route()
		for retry in 4:
			if g.monsoon.open(i):break
			assert(g.mode=="map" and g.realm.trainer<0 and g.zone==v.zone,context())
			g.guide.water_trip(g,goal)
			route()
		assert(g.monsoon.open(i),context())
		assert(g.monsoon.order==order.slice(0,order.find(i)+1))
		if i in [2,5,7]:restore_south()
	assert(g.db.command_limit==29 and not g.monsoon.ending)
	assert("先在染坊" in g.monsoon.crossing_story(g.db.d.slopes[1]))
	assert("陶印压在" in g.monsoon.crossing_story(g.db.d.slopes[4]))
	assert("得用一壶茶来换" not in g.monsoon.crossing_story(g.db.d.slopes[5]))
	trail_checks()
	# Cancel a recipe without committing an item or re-entering a menu.
	g.bag[198]=0
	g.bag[184]=0
	g.bag[188]=0
	steer(4)
	route("workshop")
	assert(g.mode=="workshop" and g.guide.waiting and not g.bag[198],context())
	assert(g.bag[184]>0 and g.bag[188]>0)
	key(KEY_ESCAPE)
	route()
	assert(g.mode=="map" and not g.guide.waiting and g.monsoon.jobs[4]==1 and not crafted,context())
	watch_route(4)
	assert(crafted and g.bag[198]==g.db.by_product[198].amount-1)
	for i in [5,2,6,0]:watch_route(i)
	g.guide.track(g,g.db.monsoon.task)
	route()
	assert(g.monsoon.ending==1 and g.monsoon.order==order)
	restore_south()
	for id in g.db.balls:g.bag[id]=0
	steer(0)
	route()
	assert(g.mode=="map" and not g.monsoon.bonded(g,0) and "收服球" in g.note,context())
	g.free()
	await create_timer(0.15).timeout
	print("PASS SOUTH ROUTE tower gates, two reward links, reversed forks, command cap, five dex routes, recipe cancellation, resume, no balls, ",turns," rounds")
	quit()
