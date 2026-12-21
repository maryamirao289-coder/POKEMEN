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
func finish_path():
	for i in 100:
		if not g.ui.busy:break
		g.delay=0
		g._process(0.01)
	assert(not g.ui.busy)
func go():
	boot()
	g.ui.title(g)
	await shot("title10")
	click(332,198)
	assert(g.mode=="options")
	click(320,120)
	assert(not g.ui.effects)
	key(KEY_ESCAPE)
	click(332,120)
	click(104,125)
	clear_text()
	assert(g.mode=="map")
	var uid=g.lead().uid
	g.ui.title(g)
	click(340,123)
	assert(g.ui.confirm and g.units.size()==1)
	key(KEY_ESCAPE)
	click(340,90)
	assert(g.mode=="map" and g.lead().uid==uid)
	g.story.quiet=true
	g.ui.camera=Vector2(72,-14)
	await shot("bay10")
	var pt=g.port.feet(0)+g.ui.camera
	click(pt.x,pt.y-12)
	finish_path()
	assert(g.mode=="dialog" and g.realm.delivered==1)
	clear_text()
	g.ui.camera=Vector2(240,145)-Vector2(g.pos*16)-Vector2(8,15)
	pt=g.ui.camera+Vector2(104,94)
	click(pt.x,pt.y)
	finish_path()
	assert(g.realm.room==1)
	g.ui.camera=Vector2.ZERO
	click(248,213)
	finish_path()
	assert(g.realm.room==0)
	click(89,252)
	assert(g.mode=="bag")
	await shot("bag10")
	key(KEY_ESCAPE)
	click(148,252)
	click(242,98)
	assert(g.ui.evolved)
	await shot("dex10")
	key(KEY_ESCAPE)
	key(KEY_M)
	await shot("travel10")
	key(KEY_ESCAPE)
	g.travel(0)
	g.ui.camera=Vector2(72,-14)
	click(160,197)
	finish_path()
	assert(g.realm.room==3)
	g.ui.camera=Vector2.ZERO
	click(104,93)
	finish_path()
	assert(g.realm.room==9)
	g.travel(0)
	g.story.quiet=false
	g.story.quiet=true
	g.ui.camera=Vector2(72,-14)
	click(40,131)
	finish_path()
	assert(g.zone==2)
	g.travel(0)
	g.pos=Vector2i(26,10)
	g.ui.camera=Vector2(240,145)-Vector2(g.pos*16)-Vector2(8,15)
	click(390,150)
	finish_path()
	assert(g.zone==0 and g.pos.x==29)
	g.story.quiet=false
	g.db.d.zones[0].rate=0
	g.db.d.exploration[0].rain=0
	g.pos=Vector2i(7,12)
	for i in 40:
		g.World.walk(g,Vector2i.LEFT if i%2==0 else Vector2i.RIGHT)
		assert(g.mode=="map")
	g.db.d.zones[0].rate=100
	g.db.d.exploration[0].fog=0
	g.World.walk(g,Vector2i.LEFT)
	assert(g.mode=="battle")
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS INTERFACE")
	quit()
