extends "res://tests/sand.gd"
var snaps=""

func screen(name):
	g.ui.transition=0
	g.canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	if snaps=="-" or (snaps!="" and name not in snaps.split(",")):return
	await shot(name)

func find(tile):
	for a in g.ui.signs:
		var pt=a[0].get_center()
		if a[1]==tile and pt.y>49 and pt.y<242 and not g.Layout.radar(g).has_point(pt):
			click(pt.x,pt.y)
			assert(g.ui.target==tile and g.ui.interact,context())
			return
	assert(false,str([tile,g.ui.camera,g.ui.signs]))

func go():
	assert(DisplayServer.get_name()!="headless")
	seed(20261227)
	boot()
	g.set_process(false)
	g.ui.effects=false
	var args=OS.get_cmdline_user_args()
	snaps=args[1] if args.size()>1 else "-" if not args else ""
	key(KEY_ENTER)
	clear_text()
	g.badges=2
	party()
	g.guide.tracked=g.db.sand.task
	g.realm.minutes=730
	g.zone=3
	g.pos=Vector2i(20,5)
	var entry=Vector2i(g.db.sand.entry_x,g.db.sand.entry_y)
	assert(not g.blocked(g.pos))
	await screen("camel")
	find(entry)
	route()
	assert(g.zone==38 and g.mode=="map",context())
	g.guide.start(g,[38,"N"])
	route()
	await screen("desert")
	key(KEY_G)
	await screen("sandmap")
	key(KEY_PLUS)
	key(KEY_PLUS)
	await screen("sandzoom")
	key(KEY_HOME)
	key(KEY_L)
	await screen("sandbook")
	key(KEY_E)
	route("dig")
	assert(g.mode=="dig",context())
	var d=g.sand.excavation
	var origin=d.origin
	click(origin.x+3,origin.y+2)
	assert(d.board[0]=="#")
	tap(d.UNDO)
	tap(d.MARK)
	click(origin.x+5,origin.y+6)
	assert(d.board[0]=="x")
	for i in 11:tap(d.HINT)
	await screen("dig")
	tap(d.HINT)
	resumed=true
	route()
	assert(g.sand.open(0))
	g.guide.receipt.clear()
	g.realm.minutes=710
	g.guide.track(g,g.db.sand.task+1)
	route("sand_prompt")
	assert(g.sand.ask=="wait" and g.mode=="sand_prompt")
	await screen("fossilwait")
	tap(g.sand.LEFT)
	route("revive")
	assert(g.realm.room==38 and g.mode=="revive",context())
	g.t+=2.4
	await screen("revive")
	tap(g.sand.REVEAL)
	route()
	g.guide.receipt.clear()
	await screen("lab")
	key(KEY_O)
	await screen("album19")
	key(KEY_ESCAPE)
	key(KEY_G)
	click(285,212)
	assert(g.mode=="dex" and g.panels.order.size()==144)
	g.panels.move_to(g,785)
	await screen("ancient")
	key(KEY_R)
	await screen("ancientbook")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	open_sand()
	g.realm.room=0
	g.guide.tracked=g.db.sand.task
	for i in 8:
		g.zone=g.db.sand.origin+i
		g.pos=g.post.arrive(g,g.zone,"H")
		g.moving=false
		g.timer=0
		g.realm.minutes=750 if i!=7 else 1190
		assert(not g.blocked(g.pos))
		await screen("ruin%d"%i)
		g.guide.start(g,[g.zone,"I"])
		route()
		assert(g.realm.room==g.zone,context())
		await screen("study%d"%i)
		g.realm.room=0
	key(KEY_L)
	await screen("sandledger")
	tap(g.Layout.river_action(0))
	route("sand_prompt")
	await screen("deeper")
	tap(g.sand.RIGHT)
	assert(g.mode=="dig" and g.sand.excavation.id==15)
	for i in 39:key(KEY_F)
	await screen("deep")
	key(KEY_ESCAPE)
	key(KEY_V)
	key(KEY_HOME)
	for i in 6:
		await screen("travel%d"%i)
		key(KEY_TAB)
	key(KEY_ESCAPE)
	g.guide.track(g,g.db.sand.task)
	route("sand_prompt")
	assert(g.sand.ask=="ending" and g.mode=="sand_prompt")
	await screen("promise")
	tap(g.sand.LEFT)
	route()
	assert(g.sand.ending==1 and not g.save_error)
	key(KEY_L)
	key(KEY_K)
	route("dialog")
	assert(g.db.d.echoes[0].bell in g.story.lines)
	route()
	await screen("well")
	g.free()
	await create_timer(0.45).timeout
	print("PASS SAND-UI 8 landscapes & labs, 6 tracking pages, map, excavation, archive, recovery, first ending")
	quit()
