extends RefCounted

# Grant each travelling partner its share. High-level partners earn less in
# the early fields. Optional exploration pays a fixed amount to everyone.
static func grant_xp(g,amount,source_level=0):
	var events=[]
	var db=g.db
	var cfg=db.training
	var cap=db.d.growth.size()
	for u in g.party():
		if u.lv>=cap or amount<=0:continue
		var rate=1.0
		if source_level>0:
			var extra=clampi((source_level-u.lv)*cfg.catchup,0,cfg.extra_cap)
			rate=minf(1.0,(source_level+float(cfg.grace))/u.lv)*(1.0+extra/100.0)
		var gain=maxi(1,roundi(amount*rate))
		g.records.observe(g,u,true)
		var old=u.lv
		var learned=[]
		var was=db.evolved(u)
		u.xp+=gain
		while u.lv<cap and u.xp>=db.needed(u):
			u.xp-=db.needed(u)
			u.lv+=1
			u.species=db.number(u)
			if u.lv==cap:u.xp=0
			if u.hp>0:u.hp=db.stat(u,0)
			for link in db.pools[u.id]:
				if link.level==u.lv and link.move not in u.get("books",[]):learned.append(db.d.skills[link.move].name)
		if old==u.lv:continue
		g.records.observe(g,u,true)
		var evo=not was and db.evolved(u)
		var description=("进化为 " if evo else "")+db.title(u)+" Lv."+str(u.lv)
		if learned:description+="  学会 "+"、".join(learned)
		events.append([u,description,old,learned,evo,gain])
	return events

static func deliver(g,a):
	g.coins+=a.coins
	var held=g.Inventory.receive(g,a.item,a.amount)
	g.audio.cue(g,"chime")
	var changes=grant_xp(g,a.xp)
	var summary=("%d 金币、"%a.coins if a.coins else "")+"%s ×%d"%[g.db.d.items[a.item].name,a.amount]+held
	if a.xp:summary+="、同行经验 +%d"%a.xp
	if changes.size():
		var new_forms=[]
		for row in changes:
			if row[4]:new_forms.append(g.db.title(row[0]))
		summary+="。%d 位伙伴升级"%changes.size()
		if new_forms:summary+="，进化为 "+"、".join(new_forms)
	return summary

static func reward(g,caught):
	var v=g.enemy
	var cfg=g.db.training
	var gain=cfg.wild_base+cfg.per_level*v.lv+floori(float(v.lv*v.lv)/cfg.curve)
	var money=g.db.rules.wild_coins+v.lv*cfg.coin_scale
	var trainer=g.realm.trainer
	var repeat=trainer in g.realm.defeated
	if trainer>=0:
		if g.realm.win(g):return
		gain=roundi(gain*g.realm.round_index*cfg.trainer_rate/100.0)
		money=g.realm.TRAINERS[trainer].coins
		if repeat:
			gain=roundi(gain*cfg.repeat_xp/100.0)
			money=roundi(money*cfg.repeat_coin/100.0)
	elif v.boss:
		gain+=cfg.boss_bonus
		money=g.db.rules.boss_coins
	g.records.wins+=1
	g.coins+=money
	var events=grant_xp(g,gain,v.lv)
	if v.boss and g.db.legendary(v.id):
		v.erase("awakened")
		caught=true
	if caught:
		v.uid=g.next_uid
		g.next_uid+=1
		g.db.reset(v)
		v.hp=g.db.stat(v,0)
		g.units.append(v)
		g.records.catches+=1
		g.records.observe(g,v,true)
		if v.id in g.db.omens:
			var o=g.db.omens[v.id]
			if g.omen==o.id:g.omen=-1
			g.story.after=[o.name+"   /   "+o.ending]
	elif v.boss:g.story.victory(g)
	for u in g.party():
		g.db.reset(u)
		if not v.boss and trainer<0 and u.hp>0:
			var limit=g.db.stat(u,0)
			u.hp=mini(limit,u.hp+ceili(limit*cfg.field_heal/100.0))
	var kind="收服 "+g.db.title(v) if caught else "守护者挑战成功" if v.boss else "训练师挑战成功" if trainer>=0 else "战斗胜利"
	g.leave("%s    基础经验 +%d    金币 +%d"%[kind,gain,money])
	g.events=events
	if events.size():
		g.mode="result"
		g.delay=0.2
	else:g.story.follow(g)

static func goal(g,q):
	match q.condition:
		"徽章":return g.badges
		"胜印":return g.realm.defeated.filter(func(z):return z<g.db.mail.origin).size()
		"邮印":return g.realm.defeated.filter(func(z):return z>=g.db.mail.origin and z<g.db.rail.origin).size()
		"岭印":return g.realm.defeated.filter(func(z):return z>=g.db.rail.origin and z<g.db.river.origin).size()
		"溪印":return g.realm.defeated.filter(func(z):return z>=g.db.river.origin and z<g.db.sand.origin).size()
		"沙印":return g.realm.defeated.filter(func(z):return z>=g.db.sand.origin and z<g.db.tour.origin).size()
		"乐印":return g.realm.defeated.filter(func(z):return z>=g.db.tour.origin).size()
		"首演":return g.tour.count(g.tour.played)
		"返场":return g.tour.count(g.tour.encores)
		"采音":return g.tour.count(g.tour.heard)
		"乐友":return g.tour.jobs.count(3)
		"北岸":return g.db.tour_families.keys().filter(func(id):return g.guide.known(g,id)).size()
		"探方":return g.sand.count(g.sand.opened)
		"砂藏":return g.sand.count(g.sand.deep)
		"复原":return g.sand.jobs.count(3)
		"沙丘":return g.db.sand_families.keys().filter(func(id):return g.guide.known(g,id)).size()
		"开闸":return g.river.count(g.river.opened)
		"巧闸":return g.river.perfect(g)
		"鱼碑":return g.river.count(g.river.stones)
		"河岸":return g.river.jobs.count(2)
		"轮钓":return g.river.fishing_count()
		"集印":return g.museum.count()
		"岭馆":return g.museum.stages.slice(0,g.db.d.railstops.size()).count(g.museum.SEALED)
		"河馆":return g.museum.stages.slice(g.db.d.railstops.size(),g.db.sand.origin-g.db.rail.origin).count(g.museum.SEALED)
		"沙馆":return g.museum.stages.slice(g.db.sand.origin-g.db.rail.origin,g.db.tour.origin-g.db.rail.origin).count(g.museum.SEALED)
		"雪馆":return g.museum.stages.slice(g.db.tour.origin-g.db.rail.origin).count(g.museum.SEALED)
		"河钓":return g.river.fishing.size()-g.river.fishing.count(0)
		"水乡":
			var families=0
			for family in g.db.river_families:
				if g.guide.known(g,family):families+=1
			return families
		"查线":return g.rail.stops
		"山居":
			var n=0
			for family in g.db.rail_families:
				if g.guide.known(g,family):n+=1
			return n
		"工艺":return g.work.made.size()
		"采集":return g.work.harvested
		"沿途":return g.post.jobs.count(2)
		"信灯":return g.post.stamps
		"驿单":return g.post.orders
		"来信":return g.post.letters.size()
		"新种":
			var found=0
			for family in g.db.mail_families:
				if g.guide.known(g,family):found+=1
			return found
		"遗迹":return g.story.bells.size()
		"钓获":return g.records.fishing
		"旅途":return g.guide.stages.count(3)
		"图鉴":return g.records.bonded.size()
		"物种":return g.records.family_count(g.db)
	var count=0
	for id in g.records.bonded:
		var form=g.db.dex[id-1]
		if q.condition=="进化":
			if form.advanced:count+=1
		elif g.db.d.spirits[form.family].role==q.condition:count+=1
	return count

static func claim(g):
	var q=g.db.d.quests[g.choice]
	if q.id in g.claimed:return "已领取奖励"
	if goal(g,q)<q.goal:return q.text
	var prize=deliver(g,q)
	g.claimed.append(q.id)
	g.save_game()
	return "已获得 "+prize
