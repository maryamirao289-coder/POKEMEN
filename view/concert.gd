extends "res://view/painter.gd"
var desk:
	get:return g.tour.desk
var art={}

func control(rect,text,active=false,accent=GOLD):
	var focus=rect.has_point(g.ui.pointer)
	var x=rect.position.x
	var y=rect.position.y
	var w=rect.size.x
	var h=rect.size.y
	var tone=PAPER if focus else accent
	banner(x,y,w,h,tone if active or focus else "263957",tone if active or focus else "61829c")
	fit(text,x+w/2,y+h/2+4,w-6,10,INK if active or focus else PAPER,true)

func heading(v):
	if v.id not in art:art[v.id]=load("res://assets/panoramas/scene-%02d.png"%v.backdrop)
	r(0,0,480,270,"161f3e")
	view.draw_texture_rect(art[v.id],Rect2(0,0,480,176),false)
	r(0,0,480,176,"1523489e")
	r(0,0,480,36,"16273cde")
	r(0,35,480,1,"73c9d2")
	control(desk.BACK,"返回")
	var title="自由编曲" if desk.custom else g.db.d.charts[desk.piece].name
	fit(v.name+"   /   "+title,71,23,254,13,PAPER)
	var status="试听  %02d / %02d"%[desk.pulse+1,desk.width] if desk.playing else "个人乐谱" if desk.custom else "重温" if desk.replay else "首演" if desk.piece==v.id else "返场"
	chip(status,364,12,94,MINT if desk.playing else GOLD)

func beats():
	if desk.custom:
		for i in g.db.d.notes.size():
			var n=g.db.d.notes[i]
			chip("%d   %s"%[i,n.name],65+i*90,44,80,n.shade,PAPER if not i else INK,9)
		for x in desk.width:
			var rect=desk.cell(0,x)
			label(str(x+1),rect.get_center().x,74,10,GOLD if x==desk.cursor else PAPER,true)
		return
	banner(15,39,450,39,"192d4d","38496b")
	label("目标",37,54,10,PAPER,true)
	label("合计",37,70,10,FADED,true)
	var correct=0
	for x in desk.width:
		var rect=desk.cell(0,x)
		var center=rect.get_center().x
		var target=desk.target(x)
		var current=desk.total(x)
		var match_color=MINT if current==target else "ffab96"
		if current==target:correct+=1
		r(rect.position.x,42,rect.size.x,33,"254c5c" if current==target else "443858")
		if x==desk.pulse:r(rect.position.x,42,rect.size.x,33,"fff7cd44")
		label(str(target),center,54,11,PAPER,true)
		label(str(current),center,70,11,match_color,true)
		r(rect.position.x+2,73,rect.size.x-4,2,match_color)
	label("合拍",443,54,9,FADED,true)
	label("%d/%d"%[correct,desk.width],443,70,10,MINT if correct==desk.width else GOLD,true)

func row_of_notes(row):
	var active=row==desk.lane
	for dx in [-1,1]:
		var rect=desk.arrow(row,dx)
		control(rect,"",active)
		for i in 5:
			var a=rect.get_center()+Vector2((2-i)*dx,0)
			for y in [-i,i]:r(a.x-1,a.y+y-1,3,3,INK if active or rect.has_point(g.ui.pointer) else PAPER)
	for x in desk.width:
		var rect=desk.cell(row,x)
		var value=desk.Arrangement.value(desk.lines[row],x,desk.phase[row])
		var note=g.db.d.notes[value]
		var selected=active and (not desk.custom or desk.cursor==x)
		var pulse=x==desk.pulse
		var fill=note.shade if value else "273650"
		var edge=PAPER if rect.has_point(g.ui.pointer) or pulse else GOLD if selected else "26375b"
		var center=rect.get_center()
		banner(rect.position.x,rect.position.y,rect.size.x,rect.size.y,fill,edge)
		if value:
			label(str(value),center.x,center.y+4,12,INK,true)
			for i in value:r(rect.position.x+5,rect.end.y-7-i*4,3,3,"344562b0")
		else:r(center.x-3,center.y-1,6,2,FADED)
		if pulse or selected and desk.custom:
			r(rect.position.x+3,rect.end.y-4,rect.size.x-6,3,PAPER if pulse else GOLD)
		if pulse:star(rect.end.x-6,rect.position.y+6,"fffdf1")

func draw():
	var v=g.db.d.venues[desk.piece%g.tour.jobs.size()]
	heading(v)
	beats()
	for row in desk.lines.size():row_of_notes(row)
	if desk.lines.size()==2:
		banner(19,143,442,27,"202d4e","415b79")
		label("看每一列，把两行的数字加起来。短横代表停拍，算作 0。",240,161,10,PAPER,true)
	r(0,175,480,1,"5f8da9")
	var notice=desk.notice
	if not notice:
		if desk.custom:notice="点音符切换高低，右键擦除。也可用方向键选格，按 0 到 3 写入。"
		elif desk.matches():notice="全曲合拍。按 Enter 登台！"
		else:notice="上下选行，左右循环移位。点击某个音符，可让它成为第一拍。"
	fit(notice,240,193,449,11,GOLD if desk.notice or desk.matches() else PAPER,true)
	var note="每座场馆保留一段旋律。套用当地曲调后，可按 Z 撤销。" if desk.custom else "让每拍合计与目标相同。绿色表示合拍，红色表示还需调整。"
	fit(note,240,211,440,9,FADED,true)
	var texts=["空格  停止" if desk.playing else "空格  试听","F  套用" if desk.custom else "F  提示","Z  撤销","R  清空" if desk.custom else "R  重排","Enter 保存" if desk.custom else "Enter 登台","Esc 舍弃" if desk.discard_armed else "Esc 离开"]
	for i in texts.size():
		control(desk.button(i),texts[i],i==4 and (desk.matches() or desk.custom) or i==0 and desk.playing,MINT if i==0 else GOLD)

func prompt():
	var s=g.tour
	var i=g.zone-g.db.tour.origin
	var v=g.db.d.venues[i]
	var friend=g.db.d.credits[i]
	var title=""
	var detail=""
	var extra=""
	var names=[]
	match s.ask_mode:
		"repeat":
			title=v.landmark+"   /   再演一曲"
			detail="重温首演，或试试更长的返场曲。"
			extra="两曲都已完成。可以继续练习，不重复发放奖励。" if s.solved(i) else "首次完成返场可获得当地素材与经验。"
			names=["首演  "+g.db.d.charts[i].name,g.db.d.charts[i+s.jobs.size()].name]
		"ending":
			title="终演   /   最后一拍交给谁"
			detail="让在场的听众接上最后一拍，还是录成唱片寄给远方？"
			extra="决定会保存在本档，改变六站回访故事。奖励相同。"
			names=["把舞台让给听众","把唱片寄向远方"]
		"wait":
			title=friend.landmark+"   /   等待"+friend.condition
			detail="现在是第 %d 天 %s。要等到第 %d 天 %s 吗？"%[g.realm.day,g.realm.clock_text(),s.when[0],g.realm.format_time(s.when[1])]
			extra="时间会往前走，天气与其他地点的开放时段也会变化。"
			names=["等到合适的时刻","下次再来"]
		"give":
			var material=g.db.d.items[v.material].name
			title=friend.subject+"   /   交付材料"
			detail="要交给%s %d 份%s吗？"%[friend.npc,friend.goal,material]
			extra="背包里有 %d 份，交付后剩余 %d 份。"%[g.bag[v.material],g.bag[v.material]-friend.goal]
			names=["交给"+friend.npc,"先留着"]
	r(0,0,480,270,"091637ad")
	banner(49,38,382,206,"1c314c","77b4c4")
	scenery(91,i,240,75)
	fit(title,240,96,350,14,GOLD,true)
	r(76,108,328,1,"437085")
	fit(detail,240,128,345,11,PAPER,true)
	fit(extra,240,148,342,10,FADED,true)
	for n in 2:control([s.LEFT,s.RIGHT][n],str(n+1)+"    "+names[n],n==s.option,MINT)
	control(s.CLOSE,"Esc   返回")
