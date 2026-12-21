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
func click(x,y):
	var e=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g.delay=0
	g._input(e)
func go():
	boot()
	key(KEY_SPACE)
	clear_text()
	g.save_game()
	var legacy=g.Saves.parse(file)
	legacy.bag.resize(8)
	legacy.realm.erase("sea")
	var tmp=FileAccess.open(file,FileAccess.WRITE)
	tmp.store_string(JSON.stringify(legacy))
	tmp.close()
	g.free()
	boot()
	assert(g.bag.size()==10 and g.sea.flags==0)
	key(KEY_B)
	g.choice=9
	click(212,205)
	g.lead().hp=1
	click(386,206)
	assert(g.lead().hp==26 and g.bag[9]==0)
	g.choice=8
	click(210,202)
	assert(g.bag[8]==1)
	key(KEY_ESCAPE)
	g.port.go(g,3,14,10)
	visit(17,12)
	assert(g.realm.room==11)
	walk_to(14,9)
	await shot("ocean9")
	for i in 2:
		visit(4 if i==0 else 25,8)
		assert(g.realm.room==12+i)
		walk_to(14,9)
		await shot("island"+str(i))
		visit(14,4)
		visit(22,8)
		visit(6,8)
		assert(g.mode=="cast")
		click(312 if i==0 else 110,210)
		assert(g.mode=="fish")
		g.t=g.sea.until+0.1
		await shot("fish9")
		click(232,184)
		assert(g.mode=="battle" and g.enemy.id==111+i)
		await shot("marine"+str(i))
		g.enemy.hp=1
		click(288,249)
		clear_text()
		assert(g.units.size()==2+i)
		visit(14,14)
		assert(g.realm.room==11)
	visit(14,14)
	assert(g.realm.room==3)
	assert(g.sea.flags==15)
	g.story.finished=true
	for i in 3:visit(17,12)
	assert(g.sea.flags==127)
	key(KEY_F6)
	click(67,223)
	click(222,230)
	await shot("slots9")
	var n=g.coins
	g.coins=0
	key(KEY_F9)
	key(KEY_ENTER)
	assert(g.coins==n and g.realm.room==3)
	key(KEY_F6)
	key(KEY_DELETE)
	key(KEY_ESCAPE)
	assert(FileAccess.file_exists(file+".slot1"))
	key(KEY_DELETE)
	key(KEY_ENTER)
	assert(not FileAccess.file_exists(file+".slot1"))
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS OCEAN")
	quit()
