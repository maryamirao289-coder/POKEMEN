extends RefCounted

# Saved counts are the total owned, preserving the flat inventory format.
# Purchases and crafts still obey capacity. Quest gifts, chest contents and
# unequipped items are retained and top up the bag after the next spend.
static func totals(g):
	var counts=g.bag.duplicate()
	for id in g.reserve:counts[id]+=g.reserve[id]
	return counts

static func restore(g,counts):
	g.bag=counts.duplicate()
	g.reserve={}
	for id in g.bag.size():
		var excess=g.bag[id]-g.db.economy.inventory_limit
		if excess>0:
			g.bag[id]-=excess
			g.reserve[id]=excess

static func receive(g,id,count):
	var free=maxi(0,g.db.economy.inventory_limit-g.bag[id])
	var stored=maxi(0,count-free)
	g.bag[id]+=count-stored
	if stored:g.reserve[id]=g.reserve.get(id,0)+stored
	return "（%d 件寄存，使用后自动补入）"%stored if stored else ""

static func spend(g,id,count):
	if count<1 or count>g.bag[id]:return false
	g.bag[id]-=count
	if id in g.reserve:
		var transfer=mini(g.reserve[id],maxi(0,g.db.economy.inventory_limit-g.bag[id]))
		g.bag[id]+=transfer
		g.reserve[id]-=transfer
		if not g.reserve[id]:g.reserve.erase(id)
	return true

static func natural_level(db,u,mid):
	for row in db.pool_for(u):
		if row.move==mid:return row.level
	return 0

static func study_hint(db,u,mid):
	if mid in db.known(u):return "已掌握 · K 免费配招"
	if not db.book_ok(u,mid):return "需"+db.d.skills[mid].element+"属性伙伴"
	var level=natural_level(db,u,mid)
	return "Lv.%d 自学 · 可提前学"%level if level else "可学 · 升级不会习得"

# No changes to the original unit, even if a slot fails validation.
static func try_book(db,u,mid,slot):
	var sample=u.duplicate()
	sample.books=u.get("books",[]).duplicate()
	sample.books.append(mid)
	sample.moves=u.moves.duplicate()
	if slot!=-1 and not db.equip(sample,slot,mid):return null
	return sample

static func try_gear(u,id):
	var sample=u.duplicate()
	sample.gear=id
	return sample

static func fitting_issue(g,id,index,slot):
	var issue=reason(g,id,index,false)
	if issue:return issue
	var a=g.db.d.items[id]
	if a.effect=="技能书":
		if try_book(g.db,g.units[index],a.value,slot)==null:return "至少保留一招零消耗攻击，请换一格"
	elif id not in g.db.gear:return "无法试配"
	if not g.bag[id]:return "仅预览 · 需先获得此道具"
	return ""

# Equip or study as a single transaction, including the selected move slot.
static func commit_fitting(g,id,index,slot):
	var issue=fitting_issue(g,id,index,slot)
	if issue:return issue
	var u=g.units[index]
	var gear=u.gear
	var moves=u.moves
	var books=u.get("books")
	var counts=totals(g)
	if not apply(g,id,index,slot,false):return "无法使用，已保留原配置及道具"
	if not g.save_game():
		u.gear=gear
		u.moves=moves
		if books==null:u.erase("books")
		else:u.books=books
		restore(g,counts)
		return "保存失败，已保留原配置及道具"
	g.audio.cue(g,"chime")
	return ""

static func reason(g,id,index,stock=true):
	if id<0 or id>=g.bag.size() or index<0 or index>=g.units.size():return "请选择有效伙伴和道具"
	if stock and g.bag[id]<=0:return "没有库存"
	var u=g.units[index]
	var db=g.db
	var a=db.d.items[id]
	var limit=db.stat(u,0)
	if a.category=="收服":return "野外战斗中按 B 选择收服球"
	if a.category=="素材":return "按 C 打开工坊，查看可制作的道具"
	if id in db.gear:
		if u.gear==id:return "已经装备"
		return ""
	match a.effect:
		"技能书":
			if not db.book_ok(u,a.value):return "仅同属性伙伴可学习"
			if a.value in db.known(u):return "已经掌握"
		"回复":
			if not u.hp:return "已倒下，请用晨露芽或回营地休整"
			if u.hp>=limit:return "体力已满"
		"复苏":
			if u.hp>0:return "仅可用于倒下的伙伴"
		"净化":
			if not u.hp:return "请先复苏"
			if not u.state:return "没有异常状态"
		"全队回复":
			if not g.party().any(func(p):return p.hp>0 and p.hp<db.stat(p,0)):return "同行伙伴无需恢复"
		"清愈":
			if not u.hp:return "请先复苏"
			if u.hp>=limit and not u.state:return "无需回复或净化"
		"回能":
			if g.mode!="battle":return "仅限战斗中使用"
			if not u.hp:return "请先复苏"
			if u.energy>=db.rules.energy_max:return "能量已满"
		"护盾":
			if g.mode!="battle":return "仅限战斗中使用"
			if not u.hp:return "请先复苏"
			if u.barrier:return "已有护盾"
		"营地":
			if g.mode=="battle":return "战斗中不能扎营"
			if not g.party().any(func(p):return p.hp<ceili(db.stat(p,0)*a.value/100.0)):return "全队体力已足够"
		"引灵":
			if g.mode=="battle":return "野外使用"
			if g.work.lure(g)>0:return "香气仍能持续 %d 步"%g.work.lure(g)
		"延长咬钩":return "钓鱼时按 B 使用"
		_:return "暂时无法使用"
	return ""

static func apply(g,id,index,slot=-1,play_cue=true):
	if not reason(g,id,index).is_empty():return false
	var u=g.units[index]
	var db=g.db
	var a=db.d.items[id]
	if id in db.gear:
		if u.gear in db.gear:receive(g,u.gear,1)
		u.gear=id
	else:
		match a.effect:
			"技能书":
				var sample=try_book(db,u,a.value,slot)
				if sample==null:return false
				u.books=sample.books
				u.moves=sample.moves
			"回复":u.hp=mini(db.stat(u,0),u.hp+a.value)
			"复苏":
				var sky=u.sky
				db.reset(u,true)
				u.sky=sky
				u.hp=maxi(1,ceili(db.stat(u,0)*a.value/100.0))
			"净化":
				u.state=""
				u.left=0
			"清愈":
				u.state=""
				u.left=0
				u.hp=mini(db.stat(u,0),u.hp+a.value)
			"回能":u.energy=mini(db.rules.energy_max,u.energy+a.value)
			"护盾":u.barrier=true
			"营地":
				for p in g.party():
					db.reset(p)
					p.hp=maxi(p.hp,ceili(db.stat(p,0)*a.value/100.0))
			"引灵":
				g.work.lure_until=g.records.steps+a.value
				g.story.quiet=false
			"全队回复":
				for p in g.party():
					if p.hp>0:p.hp=mini(db.stat(p,0),p.hp+a.value)
			_:return false
	if g.mode=="battle" and id in db.supply_rules and db.supply_rules[id].bonus_energy:
		u.energy=mini(db.rules.energy_max,u.energy+db.supply_rules[id].bonus_energy)
	spend(g,id,1)
	if play_cue and g.mode!="battle":
		var sound="chime" if id in db.gear or a.effect=="技能书" else "heal"
		g.audio.cue(g,sound)
	return true

# Both the notebook and the pre-battle screen commit a whole legal set at once.
static func revise(g,index,moves):
	if index<0 or index>=g.units.size():return "请选择伙伴"
	var u=g.units[index]
	var known=g.db.known(u)
	if moves.size()!=4 or moves.any(func(mid):return mid not in known or moves.count(mid)!=1):return "需要四个不同的已学招式"
	if not moves.any(func(mid):return not g.db.d.skills[mid].cost and g.db.d.skills[mid].power>0):return "请至少保留一招零消耗攻击"
	if u.moves==moves:return ""
	var previous=u.moves
	u.moves=moves.duplicate()
	if not g.save_game():
		u.moves=previous
		return "保存失败，已保留原配招"
	return ""

static func remove(g,index):
	var u=g.units[index]
	if u.gear not in g.db.gear:return "未装备道具"
	var a=g.db.d.items[u.gear]
	var held=receive(g,u.gear,1)
	u.gear=-1
	if not g.save_game():
		spend(g,a.id,1)
		u.gear=a.id
		return "保存失败，已保留原装备"
	return "已卸下 "+a.name+held

static func trade(g,sell,qty=1):
	var cfg=g.db.economy
	if g.choice<0 or g.choice>=g.bag.size() or qty<1 or qty>cfg.purchase_limit or not qty is int:return "交易数量无效"
	var a=g.db.d.items[g.choice]
	var coins=g.coins
	if sell:
		if g.bag[a.id]<qty:return "库存不足，可出售 %d 件"%g.bag[a.id]
		g.coins+=a.sell*qty
		spend(g,a.id,qty)
	else:
		if a.id in g.db.restricted:return "采集获得，按 C 查看工坊" if a.category=="素材" else "工坊限定，按 C 查看配方"
		if a.badges>g.badges:return "获得 %d 枚徽章后开放购买"%a.badges
		if g.coins<a.price*qty:return "还差 %d 金币"%(a.price*qty-g.coins)
		if g.bag[a.id]+qty>cfg.inventory_limit:return "这件道具的库存已满"
		g.coins-=a.price*qty
		g.bag[a.id]+=qty
	if not g.save_game():
		if sell:receive(g,a.id,qty)
		else:spend(g,a.id,qty)
		g.coins=coins
		return "保存失败，已撤销交易"
	g.audio.cue(g,"coin")
	return ("已出售 " if sell else "已购买 ")+a.name+" ×%d   金币 %s%d"%[qty,"+" if sell else "-",qty*(a.sell if sell else a.price)]

static func details(g,a):
	var desc=effect_details(g,a)
	if a.id in g.db.supply_rules:
		var row=g.db.supply_rules[a.id]
		if row.bonus_energy:desc+=" · 战时 +%d 能"%row.bonus_energy
		if row.per_effect:desc+=" · 同类共 %d 次/战"%row.per_effect
	return desc

static func effect_details(g,a):
	if a.category=="装备":
		var curve=g.db.outfit[a.id]
		if a.id in g.db.bindings:return "%s +%d%% · 每场一次 · %s"%[a.effect,curve.percent,g.db.bindings[a.id].text]
		return "%s +%d%%   最少 +%d   最高 +%d"%[a.effect,curve.percent,a.value,curve.cap]
	if a.category=="收服":
		var ball=g.db.ball_by_id[a.id]
		var info=ball.text
		if ball.condition=="低血":info="目标体力 ≤%d%%"%g.db.tech.low_hp
		if ball.condition=="缠斗":info="第 %d 回合起"%g.db.tech.late_round
		return "%s，收服率 +%d 个百分点"%[info,a.value]
	if a.category=="素材":
		return "%s 采集，%d 步后再生"%[g.db.d.zones[g.db.sources[a.value-1].zone].name,g.db.mail.renew_steps]
	match a.effect:
		"回复":return "一名伙伴恢复 %d 点体力"%a.value
		"复苏":return "一名倒下的伙伴恢复 %d%% 体力"%a.value
		"净化":return "战斗中按 C 解除异常，消耗一回合"
		"清愈":return "清除异常，回复 %d 点体力"%a.value
		"回能":return "战斗时为一名伙伴恢复 %d 点能量"%a.value
		"护盾":return "下次受击减伤 %d%%，可给替补使用"%(100-g.db.math.shield)
		"营地":return "战斗外复苏同行伙伴，体力至少 %d%%"%a.value
		"引灵":return "%d 步内草丛遇敌 +%d 个百分点，解除避敌"%[a.value,g.db.mail.lure_bonus]
		"全队回复":return "仍有体力的同行伙伴各恢复 %d 点体力"%a.value
		"延长咬钩":return "咬钩窗口延长 %.1f 秒"%(a.value/1000.0)
		"技能书":return g.db.description(g.db.d.skills[a.value])
	return a.effect

# In battle an invalid item or target must never spend either an action or
# stock. Charge the limit after application and share it across trainer waves.
static func type_remaining(g,id):
	var row=g.db.supply_rules[id]
	var effect=g.db.d.items[id].effect
	var left=row.per_effect
	for used in g.used_items:
		if g.db.d.items[used].effect==effect:left-=g.used_items[used]
	return maxi(0,left)

static func combat_reason(g,id,index):
	if g.tower.fight=="guard" and not g.tower.supplies_left(g):return "本层补给已用完"
	if not g.db.remedies.has(id):return "这件道具只能在战斗外使用"
	if g.enemy and g.enemy.get("boss",false) and g.enemy.id in g.db.trials and g.Combat.Trial.supplies_left(g)<=0:return "试炼补给已用完"
	if g.db.supply_rules[id].per_effect and not type_remaining(g,id):return g.db.d.items[id].effect+"类补给已用完"
	var cap=g.db.remedies[id]
	if cap and g.used_items.get(id,0)>=cap:return "本场已达使用次数上限"
	if index<0 or index>=g.party().size():return "请选择同行伙伴"
	return reason(g,id,index)

static func target(g,id):
	if not combat_reason(g,id,g.active):return g.active
	for i in g.party().size():
		if not combat_reason(g,id,i):return i
	return -1

static func remedy(g,id,index):
	var issue=combat_reason(g,id,index)
	if issue:return issue
	if not apply(g,id,index):return "使用失败"
	g.used_items[id]=g.used_items.get(id,0)+1
	return ""
