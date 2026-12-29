extends "res://tests/harness.gd"
# Deterministic visual fixtures. Keep this outside the release pack.
var group="all"
func snap(name):
	g.ui.transition=0.0
	g.canvas.queue_redraw()
	await shot(name)
func go():
	seed(2401)
	var args=OS.get_cmdline_user_args()
	if args.size()>1:group=args[1]
	boot()
	g.set_process(false)
	g.ui.effects=false
	g.ui.title(g)
	if group in ["all","music"]:
		g.ui.settings(g)
		# Start and finish on the shipping title. Keep the image names tied
		# to the active scene even if the default changes again.
		var initial=g.ui.theme
		var names=["title-river","coast","dawn","title-sand","title-aurora","audioprefs"]
		assert(names.size()==g.ui.THEMES.size())
		for i in names.size():
			key(KEY_C)
			assert(g.ui.theme==(initial+i+1)%names.size())
			await snap(names[g.ui.theme])
		assert(g.ui.theme==initial)
		key(KEY_R)
		key(KEY_RIGHT)
		key(KEY_DOWN)
		key(KEY_ENTER)
		g.audio.tick(g,0.13)
		key(KEY_TAB)
		await snap("records")
		key(KEY_ESCAPE)
		key(KEY_ESCAPE)
		g.choice=1
	if group in ["all","front"]:
		await snap("title")
		g.ui.settings(g)
		await snap("options")
		key(KEY_ESCAPE)
		g.choice=1
	key(KEY_ENTER)
	if group in ["all","front"]:await snap("pick")
	key(KEY_ENTER)
	if group in ["all","front"]:await snap("intro")
	clear_text()
	g.t=2.7
	if group=="finder":await index_scenes()
	if group=="museum":await museum_scenes()
	if group=="river":await river_scenes()
	if group=="rail":
		g.badges=2
		g.travel(g.db.rail.entry)
		g.pos=Vector2i(24,12)
		await snap("mine")
		g.menu("tracking")
		g.choice=g.db.rail.task
		await snap("log")
		g.rail.stops=2
		g.rail.stage=3
		await snap("handover")
		g.rail.stops=0
		g.rail.stage=0
		g.menu("atlas")
		g.guide.open_chart(g,true,true)
		await snap("chart")
		g.guide.zoom=125
		await snap("zoom")
		for row in g.db.d.railstops:
			g.rail.stops=row.id
			g.rail.stage=1
			g.zone=row.zone
			g.mode="map"
			g.pos=g.post.arrive(g,g.zone,"X")+Vector2i.RIGHT
			if g.blocked(g.pos):g.pos=g.post.arrive(g,g.zone,"X")
			g.realm.minutes=g.db.field.rest_am
			g.guide.tracked=g.db.rail.task
			g.timer=0
			await snap("zone%d"%g.zone)
		g.rail.stage=2
		await snap("shoots")
		g.menu("dex")
		g.panels.move_to(g,g.db.dex.size()-1)
		key(KEY_R)
		for i in 7:key(KEY_DOWN)
		await snap("book")
		g.mode="map"
		g.encounter(272,43)
		await snap("battle")
	if group in ["all","world","front"]:
		await snap("town")
		g.pos=Vector2i(5,12)
		await snap("grass")
		g.pos=Vector2i(10,9)
		g.realm.minutes=1240
		await snap("night")
		g.realm.minutes=495
	if group in ["all","world"]:
		g.badges=2
		for i in range(1,14):
			g.travel(i)
			g.pos=Vector2i(14,9) if i>1 else Vector2i(10,10)
			await snap("zone"+str(i))
		g.travel(0)
		for room in range(1,14):
			g.realm.room=room
			g.pos=Vector2i(15,12) if room in [1,2,9,10] else Vector2i(14,9)
			await snap("room"+str(room))
		g.travel(0)
	if group in ["all","port"]:
		g.realm.minutes=510
		for id in range(1,11):
			g.realm.room=id
			g.pos=Vector2i(15,12) if id in [1,2,9,10] else Vector2i(14,9)
			assert(g.mode=="map")
			await snap("room"+str(id))
		g.realm.room=6
		g.pos=Vector2i(14,6)
		await snap("elder")
		g.realm.room=4
		g.pos=Vector2i(26,3)
		await snap("stairs")
		g.realm.room=5
		g.pos=Vector2i(17,7)
		g.port.flags=7
		await snap("portal")
		g.realm.room=3
		g.port.flags=23
		g.realm.minutes=1200
		g.pos=Vector2i(14,14)
		await snap("lightport")
		g.port.flags=0
		g.realm.minutes=480
		g.travel(0)
	if group in ["all","coast"]:
		for room in [7,11,12,13]:
			g.realm.room=room
			g.pos=Vector2i(14,9)
			await snap("room"+str(room))
			g.pos=Vector2i(4,9) if room==11 else Vector2i(14,5)
			await snap("coast"+str(room))
		g.realm.minutes=1245
		g.sea.flags=3
		await snap("lighthouse")
		g.sea.flags=0
		g.travel(0)
	for i in [9,18,63,113,117,132,143,7,3,45,102]:
		g.units.append(g.db.recruit(g.db.create(i,35,g.next_uid)))
		g.next_uid+=1
	g.lead().lv=32
	g.lead().species=g.db.number(g.lead())
	g.heal()
	g.coins=1320
	g.realm.minutes=550
	g.save_game()
	if group in ["all","panels","front"]:
		g.ui.title(g)
		await snap("title_resume")
		key(KEY_ENTER)
	if group in ["all","folio"]:
		g.menu("dex")
		await snap("dex")
		key(KEY_3)
		key(KEY_8)
		key(KEY_6)
		await snap("index")
		key(KEY_ENTER)
		for id in [0,9,108,111,123,130,160,184,208]:
			g.panels.move_to(g,g.db.form_start[id]-1)
			key(KEY_R)
			await snap("folio"+str(id))
			key(KEY_ESCAPE)
		key(KEY_ESCAPE)
	if group in ["all","panels"]:
		for mode in ["travel","atlas","bag","team","shop","skills","dex","omens","tracking","journal","quests"]:
			g.menu(mode)
			await snap(mode)
			if mode=="tracking":
				key(KEY_END)
				await snap("tracking2")
			if mode=="journal":
				for i in range(1,g.guide.LOG_PAGES.size()):
					key(KEY_RIGHT)
					await snap("journal"+str(i))
			if mode in ["shop","bag","skills","dex","team"]:
				if mode=="bag":g.panels.tab=g.panels.FILTERS.bag.size()-1;g.panels.rebuild(g)
				key(KEY_END)
				await snap(mode+"end")
				if mode in ["dex","team","skills"]:
					key(KEY_L if mode=="dex" else KEY_R)
					await snap(mode+"_modal")
					key(KEY_ESCAPE)
				if mode=="shop":
					g.panels.move_to(g,14)
					await snap("book")
		g.menu("dex")
		g.badges=2
		g.panels.nursery_page(g)
		await snap("nursery")
		g.mode="map"
		key(KEY_F6)
		await snap("slots")
		g.mode="map"
	if group in ["all","events"]:
		g.badges=2
		g.story.finished=true
		g.story.bells=range(2,14)
		g.realm.minutes=660
		g.travel(5)
		key(KEY_Y)
		g.choice=3
		await snap("forecast")
		key(KEY_T)
		await snap("appointment")
		key(KEY_ENTER)
		for i in 130:
			if not g.ui.busy:break
			g._process(0.16)
		await snap("witness")
		clear_text()
		if g.mode=="battle":
			g.turn=3
			await snap("omen_battle")
		g.guide.stop()
		g.ui.cancel()
		g.omen=-1
		g.travel(0)
	if group in ["all","effects"]:
		g.travel(2)
		g.encounter(25,25)
		g.cast_pair=[g.lead(),g.enemy]
		g.frame_time=1.0
		for el in g.canvas.PALETTE:
			g.frames=[[true,el,27,el+"系招式 -27"]]
			g.delay=0.66
			await snap("fx"+str(g.canvas.PALETTE.keys().find(el)))
		for c in ["捕","逃","补","誓"]:
			g.frames=[[true,c,2 if c in ["捕","逃"] else 0,"测试"]]
			g.delay=0.21
			await snap("other"+str(["捕","逃","补","誓"].find(c)))
		g.ui.motion=false
		g.frames=[[true,"捕",2,"收服球"]]
		g.delay=0.25
		await snap("still")
		g.ui.motion=true
		var target=g.enemy.duplicate(true)
		target.hp=maxi(1,g.enemy.hp-55)
		g.frames=[[true,"风",55,"疾风 -55",g.lead(),target]]
		g.delay=0.39
		await snap("impact")
		g.delay=0
		g.frames=[]
		g.travel(0)
	if group in ["all","stages"]:
		g.heal()
		g.badges=2
		g.post.stamps=g.db.d.isles.size()
		g.post.met=false
		g.sea.flags|=g.db.d.survey[0].flag
		g.rail.stops=g.db.d.railstops.size()
		g.rail.stage=0
		for stop in g.db.d.railstops:
			if stop.duel and stop.zone not in g.realm.defeated:g.realm.defeated.append(stop.zone)
		open_river()
		open_sand()
		open_tour()
		open_south()
		for z in g.db.d.zones.size():
			g.records.visited[z]=true
			g.travel(z)
			assert(g.zone==z)
			g.realm.minutes=1240 if z in [1,9,12,13] else 1020 if z in [3,5,7] else 555
			var row=g.db.roll(g.zone)
			g.encounter(row.species,row.high)
			await snap("stage"+str(z))
		g.travel(0)
		for room in [4,5,11,12,13]:
			g.realm.room=room
			g.realm.minutes=910
			g.encounter(108 if room<7 else 111,11)
			await snap("stage_port"+str(room))
		g.travel(0)
	if group in ["all","battle"]:
		g.badges=2
		g.travel(0)
		g.encounter(1,5)
		await snap("wild")
		for row in g.db.d.remedies:g.bag[row.item]=4
		g.units[1].hp=1
		g.units[2].hp=0
		key(KEY_H)
		await snap("medicine")
		key(KEY_4)
		await snap("medicine_ally")
		key(KEY_ESCAPE)
		key(KEY_ESCAPE)
		g.heal()
		g.choice=6
		key(KEY_ENTER)
		await snap("balls")
		key(KEY_ESCAPE)
		g.choice=4
		key(KEY_ENTER)
		await snap("swap")
		key(KEY_ESCAPE)
		g.travel(12)
		g.story.bells=[12]
		g.encounter(127,49,true)
		g.enemy.state="灼"
		g.enemy.left=3
		g.enemy.buff="强"
		g.enemy.duration=2
		g.enemy.barrier=true
		g.lead().moves=g.db.suggested(g.lead())
		g.choice=1
		await snap("legend")
		key(KEY_F)
		await snap("inspect")
		key(KEY_F)
		key(KEY_ENTER)
		if g.playing():
			g.delay-=g.frame_time*0.73
			await snap("hit")
			g._process(2.0)
		g.heal()
		g.travel(4)
		for u in g.party():u.xp=g.db.needed(u)-1
		g.encounter(20,30)
		g.reward(false)
		await snap("result")
	if group in ["all","chart"]:
		clear_text()
		g.travel(0)
		g.badges=1
		g.guide.tracked=g.db.mail.task
		g.menu("atlas")
		await snap("chart")
		key(KEY_TAB)
		await snap("chart-west")
		g.badges=2
		g.post.stamps=5
		key(KEY_EQUAL)
		key(KEY_EQUAL)
		key(KEY_LEFT)
		await snap("chart-wide")
		key(KEY_TAB)
		key(KEY_EQUAL)
		key(KEY_EQUAL)
		key(KEY_EQUAL)
		await snap("chart-big")
		key(KEY_ESCAPE)
	if group in ["all","post","islands","ships"]:
		clear_text()
		g.ui.markers=true
		g.guide.mini=true
		g.badges=2
		g.sea.flags|=g.db.d.survey[0].flag
		g.realm.room=0
		g.realm.minutes=870
		for a in g.db.d.isles:
			g.post.stamps=a.id
			g.post.met=true
			if a.zone not in g.records.visited:g.records.visited[a.zone]=true
			g.travel(a.zone)
			g.t=2.3
			if group!="ships":
				g.pos=g.post.arrive(g,a.zone,"N")
				await snap("island"+str(a.id))
				g.post.travel(g,-a.zone,"X")
				await snap("cabin"+str(a.id))
				g.realm.room=0
			if group!="islands" and a.id in [0,2,6,7]:
				g.post.lamps.begin(g,a.id)
				key(KEY_H)
				await snap("lamp"+str(a.id))
				g.realm.room=a.zone
				g.post.prompt(g,"order")
				await snap("order"+str(a.id))
				g.realm.room=0
				if a.id in [2,6]:
					var kind="dive" if a.id==6 else "wait"
					g.post.prompt(g,kind)
					await snap(kind)
				g.mode="map"
		g.realm.minutes=1260
		g.post.stamps=g.db.d.isles.size()
		g.post.met=false
		g.travel(g.db.mail.origin)
		g.pos=Vector2i(19,8)
		await snap("island-night")
		g.menu("workshop")
		await snap("workshop")
		g.panels.move_to(g,36)
		await snap("workshop-book")
	# Test profiles bypass production window teardown. Drain requests before freeing the audio nodes.
	g.stop_session()
	g.free()
	await create_timer(0.45).timeout
	print("PASS VISUAL ",group)
	quit()

func index_scenes():
	g.badges=2
	g.coins=510
	for a in g.db.d.items:
		if a.id%4==1:g.bag[a.id]=4
	key(KEY_B)
	g.panels.move_to(g,108)
	await snap("store")
	key(KEY_F)
	await snap("allballs")
	key(KEY_4)
	key(KEY_END)
	await snap("materials")
	key(KEY_C)
	key(KEY_PLUS)
	key(KEY_T)
	await snap("craftitem")
	key(KEY_ESCAPE)
	while g.mode!="map":key(KEY_ESCAPE)
	g.pos=Vector2i(10,13)
	await snap("craftwalk")
	key(KEY_C)
	key(KEY_F)
	key(KEY_5)
	key(KEY_END)
	await snap("allbooks")
	for i in 3:key(KEY_T)
	await snap("waterbooks")
	key(KEY_B)
	await snap("bookshop")
	key(KEY_F)
	key(KEY_3)
	key(KEY_END)
	await snap("gear")
	key(KEY_1)
	await snap("supply")

func museum_scenes():
	g.badges=2
	g.rail.stops=g.db.d.railstops.size()
	for r in g.db.d.railstops:
		if r.duel:g.realm.defeated.append(r.zone)
	open_river()
	g.guide.tracked=g.db.river.task
	for row in g.db.d.exhibits:
		g.realm.minutes=1260 if row.id in [6,13,15] else 650
		g.mode="map"
		g.realm.room=0
		g.zone=row.zone
		g.pos=g.post.arrive(g,g.zone,"I")
		assert(g.pos.x>=0,"Exterior "+str(row.zone))
		g.face=g.guide.point(g,g.zone,"I")-g.pos
		await snap("entry%d"%g.zone)
		key(KEY_E)
		assert(g.realm.room==row.zone and g.mode=="map","Room "+str(row.zone))
		await snap("room%d"%g.zone)
		g.museum.visit(g,"W")
		if g.zone==30:await snap("evidence")
		clear_text()
		g.museum.visit(g,"J")
		clear_text()
		g.museum.visit(g,"G")
		assert(g.mode=="identify")
		if g.zone in [22,30,37]:await snap("quiz%d"%g.zone)
		if g.zone==30:
			key(KEY_1)
			await snap("wrong")
			key(KEY_ESCAPE)
			key(KEY_O)
			await snap("album")
			key(KEY_ESCAPE)
			g.museum.visit(g,"G")
		key(KEY_1+g.museum.options.find(row.species))
		assert(g.museum.done(row.id))
		if g.zone==30:
			g.t+=0.4
			await snap("awarded")
		clear_text()
	key(KEY_O)
	await snap("seals")
	key(KEY_J)
	await snap("seal-rewards")
	g.menu("journal")
	await snap("logbook")

func river_scenes():
	g.badges=1
	for id in [2,11]:
		g.units.append(g.db.create(id,8,g.next_uid))
		g.next_uid+=1
	var cfg=g.db.river
	g.travel(cfg.entry)
	g.pos=Vector2i(cfg.entry_x,cfg.entry_y+1)
	g.guide.tracked=cfg.task
	await snap("pier")
	for row in g.db.d.fishways:
		g.mode="map"
		g.zone=row.zone
		g.badges=g.db.d.zones[g.zone].badges
		if row.id in [1,3,6]:
			g.units.append(g.db.create(g.db.d.fishways[row.id-1].family,g.db.d.regions[g.zone].rank,g.next_uid))
			g.next_uid+=1
		for u in g.party():
			u.lv=g.db.d.regions[g.zone].rank
			u.moves=g.db.suggested(u)
		g.heal()
		g.realm.minutes=620
		g.pos=g.post.arrive(g,g.zone,"X")
		assert(g.save_game(),"Before lock "+str(g.zone))
		await snap("zone%d"%g.zone)
		if row.duel:g.realm.defeated.append(g.zone)
		g.river.pool.begin(g,row.id)
		key(KEY_F)
		await snap("lock%d"%g.zone)
		g.river.met|=(1<<row.id)
		g.river.opened|=(1<<row.id)
		g.river.best[row.id]=g.river.pool.distance(row.initial,row.ladder)
		g.river.levels[row.id]=row.ladder
		g.river.turns[row.id]=g.river.best[row.id]
		g.river.rebuild(g,row.zone)
		g.mode="map"
		g.pos=g.post.arrive(g,g.zone,"F")
		assert(g.save_game(),"Shore "+str(g.zone))
		if row.id in [2,7]:g.realm.minutes=1260
		await snap("shore%d"%g.zone)
		g.pos=g.post.arrive(g,g.zone,"W")
		assert(g.save_game(),"Shutters "+str(g.zone))
		await snap("walk%d"%g.zone)
		if row.id==3:
			g.menu("atlas")
			await snap("atlas18")
			g.river.fishing[0]=3
			g.river.fishing[1]=2
			g.river.fishing[3]=1
			g.guide.open_river_log(g)
			await snap("fishing18")
			g.menu("tracking")
			g.choice=cfg.task
			await snap("tracking18")
			g.river.ask(g,"supply")
			await snap("supply18")
		if row.id==6:
			g.river.ask(g,"watch","夜晚")
			await snap("watch18")
			g.sea.interact(g,"F")
			g.bag[g.db.d.navigation[0].bait]=3
			await snap("cast18")
			key(KEY_B)
			g.t=g.sea.until-0.44
			await snap("float18")
			g.t=g.sea.until+0.39
			await snap("bite18")
			key(KEY_ESCAPE)
			g.realm.minutes=1260
			g.sea.interact(g,"F")
			key(KEY_E)
			g.t=g.sea.until+0.44
			await snap("night18")
			key(KEY_ESCAPE)
			assert(not g.save_error)
	g.menu("dex")
	g.panels.move_to(g,g.db.dex.size()-1)
	await snap("dex18")
	key(KEY_R)
	for i in 9:key(KEY_DOWN)
	await snap("book18")
	g.menu("workshop")
	g.panels.move_to(g,g.db.d.recipes.size()-1)
	await snap("recipe18")
	g.mode="map"
	g.units[0]=g.db.create(298,41,g.units[0].uid)
	g.units[0].moves=g.db.suggested(g.units[0])
	g.heal()
	g.encounter(336,43)
	await snap("battle18")
	key(KEY_F)
	await snap("info18")
