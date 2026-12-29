extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
const TEAL="24696b"
const MUTED="546777"
const GREEN="3e9c79"
const RUST="a4403b"
const SOFT="daeadd"
const LINEN="efe7ca"
var nav:
	get:return g.guide
var db:
	get:return g.db

func draw():
	r(0,0,480,270,"102a43")
	for i in 8:
		r(0,7+i*36,480,1,"17314c")
		star(5+i*77,256-(i*63)%235,"345964")
	banner(10,32,460,229,PAPER,"82c0af")
	label("旅行任务" if g.mode=="tracking" else "旅途手记",17,23,13,GOLD)
	chip("J   调查委托",315,10,84,"42667b",PAPER,9)
	chip("Esc   返回",405,10,59,"42667b",PAPER,9)
	if g.mode=="tracking":tracking()
	else:journal()

func tracking():
	var selected=g.choice
	var first=selected/nav.PAGE*nav.PAGE
	var total=nav.count(g)
	var pages=ceili(float(total)/nav.PAGE)
	label("%d / %d"%[first/nav.PAGE+1,pages],121,22,10,MINT)
	chip("Tab   "+["港口与秘境 ›","候风邮路 ›","云岭线 ›","洄声水道 ›","逐星沙海 ›","极光巡演 ›","南麓织雨谷 ›","主线与旅行 ›"][first/nav.PAGE],193,10,115,MINT,INK,9)
	r(202,40,1,174,"bdc9b4")
	for i in range(first,mini(first+nav.PAGE,total)):
		var y=36+(i-first)*20
		var job=db.d.itinerary[i]
		var target=nav.next(g,i)
		var condition=nav.gate(g,i,target)
		var ratio=nav.progress(g,i)
		var chosen=selected==i
		if chosen:r(16,y,182,20,GOLD)
		elif not i%2:r(16,y,182,20,"f1ebcf")
		if nav.tracked==i:r(16,y+2,3,16,TEAL)
		chip(job.kind,22,y+3,27,TEAL if i==nav.tracked else "536f80",PAPER)
		fit(job.name,54,y+14,92,9)
		var state="完成" if not target else condition if condition else "%d/%d"%ratio
		fit(state,171,y+14,44,8,TEAL if not target else RUST if condition else MUTED,true)
	var row=db.d.itinerary[selected]
	var p=nav.progress(g,selected)
	var target=nav.next(g,selected)
	var condition=nav.gate(g,selected,target)
	fit(row.name,215,56,158,13)
	right("进度 %d / %d"%p,450,55,9,TEAL)
	meter(215,62,235,4,float(p[0])/p[1],"e2d7bb",GREEN)
	paragraph(nav.detail(g,selected),215,82,235,14,9,MUTED)
	var complete=target.is_empty()
	var verb="已完成" if complete else "下一站"
	if selected==nav.LEAGUE and complete:verb="胜印齐全"
	fit(verb+"   "+(nav.summary(g,selected) if not complete else "可前往调查委托" if selected==nav.LEAGUE or row.kind=="钟塔" and row.ref not in g.claimed else "奖励已到账"),215,133,236,10,TEAL)
	var clue="途中对话或战斗结束后会继续前往目标"
	if condition:
		clue=condition
		if "徽章" in condition:clue+="   先完成守护者试炼"
		elif condition in ["等待退潮","等待天亮"]:clue+="   按 T 休整到合适的时段"
		elif "风铃归湾" in condition:clue+="   去第一页追踪主线"
	elif complete:clue="点击其他任务可查看下一站和线索"
	elif selected==nav.MAIN and not g.badges and target[1]==nav.data.start:clue="在草丛里移动，遇敌后按 B 选择收服球"
	elif selected==nav.LEAGUE or (target[1] is String and target[1]=="T"):clue="挑战对话中按 F 看阵容或调整首发，Esc 暂离"
	elif row.kind=="钟塔":clue="按 E 选择目标楼层，确认后进入。达成后到 J 领奖。"
	elif selected>=db.monsoon.task:
		if target[1] in ["W","D"] and not (target[0]<0 and target[1]=="W"):clue="走足步数接好同色线头。F 提示，Esc 暂存"
		elif target[0]<0:clue="调查展品和笔记，找馆员辨认来访者"
		elif target[1]=="O":clue="若时机未到，可就地等候"
	elif selected>=db.tour.task:
		if target[0]<0:clue="调查展品和笔记，找馆员辨认来访者"
		elif target[1]=="W":clue="左右移动各行，按 F 提示一步，Esc 保留进度"
		elif target[1]=="O":clue="带齐所需物品。若时机未到，可就地等候"
		elif target[1]=="K":clue="退场后把唱针轻轻放下，收录这段声音"
	elif selected>=db.sand.task:
		if target[1]=="W":clue="左键填色，右键标空。按 F 看提示，Esc 保存进度"
		elif target[1]=="O":clue="到达遗迹后，可就地等到指定天气或时段"
		elif target[1]=="D":clue="走进研究室，调查青色复原台"
	elif selected>=db.river.task:
		if target[1]=="W":clue="按 F 看调水提示，Esc 保存当前水位"
		elif target[1]=="F":clue="各处钓台的昼夜鱼群不同，普通拟饵免费"
		elif target[1]=="O":clue="鱼碑在退水的河床上，时间不合适可以就地等候"
	elif selected>=db.rail.task and target[0]>=db.rail.origin:
		var stop=db.d.railstops[target[0]-db.rail.origin]
		if stop.duel and stop.zone not in g.realm.defeated:clue="本站需换班对战，可在草丛练级或收服当地伙伴"
	elif selected==nav.CAVE:clue="洞内空地有机会遇敌。按 R 可以切换避敌"
	fit(clue,215,152,235,9,RUST if condition else MUTED)
	var text="E    追踪并出发"
	if condition in ["等待退潮","等待天亮"]:text="T    休整并出发"
	elif row.kind=="钟塔":text="E    查看楼层奖励" if complete else "E    选择钟塔楼层"
	elif condition:text="E    标记任务"
	elif complete:text="E    查看胜印奖励" if selected==nav.LEAGUE else "已完成"
	elif selected==nav.tracked:text="E    继续前往"
	if target and row.kind=="钟塔":fit("回声钟塔   ·   "+target[2],215,173,236,9,TEAL)
	elif target and target[0]>=0:
		var z=target[0]
		var info="当地 "+g.realm.weather(z)+"   推荐 Lv.%d"%db.d.regions[z].rank
		var required=target[1] in ["T","trainer"]
		if z>=db.monsoon.origin:
			if db.d.slopes[z-db.monsoon.origin].duel:required=true
		elif z>=db.tour.origin:
			if db.d.venues[z-db.tour.origin].duel:required=true
		elif z>=db.sand.origin:
			if db.d.ruins[z-db.sand.origin].duel:required=true
		elif z>=db.river.origin:
			if db.d.fishways[z-db.river.origin].duel:required=true
		elif z>=db.rail.origin and db.d.railstops[z-db.rail.origin].duel:required=true
		if z in g.realm.TRAINERS and z not in g.realm.defeated and required:
			info+="   对手 Lv.%d   首发 Lv.%d"%[g.realm.TRAINERS[z].level,g.db.battle_level(g.lead())]
		fit(info,215,173,236,9,TEAL)
	elif target:fit("区域   "+nav.place(g,target[0]),215,173,235,9,TEAL)
	r(212,187,240,27,SOFT if complete else GOLD)
	label(text,332,205,11,INK,true)
	r(15,220,450,36,INK)
	fit("报酬   "+nav.loot(g,selected),25,235,420,10,GOLD)
	fit("↑ ↓ 选择    ← → 换页    点击任务出发    右键停止寻路    L 旅途手记",25,249,428,9,PAPER)

func journal():
	var n=g.choice
	fit("第 %d 天   %s    %s"%[g.realm.day,g.realm.clock_text(),g.records.clock_text()],96,22,131,9,PAPER)
	chip("O   集印册",233,10,76,MINT,INK,9)
	for i in nav.LOG_PAGES.size():
		var rect=Layout.log_tab(i)
		r(rect.position.x,40,rect.size.x,22,INK if i==n else SOFT)
		fit(nav.LOG_PAGES[i],rect.get_center().x,55,rect.size.x-3,10,GOLD if i==n else INK,true)
	match n:
		0:profile()
		1:main_story()
		2:scores()
		3:port_log()
		4:field_notes()
		5:battle_notes()
		6:scrapbook()
		7:river_page()
		8:sand_page()
		9:tour_page()
		10:south_page()
	r(19,213,440,1,"c5cdb5")
	for i in 4:
		var rect=Layout.log_button(i)
		r(rect.position.x,225,106,25,"a4d7c3" if i else GOLD)
		keycap(["V","J","Y","G"][i],rect.position.x+7,241)
		label(["旅行任务","调查委托","异闻录","世界地图"][i],rect.position.x+62,241,10,INK,true)

func south_page():
	var book=g.monsoon
	var index=book.page
	var row=db.d.slopes[index]
	for stop in db.d.slopes:
		var i=stop.id
		var y=Layout.river_row(i).position.y
		r(20,y,128,17,GOLD if i==index else SOFT if i%2 else LINEN)
		r(20,y,3,17,TEAL if book.open(i) else "bbae92")
		fit(stop.name,26,y+12,48,9,INK)
		for j in 4:
			var ok=[book.open(i),book.expert(i),book.jobs[i]==3,book.bonded(g,i)][j]
			chip(["路","绣","友","缘"][j],75+j*18,y+1,16,TEAL if ok else "e2d9bc",PAPER if ok else MUTED,8)
	r(151,68,1,142,"bfcab2")
	label(row.name+"  ·  "+row.landmark,158,82,11)
	right("推荐 Lv.%d"%db.d.regions[row.zone].rank,454,82,9,TEAL)
	r(157,89,299,53,"e1ebd5")
	scenery(130,8+index,182,131)
	fit("兽径   "+db.d.weaves[index].name,205,104,135,10,INK)
	fit("馆内   "+db.d.weaves[index+book.jobs.size()].name,205,119,135,10,TEAL)
	var trail=Layout.SOUTH_TRAIL
	var migr=book.Migration.current(db,index,g.realm.night())
	var known=book.open(index)
	r(trail.position.x,trail.position.y,trail.size.x,trail.size.y,GOLD if trail.has_point(g.ui.pointer) else LINEN if known else "dedfc9")
	if known:thumbnail(migr.species,358,105,0.325)
	fit(("I  "+migr.condition+"过境") if known else "I  过境伙伴",376,103,74,9,TEAL if known else MUTED)
	fit(db.d.spirits[migr.species].name if known else "织径后查看",376,115,74,9,INK if known else MUTED)
	fit(db.d.items[row.material].name+"   "+db.d.rain_jobs[index].npc,205,134,133,9,MUTED)
	var visit=Layout.SAND_VISIT
	r(342,124,111,16,GOLD if visit.has_point(g.ui.pointer) else MINT)
	fit("K  "+("已结缘" if book.bonded(g,index) else row.condition+"望镜" if book.jobs[index]==3 else "追踪望镜线索"),397,136,104,9,INK,true)
	fit("山友  ·  "+db.d.itinerary[db.monsoon.task+1+index].name+"    "+["未接取","调查中","待交付","已完成"][book.jobs[index]],158,155,291,9,TEAL)
	for j in 4:
		var a=Layout.river_action(j)
		r(a.position.x,a.position.y,72,24,GOLD if a.has_point(g.ui.pointer) or not j else SOFT)
		fit(["E  织径","B  精绣","F  对战","Q  委托"][j],a.get_center().x,181,66,10,INK,true)
	var hint=book.watch_hint(g,index) if book.jobs[index]==3 else "↑ ↓ 选地区   ·   完成山友委托可寻找稀有伙伴"
	fit(g.note if g.note else hint,158,205,292,9,RUST if g.note else MUTED)

func tour_page():
	var book=g.tour
	var index=book.page
	var row=db.d.venues[index]
	var width=book.jobs.size()
	for stop in db.d.venues:
		var i=stop.id
		var y=Layout.river_row(i).position.y
		r(20,y,128,17,GOLD if i==index else SOFT if i%2 else LINEN)
		r(20,y,3,17,TEAL if book.open(i) else "bbae92")
		fit(stop.name,26,y+12,48,9,INK)
		for j in 4:
			var ok=[book.open(i),book.solved(i),book.recorded(i),book.jobs[i]==3][j]
			chip(["演","返","音","友"][j],75+j*18,y+1,16,TEAL if ok else "e2d9bc",PAPER if ok else MUTED,8)
	fit("首演 %d/%d    返场 %d/%d"%[book.count(book.played),width,book.count(book.encores),width],24,189,124,9,TEAL)
	fit("采音 %d/%d    乐友 %d/%d"%[book.count(book.heard),width,book.jobs.count(3),width],24,205,124,9,TEAL)
	r(151,68,1,142,"bfcab2")
	label(row.name+"  ·  "+row.landmark,158,82,11)
	right("推荐 Lv.%d"%db.d.regions[row.zone].rank,454,82,9,TEAL)
	r(157,89,299,53,"d6e7e4")
	scenery(91,index,183,128)
	fit("首演   "+db.d.charts[index].name,205,104,245,10,INK)
	fit(db.d.charts[index+width].name,205,119,245,10,TEAL)
	fit(db.d.items[row.material].name+"   "+db.d.credits[index].npc,205,134,133,9,MUTED)
	var visit=Layout.SAND_VISIT
	r(342,124,111,16,GOLD if visit.has_point(g.ui.pointer) else MINT)
	fit("K   "+("回访留声机" if book.recorded(index) else "前往采音"),397,136,104,9,INK,true)
	fit("乐友  ·  "+db.d.itinerary[db.tour.task+1+index].name+"    "+["未接取","调查中","待交付","已完成"][book.jobs[index]],158,155,291,9,TEAL)
	for j in 4:
		var a=Layout.river_action(j)
		r(a.position.x,a.position.y,72,24,GOLD if a.has_point(g.ui.pointer) or not j else SOFT)
		fit(["E  乐器","B  编曲","F  对战","Q  委托"][j],a.get_center().x,181,66,10,INK,true)
	fit(g.note if g.note else "↑ ↓ 选择场馆   ·   在室内谱台可以自由编曲并保存",158,205,292,9,RUST if g.note else MUTED)

func sand_page():
	var book=g.sand
	var index=book.page
	var row=db.d.ruins[index]
	var side=db.d.relics[index]
	var step=book.jobs[index]
	for station in db.d.ruins:
		var i=station.id
		var cell=Layout.river_row(i)
		var y=cell.position.y
		r(20,y,128,17,GOLD if i==index else SOFT if i%2 else LINEN)
		r(20,y,3,17,TEAL if book.open(i) else "bbae92")
		label(station.name,29,y+12,9,INK)
		for j in 3:
			var done=[book.open(i),book.solved(i),book.jobs[i]==3][j]
			chip(["浅","深","灵"][j],85+j*20,y+1,17,TEAL if done else "e2d9bc",PAPER if done else MUTED)
	r(151,68,1,142,"bfcab2")
	label(row.name+"  ·  "+row.landmark,158,82,11)
	right("深层 %d/%d    复原 %d/%d"%[book.count(book.deep),book.jobs.size(),book.jobs.count(3),book.jobs.size()],456,82,9,TEAL)
	r(157,89,299,53,"ecddbc")
	thumbnail(side.species,185,114,0.64)
	fit(db.d.spirits[side.species].name+"  Lv.%d"%side.level+"  ·  "+side.subject,214,104,163,10,TEAL)
	fit(side.landmark+"  ·  "+side.condition+"  ·  "+side.npc,214,119,191,9)
	fit(db.d.items[row.material].name+"   推荐 Lv.%d"%db.d.regions[row.zone].rank,214,134,125,9,MUTED)
	scenery(73,index,429,123)
	var visit=Layout.SAND_VISIT
	var fresh=book.ending or step==3
	r(342,124,111,16,GOLD if visit.has_point(g.ui.pointer) else MINT if fresh else "ded0aa")
	fit("K  "+("回访" if fresh else "倾听")+" · "+db.d.echoes[index].name,397,136,104,9,INK,true)
	var id=db.sand.task+1+index
	var status=["去见"+side.npc,"调查"+side.landmark,"前往研究室复原","已结缘"][step] if book.open(index) else "发掘浅层"
	fit(status+"    ·    "+db.d.itinerary[id].name,158,155,214,9,TEAL)
	right("已切磋" if row.zone in g.realm.defeated else "需先对战" if row.duel else "可切磋",455,155,9,MUTED)
	for n in 4:
		var cell=Layout.river_action(n)
		var x=cell.position.x
		r(x,165,72,24,GOLD if not n or cell.has_point(g.ui.pointer) else SOFT)
		fit(["E 重温" if book.solved(index) else "E 深层" if book.open(index) else "E 发掘","B 图鉴","F 对战","Q 复原"][n],x+36,181,64,10,INK,true)
	var tip="↑ ↓ 选遗迹，Q 查看复原委托。发掘时按 F 可逐格提示。"
	if db.d.zones[row.zone].badges>g.badges:tip="需要 %d 枚徽章，按 V 追踪主线。"%db.d.zones[row.zone].badges
	elif not book.open(index):tip="出发会先带你完成前置任务。第一站  ·  "+book.target(g,index)[2]
	elif book.count(book.deep)==book.jobs.size():tip="八种深层拓本已集齐。按 J 查看委托奖励。"
	fit(g.note if g.note else tip,157,204,300,9,RUST if g.note else TEAL)

func river_page():
	var book=g.river
	var index=book.page
	var row=db.d.fishways[index]
	var fish=db.d.fisheries[index]
	var z=row.zone
	for station in db.d.fishways:
		var cell=Layout.river_row(station.id)
		var y=cell.position.y
		var active=station.id==index
		r(20,y,128,17,GOLD if active else SOFT if station.id%2 else LINEN)
		r(20,y,3,17,TEAL if book.open(station.id) else "bbae92")
		label(db.d.zones[station.zone].name,29,y+12,9,INK)
		for phase in 2:
			var done=book.fishing[station.id]&(1<<phase)
			chip("夜" if phase else "昼",105+phase*20,y+1,17,TEAL if done else "e2d9bc",PAPER if done else MUTED)
	r(151,68,1,142,"bfcab2")
	label(db.d.zones[z].name+"  ·  "+row.name,158,82,11)
	right("昼夜钓记  %d / %d"%[book.fishing_count(),book.fishing.size()*2],456,82,9,TEAL)
	for phase in 2:
		var cell=Layout.fishing_record(phase)
		var x=cell.position.x
		var marked=bool(book.fishing[index]&(1<<phase))
		var family=fish.moon if phase else fish.sun
		var bg="294463" if phase else "e7dbac"
		var color=PAPER if phase else INK
		r(x,92,148,47,bg)
		if cell.has_point(g.ui.pointer):r(x,136,148,3,GOLD if phase else TEAL)
		thumbnail(family,x+25,114,0.50,g.sea.advanced(g,family,fish))
		fit(("2 夜钓" if phase else "1 昼钓")+" · "+g.sea.catch_name(g,family,fish),x+49,110,97,9,color)
		fit("Lv.%d–%d  "%[fish.low,fish.high]+("已记" if marked else "未记"),x+49,127,94,9,MINT if phase and marked else TEAL if marked else color)
	var best=book.best[index]
	var ideal=book.pool.distance(row.initial,row.ladder)
	var text="最佳 %d 步"%best if best else "已调 %d 步"%book.turns[index] if book.turns[index] else "未接通"
	fit(text+"  /  最少 %d 步"%ideal,157,155,134,9,TEAL)
	right(("鱼碑已读" if book.stones&(1<<index) else "鱼碑未读")+"   "+("切磋过" if z in g.realm.defeated else "未对战")+"   "+("已交付" if book.jobs[index]==2 else "委托中" if book.jobs[index] else "未接单"),456,155,9,MUTED)
	for n in 4:
		var cell=Layout.river_action(n)
		var x=cell.position.x
		r(x,165,72,24,GOLD if not n or cell.has_point(g.ui.pointer) else SOFT)
		fit(["E 试演" if best else "E 调水","B 鱼碑","F 对战","Q 委托"][n],x+36,181,64,10,INK,true)
	var tip="↑ ↓ 选河岸，点鱼群前往。途中可先解闸，抵达后可等候。"
	if db.d.zones[z].badges>g.badges:tip="需要 %d 枚徽章，按 V 追踪主线。"%db.d.zones[z].badges
	elif not book.open(index):tip="点击鱼群会先指引调水。第一站  ·  "+book.target(g,index)[2]
	if book.fishing_count()==book.fishing.size()*2:tip="昼夜钓记已集齐。按 J 查看洄游观察站奖励。"
	fit(g.note if g.note else tip,157,204,300,9,RUST if g.note else TEAL)

func profile():
	var rec=g.records
	var u=g.lead()
	oval(73,116,44,38,"b9ddc0")
	oval(73,144,28,4,"73b79a")
	thumbnail(u.id,73,113,1.0,db.evolved(u))
	fit("%s Lv.%d"%[db.title(u),u.lv],73,173,99,10,INK,true)
	fit("首发  ·  "+db.types(u.id),73,189,98,9,TEAL,true)
	var rows=[
		["伙伴",str(g.units.size())],["家族","%d / %d"%[rec.family_count(db),db.d.spirits.size()]],["图鉴","%d / %d"%[rec.bonded.size(),db.dex.size()]],
		["战斗",str(rec.battles)],["胜利",str(rec.wins)],["收服",str(rec.catches)],
		["步数",str(rec.steps)],["起竿",str(rec.fishing)],["到访",str(rec.visited.size())],
		["总胜印","%d / %d"%[g.realm.defeated.size(),g.realm.TRAINERS.size()]],["遗迹","%d / %d"%[g.story.bells.size(),db.mail.origin-2]],["宝箱","%d / %d"%[g.story.chests.size(),g.story.fields.size()]]
	]
	for i in rows.size():
		var x=133+i%3*108
		var y=74+i/3*29
		r(x,y,104,26,SOFT if i/3%2 else LINEN)
		label(rows[i][0],x+7,y+17,9,MUTED)
		right(rows[i][1],x+96,y+17,10)
	fit("徽章 %d / 2    ·    金币 %d    ·    %s"%[g.badges,g.coins,nav.place(g,nav.node(g))],133,204,325,10,TEAL)

func main_story():
	var steps=[
		["失落的航图","集结伙伴，通过村东桥上的考验",g.badges>0],
		["古铃与麦穗","竹溪林的笛声和风车岭的叶片",2 in g.story.bells and 7 in g.story.bells],
		["湖心的信号","月影湖码头，取得月影徽章",g.badges==2],
		["日晷上的信","去晨曦庭寻找信中遗漏的字",11 in g.story.bells],
		["守夜的星龙","到星落潭寻找三只幼崽",g.story.finished],
		["归航的第三声","海峡两岛点灯，向领航员报平安",bool(g.sea.flags&16)]
	]
	var active=true
	for i in steps.size():
		var a=steps[i]
		var y=71+i*22
		var on=not a[2] and active
		r(23,y,434,20,SOFT if a[2] else GOLD if on else LINEN)
		chip("完成" if a[2] else "当前" if on else "未到",30,y+3,35,TEAL if a[2] else INK,PAPER)
		fit(a[0],77,y+14,109,10)
		fit(a[1],196,y+14,254,9,MUTED)
		if on:active=false

func scores():
	for z in range(2,db.mail.origin):
		var i=z-2
		var x=22+(i%2)*221
		var y=71+(i/2)*23
		var known=z in g.story.scores or z in g.story.bells
		r(x,y,216,21,SOFT if z in g.story.bells else LINEN)
		chip("鸣" if z in g.story.bells else "谱" if known else "?",x+5,y+3,17,TEAL if z in g.story.bells else "617388",PAPER)
		fit(db.d.zones[z].name+" · "+g.story.fields[i].land,x+29,y+14,103,9)
		right(g.story.melody(z) if known else "问"+g.story.PEOPLE[i],x+210,y+14,9,TEAL if known else MUTED)

func note_rows(rows):
	for i in rows.size():
		var y=72+i*27
		r(22,y,436,25,SOFT if not i%2 else LINEN)
		fit(rows[i][0],30,y+16,88,10,TEAL)
		fit(rows[i][1],122,y+16,330,9)

func port_log():
	var w=g.realm
	note_rows([
		["潮灯港","风铃湾红顶屋向南，从栈道进入。"+g.port.goal()],
		["矿道",g.port.summary(g,0)+"   ·   引路灯 %d / 3"%g.port.count_lights()],
		["潮汐",w.format_time(w.field.dusk)+" 至 "+w.format_time(w.field.dawn)+" 退潮    "+g.port.summary(g,1)],
		["生态调查",g.port.summary(g,2)],
		["双岛航线",g.sea.journal(g)]
	])

func field_notes():
	var rest=g.realm.format_time(db.field.rest_am)+" / "+g.realm.format_time(db.field.rest_pm)
	note_rows([
		["移动与交谈","方向键或 WASD 移动，E 互动。点击地面前往，点人物交谈。"],
		["路线与遇敌","G 查看路网，N 开关小地图，R 开关避敌。右键停止寻路。"],
		["休整与存档","T 全队休整至 "+rest+"。F5 快存，F6 管理三个档位。"],
		["图鉴与育幼","I 图鉴按 G 找栖息地。缺初始形态时，与进化形态结缘后按 C 育幼。"],
		["旅途与设置","M 查看分布或快速旅行。Esc 调整设置，P 切换音乐，F11 全屏。"]
	])

func battle_notes():
	note_rows([
		["配招","K 携带四招。至少保留一招零消耗攻击。按 R 预览推荐组合。"],
		["先后手","先比优先级，再比速度。零消耗攻击可恢复能量。F 查看详细预览。"],
		["伙伴","Q 自选替补。H 打开补给，C 净化异常。使用道具或换人消耗行动。"],
		["野外收服","B 选球。降低体力、施加异常或满足球的条件会提高成功率。"],
		["遗迹与天气","本地遗迹共鸣后初始能量 +%d。留意天气加成，Y 查看限定异闻。"%db.field.resonance]
	])

func narrative():
	var story=g.story
	if g.mode=="tune":
		tune()
		return
	r(0,0,480,270,"0e243738")
	if story.stamp_awarded:view.museum.stamp_reward()
	var text=story.lines[story.page]
	var parts=lines(text,402,11)
	var top=144-maxi(0,parts.size()-3)*16
	banner(18,top,444,258-top,PAPER,"5e908b")
	r(22,top+4,436,23,INK)
	r(23,top+27,434,2,"e5be6a")
	star(35,top+15,GOLD)
	var adjustable=g.realm.can_scale(g)
	fit(story.heading,45,top+19,230 if adjustable else 321,11,GOLD)
	if adjustable:
		var box_at=Layout.DIALOG_SCALE
		var w=g.realm
		var base=w.TRAINERS[w.pending].level
		var target="进阶 Lv.%d"%w.scaled_level(g,w.pending) if w.match_level==base else "原级 Lv.%d"%base
		chip("R  切换至"+target,box_at.position.x,box_at.position.y+3,box_at.size.x,GOLD if box_at.has_point(g.ui.pointer) else MINT,INK,9)
	right("%d / %d"%[story.page+1,story.lines.size()],444,top+19,10,PAPER)
	for i in parts.size():
		fit(parts[i],38,top+46+i*16,404,11)
	var last=story.page+1==story.lines.size()
	var fight=last and (g.summon>=0 or story.start_fight or g.realm.pending>=0)
	r(30,224,420,1,"d6caae")
	if g.prep.source(g):chip("F   查看备战",121,231,110,MINT,INK,9)
	if story.page:chip("← 上一页",35,231,73,SOFT,INK,9)
	chip("空格   "+("接受挑战" if fight else "继续旅行" if last else "下一页"),245,231,108,GOLD,INK,9)
	chip("Esc  暂离" if fight else "Esc  跳过",367,231,78,SOFT,INK,9)

func tune():
	var s=g.story
	r(0,0,480,270,"13233e8f")
	banner(60,47,360,175,PAPER,"7ec4b3")
	r(64,51,352,27,INK)
	fit(s.fields[g.zone-2].land+"   /   遗迹调音",79,69,263,12,GOLD)
	chip("Esc 返回",354,57,55,"416075",PAPER)
	for i in 3:
		var x=99+i*96
		r(x,95,89,49,GOLD if i==g.choice else SOFT)
		keycap(str(i+1),x+5,109)
		label(s.NOTES[i],x+45,126,15,INK,true)
		r(x,151,89,24,INK if i<s.answer.length() else LINEN)
		label(s.NOTES[int(s.answer[i])] if i<s.answer.length() else "—",x+44,167,11,GOLD if i<s.answer.length() else MUTED,true)
	chip("撤回一音",74,189,57,"b9d7c7",INK)
	fit(g.note,143,200,258,9)

func scrapbook():
	var post=g.post
	for i in db.d.isles.size():
		var area=Layout.letter(i)
		var x=area.position.x
		var y=area.position.y
		var a=db.d.isles[i]
		var selected=i==nav.letter_index
		var read=i in post.letters
		r(x,y,130,17,GOLD if selected else SOFT if read else LINEN)
		scenery(15,13 if read else 15,x+11,y+16,Color.WHITE if read else "b1b4b9")
		fit(db.d.zones[a.zone].name,x+23,y+12,50,9)
		right("已读" if read else "未读" if not post.gate(g,a.zone) else "待通航",x+123,y+12,8,TEAL if read else MUTED)
	var i=nav.letter_index
	var station=db.d.stations[i]
	var a=db.d.isles[i]
	var read=i in post.letters
	r(155,67,304,144,"f4eaca")
	fit(station.source if read else g.port.NAMES[a.zone],165,84,188,11,TEAL)
	right("已读 %d / %d"%[post.letters.size(),db.d.stations.size()],448,84,9,MUTED)
	r(166,91,281,1,"d4bf96")
	var why=post.gate(g,a.zone)
	var hint="前往"+g.port.NAMES[a.zone]+"的信柜收录来信。之后随时可以回到这里翻阅。"
	paragraph(station.text if read else hint,166,107,279,14,10)
	var recipe=post.today(g,i)
	fit("信灯  %d / %d    ·    沿途委托  %d / %d    ·    寄件  %d"%[post.stamps,db.d.isles.size(),post.jobs.count(2),post.jobs.size(),post.orders],166,152,278,9,TEAL)
	var order="今日驿单已寄出" if post.ordered[i]>=g.realm.day else "今日收件  %s ×%d   ·   现有 %d"%[db.d.items[recipe.item].name,recipe.amount,g.bag[recipe.item]]
	fit(why if why else order,166,172,277,10,RUST if why else INK)
	chip("B  前往订单板",163,188,145,"c8c6b3" if why else MINT,INK,9)
	chip("E  前往信柜",319,188,130,"c8c6b3" if why else GOLD,INK,9)
