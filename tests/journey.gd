extends "res://tests/harness.gd"
func fight():
	for turn in 90:
		if g.mode!="battle":break
		if g.picker=="替补":key(KEY_ENTER)
		var u=g.lead()
		var capture=not g.enemy.boss and g.units.size()<6 and g.enemy.hp*2<=g.db.stat(g.enemy,0) and g.Combat.bell(g)>=0
		g.choice=6 if capture else u.moves.find(g.Combat.ai(g.db,u,g.enemy))
		key(KEY_ENTER)
		if g.picker=="收服":key(KEY_ENTER)
		if g.playing() and not OS.get_cmdline_user_args().is_empty():
			var name="catch13" if capture else "hit13"
			if not FileAccess.file_exists(OS.get_cmdline_user_args()[0]+"/"+name+".png"):
				g.delay-=g.frame_time*(0.47 if capture else 0.70)
				g.set_process(false)
				g.canvas.queue_redraw()
				await shot(name)
				g.set_process(true)
		g._process(1.1)
	assert(g.mode!="battle")
	clear_text()
func go():
	seed(485)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.ui.effects=false
	await shot("town13")
	g.guide.track(g,0)
	for i in 2000:
		if g.mode=="battle":
			await fight()
			if g.units.size()>=6 and g.lead().lv>=4:break
			if not g.guide.waiting:key(KEY_T)
		if not g.ui.busy and not g.guide.waiting:
			if i<35:await shot("grass13")
			if g.pos.x not in [6,7] or g.pos.y!=12:g.guide.start(g,[0,[7,12]])
			else:key(KEY_LEFT if g.pos.x==7 else KEY_RIGHT)
		g._process(0.16)
	assert(g.units.size()>=3)
	print("PARTY ",g.units.size()," lv ",g.lead().lv)
	key(KEY_T)
	for u in g.party():u.lv=32
	key(KEY_T)
	key(KEY_R)
	g.guide.track(g,0)
	for i in 2000:
		if g.mode=="battle":
			print("DUEL ",g.zone," ",g.lead().lv)
			await fight()
		if g.mode=="dialog":clear_text()
		if g.mode=="tune":
			for n in g.story.TUNES[g.zone-2]:
				g.choice=int(n)
				key(KEY_SPACE)
		g._process(0.16)
		if g.mode=="map" and not g.ui.busy and not g.guide.waiting:break
	print("END ",g.zone,g.pos,g.note,g.story.bells,g.badges,g.story.finished,g.sea.flags)
	assert(g.story.finished and g.sea.flags&16)
	g.free()
	boot()
	assert(g.story.finished and g.sea.flags&16 and g.badges==2)
	var first_day=g.realm.day
	var routes=0
	var seconds=0.0
	while seconds<3600:
		if not g.ui.busy and not g.guide.waiting:
			var id=(routes*5)%14
			g.guide.start(g,[id,[14,13] if id>=2 else [10,10]])
			assert(g.ui.busy)
			routes+=1
		g._process(0.2)
		seconds+=0.2
		assert(not g.save_error and g.mode=="map")
		if int(seconds)%300==0 and seconds-int(seconds)<0.2:
			g.save_game()
			var saved=g.Saves.read(g,file)
			assert(saved!=null and saved.zone==g.zone and Vector2i(saved.pos[0],saved.pos[1])==g.pos)
	assert(g.realm.day>=first_day+7 and routes>100)
	print("SOAK 3600 seconds / ",routes," destinations")
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.45).timeout
	print("PASS JOURNEY")
	quit()
