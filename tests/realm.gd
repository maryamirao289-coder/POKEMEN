extends SceneTree
var g
var file="user://story-qa-"+str(Time.get_ticks_usec())+".json"
func _initialize():go.call_deferred()
func boot():
	g=load("res://Main.tscn").instantiate()
	g.path=file
	root.add_child(g)
func shot(name):
	if OS.get_cmdline_user_args().is_empty():return
	g.timer=0
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	pic.resize(960,540,Image.INTERPOLATE_NEAREST)
	pic.save_png(OS.get_cmdline_user_args()[0]+"/"+name+".png")
func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g.delay=0
	g._input(e)
func clear_text():
	for i in 25:
		if g.mode not in ["result","dialog"]:break
		key(KEY_SPACE)
func go():
	seed(941)
	boot()
	key(KEY_SPACE)
	clear_text()
	var w=g.realm
	
	assert(w.tunes.size()==4)
	w.tick(g,1)
	assert(w.music.playing and w.track=="bay")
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
		assert(w.track=="home")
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
	assert(w.track=="night")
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
			assert(w.track=="duel")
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
		for i in w.TRAINERS[z][2].size():
			assert(g.lead().hp==12 and g.enemy.id==w.TRAINERS[z][2][i])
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
