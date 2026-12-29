extends "res://tests/harness.gd"
func go():
	seed(32)
	boot()
	key(KEY_SPACE)
	clear_text()
	assert(g.db.dex.size()==1082 and g.db.number(g.lead())==1)
	key(KEY_I)
	key(KEY_ENTER)
	assert(g.choice==1 and g.db.dex[1].advanced)
	await shot("dex14")
	key(KEY_ESCAPE)
	g.bag[14]=1
	assert(g.use_item(14) and 132 in g.db.known(g.lead()))
	g.bag[15]=1
	assert(not g.use_item(15))
	g.save_game()
	assert(g.Saves.read(g,file).units[0].books==[132])
	for i in [9,18]:
		g.units.append(g.db.create(i,25,g.next_uid))
		g.next_uid+=1
	g.encounter(2,2)
	g.choice=4
	key(KEY_ENTER)
	assert(g.picker=="换人")
	await shot("party14")
	key(KEY_DOWN)
	key(KEY_ENTER)
	assert(g.active==2)
	g._process(2)
	g.choice=6
	key(KEY_ENTER)
	await shot("balls14")
	var high=g.Combat.chance(g,2)
	g.enemy.hp=1
	assert(g.Combat.chance(g,2)>high)
	g.db.d.campaign[0].ceiling=2
	var n=g.bag[2]
	key(KEY_ENTER)
	assert(g.bag[2]==n-1 and g.mode=="battle" and g.turn==3)
	g._process(2)
	g.choice=7
	key(KEY_SPACE)
	g.encounter(1,40)
	g.lead().hp=1
	g.enemy.moves=[0,1,2,120]
	g.enemy.energy=4
	g.choice=0
	key(KEY_ENTER)
	g._process(2)
	assert(g.picker=="替补")
	key(KEY_ENTER)
	assert(g.active!=2 and g.lead().hp>0)
	g.choice=7
	key(KEY_SPACE)
	g.heal()
	g.story.finished=true
	g.badges=2
	g.story.quiet=true
	g.story.bells=range(2,14)
	for o in g.db.d.omens:
		g.travel(o.zone)
		for day in 6:
			g.realm.day=day+1
			g.realm.minutes=1200 if o.condition=="夜晚" else 480
			if g.condition(o):break
		assert(g.condition(o))
		key(KEY_Y)
		g.choice=o.id
		if o.id in [0,18]:await shot("omen"+str(o.id))
		key(KEY_ENTER)
		for step in 120:
			if not g.ui.busy:break
			g._process(0.2)
		clear_text()
		assert(g.mode=="battle" and g.enemy.id==o.species and g.enemy.boss==(o.id<16),str(o.id))
		if o.id==0:
			await shot("legend14")
			g.enemy.hp=0
			g.reward(false)
			clear_text()
			assert(g.gate(o)=="已结缘" and g.units[-1].id==113)
		else:
			g.choice=7
			key(KEY_ENTER)
			assert(g.flee_confirm and g.mode=="battle")
			key(KEY_ENTER)
			assert(g.mode=="map")
	var starter=g.units[0]
	var stamps=g.realm.defeated
	g.realm.defeated=g.realm.TRAINERS.keys()
	g.Progress.sync_command(g)
	assert(g.db.command_limit==50)
	var threshold=g.db.d.spirits[starter.id].evolve
	for level in [threshold-1,49]:
		starter.lv=level
		starter.xp=g.db.needed(starter)-1
		g.encounter(0,2)
		g.reward(false)
		clear_text()
		assert(starter.lv==level+1 and starter.species==2 and g.db.evolved(starter))
	assert(starter.xp==0 and g.db.needed(starter)==0)
	g.realm.defeated=stamps
	g.save_game()
	g.free()
	boot()
	assert(g.units[0].lv==50 and g.units[0].species==2 and g.units[-1].id==113)
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.4).timeout
	print("PASS OMENS")
	quit()
