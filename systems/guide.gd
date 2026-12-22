extends RefCounted
var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/waypoints.json"))
var stages=[0,0,0,0]
var tracked=0
var mini=true
var destination=[]
var waiting=false
var names=["风铃归湾","潮灯港 · 雾灯","漂流邮袋"]
func node(g):return -g.realm.room if g.realm.room else g.zone
func place(g,z):return g.db.d.zones[z].name if z>=0 else g.port.NAMES[-z]
func point(g,z,code):
	if code is Array:return Vector2i(int(code[0]),int(code[1]))
	if z in [-1,-2]:return point(g,z,data.dock)
	var rows=g.port.maps[str(-z)] if z<0 else g.story.fields[z-2].grid
	for y in rows.size():
		var x=rows[y].find(code)
		if x>=0:return Vector2i(x,y)
	return Vector2i(-1,-1)
func next(g,i):
	if i>=3:
		var job=g.db.d.trails[i-3]
		var stage=stages[i-3]
		if stage>=3:return []
		var z=[job.first,job.second,job.third][stage]
		return [z,"N",g.story.PEOPLE[z-2]]
	if i==1:
		for a in [[1,-4,"1"],[2,-4,"2"],[4,-5,"3"],[8,-5,"K"],[16,-3,"L"]]:
			if not g.port.has(a[0]):return [a[1],a[2],g.port.HINTS[a[2]]]
		return []
	if i==2:
		if not g.sea.flags&4:return [-12,"Q","取信"]
		if not g.sea.flags&8:return [-13,"Q","取信"]
		if not g.sea.flags&32:return [-3,"S","交付"]
		return []
	if g.story.finished:
		if not g.sea.flags&1:return [-12,"L","点亮北灯"]
		if not g.sea.flags&2:return [-13,"L","点亮北灯"]
		if not g.sea.flags&16:return [-3,"S","向领航员报信"]
		return []
	if not g.badges:
		if g.units.size()<g.db.d.guidance[0].party:return [0,data.start,"草丛收服伙伴"]
		return [0,data.guard[0],"暮星鸮"]
	for z in g.story.KEY_ZONES:
		if z==11 and g.badges<2:return [1,data.guard[1],"月辉鸮"]
		if z not in g.story.bells:return [z,"L",g.story.fields[z-2].land]
	return [13,"L","守夜星龙"]
func summary(g,i):
	var a=next(g,i)
	return "已完成" if not a.size() else place(g,a[0])+" · "+a[2]
func record(g):
	for job in g.db.d.trails:
		var stage=stages[job.id]
		if stage>=3 or [job.first,job.second,job.third][stage]!=g.zone:continue
		stages[job.id]+=1
		g.story.lines.append(job.name+" · "+[job.intro,job.text,job.ending][stage])
		if stage==2:
			g.coins+=job.coins
			g.bag[job.item]+=job.amount
			g.story.lines.append("委托完成，获得 %d 金币、%s ×%d。"%[job.coins,g.db.d.items[job.item].name,job.amount])
			if tracked==job.id+3:tracked=0
		g.save_game()
func track(g,i):
	tracked=i
	g.mode="map"
	g.save_game()
	var a=next(g,i)
	if a.is_empty():g.msg("这段旅程已经完成。");return
	start(g,a)
func start(g,a):
	g.ui.cancel()
	g.mode="map"
	g.moving=false
	g.timer=0
	destination=a
	if a[0]>=0 and g.db.d.zones[a[0]].badges>g.badges:
		g.msg("尚未开放，需 %d 枚徽章。"%g.db.d.zones[a[0]].badges)
		destination=[]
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
		if path.is_empty():g.msg("没有可通行的路线");destination=[];return
		aim=path[0][1]
		if aim is Vector2i:
			u.exit_dir=aim
			aim=[0 if aim.x<0 else 29 if aim.x else cfg.hub_x,0 if aim.y<0 else 16 if aim.y else cfg.hub_y]
		else:u.interact=true
	else:
		u.interact=not aim is Array or (destination.size()>2 and destination[2] in ["暮星鸮","月辉鸮"])
	u.target=point(g,here,aim)
	u.find_path(g,u.target)
	if not u.busy:destination=[]
func finish(g,old):
	if destination.is_empty():return
	if node(g)!=old:
		if g.mode=="map":segment(g)
		elif g.mode=="dialog":waiting=true
	else:destination=[]
