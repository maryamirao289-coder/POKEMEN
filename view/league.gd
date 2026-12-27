extends "res://view/league_paint.gd"
var squads
var duel

func _init(canvas):
	super(canvas)
	squads=preload("res://view/league_squads.gd").new(canvas)
	duel=preload("res://view/league_duel.gd").new(canvas)

func draw():
	if s.page=="cover":cover();return
	if s.page in ["act","replay","film"]:
		duel.scene()
	elif s.page in ["home","config","join","room","waiting","sync","error","end","break","help"]:
		backdrop(53 if s.page=="home" else rules.arena().backdrop)
		match s.page:
			"home":home()
			"config":config()
			"join":connect_panel()
			"room","waiting","sync","error":waiting()
			"end","break":duel.result()
			"help":help()
	else:
		r(0,0,480,270,"132641")
		for y in 7:
			for x in 13:
				if (x+y)%2==0:r(x*38,y*40,38,40,"162944")
		match s.page:
			"build":squads.build()
			"analysis":squads.analysis()
			"select":squads.select_party()
			"records":squads.records()
			"switch","captain":duel.switch_party()
			"history","team":duel.inspect()
			_:squads.picker()
	if s.modal:confirmation()
	elif s.note and s.page!="error":
		var size=clampf(view.width(s.note,10)+31,155,462)
		banner((480-size)*0.5,5,size,24,"5d2f43","ffb079")
		fit(s.note,240,21,size-13,10,PALE,true)

func home():
	for pos in [Vector2(0,2),Vector2(2,0),Vector2(-2,0),Vector2(0,-2)]:
		label("星 铃 竞 技 场",240+pos.x,37+pos.y,23,INK,true)
	label("星 铃 竞 技 场",240,37,23,"ffedbb",true)
	scenery(75,13,130,39)
	scenery(75,10,350,40)
	chip("独立模式     ·     全图鉴开放     ·     自由配队",129,45,222,"122743",LIGHT)
	var desc={"solo":"与预设战队切磋  ·  3 档难度","local":"两人共用屏幕，轮流锁定指令","host":"房主选定赛制，等待朋友加入","join":"输入同一局域网的房主地址","tour":"三座奖杯，四轮连战夺冠","records":"查看赛果、连胜与冠军纪念"}
	var icons={"solo":2,"local":13,"host":12,"join":14,"tour":10,"records":7}
	for b in Menu.list(s,true):
		var key=b[1]
		if key not in desc:plain(b[0],key,b[2]);continue
		var on=key==s.focus
		var x=b[0].position.x
		var y=b[0].position.y
		banner(x,y,203,43,GOLD if on else "1c3451","fff5bb" if on else "6290ad")
		var shade=INK if on else PALE
		r(x+38,y+8,1,27,"c1854b" if on else "4b6c8e")
		scenery(75,icons[key],x+20,y+34)
		label(b[2],x+47,y+18,12,shade)
		fit(desc[key],x+47,y+32,150,8,"4b5366" if on else LIGHT)
		if on:star(x+186,y+13,"c97637")
	label("不会消耗冒险存档的道具",240,239,9,DIM,true)

func details():
	return {
		"size":["出战位",rules.size_text()],
		"series":["局数","单局" if rules.series==1 else "三局制"],
		"format":["赛制",rules.CLASSES[rules.format]],
		"draft":["选取范围","共享 %d 个家族"%rules.cfg.draft_size if s.draft() else "全图鉴"],
		"sky":["天气",weather()],
		"stadium":["场地",rules.arena().name],
		"level":["练习难度",s.LEVELS[s.ai_level]],
		"rival":["对手","从共享池抽取" if s.draft() else db.d.lineups[s.opponent].name],
		"cup":["奖杯",db.d.cups[s.cup].name]
	}

func config():
	head(s.caption(),"点击切换   ·   ← → 调整    ↑ ↓ 选择")
	var names=details()
	for b in Menu.list(s,true):
		var key=b[1]
		if key not in names:plain(b[0],key,b[2],key=="start");continue
		var y=b[0].position.y
		var on=key==s.focus
		banner(18,y,221,21,GOLD if on else MID,PALE if on else "466583")
		label(names[key][0],29,y+14,9,INK if on else DIM)
		fit("‹   "+names[key][1]+"   ›",160,y+14,138,10,INK if on else PALE,true)
	banner(249,37,212,220,BG,"6388a3")
	if s.kind==s.MODE_CUP:
		var cup=db.d.cups[s.cup]
		scenery(75,8+s.cup,354,77)
		label(cup.name,354,96,13,GOLD,true)
		fit(cup.text,354,111,195,9,LIGHT,true)
		for i in 4:
			var row=db.d.lineups[[cup.first,cup.second,cup.third,cup.final][i]]
			chip(str(i+1),260,127+i*22,18,"78435a" if i==3 else BUTTON,PALE)
			fit(row.npc,285,138+i*22,90,9,PALE)
			right(row.element+"  "+row.name,451,138+i*22,8,MINT)
		fit("已夺冠 %d 次"%s.book.medals[s.cup],355,237,181,10,GOLD,true)
		paragraph("四轮单局淘汰赛。全程使用同一套阵容，每轮开始时恢复全部体力。",24,117,202,17,10,PALE)
		paragraph("采用均衡规则，场地和天气由对手决定。",24,185,202,17,9,MINT)
		return
	art(rules.arena().backdrop,255,43,200,74)
	chip(rules.arena().name,262,49,69,BG,GOLD)
	fit(["每只精灵采用相同的种族值总量，","沿用冒险模式的基础属性、","只使用可进化家族的初始形态，"][rules.format],354,136,194,10,PALE,true)
	fit(["保留各项强弱比例。","进化加成与定位加成。","按均衡规则分配数值。"][rules.format],354,150,194,10,PALE,true)
	r(261,161,186,1,"3f5974")
	if s.kind==s.MODE_SOLO and not s.draft():
		var row=db.d.lineups[s.opponent]
		fit(row.npc+"  ·  "+row.landmark,354,179,193,9,GOLD,true)
		var ids=row.roster.split("|")
		for i in rules.registered():
			var x=355+(i-(rules.registered()-1)*0.5)*31
			thumbnail(int(ids[i]),x,202,0.39,rules.format!=2 and db.d.spirits[int(ids[i])].evolve>0)
		fit("每局看过六人名单，再暗选三位出战" if rules.preview else row.text,355,237,193,9,LIGHT,true)
	else:
		var desc="双方从相同的随机家族池里独立配队，允许双方选中相同的精灵。" if s.draft() else "双方面向全部形态自由组队。每队同家族限一只，装备可以重复。"
		if rules.preview:desc="双方各带六位。每局先看对方的精灵和属性，再暗选三位出战。第一位先发。"
		paragraph(desc,265,181,179,15,9,LIGHT)
		fit("Lv.%d    统一个体值    锁定后结算"%rules.cfg.level,355,237,193,9,GOLD,true)

func connect_panel():
	banner(85,53,314,164,BG,"6194ae")
	label("加入局域网房间",242,81,14,PALE,true)
	for b in Menu.list(s,true):plain(b[0],b[1],b[2] if b[1]!="ip" else (s.address if s.address else "输入房主 IPv4 地址"),b[1]=="connect")
	fit("例如  192.168.1.8    ·    TCP 端口 %d"%rules.cfg.port,241,145,271,9,LIGHT,true)
	fit("双方需使用相同的游戏版本和数值表",240,205,275,8,DIM,true)

func waiting():
	banner(68,40,344,191,BG,"e6ae60")
	scenery(75,14 if s.online() else 3,240,81)
	var message={"waiting":"已锁定，等待对手","sync":"正在核对回合","room":"等待朋友加入" if s.kind==s.MODE_HOST else "正在连接房间","error":"本场已结束"}
	label(message[s.page],240,104,15,GOLD,true)
	if s.page=="room" and s.kind==s.MODE_HOST:
		var addr="  /  ".join(s.ips) if s.ips else "未找到局域网地址，请检查网络"
		fit(addr,240,130,314,12,PALE,true)
		fit("双方同一局域网   ·   TCP 端口 %d"%rules.cfg.port,240,149,310,9,LIGHT,true)
		fit(rule_text(),240,172,306,9,MINT,true)
	elif s.page=="error":
		fit(s.note,240,142,311,10,PALE,true)
	else:
		fit(rule_text(),240,135,306,10,PALE,true)
		fit("当前进度不写入冒险存档",240,162,303,9,LIGHT,true)
	for b in Menu.list(s,true):plain(b[0],b[1],b[2])

func cover():
	r(0,0,480,270,"111d34")
	banner(85,37,310,192,"192d48",SIDES[s.side])
	scenery(75,s.side,240,85)
	label("请将屏幕交给"+s.COLORS[s.side],240,115,16,SIDES[s.side],true)
	label("独立配队，确认后交给对方" if s.curtain_page=="build" else "看过对方名单后，秘密挑选三位伙伴" if s.curtain_page=="select" else "为下一局秘密选择首发" if s.curtain_page=="captain" else "确认周围没有人看到你的选择",240,142,10,LIGHT,true)
	for b in Menu.list(s,true):plain(b[0],b[1],b[2])
	if s.modal:confirmation()

func confirmation():
	r(0,0,480,270,"0a1129ac")
	banner(88,78,304,114,BG,"e5ae60")
	var reason={"random":"随机替换整支队伍？","order":"确认本回合指令","overwrite":"覆盖已存阵容？","delete":"永久清空这个阵容？","leave":"结束本场并离开？"}
	label(reason[s.modal],240,104,13,GOLD,true)
	var hint="未保存的配队改动会丢失"
	if s.modal=="order":
		var order=s.modal_value
		var u=s.fight.front(s.side)
		if order>=4:hint="替换为  "+db.title(s.fight.teams[s.side][order-4])
		else:
			var m=db.d.skills[u.moves[order]]
			hint=db.title(u)+"   ·   "+m.name+"     "+str(m.cost)+" 能"
	elif s.modal in ["overwrite","delete"]:hint="阵容 %02d    ·    冒险进度不受影响"%(s.modal_value+1)
	elif s.modal=="leave" and s.fight:hint="本场中止，不计入战绩"
	fit(hint,240,134,266,11,PALE,true)
	for b in Menu.list(s):plain(b[0],b[1],b[2])

func help():
	head("比赛规则","星铃竞技场  /  冒险存档与竞技场分开")
	banner(16,41,448,181,BG,"47688d")
	var lines_text=[
		["选队","全员 Lv.%d。同一家族限选一位，两边可以选相同家族。"%rules.cfg.level],
		["招式","每只带四招，含一招零耗攻击。能学习的技能书招式免费选。"],
		["锁定","双方暗选指令，换人先执行，然后按先制与速度出招。"],
		["替换","主动换人要承受对手的攻击。倒下可自由补位，不消耗回合。"],
		["胜负","先击倒对方全队者获胜。到回合上限先比存活数，再比体力占比。"],
		["局数","三局制先获两胜或三局后领先即获胜。局间可重选首发，平局不加分。"],
		["连接","同机轮流操作。局域网需在可信的同一网络内，房主建房，朋友输入地址。"]]
	for i in lines_text.size():
		chip(lines_text[i][0],26,52+23*i,39,MID,GOLD)
		fit(lines_text[i][1],77,63+23*i,374,9,PALE)
	for b in Menu.list(s,true):plain(b[0],b[1],b[2])
