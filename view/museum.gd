extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
const RUST="994632"
const TEAL="206660"
const OAK="ab6651"
const EDGE="503643"
const CREAM="eed8a6"
var book:
	get:return g.museum
var db:
	get:return g.db
var windows={}
var objects={}
var time:
	get:return view.animation_time

# Every window uses the panorama of the area on the other side of the door.
func back_wall(z,c):
	var night=g.realm.night()
	var rail=z<db.river.origin
	var trim=Color(c.bark)
	var shade=Color(c.cliff)
	var accent=Color(c.bloom)
	r(0,0,480,270,"172439")
	for i in 16:
		r(42+i*25,36,23,192,"1e2e43")
		r(44+i*25,43,1,180,"25384b")
	for x in [64,405]:
		r(x,33,11,191,"0f1e31")
		r(x+1,40,3,172,"405164")
		for y in [69,156,208]:r(x-3,y,17,4,"384356")
	r(76,45,328,182,"101c30")
	r(80,48,320,174,trim)
	r(84,51,312,43,Color(c.ground).darkened(0.12))
	for i in 19:
		var x=87+i*16
		r(x,50,2,44,trim.lightened(0.15))
		r(x+2,50,1,44,CREAM)
		r(x+5,53,9,32,Color(c.ground))
		r(x+6,54,1,31,"fff7d850")
	r(80,87,320,6,trim)
	r(80,87,320,1,CREAM)
	r(164,50,152,40,EDGE)
	r(166,51,148,37,OAK)
	if not windows.has(z):windows[z]=load(view.landscape_battle.scenery_path(z))
	if windows[z]:
		view.draw_texture_rect_region(windows[z],Rect2(169,52,142,34),Rect2(163,28,142,34),Color("737fca") if night else Color.WHITE)
	if night:
		for k in 6:
			var sx=176+k*24
			if sin(time*1.6+k*17)>0.1:star(sx,56+posmod(k*7,21),"fdf3ab")
	r(168,61,144,2,trim)
	for x in [169,194,224,254,284,308]:
		r(x,51,3,37,trim)
		r(x+2,52,1,34,CREAM)
	for side in 2:
		for i in 6:
			var x=162+i*3 if not side else 315-i*3
			r(x,49,3,37-i*4,shade if i%2 else shade.lightened(0.2))
			r(x,84-i*4,3,2,accent)
		var left=96 if not side else 319
		r(left,56,65,27,shade)
		r(left+1,57,63,25,trim)
		r(left+2,58,61,22,Color(c.trail))
		for i in 6:
			var x=left+6+i*9
			r(x,58,4,20,Color(c.ground))
			if i%2==side:
				r(x-1,58,6,14,shade)
				r(x,69,4,1,Color(c.tip))
				r(x+1,63,2,5,accent)
				r(x,64,4,3,accent)
		scenery(52,9,151 if not side else 329,89)
		for k in [16,11,6]:oval(151 if not side else 329,79,k,k,"ffda5533")
	r(161,86,158,4,CREAM)
	r(161,88,158,2,OAK)
	r(82,92,316,124,trim.darkened(0.2))
	for i in 15:
		var y=94+i*8
		var color=Color(c.trail).lerp(Color(c.ground),0.23+0.1*posmod(i*7+z,4))
		r(93,y,294,7,color)
		r(93,y,294,1,color.lightened(0.19))
		for k in 6:
			var x=95+posmod(k*55+i*19,283)
			r(x,y,1,7,trim.lightened(0.13))
			r(x+2,y+1,1,1,trim)
			r(x+7,y+4,7,1,"93482b38")
	for i in 2:
		var x=80+i*304
		r(x,49,16,166,EDGE)
		r(x+2,49,12,166,trim)
		r(x+4,50,3,163,OAK)
		for y in [52,90,134,175,206]:
			r(x,y,16,5,shade)
			r(x+1,y,14,1,Color(c.tip))
	# Woven carpet and the brass-edged sill share the room palette.
	var left=191 if rail else 183
	var width=480-left*2
	var base=shade.lerp(Color("455b79") if rail else Color("347a76"),0.5)
	for i in range(left,480-left,4):
		r(i,115,2,79,CREAM)
	r(left,118,width,73,trim)
	r(left+1,119,width-2,71,base)
	r(left+4,122,width-8,65,Color(c.tip))
	r(left+5,123,width-10,63,base.lightened(0.12))
	for i in 7:
		for x in [left+8,470-left]:
			r(x,126+i*9,2,3,accent)
			r(x-1,127+i*9,4,1,CREAM)
	for i in 6:
		var w=16-i*3
		var h=1+i*2
		for lift in [-1,1]:r(240-w,156+lift*h,w*2,2,base.darkened(0.09))
	var weave=book.row_at(g).pattern
	for n in weave.length():
		if weave[n]==".":continue
		r(231+n%9*2,147+n/9*2,2,2,Color(c.tip).lerp(base,0.25) if weave[n]=="o" else Color(c.ground).lerp(base,0.4))
	for x in [211,268]:star(x,156,Color(c.tip))
	r(79,208,322,12,EDGE)
	r(80,209,320,7,trim)
	r(80,209,320,2,OAK)
	for x in range(84,400,16):r(x,213,1,3,EDGE)

func props(z):
	if objects.has(z):return objects[z]
	var items=[]
	for y in range(6,14):
		for x in range(6,24):
			var p=Vector2i(x,y)
			var code=g.port.tile(z,p)
			if code in "WGJUXD" or (code=="f" and y<13):items.append([p,code])
	objects[z]=items
	return items

func cue(x,y,target,text,seen):
	if not g.ui.markers:return
	var area=Rect2(x-14,y-14,28,13)
	var foot=Vector2(g.pos*16)+Vector2(8,15)
	if area.intersects(Rect2(foot-Vector2(9,26),Vector2(18,27))):return
	banner(x-14,y-14,28,13,TEAL if seen else INK,MINT if seen else GOLD)
	label(text,x,y-4,8,PAPER if seen else GOLD,true)
	g.ui.signs.push_front([area,target])

func exhibit(row,c,point,kind):
	var x=point.x*16+8
	var y=point.y*16+15
	var id=row.id
	var width=20
	var height=23
	if kind=="f":
		if row.zone>=db.monsoon.origin:
			if point.y==6 and point.x in [7,22]:return
			var index=row.zone-db.monsoon.origin
			var object=(8+(index+point.x+point.y)%8) if point.y!=6 else (9 if point.x==6 else 14)
			scenery(133,object,x,y)
			return
		if point.y==6:
			if point.x in [6,23]:
				var item=row.west if point.x==6 else row.east
				if row.zone>=db.tour.origin:
					scenery(91,row.zone-db.tour.origin if point.x==6 else 6,x,y)
					return
				if row.zone>=db.sand.origin:
					scenery(73,8+(row.id+point.x)%8,x,y)
					return
				scenery(52,item,x+(8 if point.x==6 else -8),y,Color.WHITE,point.x==23)
			if point.x in [11,18]:scenery(52,row.left_vase if point.x==11 else row.right_vase,x,y)
		elif point.y==12:
			scenery(52,10 if point.x in [6,23] else 9,x,y)
		else:
			r(x-7,y-8,14,8,EDGE)
			r(x-6,y-7,12,5,OAK)
			r(x-6,y-7,12,1,CREAM)
			r(x-4,y-15,9,8,c.cliff)
			star(x,y-12,c.tip)
		return
	oval(x,y-1,12,3,"41263b55")
	match kind:
		"X":
			r(x-13,y-15,26,20,EDGE)
			r(x-11,y-15,22,20,c.cliff)
			for i in 4:
				r(x-10,y-15+i*5,20,3,"bb7855")
				r(x-10,y-15+i*5,20,1,"f2c387")
			for i in 4:r(x-4+i,y-10+i,9-i*2,2,PAPER)
			width=24
			height=15
		"D":
			if row.zone>=db.monsoon.origin:
				height=24
				width=24
				scenery(133,13,x,y)
				cue(x,y-height,point,"精绣",g.monsoon.expert(row.zone-db.monsoon.origin))
			elif row.zone>=db.tour.origin:
				height=24
				width=22
				scenery(91,7,x,y)
				cue(x,y-height,point,"编曲",false)
			else:
				width=29
				height=39
				scenery(73,10,x,y)
				if g.sand.jobs[row.zone-db.sand.origin]==2:
					for i in 4:star(x-10+i*6,y-5-posmod(int(12*time)+i*5,21),MINT)
				cue(x,y-height,point,"复原",g.sand.jobs[row.zone-db.sand.origin]==3)
		"G":
			view.actors.actor(x,y,true,"",-1,row)
			height=26
			cue(x,y-height-1,point,"已印" if book.done(id) else "辨认" if book.stages[id]==book.READY else "馆员",book.done(id))
		"J":
			scenery(52,12,x,y)
			cue(x,y-height,point,"笔记",book.evidence(id,book.NOTES))
		"U":
			scenery(52,11,x,y)
			cue(x,y-height,point,"印台",book.done(id))
		"W":
			width=26
			height=33
			r(x-12,y-8,24,9,EDGE)
			r(x-11,y-6,22,5,c.bark)
			r(x-5,y-5,10,3,CREAM)
			r(x-13,y-9,26,3,EDGE)
			r(x-12,y-9,24,2,c.tip)
			souvenir(id,x,y-8)
			if not book.evidence(id,book.OBJECT) and fposmod(time+id,2.0)<0.8:star(x+10,y-28,GOLD)
			cue(x,y-height,point,"展品",book.evidence(id,book.OBJECT))
	view.port_view.hit(Vector2(x,y),width,height,point)

func souvenir(id,x,y):
	if id+db.rail.origin>=db.monsoon.origin:scenery(133,id+db.rail.origin-db.monsoon.origin,x,y)
	elif id+db.rail.origin>=db.tour.origin:scenery(91,id+db.rail.origin-db.tour.origin,x,y)
	elif id+db.rail.origin>=db.sand.origin:scenery(73,id+db.rail.origin-db.sand.origin,x,y)
	else:scenery(53,id,x,y)

func indoor(feet):
	view.offset=Vector2.ZERO
	var z=g.realm.room
	var row=book.row_at(g)
	var colors=db.d.harbor[z]
	back_wall(z,colors)
	for obj in props(z):exhibit(row,colors,obj[0],obj[1])
	view.person(feet.x,feet.y)
	if g.mode=="map":
		var px=33 if row.id%2 else 446
		banner(px-17,116,34,62,"283f58",colors.tip)
		souvenir(row.id,px,144)
		label("集印",px,157,9,GOLD,true)
		label("%d/%d"%[book.count(),book.stages.size()],px,170,8,PAPER,true)
		g.ui.signs.append([Rect2(px-17,116,34,62),g.guide.point(g,-z,"U")])

func header(title,summary):
	r(0,0,480,270,"162d45")
	for i in 20:
		r(i*24,0,1,270,"1a344c")
		star(7+i*37,23+posmod(i*37,242),"3f5c68")
	banner(10,30,460,213,PAPER,"deb676")
	label(title,17,21,13,GOLD)
	fit(summary,133,21,190 if g.mode=="album" else 255,10,MINT)
	if g.mode=="album":chip("V 任务",329,9,70,"42667b",PAPER,9)
	chip("Esc   返回",405,9,62,"42667b",PAPER,9)

func action(a,name,active=true,main=false):
	var hot=a.has_point(g.ui.pointer)
	var bg=GOLD if hot or main else INK if active else "d5cdb3"
	banner(a.position.x,a.position.y,a.size.x,a.size.y,bg,"b9824f" if main else "548579" if active else "baa987")
	fit(name,a.get_center().x,a.get_center().y+4,a.size.x-6,10,INK if hot or main or not active else PAPER,true)

func album():
	var row=db.d.exhibits[book.page]
	var id=row.id
	var z=row.zone
	var complete=book.done(id)
	var zone=db.d.zones[z]
	header("风物集印册","岭%d  河%d  沙%d  雪%d  谷%d"%[g.Progress.goal(g,{"condition":"岭馆"}),g.Progress.goal(g,{"condition":"河馆"}),g.Progress.goal(g,{"condition":"沙馆"}),g.Progress.goal(g,{"condition":"雪馆"}),g.Progress.goal(g,{"condition":"山馆"})])
	label("山河拾遗",20,46,10,RUST)
	fit("已集印 %d / %d"%[book.count(),book.stages.size()],118,46,97,9,TEAL)
	for a in db.d.exhibits:
		var cell=Layout.stamp(a.id)
		var p=cell.position
		var paid=book.done(a.id)
		var chosen=id==a.id
		var color="baddca" if paid else "ead9b7" if a.id<db.d.railstops.size() else "d6e3df"
		if chosen or cell.has_point(g.ui.pointer):color="ffdc84" if chosen else "ffeab7"
		banner(p.x,p.y,cell.size.x,cell.size.y,color,RUST if chosen else TEAL if paid else "b89469")
		fit("%02d"%(a.id+1),p.x+16,p.y+10,24,8,TEAL,true)
		if paid:star(p.x+31,p.y+6,"a7463e")
		elif book.stages[a.id]:star(p.x+31,p.y+6,TEAL)
		fit(db.d.zones[a.zone].name,p.x+20,p.y+20,38,8,INK,true)
	r(228,39,1,195,"d8bc8e")
	fit("%02d   %s"%[id+1,row.name],238,51,165,13,INK)
	chip("已集印" if complete else "未集印",411,39,49,TEAL if complete else "e7cf9d",PAPER if complete else INK)
	fit(g.port.NAMES[z]+"   ·   "+row.npc,239,68,219,10,TEAL)
	for i in 2:
		var bit=book.OBJECT if not i else book.NOTES
		var found=book.evidence(id,bit)
		var y=75+i*47
		r(237,y,225,44,"e6edda" if found else "eee1c5")
		r(237,y,3,44,TEAL if found else "c19664")
		label(("观察笔记" if i else row.landmark)+("   ·   已读" if found else "   ·   未读"),245,y+12,9,TEAL if found else RUST)
		var detail=(row.hint if i else row.text) if found else ("翻阅摊开的笔记，找出它的习性。" if i else "在展台上寻找星灵到访的痕迹。")
		paragraph(detail,245,y+26,211,12,9,INK)
	var message=""
	if complete:message="来客是"+db.d.spirits[row.species].name+"，印记已收录。"
	elif zone.badges>g.badges:message="收集 %d 枚徽章后开放。V 追踪主线。"%zone.badges
	elif g.post.gate(g,z) and z>=db.monsoon.origin:message="出发后会先带你接通沿途兽径。"
	elif g.post.gate(g,z) and z>=db.tour.origin:message="出发后会先带你完成沿途首演。"
	elif g.post.gate(g,z) and z>=db.sand.origin:message="出发后会先带你发掘驼道上的遗迹。"
	elif g.post.gate(g,z):message="V 追踪查线，通车后前往。" if z<db.river.origin else "出发后会先带你去上游调好水闸。"
	else:message="线索齐了，找馆员辨认来访者。" if book.stages[id]==book.READY else "按 E 自动前往下一条线索。"
	fit(message,239,183,220,10,TEAL)
	fit(("已领取" if complete else "初次集印")+"    "+db.d.items[row.item].name+" ×%d"%row.amount,239,202,218,10,RUST)
	action(Layout.SEAL_GO,"E  重访" if complete else "E  前往",true,true)
	action(Layout.SEAL_DEX,"I 图鉴",complete)
	action(Layout.SEAL_REWARDS,"J 奖励")
	fit(book.feedback if book.feedback else "方向键 选择      Tab 切换线路      V 旅行任务      点击印记查看线索      O 返回",240,260,455,10,GOLD if book.feedback else PAPER,true)

func identify():
	var row=book.row_at(g)
	header("认出小访客",g.port.NAMES[row.zone]+"    ·    "+row.name)
	for i in 2:
		var y=39+i*34
		chip("笔记" if i else "展品",20,y+4,37,TEAL if i else RUST,PAPER,9)
		paragraph(row.hint if i else row.text,65,y+13,386,13,10,INK)
	for i in book.options.size():
		var id=book.options[i]
		var s=db.d.spirits[id]
		var a=Layout.candidate(i)
		var p=a.position
		var center=a.get_center().x
		var chosen=book.answer==i or a.has_point(g.ui.pointer)
		var wrong=book.wrong==i
		banner(p.x,p.y,143,109,"e6d5c0" if wrong else "ffe599" if chosen else "daebdf",RUST if wrong else "b88444" if chosen else TEAL)
		keycap(str(i+1),p.x+6,p.y+16,16)
		fit(g.db.types(id),center+7,p.y+16,84,9,TEAL,true)
		oval(center,p.y+75,44,5,"4136372b")
		thumbnail(id,center-28,p.y+54,0.65)
		thumbnail(id,center+27,p.y+50,0.8,true)
		fit(s.name+"  /  "+s.evolved,center,p.y+97,134,10,RUST if wrong else INK,true)
	fit(book.feedback if book.feedback else row.npc+"想知道，哪一家星灵来过这里？",240,235,432,10,RUST if book.feedback else TEAL,true)
	label("←  → 选择      E 确认      数字 1 到 3 或点击作答      认错可以重试",240,260,10,PAPER,true)

func stamp_reward():
	var row=book.row_at(g)
	var id=row.species
	var travel=clampf((g.t-book.sealed_at)*1000.0/db.d.exploration[0].fade_ms,0.0,1.0) if g.ui.motion else 1.0
	var impact=roundi(pow(1.0-travel,2.0)*18.0)
	banner(87,43,306,88,"193449",GOLD)
	banner(93,49,294,76,"f4e9c9",CREAM)
	oval(136,110,30,4,"98353540")
	thumbnail(id,136,86-impact,0.80)
	chip("风物印   %02d"%[row.id+1],176,59,81,TEAL,PAPER,9)
	fit(row.name,176,91,118,13,RUST)
	fit(db.d.spirits[id].name+"   ·   "+g.port.NAMES[row.zone],176,110,132,9,INK)
	var y=86-impact
	oval(346,y,31,31,RUST)
	oval(346,y,29,29,"fff2d4")
	oval(346,y,27,27,RUST)
	oval(346,y,24,24,"fff2d4")
	souvenir(row.id,346,y+12)
	for k in 4:star(346+int(cos(k*PI/2)*19),y+int(sin(k*PI/2)*19),RUST)
	if g.ui.motion:
		var t=clampf((g.t-book.sealed_at-0.15)*1.75,0,1)
		if t>0 and t<1:
			for i in 10:
				var a=i*TAU/10
				var at=Vector2(346,86)+Vector2.from_angle(a)*(32+20*t)
				star(at.x,at.y,GOLD if i%2 else PAPER)

func draw():
	if g.mode=="identify":identify()
	else:album()
