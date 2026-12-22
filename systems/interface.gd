extends RefCounted
var busy=false
var targeted=false
var target=Vector2i.ZERO
var local=-1
var route=[]
var interact=false
var exit_dir=Vector2i.ZERO
var camera=Vector2.ZERO
var origin="title"
var effects=true
var markers=true
var config=ConfigFile.new()
var production=false
var confirm=false
var evolved=false
var signs=[]
var transition=0.0
var last_room=-1
var last_zone=-1
var wait_release=false
const BUTTONS=[KEY_Q,KEY_H,KEY_I,KEY_B,KEY_M,KEY_L,KEY_F6,KEY_ESCAPE]
const LABELS=["队伍","背包","图鉴","商店","旅行","手记","存档","设置"]
func setup(g):
	production=g==g.get_tree().current_scene or g.path=="user://windbell9.json"
	if not production:return
	config.load("user://preferences.cfg")
	effects=config.get_value("audio","effects",true)
	markers=config.get_value("map","markers",true)
	g.realm.muted=config.get_value("audio","mute",g.realm.muted)
	title(g)
func title(g):
	g.mode="title"
	g.moving=false
	g.choice=int(g.units.is_empty())
	g.note=""
	confirm=false
func settings(g):
	origin=g.mode
	g.menu("options")
func front(g,k,ok,y):
	if g.mode=="options":
		if k==KEY_T and origin=="map":
			g.save_game()
			title(g)
			return
		if k==KEY_ESCAPE or (ok and g.choice==3):
			g.mode=origin
			g.choice=0
			return
		g.choice=wrapi(g.choice+y,0,4)
		if ok:
			match g.choice:
				0:g.realm.muted=not g.realm.muted
				1:effects=not effects
				2:markers=not markers
			config.set_value("audio","effects",effects)
			config.set_value("audio","mute",g.realm.muted)
			config.set_value("map","markers",markers)
			if production:config.save("user://preferences.cfg")
		return
	if k==KEY_ESCAPE:
		confirm=false
		g.note=""
		return
	if y:
		confirm=false
		g.note=""
		g.choice=wrapi(g.choice+y,0,4)
	if not ok:return
	match g.choice:
		0:
			if g.units.is_empty():g.note="暂无自动存档"
			else:g.mode="map";g.timer=0;g.delay=0.2;g.note=""
		1:
			if not g.units.is_empty() and not confirm:
				confirm=true
				g.note="选定伙伴会覆盖自动档，再按一次确认"
				return
			g.menu("pick")
		2:g.sea.slots(g)
		3:settings(g)
func reset(g):
	g.guide=preload("res://systems/guide.gd").new()
	g.guide.setup(g)
	g.units=[]
	g.active=0
	g.badges=0
	g.coins=g.db.d.exploration[0].coins
	g.bag=[4,2,8,2,0,0,0,0,0,0]
	g.next_uid=1
	g.claimed=[]
	g.events=[]
	g.zone=0
	g.pos=Vector2i(10,9)
	g.face=Vector2i.DOWN
	g.steps=0
	g.moving=false
	g.story=preload("res://systems/story.gd").new()
	g.port=preload("res://systems/harbor.gd").new()
	g.sea.flags=0
	var w=g.realm
	w.day=1
	w.minutes=480
	w.room=0
	w.delivered=0
	w.defeated=[]
	w.pending=-1
	w.trainer=-1
func cancel():
	busy=false
	targeted=false
	local=-1
	route=[]
	exit_dir=Vector2i.ZERO
func plan(g,screen,precise=false):
	cancel()
	g.timer=0
	var room=g.realm.room
	var p=Vector2i(((screen-camera)/16).floor())
	var bounds=Rect2i(0,0,30,17)
	interact=false
	var sign_hit=false
	for sign in ([] if precise else signs):
		if sign[0].has_point(screen):
			p=sign[1]
			sign_hit=true
			break
	if room==0 and not g.zone and p.x==5 and p.y in [13,14]:p=g.port.ENTRY
	if not room and not bounds.has_point(p):
		var d=Vector2i(signi(p.x) if p.x<0 else int(p.x>=30),signi(p.y) if p.y<0 else int(p.y>=17))
		if d not in g.realm.DIRS or g.realm.neighbor(g.zone,d)<0:g.msg("这里没有通路");return
		exit_dir=d
		p=Vector2i(0 if d.x<0 else 29 if d.x else 10,0 if d.y<0 else 16 if d.y else 10)
	if not sign_hit and ((room==0 and not g.zone) or room==3):
		for i in range(0 if not room else 4,4 if not room else 8):
			var foot=g.port.feet(i)
			if Rect2(foot-Vector2(8,24),Vector2(16,25)).has_point(screen-camera):
				p=g.port.at(i)
				local=i
				interact=true
				break
	if local<0:
		if room>=3:
			if room==3 and p.x in [17,18] and p.y in [11,12] and local<0:p=Vector2i(17,12)
			if room==3 and Rect2(392,52,32,32).has_point(screen-camera):p=Vector2i(25,4)
			if room in [9,10]:
				if p.y in range(4,8) and p.x in range(10,20):p=Vector2i(14,8)
				if p.y in [10,11] and p.x in range(7,11):p=Vector2i(9,9)
				if p.y in [10,11] and p.x in range(19,23):p=Vector2i(20,9)
			if room==3 and not sign_hit and p.y in range(4,7) and (p.x in range(4,9) or p.x in range(17,22)):p=Vector2i(6 if p.x<10 else 19,6)
			var code=g.port.tile(room,p)
			interact=code in g.port.HINTS or code in ["T","V","F"]
		elif room:
			if p.y<=7 and p.x in range(10,20):p=Vector2i(15,8)
			interact=p in [Vector2i(8,9),Vector2i(21,10),Vector2i(15,8),Vector2i(15,13)]
		else:
			if not g.zone and p.y in range(3,7) and (p.x in range(4,9) or p.x in range(12,17)):
				p=Vector2i(6 if p.x<10 else 14,7)
			if g.zone in [0,1] and p.x==25 and p.y in range(5 if g.zone else 7,8 if g.zone else 10):p.y=7 if g.zone else 9
			if not g.zone:interact=p in [Vector2i(6,7),Vector2i(14,7),Vector2i(12,8),Vector2i(25,9),g.port.ENTRY]
			if g.zone==1:interact=p in [Vector2i(6,11),Vector2i(25,7)]
			if g.zone>=2:
				for dy in ([0] if precise else [0,1,2]):
					if g.story.tile(g.zone,p+Vector2i(0,dy)) in ["N","H","B","L"]:
						p.y+=dy
						interact=true
						break
			if g.realm.trainers.has(g.zone):
				var t=g.realm.trainers[g.zone]
				if Rect2(Vector2(t)*16-Vector2(0,20),Vector2(16,36)).has_point(screen-camera):
					p=t
					interact=true
	if not bounds.has_point(p):cancel();return
	target=p
	find_path(g,p)
func find_path(g,p):
	var bounds=Rect2i(0,0,30,17)
	var adjacent=interact and g.blocked(p)
	var queue=[g.pos]
	var prev={g.pos:g.pos}
	var cost={g.pos:0}
	var cfg=g.db.d.guidance[0]
	while queue.size():
		var k=0
		for i in range(1,queue.size()):
			if cost[queue[i]]<cost[queue[k]]:k=i
		var v=queue.pop_at(k)
		if v==p or (adjacent and v.distance_to(p)==1):
			while v!=g.pos:
				route.push_front(v-prev[v])
				v=prev[v]
			busy=true
			return
		for d in g.realm.DIRS:
			var q=v+d
			if not bounds.has_point(q) or g.blocked(q):continue
			var score=cost[v]+(cfg.grass_cost if not g.story.quiet and g.grass(q) else cfg.road_cost)
			if not cost.has(q) or score<cost[q]:
				cost[q]=score
				prev[q]=v
				if q not in queue:queue.append(q)
	cancel()
	g.msg("无法到达，试试附近的入口。")
func advance(g):
	if route.size():
		var before=g.pos
		g.World.walk(g,route.pop_front())
		if g.mode in ["battle","dialog"]:g.guide.suspend(g)
		elif g.mode!="map":cancel()
		elif before==g.pos:
			route=[]
			find_path(g,target)
		return
	var old=g.guide.node(g)
	if exit_dir!=Vector2i.ZERO:g.World.walk(g,exit_dir)
	elif interact:
		targeted=true
		if target!=g.pos:g.face=target-g.pos
		g.World.interact(g)
	cancel()
	g.guide.finish(g,old)
func mouse(g,e):
	var p=e.position
	if g.mode=="atlas" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		g.guide.scale_map(g,1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1,p)
		return 0
	if e.button_index==MOUSE_BUTTON_RIGHT:
		if g.guide.waiting:g.guide.stop();return 0
		if busy:cancel();g.guide.stop();return 0
		return KEY_ESCAPE
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if g.mode in ["tracking","team","bag","shop","skills","dex","quests","travel"]:return KEY_UP if e.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_DOWN
		return 0
	if e.button_index!=MOUSE_BUTTON_LEFT:return 0
	if g.mode=="options" and Rect2(256,216,192,26).has_point(p):return KEY_T
	if g.mode in ["title","options"]:
		for i in 4:
			if Rect2(256,76+i*35,192,30).has_point(p):
				if g.choice!=i:confirm=false
				g.choice=i
				return KEY_ENTER
		return 0
	if g.mode=="pick":
		if p.y<28:return KEY_F6
		for i in 3:
			if Rect2(42+i*136,70,124,150).has_point(p):g.choice=i;return KEY_ENTER
		return 0
	if g.mode=="tracking":
		for i in 3+g.guide.stages.size():
			if Rect2(24,36+i*20,432,20).has_point(p):g.guide.track(g,i);return 0
		return KEY_ESCAPE
	if g.mode=="map":
		g.guide.stop()
		if Rect2(5,29,165,21).has_point(p):g.guide.track(g,g.guide.tracked);return 0
		if Rect2(170,29,40,21).has_point(p):return KEY_V
		if Rect2(354,29,121,16).has_point(p):return KEY_G
		if g.guide.mini and Rect2(380,48,90,51).has_point(p):
			var tile=Vector2i((p-Vector2(380,48))/3)
			plan(g,camera+Vector2(tile*16)+Vector2(8,10),true)
			return 0
		if p.y>=244:return BUTTONS[clampi(int(p.x/60),0,7)]
		if p.y<28:return KEY_F6
		plan(g,p)
		return 0
	if g.mode=="tune":
		for i in 3:
			if Rect2(99+i*96,95,89,49).has_point(p):g.choice=i;return KEY_ENTER
		return 0
	if g.mode=="atlas":
		if p.y<42:
			if p.x>=430:return KEY_ESCAPE
			if p.x>=382:g.guide.scale_map(g,1)
			elif p.x>=332:g.guide.scale_map(g,-1)
			elif p.x>=250:g.guide.zoom=100;g.guide.pan=Vector2.ZERO
			return 0
		for i in 4:
			if Rect2(11+i*116,202,110,22).has_point(p):
				g.guide.start(g,[[-3,-11,-12,-13][i],g.guide.data.harbors[i]])
				return 0
		for id in g.realm.coords.size():
			if p.y<197 and g.guide.cell(g,id).has_point(p):
				var cfg=g.db.d.guidance[0]
				g.guide.start(g,[id,[cfg.field_x,cfg.field_y] if id>=2 else [cfg.hub_x,cfg.hub_y]])
				return 0
		g.guide.drag=true
		g.guide.anchor=p
		return 0
	if g.mode in ["team","bag","shop","skills","dex","quests","travel"]:
		if p.y>=230:return KEY_ESCAPE
		if p.x<180:
			var base=clampi(g.choice-3,0,maxi(0,g.size_of()-7))
			for i in 7:
				if Rect2(21,51+i*24,156,24).has_point(p) and base+i<g.size_of():
					g.choice=base+i
					g.note=""
					evolved=false
			return 0
		if g.mode=="shop":return g.sea.mouse(g,e)
		if g.mode=="skills":
			for i in 4:
				if Rect2(192+131*(i%2),76+i/2*32,128,30).has_point(p):g.slot=i;return KEY_ENTER
		if g.mode=="dex":evolved=not evolved;return 0
		if g.mode=="bag" and p.y>=194:return KEY_U if p.x<320 else KEY_R
		if g.mode=="team" and p.y>=194:return KEY_ENTER if p.x<320 else KEY_K
		if g.mode in ["travel","quests"]:return KEY_ENTER
		return 0
	return g.sea.mouse(g,e)
