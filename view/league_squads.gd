extends "res://view/league_paint.gd"
func build():
	var current=s.summary_unit()
	var row=s.entry()
	var f=db.dex[row.form-1]
	var specie=db.d.spirits[f.family]
	head(s.COLORS[s.side]+"配队  /  "+s.caption(),rule_text())
	banner(166,33,307,75,"1d324f","4c7699")
	r(171,37,53,42,"325478")
	mon(row,197,58,0.57)
	fit("%03d  %s"%[row.form,f.name],231,50,99,11,PALE)
	fit(db.types(f.family)+"   "+specie.role,231,65,95,9,MINT)
	label("Lv.%d  ·  同族限一只"%current.lv,231,77,8,DIM)
	for i in 6:
		var x=328+i%3*46
		var y=50+i/3*19
		label(["体","攻","防","特","抗","速"][i],x,y,8,DIM)
		right(str(db.stat(current,i)),x+37,y,10,PALE)
	if rules.registered()<6:
		var y=39+rules.registered()*29
		banner(10,y,149,168-rules.registered()*29,"172b45","355676")
		fit("未出场的队位",84,y+16,132,9,DIM,true)
		fit("本场每队 "+str(rules.registered())+" 位伙伴",84,y+31,132,9,LIGHT,true)
		if rules.registered()==1:
			mon(row,85,y+83,1.0)
	for b in Menu.list(s,true):
		var rect=b[0]
		var key=b[1]
		var x=rect.position.x
		var y=rect.position.y
		var selected=s.focus==key
		if key.begins_with("squad"):
			var index=int(key.substr(5))
			var member=s.rosters[s.side][index]
			var focus=index==s.edit_id
			banner(x,y,149,27,GOLD if selected else "266178" if focus else "243c59","fff4bd" if selected else MINT if focus else "496a89")
			label(str(index+1),x+7,y+17,9,INK if selected else DIM)
			mon(member,x+31,y+14,0.345)
			fit(name_of(member),x+48,y+12,92,9,INK if selected else PALE)
			var family=db.dex[member.form-1].family
			fit(db.types(family)+"  ·  "+("首发" if not index and not rules.preview else db.d.spirits[family].role),x+48,y+23,91,8,"36506b" if selected else MINT)
			if focus:r(x+141,y+6,4,15,"dc8350" if selected else GOLD)
		elif key.begins_with("move"):
			move_card(rect,key,int(key.substr(4)),current)
		elif key=="gear":
			plain(rect,key,"    "+gear_name(row.gear))
			item_texture(row.gear,x+15,y+20)
		else:plain(rect,key,b[2],key=="ready")
	var hint="Tab 切换队员   ·   点招式换招   ·   点击装备换装"
	if s.focus.begins_with("move"):
		var m=db.d.skills[current.moves[int(s.focus.substr(4))]]
		hint=db.effect_text(m)+"  ·  触发 %d%%"%m.chance if m.chance else db.effect_text(m)
	elif s.focus=="presets" and s.can_lessons():hint="预设阵容中还有战术练习队，先看打法再载入"
	elif s.focus=="suggest":hint="预览定位、先制、控场与连携配招，确认后再应用"
	elif s.focus=="gear" and row.gear>=0:
		var gear=db.d.items[row.gear]
		hint=gear.effect+" +"+str(gear.value)
		if row.gear in db.bindings:hint+="   ·   每场一次   "+db.bindings[row.gear].text
	elif rules.preview:hint="先锁定六人名单，再看对方队伍，挑选三位出战。"
	elif s.draft():hint="双方共用 %d 个候选家族，独立挑选。"%rules.pool.size()
	fit(hint,317,215,302,9,LIGHT,true)
	if s.remote_ready:chip("对手已就绪",10,208,84,MINT)
	elif rules.preview:fit("每局重选三位",83,219,142,9,GOLD,true)
	else:fit("首发   "+name_of(s.rosters[s.side][0]),83,219,142,9,GOLD,true)

func lessons():
	var row=s.lessons[s.lesson_index]
	var member=s.lesson_member
	head("战术练习队   /   "+("陪练" if s.lesson_origin=="spar" else "本队"),"1 – 3  切换    ·    点队员看四招")
	for b in Menu.list(s,true):
		var key=b[1]
		var rect=b[0]
		var x=rect.position.x
		var y=rect.position.y
		var active=key==s.focus
		if key.begins_with("lesson"):
			var i=int(key.substr(6))
			var on=i==s.lesson_index
			banner(x,y,rect.size.x,24,GOLD if active else "20616f" if on else MID,"fff1ac" if active else MINT if on else "44617e")
			chip(str(i+1),x+8,y+5,16,BG,GOLD if on else PALE)
			fit(b[2],x+81,y+16,112,11,INK if active else PALE,true)
			if on:r(x+1,y+21,rect.size.x-2,2,INK if active else MINT)
		elif key.begins_with("inspect"):
			var i=int(key.substr(7))
			var slot=row.team[i]
			var species=db.d.spirits[db.dex[slot.form-1].family]
			var accent=type_color(species.primary)
			banner(x,y,rect.size.x,rect.size.y,"235262" if member==i else MID,GOLD if active else MINT if member==i else "42617e")
			r(x+3,y+3,68,2,accent)
			mon(slot,x+37,y+29,0.73)
			fit(name_of(slot),x+37,y+61,70,10,GOLD if active else PALE,true)
			fit(db.types(species.id)+" · "+db.d.styles[slot.style].name,x+37,y+75,70,8,LIGHT,true)
		else:plain(rect,key,b[2],key=="apply_lesson" or key=="tips" and member<0)
	banner(10,151,459,76,BG,"355676")
	if member<0:
		var lines=[row.opener,row.combo,row.caution]
		for i in lines.size():
			chip(["开局","衔接","留意"][i],18,159+i*23,33,["246178","236050","834853"][i],PALE,9)
			fit(lines[i],59,170+i*23,401,9,LIGHT)
	else:
		var slot=row.team[member]
		var unit=rules.fighter(slot,member+1)
		fit(name_of(slot)+"   ·   "+gear_name(slot.gear)+"   ·   "+db.d.styles[slot.style].text,21,168,436,10,GOLD)
		for i in 4:
			var move=db.d.skills[slot.moves[i]]
			var x=19+i%2*223
			var y=177+i/2*23
			chip(move.element+move.kind,x,y,26,type_color(move.element),INK)
			fit(move.name,x+30,y+11,75,9,PALE)
			fit("威 %d   先 %+d   %d 能"%[move.power,move.priority,move.cost],x+108,y+11,103,9,MINT if move.cost<=unit.energy else DIM)

func advice():
	var member=s.entry()
	var unit=s.summary_unit()
	var plan=s.proposals[s.proposal]
	var moves=plan.moves if plan.moves else member.moves
	head("配招工坊   /   "+name_of(member),"1 – 4  切换方案     ·     R  应用")
	for b in Menu.list(s,true):
		var key=b[1]
		var rect=b[0]
		var x=rect.position.x
		var y=rect.position.y
		var active=s.focus==key
		if key.begins_with("plan"):
			var i=int(key.substr(4))
			var on=s.proposal==i
			var usable=not s.proposals[i].moves.is_empty()
			banner(x,y,rect.size.x,24,GOLD if active else "20616f" if on else MID,"fff1ac" if active else MINT if on else "44617e")
			chip(str(i+1),x+7,y+5,15,BG,GOLD if on else PALE if usable else DIM)
			fit(b[2] if usable else b[2]+" · 缺招",x+65,y+16,82,10,INK if active else PALE if usable else DIM,true)
			if on:r(x+1,y+21,rect.size.x-2,2,INK if active else MINT)
		elif key.begins_with("detail"):
			var i=int(key.substr(6))
			var old=db.d.skills[member.moves[i]]
			var m=db.d.skills[moves[i]]
			var changed=m.id!=old.id
			var shade=INK if active else PALE
			var muted="40516b" if active else LIGHT
			banner(x,y,459,26,GOLD if active else "1b4658" if changed else MID,"fff7b7" if active else "49929b" if changed else "3d5c7a")
			label(str(i+1),18,y+17,9,muted)
			r(33,y+4,3,18,type_color(old.element))
			fit(old.name,42,y+17,72,10,shade)
			label("→" if changed else "＝",119,y+17,10,INK if active else MINT if changed else DIM,true)
			r(134,y+4,3,18,type_color(m.element))
			fit(m.name,144,y+17,65,10,shade)
			if m.id in plan.highlight:chip("核心",207,y+6,24,"843e55",PALE,8)
			fit(m.element+" · "+m.kind,252,y+17,40,9,muted,true)
			right(str(m.power),312,y+17,10,shade)
			right("%d%%"%m.accuracy,368,y+17,9,muted)
			right(str(m.cost),407,y+17,10,INK if active else MINT if m.cost<=unit.energy else GOLD)
			right(("+" if m.priority>0 else "")+str(m.priority),455,y+17,10,shade)
		else:plain(rect,key,b[2],key=="apply_plan")
	fit(plan.tip,240,73,452,10,GOLD if not plan.moves else LIGHT,true)
	label("当前招式",42,90,8,DIM)
	label("预览" if plan.moves else "保留现有招式",144,90,8,DIM)
	label("属性",252,90,8,DIM,true)
	for pair in [[312,"威力"],[368,"命中"],[407,"能量"],[455,"先制"]]:right(pair[1],pair[0],90,8,DIM)
	var detail="点选招式查看效果     ·     只调整当前伙伴的四招"
	if s.focus.begins_with("detail"):
		var m=db.d.skills[moves[int(s.focus.substr(6))]]
		detail=m.name+"  ·  "+db.effect_text(m)+("  ·  触发 %d%%"%m.chance if m.chance else "")
	elif plan.moves==member.moves:detail="当前搭配已符合这套方案。可以选择其他打法。"
	elif not plan.moves:detail="无法使用此方案，现有招式会保留。"
	fit(detail,240,222,452,9,MINT,true)
	if not plan.moves or plan.moves==member.moves:
		fit("当前无需更换" if plan.moves else "缺少可组合的招式",390,250,145,10,DIM,true)
	else:
		var delta=0
		for i in moves.size():delta+=int(moves[i]!=member.moves[i])
		fit("更改 %d 栏"%delta,224,250,101,10,GOLD,true)

func select_party():
	var lineup=s.selection
	var selected=lineup.picks[s.side]
	var opponent=1-s.side
	head(s.COLORS[s.side]+"选将   /   "+rules.size_text(),weather()+"    ·    "+("三局制" if rules.series>1 else "单局"))
	fit("对方名单     ·     只展示形态和属性",12,42,254,9,SIDES[opponent])
	if s.remote_ready:right("对手已锁定",463,42,9,MINT)
	for i in rules.registered():
		var other=lineup.teams[opponent][i]
		var x=11+77*i
		banner(x,47,73,42,"233b57","395573")
		mon(other,x+16,66,0.41)
		fit(name_of(other),x+32,64,39,9,PALE)
		fit(db.types(db.dex[other.form-1].family),x+32,77,39,8,LIGHT)
		if lineup.blocked[opponent]==i:chip("禁",x+3,49,15,"97303f",PALE)
	fit("我方阵容    ·    首位先发    ·    再点取消",12,103,277,9,MINT)
	right("已选 %d / %d"%[selected.size(),rules.size],463,103,9,GOLD)
	var hint="按 1 到 6 或点击卡片选择，锁定前可随时重选"
	for b in Menu.list(s,true):
		var key=b[1]
		if not key.begins_with("pick"):
			plain(b[0],key,b[2],key=="deploy" and selected.size()==rules.size)
			continue
		var i=int(key.substr(4))
		var member=lineup.teams[s.side][i]
		var order=selected.find(i)
		var x=b[0].position.x
		var y=b[0].position.y
		var on=key==s.focus
		var ink=INK if on else PALE
		banner(x,y,150,40,GOLD if on else "216258" if order>=0 else MID,"fff1b8" if on else "60debe" if order>=0 else "4d7295")
		mon(member,x+21,y+19,0.49)
		chip(str(i+1),x+2,y+2,12,BG,LIGHT)
		fit(name_of(member),x+44,y+15,62,10,ink)
		fit(db.types(db.dex[member.form-1].family)+"   "+gear_name(member.gear),x+44,y+30,100,8,"36506b" if on else LIGHT)
		if lineup.blocked[s.side]==i:
			r(x,y,150,40,"182337b0")
			chip("本局禁选",x+50,y+13,56,"a23949",PALE)
		if order>=0:chip("先发" if order==0 else "第 "+str(order+1),x+110,y+4,34,"f5b751" if not on and not order else BG,INK if not on and not order else MINT)
		if on:
			var names=member.moves.map(func(id):return db.d.skills[id].name)
			hint=name_of(member)+"    ·    "+"    ".join(names)
	fit(hint,240,213,450,10,LIGHT,true)
	for i in rules.size:
		var x=174+55*i
		if i<selected.size():mon(lineup.teams[s.side][selected[i]],x,243,0.44)
		else:chip(str(i+1),x-11,238,22,MID,DIM)

func analysis():
	var rows=s.scouting
	var index=int(s.focus.substr(7)) if s.focus.begins_with("element") else s.match_type
	var detail=rows[index]
	var covered=rows.filter(func(row):return row.cover>0).size()
	head("阵容攻防",s.COLORS[s.side]+"   ·   克制覆盖   %d / %d 属性"%[covered,rows.size()])
	fit("每栏按队员计数     攻  能克制该属性     抗  能抵抗该属性招式     弱  被该属性克制",240,40,451,8,LIGHT,true)
	for b in Menu.list(s,true):
		var key=b[1]
		var x=b[0].position.x
		var y=b[0].position.y
		var on=key==s.focus
		if key.begins_with("element"):
			var i=int(key.substr(7))
			var row=rows[i]
			banner(x,y,112,27,GOLD if on else "246072" if i==index else MID,PALE if on else MINT if i==index else "496a89")
			chip(row.element,x+5,y+6,17,type_color(row.element),INK)
			label("攻 "+str(row.cover),x+28,y+17,9,INK if on else MINT if row.cover else DIM)
			label("抗 "+str(row.resist),x+57,y+17,9,INK if on else LIGHT if row.resist else DIM)
			label("弱 "+str(row.weak),x+84,y+17,9,INK if on else "ffa286" if row.weak else DIM)
		elif key.begins_with("squad"):
			var i=int(key.substr(5))
			var unit=detail.units[i]
			var entry=s.rosters[s.side][i]
			var m=db.d.skills[unit.move]
			banner(x,y,228,26,GOLD if on else MID,PALE if on else "527293")
			mon(entry,x+14,y+13,0.31)
			fit(str(i+1)+" "+name_of(entry),x+30,y+16,61,9,INK if on else PALE)
			fit(m.name+" ×%.2f"%unit.outgoing,x+97,y+16,77,8,INK if on else MINT if unit.outgoing>1 else LIGHT)
			right("受 ×%.2f"%unit.incoming,x+221,y+16,8,INK if on else "ffa286" if unit.incoming>1 else MINT if unit.incoming<1 else LIGHT)
		else:plain(b[0],key,b[2])
	fit("对阵单"+detail.element+"属性   ·   各队员克制倍率最高的攻击招式与所受"+detail.element+"属性伤害倍率",239,143,450,9,GOLD,true)
	fit("只比较属性   ·   点属性锁定对照   ·   点队员返回编辑",286,255,359,9,LIGHT,true)

func picker():
	var title={"styles":"选择训练方案","portrait":"选择公网头像","species":"选择精灵","moves":"替换招式 "+str(s.move_slot+1),"gear":"随身装备","spar":"自选陪练","slots":"保存阵容" if s.saving else "载入阵容","presets":"战术预设"}[s.page]
	head(title,"需 %d 位    ·    %s    ·    第 %d / %d 页"%[rules.registered(),rules.CLASSES[rules.format],s.tab+1,s.pages()] if s.page=="spar" else "%s  ·  %d 项可选"%[s.COLORS[s.side],s.options.size()])
	var detail=""
	for button in Menu.list(s,true):
		var key=button[1]
		var rect=button[0]
		var x=int(rect.position.x)
		var y=int(rect.position.y)
		var on=key==s.focus
		if key=="search":
			plain(rect,key,s.query+("▏" if s.typing else "") if s.query or s.typing else "F 编号 / 名称 / 招式")
			continue
		if not key.begins_with("cell"):
			plain(rect,key,button[2],key=="lessons")
			continue
		var index=s.item_index(key)
		var value=s.options[index]
		var ink=INK if on else PALE
		var low="445776" if on else DIM
		banner(x,y,rect.size.x,rect.size.y,GOLD if on else MID,"fff2b4" if on else "4d7295")
		match s.page:
			"styles":
				var style=db.d.styles[value]
				chip("使用中" if value==s.entry().style else "训练",x+6,y+7,36,"226c65" if value==s.entry().style else BG,PALE)
				fit(style.name,x+49,y+19,49,11,ink)
				fit(style.text,x+100,y+18,119,8,low)
				if on:
					var copy=s.entry().duplicate(true)
					copy.style=value
					var u=rules.fighter(copy,1)
					var fields=["体力","物攻","物防","特攻","特防","速度"]
					var stats=[]
					for k in fields.size():stats.append(fields[k]+str(db.stat(u,k)))
					detail="    ".join(stats)+"    ·    转移 %d 点"%style.points
			"species","portrait":
				var f=db.dex[value-1]
				var mon_data=db.d.spirits[f.family]
				var used=s.rosters[s.side].any(func(row):return db.dex[row.form-1].family==f.family)
				thumbnail(f.family,x+22,y+23,0.51,f.advanced)
				label("%03d"%value,x+45,y+13,8,low)
				if used:chip("在队",x+78,y+3,29,"246556",PALE)
				fit(f.name,x+45,y+26,64,10,ink)
				fit(db.types(f.family)+"  "+mon_data.role,x+45,y+39,64,8,low)
				if on:
					var u=rules.fighter({"form":value,"moves":[],"gear":-1,"style":0},1)
					detail="无装备    体力 %d    物攻 %d    物防 %d    特攻 %d    特防 %d    速度 %d"%[db.stat(u,0),db.stat(u,1),db.stat(u,2),db.stat(u,3),db.stat(u,4),db.stat(u,5)]
			"moves":
				var m=db.d.skills[value]
				var slot=s.entry().moves.find(value)
				chip(m.element+m.kind,x+6,y+4,23,type_color(m.element),INK)
				fit(m.name,x+34,y+14,85,10,ink)
				if slot>=0:chip("招 "+str(slot+1),x+121,y+3,36,"146861",PALE)
				right(str(m.cost)+" 能",x+218,y+14,9,ink)
				fit("威力 %d   命中 %d%%    先制 %d    效果率 %d%%"%[m.power,m.accuracy,m.priority,m.chance],x+10,y+25,211,8,low)
				if on:detail=db.effect_text(m)
			"gear":
				item_texture(value,x+21,y+32)
				fit(gear_name(value)+("  ✓" if s.entry().gear==value else ""),x+40,y+17,105,10,ink)
				if value>=0:
					var item=db.d.items[value]
					fit(item.effect+" +%d"%item.value+("  ·  "+db.bindings[value].trigger if value in db.bindings else ""),x+40,y+31,105,8,low)
					if on and value in db.bindings:detail="每场一次    "+db.bindings[value].text
			"presets","slots","spar":
				var team
				var caption
				if s.page=="presets":
					var setup=db.d.lineups[value]
					caption=setup.name+"    ·    "+setup.landmark
					team=rules.create_team(value)
					if on:detail=setup.text
				else:
					team=s.book.rows[value]
					caption="%02d    "%(value+1)
					caption+=("首发 "+name_of(team[0])+"    ·    %d 位"%team.size()) if team else "空位置"
				fit(caption,x+10,y+15,202,10,ink)
				for j in team.size():mon(team[j],x+22+j*36,y+34,0.435)
				if team and not rules.valid_team(team):right("不符",x+219,y+15,8,"ef7566")
	if s.page in ["species","portrait"] and not s.options:label("没有符合条件的伙伴，试试重置筛选。",240,135,12,LIGHT,true)
	if s.page in ["species","portrait"] and not detail:detail="粘贴至少两个字的招式名，可查找能学会它的伙伴。"
	if s.page=="spar":detail="电脑会使用所选阵容。镜像会复制你锁定的队伍，双方独立行动。"
	if s.page=="slots":detail="队伍独立于冒险存档，同机玩家共享。选中位置后按 Del 删除。"
	if detail:fit(detail,240,225 if s.page!="species" else 222,444,9,MINT,true)
	if s.pages()>1 and s.page not in ["slots","spar"]:label("%d / %d"%[s.tab+1,s.pages()],229,253,10,PALE,true)

func records():
	head("对战手册","单人最佳连胜  "+str(s.book.best))
	for i in s.book.stats.size():
		var x=9+i*77
		var row=s.book.stats[i]
		banner(x,38,75,43,MID,"456682")
		label(s.book.TYPES[i],x+37,54,10,GOLD,true)
		var captions="%d 胜   %d 负   %d 平"%row
		if i==1:captions="蓝 %d   红 %d   平 %d"%row
		fit(captions,x+37,71,69,8,PALE,true)
	var span=462/db.d.cups.size()
	for cup in db.d.cups:
		var x=10+cup.id*span
		scenery(cup.sheet,cup.icon,x+14,117)
		fit(cup.name+" ×%d"%s.book.medals[cup.id],x+30,107,span-32,9,PALE)
	label("最近对局",16,135,10,MINT)
	if s.options:right("选择一场比赛回看  ·  %d / %d 页"%[s.tab+1,s.pages()],463,135,9,LIGHT)
	if not s.options:label("完成第一场对战，就能在这里回看成绩。",240,177,10,LIGHT,true)
	for i in mini(s.page_size(),s.options.size()-s.tab*s.page_size()):
		var index=s.tab*s.page_size()+i
		var entry=s.options[index]
		var selected=s.focus=="cell"+str(i)
		r(12,140+i*18,455,17,"28697c" if selected else MID if i%2 else "28435f")
		if selected:r(12,140+i*18,3,17,GOLD)
		label(s.book.TYPES[entry[0]],21,152+i*18,9,PALE)
		var format_name="%d 选 %d"%[db.rules.max_party,entry[2]] if entry[6] else "%d 对 %d"%[entry[2],entry[2]]
		label(format_name+"    "+rules.CLASSES[entry[3]],86,152+i*18,9,LIGHT)
		var winner=["蓝方胜","红方胜","平局"] if entry[0]==1 else ["胜利","落败","平局"]
		label(winner[entry[1]],275,152+i*18,9,[MINT,"ff9878",GOLD][entry[1]])
		label("%d  :  %d"%[entry[4],entry[5]],353,152+i*18,10,PALE,true)
		right("回看  ›" if s.book.tapes[index] else "比分",455,152+i*18,9,GOLD if selected else LIGHT)
	for b in Menu.list(s,true):
		if not b[1].begins_with("cell"):plain(b[0],b[1],b[2])
