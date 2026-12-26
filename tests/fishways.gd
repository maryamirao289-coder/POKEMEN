extends "res://tests/harness.gd"
var checked=0
var bad_saves=0
var valid_moves=0

func click_rect(rect):
	var p=rect.get_center()
	click(p.x,p.y)

func explore(row,pool,cap):
	# Enumerate the connected state space backwards with an independent
	# breadth-first search. Verify the on-screen estimate and every hint.
	var queue=[row.ladder]
	var depths={row.ladder:0}
	var at=0
	while at<queue.size():
		var current=queue[at]
		at+=1
		var n=depths[current]
		assert(pool.distance(current,row.ladder)==n)
		var tip=pool.suggest(current,row.ladder,cap)
		if n:
			var after=pool.shifted(current,tip.x,tip.y,cap)
			assert(depths.get(after,-1)==n-1,str([row.id,current,tip]))
		else:assert(not tip.y)
		checked+=1
		for i in current.length()-1:
			for dir in [-1,1]:
				var a=int(current[i])-dir
				var b=int(current[i+1])+dir
				if a<0 or a>cap or b<0 or b>cap:continue
				var move=current.left(i)+str(a)+str(b)+current.substr(i+2)
				valid_moves+=1
				if not depths.has(move):
					depths[move]=n+1
					queue.append(move)
	assert(row.initial in depths)
	return depths[row.initial]

func reject(data):
	assert(not g.river.valid(g.db,data),str(data.river))
	bad_saves+=1

func validate():
	var source=g.Saves.snapshot(g).duplicate(true)
	assert(g.river.valid(g.db,source))
	for key in source.river.keys():
		var data=source.duplicate(true)
		data.river.erase(key)
		reject(data)
		data.river[key]=null
		reject(data)
	for key in ["turns","best","marks","jobs","fishing","levels"]:
		for bad in [-1,1.9,2147483648,"1",null,[],{}]:
			var data=source.duplicate(true)
			data.river[key][0]=bad
			reject(data)
	for patch in [{"met":0},{"met":256},{"opened":7},{"stones":512},{"opened":0},{"returned":1}]:
		var data=source.duplicate(true)
		data.river.merge(patch,true)
		reject(data)
	for bad in ["001","A11","0111","090","301","002","211"]:
		var data=source.duplicate(true)
		data.river.levels[0]=bad
		reject(data)
	for kind in ["turns","best","marks","jobs","fishing"]:
		var data=source.duplicate(true)
		data.river[kind][0]=4
		reject(data)
	var low=source.duplicate(true)
	low.badges=1
	reject(low)
	var missing=source.duplicate(true)
	missing.realm.defeated=[]
	reject(missing)
	var no_mark=source.duplicate(true)
	no_mark.river.jobs[0]=2
	reject(no_mark)
	var impossible=source.duplicate(true)
	impossible.river.jobs[6]=2
	impossible.river.fishing[6]=1
	reject(impossible)

func go():
	seed(2415)
	boot()
	key(KEY_ENTER)
	clear_text()
	g.badges=2
	var pool=g.river.pool
	var db=g.db
	var closed=g.river.serialize().duplicate(true)
	for row in db.d.fishways:
		var moves=explore(row,pool,db.river.height)
		g.zone=row.zone
		g.pos=g.post.arrive(g,g.zone,"W")
		g.river.activate(g,"W")
		assert(g.mode=="map" and "先去见" in g.note)
		g.river.met|=1<<row.id
		if row.duel:
			g.river.activate(g,"W")
			assert(g.mode=="map" and "考验" in g.note)
			g.realm.defeated.append(row.zone)
		var target=g.guide.point(g,g.zone,"F")+Vector2i.UP
		assert(g.blocked(target) and g.ui.navigator.find(g,target,false)==null)
		g.river.activate(g,"W")
		assert(g.mode=="fishway" and not pool.replay)
		key(KEY_LEFT)
		assert(pool.selected==pool.level.length()-2)
		key(KEY_RIGHT)
		click_rect(pool.HINT)
		click_rect(pool.arrow(pool.selected,pool.direction))
		var a=pool.level
		assert(pool.steps==1 and a!=row.initial)
		click_rect(pool.UNDO)
		assert(pool.level==row.initial and not pool.steps)
		key(KEY_F)
		key(KEY_UP if pool.direction>0 else KEY_DOWN)
		click_rect(pool.RESET)
		assert(pool.level==row.initial and not pool.steps)
		key(KEY_BACKSPACE)
		assert(pool.level==a and pool.steps==1)
		click_rect(pool.BACK)
		assert(g.mode=="map" and g.river.levels[row.id]==a)
		g.river.activate(g,"W")
		assert(pool.steps==1 and pool.level==a)
		if not row.id:
			key(KEY_DOWN)
			assert(pool.steps==2 and pool.level==row.initial)
		for i in moves:
			if g.mode!="fishway":break
			click_rect(pool.HINT)
			click_rect(pool.arrow(pool.selected,pool.direction))
		assert(g.mode=="dialog" and g.river.best[row.id]==moves+(0 if row.id else 2))
		clear_text()
		assert(not g.blocked(target) and g.ui.navigator.find(g,target,false)!=null)
		var coins=g.coins
		g.river.activate(g,"W")
		assert(pool.replay)
		click_rect(pool.EXIT)
		assert(g.river.open(row.id) and g.river.levels[row.id]==row.ladder)
		g.river.activate(g,"W")
		for i in moves:
			click_rect(pool.HINT)
			click_rect(pool.arrow(pool.selected,pool.direction))
		clear_text()
		assert(g.river.best[row.id]==moves and coins==g.coins)
		g.pos=target
		assert(g.save_game())
		var opened=g.river.serialize().duplicate(true)
		g.river.restore(g,closed)
		assert(g.blocked(target) and g.ui.navigator.find(g,target,false)==null)
		var slot=g.Saves.read(g,file)
		assert(slot and slot.river.opened==opened.opened)
		g.Saves.restore(g,slot)
		assert(not g.blocked(target) and g.pos==target)
	assert(g.river.perfect(g)==8)
	validate()
	g.free()
	await create_timer(0.1).timeout
	print("PASS FISHWAYS ",checked," positions, ",valid_moves," legal transfers, 8 mouse solutions, undo, reset, dry land reload, ",bad_saves," malformed records")
	quit()
