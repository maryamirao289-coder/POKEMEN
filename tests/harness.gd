extends SceneTree
var g
var file
const QA_DIR="res://tests/.runs"
func _initialize():
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	var dir=ProjectSettings.globalize_path(QA_DIR)
	if DirAccess.make_dir_recursive_absolute(dir)!=OK:
		printerr("Cannot create isolated test saves: ",dir)
		quit(1)
		return
	file=QA_DIR+"/%s-%d-%d.json"%[get_script().resource_path.get_file().get_basename(),OS.get_process_id(),Time.get_ticks_usec()]
	go.call_deferred()
func go():
	assert(false,"Override go in a test")
func _finalize():
	if not file:return
	var base=ProjectSettings.globalize_path(file)
	for tail in ["",".legacy",".slot1",".slot2",".slot3",".checkpoint1",".checkpoint2",".checkpoint3"]:
		for ext in ["",".tmp",".bak",".bak.tmp"]:
			if FileAccess.file_exists(base+tail+ext):
				DirAccess.remove_absolute(base+tail+ext)
func boot():
	g=load("res://Main.tscn").instantiate()
	g.path=file
	root.add_child(g)
	# Tests dispatch their own events. Never let desktop input steer a fixture.
	g.set_process_input(false)
func shot(name):
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().is_empty():return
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
