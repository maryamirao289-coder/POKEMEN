extends "res://systems/objectives.gd"
const OMEN=-2
const WATER_ROUTE=-3
var water_goal=[]
var arrived=false
var paused=[]
var receipt=[]
var left=0.0
var follow_id=-1
var mail_page=false
var rail_page=false
var river_page=false
var sand_page=false
var tour_page=false
var south_page=false
var zoom=100
var pan=Vector2.ZERO
var drag=false
var anchor=Vector2.ZERO
func setup(g):
	stages.resize(g.db.d.trails.size())
	stages.fill(0)
func stop():
	water_goal=[]
	arrived=false
	destination=[]
	paused=[]
	waiting=false
	follow_id=-1
func suspend(g):
	var u=g.ui
	if destination.is_empty():paused=[node(g),u.target,u.interact,u.exit_dir,u.local]
	waiting=true
	u.cancel()
func resume(g):
	waiting=false
	if paused.size():
		var a=paused
		paused=[]
		if a[0]!=node(g):return
		g.ui.target=a[1]
		g.ui.interact=a[2]
		g.ui.exit_dir=a[3]
		g.ui.local=a[4]
		g.ui.find_path(g,a[1])
	elif destination.size():
		if follow_id==WATER_ROUTE and arrived:
			water_trip(g,water_goal)
		elif follow_id==OMEN and arrived:
			if g.omen<0:stop();return
			var a=g.myths.destination(g,g.db.d.omens[g.omen])
			if a==destination:stop();return
			start(g,a,OMEN)
		elif follow_id>=0 and arrived:
			var a=next(g,follow_id)
			if a.is_empty() or a==destination:stop();return
			start(g,a,follow_id)
		else:segment(g)
func payout(g,i):
	var a=prize(g,i)
	var result=g.Progress.deliver(g,a)
	receipt.append(i)
	if tracked==i and i!=MAIN:tracked=MAIN
	left=g.db.d.atlas[0].receipt_ms/1000.0
	return result
func atlas_goal(g):
	if g.omen<0:return next(g,tracked)
	var o=g.db.d.omens[g.omen]
	if g.myths.needs_story(g,o):return next(g,MAIN)
	return g.myths.destination(g,o)

func follow_goal(g):
	if g.omen>=0:g.myths.depart(g,g.db.d.omens[g.omen])
	else:track(g,tracked)

func cycle_chart(g):
	if south_page:open_chart(g,false)
	elif tour_page:open_chart(g,true,false,false,false,false,true)
	elif sand_page:open_chart(g,true,false,false,false,true)
	elif river_page:open_chart(g,true,false,false,true)
	elif rail_page:open_chart(g,true,true,true)
	elif mail_page:open_chart(g,true,true)
	else:open_chart(g,true)

func open_chart(g,mail,train=false,water=false,desert=false,polar=false,south=false):
	south_page=south
	tour_page=polar and not south
	sand_page=desert and not (polar or south)
	river_page=water and not (desert or polar or south)
	rail_page=train and not (water or desert or polar or south)
	mail_page=mail
	pan=Vector2.ZERO
	zoom=100
	drag=false
	g.note=""

func chart_ids(g):
	if south_page:return range(g.db.monsoon.origin,g.db.d.zones.size())
	if tour_page:return range(g.db.tour.origin,g.db.monsoon.origin)
	if sand_page:return range(g.db.sand.origin,g.db.tour.origin)
	if river_page:return range(g.db.river.origin,g.db.sand.origin)
	if rail_page:return range(g.db.rail.origin,g.db.river.origin)
	return range(g.db.mail.origin,g.db.rail.origin) if mail_page else range(g.db.mail.origin)

func visit_chart(g,id):
	var why=g.post.gate(g,id)
	if why and id>=g.db.sand.origin and g.badges>=g.db.d.zones[id].badges:
		water_trip(g,[id,"N"])
		return
	if why:
		g.note=why
		return
	if id>=g.db.mail.origin:
		var pier=g.post.arrive(g,id,"X")
		start(g,[id,[pier.x,pier.y]])
	else:
		var cfg=g.db.d.guidance[0]
		start(g,[id,[cfg.field_x,cfg.field_y] if id>=2 else [cfg.hub_x,cfg.hub_y]])

func chart_island(g):
	if g.zone>=g.db.mail.origin and g.zone<g.db.rail.origin:return g.zone
	return g.db.mail.origin+mini(g.post.stamps,g.db.d.isles.size()-1)

func chart_stop(g,i):
	if south_page:
		match i:
			0:
				if not g.badges:g.note="取得第一枚徽章后可从竹溪林乘筏。"
				else:start(g,[g.db.monsoon.entry,"J"])
			1:g.menu("tracking");g.choice=g.db.monsoon.task
			2:
				g.menu("dex")
				g.panels.tab=g.panels.FILTERS.dex.find("南麓")
				g.panels.rebuild(g)
			3:open_south_log(g)
		return
	if tour_page:
		match i:
			0:
				if not g.badges:g.note="取得第一枚徽章后可从浅潮湾乘船。"
				else:start(g,[g.db.tour.entry,"P"])
			1:g.menu("tracking");g.choice=g.db.tour.task
			2:
				g.menu("dex")
				g.panels.tab=g.panels.FILTERS.dex.find("北岸")
				g.panels.rebuild(g)
			3:open_tour_log(g)
		return
	if sand_page:
		match i:
			0:
				if not g.badges:g.note="取得第一枚徽章后可从赤砂坡乘驼队。"
				else:start(g,[g.db.sand.entry,"E"])
			1:g.menu("tracking");g.choice=g.db.sand.task
			2:
				g.menu("dex")
				g.panels.tab=g.panels.FILTERS.dex.find("沙海")
				g.panels.rebuild(g)
			3:open_sand_log(g)
		return
	if river_page:
		match i:
			0:visit_chart(g,g.db.river.entry)
			1:g.menu("tracking");g.choice=g.db.river.task
			2:
				g.menu("dex")
				g.panels.tab=g.panels.FILTERS.dex.find("水道")
				g.panels.rebuild(g)
			3:
				g.menu("workshop")
				g.panels.move_to(g,g.work.key_recipe(g,g.db.d.fishways[0].material))
		return
	if rail_page:
		match i:
			0:visit_chart(g,g.db.rail.entry)
			1:g.menu("tracking");g.choice=g.db.rail.task
			2:
				g.menu("dex")
				g.panels.tab=g.panels.FILTERS.dex.find("云岭")
				g.panels.rebuild(g)
			3:g.menu("team");g.panels.boxes.open(g)
		return
	if not mail_page or not i:
		start(g,[[-3,-11,-12,-13][i],data.harbors[i]])
		return
	if i==1:
		g.menu("tracking")
		g.choice=g.db.mail.task
	elif i==2:
		var here=chart_island(g)
		var why=g.post.gate(g,here)
		if why:g.note=why;return
		start(g,[-here,"J"])
	else:g.menu("workshop")

func cell(g,id):
	var center=Vector2(g.realm.coords[id])*Vector2(88,52)+Vector2(64,67)
	var size=Vector2(78,40)*zoom/100.0
	if id>=g.db.mail.origin:
		center=Vector2(g.realm.coords[id])*Vector2(116,76)+Vector2(66,81)
		size=Vector2(102,62)*zoom/100.0
	return Rect2(Vector2(240,119)+(center-Vector2(240,119))*zoom/100.0+pan-size*0.5,size)
func shift(delta):
	var limit=Vector2(215,72)*(zoom-100)/100.0
	pan=(pan+delta).clamp(-limit,limit)
func scale_map(g,d,p=Vector2(240,119)):
	var cfg=g.db.d.atlas[0]
	var old=zoom
	zoom=clampi(zoom+d*cfg.zoom_step,100,cfg.zoom_max)
	shift((p-Vector2(240,119)-pan)*(1.0-float(zoom)/old))

var mini=true
var destination=[]
var waiting=false
func point(g,z,code):
	if code is Array:return Vector2i(int(code[0]),int(code[1]))
	if z in [-1,-2]:return point(g,z,data.dock)
	if code is String and code.begins_with("site"):
		var o=g.db.d.omens[int(code.substr(4))]
		return Vector2i(o.x,o.y)
	if code=="local0":return g.port.at(0)
	if code=="trainer":return g.realm.trainers.get(z,Vector2i(-1,-1))
	if code=="wild" and z in [-4,-5]:return point(g,z,data.caves[-z-4])
	if z in [0,1]:
		for y in g.realm.SIZE.y:
			var x=g.realm.ground_map[z][y].find(code)
			if x>=0:return Vector2i(x,y)
		return Vector2i(-1,-1)
	var rows=g.port.maps[str(-z)] if z<0 else g.story.fields[z-2].grid
	for y in rows.size():
		var x=rows[y].find(code)
		if x>=0:return Vector2i(x,y)
	return Vector2i(-1,-1)
func record(g):
	if g.zone not in g.story.scores:g.story.scores.append(g.zone)
	for job in g.db.d.trails:
		if follow_id>=3 and follow_id!=job.id+3:continue
		var stage=stages[job.id]
		if stage>=3 or [job.first,job.second,job.third][stage]!=g.zone:continue
		stages[job.id]+=1
		g.story.lines.append(job.name+" · "+[job.intro,job.text,job.ending][stage])
		if stage==2:
			payout(g,job.id+3)
			g.story.lines.append("委托完成，获得 %d 金币、%s ×%d、同行经验 +%d。"%[job.coins,g.db.d.items[job.item].name,job.amount,job.xp])
			if tracked==job.id+3:tracked=0
	g.save_game()
# A destination from the journal may sit beyond a closed branch. Keep the
# original request while visiting keepers and solving the necessary locks.
func water_trip(g,goal):
	if not goal:stop();return
	var z=absi(goal[0])
	if g.db.d.zones[z].badges>g.badges:
		g.note="需要 %d 枚徽章，先在 V 第一页追踪主线。"%g.db.d.zones[z].badges
		stop()
		return
	if z>=g.db.monsoon.origin:
		var index=z-g.db.monsoon.origin
		var mark=goal[1] if goal[1] is String else ""
		var needs_road=mark in ["K","W"] and goal[0]>0 or mark=="D" and goal[0]<0
		var step=[]
		if g.monsoon.missing(g,index)!=index or (needs_road and not g.monsoon.open(index)):
			step=g.monsoon.target(g,index)
		elif mark=="K" and g.monsoon.jobs[index]<3:
			step=g.monsoon.objective(g,g.db.monsoon.task+1+index)
		if step:
			if follow_id==WATER_ROUTE and destination==step:stop();return
			start(g,step,WATER_ROUTE)
			if destination:water_goal=goal
			return
		if follow_id==WATER_ROUTE and destination[0]==z and destination[1]==mark:stop();return
		start(g,goal)
		return
	if z>=g.db.tour.origin:
		var index=z-g.db.tour.origin
		var show=goal[0]>=0 and goal[1] is String and goal[1] in ["W","K"]
		if g.tour.missing(g,index)!=index or (show and not g.tour.open(index)):
			var step=g.tour.target(g,index)
			if follow_id==WATER_ROUTE and destination==step:stop();return
			start(g,step,WATER_ROUTE)
			if destination:water_goal=goal
			return
		if follow_id==WATER_ROUTE and goal[1] is String and goal[1]=="W" and destination[0]==z:stop();return
		start(g,goal)
		return
	if z>=g.db.sand.origin:
		var index=z-g.db.sand.origin
		var dig=goal[0]>=0 and goal[1] is String and goal[1]=="W"
		if g.sand.missing(g,index)!=index or (dig and not g.sand.open(index)):
			var step=g.sand.target(g,index)
			if follow_id==WATER_ROUTE and destination==step:stop();return
			start(g,step,WATER_ROUTE)
			if destination:water_goal=goal
			return
		if follow_id==WATER_ROUTE and dig and destination[0]==z:stop();return
		start(g,goal)
		return
	var i=z-g.db.river.origin
	# A museum exhibit and an outdoor lock both use W, on different maps.
	var must_open=goal[0]>=0 and goal[1] in ["F","B","O","W"]
	if g.river.missing(g,i)!=i or (must_open and not g.river.open(i)):
		var step=g.river.target(g,i)
		if follow_id==WATER_ROUTE and destination==step:stop();return
		start(g,step,WATER_ROUTE)
		if destination:water_goal=goal
		return
	if follow_id==WATER_ROUTE and must_open and goal[1]=="W":stop();return
	start(g,goal)

func track(g,i):
	g.omen=-1
	if next(g,i).is_empty():
		if i==LEAGUE or g.db.d.itinerary[i].kind=="钟塔":g.menu("quests");g.choice=g.db.d.itinerary[i].ref;g.panels.center(g)
		else:g.menu("tracking");g.choice=i
		return
	tracked=i
	g.mode="map"
	g.save_game()
	var a=next(g,i)
	if a[1] is String and a[1]=="tower":
		g.tower.open(g)
		g.tower.choose(g,a[3])
		return
	start(g,a,i)
func start(g,a,task=-1):
	stop()
	follow_id=task
	g.ui.cancel()
	g.mode="map"
	g.moving=false
	g.timer=0
	if a.is_empty():stop();return
	destination=a
	if task>=0 and gate(g,task,a) in ["等待退潮","等待天亮"]:
		g.msg(gate(g,task,a)+"，按 T 休整后可点击目标继续。")
		stop()
		return
	if absi(a[0])>=g.db.mail.origin:
		var why=g.post.gate(g,absi(a[0]))
		if why:
			g.msg(why+("   ·   V 追踪织雨" if absi(a[0])>=g.db.monsoon.origin else "   ·   V 追踪巡演" if absi(a[0])>=g.db.tour.origin else "   ·   V 追踪沙海" if absi(a[0])>=g.db.sand.origin else "   ·   V 追踪云岭线" if a[0]>=g.db.rail.origin and a[0]<g.db.river.origin else "   ·   V 追踪洄游" if a[0]>=g.db.river.origin else "   ·   V 追踪邮路"))
			stop()
			return
	if a[0]>=0 and g.db.d.zones[a[0]].badges>g.badges:
		g.msg("尚未开放，需 %d 枚徽章。"%g.db.d.zones[a[0]].badges)
		stop()
		return
	segment(g)
func chain(g,here,end):
	var queue=[here]
	var paths={here:[]}
	while queue.size():
		var a=queue.pop_front()
		if a==end:return paths[a]
		var edges=[]
		if a>=0:
			for d in g.realm.DIRS:
				var b=g.realm.neighbor(a,d)
				if b>=0 and g.db.d.zones[b].badges<=g.badges:edges.append([b,d])
		for link in data.links:
			if int(link[0])==a:edges.append([int(link[1]),link[2]])
			if int(link[1])==a:edges.append([int(link[0]),link[3]])
		for edge in edges:
			if absi(edge[0])>=g.db.mail.origin and g.post.gate(g,absi(edge[0])):continue
			if not paths.has(edge[0]):
				paths[edge[0]]=paths[a]+[edge]
				queue.append(edge[0])
	return []
func segment(g):
	var u=g.ui
	var here=node(g)
	var goal=destination[0]
	var cfg=g.db.d.guidance[0]
	var aim=destination[1]
	u.cancel()
	u.interact=false
	if here!=goal:
		var path=chain(g,here,goal)
		if path.is_empty():g.msg("没有可通行的路线");stop();return
		aim=path[0][1]
		if aim is Vector2i:
			u.exit_dir=aim
			aim=[0 if aim.x<0 else 29 if aim.x else cfg.hub_x,0 if aim.y<0 else 16 if aim.y else cfg.hub_y]
		else:u.interact=true
	else:
		u.interact=not aim is Array and aim!="wild" or (destination.size()>2 and destination[2] in [g.db.d.guardians[0].name,g.db.d.guardians[1].name])
		if aim is String and aim=="local0":u.local=0
	u.target=point(g,here,aim)
	u.find_path(g,u.target)
	if not u.busy:stop()
func finish(g,old):
	if destination.is_empty():return
	if node(g)!=old:
		# Explicitly navigating to a door, ship or train may already have
		# taken us through it. Never steer back just to enter it again.
		if old==destination[0]:
			if follow_id==-1:stop()
			else:
				arrived=true
				waiting=true
			return
		if g.mode=="map":segment(g)
		elif g.mode=="dialog":waiting=true
		else:stop()
		return
	if old!=destination[0] and g.mode=="dialog":
		# Dock attendants may hand over a different reward before boarding.
		# Retry this crossing after the conversation, with the same endpoint.
		waiting=true
		return
	if follow_id==-1:stop();return
	if destination[1] is String and destination[1]=="wild":
		g.msg("按 R 恢复遇敌，在洞内空地走动。" if g.story.quiet else "在洞内空地走动寻找伙伴。")
		stop()
		return
	if follow_id==LEAGUE:stop();return
	if follow_id>g.db.mail.task and follow_id<g.db.rail.task and destination[1] is Array:
		g.msg("按 R 恢复遇敌，尝试与指定家族结缘。" if g.story.quiet else "在草丛中寻找目标家族，I 图鉴可标记寻踪。")
		stop()
		return
	# Crafting is a step in a tea errand. Leave the recipe and item amount to
	# the player, then recompute the quest. A cancelled craft must stop here.
	if g.mode=="workshop" and old>=g.db.monsoon.origin and destination[1]=="Q":
		arrived=true
		waiting=true
		return
	if g.mode in ["dialog","battle","tune","map","lamps","shipping","fishway","river_prompt","cast","fish","dig","sand_prompt","revive","score_desk","concert_prompt","loom","rain_prompt","identify"]:
		arrived=true
		waiting=true
	else:stop()

const LOG_PAGES=["旅人档案","风铃航图","古铃曲谱","海港见闻","野外手册","对战技巧","灯下书简","河岸钓记","发掘手册","节目单","南麓图"]
const TOUR_LOG=9
const SOUTH_LOG=10
func open_south_log(g):
	g.menu("journal")
	g.choice=SOUTH_LOG
	g.monsoon.page=clampi(g.zone-g.db.monsoon.origin,0,g.db.d.slopes.size()-1)
func open_tour_log(g):
	g.menu("journal")
	g.choice=TOUR_LOG
	g.tour.page=clampi(g.zone-g.db.tour.origin,0,g.db.d.venues.size()-1)
const SAND_LOG=8
func open_sand_log(g):
	g.menu("journal")
	g.choice=SAND_LOG
	g.sand.page=clampi(g.zone-g.db.sand.origin,0,g.db.d.ruins.size()-1)
const RIVER_LOG=7
func open_river_log(g):
	g.menu("journal")
	g.choice=RIVER_LOG
	g.river.page=clampi(g.zone-g.db.river.origin,0,g.db.d.fishways.size()-1)
const SCRAPBOOK=6
var letter_index=0
func letter_action(g,read):
	var zone=g.db.d.isles[letter_index].zone
	var why=g.post.gate(g,zone)
	if why:
		g.note=why
		return
	start(g,[-zone,"G" if read else "J"])
const LOG_ACTIONS=[KEY_V,KEY_J,KEY_Y,KEY_G]

func hover(g,p):
	if g.mode!="tracking":return
	for i in PAGE:
		if g.Layout.task(i).has_point(p):
			var at=g.choice/PAGE*PAGE+i
			if at<count(g):g.choice=at
			break

func mouse(g,p):
	var layout=g.Layout
	if layout.TASK_CLOSE.has_point(p):return KEY_ESCAPE
	if layout.TASK_CLAIM.has_point(p):return KEY_J
	if g.mode=="journal":
		if layout.SEAL_LOG.has_point(p):return KEY_O
		for i in LOG_PAGES.size():
			if layout.log_tab(i).has_point(p):g.choice=i;g.note="";return 0
		if g.choice==SOUTH_LOG:
			if layout.SOUTH_TRAIL.has_point(p):return KEY_I
			if layout.SAND_VISIT.has_point(p):return KEY_K
			for i in g.db.d.slopes.size():
				if layout.river_row(i).has_point(p):
					g.monsoon.page=i
					g.note=""
					return 0
			for i in 4:
				if layout.river_action(i).has_point(p):return [KEY_E,KEY_B,KEY_F,KEY_Q][i]
		if g.choice==TOUR_LOG:
			if layout.SAND_VISIT.has_point(p):return KEY_K
			for i in g.db.d.venues.size():
				if layout.river_row(i).has_point(p):
					g.tour.page=i
					g.note=""
					return 0
			for i in 4:
				if layout.river_action(i).has_point(p):return [KEY_E,KEY_B,KEY_F,KEY_Q][i]
			return 0
		if g.choice==SAND_LOG:
			if layout.SAND_VISIT.has_point(p):return KEY_K
			for i in g.db.d.ruins.size():
				if layout.river_row(i).has_point(p):
					g.sand.page=i
					g.note=""
					return 0
			for i in 4:
				if layout.river_action(i).has_point(p):return [KEY_E,KEY_B,KEY_F,KEY_Q][i]
		if g.choice==RIVER_LOG:
			for i in g.db.d.fisheries.size():
				if layout.river_row(i).has_point(p):
					g.river.page=i
					g.note=""
					return 0
			for i in 2:
				if layout.fishing_record(i).has_point(p):return [KEY_1,KEY_2][i]
			for i in 4:
				if layout.river_action(i).has_point(p):return [KEY_E,KEY_B,KEY_F,KEY_Q][i]
		if g.choice==SCRAPBOOK:
			for i in g.db.d.isles.size():
				if layout.letter(i).has_point(p):
					letter_index=i
					g.note=""
					return 0
			if layout.LETTER_JOB.has_point(p):return KEY_B
			if layout.LETTER_READ.has_point(p):return KEY_E
		for i in LOG_ACTIONS.size():
			if layout.log_button(i).has_point(p):return LOG_ACTIONS[i]
	else:
		if layout.TASK_PAGE.has_point(p):return KEY_TAB
		for i in PAGE:
			if layout.task(i).has_point(p):
				if g.choice/PAGE*PAGE+i>=count(g):return 0
				hover(g,p)
				return KEY_ENTER
		if layout.TASK_GO.has_point(p):
			return KEY_T if gate(g,g.choice,next(g,g.choice)) in ["等待退潮","等待天亮"] else KEY_ENTER
	return 0

func log_input(g,k,ok,x,y):
	var journal=g.mode=="journal"
	if journal and k==KEY_O:g.museum.album(g);return
	if k==KEY_ESCAPE or (journal and k==KEY_L) or (not journal and k==KEY_V):
		g.mode="map"
		g.timer=0
		return
	if k==KEY_J:g.menu("quests");return
	if k==KEY_G:g.menu("atlas");return
	if k==KEY_Y:g.menu("omens");g.choice=maxi(0,g.omen);return
	if k==KEY_L:g.menu("journal");return
	if k==KEY_V:g.menu("tracking");g.choice=tracked;return
	if journal:
		g.note=""
		if g.choice==SOUTH_LOG:
			if y:
				g.monsoon.page=wrapi(g.monsoon.page+y,0,g.db.d.slopes.size())
				return
			var i=g.monsoon.page
			var z=g.db.monsoon.origin+i
			if k==KEY_I:
				if not g.monsoon.open(i):
					g.note="先接通这段兽径，再来观察过境的伙伴。"
					return
				var row=g.monsoon.Migration.current(g.db,i,g.realm.night())
				g.menu("dex")
				g.panels.move_to(g,g.db.form_start[row.species]-1)
				g.note=row.condition+"过境 · "+g.db.d.spirits[row.species].name+"    T 标记    G 前往栖息地"
				return
			if k==KEY_Q:
				g.menu("tracking")
				g.choice=g.db.monsoon.task+1+i
				return
			if ok or k in [KEY_B,KEY_F,KEY_K]:
				water_trip(g,[-z,"D"] if k==KEY_B else [z,"W" if ok else "K" if k==KEY_K else "T"])
				return
		if g.choice==TOUR_LOG:
			if y:
				g.tour.page=wrapi(g.tour.page+y,0,g.db.d.venues.size())
				return
			var i=g.tour.page
			var z=g.db.tour.origin+i
			if k==KEY_Q:
				g.menu("tracking")
				g.choice=g.db.tour.task+1+i
				return
			if ok or k in [KEY_B,KEY_F,KEY_K]:
				water_trip(g,[-z,"D"] if k==KEY_B else [z,"W" if ok else "K" if k==KEY_K else "T"])
				return
		if g.choice==SAND_LOG:
			if y:
				g.sand.page=wrapi(g.sand.page+y,0,g.db.d.ruins.size())
				return
			var i=g.sand.page
			var row=g.db.d.ruins[i]
			if k==KEY_Q:
				g.menu("tracking")
				g.choice=g.db.sand.task+1+i
				return
			if k==KEY_B:
				g.menu("dex")
				g.panels.move_to(g,g.db.form_start[g.db.d.relics[i].species]-1)
				g.panels.folio.begin(g)
				return
			if ok or k in [KEY_F,KEY_K]:
				water_trip(g,[row.zone,"W" if ok else "K" if k==KEY_K else "T"])
				return
		if g.choice==RIVER_LOG:
			if y:
				g.river.page=wrapi(g.river.page+y,0,g.db.d.fisheries.size())
				return
			var i=g.river.page
			var z=g.db.river.origin+i
			if k==KEY_Q:
				g.menu("tracking")
				g.choice=g.db.river.task+1+i
				return
			if k in [KEY_1,KEY_2,KEY_KP_1,KEY_KP_2]:
				var when="白天" if k in [KEY_1,KEY_KP_1] else "夜晚"
				water_trip(g,[z,"F",when+"河钓",when])
				return
			if ok or k in [KEY_B,KEY_F]:
				water_trip(g,[z,"W" if ok else "O" if k==KEY_B else "T"])
				return
		if g.choice==SCRAPBOOK:
			if ok or k==KEY_B:letter_action(g,ok);return
			if y:letter_index=wrapi(letter_index+y,0,g.db.d.stations.size());return
		g.choice=wrapi(g.choice+x+y+int(ok or k==KEY_TAB),0,LOG_PAGES.size())
		return
	if k==KEY_T and gate(g,g.choice,next(g,g.choice)) in ["等待退潮","等待天亮"]:
		g.realm.rest(g)
		ok=true
	if ok:
		track(g,g.choice)
		return
	if k in [KEY_TAB,KEY_PAGEDOWN]:x=1
	if k==KEY_PAGEUP:x=-1
	if x:
		var next_page=wrapi(g.choice/PAGE+x,0,ceili(count(g)/float(PAGE)))
		g.choice=mini(next_page*PAGE+g.choice%PAGE,count(g)-1)
	else:g.choice=wrapi(g.choice+y,0,count(g))
	if k==KEY_HOME:g.choice=0
	if k==KEY_END:g.choice=count(g)-1
