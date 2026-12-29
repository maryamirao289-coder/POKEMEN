extends RefCounted
# High-level habitats may only contain evolved adults. An adopted youngster
# is a new individual, and never downgrades or replaces the existing one.
static func eligible(g,family):
	var n=g.db.form_start[family]
	return g.db.d.spirits[family].evolve>0 and n+1 in g.records.bonded and n not in g.records.bonded

static func reason(g,family):
	var cfg=g.db.d.nursery[0]
	if not g.db.d.spirits[family].evolve:return "这是单一形态的伙伴，不需要育幼。"
	if g.db.form_start[family] in g.records.bonded:return "已收录这个家族的初始形态。"
	if not eligible(g,family):return "请先与进化形态结缘，再申请照护幼灵。"
	if g.badges<cfg.badges:return "获得 %d 枚徽章后可以申请。"%cfg.badges
	if g.coins<cfg.coins:return "还差 %d 金币才能准备育幼物资。"%(cfg.coins-g.coins)
	return ""

static func remaining(g):
	if g.records.nest<0:return -1
	return maxi(0,g.db.d.nursery[0].steps-(g.records.steps-g.records.nest_start))

static func walk(g):
	g.records.steps+=1
	if g.records.nest>=0 and g.records.steps-g.records.nest_start==g.db.d.nursery[0].steps:
		g.msg("育幼铃响了。打开 I 图鉴，按 C 迎接新伙伴！")

static func confirm(g,family):
	var cfg=g.db.d.nursery[0]
	var r=g.records
	if r.nest<0:
		var why=reason(g,family)
		if why:return why
		r.nest=family
		r.nest_start=r.steps
		g.coins-=cfg.coins
		g.save_game()
		return "开始照护，步行 %d 步后在图鉴按 C 迎接幼灵"%cfg.steps
	if remaining(g)>0:return "育幼中，还需同行 %d 步"%remaining(g)
	var baby=g.db.recruit(g.db.create(r.nest,cfg.level,g.next_uid))
	g.units.append(baby)
	g.next_uid+=1
	r.observe(g,baby,true)
	r.nest=-1
	r.nest_start=0
	g.save_game()
	return "%s Lv.%d 加入%s，已记入图鉴"%[g.db.title(baby),baby.lv,"队伍" if g.units.size()<=g.db.rules.max_party else "仓库"]
