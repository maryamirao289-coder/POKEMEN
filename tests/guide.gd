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
func trip():
	for i in 600:
		if g.mode=="dialog":clear_text()
		if not g.ui.busy and not g.guide.waiting:break
		g.delay=0
		g._process(0.01)
	print(g.guide.node(g)," ",g.pos," ",g.mode," ",g.note," ",g.guide.stages)
	assert(not g.ui.busy)
func go():
	boot()
	key(KEY_SPACE)
	clear_text()
	g.story.quiet=true
	click(411,79)
	trip()
	assert(g.pos==Vector2i(10,10))
	key(KEY_N)
	assert(not g.guide.mini)
	key(KEY_N)
	click(180,36)
	assert(g.mode=="tracking")
	await shot("journal11")
	click(110,213)
	assert(not g.ui.busy)
	g.badges=2
	key(KEY_G)
	click(390,60)
	trip()
	assert(g.zone==12)
	for j in 4:
		click(180,36)
		click(90,135+j*26)
		if j==0:g.ui.transition=0;await shot("guide11")
		for k in 3:
			if k:click(80,38)
			trip()
			assert(g.guide.stages[j]==k+1)
		var balance=g.coins
		g.guide.record(g)
		assert(balance==g.coins)
	for i in 5:
		g.guide.track(g,1)
		trip()
	assert(g.guide.next(g,1).is_empty())
	g.story.finished=true
	for j in [2,0]:
		for i in 3:
			g.guide.track(g,j)
			trip()
		assert(g.guide.next(g,j).is_empty())
	g.save_game()
	g.free()
	boot()
	assert(g.guide.stages==[3,3,3,3])
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.1).timeout
	print("PASS GUIDE")
	quit()
