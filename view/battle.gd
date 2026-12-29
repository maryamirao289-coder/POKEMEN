extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
const CONDITIONS={"强":"强攻","速":"加速","眠":"睡眠","麻":"麻痹","毒":"中毒","灼":"灼伤","缓":"减速","破":"破防","弱":"虚弱"}

func states(u):
	var text=[]
	if u.state:text.append(CONDITIONS.get(u.state,u.state)+str(u.left))
	if u.buff:text.append(CONDITIONS.get(u.buff,u.buff)+str(u.duration))
	if u.barrier:text.append("护盾")
	if u.mark:text.append(u.mark+"印")
	if u.pass_guard:text.append("传盾")
	return " ".join(text)

func stats(u,x,y,prior=-1):
	var db=g.db
	var cap=db.stat(u,0)
	var ratio=float(u.hp)/cap
	var color="48bb8a" if ratio>0.5 else "f2a547" if ratio>0.22 else "e65760"
	banner(x,y,202,48,"fff6db","f5c073" if u.boss else "98caba")
	r(x+4,y+4,3,11,type_color(db.d.spirits[u.id].primary))
	var lv=db.battle_level(u)
	fit(db.title(u)+(" Lv.%d"%lv if lv==u.lv else " %d→%d"%[u.lv,lv]),x+10,y+14,94,10,INK if lv==u.lv else "9e3748")
	chip(db.types(u.id),x+105,y+3,36,INK,PAPER)
	right("%d/%d"%[u.hp,cap],x+193,y+14,9)
	label("HP",x+9,y+26,8)
	meter(x+25,y+20,168,6,ratio,"c1c5af",color)
	if prior>=0 and prior!=u.hp:
		var from_px=roundi(168.0*mini(prior,u.hp)/cap)
		var to_px=roundi(168.0*maxi(prior,u.hp)/cap)
		if to_px>from_px:r(x+25+from_px,y+20,to_px-from_px,6,"ffb867" if prior>u.hp else "b3ffe7")
	if u.boss and u.id in db.trials and not u.get("awakened",false):
		for mark in [db.d.campaign[0].rage] if u.has("charged") or u.get("windup",false) else [db.trials[u.id].charge_hp,db.d.campaign[0].rage]:
			r(x+25+roundi(168*mark/100.0),y+19,1,8,"7c3947")
	label("能",x+10,y+40,8)
	for i in db.rules.energy_max:
		var px=x+25+i*13
		r(px,y+32,11,8,"9aa8a7" if i>=u.energy else "216f91")
		r(px+1,y+33,9,6,"cdd9ca" if i>=u.energy else "42bfdf")
		if i<u.energy:r(px+2,y+33,6,1,"cefcff")
	fit(states(u),x+83,y+40,110,9,"9e3748" if u.state else "275d69")
	if u.uid and u.lv<db.d.growth.size():meter(x+5,y+45,192,2,float(u.xp)/db.needed(u),"e6d5b6","3faac7")

func context(u,v):
	var sky=g.db.skies.get(v.sky)
	if sky:
		var tip=("洞穴" if v.sky=="洞" else v.sky+"天")+"   "+sky.element+" +"+str(sky.percent-100)+"%"
		banner(364,6,108,19)
		label(tip,418,19,9,PAPER,true)
	if g.tower.fight=="guard":
		banner(9,57,155,18)
		fit("钟塔 %d 层   %d / %d   补给余 %d"%[g.tower.floor_id+1,g.tower.wave+1,g.tower.order.size(),g.tower.supplies_left(g)],86,70,142,9,PAPER,true)
	elif g.realm.trainer>=0:
		var a=g.realm.TRAINERS[g.realm.trainer]
		banner(9,57,155,18)
		fit(a.npc+"   %d / %d"%[g.realm.round_index+1,a.roster.size()],86,70,142,9,PAPER,true)
	elif v.boss:
		var trial=g.db.legendary(v.id)
		var awake=v.get("awakened",false)
		var windup=v.get("windup",false)
		var message=("守誓觉醒" if awake else "蓄势待发" if windup else "守誓试炼") if trial else "守护者"
		chip(message,11,58,61,"ad4660",PAPER)
		if trial:
			var row=g.db.trials[v.id]
			var phase="体力 %d%% 蓄势"%row.charge_hp
			if awake:phase="每 %d 回合触发"%row.final_period
			elif windup:phase="本回合打断"
			elif v.has("charged"):phase="体力 %d%% 觉醒"%g.db.d.campaign[0].rage
			chip(phase,74,58,81,INK,PAPER)
			var left=g.Combat.Trial.upcoming(row,g.turn,v)
			var next="本回合末" if left==1 else "第 %d 回合末"%(g.turn+left-1) if left else "觉醒时"
			banner(11,75,146,19,"8e4651" if left==1 or windup else "273c55")
			fit("打断 · "+g.Combat.Trial.response(row) if windup else row.name+"   "+next,84,88,136,9,GOLD,true)
	elif g.Combat.can_catch(g) and not g.playing():
		banner(9,56,79,20,"235b60" if g.restraint else "803c35")
		keycap("R",14,70)
		label("高血留手" if g.restraint else "全力出击",56,70,9,PAPER,true)
		if g.db.rare(v.id):chip("珍稀异闻",94,59,55,"865990",PAPER)
		elif g.db.number(v) in g.records.bonded:chip("已收录",94,59,45,"2c6658",PAPER)
		else:chip("未收录",94,59,45,"415b80",PAPER)
	if not g.tower.fight and g.zone in g.story.bells:
		chip("首发 +%d 能"%g.db.field.resonance,168,58,59,GOLD,INK)
	for i in g.party().size():
		var member=g.units[i]
		r(399+i*12,116,10,5,INK)
		r(400+i*12,117,8,3,GOLD if i==g.active else MINT if member.hp else "9a6372")
	if not g.playing():
		banner(165,150,93,22,"20394f")
		keycap("F",171,164)
		label("战况详情",216,164,9,PAPER,true)
		if u.state:
			banner(165,126,93,22,"663f50")
			keycap("C",171,140)
			var empty=v.boss and v.id in g.db.trials and not g.Combat.Trial.supplies_left(g)
			if g.tower.fight=="guard" and not g.tower.supplies_left(g):empty=true
			label("补给已尽" if empty else "净露 ×%d"%g.bag[1],216,140,9,FADED if empty else PAPER,true)

func preview(u,v,m):
	var db=g.db
	if u.energy<m.cost:return "能量不足  ·  还差 %d 能量    选零消耗的招式回能"%(m.cost-u.energy)
	var amount=g.Combat.damage(db,u,v,m)
	var tag=("先制 +%d"%m.priority if m.priority else "物攻" if m.kind=="物" else "特攻")
	var hint=db.effect_text(m)
	var info="%s   命中 %d%%"%( [tag,m.accuracy] )
	if amount:
		var actual=mini(amount,v.hp)
		if g.Combat.hold_back(db,v,m,g.Combat.safe_action(g,m)) and actual==v.hp:
			actual-=1
			hint="留 1 点体力，可收服"
		elif m.effect in ["眠","灼","毒","缓","麻","破","弱"] and not g.Combat.can_inflict(v,m.effect):
			hint="当前免疫此异常"
		elif m.effect in ["眠","灼","毒","缓","麻","破","弱"] and db.blocks_status(v):hint="净尘佩会化解本次异常"
		elif g.Combat.resonates(v,m):
			hint=v.mark+"印接力  +%d%%"%(db.tech.mark_power-100)
			if m.effect=="引":hint+="  回复 %d%%"%db.tech.link_heal
			if m.effect=="洄":hint+="  回能 +%d"%db.tech.echo_energy
			if m.effect=="织":hint+="  回能 +%d"%db.threads.link_return
			if m.effect=="篷" and u.fresh:hint+="  起盾"
		elif m.effect=="织":hint="施加"+m.element+"印，异属可接力"
		elif m.effect=="绊":hint="驱散并增伤 %d%%"%(db.threads.unravel-100) if v.buff else "对手暂无增益"
		elif m.effect=="润":hint="顺天气回复 %d%%"%db.threads.drizzle if db.climate_factor(u,m.element)>1.0 else "当前天气不触发回复"
		elif m.effect=="篷":hint="登场首招，命中起盾" if u.fresh else "登场首招已用"
		elif m.effect=="引":hint="缺少异属性印，暂不回复"
		elif m.effect=="拦" and not v.fresh:hint="目标已经出招，暂不增伤"
		elif m.effect=="砺" and not u.barrier:hint="自身没有护盾，暂不增伤"
		elif m.effect=="映":hint="移取目标增益" if v.buff else "对手没有强攻或加速"
		elif m.effect=="沐":hint="净化并恢复 %d%% 体力"%db.tech.clean_hp if u.state else "无异常，暂不回血"
		elif m.effect=="洄":hint="缺少异属性印，暂不回能"
		elif m.effect=="溯" and g.Combat.bonus(db,u,v,m)==100:hint="自身体力占比未低于对手"
		elif m.effect=="截" and g.Combat.bonus(db,u,v,m)==100:hint="自身能量未低于对手"
		elif g.Combat.bonus(db,u,v,m)>100:hint="增伤已生效  +%d%%"%(g.Combat.bonus(db,u,v,m)-100)
		elif m.effect=="倾":hint="反冲 -%d，至少留 1 点体力"%mini(u.hp-1,ceili(actual*db.tech.recoil/100.0))
		elif m.effect=="无":hint="回能 +%d"%db.math.hit_energy if m.cost==0 else ""
		info+="   预计 -%d   属性 ×%.2f"%( [actual,db.factor(m.element,v)] )
	var passive=db.passive(u)
	if passive!=null:
		if passive.trigger=="起梭" and not m.cost and u.energy+db.math.hit_energy<db.rules.energy_max:
			hint+="  引梭 +%d能"%mini(passive.power,db.rules.energy_max-u.energy-db.math.hit_energy)
		if passive.trigger=="含露" and m.cost>=passive.threshold and u.hp<db.stat(u,0):
			hint+="  凝露 +%d"%mini(db.stat(u,0)-u.hp,ceili(db.stat(u,0)*passive.power/100.0))
	return info+("    "+hint if hint else "")

func commands(u,v):
	var db=g.db
	var labels=["换人","战斗补给","收服","离开"]
	var tips=["主动换人后，对方会行动一次。倒下后替补免费。","H 打开补给，可选择同行伙伴    C 快速使用净露    用药消耗一次行动","收服球已用完，可在商店补充","立即脱离，不消耗道具"]
	if g.realm.trainer>=0 or g.tower.fight=="guard":
		labels[2]="禁止收服"
		labels[3]="认输"
		tips[2]="训练师的伙伴不能收服"
		tips[3]="下次挑战从第一名对手重新开始"
		if g.tower.fight=="guard":
			var remaining=g.tower.supplies_left(g)
			labels[1]="补给 %d/%d"%[remaining,g.tower.supplies(g)]
			tips[1]="本层守卫战共用补给次数，净露也计入    H 选择道具" if remaining else "本层补给已用完"
	elif v.boss:
		labels[2]="试炼" if db.legendary(v.id) else "守护者"
		tips[2]="击败后自动结缘，低体力时会觉醒" if db.legendary(v.id) else "守护者不能收服"
		tips[3]="回到地图，可再次发起挑战"
		if v.id in db.trials:
			var remaining=g.Combat.Trial.supplies_left(g)
			labels[1]="补给 %d/%d"%[remaining,db.trials[v.id].supplies]
			tips[1]="试炼共用补给次数，净露也计入    H 选择道具" if remaining else "本场试炼的补给已用完"
			tips[2]="F 查看阶段与反制方法    击败后自动结缘"
	elif g.Combat.bell(g)>=0:
		var item=g.Combat.best_ball(g)
		var best=g.Combat.chance(g,item)
		labels[2]="收服 %d%%"%best
		tips[2]="%s %d%%   原 Lv.%d   入队出战 Lv.%d   B 选球   R 定位推荐"%[db.d.items[item].name,best,v.lv,mini(v.lv,db.command_limit)]
		if g.choice<4:
			var skill=db.d.skills[u.moves[g.choice]]
			var after=v.hp-g.Combat.damage(db,u,v,skill)
			if g.Combat.hold_back(db,v,skill,g.Combat.safe_action(g,skill)):after=maxi(1,after)
			if u.energy>=skill.cost and after>0 and after<v.hp:
				var prospect=g.Combat.best_ball(g,after,g.turn+1)
				var future=g.Combat.chance(g,prospect,after,g.turn+1)
				if future!=best:
					var expiring=future<best and db.ball_by_id[item].condition=="首轮"
					var line="命中后收服约 %d%% → %d%%"%[best,future]
					if expiring:line="首轮加成将结束   %d%% → 约%d%%"%[best,future]
					banner(9,79,141 if expiring else 118,18,"27465c")
					fit(line,80 if expiring else 68,92,133 if expiring else 109,8,MINT if future>best else GOLD,true)
	if g.flee_confirm:labels[3]="确认离开"
	r(0,175,480,95,"172d43")
	r(0,175,480,1,"8cc6c5")
	chip("回合 %d"%g.turn,7,178,50,"2f5068",MINT)
	fit(g.note,65,189,408,10,"ffb498" if g.flee_confirm else PAPER)
	var tip=preview(u,v,db.d.skills[u.moves[g.choice]]) if g.choice<4 else tips[g.choice-4]
	fit(tip,240,204,462,9,GOLD,true)
	for i in 8:
		var rect=Layout.battle(i)
		var x=rect.position.x
		var y=rect.position.y
		var m=db.d.skills[u.moves[i]] if i<4 else {}
		var selected=g.choice==i
		var shade=type_color(m.element) if i<4 else "82b8c4"
		var dim=u.energy<m.cost if i<4 else (i==6 and (not g.Combat.can_catch(g) or g.Combat.bell(g)<0)) or (i==5 and not db.d.remedies.any(func(a):return g.bag[a.item]>0))
		if i==5 and v.boss and v.id in db.trials and not g.Combat.Trial.supplies_left(g):dim=true
		if i==5 and g.tower.fight=="guard" and not g.tower.supplies_left(g):dim=true
		var ink=INK if selected else "93a9b7" if dim else PAPER
		r(x+1,y,112,25,GOLD if selected else "3f657a")
		r(x,y+1,114,23,GOLD if selected else "3f657a")
		r(x+2,y+2,110,21,"fff0c1" if selected else "243f55")
		if i<4:r(x+2,y+2,4,21,shade)
		keycap(Layout.TURN_LABELS[i],x+8,y+16,13,selected)
		if i<4:
			label(m.element,x+24,y+16,9,INK if selected else Color(shade).lightened(0.3))
			fit(m.name,x+37,y+16,48,10,ink)
			label("%d能"%m.cost,x+98,y+16,8,("b83b42" if selected else "ff9478") if dim else ink,true)
		else:fit(labels[i-4],x+65,y+16,85,10,ink,true)

func inspect(u,v):
	r(0,0,480,270,"0e213cb9")
	banner(22,12,436,244,"1f3c52","6cabb5")
	label("战况详情",38,35,14,PAPER)
	if u.gear>=0:
		var equipment=g.db.d.items[u.gear]
		var caption=equipment.effect
		if u.gear in g.db.bindings:caption="本场已触发" if u.get("spent",false) else g.db.bindings[u.gear].text
		fit(equipment.name+"  ·  "+caption,110,34,217,9,MINT)
	right("F  /  Esc  /  点击返回",441,34,9,FADED)
	var db=g.db
	for i in 2:
		var unit=u if not i else v
		var x=34+210*i
		var color=MINT if not i else "ffc4a3"
		var level="  Lv.%d"%unit.lv
		if db.battle_level(unit)<unit.lv:level="  徽章 %d→%d"%[unit.lv,db.battle_level(unit)]
		fit(("我方  " if not i else "对方  ")+db.title(unit)+"  "+db.types(unit.id)+level,x+4,54,196,10,color)
		var status=states(unit)
		label(status if status else "状态良好",x+4,70,9,PAPER)
		for j in 3:
			var a=[1,3,5][j]
			var b=[2,4,0][j]
			var val=roundi(g.Combat.speed(db,unit)) if j==2 else db.stat(unit,a)
			label(["物攻","特攻","速度"][j]+"   "+str(val),x+4,86+j*15,9,FADED)
			label(["物防","特防","体力"][j]+"   "+str(db.stat(unit,b)),x+102,86+j*15,9,FADED)
	r(38,123,404,1,"466079")
	for i in 4:
		var m=db.d.skills[u.moves[i]]
		var y=139+21*i
		keycap(str(i+1),38,y)
		fit(m.name,58,y,60,10,PAPER)
		var cost="耗%d能"%m.cost if m.cost else "回%d能"%db.math.hit_energy
		fit("%s%s  %d威  %d%%  %s"%[m.element,m.kind,m.power,m.accuracy,cost],122,y,126,9,MINT)
		fit(db.effect_text(m),252,y,186,9,GOLD)
	r(38,211,404,1,"466079")
	var sky=db.skies.get(v.sky)
	if v.boss and v.id in db.trials:
		var row=db.trials[v.id]
		var tip="%d%% 蓄势，下一回合用%s打断。%d%% 觉醒后每 %d 回合触发。"%[row.charge_hp,g.Combat.Trial.response(row),db.d.campaign[0].rage,row.final_period]
		if v.get("awakened",false):tip=row.hint
		elif v.get("windup",false):tip="本回合用"+g.Combat.Trial.response(row)+"打断，清空敌方能量与强化。失败则敌方满能、结盾、强攻。"
		elif v.has("charged"):tip="%d%% 觉醒时结盾、满能、强攻。此后每 %d 回合触发。"%[db.d.campaign[0].rage,row.final_period]
		fit(row.name+"   "+g.Combat.Trial.description(row,v.get("awakened",false))+"   阶段转换优先。",38,227,403,9,PAPER)
		fit(tip,38,243,403,9,GOLD)
	else:
		fit("场地  "+v.sky+"   "+sky.element+"系伤害 +%d%%"%[sky.percent-100]+"    先制优先，其次看速度。同速随机先手。",38,227,403,9,PAPER)
		fit("预览按当前状态与普通命中计算。双方先后手、暴击和状态变化会影响结果。",38,243,403,9,FADED)

func selector():
	var balls=g.picker=="收服"
	var bag=g.picker=="补给"
	var treat=g.picker=="用药"
	r(0,0,480,270,"0d2237bf")
	banner(72,17,336,236,INK,"649ba6")
	var title="选择收服球" if balls else "请选择接替伙伴" if g.picker=="替补" else "更换出战伙伴"
	if bag:title="战斗补给"
	if treat:title=g.db.d.items[g.remedy].name+" · 选择伙伴"
	if balls:title="入队出战 Lv.%d"%mini(g.enemy.lv,g.db.command_limit)
	var shared=bag and (g.tower.fight=="guard" or (g.enemy.boss and g.enemy.id in g.db.trials))
	var available=0
	if shared:
		available=g.tower.supplies_left(g) if g.tower.fight=="guard" else g.Combat.Trial.supplies_left(g)
		title="补给剩 %d 次"%available
	fit(title,85,38,93 if bag or balls else 173,12,GOLD)
	var best=-1
	if balls:
		best=g.Combat.best_ball(g)
		if best>=0:
			chip("R 定位  %s %d%%"%[g.db.d.items[best].name,g.Combat.chance(g,best)],275,25,120,"327f79",PAPER,9)
	else:right("持有  /  本场可用次数" if bag else "体力  /  属性",394,38,9,FADED)
	var footer="选择接替者，倒下后换人不占回合" if g.picker=="替补" else "数字键或点击选择    ↑ ↓  切换"
	var count=g.db.balls.size() if balls else g.db.d.remedies.size() if bag else g.party().size()
	var first=g.cursor/Layout.PICK_COUNT*Layout.PICK_COUNT
	if count>Layout.PICK_COUNT:
		chip("‹",181,23,22,"316f76",PAPER,12)
		chip("›",246,23,22,"316f76",PAPER,12)
		label("%d / %d"%[first/Layout.PICK_COUNT+1,ceili(float(count)/Layout.PICK_COUNT)],225,37,10,PAPER,true)
	for i in range(first,mini(count,first+Layout.PICK_COUNT)):
		var rect=Layout.selector(i-first)
		var x=rect.position.x
		var y=rect.position.y
		var id=g.db.balls[i] if balls else i
		var sel=g.cursor==i
		var enabled=true
		if bag:
			id=g.db.d.remedies[i].item
			enabled=g.Inventory.target(g,id)>=0
			if sel:footer=g.Inventory.details(g,g.db.d.items[id]) if enabled else g.Inventory.combat_reason(g,id,g.active)
		elif treat:
			var message=g.Inventory.combat_reason(g,g.remedy,i)
			enabled=not message
			if sel:footer="确认使用，敌方随后行动" if enabled else message
		elif balls:
			enabled=g.bag[id]>0
			if sel:footer=g.Inventory.details(g,g.db.d.items[id]) if enabled else "没有库存，选择其他收服球"
		else:
			enabled=g.units[i].hp>0 and i!=g.active
			if sel:
				if not g.units[i].hp:footer="伙伴已倒下，无法出战"
				elif i==g.active:footer="这位伙伴正在场上"
				elif g.picker=="换人":footer="确认后换人，对方随后行动一次"
		var ink=INK if enabled or sel else "8ea7af"
		var bg=GOLD if sel else "dae9d9" if enabled else "30495a"
		r(x+1,y,314,27,bg)
		r(x,y+1,316,25,bg)
		keycap(str(i-first+1),x+6,y+17,13,sel)
		if bag:
			var item=g.db.d.items[id]
			var cap=g.db.remedies[id]
			var value="复苏 %d%%"%item.value if item.effect=="复苏" else "净化异常" if item.effect=="净化" else ("同行 +" if item.effect=="全队回复" else "体力 +")+str(item.value)
			match item.effect:
				"清愈":value="净化 +%d"%item.value
				"回能":value="能量 +%d"%item.value
				"护盾":value="抵挡一击"
			var rule=g.db.supply_rules[id]
			if rule.bonus_energy:value+=" +%d能"%rule.bonus_energy
			view.notebooks.mini_icon(item,x+37,y+13)
			fit(item.name,x+57,y+17,72,10,ink)
			fit(value,x+135,y+17,65,9,ink)
			right("×%d"%g.bag[id],x+234,y+17,9,ink)
			var remaining=cap-g.used_items.get(id,0)
			if rule.per_effect:remaining=mini(remaining,g.Inventory.type_remaining(g,id))
			var uses="%d / %d"%[remaining,cap] if cap else "不限"
			if shared:
				var left=mini(g.bag[id],available)
				if cap:left=mini(left,remaining)
				uses="余 %d 次"%left
			right(uses,x+305,y+17,9,ink)
		elif balls:
			var a=g.db.d.items[id]
			var pct=g.Combat.chance(g,id)
			var bonus=g.Combat.ball_active(g,id)
			view.notebooks.mini_icon(a,x+32,y+13)
			fit(a.name,x+45,y+17,39,10,ink)
			fit("×%d"%g.bag[id],x+85,y+17,28,9,ink)
			fit(a.effect,x+115,y+17,48,9,ink)
			if id==best:chip("推荐",x+165,y+6,27,"ba4a35",PAPER)
			elif enabled and bonus:chip("生效",x+165,y+6,27,"317e69",PAPER)
			meter(x+200,y+11,70,5,pct/100.0,"9bb7ac","238663" if bonus else "4b78a0")
			right("%d%%"%pct,x+308,y+17,10,ink)
		else:
			var u=g.units[i]
			var cap=g.db.stat(u,0)
			thumbnail(u.id,x+36,y+13,0.36,g.db.evolved(u))
			var lv=g.db.battle_level(u)
			fit(g.db.title(u)+(" L%d"%lv if lv==u.lv else " %d→%d"%[u.lv,lv]),x+55,y+17,83,10,ink)
			label(g.db.types(u.id),x+141,y+17,9,ink)
			var state="出战中" if i==g.active else "已倒下" if not u.hp else states(u)
			fit(state,x+183,y+17,60,8,ink)
			right("%d/%d"%[u.hp,cap],x+309,y+13,9,ink)
			meter(x+246,y+17,63,4,float(u.hp)/cap,"91aca7","30866b")
	if count>Layout.PICK_COUNT:
		chip("← → 翻页",86,228,56,"365e70",PAPER,9)
		fit(footer,148,239,181,9,PAPER)
	else:fit(footer,86,239,244,9,PAPER)
	if g.picker!="替补":chip("Esc 返回",336,228,60,"385d73",PAPER)

func growth():
	var db=g.db
	var events=g.events
	r(0,0,480,270,"10274482")
	banner(23,12,434,244,INK,"6798a0")
	label("同行成长",40,37,15,GOLD)
	fit(g.note,297,36,287,10,PAPER,true)
	var start=50+floori((6-events.size())*14.5)
	for i in events.size():
		var ev=events[i]
		var u=ev[0]
		var y=start+i*29
		r(37,y,406,27,"fff0b7" if ev[4] else "e3eedc" if i%2==0 else "cee4dc")
		thumbnail(u.id,58,y+13,0.4,db.evolved(u))
		fit(db.title(u),79,y+17,72,10)
		label("Lv.%d → %d"%[ev[2],u.lv],155,y+17,10,"256359")
		var info="学会 "+"、".join(ev[3]) if ev[3].size() else "经验 +%d"%ev[5]
		if ev[4]:info="进化！  "+info
		fit(info,234,y+17,201,9,INK)
		if u.lv<db.d.growth.size():meter(79,y+22,145,2,float(u.xp)/db.needed(u),"98b4aa","3e9fc1")
	label("回到地图后按 K 调整招式",39,240,9,FADED)
	chip("空格  /  点击继续",322,228,118,GOLD)
