extends "res://tests/campaign.gd"
# Continue the unmodified starter save to the eighth letter. No free
# resources, story flags, levels, weather changes or guaranteed captures.
var target=-1
var target_steps=0
var timed=0

func battle():
	if g.enemy.id!=target or g.enemy.boss or g.realm.trainer>=0:
		super.battle()
		return
	battles+=1
	for turn in 80:
		if g.mode!="battle":break
		if g.picker=="替补":
			press(KEY_ENTER)
			continue
		if g.enemy.hp*100>g.db.stat(g.enemy,0)*g.db.math.safe_hp:
			var move=g.Combat.ai(g.db,g.lead(),g.enemy)
			g.choice=g.lead().moves.find(move)
			press(KEY_ENTER)
		else:
			if g.Combat.bell(g)<0:
				press(KEY_X)
				break
			press(KEY_B)
			assert(g.picker=="收服")
			press(KEY_R)
			var picked=g.db.balls[g.cursor]
			assert(g.Combat.best_ball(g)==picked)
			press(KEY_ENTER)
			thrown+=1
		rounds+=1
		while g.playing():g._process(0.2)

func join_family(family):
	if g.guide.known(g,family):return
	var z=g.zone
	if g.story.quiet:press(KEY_R)
	press(KEY_I)
	g.panels.move_to(g,g.db.form_start[family]-1)
	press(KEY_T)
	press(KEY_ESCAPE)
	var pair=training_pair()
	target=family
	for i in 1600:
		if g.guide.known(g,family):break
		if g.zone!=z:travel(z)
		if g.lead().hp*2<g.db.stat(g.lead(),0):rest()
		if g.Combat.bell(g)<0:
			press(KEY_B)
			g.panels.move_to(g,12)
			for _a in 4:press(KEY_PLUS)
			press(KEY_ENTER)
			press(KEY_ESCAPE)
			assert(g.Combat.bell(g)>=0)
		var dest=pair[1] if g.pos==pair[0] else pair[0]
		g.guide.start(g,[z,[dest.x,dest.y]])
		finish_route()
		target_steps+=1
		steps+=1
	target=-1
	assert(g.guide.known(g,family),"family capture timeout")

func outfit():
	# Teach currently known recommendations. The menu validates the build.
	for i in g.party().size():
		press(KEY_Q)
		g.panels.move_to(g,i)
		press(KEY_K)
		press(KEY_R)
		press(KEY_ENTER)
		press(KEY_ESCAPE)
		press(KEY_ESCAPE)
		assert(g.mode=="map")
		var u=g.units[i]
		if u.gear>=0:continue
		# Budget for training equipment from actual shop earnings.
		var id=4 if g.db.stat(u,1)>=g.db.stat(u,3) else 5
		if not g.bag[id] and g.coins<g.db.d.items[id].price:continue
		press(KEY_B)
		g.panels.move_to(g,id)
		if not g.bag[id]:press(KEY_ENTER)
		for j in posmod(i-g.member,g.units.size()):press(KEY_D)
		press(KEY_U)
		press(KEY_ESCAPE)
		assert(g.mode=="map" and u.gear==id)

func arrive(z,code):
	g.guide.start(g,[z,code])
	for i in 6600:
		if g.playing():g._process(0.16);continue
		if g.mode in ["dialog","result"]:
			press(KEY_ENTER)
		elif g.mode=="map":
			if not g.guide.waiting and not g.ui.busy:break
			var pos=g.pos
			g._process(0.16)
			if pos!=g.pos:steps+=1
		elif g.mode=="battle":battle()
		elif g.mode=="lamps":press(KEY_H)
		elif g.mode=="shipping":
			if g.post.modal=="dive":
				var cfg=g.db.d.salvage[0]
				g._process(1.0/30.0)
				if absf(g.post.gauge(g)-g.post.band(g))<=cfg.band/3.0 and g.t>=g.post.catch_time:
					press(KEY_E)
					timed+=1
			else:press(KEY_E)
		else:assert(false,"mode "+g.mode);break
	assert(g.mode=="map" and not g.ui.busy and not g.save_error,str([g.mode,g.zone,g.pos,g.note]))

func task(i):
	var goal=g.db.mail.task+i+1
	var z=g.db.d.isles[i].zone
	for j in 14:
		if g.post.jobs[i]==2:break
		var next=g.guide.next(g,goal)
		assert(next and (next[1] is Array or next[1]!="W"),str([i,next]))
		arrive(next[0],next[1])
		if next[1] is Array:
			assert(g.zone==z and g.grass(g.pos))
			join_family(g.db.d.isles[i].ref)
	assert(g.post.jobs[i]==2,str([i,g.note,g.mode]))

func voyage(starter):
	super.play(starter)
	boot()
	g.ui.effects=false
	target_steps=0
	timed=0
	var count_at_bay=battles
	var origin=g.db.mail.origin
	var total=g.db.d.isles.size()
	for i in total:
		var zone=origin+i
		var island=g.db.d.isles[i]
		rest()
		arrive(zone,"N")
		assert(g.post.stamps==i and g.post.met and g.zone==zone)
		arrive(zone,"Q")
		arrive(zone,"a")
		arrive(zone,"B")
		if island.condition=="送物":
			press(KEY_C)
			var spec=g.db.by_product[island.ref]
			assert(not g.work.reason(g,spec))
			g.panels.move_to(g,spec.id)
			press(KEY_ENTER)
			assert(spec.id in g.work.made and g.bag[island.ref]>=island.goal)
			press(KEY_ESCAPE)
		if island.condition!="夜晚":task(i)
		if i in [0,4,7]:outfit()
		for attempts in 6:
			if zone in g.realm.defeated:break
			rest()
			arrive(zone,"trainer")
			if zone not in g.realm.defeated:
				print("Rematch needed ",zone," at ",g.units[0].lv)
				train(zone,maxi(g.db.d.regions[zone].rank,g.units[0].lv+2))
				outfit()
		assert(zone in g.realm.defeated and g.zone==zone)
		arrive(zone,"L")
		assert(g.post.stamps==i+1)
		if island.condition=="夜晚":task(i)
		arrive(-zone,"G")
		assert(i in g.post.letters)
		log_stage("Mail "+str(i+1))
		g.free()
		boot()
		g.ui.effects=false
		assert(g.post.stamps==i+1 and g.guide.node(g)==-zone)
	arrive(-3,"R")
	assert(g.post.delivered and g.post.jobs.count(2)==total and timed==g.db.d.salvage[0].hits)
	assert(g.story.finished and g.sea.flags&16)
	var coins=g.coins
	g.free()
	boot()
	assert(g.coins==coins and g.post.delivered and g.post.letters.size()==total)
	g.ui.effects=false
	print("VOYAGE starter ",starter," new battles ",battles-count_at_bay," target steps ",target_steps," party ",g.party().map(func(u):return u.lv)," coins ",coins)
	var before_rail=battles
	for stop in g.db.d.railstops:
		var z=stop.zone
		if stop.id in [0,4,7]:outfit()
		rest()
		arrive(z,"N")
		assert(g.rail.stage==1 and g.rail.stops==stop.id)
		arrive(z,"O")
		arrive(z,"Q")
		assert(g.rail.stage==3)
		for retry in 6:
			if z in g.realm.defeated:break
			rest()
			arrive(z,"trainer")
			if z not in g.realm.defeated:
				train(z,mini(g.db.d.growth.size(),g.units[0].lv+2))
				outfit()
		assert(z in g.realm.defeated,"Failed trainer at stop "+str(stop.id))
		arrive(z,"N")
		assert(g.rail.stops==stop.id+1 and g.rail.stage==0 and g.post.delivered)
		log_stage("Rail "+str(stop.id+1))
		g.free()
		boot()
		g.ui.effects=false
		assert(g.zone==z and g.rail.stops==stop.id+1)
	g.guide.track(g,g.db.rail.task)
	finish_route()
	assert(g.rail.returned and g.zone==g.db.rail.entry and g.post.letters.size()==total)
	print("RETURN starter ",starter," new battles ",battles-before_rail," level ",g.lead().lv," earned ",g.coins-coins)
	g.free()

func early_rail(starter):
	super.play(starter,true)
	boot()
	g.ui.effects=false
	assert(g.badges==2 and not g.story.finished and g.post.stamps==0)
	var base=battles
	var fallen=losses
	for stop in g.db.d.railstops:
		var z=stop.zone
		rest()
		arrive(z,"N")
		arrive(z,"O")
		# A wipe on the early route ends auto-walk at the station camp.
		# Resume the exact unsigned step, before starting the trainer fight.
		for retry in 4:
			if g.rail.stage==3:break
			if g.rail.stage==0:arrive(z,"N")
			if g.rail.stage==1:arrive(z,"O")
			if g.rail.stage==2:arrive(z,"Q")
		assert(g.rail.stage==3 and g.rail.stops==stop.id)
		if stop.duel:
			outfit()
			for retry in 6:
				rest()
				arrive(z,"trainer")
				if z in g.realm.defeated:break
				var suggested=g.db.d.regions[z].rank
				train(z,mini(50,maxi(suggested,g.units[0].lv+2)))
				outfit()
			assert(z in g.realm.defeated,str([z,g.zone,g.note]))
		rest()
		arrive(z,"N")
		assert(g.rail.stops==stop.id+1,str([stop.id,g.zone,g.pos,g.note,g.rail.stage]))
		log_stage("Early rail "+str(stop.id+1))
	g.guide.track(g,g.db.rail.task)
	finish_route()
	assert(g.rail.returned and g.zone==g.db.rail.entry)
	assert(g.post.stamps==0 and not g.story.finished)
	print("DIRECT starter ",starter," new battles ",battles-base," lost ",losses-fallen," party ",g.party().map(func(u):return u.lv))
	g.free()

func go():
	var args=OS.get_cmdline_user_args()
	if "alternate" in args:args.remove_at(args.find("alternate"))
	assert(args.is_empty() or args.has("early") or args.has("0") or args.has("1") or args.has("2"),"Supply a valid starter or early route")
	for i in 3:
		if not args or str(i) in args:voyage(i)
		if not args or "early" in args:early_rail(i)
	await create_timer(0.25).timeout
	print("PASS VOYAGE fresh starter through main and eight islands, crafting, eight rail trainers and return to mine")
	quit()
