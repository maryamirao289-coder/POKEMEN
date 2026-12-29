extends "res://tests/harness.gd"
func finish_path():
	for i in 100:
		if not g.ui.busy:break
		g.delay=0
		g._process(0.01)
	assert(not g.ui.busy)
func go():
	boot()
	var base=Vector2i(480,270)
	var frame=Vector2i(16,39)
	assert(g.ui.fitted_size(base,base*3,Vector2i(1366,728),frame)==base*2)
	assert(g.ui.fitted_size(base,base*3,Vector2i(1920,1040),frame)==base*3)
	assert(g.ui.fitted_size(base,base*3,Vector2i(1600,840),frame)==base*2)
	assert(g.ui.fitted_size(base,base*3,Vector2i(960,540),frame)==base)
	assert(g.ui.fitted_size(base,base*3,Vector2i.ZERO,frame)==base*3)
	assert(g.ui.fitted_size(base,Vector2i(1000,800),Vector2i(1920,1040),frame)==Vector2i(1000,800))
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
	assert(g.db.dex[g.choice].advanced)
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
