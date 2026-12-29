extends RefCounted
# Visual routes never reserve a tile, roll an encounter or add a dex entry.
# The same path decoder is used in the CSV validator and in the field.
const DIRECTIONS={"U":Vector2i.UP,"D":Vector2i.DOWN,"L":Vector2i.LEFT,"R":Vector2i.RIGHT}

static func trace(row,grid):
	var pt=Vector2i(row.x,row.y)
	var result=[]
	for d in " "+row.route:
		if d in DIRECTIONS:pt+=DIRECTIONS[d]
		elif result:return []
		if pt.y<0 or pt.y>=grid.size() or pt.x<0 or pt.x>=grid[pt.y].length():return []
		if grid[pt.y][pt.x] not in ("~" if row.motion=="游" else "p.=") or pt in result:return []
		result.append(pt)
	return result

static func current(db,i,night):
	return db.d.migration[2*i+int(night)]

# Ease out and wait at the end until the younger companion catches up.
# The delay is measured along the trail so neither cuts across a bend.
static func position_at(route,clock,offset):
	var n=route.size()-1
	var half=n+4
	var now=fposmod(clock,2.0*half)
	var back=now>=half
	var distance=clampf(fposmod(now,float(half))-offset,0,n)
	var along=n-distance if back else distance
	var segment=mini(n-1,floori(along))
	var step=route[segment+1]-route[segment]
	var dir=step.x
	if not dir:
		for i in range(segment-1,-1,-1):
			dir=route[i+1].x-route[i].x
			if dir:break
	var point=Vector2(route[segment])+Vector2(step)*(along-segment)
	return [point*16+Vector2(8,13),(dir<0)!=back,sin(PI*fposmod(distance,1.0))]
