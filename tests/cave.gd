extends SceneTree
var g
var file="user://harbor-qa-"+str(Time.get_ticks_usec())+".json"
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
func walk_to(x,y):
	var dest=Vector2i(x,y)
	var steps={g.pos:[]}
	var queue=[g.pos]
	while not queue.is_empty():
		var p=queue.pop_front()
		if p==dest:break
		for d in g.realm.DIRS:
			if not steps.has(p+d) and not g.blocked(p+d):
				steps[p+d]=steps[p]+[d]
				queue.append(p+d)
	assert(steps.has(dest),"blocked "+str(dest))
	for d in steps[dest]:g.World.walk(g,d)
	g.moving=false
	assert(g.pos==dest)
func visit(x,y):
	walk_to(x,y)
	key(KEY_E)
	clear_text()
func go():
	seed(802)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.story.quiet=true
	g.port.go(g,3,14,3)
	visit(6,7)
	assert(g.realm.room==9)
	await shot("v8forge")
	g.lead().hp=1
	visit(9,9)
	assert(g.lead().hp==g.db.stat(g.lead(),0))
	visit(14,8)
	g.free()
	boot()
	assert(g.realm.room==9 and g.port.survey==1)
	assert(g.story.quiet)
	walk_to(14,13)
	key(KEY_DOWN)
	assert(g.realm.room==3)
	visit(19,7)
	await shot("v8hall")
	visit(14,8)
	visit(9,9)
	assert(g.port.survey==21)
	visit(14,13)
	visit(2,7)
	visit(20,12)
	visit(14,13)
	key(KEY_T)
	visit(24,14)
	visit(7,7)
	visit(14,13)
	visit(25,5)
	walk_to(2,8)
	await shot("v8mine")
	visit(2,7)
	visit(26,2)
	visit(23,8)
	assert(g.port.survey==981)
	visit(24,14)
	assert(g.realm.room==5)
	visit(2,2)
	visit(14,14)
	visit(6,7)
	visit(14,8)
	visit(14,8)
	assert(g.coins==185)
	visit(14,13)
	visit(19,7)
	visit(14,8)
	visit(14,8)
	assert(g.coins==275)
	visit(14,13)
	visit(25,5)
	for floor_id in [4,5]:
		if floor_id==5:visit(26,2)
		assert(g.realm.room==floor_id)
		walk_to(8,14 if floor_id==4 else 2)
		g.steps=0
		g.story.quiet=false
		for n in 18:
			g.World.walk(g,Vector2i.LEFT if n%2==0 else Vector2i.RIGHT)
			if n<4:assert(g.mode=="map")
			if g.mode=="battle":break
		assert(g.mode=="battle" and g.enemy.id in ([108,109] if floor_id==4 else [109,110]))
		await shot("v8wild"+str(floor_id))
		g.enemy.hp=1
		g.choice=6
		key(KEY_SPACE)
		clear_text()
		g.story.quiet=true
		assert(g.units.size()==floor_id-2)
	if g.port.progress(g,2)<2:
		g.encounter(110,4)
		g.enemy.hp=1
		g.choice=6
		key(KEY_SPACE)
		clear_text()
	visit(24,14)
	assert(g.realm.room==3)
	visit(19,7)
	var earned=g.coins
	visit(9,9)
	visit(9,9)
	assert(g.coins==earned+75 and g.port.survey==1023)
	g.free()
	boot()
	assert(g.port.survey==1023 and g.realm.room==10 and g.units.size()>=3)
	for i in range(108,111):
		g.realm.room=5
		g.encounter(i,7)
		assert(g.db.evolved(g.enemy))
		await shot("v8evo"+str(i))
		g.choice=7
		key(KEY_SPACE)
	g.realm.room=5
	g.pos=Vector2i(2,2)
	g.encounter(110,5)
	for u in g.party():u.hp=1
	g.enemy.hp=9999
	for j in 12:
		if g.mode!="battle":break
		g.choice=g.lead().moves.find(g.Combat.ai(g.db,g.lead(),g.enemy))
		key(KEY_SPACE)
	assert(g.mode!="battle")
	assert(g.zone==0 and g.pos==Vector2i(10,9) and g.realm.room==0)
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS CAVE")
	quit()
