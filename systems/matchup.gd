extends RefCounted
# Opt-in preview for a named opponent. Never roll IVs, simulate actual turns,
# spend a book or replace the general suggestions used by other game modes.
static func weather(g,panel):
	var realm=g.realm
	if panel.origin=="tower":return g.tower.row(g).weather
	if panel.origin=="rain_prompt" and g.monsoon.pending=="watch" and g.monsoon.when:
		return realm.weather_at(g.zone,g.monsoon.when[0],g.monsoon.when[1])
	if panel.origin=="omens" and panel.site!=null:
		var o=panel.site
		if realm.matches(o.zone,o.condition,realm.day,realm.minutes):return realm.weather(o.zone)
		var t=realm.next_window(o.zone,o.condition)
		if t:return realm.weather_at(o.zone,t[0],t[1])
		return ""
	return realm.local_weather(g)

static func answers(effect,question):
	match question:
		"异常":return effect in ["灼","缓","毒","破","弱","麻","印","织"]
		"破甲":return effect in ["破","裂","离"]
		"减速":return effect in ["缓","麻"]
		"抗性","护盾","卸能":return effect in ["盾","篷"]
		"接力":return effect in ["印","织"]
	return false

static func take(plan,id,why):
	if id<0 or id in plan.moves or plan.moves.size()>=4:return
	plan.moves.append(id)
	plan.labels.append(why)

static func build(g,owner,panel):
	var db=g.db
	var plan={"moves":[],"labels":[],"sky":weather(g,panel),"goal":""}
	var u=owner.duplicate(true)
	db.reset(u)
	if panel.origin=="tower" and g.tower.boon==2:u.energy=mini(db.rules.energy_max,u.energy+g.tower.rules(g).charges)
	u.sky=plan.sky
	var target=panel.target
	var catch=panel.kind=="收服"
	var question=panel.challenge.answer if panel.challenge!=null else ""
	var free=-1
	var cover=-1
	var power=-1
	var quick=-1
	var answer=-1
	var hold=-1
	var calm=-1
	var estimates={-1:-1.0}
	var factors={-1:1.0}
	var odds={-1:-1}
	var listed=db.known(owner)
	for id in listed:
		var m=db.d.skills[id]
		var start=m.cost<=u.energy
		# An expensive move cannot rely on a one-turn entry bonus.
		u.fresh=start
		var score=g.Combat.damage(db,u,target,m)*m.accuracy
		if m.effect=="倾":score*=1.0-db.tech.recoil/100.0
		estimates[id]=score
		odds[id]=m.accuracy*m.chance
		factors[id]=db.factor(m.element,target) if m.power else 0.0
		if m.effect=="留" and score>estimates[hold]:hold=id
		if m.effect in ["眠","麻"] and odds[id]>odds[calm]:calm=id
		if question and answers(m.effect,question) and (odds[id]>odds[answer] or (odds[id]==odds[answer] and score>estimates[answer])):answer=id
		if not m.power:continue
		if not m.cost and score>estimates[free]:free=id
		if factors[id]>1 and (factors[id]>factors[cover] or (factors[id]==factors[cover] and score>estimates[cover])):cover=id
		if score>estimates[power]:power=id
		if start and score>estimates[quick]:quick=id
	take(plan,free,"零耗回能")
	if catch:
		take(plan,hold,"留手压血")
		take(plan,calm,"异常助捕")
		plan.goal="留手可保留 1 点体力。留意回合末的持续伤害。" if hold>=0 else "没有留手招式，压低体力后留意误伤。"
	elif question:
		take(plan,answer,"应对"+question)
		plan.goal="蓄势时可用"+g.Combat.Trial.response(panel.challenge)+"。"
		if answer<0:plan.goal+="也可换队友应对。"
	else:
		plan.goal="对手可能轮换，留意下一位的属性。"
	take(plan,cover,"属性克制")
	take(plan,power,"主力攻击")
	take(plan,quick,"首回可用")
	var usual=db.suggested(owner)
	take(plan,usual[2],"战术补位")
	for id in usual:take(plan,id,"通用补位")
	for id in listed:take(plan,id,"补足招式")
	return plan
