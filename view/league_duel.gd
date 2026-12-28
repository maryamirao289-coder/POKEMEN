extends "res://view/league_paint.gd"

func display_unit(side):
	if s.page in ["replay","film"]:return s.fight.frames[s.frame][4+side]
	return s.fight.front(side)

func status_box(side,x,y):
	var u=display_unit(side)
	var total=db.stat(u,0)
	var team=s.fight.teams[side]
	banner(x,y,191,55,"192f4c",SIDES[side])
	chip(s.COLORS[side],x+6,y+5,27,SIDES[side],INK)
	fit(db.title(u),x+38,y+16,73,10,PALE)
	right(db.types(u.id)+"  "+str(roundi(g.Combat.speed(db,u)))+"速",x+184,y+16,8,LIGHT)
	hpbar(u,x+8,y+22,114)
	right("%d / %d"%[u.hp,total],x+183,y+29,9,PALE)
	label("能",x+7,y+40,8,DIM)
	for i in db.rules.energy_max:r(x+19+i*9,y+34,7,5,GOLD if i<u.energy else "3b5e7d")
	for i in team.size():
		var member=team[i]
		var alive=member.uid not in s.review.now.fainted if s.review else u.hp>0 if member.uid==u.uid else member.hp>0
		var x1=x+126+i*10
		r(x1,y+34,7,6,SIDES[side] if alive else "465572")
		if member.uid==u.uid:r(x1,y+41,7,1,GOLD)
	fit(status_line(u) if u.hp else "失去战斗能力",x+8,y+50,173,8,GOLD)

func scene():
	var duel=s.fight
	var sky=rules.sky()
	r(0,0,480,270,BG)
	art(rules.arena().backdrop,0,-9,480,176)
	var left=s.side
	var right_side=1-left
	var replay=s.page in ["replay","film"]
	var phase=minf(1.0,s.elapsed*1000.0/rules.cfg.frame_ms)
	var shot=duel.frames[s.frame] if replay else []
	if g.ui.motion:
		for i in 23:
			var x=fposmod(i*67+time*(16 if sky!="风" else 79),480)
			var y=fposmod(i*13+time*(91 if sky=="雨" else 21),170)
			if sky=="雨":r(x,y,1,4,"cde2ffad")
			elif sky=="雪":r(x,y,2,2,"fffefcbd")
			elif sky=="风":r(x,y,6,1,"f9edb2c5")
			elif sky=="雾":r(x,y,27,2,"eddfea4d")
			elif sky=="晴" and i%3==0:star(x,y,"ffdc7eb9")
	var source=int(not shot[0]) if replay else -1
	var attacking=replay and shot[1] not in ["换","停"]
	for side in [left,right_side]:
		var mon=display_unit(side)
		var l=side==left
		var x=99 if l else 381
		var y=151 if l else 139
		var flash=0.0
		oval(x,y,41,6,"15254574")
		oval(x,y,29,4,"15254588")
		var bob=roundi(sin(time*3.6+side*PI)*1.4)
		if replay and g.ui.motion:
			if attacking and source==side:
				x+=roundi(sin(clampf(phase*1.8,0.0,1.0)*PI)*21*(1 if l else -1))
			elif attacking and shot[2]>0:
				flash=clampf(1.0-absf(phase-0.57)*4,0.0,1.0)
				x+=roundi(sin(phase*60)*flash*5)
			elif source==side and shot[1]=="换":
				bob-=roundi(sin(phase*PI)*13)
				flash=1.0-phase
		view.creature(mon.id,x,y+bob,4,db.evolved(mon),not l,flash)
		if mon.barrier:
			for i in 12:
				var angle=time*0.8+i*PI/6.0
				r(x+39*cos(angle),y-28+29*sin(angle),3,3,"85edfc")
	if attacking:
		var attack_color=type_color(shot[1])
		var finish=381 if source==left else 99
		if g.ui.motion:
			var alpha=clampf((phase-0.15)*2.4,0,1)
			var x=lerpf(480-finish,finish,alpha)
			var y=111-28*sin(alpha*PI)
			if alpha>0 and alpha<1:
				for i in 7:r(x+(1 if finish<240 else -1)*i*5,y+i,9-i,8-i,attack_color)
				star(x,y,PALE)
			if phase>=0.52 and shot[2]>0:
				for i in 12:
					var t=i*PI/6
					var length=(phase-0.48)*93
					r(finish+cos(t)*length,110+sin(t)*length,4,3,attack_color if i%2 else PALE)
		if shot[2]>0 and phase>0.4:chip("−"+str(shot[2]),finish-22,68-int(phase*8),44,"a53548",PALE,10)
	status_box(left,6,5)
	status_box(right_side,283,5)
	banner(199,4,82,39,"1b2c45","e6ab62")
	label("%d / %d 回合"%[duel.turn+int(not replay and not duel.replace()),duel.limit],240,20,9,GOLD,true)
	fit(weather(),240,35,73,8,LIGHT,true)
	chip("%d  VS  %d"%[s.score[left],s.score[right_side]],211,48,58,"173755",PALE)
	r(0,157,480,113,BG)
	r(0,157,480,2,"d99859")
	if replay:
		label(s.COLORS[source]+"  ·  "+db.title(display_unit(source)),20,181,11,SIDES[source])
		fit(shot[3],19,208,432,15,PALE)
		if s.review:
			var film=s.review
			var finished=film.last() and not film.playing
			var desc="完赛   蓝 %d   红 %d"%film.score if finished else "第 %d 局   ·   第 %d 回合"%[film.now.round_id,film.turn]
			right("回放    "+desc,458,181,10,GOLD)
			fit("动作 %d / %d    ·    空格 播放或暂停    ← → 逐步查看    PgUp / PgDn 切局"%[film.index+1,film.events.size()],240,222,444,9,LIGHT,true)
			meter(10,227,460,3,float(film.index+1)/film.events.size(),MID,MINT)
		for i in (0 if s.review else duel.frames.size()):
			var f=duel.frames[i]
			fit(("%s   "%s.COLORS[int(not f[0])])+f[3] if i<=s.frame else "···",21,229+16*i,337,9,GOLD if i==s.frame else DIM)
	else:
		var player=duel.front(left)
		var rival=duel.front(right_side)
		var hint="替换先于攻击结算，新伙伴可能受击。"
		if s.focus.begins_with("move"):
			var m=db.d.skills[player.moves[int(s.focus.substr(4))]]
			var factor=db.factor(m.element,rival)
			hint=db.effect_text(m)
			if m.chance:hint+="  ·  %d%% 触发"%m.chance
			hint+="  ·  克制 %.2f 倍"%factor
		fit(hint,240,246,459,9,MINT,true)
		fit(s.COLORS[left]+"  ·  1–4 选招    K 响铃    Q 换人    L 战报    Enter 确认    伤害为普通命中估算",240,261,458,8,LIGHT,true)
	for b in Menu.list(s,true):
		if b[1].begins_with("move"):move_card(b[0],b[1],int(b[1].substr(4)),duel.front(left),duel.front(right_side))
		else:plain(b[0],b[1],b[2])

func switch_party():
	var duel=s.fight
	var changing=s.page=="captain"
	if changing:head("选择下一局首发",s.COLORS[s.side]+"   ·   阵容不变，直接点选或按数字键")
	else:head("选择接替者" if duel.replace() else "替换伙伴",s.COLORS[s.side]+"   ·   "+("护送 · 换入获盾" if s.ringing==3 else "不消耗行动" if duel.replace() else "先替换，再承受对方招式"))
	for b in Menu.list(s,true):
		if not b[1].begins_with("cell"):plain(b[0],b[1],b[2]);continue
		var i=s.item_index(b[1])
		var u=rules.fighter(s.rosters[s.side][i],i+1) if changing else duel.teams[s.side][i]
		var on=s.focus==b[1]
		var x=b[0].position.x
		var y=b[0].position.y
		var ok=changing or duel.legal(s.side,s.ringing*s.Match.RING+4+i)
		var ink=INK if on else PALE if ok else DIM
		banner(x,y,228,55,GOLD if on else MID if ok else BG,PALE if on else "517499")
		thumbnail(u.id,x+28,y+27,0.61,db.evolved(u))
		fit(str(i+1)+"  "+db.title(u)+"   "+db.types(u.id),x+56,y+15,142,10,ink)
		hpbar(u,x+57,y+21,99)
		right("%d/%d"%[u.hp,db.stat(u,0)],x+215,y+28,8,ink)
		var info="已倒下" if not u.hp else "出战中" if i==duel.active[s.side] else status_line(u)
		if changing:info="上局首发" if i==s.leads[s.side] else "可出战"
		fit("%d 能    %s   %s"%[u.energy,gear_name(u.gear),info],x+56,y+44,162,8,ink)
	var i=s.item_index(s.focus)
	if i>=0:
		var u=rules.fighter(s.rosters[s.side][i],i+1) if changing else duel.teams[s.side][i]
		fit("  /  ".join(u.moves.map(func(id):return db.d.skills[id].name)),269,249,327,10,MINT,true)

func inspect():
	var duel=s.fight
	head("双方阵容" if s.page=="team" else "回合战报","第 %d 局   ·   %s"%[s.rounds+int(s.result<0 and s.last_page!="break"),s.caption()])
	if s.page=="team":
		for side in 2:
			var x=10+232*side
			chip(s.COLORS[side],x,32,228,SIDES[side])
			for i in rules.size:
				var u=duel.teams[side][i]
				var y=50+i*30
				r(x,y,228,28,MID)
				thumbnail(u.id,x+19,y+14,0.36,db.evolved(u))
				fit(db.title(u)+"   "+db.types(u.id),x+42,y+12,115,9,PALE)
				fit(gear_name(u.gear)+" · "+db.d.styles[u.style].name,x+148,y+12,75,8,LIGHT)
				hpbar(u,x+42,y+18,78)
				fit("%d 能  %s"%[u.energy,status_line(u)],x+127,y+23,94,8,MINT)
	else:
		if not s.options:label("第一回合尚未结束",240,133,12,PALE,true)
		for i in mini(s.page_size(),s.options.size()-s.tab*s.page_size()):
			var f=s.options[s.tab*s.page_size()+i]
			var y=40+i*24
			r(12,y,456,22,MID if i%2 else "1a304b")
			chip("%02d"%f[0],20,y+4,26,"0e1c33",PALE)
			label(s.COLORS[f[1]],57,y+15,10,SIDES[f[1]])
			fit(f[2],120,y+15,331,10,PALE)
	for b in Menu.list(s,true):plain(b[0],b[1],b[2])
	if s.pages()>1:label("%d / %d"%[s.tab+1,s.pages()],222,253,10,LIGHT,true)

func result():
	var duel=s.fight
	var partial=s.page=="break"
	var winner=duel.winner if partial else s.result
	var text=s.COLORS[winner]+"获胜" if winner<2 else "双方战平"
	if s.solo():text=["挑战成功","惜败","战平"][winner]
	if s.win_cup:text="夺得冠军"
	banner(54,24,372,177,BG,"ecb35d")
	scenery(75,11 if s.win_cup else 10 if winner==0 else 9,240,60)
	fit((s.caption()+"   ·   ")+("第 %d 局"%s.rounds if partial else "完赛"),240,78,312,10,LIGHT,true)
	label(text,240,105,19,GOLD,true)
	for side in 2:
		var x=139+side*202
		chip(s.COLORS[side],x-37,90,74,SIDES[side])
		label(str(s.score[side]),x,132,21,PALE,true)
		var team=s.rosters[side]
		for i in team.size():mon(team[i],x+(i-(team.size()-1)/2.0)*25,153,0.34)
	fit("%d 回合    ·    "%s.total_turns+duel.reason,240,183,331,9,LIGHT,true)
	for b in Menu.list(s,true):plain(b[0],b[1],b[2],b[1]=="again")
