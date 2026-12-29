extends RefCounted
var d
var pools={}
var adventure_pools={}
var outfit={}
var bindings={}
var threads
var monsoon
var south_families={}
var watchers={}
var command_limit=50
var command_hint=""
var unlocked_moves=[]
var chart={}
var survey_pools={}
var areas={}
var caves={4:[],5:[]}
var dex=[]
var rules
var stats
var tactics
var tech
var mail
var rail
var rail_families={}
var river
var river_families={}
var sand
var sand_families={}
var tour
var tour_families={}
var fossils={}
var sources=[]
var notes={}
var mail_families={}
var by_product={}
var restricted={}
var skies={}
var guardians={}
var potential={}
var ball_by_id={}
var math
var training
var field
var form_start={}
var balls=[]
var books={}
var gear={}
var habitats={}
var clock_pool={}
var clock_families={}
var remedies={}
var supply_rules={}
var economy
var omens={}
var sites={}
var witnesses={}
var trials={}
func _init(compiled=null):
	d=compiled if compiled!=null else JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
	for table in d.values():
		for row in table:
			for k in row:
				if typeof(row[k])==TYPE_FLOAT:row[k]=int(row[k])
	rules=d.rules[0]
	economy=d.economy[0]
	for row in d.spirits:habitats[row.id]=[]
	stats=d.stats[0]
	math=d.combat[0]
	tactics=d.tactics[0]
	tech=d.technique[0]
	mail=d.mailrun[0]
	rail=d.railway[0]
	river=d.waterway[0]
	sand=d.caravan[0]
	tour=d.tour[0]
	monsoon=d.monsoon[0]
	threads=d.threads[0]
	for row in d.bindings:
		bindings[row.item]=row.duplicate()
		bindings[row.item].text=row.text.format(row)
	sources=d.isles+d.fishways+d.ruins+d.venues+d.slopes
	for note in d.naturalist:notes[note.species]=note.text
	for recipe in d.recipes:
		by_product[recipe.item]=recipe
		if recipe.exclusive:restricted[recipe.item]=true
	for isle in sources:restricted[isle.material]=true
	training=d.training[0]
	field=d.field[0]
	dex=d.forms
	for row in dex:
		if not row.advanced:form_start[row.family]=row.id
	for row in d.balls:
		balls.append(row.item)
		ball_by_id[row.item]=row
	for row in d.climates:skies[row.condition]=row
	for row in d.potential:potential[row.role]=row
	for row in d.guardians:
		var entry=row.duplicate()
		entry.roster=[]
		for mid in row.roster.split("|"):entry.roster.append(int(mid))
		guardians[row.species]=entry
	for row in d.remedies:
		remedies[row.item]=row.per_battle
		supply_rules[row.item]=row
	for row in d.items:
		if row.effect=="技能书":books[row.value]=row.id
		if row.category=="装备":gear[row.id]=row.attributes.split("|")
	for area in d.zones:sites[area.id]={}
	for t in d.trials:
		var rule=t.duplicate()
		rule.roster=[]
		for mid in t.roster.split("|"):rule.roster.append(int(mid))
		trials[t.species]=rule
	for w in d.witnesses:witnesses[w.condition]=w
	for o in d.omens:
		omens[o.species]=o
		sites[o.zone][Vector2i(o.x,o.y)]=o
	for a in d.matrix:chart[a.source+a.target]=a.percent
	for a in d.learn:
		if not pools.has(a.species):pools[a.species]=[]
		pools[a.species].append(a)
	for pool in pools.values():pool.sort_custom(func(a,b):return a.level<b.level or (a.level==b.level and a.id<b.id))
	# Enemy and competitive pools stay independent of partner progression.
	for row in d.outfit:outfit[row.item]=row
	for row in d.mentorship:
		if row.species not in adventure_pools:adventure_pools[row.species]=pools[row.species].duplicate(true)
		var pool=adventure_pools[row.species]
		for link in pool:
			if link.move==row.move:link.level=row.level
		pool.append({"id":d.learn.size()+row.id,"move":row.basic,"level":1,"species":row.species})
	for pool in adventure_pools.values():
		pool.sort_custom(func(a,b):return a.level<b.level or (a.level==b.level and a.id<b.id))
	command_limit=d.command[0].limit_lv
	for e in d.encounters:
		if e.zone>=monsoon.origin:south_families[e.species]=e.zone
		elif e.zone>=tour.origin:tour_families[e.species]=e.zone
		elif e.zone>=sand.origin:sand_families[e.species]=e.zone
		elif e.zone>=river.origin:river_families[e.species]=e.zone
		elif e.zone>=rail.origin:rail_families[e.species]=e.zone
		elif e.zone>=mail.origin:mail_families[e.species]=e.zone
		if not areas.has(e.zone):areas[e.zone]=[]
		areas[e.zone].append(e)
		habitats[e.species].append({"node":e.zone,"weight":e.weight,"low":e.low,"high":e.high})
	for v in d.slopes:
		var family=v.family+7
		south_families[family]=v.zone
		watchers[family]=v.id
		habitats[family].append({"node":v.zone,"watch":v.id,"weight":0,"low":v.level,"high":v.level})
	for site in d.clockfloors:clock_pool[site.id]=[]
	for wild in d.clockwild:
		clock_pool[wild.floor_id].append(wild)
		clock_families[wild.species]=wild.floor_id
		var section=d.clockfloors[wild.floor_id].chapter
		habitats[wild.species].append({"node":d.clockchapters[section].scene,"tower":wild.floor_id,"weight":wild.weight,"low":wild.low,"high":wild.high})
	for relic in d.relics:
		fossils[relic.species]=relic.id
		habitats[relic.species].append({"node":sand.origin+relic.id,"fossil":relic.id,"weight":0,"low":relic.level,"high":relic.level})
	for e in d.caves:
		caves[e.room].append(e)
		habitats[e.species].append({"node":-e.room,"weight":e.weight,"low":e.low,"high":e.high})
	for e in d.ocean:
		habitats[e.species].append({"node":-e.room,"weight":100,"low":e.low,"high":e.high})
	for spot in d.fisheries:
		for phase in ["白天","夜晚"]:
			var family=spot.sun if phase=="白天" else spot.moon
			habitats[family].append({"node":spot.zone,"water":phase,"weight":100,"low":spot.low,"high":spot.high})
	for o in d.omens:habitats[o.species].append({"node":o.zone,"omen":o.id,"weight":0,"low":o.level,"high":o.level})
func roll(zone):return weighted(areas[zone])

# A completed homecoming unlocks the whistle. Reallocate the *conditional*
# species weights only. The grass step roll, rarity tier and levels are intact.
func tracking(g,z):
	if z<0 or g.records.pin<0 or not (g.sea.flags&d.survey[0].flag):return -1
	var family=dex[g.records.pin].family
	if family in omens or family in fossils:return -1
	for a in areas[z]:
		if a.species==family and a.weight<d.survey[0].share:return family
	return -1

func distribution(g,z):
	var family=tracking(g,z)
	if family<0:return areas[z]
	var key=Vector2i(z,family)
	if key in survey_pools:return survey_pools[key]
	var pool=areas[z].duplicate(true)
	var goal=d.survey[0].share
	var current=0
	for row in pool:
		if row.species==family:current=row.weight
	if current==0 or current>=goal or pool.size()>101-goal:return areas[z]
	var scale=float(100-goal)/(100-current)
	var remainder=100
	var deltas=[]
	for row in pool:
		var exact=goal if row.species==family else row.weight*scale
		row.weight=maxi(1,roundi(exact))
		remainder-=row.weight
		deltas.append(exact-row.weight)
	while remainder:
		var winner=-1
		for i in pool.size():
			if pool[i].species==family or (remainder<0 and pool[i].weight<=1):continue
			if winner<0 or deltas[i]*remainder>deltas[winner]*remainder:winner=i
		if winner<0:return areas[z]
		var amount=signi(remainder)
		pool[winner].weight+=amount
		deltas[winner]-=amount
		remainder-=amount
	survey_pools[key]=pool
	return pool

func share(g,z,family):
	if z<0:return 0
	for row in distribution(g,z):
		if row.species==family:return row.weight
	return 0
func weighted(pool):
	var sum=0
	for row in pool:sum+=row.weight
	var target=randi_range(1,sum)
	for row in pool:
		target-=row.weight
		if target<=0:return row
func create(id,lv,uid):
	var u={"id":id,"uid":uid,"lv":lv,"xp":0,"iv":[],"gear":-1,"moves":[],"hp":0}
	for i in 6:u.iv.append(randi_range(0,stats.iv_cap))
	reset(u)
	u.species=number(u)
	u.moves=known(u).slice(0,4)
	u.hp=stat(u,0)
	return u
func passive(u):
	return null if u.get("spent",false) else bindings.get(u.gear)

func blocks_status(u):
	var bind=passive(u)
	return bind!=null and bind.trigger=="净尘"

func reset(u,reviving=false):
	if not reviving:u.erase("spent")
	u.energy=rules.start
	u.state=""
	u.left=0
	u.awake=0
	u.buff=""
	u.duration=0
	u.sky=""
	u.erase("awakened")
	u.erase("windup")
	u.erase("charged")
	if not reviving:u.erase("participated")
	u.barrier=false
	u.boss=false
	u.fresh=true
	u.mark=""
	u.pass_guard=false
func battle_level(u):
	if not u.get("enrolled",false):return u.lv
	return mini(u.lv,u.get("limit_override",command_limit))

func pool_for(u):
	return adventure_pools.get(u.id,pools[u.id])

func recruit(u):
	reset(u)
	u.enrolled=true
	u.moves=suggested(u)
	u.hp=stat(u,0)
	return u

func known(u):
	var list=[]
	var level=battle_level(u)
	var pool=pool_for(u) if u.get("enrolled",false) else pools[u.id]
	for row in pool:
		if row.level<=level:list.append(row.move)
	for mid in u.get("books",[]):
		if mid not in list:list.append(mid)
	return list
func number(u):return form_start[u.id]+int(evolved(u))
func initial_bag():
	var counts=[]
	counts.resize(d.items.size())
	counts.fill(0)
	for row in d.starting:counts[row.item]=row.amount
	return counts
func legendary(id):return omens.has(id) and d.spirits[id].role=="神兽"
func rare(id):return omens.has(id) and not legendary(id)
func book_ok(u,mid):
	var s=d.spirits[u.id]
	return books.has(mid) and d.skills[mid].element in [s.primary,s.secondary]
func evolved(u):
	if u.has("league_form"):return u.league_form
	return d.spirits[u.id].evolve>0 and u.lv>=d.spirits[u.id].evolve
func title(u):
	if u.boss and u.id in guardians:return guardians[u.id].name
	var s=d.spirits[u.id]
	return s.evolved if evolved(u) else s.name
func types(id):
	var a=d.spirits[id]
	return a.primary+("/"+a.secondary if a.secondary!="-" else "")
func needed(u):
	return roundi(d.growth[u.lv-1].xp*d.spirits[u.id].growth/100.0)
func stat(u,i):
	if u.has("league_stats"):return u.league_stats[i]
	var s=d.spirits[u.id]
	var level=battle_level(u)
	var lv=d.growth[level-1]
	var advanced=int(evolved(u) and (not u.get("enrolled",false) or level>=s.evolve))
	var field_name=["hp","atk","defense","magic","resist","speed"][i]
	var n=s[field_name]
	var talent=potential[s.role]
	var extra_stat=talent[field_name] if level>=talent.level else 0
	var bonus=0
	if u.gear in gear and field_name in gear[u.gear]:bonus=d.items[u.gear].value
	if not i:
		var extra=d.campaign[0].guard+trials[u.id].hp if u.id in trials else stats.boss_hp
		return extra_stat+stats.hp_base+roundi(n*stats.hp_pct/100.0)+lv.hp+u.iv[i]+advanced*stats.evo_hp+int(u.boss)*extra
	var raw=extra_stat+stats.stat_base+roundi(n*stats.stat_pct/100.0)+lv.stat+u.iv[i]+advanced*stats.evo_stat
	if bonus and u.get("enrolled",false):
		var curve=outfit[u.gear]
		bonus=clampi(roundi(raw*curve.percent/100.0),bonus,curve.cap)
	return raw+bonus
func factor(element,v):
	var s=d.spirits[v.id]
	return affinity(element,s.primary,s.secondary)
func affinity(element,primary,secondary="-"):
	return clampf(chart.get(element+primary,100)*chart.get(element+secondary,100)/10000.0,stats.affinity_min/100.0,stats.affinity_max/100.0)
func equip(u,slot,id):
	if id not in known(u) or slot<0 or slot>=4:return false
	var list=u.moves.duplicate()
	var other=list.find(id)
	if other>=0:list[other]=list[slot]
	list[slot]=id
	for mid in list:
		if d.skills[mid].cost==0 and d.skills[mid].power>0:
			u.moves=list
			return true
	return false
func description(m):
	var text={"织":"施印或接力回能","绊":"破增益增伤","润":"顺天气回复","篷":"登场护盾","拍":"精耗增伤","振":"增益增伤","休":"慢速回复","合":"接力护盾","砺":"持盾增伤","拦":"拦截登场","引":"接力回复","映":"夺取增益","溯":"逆境增伤","截":"能差增伤","沐":"净化回血","洄":"接力回能","留":"野外留手","垒":"以防作攻","昂":"残血增伤","顺":"借天时","援":"换人传盾","印":"异属接力","隙":"低能追击","迎":"登场增伤","倾":"反冲","涤":"净身","乘":"快时增伤","逆":"慢时增伤","离":"驱散","借":"异常增伤","奏":"满能增伤","充":"回能","裂":"碎盾增伤","汲":"夺能","追":"残血追击","无":"","眠":"睡眠","灼":"灼伤","毒":"中毒","缓":"减速","麻":"麻痹","破":"破防","弱":"虚弱","盾":"护盾","吸":"吸血","强":"强攻","愈":"回血","净":"净化","速":"加速"}
	return "%s%s %d威 %d%%命中  %d能 %s%s"%[m.element,m.kind,m.power,m.accuracy,m.cost,text[m.effect],str(m.chance)+"%" if m.chance in range(1,100) else ""]

func climate_factor(u,element):
	var c=skies.get(u.get("sky",""))
	if c!=null and element in c.element:return c.percent/100.0
	return 1.0

# Never overwrite a player's selection. The same legal loadout is used for
# newly met opponents, a manual recommendation, and the balance simulator.
# Score four distinct roles. In particular, a conditional finisher is
# not a substitute for an affordable opening move.
func suggested(u):
	var s=d.spirits[u.id]
	var available=known(u)
	if available.size()<=4:return available
	var style="物" if stat(u,1)>=stat(u,3) else "特"
	var picks=[]
	var prefs={
		"盾":"盾吸逆净涤愈垒援沐溯砺引休","控":"眠毒麻灼弱破印洄映引休绊织","速":"乘速借汲裂追迎隙截拦拍",
		"灵":"充汲涤借弱离顺印沐洄振织润","攻":"追裂逆破强奏昂隙溯截拍绊","珍稀":"汲充乘吸奏顺","神兽":"离奏涤乘逆借迎"
	}
	var preferred=prefs.get(s.role,"")
	var elements=[]
	for purpose in ["free","force","tactic","cover"]:
		var winner=-1
		var top=-INF
		for mid in available:
			if mid in picks:continue
			var m=d.skills[mid]
			if purpose=="free" and (m.cost or not m.power):continue
			var stab=rules.stab/100.0 if m.element!="无" else 1.0
			var natural=style==m.kind
			# Shell strikes scale with defense. Recoil should not crowd out
			# reliable hits just because the listed power is higher.
			if m.effect=="垒":
				natural=(s.defense if m.kind=="物" else s.resist)>=maxi(s.atk,s.magic)
			var strength=m.power*stab*m.accuracy/100.0*(1.0 if natural else tactics.style_floor/100.0)
			if m.effect=="倾":strength*=1.0-tech.recoil/100.0
			var score=strength
			match purpose:
				"force":
					if m.effect in "乘逆" and ((m.effect=="乘")==(s.speed>=tactics.speed_mark)):score+=tactics.conditional
					elif m.effect in "借追隙昂截溯":score+=tactics.conditional*0.5
					if m.effect=="迎":score+=tactics.first_bonus if m.cost<=rules.start else -tactics.first_bonus
					if m.cost>rules.start+math.hit_energy:score-=tactics.extra_cost
				"tactic":
					score*=tactics.initiative/100.0
					if m.cost==rules.start:score+=tactics.affordable
					elif m.cost>rules.start:score-=tactics.extra_cost
					if m.effect=="合" and available.any(func(move):return d.skills[move].effect in ["印","织"] and d.skills[move].element!=m.element):score+=tactics.combo
					if m.effect in preferred:score+=tactics.combo*m.chance/100.0
					if m.effect in "麻毒灼眠破弱":score+=tactics.control*m.chance/100.0
					if m.effect=="盾" and s.role=="盾":score+=tactics.charge
					if m.effect in "净愈" and m.power==0:score-=tactics.combo
				"cover":
					if m.element not in elements and m.element!="无":
						score+=tactics.diversity
						if m.cost==rules.start:score+=tactics.cover_rate
					elif m.priority>0 and m.power:score+=tactics.priority_bonus
					if m.cost>1:score-=tactics.charge
					if m.effect in preferred:score+=tactics.utility
			if score>top:
				top=score
				winner=mid
		if winner<0:return available.slice(0,4)
		picks.append(winner)
		if d.skills[winner].power>=tactics.coverage_floor:elements.append(d.skills[winner].element)
	return picks

func effect_text(m):
	var t=math
	var basic={
		"拍":"出手时能量恰好够用，增伤 %d%%"%(tech.exact_power-100),
		"振":"自身有强攻或加速时增伤 %d%%"%(tech.boosted_power-100),
		"织":"施加属性印记，异属接力改为回 %d 能量"%threads.link_return,
		"绊":"对手有强攻或加速时，驱散并增伤 %d%%"%(threads.unravel-100),
		"润":"天气有利于本招时回复 %d%% 体力"%threads.drizzle,
		"篷":"登场后首招命中时获得护盾",
		"合":"触发异属性印记时获得护盾",
		"休":"速度低于对手时回复 %d%% 体力"%tech.sustain_hp,
		"拦":"目标登场后尚未出招时增伤 %d%%"%(tech.intercept-100),
		"砺":"带护盾出招时增伤 %d%%"%(tech.tempered-100),
		"引":"触发异属性印记时回复 %d%% 体力"%tech.link_heal,
		"映":"移取目标的强攻或加速，保留剩余时长",
		"溯":"自身体力占比更低时增伤 %d%%"%(tech.upstream_power-100),
		"截":"出招前能量少于对手时增伤 %d%%"%(tech.cut_power-100),
		"沐":"若自身有异常，净化并回复 %d%% 体力"%tech.clean_hp,
		"洄":"触发异属性印记时返还 %d 能量"%tech.echo_energy,
		"留":"野外收服时至少留 1 点体力","垒":"以自身"+("物防" if m.kind=="物" else "特防")+"代替攻击计算伤害",
		"昂":"自身体力 ≤%d%% 时增伤 %d%%"%[tech.brave_hp,tech.brave_power-100],
		"顺":"天气有利时再增伤 %d%%"%(tech.clear_power-100),
		"援":"主动换人时为接替者传递护盾",
		"印":"下次异属性攻击增伤 %d%%"%(tech.mark_power-100),
		"隙":"对手能量 ≤%d 时增伤 %d%%"%[tech.empty_energy,tech.empty_power-100],
		"迎":"登场首次出招增伤 %d%%"%(tech.opening_power-100),
		"倾":"自身承受伤害量的 %d%%，至少留 1 点体力"%tech.recoil,
		"无":"稳定攻击","充":"命中返还 %d 能量"%d.campaign[0].drain,
		"汲":"夺取目标能量，可打断耗能招式","盾":"下次承伤减免 %d%%"%(100-t.shield),
		"裂":"命中护盾时造成 %d%% 伤害"%d.campaign[0].breakpower,
		"追":"目标体力 ≤%d%% 时伤害 ×%.2f"%[t.execute_hp,d.campaign[0].finish/100.0],
		"吸":"回复伤害量的 %d%%"%t.leech,"愈":"回复 %d%% 体力"%t.restore,
		"净":"净化异常，回复 %d 点体力"%t.cleanse,"涤":"攻击并净化自身异常",
		"乘":"速度更快时伤害 +%d%%"%(tactics.faster-100),"逆":"速度更慢时伤害 +%d%%"%(tactics.slower-100),
		"离":"无视护盾，清除目标增益","借":"目标有异常时伤害 +%d%%"%(tactics.condition_bonus-100),
		"奏":"以满能量出招时伤害 +%d%%"%(tactics.full_power-100),"强":"伤害 +%d%%"%(t.boost-100),
		"速":"速度 +%d%%"%(t.haste-100),"缓":"速度降低 %d%%"%(100-t.slow),
		"弱":"伤害降低 %d%%"%(100-t.penalty),"破":"承伤 +%d%%"%(t.boost-100),
		"眠":"睡眠 %d 次行动，首领免疫"%tactics.sleep_turns,"麻":"减速且 %d%% 无法出手"%t.paralysis,
		"毒":"每次行动损失 %d%% 体力"%t.poison,"灼":"降低物攻，每次损失 %d%% 体力"%t.burn
	}
	return (str(m.chance)+"% " if m.chance>0 and m.chance<100 else "")+basic.get(m.effect,m.effect)
