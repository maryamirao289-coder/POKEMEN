extends RefCounted
# Each region has a separate four-neighbour grid. Dynamic blockers move
# independently of the baked terrain, so a moving NPC never poisons the cache.
var grids={}
var previous={}
var weights={}
var bounds=Rect2i(Vector2i.ZERO,Vector2i(30,17))

func moving_tiles(g,region):
	var cells=[]
	if region in [0,-3]:
		var first=4 if region==-3 else 0
		for i in range(first,first+4):cells.append(g.port.at(i))
	return cells

func invalidate(region):
	grids.erase(region)
	weights.erase(region)
	previous.erase(region)

func prepare(g):
	var region=g.guide.node(g)
	var cfg=g.db.d.guidance[0]
	var weight=cfg.road_cost if g.story.quiet else cfg.grass_cost
	var level=grids.get(region)
	if level==null or weights[region]!=Vector2i(cfg.road_cost,weight):
		level=AStarGrid2D.new()
		level.region=bounds
		level.cell_size=Vector2.ONE
		level.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
		level.default_compute_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
		level.default_estimate_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
		level.update()
		for y in bounds.size.y:
			for x in bounds.size.x:
				var cell=Vector2i(x,y)
				if g.blocked(cell):level.set_point_solid(cell)
				level.set_point_weight_scale(cell,weight if g.grass(cell) else cfg.road_cost)
		grids[region]=level
		weights[region]=Vector2i(cfg.road_cost,weight)
		previous[region]=[]
	var current=moving_tiles(g,region)
	if current!=previous[region]:
		for cell in previous[region]:
			level.set_point_solid(cell,g.blocked(cell))
		for cell in current:level.set_point_solid(cell)
		previous[region]=current
	return level

func find(g,p,interact):
	if not bounds.has_point(p) or not bounds.has_point(g.pos):return null
	var level=prepare(g)
	var targets=[p]
	if level.is_point_solid(p):
		if not interact:return null
		targets=[]
		for dir in g.realm.DIRS:
			var side=p+dir
			if bounds.has_point(side) and not level.is_point_solid(side):targets.append(side)
	var best=null
	var lowest=INF
	for target in targets:
		var path=level.get_id_path(g.pos,target)
		if path.is_empty():continue
		var score=0.0
		for i in range(1,path.size()):score+=level.get_point_weight_scale(path[i])
		if score<lowest:
			lowest=score
			best=path
	if best==null:return null
	var result=[]
	for i in range(1,best.size()):result.append(best[i]-best[i-1])
	return result

func adjacent(g,dir,tile):
	# When the pointer is on the *other* side of a seam, retain the clicked
	# destination. Label clicks still mean "just cross" and stop at the gate.
	var id=g.realm.neighbor(g.zone,dir)
	if id<0 or g.db.d.zones[id].badges>g.badges:return false
	var p=tile-dir*g.realm.SIZE
	if not bounds.has_point(p):return false
	if id>=2:
		for step in 3:
			var q=p+Vector2i(0,step)
			if q in g.db.sites[id]:
				g.guide.start(g,[id,"site"+str(g.db.sites[id][q].id)])
				return true
			if g.realm.ground(id,q) in ["H","N","B","L"]:
				g.guide.start(g,[id,g.realm.ground(id,q)])
				return true
	if g.realm.ground(id,p) in ["#","~","A","h","H"] or g.realm.resident(g,id,p):return false
	g.guide.start(g,[id,[p.x,p.y]])
	return true
