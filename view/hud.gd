extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
const INK2="254159"
const TURQUOISE="77ddd2"
const ORANGE="ff9770"
const LINE="4b6981"
const EDGES=["X","A","B","C","D","S","Y","T","V","R"]
var regions={}
var time:
	get:return g.t if g.ui.motion else 0.0

func draw():
	if g.ui.busy:route()
	status()
	directives()
	if g.guide.mini:radar()
	if g.guide.receipt:receipt()
	hints()
	for i in g.ui.BUTTONS.size():
		var rect=Layout.dock(i)
		var x=int(rect.position.x)
		var hover=hot(rect)
		r(x,244,rect.size.x,26,"385d71" if hover else INK if i%2==0 else "223e54")
		r(x,244,rect.size.x,1,GOLD if hover else "537386")
		r(x,246,1,21,"152d42")
		keycap(g.ui.HOTKEYS[i],x+3,260,19)
		var pinned=g.work.plan>=0 and g.ui.BUTTONS[i]==KEY_C
		label(g.ui.LABELS[i],x+37,261,10,GOLD if hover or pinned else PAPER,true)

func hot(rect):return rect.has_point(g.ui.pointer)

func status():
	var w=g.realm
	var node=g.guide.node(g)
	var location=g.guide.place(g,node)
	var u=g.lead()
	var hp=g.db.stat(u,0)
	var level=float(u.hp)/hp
	var tint="56d4a2" if level>0.5 else "ffbb5a" if level>0.2 else "ff7457"
	banner(4,4,247,22,INK,"5a8891")
	var color=g.guide.data.colors[node] if node>=0 else "95c9eb"
	r(6,6,78,18,GOLD if hot(Layout.HUD_PLACE) else color)
	fit(location,45,18,75,9,INK,true)
	fit(g.db.title(u)+" L"+str(g.db.battle_level(u)),90,18,82,9,GOLD if hot(Layout.HUD_LEAD) else PAPER)
	meter(173,11,31,7,level,"526973",tint)
	fit("%d/%d"%[u.hp,hp],226,18,41,8,tint if level<=0.2 else PAPER,true)
	banner(254,4,222,22,INK,"5a8891")
	fit("伙伴 "+str(g.units.size()),259,18,34,8,GOLD if hot(Layout.HUD_PARTY) else PAPER)
	for i in 2:
		var px=298+i*13
		r(px-4,11,9,7,LINE)
		r(px-3,10,7,9,LINE)
		r(px-2,9,5,11,LINE)
		if i<g.badges:
			r(px-3,11,7,7,GOLD)
			r(px-2,10,5,9,GOLD)
			r(px-1,12,3,6,INK)
			r(px-2,13,5,3,INK)
			r(px,12,1,3,PAPER)
	r(319,8,1,13,LINE)
	r(325,11,7,8,"f38f40")
	r(324,12,9,6,GOLD)
	r(325,10,7,8,GOLD)
	r(327,12,3,5,"d78539")
	r(326,11,3,1,PAPER)
	fit(str(g.coins),336,18,42,9,PAPER if hot(Layout.HUD_COINS) else GOLD)
	r(380,8,1,13,LINE)
	var climate=w.local_weather(g)
	if climate=="洞":climate="地下"
	if climate=="内":climate="室内"
	var sky="b3bef9" if w.night() else GOLD
	if w.night():
		oval(389,14,5,5,sky)
		oval(391,12,4,4,INK)
	else:
		star(389,14,sky)
		oval(389,14,3,3,sky)
	fit("%d日 %s %s"%[w.day,w.clock_text(),climate],397,18,74,8,GOLD if hot(Layout.HUD_TIME) else PAPER)
	if g.save_notice>0 and not g.save_error:r(415,23,58,1,MINT)

func command(rect,title,fill,fg=INK):
	var x=rect.position.x
	var y=rect.position.y
	var w=rect.size.x
	var h=rect.size.y
	var hover=hot(rect)
	r(x+2,y+2,w-3,h,"16273a44")
	r(x+1,y,w-2,h,GOLD if hover else fill)
	r(x,y+1,w,h-2,GOLD if hover else fill)
	fit(title,x+w/2,y+13,w-4,9,INK if hover else fg,true)

func directives():
	var nav=g.guide
	var goal=nav.summary(g,nav.tracked)
	if goal=="已完成":goal="查看其他旅途目标"
	if g.omen>=0:
		var o=g.db.d.omens[g.omen]
		goal=g.db.d.spirits[o.species].name+" · "+g.gate(o)
	var rect=Layout.HUD_TRACK
	var c=GOLD if hot(rect) else INK
	r(4,28,117,20,c)
	r(6,48,114,2,"172d4260")
	star(13,38,INK if hot(rect) else GOLD)
	var ink=INK if hot(rect) else GOLD
	if view.width(goal,9)>96 and " · " in goal:
		var detail=goal.split(" · ",true,1)
		fit(detail[0],21,36,96,8,ink)
		fit(detail[1],21,46,96,8,INK if hot(rect) else PAPER)
	else:fit(goal,21,41,96,9,ink)
	command(Layout.HUD_TOWER,"F 钟塔","bdb5ed")
	command(Layout.HUD_TASK,"V 任务",GOLD)
	command(Layout.HUD_MYTH,"Y 异闻",TURQUOISE)
	command(Layout.HUD_QUIET,"R 避敌" if not g.story.quiet else "R 避敌中",INK if not g.story.quiet else "adf1d4",PAPER if not g.story.quiet else INK)
	command(Layout.HUD_REST,"T 休整",INK,PAPER)
	command(Layout.HUD_ATLAS,"G 路网",INK,PAPER)
	command(Layout.HUD_MINI,"N 小地图",INK,TURQUOISE if nav.mini else PAPER)
	if g.records.pin>=0:
		var f=g.db.dex[g.records.pin]
		var local=g.db.habitats[f.family].any(func(h):return not h.has("tower") and h.node==nav.node(g))
		var info=" · 本地" if local else " · 标记"
		if f.family in g.db.fossils:info=" · 复原"
		elif g.db.tracking(g,nav.node(g))==f.family:info=" · 笛 %d%%"%g.db.d.survey[0].share
		command(Layout.HUD_PIN,"U  "+f.name+info,"295467" if local else INK,MINT if local else PAPER)

func receipt():
	var nav=g.guide
	var id=nav.receipt.front()
	banner(6,171,191,44,INK,"5da596")
	fit("已到账  ·  "+nav.title(g,id),14,188,175,10,GOLD)
	fit(nav.loot(g,id),14,203,175,9,PAPER)
	meter(12,209,179,2,nav.left*1000/g.db.d.atlas[0].receipt_ms,"466375",GOLD)

func message_area(w,prompt):
	var area=Rect2(240-w/2,196 if prompt else 220,w,21)
	var feet=Vector2(g.pos)*16+Vector2(8,15)+g.ui.camera
	var player=Rect2(feet-Vector2(11,29),Vector2(22,32))
	if not player.intersects(area):return area
	# Put an arrival message under the travel bar, away from the doorway.
	area.position.y=52
	if g.records.pin>=0 and area.intersects(Layout.HUD_PIN):area.position.y=72
	if g.guide.mini and area.intersects(Layout.radar(g)):area.position.y=ceilf(Layout.radar(g).end.y)+3
	return area

func hints():
	var action=g.World.focus(g)
	var prompt=""
	var extra=""
	if g.ui.busy:
		prompt="Esc   停止寻路"
		var dest=g.guide.destination
		if dest and dest[0]!=g.guide.node(g):prompt+=" · "+g.guide.place(g,dest[0])
	elif action:prompt="E   "+action[0]
	if g.save_error:extra="进度未能写入，请检查磁盘后按 F5 重试"
	elif g.timer>0:extra=g.note
	elif not prompt:
		if g.realm.room in [4,5]:
			var pool=[]
			for row in g.db.d.caves:
				if row.room==g.realm.room:pool.append(g.db.d.spirits[row.species].name)
			extra="洞穴伙伴   "+"  /  ".join(pool)+("  ·  避敌中" if g.story.quiet else "")
		elif g.zone==g.db.monsoon.entry and g.badges and not g.monsoon.met:
			extra="古铃南侧的竹筏通往青篁渡    ·    V 第八页追踪织雨"
		elif g.zone==g.db.tour.entry and g.badges and not g.tour.met:
			extra="北岸渡船前往鸣汐埠    ·    V 第七页追踪极光巡演"
		elif g.zone==g.db.sand.entry and g.badges and not g.sand.met:
			extra="北坡驼队通往杏灯驿    ·    V 第六页追踪逐星沙海"
		elif g.zone==g.db.river.entry and g.badges and not g.river.met:
			extra="湖边乌篷船通往洄音埠    ·    V 第五页追踪洄游"
		elif g.realm.room>=g.db.rail.origin:extra=g.museum.hint(g)
		elif g.zone>=g.db.mail.origin:
			if g.work.lure_until>g.records.steps:extra="苇叶香还可持续 %d 步"%(g.work.lure_until-g.records.steps)
		elif g.realm.room>=11:extra="靠近鱼群按 E 垂钓   ·   南侧返航   ·   L 航程"
		elif g.grass(g.pos) and not g.badges and g.units.size()<g.db.d.guidance[0].party:
			extra="按 R 关闭避敌，才能在草丛遇到伙伴" if g.story.quiet else "在草丛里走动遇敌    ·    削弱后收服    ·    T 休整回血"
	if not prompt and not extra and g.work.plan>=0:extra=g.work.summary(g)
	if prompt:
		var rect=Layout.HUD_FOCUS
		banner(157,218,166,23,GOLD if hot(rect) else INK,GOLD)
		fit(prompt,240,233,156,10,INK if hot(rect) else GOLD,true)
	if extra:
		if prompt and g.guide.receipt.size() and not g.save_error:return
		var w=clampi(ceili(view.width(extra,9))+24,145,458)
		var y=message_area(w,prompt!="").position.y
		banner(240-w/2,y,w,21,"853949" if g.save_error else INK,ORANGE if g.save_error else LINE)
		fit(extra,240,y+14,w-16,9,PAPER,true)

func route():
	var point=g.pos
	var n=g.ui.route.size()
	for i in n:
		point+=g.ui.route[i]
		var at=Vector2(point*16)+Vector2(8,8)+g.ui.camera
		var x=at.x
		var y=at.y
		var c=PAPER if i%5==int(time*7)%5 else GOLD
		if i==n-1:
			for d in g.realm.DIRS:
				r(x+4*d.x-1,y+4*d.y-1,3,3,INK)
				r(x+4*d.x,y+4*d.y,1,1,c)
			star(x,y,c)
		else:
			r(x-2,y-1,5,3,"203449ca")
			r(x-1,y-2,3,5,"203449ca")
			r(x-1,y-1,3,3,c)

# Static map pixels are baked on first visit. Only the player, wandering
# townsfolk, objective and path change each frame.
func radar_texture(node):
	if node in regions:return regions[node]
	var map=Image.create(90,51,false,Image.FORMAT_RGB8)
	for y in 17:
		for x in 30:
			var p=Vector2i(x,y)
			var c=g.realm.ground(node,p) if node>=0 else g.port.tile(-node,p) if node<=-3 else "#" if g.realm.interior_wall(p) else "."
			var color="96ce86" if node>=g.db.monsoon.origin else "a6d7ed" if node>=g.db.tour.origin else "d39761" if node>=g.db.sand.origin else "91bf9c" if node>=0 or node in [-3,-6] else "c6aa93" if node in [-4,-5,-8] else "e1d09f"
			match c:
				"#","h","f","s":color="354f63"
				"~":color="407aaa"
				"p","=":color="f2da9e"
				":":color="c9f0d5"
				"g":color="328055"
				"H","Z":color="ebf6dd"
				"S":color="4a5770"
				"N","L","A","B","K","F","Q","1","2","3","J","I":color=ORANGE
			if node<=-3 and c in EDGES:color=TURQUOISE
			if node==g.db.monsoon.entry and c=="J":color=GOLD
			if node==g.db.tour.entry and c=="P":color=MINT
			if node==g.db.sand.entry and c=="E":color="ffb958"
			if node<=-g.db.sand.origin and c=="D":color=MINT
			if node==g.db.rail.entry and c=="R":color="ffb958"
			if node>=g.db.mail.origin:
				if c in ["I","K"]:color=GOLD
				if c in ["X","Y","D","O","U","V"]:color=TURQUOISE
				if c in ["W","u","v","w"]:color=GOLD
				if c in ["a","b","c"]:color="fffdb2"
				if c=="L":color="ffb958"
			elif node<=-g.db.mail.origin and c in ["W","G","U","J","Z"]:color=ORANGE
			if node in [-2,-1]:
				if p in [Vector2i(8,9),Vector2i(21,10),Vector2i(15,8)]:color=ORANGE
				if p==Vector2i(15,13):color=TURQUOISE
			if not node and p in [Vector2i(6,7),Vector2i(14,7),g.port.ENTRY]:color=TURQUOISE
			if node>=0 and p in g.realm.routes[node] and (x==0 or x==29 or y==0 or y==16):color=TURQUOISE
			map.fill_rect(Rect2i(x*3,y*3,3,3),Color(color))
	regions[node]=ImageTexture.create_from_image(map)
	return regions[node]

var radar_origin=Vector2.ZERO
func mark(cell,color,edge=""):
	var x=radar_origin.x+cell.x*3
	var y=radar_origin.y+cell.y*3
	if edge:r(x-1,y-1,5,5,edge)
	r(x,y,3,3,color)

func radar():
	var nav=g.guide
	var node=nav.node(g)
	var bounds=Layout.radar(g)
	radar_origin=bounds.position
	var dx=radar_origin.x
	var dy=radar_origin.y
	r(dx-2,dy,94,53,INK)
	r(dx-1,dy+53,93,2,"142a4244")
	view.draw_texture(radar_texture(node),bounds.position)
	if node in [0,-3]:
		var first=0 if not node else 4
		for i in range(first,first+4):mark(g.port.at(i),ORANGE)
	if node in g.realm.trainers:
		mark(g.realm.trainers[node],MINT if node in g.realm.defeated else "ee5b52",INK)
	if node>=2:
		for p in g.db.sites[node]:
			var row=g.db.sites[node][p]
			if g.gate(row)=="可以赴约":mark(p,"eeb7ff",INK)
	var target=null
	if g.ui.busy:
		var cursor=g.pos
		for step in g.ui.route:
			cursor+=step
			r(dx+1+cursor.x*3,dy+1+cursor.y*3,2,2,"ffebac")
		target=g.ui.target
	else:
		var a=g.myths.destination(g,g.db.d.omens[g.omen]) if g.omen>=0 else nav.next(g,nav.tracked)
		if a and a[0]==node:target=nav.point(g,node,a[1])
	if target!=null and g.ui.navigator.bounds.has_point(target):
		var x=dx+1+target.x*3
		var y=dy+1+target.y*3
		var side=3 if sin(time*5)>0 else 4
		for d in g.realm.DIRS:r(x+d.x*side-1,y+d.y*side-1,3,3,GOLD)
		mark(target,GOLD,INK)
	if hot(bounds):
		var tile=Vector2i((g.ui.pointer-bounds.position)/3)
		mark(tile,PAPER,"32586b")
	mark(g.pos,PAPER,INK)
