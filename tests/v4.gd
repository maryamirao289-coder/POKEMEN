extends SceneTree
const C=preload("res://systems/combat.gd")
var g
var file="user://qa4-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())+".json"
func _initialize():go.call_deferred()
func shot(n):
	if OS.get_cmdline_user_args().is_empty():return
	await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	im.resize(840,473)
	im.save_png(OS.get_cmdline_user_args()[0]+"/"+n+".png")
func press(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._input(e)
func start():
	g=load("res://Main.tscn").instantiate()
	g.path=file
	root.add_child(g)
func go():
	seed(2026)
	start()
	press(KEY_SPACE)
	var db=g.db
	await shot("v4map")
	for i in db.d.spirits.size():
		g.encounter(i,7)
		g.enemy.hp=1
		g.bag[2]+=1
		g.choice=6
		C.act(g)
		assert(g.units.size()==i+2)
		var u=g.units[-1]
		assert(u.id==i and u.uid==i+2)
		for link in db.pools[i]:
			if link.level<=7:
				assert(db.equip(u,1,link.move))
				assert(u.moves.size()==4)
		g.events.clear()
		g.mode="map"
	print("capture pass")
	g.menu("team")
	g.choice=36
	g.select_member()
	assert(g.lead().id==35)
	await shot("v4team")
	press(KEY_K)
	await shot("v4skills")
	press(KEY_ESCAPE)
	g.encounter(44,8)
	await shot("v4combat")
	g.choice=0
	C.act(g)
	g.leave("")
	for key in [KEY_Q,KEY_B,KEY_J,KEY_M,KEY_I]:
		press(key)
		g.choice=g.size_of()-1
		await shot("v4"+g.mode)
		press(KEY_ESCAPE)
	for id in 14:
		g.travel(id)
		assert(not g.blocked(g.pos))
		for i in 8:assert(db.roll(id).zone==id)
	g.menu("shop")
	var n=g.coins
	g.choice=4
	press(KEY_ENTER)
	press(KEY_U)
	assert(g.lead().gear==4 and g.coins==n-130)
	press(KEY_R)
	press(KEY_X)
	assert(g.coins==n-75)
	g.menu("quests")
	press(KEY_ENTER)
	n=g.coins
	press(KEY_ENTER)
	assert(g.coins==n)
	g.save_game()
	g.free()
	start()
	assert(g.units.size()==db.d.spirits.size()+1 and g.lead().id==35 and g.coins==n)
	g.free()
	var f=FileAccess.open(file,FileAccess.WRITE)
	f.store_string("bad")
	f.close()
	start()
	assert(g.units.size()==db.d.spirits.size()+1)
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	start()
	g.Saves.migrate(g,[2,[0,1,2],[40,40,40],[3,3,2],[0,0,0],1,true,false,0,10,9,0])
	assert(g.lead().id==9 and g.badges==1)
	g.free()
	for ext in ["",".bak"]:
		if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS V4")
	quit()
