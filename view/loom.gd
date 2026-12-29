extends "res://view/painter.gd"
const PALETTE=["ff9278","68dfc2","ffdb73","cfa2ff"]
const THREADS=["朱砂","竹青","稻金","藤紫"]
var loom:
	get:return g.monsoon.loom
var art={}

func control(rect,text,active=false):
	var hot=rect.has_point(g.ui.pointer)
	var shade=PAPER if hot else GOLD if active else "2b4562"
	banner(rect.position.x,rect.position.y,rect.size.x,rect.size.y,shade,shade if hot or active else "59819a")
	fit(text,rect.get_center().x,rect.get_center().y+4,rect.size.x-4,10,INK if hot or active else PAPER,true)

func center(p):
	return Vector2i(loom.cell(p.x,p.y).get_center())

func cord(a,b,color):
	var x=mini(a.x,b.x)
	var y=mini(a.y,b.y)
	var w=absi(a.x-b.x)
	var h=absi(a.y-b.y)
	r(x-4,y-3,w+9,h+9,"142137")
	r(x-3,y-3,w+7,h+7,Color(color).darkened(0.22))
	r(x-3,y-3,w+6,h+5,color)
	for i in range(1,w+h,6):
		var p=Vector2i(x,y)+Vector2i(int(w>0),int(h>0))*i
		r(p.x-1,p.y-1,2,2,"ffffc987")

func knot(p,k,goal):
	var pt=center(p)
	var shade=PALETTE[k]
	var x=pt.x
	var y=pt.y
	if goal:
		oval(x,y+2,10,10,"121e34")
		oval(x,y,10,10,shade)
		oval(x,y,8,8,INK if not loom.done(k) else shade)
	else:
		banner(x-10,y-10,21,20,shade,"122536")
		for dy in [-9,8]:r(x-10,y+dy,21,2,"ffe4aa")
		for dx in range(-7,10,4):r(x+dx,y-6,1,14,"fff5d655")
	label(str(k+1),x+1,y+4,11,shade if goal and not loom.done(k) else INK,true)

func frame(p,color):
	var cell=loom.cell(p.x,p.y)
	var w=cell.size.x
	for dy in [0,w-5]:
		for dx in [0,w-5]:
			var x=cell.position.x+dx
			var y=cell.position.y+dy
			r(x,y+int(dy>0)*3,5,2,color)
			r(x+int(dx>0)*3,y,2,5,color)

func board():
	var n=loom.row.width
	var first=loom.cell(0,0).position
	var span=n*loom.unit()
	banner(first.x-7,first.y-6,span+14,span+12,"76423d","f7c674")
	for x in [first.x-5,first.x+span+2]:
		r(x,first.y-3,3,span+6,"a96944")
		for y in range(0,span,11):r(x,first.y+y,3,3,"efb765")
	for i in n*n:
		var p=loom.W.point(i,n)
		var cell=loom.cell(p.x,p.y)
		var q=center(p)
		var w=loom.unit()
		var color="243c52" if (p.x+p.y)%2 else "28475f"
		if cell.has_point(g.ui.pointer):color="44657a"
		r(cell.position.x,cell.position.y,w-1,w-1,color)
		r(q.x-1,q.y-1,2,2,"527288")
		if loom.row.pattern[i]=="#":
			r(q.x-9,q.y,19,8,"142638")
			r(q.x-7,q.y-5,13,11,"63778a")
			r(q.x-4,q.y-7,10,4,"93a8ab")
			r(q.x+2,q.y-2,6,7,"41586f")
			r(q.x-7,q.y-5,7,3,"b0d3aa")
			r(q.x-6,q.y-8,3,3,"86b790")
	for k in loom.moves.size():
		var path=loom.path(k)
		for j in range(1,path.size()):cord(center(path[j-1]),center(path[j]),PALETTE[k])
		knot(path[0],k,false)
		knot(loom.W.point(loom.row.pattern.find(loom.W.TO[k]),n),k,true)
		if k==loom.selected:
			var tip=path.back()
			frame(tip,PALETTE[k])
			if path.size()>1 and not loom.done(k):
				var cur=center(tip)
				oval(cur.x,cur.y,6,6,PALETTE[k])
				oval(cur.x,cur.y,3,3,PAPER)
	if loom.preview.x>=0:
		frame(loom.preview,PAPER)
		var q=center(loom.preview)
		star(q.x+6,q.y-6+roundi(sin(g.t*6)),PAPER)

func draw():
	var row=loom.row
	var i=loom.piece%g.monsoon.jobs.size()
	var v=g.db.d.slopes[i]
	if not art.has(i):art[i]=load("res://assets/panoramas/scene-%02d.png"%v.backdrop)
	r(0,0,480,270,"192c42")
	view.draw_texture_rect(art[i],Rect2(0,0,480,176),false)
	r(0,0,480,176,"10243ec8")
	r(0,0,480,35,"1c344ae6")
	r(0,34,480,1,"689492")
	control(loom.BACK,"返回")
	fit(v.name+"   /   "+row.name,77,23,277,13,PAPER)
	chip("重织练习" if loom.replay else "进阶精绣" if loom.piece!=i else "织径  %02d"%[i+1],378,11,86,MINT if loom.piece!=i else GOLD)
	board()
	banner(236,41,232,49,"f1e7c8","d9af70")
	paragraph(row.text,245,55,214,14,10)
	for k in loom.moves.size():
		var rect=loom.thread(k)
		var y=rect.position.y
		var chosen=k==loom.selected
		var color=PALETTE[k]
		banner(236,y,232,22,"31506a" if chosen or rect.has_point(g.ui.pointer) else "20384e",color if chosen else "456580")
		chip(str(k+1),242,y+4,15,color)
		label(THREADS[k],263,y+15,10,color)
		var length=loom.W.limit(row,k)
		var finished=loom.moves[k].length()
		for j in length:
			r(292+j*10,y+8,8,7,"15273f")
			r(292+j*10,y+7,7,6,color if j<finished else "537184")
		right("已接通" if loom.done(k) else "%d / %d 步"%[finished,length],457,y+15,10,MINT if loom.done(k) else PAPER)
	if loom.moves.size()<4:
		fit("从方线轴走向同号圆环，恰好用完步数。",240,184,222,10,GOLD)
	if loom.moves.size()<3:fit("点线轴拖动，也可以用方向键。",240,160,222,10,PAPER)
	fit(loom.notice if loom.notice else "点击已织的格子可以退回，沿线不能交叉。",239,206,225,10,GOLD if loom.notice else FADED)
	for k in loom.BUTTONS.size():control(loom.button(k),loom.BUTTON_NAMES[k],k==3 and loom.solved())
	r(0,247,480,23,"112238")
	fit("方向键 / 拖动 走线     Tab / 数字 换线     右键 撤销     Esc "+("返回" if loom.replay else "暂存离开"),240,263,459,10,PAPER,true)

func prompt():
	var s=g.monsoon
	var i=g.zone-g.db.monsoon.origin
	var v=g.db.d.slopes[i]
	var job=g.db.d.rain_jobs[i]
	var title=""
	var detail=""
	var extra=""
	var names=["继续","稍后再来"]
	match s.pending:
		"ending":
			title="归羽峰   /   雨先落在哪里"
			detail="让稻田先喝到水，或先护送幼兽穿过夜里的山林。"
			extra="决定后，八位居民会有不同的故事。两条路都能完成收集。"
			names=["白日 · 顺着稻渠","夜间 · 沿着林线"]
		"observe","watch":
			var watching=s.pending=="watch"
			var condition=v.condition if watching else job.condition
			title=v.name+"   /   等待"+condition
			detail=s.watch_hint(g,i) if watching else job.hint
			extra="现在是第 %d 天 %s，等到第 %d 天 %s。"%[g.realm.day,g.realm.clock_text(),s.when[0],g.realm.format_time(s.when[1])]
			names[0]="在这里等候"
		"give":
			var item=g.db.d.items[job.product].name
			title=job.npc+"   /   交付委托"
			detail="交出 %s ×%d   ·   背包现有 %d"%[item,job.goal,g.bag[job.product]]
			extra="报酬   "+g.guide.loot(g,g.db.monsoon.task+1+i)
			names[0]="确认交付"
		"meet":
			var family=v.family+7
			title="望镜   /   "+g.db.d.spirits[family].name+"   Lv.%d"%v.level
			detail="稀有来客可收服，逃跑或击败后还能再试。"
			extra="仅能结缘一次。望镜对战不发经验和金币。"
			names[0]="靠近它"
	r(0,0,480,270,"11192fb5")
	banner(37,39,406,198,"1e344d","93cdbd")
	r(45,47,390,32,"294663")
	chip("南麓",56,55,44,MINT)
	fit(title,115,68,301,13,PAPER)
	if s.pending=="meet":
		thumbnail(v.family+7,81,132,0.76)
	else:scenery(130,8+i,81,135)
	paragraph(detail,117,106,299,14,11,PAPER)
	fit(extra,117,148,305,10,GOLD)
	control(s.LEFT,names[0],not s.option)
	control(s.RIGHT,names[1],s.option)
	control(s.CLOSE,"Esc  返回")
	if g.prep.source(g):control(g.Layout.RAIN_PREPARE,"F  备战")
