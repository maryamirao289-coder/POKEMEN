extends "res://tests/harness.gd"
func boss(z):
	g.travel(z)
	g.pos=Vector2i(24,9 if z==0 else 7)
	key(KEY_E)
	fight()
	assert(g.badges==z+1)
func fight():
	assert(g.mode=="battle")
	for i in 40:
		if g.picker=="替补":key(KEY_SPACE)
		var u=g.lead()
		g.choice=u.moves.find(g.Combat.ai(g.db,u,g.enemy))
		key(KEY_SPACE)
		if g.mode!="battle":break
	clear_text()
	assert(g.mode=="map")
func go():
	seed(23)
	boot()
	key(KEY_SPACE)
	await shot("opening")
	clear_text()
	for id in [9,18,27,35]:g.units.append(g.db.create(id,32,g.next_uid));g.next_uid+=1
	g.heal()
	boss(0)
	for z in range(2,14):
		if z==10:boss(1)
		g.travel(z)
		assert(not g.blocked(g.pos))
		var q=[g.pos]
		var seen={}
		var points={}
		while q.size():
			var p=q.pop_front()
			if seen.has(p):continue
			seen[p]=1
			for v in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var dest=p+v
				var tile=g.story.tile(z,dest)
				if tile in ["N","B","H","L"]:points[tile]=p
				if not g.blocked(dest) and not seen.has(dest):q.append(dest)
		print(z," ",points.size()," points reachable")
		assert(points.size()==4)
		if z in [2,7,11,13]:await shot("map"+str(z))
		for code in ["N","H","B","L"]:
			g.pos=points[code]
			key(KEY_E)
			if code=="N":clear_text()
			if code=="B":
				var money=g.coins
				key(KEY_E)
				assert(g.coins==money)
		assert(g.mode=="tune")
		if z==7:await shot("tune")
		for n in g.story.TUNES[z-2]:
			g.choice=int(n)
			key(KEY_SPACE)
		if z==13:
			clear_text()
			await shot("boss")
			fight()
		else:clear_text()
		assert(z in g.story.bells)
	assert(g.story.finished)
	g.free()
	boot()
	assert(g.story.finished and g.story.chests.size()==12 and g.story.bells.size()==12 and g.badges==2)
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS STORY")
	quit()
