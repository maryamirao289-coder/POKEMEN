extends "res://view/painter.gd"
const SEA="102b40"
const STEEL="536e81"
const FRAME="375972"
const FRESH="72e4ce"
const WARM="ff9f70"
var river:
	get:return g.river
var time:
	get:return view.animation_time

func button(rect,caption,active=false,dim=false):
	var col=GOLD if rect.has_point(g.ui.pointer) else FRESH if active else "28455c" if dim else "3b637a"
	var ink=INK if col in [GOLD,FRESH] else FADED if dim else PAPER
	var mid=rect.get_center()
	var p=rect.position
	banner(p.x,p.y,rect.size.x,rect.size.y,col,"275367" if not active else "509498")
	fit(caption,mid.x,mid.y+4,rect.size.x-6,10,ink,true)

func arrow(pool,i,dir):
	var rect=pool.arrow(i,dir)
	var selected=i==pool.selected
	var available=pool.shifted(pool.level,i,dir,pool.limit)!=pool.level
	var hint=selected and dir==pool.direction
	var x=int(rect.get_center().x)
	var y=int(rect.get_center().y)
	var hover=rect.has_point(g.ui.pointer)
	var bg=GOLD if hint or (available and hover) else FRESH if selected and available else FRAME if available else "203d54"
	var fg=INK if bg in [GOLD,FRESH] else PAPER if available else "476173"
	banner(x-16,y-10,32,20,bg,"83f6d1" if selected else "4e7885" if available else "234055")
	r(x-7,y-1,15,3,fg)
	for k in 5:r(x+(3+k)*dir,y-4+k,1,9-k*2,fg)
	if hint:star(x-dir*11,y-4,GOLD if sin(time*4)>0 else PAPER)

func tank(pool,i):
	var x=pool.center(i)
	var height=int(pool.level[i])
	var goal=int(pool.spec.ladder[i])
	var ok=height==goal
	var side=i in [pool.selected,pool.selected+1]
	var h=pool.limit*11
	var y=148-h
	r(x-23,y-2,46,h+6,"0c2336")
	r(x-21,y,42,h+2,"89dec8" if ok else "669ba5" if side else "436175")
	r(x-19,y,38,h,"16334c")
	for k in pool.limit:
		var top=148-(k+1)*11
		var fill=height>k
		var col=Color("278db4").lerp(Color("46d3c3"),float(k)/pool.limit)
		r(x-18,top,36,10,col if fill else "203e55")
		r(x-19,top+2,1,7,"87cece" if fill else "355872")
		r(x+16,top+4,3,1,"9ae1dc" if fill else "567789")
		if fill:
			var dx=x-14+(i*13+k*9+int(3*sin(time*1.9+k)))%23
			r(dx,top+3,5,1,"94e0e0")
			r(dx+4,top+5,3,1,"51c8cf")
			if k==height-1:r(x-18,top,36,2,"a9f7ee")
	var target=148-11*goal
	r(x-21,target-1,42,2,"765c31")
	r(x-21,target-1,42,1,GOLD)
	for s in [-1,1]:
		for u in 4:r(x+(20-u)*s,target-3+u,1,7-u*2,GOLD)
	var caption=str(height)+" / "+str(goal)
	chip(caption,x-15,156,30,"316363" if ok else SEA,FRESH if ok else PAPER,9)
	label(str(i+1),x,81,10,FRESH if ok else FADED,true)
	if ok:star(x+12,76,GOLD)

func draw():
	var pool=river.pool
	r(0,0,480,270,SEA)
	for i in 61:
		var x=posmod(i*113+int(time*(5+i%3)),490)-6
		var y=i*43%270
		r(x,y,5+i%8,1,"264761")
		if not i%3:r(x+3,y+2,4,1,"426079")
	banner(14,15,452,222,"183b52","638a91")
	r(25,55,430,1,"466274")
	thumbnail(pool.spec.family,42,36,0.52)
	label(pool.spec.name,69,40,14,PAPER)
	chip("试演" if pool.replay else "调水",124,27,36,GOLD if pool.replay else MINT)
	var optimum=pool.distance(pool.spec.initial,pool.spec.ladder)
	label("已走 %d 步"%pool.steps,172,39,10,PAPER)
	label("最少 %d"%optimum,249,39,10,GOLD)
	label("还需 %d"%pool.distance(pool.level,pool.spec.ladder),322,39,10,MINT)
	button(pool.EXIT,"Esc 退出")
	banner(26,60,428,121,"102a40","31536c")
	for i in pool.level.length():tank(pool,i)
	for i in pool.level.length()-1:
		arrow(pool,i,1)
		arrow(pool,i,-1)
	fit(pool.note,240,196,400,10,GOLD if pool.direction else PAPER,true)
	button(pool.HINT,"F  提示一步",true)
	button(pool.UNDO,"退格  撤销",false,not pool.history)
	button(pool.RESET,"R  重置")
	button(pool.BACK,"结束试演" if pool.replay else "保存退出")
	fit("← → 选闸    ↑ 向右放水    ↓ 向左放水    或点击箭头    数字为现有水位 / 目标水位",240,256,452,10,PAPER,true)

func prompt():
	var i=g.zone-g.db.river.origin
	var job=g.db.d.river_jobs[i]
	var title={"delivery":"交付道具","supply":"补齐道具","wait":"等候时机","watch":"轮换钓班"}[river.prompt]
	r(0,0,480,270,"0d263a94")
	banner(59,44,362,178,"203b52","648ca1")
	chip(title,78,54,71)
	label("河岸钓台" if river.prompt=="watch" else job.npc,161,65,10,PAPER)
	button(g.post.CLOSED,"Esc 返回")
	box(77,78,325,90,"fff3d7")
	var main="E   确认"
	var alt="C   稍后"
	if river.prompt in ["supply","delivery"]:
		var item=g.db.d.items[job.ref]
		view.notebooks.mini_icon(item,101,99)
		label("所需  %s ×%d"%[item.name,job.goal],117,103,11)
		right("持有 %d"%g.bag[job.ref],390,103,10,"268075" if g.bag[job.ref]>=job.goal else "bd463a")
		r(91,113,297,1,"dcc9a6")
		fit("报酬   "+g.guide.loot(g,g.db.river.task+1+i),93,134,295,10)
		if river.prompt=="supply":
			main="E  去商店"
			alt="C  查看配方"
			label("你可以直接购买，也可以用采集的材料制作。",93,154,9,"85464a")
		else:
			main="E  确认交付"
			label("确认后将从背包扣除所需的道具。",93,154,9,"85464a")
	else:
		var at=river.deadline
		var when="第 %d 天  %s"%[at[0],g.realm.format_time(at[1])] if at else "暂不可用"
		var title2="等到起风" if river.condition=="风" else "等到"+river.condition
		scenery(50,11,104,112)
		label(title2,123,104,12)
		right(when,387,104,10,"24696b")
		r(91,114,297,1,"dcc9a6")
		paragraph("白天和夜里的鱼群不同。要等到目标时段，还是现在垂钓？" if river.prompt=="watch" else "现在还看不清鱼碑的线索。可以在这里歇一会儿，等合适的时机再调查。",92,135,295,15,10)
		main="E  "+title2
		if river.prompt=="watch":alt="C  现在垂钓"
	button(g.post.CONFIRM,main,true)
	button(g.post.ACTION,alt)
