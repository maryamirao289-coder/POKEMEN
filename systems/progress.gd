extends RefCounted

# Derive authority only from permanent story progress. Holding or releasing a
# high-level partner cannot move this limit. Regional stamps count only once.
static func sync_command(g,loading=false):
	var db=g.db
	var before=db.command_limit
	var stops=[g.post.stamps,g.rail.stops,g.river.count(g.river.opened),g.sand.count(g.sand.opened),g.tour.count(g.tour.played),g.monsoon.count(g.monsoon.woven)]
	# The northern route has fewer stops. Compare completion fractions.
	var reach=stops.max()
	reach=maxi(reach,roundi(float(g.tour.count(g.tour.played))*g.db.d.isles.size()/g.db.d.venues.size()))
	var marks=g.realm.defeated.size()+g.story.bells.size()+stops.reduce(func(total,n):return total+n,0)
	var cap=db.d.command[0].limit_lv
	for row in db.d.command:
		if row.duels>g.realm.defeated.size() or row.badges>g.badges or row.star>int(g.story.finished) or row.bells>g.story.bells.size() or row.marks>marks or row.reach>reach:continue
		cap=maxi(cap,row.limit_lv)
	var hint="已达最高驾驭等级"
	var next_level=db.d.growth.size()+1
	for row in db.d.command:
		if row.limit_lv<=cap or row.limit_lv>=next_level:continue
		if row.reach and reach<row.reach:continue
		var goal="取得风铃徽章" if g.badges==0 else "取得月影徽章"
		if row.badges>g.badges:pass
		elif row.star and not g.story.finished:goal="击败星龙"
		elif row.bells>g.story.bells.size():goal="古铃共鸣 %d/%d"%[g.story.bells.size(),row.bells]
		elif row.duels>g.realm.defeated.size():goal="训练师首胜 %d/%d"%[g.realm.defeated.size(),row.duels]
		elif row.marks>marks:goal="胜印·古铃·站点 %d/%d"%[marks,row.marks]
		else:continue
		next_level=row.limit_lv
		hint=goal+" → Lv.%d"%next_level
	db.command_hint=hint
	if cap==before and not loading:return false
	db.command_limit=cap
	db.unlocked_moves.clear()
	for u in g.units:
		if not u.get("enrolled",false):continue
		if not loading and u.lv<=mini(before,cap):continue
		var full=db.stat(u,0)
		if not loading and cap>before and u in g.party():
			var unlocked=[]
			for row in db.pool_for(u):
				if before<row.level and row.level<=db.battle_level(u) and row.move not in u.get("books",[]):
					unlocked.append(db.d.skills[row.move].name)
			if unlocked:db.unlocked_moves.append(db.title(u)+" · "+"、".join(unlocked))
		if not loading:
			u.limit_override=before
			var old=db.stat(u,0)
			u.erase("limit_override")
			if u.hp>0:u.hp=maxi(1,roundi(float(u.hp)*full/old))
		u.hp=mini(u.hp,full)
		var available=db.known(u)
		if u.moves.any(func(m):return m not in available):u.moves=db.suggested(u)
	return not loading and cap>before

static func best_level(g):
	var level=1
	for u in g.party():level=maxi(level,g.db.battle_level(u))
	return level

# A lone over-level recruit must not inflate the encounter. Synchronise
# only when a core of trained partners has outgrown a legendary trial.
static func trial_level(g,o):
	if not g.db.legendary(o.species):return o.level
	var cfg=g.db.d.discipline[0]
	var team=g.party().map(func(u):return g.db.battle_level(u))
	if team.size()<cfg.sync_slot:return o.level
	team.sort()
	return maxi(o.level,team[-cfg.sync_slot]-cfg.rank_offset)

static func grant_xp(g,amount,source_level=0):
	var events=[]
	var db=g.db
	var cfg=db.training
	var pay=db.d.discipline[0]
	var cap=db.d.growth.size()
	var best=best_level(g)
	for u in g.party():
		if u.lv>=cap or amount<=0:continue
		if u.get("enrolled",false) and u.lv>=db.command_limit:continue
		var rate=1.0
		if source_level>0:
			var extra=clampi((best-u.lv-cfg.grace)*pay.catch_up,0,pay.bonus_cap)
			rate=minf(1.0,(source_level+float(cfg.grace))/u.lv)*(1.0+extra/100.0)
			if not u.get("participated",false):rate*=pay.reserve_rate/100.0
		var gain=maxi(1,roundi(amount*rate))
		g.records.observe(g,u,true)
		var old=u.lv
		var learned=[]
		var was=db.evolved(u)
		var stop=db.command_limit if u.get("enrolled",false) else cap
		u.xp+=gain
		while u.lv<stop and u.xp>=db.needed(u):
			u.xp-=db.needed(u)
			u.lv+=1
			u.species=db.number(u)
			if u.lv==stop:u.xp=0
			if u.hp>0:u.hp=db.stat(u,0)
			for link in db.pool_for(u):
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
	var raised=sync_command(g)
	var changes=grant_xp(g,a.xp)
	var summary=("%d 金币、"%a.coins if a.coins else "")+"%s ×%d"%[g.db.d.items[a.item].name,a.amount]+held
	if raised:
		summary+="、徽章上限 Lv.%d"%g.db.command_limit
		if g.db.unlocked_moves:summary+="（K 可配新招）"
	if a.xp:summary+="、同行经验 +%d（未达上限）"%a.xp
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
	var pay=g.db.d.discipline[0]
	var legendary=v.boss and g.db.legendary(v.id)
	var already=legendary and g.db.form_start[v.id] in g.records.bonded
	if already:
		for partner in g.party():g.db.reset(partner)
		g.records.wins+=1
		g.leave("试炼切磋成功   ·   不重复结缘或发奖")
		return
	var original=g.db.omens[v.id].level if legendary else v.lv
	var level=mini(original,best_level(g)+pay.above)
	var gain=cfg.wild_base+cfg.per_level*level+floori(float(level*level)/cfg.curve)
	var money=g.db.rules.wild_coins+v.lv*cfg.coin_scale
	var was_boss=v.boss
	var trainer=g.realm.trainer
	var repeat=trainer in g.realm.defeated
	if trainer>=0:
		if g.realm.win(g):return
		gain=roundi(gain*g.realm.round_index*pay.first_rate/100.0)
		money=g.realm.TRAINERS[trainer].coins
		if repeat:
			gain=roundi(gain*pay.repeat_rate/100.0)
			money=roundi(money*cfg.repeat_coin/100.0)
	elif v.boss:
		gain=roundi(gain*(pay.legend_rate if g.db.legendary(v.id) else pay.boss_rate)/100.0)
		money=g.db.rules.boss_coins
	elif caught:
		gain=roundi(gain*pay.capture_rate/100.0)
	if v.id in g.db.watchers and trainer<0:
		# Waiting by the scope costs no steps. Revisiting cannot be farmed.
		gain=0
		money=0
	g.records.wins+=1
	g.coins+=money
	if was_boss and not legendary:g.story.victory(g)
	var raised=sync_command(g)
	var events=grant_xp(g,gain,level)
	if v.boss and g.db.legendary(v.id):
		v.lv=original
		v.erase("awakened")
		caught=true
	if caught:
		v.uid=g.next_uid
		g.next_uid+=1
		g.db.recruit(v)
		g.units.append(v)
		g.records.catches+=1
		g.records.observe(g,v,true)
		if v.id in g.db.omens:
			var o=g.db.omens[v.id]
			if g.omen==o.id:g.omen=-1
			g.story.after=[o.name+"   /   "+o.ending]
	for u in g.party():
		g.db.reset(u)
		if not was_boss and trainer<0 and v.id not in g.db.watchers and u.hp>0:
			var limit=g.db.stat(u,0)
			u.hp=mini(limit,u.hp+ceili(limit*cfg.field_heal/100.0))
	var kind="收服 "+g.db.title(v) if caught else "守护者挑战成功" if v.boss else "训练师挑战成功" if trainer>=0 else "战斗胜利"
	if raised:
		g.story.after.append("徽章可驾驭至 Lv.%d。%s。"%[g.db.command_limit,g.db.command_hint])
		for text in g.db.unlocked_moves:g.story.after.append(text+" 已解锁。按 K 配招。")
	if caught and g.db.battle_level(v)<v.lv:
		kind+="  原%d→出战%d"%[v.lv,g.db.battle_level(v)]
	if v.id in g.db.watchers and trainer<0:
		g.leave(kind+("  ·  望镜结缘，不发经验" if caught else "  ·  可回到望镜再次寻找"))
	else:g.leave("%s   基础经验 +%d   金币 +%d"%[kind,gain,money])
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
		"登塔":return g.tower.best
		"调律":return g.tower.choices.filter(func(p):return p>0).size()
		"织路":return g.monsoon.count(g.monsoon.woven)
		"精绣":return g.monsoon.count(g.monsoon.master)
		"山友":return g.monsoon.jobs.count(3)
		"候友":return g.db.watchers.keys().filter(func(id):return g.guide.known(g,id)).size()
		"南麓":return g.db.south_families.keys().filter(func(id):return g.guide.known(g,id)).size()
		"南印":return g.realm.defeated.filter(func(z):return z>=g.db.monsoon.origin).size()
		"乐印":return g.realm.defeated.filter(func(z):return z>=g.db.tour.origin and z<g.db.monsoon.origin).size()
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
		"山馆":return g.museum.stages.slice(g.db.monsoon.origin-g.db.rail.origin).count(g.museum.SEALED)
		"雪馆":return g.museum.stages.slice(g.db.tour.origin-g.db.rail.origin,g.db.monsoon.origin-g.db.rail.origin).count(g.museum.SEALED)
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
