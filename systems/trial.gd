extends RefCounted
# Trial rules only apply while a guardian is an opponent. The recruited
# partner uses the ordinary species sheet, equipment and legal learnset.
const CONDITIONS={"灼":"灼伤","缓":"减速","毒":"中毒","破":"破防","弱":"虚弱","麻":"麻痹"}

static func response(row):
	match row.answer:
		"异常":return "异常或印记"
		"破甲":return "破防、碎盾或驱散"
		"减速":return "减速、麻痹或更快"
		"护盾":return "主动换人或护盾"
		"卸能":return "用尽能量或护盾"
		"抗性":return row.element+"系或护盾"
		"接力":return "施印或印记接力"
	return ""

static func description(row,awakened=false):
	var period=row.final_period if awakened else row.period
	if awakened and row.effect=="重生":return "每%d回合回满能量。"%period
	return row.text.replace("{轮}",str(period)).replace("{数}",str(row.value))

# Restart the clock after a transition. A pulse never lands on the same
# turn as the response check or awakening.
static func upcoming(row,turn,v):
	var period=row.final_period if v.get("awakened",false) else row.period
	var elapsed=turn-v.get("charged",0)
	return 1+(period-elapsed%period)%period if period else 0

static func supplies_left(g):
	var left=g.db.trials[g.enemy.id].supplies
	for used in g.used_items.values():left-=used
	return maxi(0,left)

static func recover(db,v,value):
	var before=v.hp
	var cap=db.stat(v,0)
	v.hp=mini(cap,v.hp+ceili(cap*value/100.0))
	return "回复 %d 体力"%(v.hp-before)

static func pulse(db,u,v,row,protected):
	var effect=row.effect
	var t=row.value
	if effect in CONDITIONS:
		var primary=row.element
		if u.hp<=0 or protected or primary in db.types(u.id) or u.state:return "未能施加"+CONDITIONS[effect]
		if db.blocks_status(u):
			u.spent=true
			return db.d.items[u.gear].name+" 化解"+CONDITIONS[effect]
		u.state=effect
		u.left=t
		return CONDITIONS[effect]+" %d 回合"%t
	match effect:
		"回春":
			if v.state:return "因异常未能再生"
			return recover(db,v,t)
		"落潮","月茧":
			if not u.hp or protected or not u.energy:return "没有夺到能量"
			var drop=mini(u.energy,t)
			u.energy-=drop
			if effect=="月茧":
				v.energy=mini(db.rules.energy_max,v.energy+drop)
				v.barrier=true
				return "夺能并获得护盾"
			return "我方能量 -%d"%drop
		"速","满能":
			if effect=="速" and v.state in ["麻","缓"]:return "起飞被打断"
			if effect=="满能":v.energy=db.rules.energy_max
			v.buff="速"
			v.duration=t
			return ("能量回满，" if effect=="满能" else "")+"加速 %d 回合"%t
		"盾":
			if v.state=="破":return "破防阻止结甲"
			v.barrier=true
			return "获得护盾"
		"重生":
			v.energy=db.rules.energy_max
			return "能量回满"
		"离":
			if row.element in db.types(u.id) or not u.hp:return "风息平稳"
			u.barrier=false
			u.buff=""
			u.duration=0
			return "我方增益和护盾消散"
		"净","分流":
			if effect=="分流" and not v.state:return recover(db,v,t)
			v.state=""
			v.left=0
			if effect=="净":v.energy=mini(db.rules.energy_max,v.energy+t)
			return "净化自身"+("，能量上升" if effect=="净" else "")
	return ""

static func answered(g,u,v,row,flags):
	match row.answer:
		"异常":return v.state!="" or v.mark!="" or flags.marked
		"破甲":return v.state=="破" or flags.cracked
		"减速":return v.state in ["麻","缓"] or g.Combat.speed(g.db,u)>g.Combat.speed(g.db,v)
		"护盾":return flags.swapped or flags.guarded
		"卸能":return u.energy==0 or flags.guarded
		"抗性":return row.element in g.db.types(u.id) or flags.guarded
		"接力":return v.mark!="" or flags.marked
	return false

static func resolve(g,u,v,flags):
	var db=g.db
	var row=db.trials[v.id]
	var cfg=db.d.campaign[0]
	# One complete turn to react, including a manual switch, a barrier
	# consumed by an earlier hit, or a mark spent in a combination.
	if v.get("windup",false):
		v.erase("windup")
		v.charged=g.turn
		if answered(g,u,v,row,flags):
			v.barrier=false
			v.buff=""
			v.duration=0
			v.energy=0
			return "蓄势被打断 · 敌方失去护盾、增益与能量"
		v.barrier=true
		v.energy=db.rules.energy_max
		v.buff="强"
		v.duration=cfg.bonus
		return "蓄势完成 · 敌方结盾、满能并强化攻击"
	if not v.get("awakened",false) and v.hp*100<=db.stat(v,0)*cfg.rage:
		v.awakened=true
		v.charged=g.turn
		v.barrier=true
		v.energy=db.rules.energy_max
		v.buff="强"
		v.duration=cfg.bonus
		var text="守誓觉醒 · 结盾、满能并强化攻击"
		if row.effect=="重生":text+="，"+recover(db,v,row.value)
		return text
	if not v.has("charged") and v.hp*100<=db.stat(v,0)*row.charge_hp:
		v.windup=true
		if row.answer=="破甲":v.barrier=true
		return "蓄势 · 用"+response(row)+"打断，否则敌方结盾满能强攻"
	if upcoming(row,g.turn,v)==1:return row.name+" · "+pulse(db,u,v,row,flags.guarded)
	return ""
