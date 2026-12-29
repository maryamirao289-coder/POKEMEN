extends RefCounted
# A planning sheet should never alter encounter rolls, energy or HP. Build
# reference opponents directly, without calling the random individual factory.
var visible=false
var refit=preload("res://systems/refit.gd").new()
var kind=""
var group=[]
var opponent=0
var selected=0
var lineup=[]
var note=""
var level=1
var challenge
var site
var tip=""
var ready_count=0
var key_item=""
var lead_name=""
var weakness=""
var target={}
var trainer=-1
var origin=""
var ability=""
var shown=[]

func source(g):
	if g.mode=="tower":return g.tower.page=="fight" and not g.tower.fight
	if g.mode=="rain_prompt":return g.monsoon.pending in ["meet","watch"]
	if g.mode=="omens":return not g.myths.order.is_empty()
	return g.mode=="dialog" and (g.summon>=0 or g.story.start_fight or g.realm.pending>=0)

func open(g):
	if not source(g):return
	visible=true
	refit.visible=false
	kind=""
	site=null
	origin=g.mode
	group=[]
	trainer=g.realm.pending
	opponent=0
	selected=g.active
	note=""
	if origin=="tower":
		kind="守卫"
		trainer=-1
		group=g.tower.guards(g)
		level=g.tower.level(g)
	elif origin=="rain_prompt":
		var slope=g.db.d.slopes[g.zone-g.db.monsoon.origin]
		kind="收服"
		group=[slope.family+7]
		level=slope.level
	elif origin=="omens" or g.summon>=0:
		site=g.db.d.omens[g.choice if origin=="omens" else g.summon]
		group=[site.species]
		kind="试炼" if g.db.legendary(site.species) else "收服"
		level=g.Progress.trial_level(g,site)
	elif trainer>=0:
		group=g.realm.TRAINERS[trainer].roster.duplicate()
		level=g.realm.match_level
		kind="对决"
	else:
		group=[g.db.d.guardians[2].species]
		kind="守护者"
		level=g.db.d.campaign[0].final
	load_opponent(g)

func sample_opponent(db,id,lv,boss):
	var iv=[]
	iv.resize(6)
	iv.fill(floori(db.stats.iv_cap/2.0))
	var v={"id":id,"uid":0,"iv":iv,"gear":-1,"lv":lv,"hp":0}
	db.reset(v)
	v.boss=boss
	v.hp=db.stat(v,0)
	return v

func load_opponent(g):
	var db=g.db
	var id=group[opponent]
	target=sample_opponent(db,id,level,kind in ["试炼","守护者"])
	challenge=null
	tip=""
	ability=""
	key_item=""
	shown=[]
	if kind=="试炼":
		challenge=db.trials[id]
		tip="蓄势 %d%% · %s · 补给 %d 次"%[challenge.charge_hp,g.Combat.Trial.response(challenge),challenge.supplies]
		ability=g.Combat.Trial.description(challenge)
		target.moves=challenge.roster.duplicate()
		target.energy=challenge.energy
	elif kind=="守护者":
		target.moves=db.guardians[id].roster.duplicate()
		target.energy=db.guardians[id].energy
		ability="战胜星龙后，十六场神兽试炼向你开放。"
		tip="留一位能抵抗星系招式的队友，准备好全队补给。"
	else:
		target.moves=db.suggested(target)
		if kind=="守卫":
			var floor_row=g.tower.row(g)
			ability="守卫按顺序出战，整场可用 %d 次补给。击败一只后不会自动恢复体力和能量。"%g.tower.supplies(g)
			tip="%d 层  ·  %s  ·  %s  ·  %s    ← → 翻看对手"%[floor_row.id+1,floor_row.name,floor_row.weather,"进阶" if g.tower.hard else "原级"]
		elif kind=="对决":
			ability="对手按顺序登场。换阵之间，同行伙伴不会自动恢复。"
			tip="可在挑战前调整首发。招式示例按同等级推荐配招展示。"
		else:
			ability="野外珍稀伙伴。压低体力，末段用留手招式避免误伤。"
			tip="查看可用收服球。战斗中按 B，再按 R 选择当前最佳。"
	for mid in target.moves:shown.append(db.d.skills[mid])
	var elements=[]
	for element in "草火水雷岩风冰毒钢光影星":
		var n=db.factor(element,target)
		if n>1:elements.append(element)
	weakness="、".join(elements) if elements else "没有明显弱点"
	key_item=supplies(g)
	update(g)

func supplies(g):
	var db=g.db
	var total=0
	if kind=="收服":
		for id in db.balls:total+=g.bag[id]
		var names=[]
		for u in g.party():
			if not u.hp:continue
			if u.moves.any(func(mid):return db.d.skills[mid].effect=="留"):names.append(db.title(u))
		return "收服球 %d   ·   留手  %s"%[total,"、".join(names) if names else "未携带"]
	var revive=0
	for entry in db.d.remedies:
		var item=db.d.items[entry.item]
		if item.effect=="复苏":revive+=g.bag[entry.item]
		if item.effect in ["回复","清愈","全队回复"]:total+=g.bag[entry.item]
	return "回复 %d   ·   复苏 %d"%[total,revive]

func update(g):
	var db=g.db
	lineup=[]
	ready_count=0
	for u in g.party():
		if u.hp:ready_count+=1
		var row={"name":db.title(u),"best":null,"n":0,"factor":1.0,"incoming":0.0}
		for mid in u.moves:
			var m=db.d.skills[mid]
			if not m.power:continue
			var value=db.factor(m.element,target)
			var power=m.power*value*m.accuracy
			if m.element in db.types(u.id):power*=db.rules.stab/100.0
			# Keep a super-effective option visible even when a raw attack
			# has a higher power rating. No promise of a damage roll here.
			if row.best==null or value>row.factor or (value==row.factor and power>row.n):
				row.best=m
				row.n=power
				row.factor=value
		for m in shown:
			if m.power:row.incoming=maxf(row.incoming,db.factor(m.element,u))
		lineup.append(row)
	lead_name=db.title(g.lead())

func decide(g):
	if selected>=g.party().size():return
	var u=g.units[selected]
	if not u.hp:
		note="伙伴已倒下。回到地图后可用 T 休整。"
		return
	var before=g.active
	g.active=selected
	if before!=selected and not g.save_game():
		g.active=before
		note="保存失败。已保留原首发。"
		return
	lead_name=g.db.title(u)
	note=lead_name+" 已设为首发。按 Esc 返回。"
	g.audio.cue(g,"click")

func input(g,e):
	if refit.visible:refit.input(g,e);return
	var k=0
	var layout=g.Layout
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
			MOUSE_BUTTON_WHEEL_UP:k=KEY_UP
			MOUSE_BUTTON_WHEEL_DOWN:k=KEY_DOWN
			MOUSE_BUTTON_LEFT:
				var p=e.position
				if layout.PREP_CLOSE.has_point(p):k=KEY_ESCAPE
				elif layout.PREP_PREV.has_point(p):k=KEY_LEFT
				elif layout.PREP_NEXT.has_point(p):k=KEY_RIGHT
				elif layout.PREP_ACCEPT.has_point(p):k=KEY_ENTER
				elif layout.PREP_REFIT.has_point(p):k=KEY_K
				else:
					for i in lineup.size():
						if layout.prep_slot(i).has_point(p):
							selected=i
							note=""
							return
	if not k:return
	if k in [KEY_H,KEY_K]:
		refit.open(g,refit.GEAR if k==KEY_H else refit.MOVES)
		return
	if k in [KEY_F,KEY_ESCAPE]:
		visible=false
		return
	if k in [KEY_E,KEY_ENTER,KEY_Z,KEY_SPACE]:
		decide(g)
		return
	note=""
	var x=int(k in [KEY_RIGHT,KEY_D,KEY_TAB])-int(k in [KEY_LEFT,KEY_A])
	var y=int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W])
	if x and group.size()>1:
		opponent=posmod(opponent+x,group.size())
		load_opponent(g)
	if y and lineup.size():selected=posmod(selected+y,lineup.size())
