extends RefCounted
# Trial rules only apply while a guardian is an opponent. The recruited
# partner uses the ordinary species sheet, equipment and legal learnset.
const CONDITIONS={"灼":"灼伤","缓":"减速","毒":"中毒","破":"破防","弱":"虚弱","麻":"麻痹"}

static func description(row):
	return row.text.replace("{轮}",str(row.period)).replace("{数}",str(row.value))

static func upcoming(row,turn):
	return 1+(row.period-turn%row.period)%row.period if row.period else 0

static func recover(db,v,value):
	var before=v.hp
	var cap=db.stat(v,0)
	v.hp=mini(cap,v.hp+ceili(cap*value/100.0))
	return "回复 %d 体力"%(v.hp-before)

static func pulse(db,u,v,row):
	var effect=row.effect
	var t=row.value
	if effect in CONDITIONS:
		var primary=row.element
		if u.hp<=0 or u.barrier or primary in db.types(u.id) or u.state:return "未能施加"+CONDITIONS[effect]
		u.state=effect
		u.left=t
		return CONDITIONS[effect]+" %d 回合"%t
	match effect:
		"回春":
			if v.state:return "因异常未能再生"
			return recover(db,v,t)
		"落潮","月茧":
			if not u.hp or u.barrier or not u.energy:return "没有夺到能量"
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

static func resolve(g,u,v):
	var db=g.db
	var row=db.trials[v.id]
	var cfg=db.d.campaign[0]
	if not v.get("awakened",false) and v.hp*100<=db.stat(v,0)*cfg.rage:
		v.awakened=true
		v.barrier=true
		v.energy=db.rules.energy_max
		v.buff="强"
		v.duration=cfg.bonus
		var text="守誓觉醒 · 结盾、满能并强化攻击"
		if row.effect=="重生":text+="，"+recover(db,v,row.value)
		return text
	if row.period and g.turn%row.period==0:return row.name+" · "+pulse(db,u,v,row)
	return ""
