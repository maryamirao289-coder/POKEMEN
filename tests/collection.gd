extends "res://tests/harness.gd"
# Prove obtainability from actual spawning levels. Seed one adult per
# family, then go through the real notebook, walking and save/load paths.
func go():
	seed(745)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.story.quiet=true
	var required=[]
	for a in g.db.d.spirits:
		var choices=g.db.habitats[a.id]
		assert(choices.size()>0)
		var low=choices.map(func(h):return h.low).min()
		var adult=g.db.create(a.id,low,g.next_uid)
		g.next_uid+=1
		if a.evolve:
			if low<a.evolve:
				g.records.observe(g,adult,true)
				adult.lv=a.evolve
				adult.hp=g.db.stat(adult,0)
			else:required.append(a.id)
		g.units.append(adult)
	g.save_game()
	var cfg=g.db.d.nursery[0]
	assert(g.records.bonded.size()==g.db.dex.size()-required.size())
	assert(g.records.family_count(g.db)==g.db.d.spirits.size() and required.filter(func(id):return id<145).size()==35 and required.filter(func(id):return id<209).size()==60 and required.filter(func(id):return id<273).size()==91 and required.filter(func(id):return id<337).size()==110 and required.filter(func(id):return id<409).size()==130 and required.size()==141)
	var beginning=g.units.size()
	g.coins=required.size()*cfg.coins
	var first=required.front()
	g.menu("dex")
	g.panels.move_to(g,g.db.form_start[first]-1)
	key(KEY_C)
	assert(g.panels.pending=="nursery")
	key(KEY_ENTER)
	assert(g.records.nest<0)
	g.badges=2
	key(KEY_ESCAPE)
	for id in required:
		g.menu("dex")
		for t in g.panels.FILTERS.dex.size():
			if g.panels.FILTERS.dex[g.panels.tab]=="待育幼":break
			key(KEY_TAB)
		assert(g.choice==g.db.form_start[id]-1)
		var old_coins=g.coins
		key(KEY_C)
		key(KEY_ESCAPE)
		assert(g.coins==old_coins)
		key(KEY_C)
		key(KEY_ENTER)
		assert(g.records.nest==id and g.coins==old_coins-cfg.coins)
		key(KEY_C)
		key(KEY_ENTER)
		assert(g.coins==old_coins-cfg.coins and g.records.nest==id)
		key(KEY_ESCAPE)
		for j in cfg.steps:
			if id==first and j==cfg.steps/2:
				g.save_game()
				g.free()
				boot()
				assert(g.records.nest==first and g.Nursery.remaining(g)==cfg.steps-j)
			key(KEY_DOWN if g.pos.y==9 else KEY_UP)
			assert(g.mode=="map" and g.Nursery.remaining(g)==cfg.steps-j-1)
		key(KEY_I)
		key(KEY_C)
		assert(g.panels.pending=="nursery")
		key(KEY_ENTER)
		assert(g.records.nest<0 and g.units.back().id==id and g.units.back().lv==cfg.level)
		assert(g.db.form_start[id] in g.records.bonded)
		assert(not g.Nursery.eligible(g,id))
		key(KEY_ESCAPE)
	assert(g.coins==0 and g.units.size()==beginning+required.size())
	assert(g.records.bonded.size()==882)
	g.free()
	boot()
	assert(g.records.seen.size()==882 and g.records.bonded.size()==882)
	assert(g.Progress.goal(g,g.db.d.quests[19])==882)
	g.menu("quests")
	for id in [19,30,31,37,38,44,46,48,55,62,64]:
		g.panels.move_to(g,id)
		key(KEY_ENTER)
		assert(id in g.claimed and not g.save_error)
	g.free()
	await create_timer(0.43).timeout
	print("PASS COLLECTION all 882 form routes, ",required.size()," nursery rescues, ",cfg.steps*required.size()," walked tiles and reload")
	quit()
