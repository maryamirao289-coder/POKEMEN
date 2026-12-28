extends "res://tests/tour.gd"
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
	seed(20261228)
	boot()
	g.set_process(false)
	g.ui.effects=false
	var args=OS.get_cmdline_user_args()
	snaps=args[1] if args.size()>1 else "-" if not args else ""
	g.ui.title(g)
	await screen("title20")
	key(KEY_ENTER)
	assert(g.mode=="pick")
	key(KEY_ENTER)
	clear_text()
	assert(g.mode=="map")
	party()
	g.badges=2
	g.guide.tracked=g.db.tour.task
	g.realm.minutes=730
	g.zone=4
	var entry=Vector2i(g.db.tour.entry_x,g.db.tour.entry_y)
	g.pos=g.post.arrive(g,4,"P")
	assert(g.pos.x>0 and not g.blocked(g.pos))
	await screen("embark")
	find(entry)
	route()
	assert(g.zone==46 and g.mode=="map",context())
	g.guide.start(g,[46,"N"])
	route()
	await screen("north")
	key(KEY_G)
	assert(g.guide.tour_page)
	await screen("northmap")
	key(KEY_PLUS)
	key(KEY_PLUS)
	await screen("northzoom")
	key(KEY_HOME)
	key(KEY_L)
	await screen("program")
	tap(g.Layout.river_action(0))
	route("score_desk")
	assert(g.mode=="score_desk" and not g.tour.desk.custom,context())
	var d=g.tour.desk
	await screen("rehearsal")
	tap(d.arrow(0,1))
	assert(d.matches())
	tap(d.button(0))
	g._process(0.4)
	await screen("concert")
	tap(d.button(4))
	route()
	assert(g.tour.open(0))
	g.guide.receipt.clear()
	key(KEY_L)
	tap(g.Layout.river_action(1))
	route("score_desk")
	assert(d.custom and g.realm.room==46)
	tap(d.button(1))
	tap(d.cell(2,2))
	tap(d.cell(2,6))
	await screen("compose")
	tap(d.button(4))
	assert(g.mode=="map" and g.tour.songs[0].count(".")<d.width*3)
	key(KEY_O)
	await screen("album20")
	tap(g.Layout.stamp(29))
	assert(g.museum.page==29)
	await screen("lastseal")
	key(KEY_ESCAPE)
	open_tour()
	g.realm.room=0
	for i in 6:
		g.zone=g.db.tour.origin+i
		g.pos=g.post.arrive(g,g.zone,"H")
		g.moving=false
		g.timer=0
		g.realm.minutes=750 if i!=5 else 1190
		assert(not g.blocked(g.pos))
		await screen("port%d"%i)
		for code in "XNQTWIKHOBabc":
			var tile=g.guide.point(g,g.zone,code)
			assert(g.ui.signs.any(func(a):return a[1]==tile),str([g.zone,code,tile]))
		g.guide.start(g,[g.zone,"I"])
		route()
		assert(g.realm.room==g.zone,context())
		await screen("hall%d"%i)
		g.realm.room=0
	key(KEY_L)
	tap(g.Layout.river_action(0))
	route("concert_prompt")
	assert(g.mode=="concert_prompt" and g.tour.ask_mode=="repeat")
	await screen("encore")
	tap(g.tour.RIGHT)
	assert(g.mode=="score_desk" and d.piece==11)
	key(KEY_F)
	await screen("finale")
	key(KEY_ESCAPE)
	key(KEY_V)
	assert(g.mode=="tracking")
	key(KEY_HOME)
	for i in 6:key(KEY_TAB)
	assert(g.choice==g.db.tour.task)
	await screen("tourtask")
	key(KEY_ENTER)
	route("concert_prompt")
	assert(g.tour.ask_mode=="ending" and g.mode=="concert_prompt")
	await screen("curtain")
	tap(g.tour.LEFT)
	route()
	assert(g.tour.ending==1)
	key(KEY_G)
	click(285,212)
	assert(g.mode=="dex" and g.panels.order.size()==96,context())
	g.panels.move_to(g,881)
	await screen("polar")
	key(KEY_R)
	assert(g.panels.pending=="folio")
	tap(g.Layout.folio_book(13))
	assert(g.panels.folio.volume==13)
	await screen("dragonbook")
	g.audio.shutdown()
	g.free()
	await drain_audio()
	print("PASS TOUR UI north coast, clickable ferry, score, 6 region scenes and interiors, last seal, #882, 14th manual, both prompt types")
	quit()
