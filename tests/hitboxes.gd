extends "res://tests/harness.gd"
# Test the clickable area emitted by the actual camera and canvas.
var checked=0
var missed=[]
var radar_count=0
var wrong_tile=[]

func examine(id,spawn):
	g.zone=-id if id<=-g.db.mail.origin else maxi(id,0)
	g.realm.room=maxi(0,-id)
	g.pos=spawn
	g.moving=false
	g.ui.cancel()
	g.canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	for sign in g.ui.signs:
		var point=sign[0].get_center()
		if point.x<0 or point.x>=480 or point.y<48 or point.y>=244:continue
		if g.Layout.radar(g).has_point(point):continue
		g.ui.plan(g,point)
		var p=sign[1]
		if not Rect2i(0,0,30,17).has_point(p):
			if not g.ui.busy or g.ui.exit_dir==Vector2i.ZERO or g.ui.target+g.ui.exit_dir!=p:
				missed.append([id,p,point,g.ui.target,g.ui.exit_dir])
		elif not g.ui.busy or not g.ui.interact or g.ui.target!=p:
			missed.append([id,p,point,g.ui.busy,g.ui.target,g.ui.interact,g.note])
		checked+=1
		g.ui.cancel()
	for y in 17:
		for x in 30:
			var tile=Vector2i(x,y)
			if g.blocked(tile):continue
			g.ui.plan(g,g.ui.camera+Vector2(tile*16)+Vector2(8,10),true)
			radar_count+=1
			if not g.ui.busy or g.ui.target!=tile:
				wrong_tile.append([id,tile,g.ui.target])
			g.ui.cancel()

func go():
	assert(DisplayServer.get_name()!="headless","Requires a renderer")
	boot()
	g.set_process(false)
	g.ui.effects=false
	key(KEY_ENTER)
	clear_text()
	g.story.quiet=true
	g.badges=2
	for i in 14:await examine(i,Vector2i(14,13) if i>=2 else Vector2i(10,10))
	var points=[[15,12],[15,12],[14,3],[14,14],[2,2],[14,13],[14,13],[14,13],[14,11],[14,11],[14,13],[14,12],[14,12]]
	for i in points.size():await examine(-i-1,Vector2i(points[i][0],points[i][1]))
	for i in range(g.db.mail.origin,g.db.d.zones.size()):
		if i>=g.db.rail.origin and i<g.db.river.origin:
			g.rail.stops=i-g.db.rail.origin
			g.rail.stage=1
		await examine(i,g.post.arrive(g,i,"X"))
		if i<g.db.rail.origin:await examine(-i,g.post.arrive(g,-i,"X"))
	open_river()
	g.rail.stops=g.db.d.railstops.size()
	g.rail.stage=0
	for hall in g.db.d.exhibits:
		await examine(hall.zone,g.post.arrive(g,hall.zone,"I"))
		await examine(-hall.zone,g.post.arrive(g,-hall.zone,"X"))
	for row in g.db.d.fishways:
		await examine(row.zone,g.post.arrive(g,row.zone,"X"))
		await examine(row.zone,g.guide.point(g,row.zone,"F")+Vector2i.UP)
	g.free()
	await create_timer(0.2).timeout
	print("Targets ",checked," missed ",missed.size()," ",missed.slice(0,25))
	print("Radar ",radar_count," offset ",wrong_tile.size()," ",wrong_tile.slice(0,40))
	assert(missed.is_empty() and wrong_tile.is_empty())
	print("PASS HITBOXES")
	quit()
