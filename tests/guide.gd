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
	g.story.quiet=false
	g.db.d.zones[0].rate=100
	g.db.d.exploration[0].fog=0
	click(402,85)
	for i in 30:
		g.delay=0
		g._process(0.01)
		if g.mode=="battle":break
	assert(g.mode=="battle" and g.guide.waiting)
	g.choice=7
	key(KEY_ENTER)
	g.story.quiet=true
	trip()
	assert(g.pos==Vector2i(7,12))
	g.story.quiet=false
	g.guide.start(g,[2,[14,13]])
	g.encounter(2,1)
	g._process(0.01)
	assert(g.guide.waiting)
	g.enemy.hp=1
	g.choice=6
	key(KEY_ENTER)
	clear_text()
	g.story.quiet=true
	trip()
	assert(g.zone==2)
	g.guide.start(g,[0,[10,10]])
	g.story.talk(g,"路人",["你好"])
	g._process(0.01)
	trip()
	assert(g.zone==0 and g.pos==Vector2i(10,10))
	click(180,36)
	assert(g.mode=="tracking")
	await shot("journal12")
	click(110,213)
	assert(not g.ui.busy)
	g.badges=2
	key(KEY_G)
	click(401,22)
	assert(g.guide.zoom>100)
	key(KEY_RIGHT)
	assert(g.guide.pan.x<0)
	click(280,20)
	assert(g.guide.zoom==100)
	await shot("atlas12")
	click(390,60)
	trip()
	assert(g.zone==12)
	for j in g.guide.stages.size():
		assert(g.guide.stages[j]==0)
		click(180,36)
		click(90,105+j*20)
		if j==0:
			g.ui.transition=0
			await shot("guide12")
		trip()
		assert(g.guide.stages[j]==3)
		if j==0:
			assert(g.guide.receipt.has(3))
			await shot("prize12")
	var balance=g.coins
	g.guide.record(g)
	assert(balance==g.coins)
	g.guide.track(g,1)
	trip()
	assert(g.guide.next(g,1).is_empty())
	key(KEY_G)
	click(300,213)
	trip()
	assert(g.realm.room==12)
	g.story.finished=true
	for j in [2,0]:
		g.guide.track(g,j)
		trip()
		assert(g.guide.next(g,j).is_empty())
	g.save_game()
	g.free()
	boot()
	assert(g.guide.stages==[3,3,3,3,3,3])
	var old=g.Saves.parse(file)
	old.realm.trails.resize(4)
	old.realm.track=0
	var out=FileAccess.open(file,FileAccess.WRITE)
	out.store_string(JSON.stringify(old))
	out.close()
	assert(g.Saves.read(g,file).realm.trails==[3,3,3,3,0,0])
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.4).timeout
	print("PASS GUIDE")
	quit()
