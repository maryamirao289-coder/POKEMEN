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
	boot()
	key(KEY_SPACE)
	clear_text()
	g.story.quiet=true
	g.save_game()
	var old=g.Saves.parse(file)
	old.realm.erase("harbor")
	old.realm.erase("survey")
	old.pos=[4,8]
	var temp=FileAccess.open(file,FileAccess.WRITE)
	temp.store_string(JSON.stringify(old))
	temp.close()
	g.free()
	boot()
	assert(g.pos==Vector2i(4,8) and not g.blocked(g.pos) and g.port.flags==0)
	g.pos=Vector2i(10,9)
	var p=g.port
	p.index[0]=0
	g.story.quiet=true
	p.tick(g,4)
	for i in 4:assert(p.index[i]==1)
	p.tick(g,0.35)
	walk_to(5,12)
	await shot("v7village")
	key(KEY_E)
	assert(g.realm.room==3)
	p.tick(g,4)
	for i in range(4,8):assert(p.index[i]==1)
	p.tick(g,0.35)
	walk_to(14,9)
	await shot("v7town")
	visit(6,7)
	assert(g.realm.room==9)
	visit(14,8)
	visit(9,9)
	visit(20,9)
	visit(14,13)
	visit(19,7)
	assert(g.realm.room==10)
	visit(14,8)
	visit(9,9)
	visit(20,9)
	visit(14,13)
	visit(2,7)
	assert(g.realm.room==6)
	walk_to(14,10)
	await shot("v7garden")
	visit(14,5)
	visit(14,5)
	assert(g.bag[0]==8)
	visit(14,13)
	visit(24,14)
	assert(g.realm.room==3)
	key(KEY_T)
	visit(24,14)
	assert(g.realm.room==7)
	walk_to(14,9)
	await shot("v7tide")
	visit(14,5)
	visit(14,13)
	visit(25,5)
	assert(g.realm.room==4)
	visit(12,2)
	walk_to(15,8)
	await shot("v7cave")
	visit(20,14)
	visit(26,2)
	assert(g.realm.room==5)
	visit(26,2)
	assert(not p.has(8))
	visit(17,6)
	assert(g.realm.room==5)
	visit(12,12)
	assert(p.count_lights()==3)
	g.free()
	boot()
	p=g.port
	assert(g.realm.room==5 and p.count_lights()==3 and g.pos==Vector2i(12,12))
	visit(17,6)
	assert(g.realm.room==8)
	walk_to(14,8)
	await shot("v7vault")
	visit(14,5)
	visit(14,13)
	visit(26,2)
	assert(p.has(8))
	visit(2,2)
	visit(14,14)
	assert(g.realm.room==3)
	visit(14,15)
	visit(14,15)
	assert(g.coins==220 and g.bag[5]==1 and p.flags==255)
	walk_to(14,11)
	await shot("v7night")
	visit(14,2)
	assert(g.realm.room==0)
	g.free()
	boot()
	assert(g.port.flags==255)
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.25).timeout
	print("PASS HARBOR")
	quit()
