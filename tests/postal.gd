extends "res://tests/harness.gd"
var stops=0
var fights=0
var puzzles=0
var days=0
func context():
	return str([g.guide.node(g),g.mode,g.pos,g.guide.destination,g.guide.waiting,g.guide.follow_id,g.guide.tracked,g.ui.busy,g.note,g.post.stamps,g.post.met,g.post.jobs])

func next_frame():
	g.delay=0
	g._process(0.16)
	assert(not g.save_error,context())

func turn():
	if g.picker=="替补":key(KEY_ENTER)
	var u=g.lead()
	g.choice=u.moves.find(g.Combat.ai(g.db,u,g.enemy))
	key(KEY_ENTER)
	g._process(1.6)
	fights+=1

func tilt():
	var panel=g.post.lamps
	assert(panel.id==g.post.stamps)
	assert(not panel.solved)
	if puzzles==0 and not panel.turns:
		key(KEY_SPACE)
		key(KEY_R)
		var here=panel.rect(panel.index).get_center()
		click(here.x,here.y)
		var rotation=panel.angle
		key(KEY_ESCAPE)
		assert(g.mode=="map")
		next_frame()
		var restored=g.Saves.read(g,file)
		assert(restored.post.lenses[0]==rotation)
		g.guide.track(g,g.db.mail.task)
		puzzles+=1
		return
	for i in 120:
		if g.mode!="lamps":break
		if panel.id%2:key(KEY_H)
		else:
			var center=panel.rect(panel.tip()).get_center()
			click(center.x,center.y)
	assert(g.mode=="dialog",context())
	assert(panel.trace() and panel.beam==panel.path.size() and panel.reached)
	print("LIT ",g.zone," ",g.post.stamps," turns ",panel.turns)
	puzzles+=1

func sail(max_steps=4500):
	for i in max_steps:
		# The postal fixture traverses eight islands continuously without
		# resting. Use the original-level option on this routing pass.
		if g.mode=="dialog" and g.realm.can_scale(g) and g.realm.match_level>g.realm.TRAINERS[g.realm.pending].level:key(KEY_R)
		if g.mode=="dialog" or g.mode=="result":clear_text()
		if g.mode=="battle":turn();continue
		if g.mode=="lamps":tilt();continue
		if g.mode in ["shipping","workshop"]:return
		assert(g.mode=="map",context())
		if not g.ui.busy and not g.guide.waiting:
			stops+=1
			return
		next_frame()
	assert(false,"Timeout "+context())

func hop(z,code):
	g.guide.start(g,[z,code])
	sail()
	assert(g.guide.node(g)==z or g.mode=="shipping",str([z,code])+context())

func resident_jobs():
	for i in g.db.d.isles.size():
		var a=g.db.d.isles[i]
		var id=g.db.mail.task+1+i
		var detail=g.guide.detail(g,id)
		assert(not detail.is_empty())
		if a.condition=="送物":g.bag[a.ref]=0
		if a.condition=="雨":g.realm.minutes=450
		if a.condition=="夜晚":g.realm.minutes=480
		g.guide.track(g,id)
		sail()
		if a.condition=="送物":
			assert(g.mode=="workshop" and g.choice==g.db.by_product[a.ref].id,context())
			g.bag[34]=5
			g.bag[35]=5
			key(KEY_ENTER)
			key(KEY_ESCAPE)
			assert(g.mode=="map" and g.bag[a.ref]==3)
			g.guide.track(g,id)
			sail()
		if a.condition=="结缘":
			assert(g.grass(g.pos) and g.zone==a.zone)
			g.records.observe(g,g.db.create(a.ref,28,0),true)
			g.guide.track(g,id)
			sail()
		if g.mode=="shipping":
			if g.post.modal=="dive":
				var cfg=g.db.d.salvage[0]
				g.t=g.post.start_ms
				key(KEY_ENTER)
				assert(g.post.hits==0)
				for n in cfg.hits:
					g.t=g.post.start_ms+(n+1+g.post.band(g)/200.0)*cfg.period_ms/1000.0
					key(KEY_ENTER)
			else:key(KEY_ENTER)
			sail()
		assert(g.post.jobs[i]==2,context())
		var p=g.guide.progress(g,id)
		assert(g.guide.next(g,id).is_empty() and p[0]==p[1])
		var purse=g.coins
		hop(a.zone,"Q")
		assert(g.coins==purse and not g.save_error)
		print("DONE ",i,"  ",g.db.d.itinerary[id].name)
		if a.condition=="送物":assert(g.bag[a.ref]==1)

func stations():
	for z in range(g.db.mail.origin,g.db.rail.origin):
		g.travel(z)
		hop(z,"a")
		hop(z,"b")
		hop(z,"c")
		assert(not g.save_error)
		hop(z,"B")
		assert(z in g.story.chests)
		hop(-z,"G")
		var stored=g.Saves.read(g,file)
		assert(stored.realm.room==z and stored.zone==z)
		hop(-z,"U")
		hop(-z,"Z")
		var i=z-g.db.mail.origin
		hop(-z,"J")
		assert(g.mode=="shipping" and g.post.modal=="order")
		var r=g.post.today(g,i)
		g.bag[r.item]=r.amount
		var coins=g.coins
		key(KEY_ESCAPE)
		assert(g.coins==coins)
		key(KEY_E)
		key(KEY_ENTER)
		assert(g.mode=="map" and g.coins==coins+g.db.d.stations[i].coins and g.post.orders==i+1,context())
		var bags=g.bag.duplicate()
		assert(g.post.order(g,i)!="" and g.bag==bags)
		hop(z,"H")
	assert(g.post.letters.size()==g.post.stamps and g.work.harvested==g.post.stamps*3)

func go():
	seed(8551)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.story.quiet=true
	var cfg=g.db.mail
	g.guide.start(g,[cfg.origin,"N"])
	assert(not g.ui.busy and g.note.contains("徽章"))
	g.badges=2
	assert(g.post.gate(g,cfg.origin,true)!="")
	assert(g.post.gate(g,cfg.origin+1)!="")
	g.story.finished=true
	g.sea.flags=127
	g.units.clear()
	for id in [154,149,195,173,174,148]:
		var u=g.db.create(id,50,g.next_uid)
		g.next_uid+=1
		u.moves=g.db.suggested(u)
		g.units.append(u)
	g.heal()
	key(KEY_V)
	key(KEY_TAB)
	key(KEY_TAB)
	assert(g.choice==cfg.task)
	key(KEY_ENTER)
	sail()
	assert(g.post.delivered and g.post.stamps==g.db.d.isles.size(),context())
	assert(puzzles==g.post.stamps+1 and g.guide.progress(g,cfg.task)==[9,9])
	for i in g.db.d.isles:
		assert(i.zone in g.records.visited)
		if i.duel:assert(i.zone in g.realm.defeated)
	assert(not g.Progress.goal(g,g.db.d.quests[13]))
	resident_jobs()
	stations()
	assert(g.post.jobs.count(2)==8)
	var stable=g.post.serialize().duplicate(true)
	var kit=g.work.serialize().duplicate(true)
	assert(g.save_game())
	g.free()
	boot()
	assert(g.post.serialize()==stable and g.work.serialize()==kit)
	assert(g.guide.progress(g,cfg.task)==[9,9])
	assert(g.guide.next(g,cfg.task).is_empty())
	key(KEY_F6)
	key(KEY_F5)
	key(KEY_ENTER)
	assert(g.slots.rows[0].valid)
	key(KEY_ESCAPE)
	g.free()
	await create_timer(0.26).timeout
	print("PASS POSTAL 8 lamps, 8 jobs, 8 stations, 24 harvests, ",stops," legs, ",fights," turns, manual and auto saves")
	quit()
