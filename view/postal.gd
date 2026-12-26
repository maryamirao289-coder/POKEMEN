extends "res://view/painter.gd"
# Signal glass, the shipping desk and short salvage interaction.
const SEA="132941"
const TEAL="4db9af"
const BRASS="d58b47"

func signal_panel():
	var l=g.post.lamps
	var a=g.db.d.isles[l.id]
	r(0,0,480,270,SEA)
	for j in 60:
		var x=(j*97+13)%480
		var y=(j*53+8)%270
		r(x,y,2,1,"42738a")
	banner(16,17,448,216,"1d3b51","47697d")
	r(24,50,432,1,"436076")
	chip("邮路  %02d"%(l.id+1),29,26,55)
	label(a.name,95,38,13,PAPER)
	label("信灯校准",160,37,9,MINT)
	chip("返回",399,27,52,"43637d",PAPER,9)
	banner(25,57,279,163,"102c3f","34566a")
	var half=l.stride/2
	for j in l.spec.height:
		for k in l.spec.width:
			var cell=Vector2i(k,j)
			var p=l.center(cell)
			var x=p.x
			var y=p.y
			if cell not in l.lookup:
				r(x-1,y-1,3,3,"385469")
				r(x,y,1,1,FADED)
				continue
			var i=l.lookup[cell]
			var live=i in l.lit
			var selected=i==l.index
			var edge=GOLD if selected else "cc806b" if i==l.fault else "407a7e" if live else "3e5b71"
			r(x-half+1,y-half+1,l.stride-2,l.stride-2,edge)
			r(x-half+3,y-half+3,l.stride-6,l.stride-6,"2a5360" if live else "203e55")
			for d in 4:
				if not l.ports(i)&(1<<d):continue
				var dir=l.DIRS[d]*half
				var w=absi(dir.x)
				var h=absi(dir.y)
				var px=x+mini(dir.x,0)
				var py=y+mini(dir.y,0)
				r(px-3,py-3,w+7,h+7,"182a40")
				r(px-2,py-2,w+5,h+5,"efa04f" if live else "53778d")
				r(px,py,w+1,h+1,"fff5b9" if live else "a3c7cb")
			oval(x,y,7,7,SEA)
			oval(x,y,5,5,GOLD if live else "84a9bb")
			oval(x,y,3,3,PAPER if live else "3a6579")
			r(x-2,y-3,2,2,"ffffff")
			if selected:
				for sx in [-1,1]:
					for sy in [-1,1]:
						r(x+(half-2)*sx-1,y+(half-2)*sy-1,3,3,PAPER)
	if g.ui.motion and l.beam:
		var cfg=g.db.d.signals[0]
		var time=g.t*1000.0
		var phase=fposmod(time,l.beam*cfg.pulse_ms+cfg.bead_ms)/cfg.pulse_ms
		for id in l.lit:
			var triple=l.lit[id]
			var progress=phase-triple[0]
			if progress<0 or progress>=1:continue
			var normal=l.DIRS[triple[1] if progress<0.5 else triple[2]]
			var point=l.center(l.path[id])+normal*roundi(absf(progress*2-1)*half)
			oval(point.x,point.y,6,6,"ffca4466")
			star(point.x,point.y,PAPER)
	var src=l.center(l.path[0])
	var dest=l.center(l.path[-1])
	r(src.x-half-14,src.y-2,15,5,BRASS)
	r(src.x-half-14,src.y,15,1,PAPER)
	oval(src.x-half-13,src.y,8,8,"ffd45b3a")
	star(src.x-half-13,src.y,GOLD)
	r(dest.x+half,dest.y-2,11,5,GOLD if l.reached else "98a7b4")
	scenery(15,13,dest.x+half+11,dest.y+8)
	var x=314
	label("点亮透镜",x,71,11,PAPER)
	right("%02d / %02d"%[l.beam,l.path.size()],451,71,10,GOLD)
	meter(x,79,135,5,l.beam/float(l.path.size()),"122a3d",MINT)
	label("从左边的光点出发，",x,101,10,FADED)
	label("转动透镜，让光穿过",x,116,10,FADED)
	label("所有镜片，照亮信封。",x,131,10,FADED)
	label("已转动  %d 次"%l.turns,x,154,9,MINT)
	if l.note:fit(l.note,x,169,137,9,GOLD)
	elif l.fault>=0:label("红边标出光线中断处",x,169,9,"ffbda1")
	chip("H  提示",317,179,60,GOLD)
	chip("R  重置",384,179,66,"395f79",PAPER)
	chip("退格   撤销上一步",317,203,133,"386878" if l.history else "2f4b62",PAPER if l.history else FADED,9)
	keycap("方向",22,253,26)
	label("选择",53,253,9,PAPER)
	keycap("E",95,253)
	label("旋转镜片",115,253,9,PAPER)
	keycap("Tab",177,253,24)
	label("下一片",208,253,9,PAPER)
	keycap("左键",257,253,26)
	label("点按旋转",289,253,9,PAPER)
	keycap("Esc",362,253,25)
	label("保存并返回",393,253,9,PAPER)

func shipping():
	var p=g.post
	var i=g.zone-g.db.mail.origin
	var a=g.db.d.isles[i]
	var s=g.db.d.stations[i]
	var kind=p.modal
	var title={"order":"今日驿单","delivery":"交付委托","dive":"打捞沉钟","wait":"等候时机"}.get(kind,"")
	r(0,0,480,270,"0d263a94")
	banner(59,44,362,178,"203b52","648ca1")
	chip(title,78,54,71)
	label(g.port.NAMES[g.zone] if kind=="order" else a.npc,161,65,10,PAPER)
	chip("返回",363,55,46,"456980",PAPER)
	box(77,78,325,90,"fff3d7")
	var primary="确认"
	var secondary="Esc   稍后"
	var locked=false
	var note=""
	if kind in ["order","delivery"]:
		var daily=kind=="order"
		var order=p.today(g,i) if daily else g.db.by_product[a.ref]
		var item=g.db.d.items[order.item]
		var cost=order.amount if daily else a.goal
		var gain=s if daily else a
		view.notebooks.mini_icon(item,101,99)
		label("交付   %s ×%d"%[item.name,cost],119,103,11)
		right("持有 %d"%g.bag[item.id],385,103,10,"268075" if g.bag[item.id]>=cost else "bd463a")
		r(91,113,297,1,"dcc9a6")
		scenery(13,15,101,138)
		label("金币 +%d"%gain.coins,119,134,10)
		view.notebooks.mini_icon(g.db.d.items[gain.item],201,130)
		label("%s ×%d"%[g.db.d.items[gain.item].name,gain.amount],218,134,10)
		if not daily:right("经验 +%d"%gain.xp,385,134,9)
		locked=daily and p.ordered[i]>=g.realm.day or g.bag[item.id]<cost
		note=("今天的包裹已经寄出了。" if p.ordered[i]>=g.realm.day else "每座驿站每天可寄出一个包裹。") if daily else "交付后将从背包扣除所需的道具。"
		if g.bag[item.id]<cost and not (daily and p.ordered[i]>=g.realm.day):note="数量不足，可打开配方制作。"
		primary="寄出包裹" if daily else "交付道具"
		secondary="C   查看配方"
	elif kind=="wait":
		var stop=g.realm.next_window(g.zone,a.condition)
		primary="等到下雨" if a.condition=="雨" else "等到夜晚"
		scenery(12,14,109,134)
		label("等一阵雨，听听叶下的声音。" if a.condition=="雨" else "等到天黑，透过镜筒寻找八盏灯。",137,103,11)
		if stop:label("第 %d 天    %02d:%02d    ·    %s"%[stop[0],int(stop[1]/60),int(stop[1])%60,a.condition],137,129,11,"2f716f")
		note="时间将推进至所需时段，随后自动调查。"
	elif kind=="dive":
		var cfg=g.db.d.salvage[0]
		primary="拉紧绳索"
		label("游标进入亮区时拉绳",94,101,11)
		right("已拉稳   %d / %d"%[p.hits,cfg.hits],384,101,10)
		var span=288
		r(94,113,292,21,INK)
		r(96,115,span,17,"42708d")
		var b=roundi(span*p.band(g)/100.0)
		var w=roundi(span*cfg.band/100.0)
		r(96+b-w/2,115,w,17,TEAL)
		r(96+b-w/2,117,w,13,MINT)
		for j in range(1,10):r(96+roundi(span*j/10.0),129,1,3,INK)
		var pos=96+roundi(span*p.gauge(g)/100.0)
		r(pos-3,109,7,29,INK)
		r(pos-1,110,3,27,GOLD if g.t>=p.catch_time else FADED)
		note="每次成功都会换边。失手时保留进度。"
	fit(g.note if g.note else note,240,155,299,9,"a44036" if g.note and kind!="dive" else "53697a",true)
	chip("E   "+primary,81,181,151,"8ca3ab" if locked else GOLD,INK,10)
	chip(secondary,246,181,151,"426984",PAPER,10)
	fit("第 %d 天  ·  累计寄出 %d 份订单"%[g.realm.day,p.orders] if kind=="order" else "按 Esc 或右键返回",240,212,307,9,FADED,true)
