extends "res://tests/river.gd"
var reloads=0
var answers=0

func press(rect):
	var p=rect.get_center()
	click(p.x,p.y)

func path(id,expect):
	var interview=g.museum.stages[id]==g.museum.READY
	key(KEY_O)
	assert(g.mode=="album",context())
	press(g.Layout.stamp(id))
	assert(g.museum.page==id)
	if id%2:press(g.Layout.SEAL_GO)
	else:key(KEY_ENTER)
	for tick in 2300:
		if g.mode=="identify":break
		if g.mode=="map" and not g.ui.busy and not g.guide.waiting:break
		if g.mode=="river_prompt":key(KEY_ENTER)
		else:step()
	var row=g.db.d.exhibits[id]
	assert(g.guide.node(g)==-row.zone and g.museum.stages[id]==expect,str([id,g.museum.stages,g.guide.node(g),context()]))
	assert(not g.guide.waiting and not g.ui.busy)
	assert(g.mode==("identify" if interview else "map"),context())

func reload_here():
	var zone=g.zone
	var cell=g.pos
	var state=g.museum.stages.duplicate()
	var bag=g.Inventory.totals(g)
	assert(g.Saves.read(g,file)!=null and not g.save_error)
	g.free()
	boot()
	reloads+=1
	assert(g.mode=="map" and g.pos==cell and g.realm.room==zone)
	assert(g.museum.stages==state and g.Inventory.totals(g)==bag)
	assert(not g.guide.waiting and not g.ui.busy)

func finish_case(row):
	var i=row.id
	var held=g.Inventory.totals(g)[row.item]
	var before=g.museum.count()
	path(i,g.museum.READY)
	path(i,g.museum.READY)
	var correct=g.museum.options.find(row.species)
	var miss=(correct+1)%3
	press(g.Layout.candidate(miss))
	assert(g.mode=="identify" and g.museum.wrong==miss)
	assert(g.museum.count()==before and g.Inventory.totals(g)[row.item]==held)
	key(KEY_ESCAPE)
	assert(g.mode=="map" and g.museum.stages[i]==g.museum.READY)
	key(KEY_E)
	assert(g.mode=="identify")
	if i%3==0:press(g.Layout.candidate(correct))
	elif i%3==1:key(KEY_1+correct)
	else:
		for n in correct:key(KEY_RIGHT)
		key(KEY_ENTER)
	assert(g.mode=="dialog" and g.museum.done(i))
	assert(g.museum.count()==before+1 and g.Inventory.totals(g)[row.item]==held+row.amount)
	clear_text()
	reload_here()
	g.guide.start(g,[-row.zone,"G"])
	follow()
	assert(g.museum.count()==before+1 and g.Inventory.totals(g)[row.item]==held+row.amount)
	g.guide.start(g,[-row.zone,"U"])
	for tick in 100:
		if g.mode=="album":break
		step()
	assert(g.mode=="album")
	press(g.Layout.SEAL_DEX)
	assert(g.mode=="dex" and g.db.dex[g.choice].family==row.species)
	key(KEY_ESCAPE)
	assert(g.mode=="map")
	answers+=1

func incorrect():
	var a=g.Saves.snapshot(g)
	var q=a.exhibits.duplicate()
	assert(g.museum.valid(g.db,a))
	for invalid in [false,{},[],q.slice(1),q+[1]]:
		a.exhibits=invalid
		assert(not g.museum.valid(g.db,a))
	for invalid in ["0",null,-1,5,1.5,false]:
		a.exhibits=q.duplicate()
		a.exhibits[2]=invalid
		assert(not g.museum.valid(g.db,a))
	a.exhibits=q.duplicate()
	a.exhibits[0]=1
	assert(not g.museum.valid(g.db,a))
	a.badges=2
	a.exhibits[1]=2
	assert(not g.museum.valid(g.db,a))
	a.exhibits[1]=0
	a.exhibits[-1]=4
	assert(not g.museum.valid(g.db,a))

func go():
	seed(84205)
	boot()
	key(KEY_ENTER)
	clear_text()
	incorrect()
	g.story.quiet=true
	key(KEY_L)
	assert(g.mode=="journal")
	var page=g.choice
	press(g.Layout.SEAL_LOG)
	assert(g.mode=="album" and g.museum.page==8)
	key(KEY_ENTER)
	assert(g.mode=="album" and "徽章" in g.museum.feedback)
	key(KEY_TAB)
	assert(g.museum.page==16)
	key(KEY_TAB)
	assert(g.museum.page==24)
	key(KEY_TAB)
	assert(g.museum.page==30)
	key(KEY_TAB)
	assert(g.museum.page==0)
	key(KEY_I)
	assert(g.mode=="album" and g.museum.feedback)
	press(g.Layout.SEAL_CLOSE)
	assert(g.mode=="journal" and g.choice==page)
	key(KEY_ESCAPE)
	g.badges=1
	# Travel into a locked branch without opening the next lock by mistake.
	path(9,g.museum.OBJECT)
	assert(g.river.open(0) and not g.river.open(1))
	reload_here()
	finish_case(g.db.d.exhibits[9])
	g.badges=2
	key(KEY_O)
	press(g.Layout.stamp(2))
	key(KEY_ENTER)
	assert(g.mode=="album" and "查线" in g.museum.feedback)
	press(g.Layout.SEAL_ROUTE)
	assert(g.mode=="tracking" and g.choice==g.db.rail.task)
	key(KEY_ESCAPE)
	g.rail.stops=g.db.d.railstops.size()
	for r in g.db.d.railstops:
		if r.duel:g.realm.defeated.append(r.zone)
	open_river()
	open_sand()
	open_tour()
	open_south()
	for row in g.db.d.exhibits:
		if g.museum.done(row.id):continue
		if row.id%2:
			g.guide.start(g,[-row.zone,"J"])
			follow()
			assert(g.museum.stages[row.id]==g.museum.NOTES)
		else:path(row.id,g.museum.OBJECT)
		reload_here()
		g.guide.start(g,[-row.zone,"G"])
		follow()
		assert(not g.museum.done(row.id))
		finish_case(row)
		var door=g.guide.point(g,-row.zone,"X")
		walk_to(door.x,door.y-1)
		g.World.walk(g,Vector2i.DOWN)
		assert(g.realm.room==0 and not g.blocked(g.pos) and g.zone==row.zone and g.pos==g.post.arrive(g,row.zone,"I"))
		assert(g.Saves.read(g,file)!=null)
	assert(g.museum.count()==38 and answers==38)
	for row in g.db.d.quests:
		if row.condition not in ["集印","河馆","岭馆","沙馆","雪馆","山馆"]:continue
		key(KEY_O)
		press(g.Layout.SEAL_REWARDS)
		assert(g.mode=="quests" and g.choice==row.id and g.Progress.goal(g,row)>=row.goal)
		var original=g.coins
		key(KEY_ENTER)
		key(KEY_ENTER)
		assert(row.id in g.claimed and g.coins==original+row.coins)
		key(KEY_ESCAPE)
	var saved=g.Saves.read(g,file)
	assert(saved and saved.exhibits.count(4)==38 and saved.claimed.has(63))
	g.ui.reset(g)
	assert(not g.museum.count() and not g.claimed and not g.realm.room)
	g.free()
	print("PASS MUSEUM ",answers," rooms, 76 clues, 38 wrong answers + retries, 38 first rewards, 8 quests, ",reloads," indoor reloads, protected gates, 1 locked river branch")
	quit()
