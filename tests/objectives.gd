extends "res://tests/harness.gd"
var nav
func trip():
	for step in 2200:
		if g.mode=="dialog":clear_text()
		if not g.ui.busy and not nav.waiting:break
		g.delay=0
		g._process(0.16)
	assert(not g.ui.busy and not nav.waiting,"route stuck "+str([nav.destination,g.mode,g.pos,g.zone,g.realm.room]))
	assert(not g.save_error)
func finished(i):
	assert(nav.next(g,i).is_empty(),"incomplete "+str([i,g.pos,g.zone,g.realm.room,nav.next(g,i),g.note]))
	var p=nav.progress(g,i)
	assert(p[0]==p[1],str([i,p]))
	var coins=g.coins
	var inventory=g.bag.duplicate()
	g.menu("tracking")
	g.choice=i
	key(KEY_ENTER)
	assert(g.coins==coins and inventory==g.bag)
	key(KEY_ESCAPE)
func go():
	seed(9916)
	boot()
	key(KEY_SPACE)
	assert(g.mode=="dialog")
	key(KEY_ENTER)
	assert(g.story.page==1)
	click(68,233)
	assert(g.story.page==0)
	clear_text()
	g.story.quiet=true
	g.badges=2
	g.ui.effects=false
	nav=g.guide
	assert(nav.count(g)==72)
	for i in nav.count(g):
		assert(nav.next(g,i).size()==(4 if g.db.d.itinerary[i].kind=="钟塔" else 3))
		assert(nav.prize(g,i).xp>=0 and nav.detail(g,i))
	key(KEY_L)
	click(g.Layout.log_tab(3).get_center().x,51)
	assert(g.mode=="journal" and g.choice==3)
	click(67,236)
	assert(g.mode=="tracking" and g.choice==0)
	click(248,14)
	assert(g.choice==nav.MINE)
	click(85,44)
	trip()
	finished(nav.MINE)
	assert(g.port.survey&2)
	assert(nav.receipt.has(nav.MINE))
	nav.track(g,nav.TIDE)
	trip()
	assert(nav.next(g,nav.TIDE)[0]==-7 and not g.realm.night())
	key(KEY_V)
	assert(g.choice==nav.TIDE and nav.gate(g,g.choice,nav.next(g,g.choice))=="等待退潮")
	click(301,206)
	trip()
	finished(nav.TIDE)
	assert(g.realm.night())
	nav.track(g,nav.GEARS)
	assert(not g.ui.busy)
	key(KEY_V)
	key(KEY_T)
	trip()
	finished(nav.GEARS)
	assert(g.realm.delivered==3 and 7 in g.story.scores)
	for i in [nav.GARDEN,nav.SANDBAR,nav.VAULT]:
		if i==nav.SANDBAR and not g.realm.night():key(KEY_T)
		nav.track(g,i)
		trip()
		finished(i)
	assert(g.port.count_lights()==3 and not g.port.has(16))
	nav.track(g,nav.LIGHTS)
	trip()
	finished(nav.LIGHTS)
	nav.track(g,nav.CAVE)
	trip()
	assert(g.realm.room==4 and g.port.survey&16)
	for species in [108,109,111,112]:
		g.units.append(g.db.create(species,4,g.next_uid))
		g.next_uid+=1
	g.save_game()
	nav.track(g,nav.CAVE)
	trip()
	finished(nav.CAVE)
	# The dock hands in our fish list on the way to the first island.
	nav.track(g,nav.MAIL)
	trip()
	finished(nav.FISH)
	finished(nav.MAIL)
	g.travel(0)
	nav.track(g,nav.LEAGUE)
	trip_trainer()
	assert(g.mode=="dialog" and g.realm.pending==0)
	key(KEY_ESCAPE)
	assert(g.mode=="map" and g.realm.pending==-1 and not nav.waiting)
	nav.track(g,nav.MAIN)
	trip_tune()
	assert(g.mode=="tune" and g.zone==2 and 2 in g.story.scores)
	key(KEY_1)
	assert(g.story.answer=="0")
	click(81,192)
	assert(g.story.answer=="")
	key(KEY_ESCAPE)
	trip()
	assert(not nav.waiting and not g.ui.busy)
	g.save_game()
	g.free()
	boot()
	assert(7 in g.story.scores and 2 in g.story.scores and g.realm.delivered==3)
	assert(g.guide.next(g,g.guide.VAULT).is_empty())
	g.free()
	await create_timer(0.45).timeout
	print("PASS OBJECTIVES all task descriptions, 10 reward paths, daylight gate, mobile NPC, dock interruption, journal, tunes")
	quit()
func trip_trainer():
	for step in 100:
		if g.mode!="map":return
		g.delay=0
		g._process(0.16)
func trip_tune():
	for step in 900:
		if g.mode=="dialog":clear_text()
		if g.mode=="tune":return
		g.delay=0
		g._process(0.16)
