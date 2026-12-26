extends "res://tests/harness.gd"
# Windowed test. Redraw before reading the hit areas, including the camera offset.
var taps=0

func paint():
	g.ui.transition=0
	g.canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw

func tap(rect):
	var at=rect.get_center()
	click(at.x,at.y)
	taps+=1

func locate(point,icon):
	for sign in g.ui.signs:
		if sign[1]!=point:continue
		if icon==(sign[0].size.x==19):return sign[0]
	assert(false,str(["missing click target",g.zone,point,g.ui.signs]))
	return Rect2()

func finish(until="map"):
	for tick in 1000:
		if g.mode==until and until!="map":return
		if g.mode=="dialog":
			tap(g.Layout.DIALOG_NEXT)
			continue
		assert(g.mode=="map",g.mode)
		if not g.ui.busy and not g.guide.waiting:return
		g.delay=0
		g._process(0.17)
	assert(false,"Route did not finish")

func select_cell(code,icon,until="map"):
	await paint()
	var tile=g.guide.point(g,g.guide.node(g),code)
	var hit=locate(tile,icon)
	assert(hit.get_center().y>=48 and hit.get_center().y<244,str([code,hit]))
	tap(hit)
	finish(until)
	assert(not g.save_error and g.mode==until,str([g.pos,g.zone,code,until,g.mode,g.note]))

func to_river():
	# No direct teleport. Switch atlas sheets and click the lake shortcut,
	# board the boat, then use the sprites the camera actually presented.
	var l=g.Layout
	var cfg=g.db.river
	tap(l.HUD_ATLAS)
	tap(l.ATLAS_RIVER)
	assert(g.mode=="atlas" and g.guide.river_page)
	await paint()
	tap(Rect2(11,202,110,22))
	finish()
	assert(g.zone==cfg.entry)
	await select_cell("F",false)
	assert(g.zone==cfg.origin)
	await select_cell("N",true)
	assert(g.river.met==1)
	await select_cell("I",false)
	assert(g.realm.room==cfg.origin)
	await select_cell("J",false)
	await select_cell("W",false)
	await select_cell("G",false,"identify")
	var idx=cfg.origin-g.db.rail.origin
	var entry=g.db.d.exhibits[idx]
	var solution=g.museum.options.find(entry.species)
	await paint()
	tap(l.candidate((solution+1)%3))
	assert(g.mode=="identify" and g.museum.wrong!=-1)
	tap(l.candidate(solution))
	assert(g.mode=="dialog" and g.museum.done(idx))
	await paint()
	finish()
	await select_cell("U",false,"album")
	tap(l.SEAL_CLOSE)
	assert(g.mode=="map")
	await select_cell("X",false)
	assert(not g.realm.room)
	await select_cell("W",false,"fishway")
	var puzzle=g.river.pool
	for n in 12:
		if g.mode!="fishway":break
		await paint()
		tap(puzzle.HINT)
		assert(puzzle.direction!=0)
		tap(puzzle.arrow(puzzle.selected,puzzle.direction))
	finish()
	assert(g.river.open(0) and g.river.best[0]==3)
	tap(l.dock(5))
	assert(g.mode=="journal" and g.choice==g.guide.RIVER_LOG)
	await paint()
	tap(l.SEAL_LOG)
	assert(g.mode=="album" and g.museum.page==idx)
	tap(l.SEAL_CLOSE)
	assert(g.mode=="journal" and g.choice==g.guide.RIVER_LOG)
	tap(l.fishing_record(1 if g.realm.night() else 0))
	finish("cast")
	assert(g.mode=="cast")
	await paint()
	tap(l.BAIT_FREE)
	assert(g.mode=="fish")
	await paint()
	g.t=g.sea.until+0.01
	await paint()
	tap(Rect2(107,176,265,49))
	assert(g.mode=="battle" and g.enemy.id==g.sea.fish_id(g))
	tap(l.battle(7))
	assert(g.mode=="map" and g.river.fishing_count()==1)
	assert(not g.save_error and g.Saves.read(g,file).river.fishing[0])
	await select_cell("X",false)
	assert(g.zone==cfg.entry)

func go():
	assert(DisplayServer.get_name()!="headless","Run using a graphical renderer")
	boot()
	g.set_process(false)
	g.ui.effects=false
	g.ui.title(g)
	await paint()
	tap(g.Layout.title(1))
	assert(g.mode=="pick")
	await paint()
	tap(g.Layout.starter(0))
	finish()
	assert(g.mode=="map" and g.units.size()==1)
	tap(g.Layout.HUD_QUIET)
	assert(g.story.quiet)
	tap(g.Layout.HUD_ATLAS)
	tap(g.Layout.ATLAS_RAIL)
	tap(g.guide.cell(g,g.db.rail.origin))
	assert(g.mode=="atlas" and "徽章" in g.note)
	click(455,14)
	assert(g.mode=="map")
	# Use the two-badge fixture to test the actual in-world labels.
	g.badges=2
	g.travel(g.db.rail.entry)
	g.pos=Vector2i(24,12)
	await paint()
	var neighbor=g.realm.neighbor(g.zone,Vector2i.RIGHT)
	tap(locate(Vector2i(30,10),false))
	finish()
	assert(g.zone==neighbor,str([g.zone,g.pos,g.note]))
	await paint()
	tap(locate(Vector2i(-1,10),false))
	finish()
	assert(g.zone==g.db.rail.entry)
	await select_cell("R",false)
	assert(g.zone==g.db.rail.origin)
	await select_cell("Y",true)
	assert(g.zone==g.db.rail.origin and "查线" in g.note)
	await select_cell("N",true)
	assert(g.rail.stage==1)
	await select_cell("O",false)
	assert(g.rail.stage==2)
	tap(g.Layout.dock(7))
	assert(g.mode=="slots")
	click(104,226)
	click(228,226)
	assert(g.slots.rows[0].valid)
	click(425,22)
	await select_cell("Q",true)
	assert(g.rail.stage==3)
	tap(g.Layout.dock(7))
	click(235,226)
	click(228,226)
	assert(g.mode=="map" and g.rail.stage==2)
	await select_cell("Q",false)
	await select_cell("N",true)
	assert(g.rail.stops==1)
	await select_cell("Y",false)
	assert(g.zone==g.db.rail.origin+1)
	await select_cell("X",true)
	assert(g.zone==g.db.rail.origin)
	await select_cell("X",false)
	assert(g.zone==g.db.rail.entry and g.rail.stops==1 and not g.save_error)
	await to_river()
	g.free()
	await create_timer(0.2).timeout
	print("PASS POINTER ",taps," rendered controls and conversations, road signs, locked station, train, report, manual save, rollback, locks, stamp quiz, rod and return")
	quit()
