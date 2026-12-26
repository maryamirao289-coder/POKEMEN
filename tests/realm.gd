extends "res://tests/harness.gd"
func go():
	seed(941)
	boot()
	key(KEY_SPACE)
	clear_text()
	var w=g.realm
	
	assert(g.audio.scores.size()==g.db.d.scores.size() and g.audio.scores.size()>=28)
	w.tick(g,1)
	assert(g.audio.bgm=="bay")
	key(KEY_P)
	assert(w.muted)
	key(KEY_P)
	g.save_game()
	var legacy=g.Saves.parse(file)
	legacy.erase("realm")
	legacy.pos=[4,8]
	var temp=FileAccess.open(file+".legacy",FileAccess.WRITE)
	temp.store_string(JSON.stringify(legacy))
	temp.close()
	assert(g.Saves.read(g,file+".legacy").pos==[10,9])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file+".legacy"))
	await shot("bay6")
	key(KEY_G)
	await shot("atlas6")
	key(KEY_G)
	g.pos=Vector2i(5,8)
	key(KEY_E)
	clear_text()
	assert(w.delivered==1)
	for room in [1,2]:
		g.pos=Vector2i(6 if room==1 else 14,7)
		key(KEY_UP)
		assert(w.room==room)
		w.tick(g,1)
		assert(g.audio.bgm=="home")
		await shot("home"+str(room))
		g.free()
		boot()
		w=g.realm
		assert(w.room==room)
		g.pos=Vector2i(15,8)
		key(KEY_E)
		assert(g.mode==("shop" if room==1 else "quests"))
		key(KEY_ESCAPE)
		g.pos=Vector2i(15,13)
		key(KEY_DOWN)
		assert(w.room==0)
	key(KEY_T)
	assert(w.night())
	w.tick(g,1)
	assert(g.audio.bgm=="night")
	await shot("night6")
	key(KEY_T)
	g.pos=Vector2i(29,10)
	key(KEY_RIGHT)
	assert(g.zone==0)
	g.badges=2
	g.story.quiet=true
	g.units[0]=g.db.create(9,15,1)
	var count=0
	for z in 14:
		g.travel(z)
		var seen={}
		var q=[g.pos]
		while q.size():
			var p=q.pop_front()
			if seen.has(p):continue
			seen[p]=true
			for d in w.DIRS:
				if not seen.has(p+d) and not g.blocked(p+d):q.append(p+d)
		if z==7:
			for p in seen:
				g.pos=p
				if g.story.near(g)=="N":
					key(KEY_E)
					clear_text()
					break
			assert(w.delivered==2)
		for d in w.DIRS:
			var to=w.neighbor(z,d)
			if to<0:continue
			var start=Vector2i(29 if d.x==1 else 0 if d.x==-1 else 10,16 if d.y==1 else 0 if d.y==-1 else 10)
			assert(seen.has(start))
			g.pos=start
			g.World.walk(g,d)
			assert(g.zone==to)
			g.World.walk(g,-d)
			assert(g.zone==z and g.pos==start)
			count+=1
		if z==7:
			g.pos=Vector2i(1,10)
			g.moving=false
			await shot("road6")
		if z==8:
			g.pos=Vector2i(10,10)
			g.moving=false
			await shot("snow6")
		if z not in w.trainers:continue
		g.pos=w.trainers[z]+Vector2i.UP
		assert(g.pos in seen)
		key(KEY_E)
		assert(w.pending==z)
		key(KEY_ESCAPE)
		assert(w.pending==-1)
		key(KEY_E)
		key(KEY_SPACE)
		key(KEY_SPACE)
		assert(w.trainer==z and g.mode=="battle")
		if z==0:
			w.tick(g,1)
			assert(g.audio.bgm=="match")
			await shot("duel6")
			for turn in 40:
				if g.mode!="battle":break
				g.choice=g.lead().moves.find(g.Combat.ai(g.db,g.lead(),g.enemy))
				key(KEY_SPACE)
			clear_text()
			assert(z in w.defeated)
			g.heal()
			continue
		g.choice=6
		key(KEY_SPACE)
		assert(g.mode=="battle" and g.note.contains("不能收服"))
		g.lead().hp=12
		for i in w.TRAINERS[z].roster.size():
			assert(g.lead().hp==12 and g.enemy.id==w.TRAINERS[z].roster[i])
			g.reward(false)
		clear_text()
		assert(z in w.defeated)
		g.heal()
	g.travel(0)
	g.pos=Vector2i(5,8)
	key(KEY_E)
	clear_text()
	assert(w.delivered==3 and g.bag[7]==1)
	g.free()
	boot()
	assert(g.realm.defeated.size()==13 and g.realm.delivered==3)
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS REALM ",count," crossings")
	quit()
