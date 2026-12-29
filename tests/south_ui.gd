extends "res://tests/south.gd"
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

func returning():
	# Leave the route and encounter state alone after this render pass.
	var prior=[g.zone,g.pos,g.face,g.guide.tracked,g.realm.minutes,g.t,g.timer,g.moving,g.realm.day,g.units[0],g.active]
	g.guide.receipt.clear()
	g.active=0
	var stops=[Vector2i(8,8),Vector2i(13,8),Vector2i(11,9),Vector2i(17,8),Vector2i(9,9),Vector2i(11,9),Vector2i(10,10),Vector2i(13,9)]
	for i in g.db.d.slopes.size():
		var v=g.db.d.slopes[i]
		g.zone=v.zone
		g.pos=stops[i]
		assert(not g.blocked(g.pos),context())
		g.face=Vector2i.DOWN
		g.moving=false
		g.timer=0
		g.guide.tracked=g.db.monsoon.task+1+i
		g.t=0.16
		g.realm.minutes=740 if i in [0,1,4,5,7] else 1210
		for d in range(1,10):
			g.realm.day=d
			if g.realm.weather(g.zone) in ["晴","风"]:break
		g.units[0]=g.db.create(v.family+1,mini(29,g.db.d.regions[v.zone].rank+2),prior[9].uid)
		await screen("return%d"%i)
	g.zone=prior[0]
	g.pos=prior[1]
	g.face=prior[2]
	g.guide.tracked=prior[3]
	g.realm.minutes=prior[4]
	g.t=prior[5]
	g.timer=prior[6]
	g.moving=prior[7]
	g.realm.day=prior[8]
	g.units[0]=prior[9]
	g.active=prior[10]

func go():
	assert(DisplayServer.get_name()!="headless")
	seed(2280301)
	boot()
	g.set_process(false)
	g.ui.effects=false
	var args=OS.get_cmdline_user_args()
	snaps=args[1] if args.size()>1 else "-" if not args else ""
	g.ui.title(g)
	await screen("title23")
	key(KEY_ENTER)
	assert(g.mode=="pick")
	key(KEY_ENTER)
	clear_text()
	assert(g.mode=="map")
	party()
	g.badges=2
	g.guide.tracked=g.db.monsoon.task
	g.realm.minutes=720
	g.zone=g.db.monsoon.entry
	var entry=Vector2i(g.db.monsoon.entry_x,g.db.monsoon.entry_y)
	g.pos=g.post.arrive(g,g.zone,"J")
	assert(g.pos.x>0 and not g.blocked(g.pos))
	await screen("raft")
	find(entry)
	route()
	assert(g.zone==52 and g.mode=="map",context())
	g.guide.start(g,[52,"N"])
	route()
	await screen("grove")
	key(KEY_G)
	assert(g.guide.south_page)
	await screen("pass")
	key(KEY_PLUS)
	key(KEY_PLUS)
	await screen("zoom")
	key(KEY_HOME)
	key(KEY_L)
	assert(g.choice==g.guide.SOUTH_LOG)
	await screen("journal")
	tap(g.Layout.SOUTH_TRAIL)
	assert(g.mode=="journal" and "接通" in g.note)
	tap(g.Layout.river_action(0))
	route("loom")
	assert(g.mode=="loom" and g.monsoon.loom.piece==0,context())
	await screen("begin")
	paused_once=true
	key(KEY_F)
	await screen("hint")
	connect_lines()
	route()
	assert(g.monsoon.open(0),context())
	g.guide.receipt.clear()
	key(KEY_L)
	await screen("migration")
	tap(g.Layout.SOUTH_TRAIL)
	assert(g.mode=="dex" and g.db.dex[g.choice].family==g.db.d.migration[int(g.realm.night())].species,context())
	key(KEY_ESCAPE)
	key(KEY_L)
	tap(g.Layout.river_action(1))
	route("loom")
	var board=g.monsoon.loom
	assert(board.piece==8 and g.realm.room==52,context())
	key(KEY_F)
	tap(board.cell(board.preview.x,board.preview.y))
	key(KEY_F)
	await screen("weaving")
	assert(board.moves[0].length()==1,context())
	key(KEY_ESCAPE)
	assert(g.mode=="map")
	key(KEY_O)
	await screen("album23")
	key(KEY_ESCAPE)
	open_south()
	g.realm.room=0
	for i in g.db.d.slopes.size():
		g.zone=g.db.monsoon.origin+i
		g.pos=g.post.arrive(g,g.zone,"H")
		g.moving=false
		g.timer=0
		g.realm.minutes=740 if i not in [1,6] else 1190
		assert(not g.blocked(g.pos))
		await screen("field%d"%i)
		for code in "XNQTWIKHOBabc":
			var tile=g.guide.point(g,g.zone,code)
			assert(g.ui.signs.any(func(a):return a[1]==tile),str([g.zone,code,tile]))
		g.guide.start(g,[g.zone,"I"])
		route()
		assert(g.realm.room==g.zone,context())
		await screen("room%d"%i)
		var bounds=Rect2(Vector2(g.pos)*16-Vector2(3,14),Vector2(22,32))
		for width in [145,220,362,458]:
			var area=g.canvas.hud.message_area(width,true)
			assert(not area.intersects(bounds) and not area.intersects(g.Layout.radar(g)))
		g.realm.room=0
	key(KEY_L)
	tap(g.Layout.river_action(1))
	route("loom")
	assert(g.mode=="loom" and board.piece==15,context())
	for j in 17:
		key(KEY_F)
		tap(board.cell(board.preview.x,board.preview.y))
	key(KEY_F)
	await screen("last")
	key(KEY_ESCAPE)
	key(KEY_V)
	assert(g.mode=="tracking")
	key(KEY_HOME)
	for i in 7:key(KEY_TAB)
	assert(g.choice==g.db.monsoon.task)
	await screen("tasks")
	key(KEY_ENTER)
	route("rain_prompt")
	assert(g.monsoon.pending=="ending" and g.mode=="rain_prompt",context())
	await screen("choice")
	tap(g.monsoon.RIGHT)
	route()
	assert(g.monsoon.ending==2)
	await returning()
	own_south()
	g.units[0]=g.db.create(606,29,g.units[0].uid)
	g.units[0].moves=g.db.suggested(g.units[0])
	g.active=0
	g.realm.minutes=700
	var family=g.db.d.spirits.back().id
	g.menu("dex")
	g.panels.move_to(g,g.db.form_start[family]-1)
	await screen("dex")
	tap(g.panels.album.OPEN)
	var grid=g.panels.album
	tap(grid.category(grid.REGIONS.find("南麓")))
	assert(grid.entries.size()==64 and grid.selected()==family)
	await screen("album-summit")
	key(KEY_HOME)
	await screen("album-valley")
	tap(grid.affinity(grid.types.find("草")))
	tap(grid.group(1))
	await screen("album-grass")
	key(KEY_ESCAPE)
	assert(g.db.dex[g.choice].family==family)
	key(KEY_R)
	assert(g.panels.pending=="folio")
	tap(g.Layout.folio_book(15))
	assert(g.panels.folio.volume==15)
	await screen("folio")
	key(KEY_G)
	route("rain_prompt")
	assert(g.mode=="rain_prompt" and g.monsoon.pending=="watch",context())
	await screen("watch")
	var before=g.units.duplicate(true)
	for id in [192,193,194,195,203,204,206,208,210,211]:g.bag[id]=1
	tap(g.Layout.RAIN_PREPARE)
	assert(g.prep.visible and g.prep.kind=="收服" and g.prep.target.id==family)
	await screen("plan")
	tap(g.Layout.PREP_REFIT)
	assert(g.prep.refit.visible)
	await screen("refit")
	key(KEY_H)
	await screen("trinkets")
	key(KEY_K)
	key(KEY_R)
	await screen("recommend")
	tap(g.prep.refit.COUNTER)
	var weather=g.prep.refit.plan.sky
	assert(weather==g.db.d.slopes[7].condition and g.prep.refit.confirm)
	await screen("counter")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	assert(not g.prep.visible and g.units==before and g.mode=="rain_prompt" and g.monsoon.pending=="watch")
	tap(g.monsoon.LEFT)
	route("battle")
	assert(g.mode=="battle" and g.enemy.id==family and g.enemy.sky==weather,context())
	await screen("rare")
	key(KEY_X)
	route()
	assert(g.mode=="map" and not g.monsoon.bonded(g,7))
	g.audio.shutdown()
	g.free()
	await drain_audio()
	print("PASS SOUTH UI raft, map and zoom, journal, outdoor and indoor boards, eight slopes and halls, two prompts, last manual and rare visitor")
	quit()
