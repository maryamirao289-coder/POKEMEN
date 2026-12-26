extends "res://tests/harness.gd"
var tested=0
var goals=0
var elapsed=0
var reachable=0

# Independent label-correcting shortest-path oracle over ordinary walkable
# cells. Compare weighted costs, not turn choices when several paths tie.
func costs():
	var value={g.pos:0}
	var queue=[g.pos]
	while queue:
		var p=queue.pop_front()
		for d in g.realm.DIRS:
			var q=p+d
			if not Rect2i(0,0,30,17).has_point(q) or g.blocked(q):continue
			var next_cost=value[p]+weight(q)
			if value.get(q,INF)>next_cost:
				value[q]=next_cost
				queue.append(q)
	return value

func weight(p):
	var cfg=g.db.d.guidance[0]
	return cfg.grass_cost if not g.story.quiet and g.grass(p) else cfg.road_cost

func check(target,adjacent,expected):
	var start=Time.get_ticks_usec()
	var steps=g.ui.navigator.find(g,target,adjacent)
	elapsed+=Time.get_ticks_usec()-start
	tested+=1
	if expected==INF:
		assert(steps==null)
		return
	reachable+=1
	assert(steps!=null,"missing path "+str(target))
	var p=g.pos
	var score=0
	for d in steps:
		assert(d in g.realm.DIRS)
		p+=d
		score+=weight(p)
		assert(not g.blocked(p))
	assert(p.distance_squared_to(target)==(1 if adjacent else 0))
	assert(score==expected,"cost %d expected %d at %s -> %s in %d"%[score,expected,g.pos,target,g.guide.node(g)])

func check_area(id,spawn):
	g.zone=-id if id<=-g.db.mail.origin else maxi(id,0)
	g.realm.room=maxi(-id,0)
	g.pos=spawn
	assert(not g.blocked(g.pos),"bad spawn "+str(id))
	for quiet in [false,true]:
		g.story.quiet=quiet
		var oracle=costs()
		for y in 17:
			for x in 30:
				var p=Vector2i(x,y)
				if not g.blocked(p):
					check(p,false,oracle.get(p,INF))
					continue
				var code=g.realm.ground(id,p) if id>=0 else g.port.tile(-id,p) if id<=-g.db.mail.origin else ""
				var goal=code in ["L","B","N","H","A","S","R"] or id>=0 and g.realm.resident(g,id,p)
				if id>=g.db.mail.origin:goal=code in g.post.STOPS
				elif id<=-g.db.mail.origin:goal=code in g.post.INDOORS
				if goal:
					var minimum=INF
					for d in g.realm.DIRS:minimum=minf(minimum,oracle.get(p+d,INF))
					assert(minimum!=INF,"unreachable landmark "+str([id,p,code]))
					goals+=1
					check(p,true,minimum)

func go():
	boot()
	key(KEY_ENTER)
	clear_text()
	g.badges=2
	for z in 14:check_area(z,Vector2i(14,13) if z>=2 else Vector2i(10,10))
	var entries=[[15,12],[15,12],[14,3],[14,14],[2,2],[14,13],[14,13],[14,13],[14,11],[14,11],[14,13],[14,12],[14,12]]
	for i in entries.size():
		var a=entries[i]
		check_area(-i-1,Vector2i(a[0],a[1]))
	for id in range(g.db.mail.origin,g.db.d.zones.size()):
		check_area(id,g.post.arrive(g,id,"X"))
		if id<g.db.rail.origin:check_area(-id,g.post.arrive(g,-id,"X"))
	g.travel(0)
	g.ui.camera=Vector2(200,-14)
	var p=Vector2i(25,9)
	var screen=g.ui.camera+Vector2((p-Vector2i(30,0))*16)+Vector2(8,8)
	click(screen.x,screen.y)
	for i in 100:
		if not g.ui.busy:break
		g._process(0.2)
	assert(g.zone==2 and g.pos==p,"seam "+str([g.zone,g.pos]))
	g.travel(0)
	var nav=g.ui.navigator
	var old=g.port.at(0)
	assert(nav.find(g,old,false)==null)
	g.port.index[0]+=1
	assert(nav.find(g,old,false)!=null and nav.find(g,g.port.at(0),false)==null)
	g.free()
	await create_timer(0.3).timeout
	print("PASS PATHS ",tested," searches, ",reachable," reachable, ",goals," landmark paths. Time ",elapsed/1000.0," ms")
	quit()
