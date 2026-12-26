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

func finish():
	for tick in 1000:
		if g.mode=="dialog":
			tap(g.Layout.DIALOG_NEXT)
			continue
		assert(g.mode=="map",g.mode)
		if not g.ui.busy and not g.guide.waiting:return
		g.delay=0
		g._process(0.17)
	assert(false,"Route did not finish")

func select_cell(code,icon):
	await paint()
	var tile=g.guide.point(g,g.zone,code)
	var hit=locate(tile,icon)
	assert(hit.get_center().y>=48 and hit.get_center().y<244,str([code,hit]))
	tap(hit)
	finish()
	assert(not g.save_error)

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
	g.free()
	await create_timer(0.2).timeout
	print("PASS POINTER ",taps," rendered controls and conversations, road signs, locked station, train, report, manual save, rollback, return")
	quit()
