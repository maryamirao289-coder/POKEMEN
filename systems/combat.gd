extends RefCounted
const Trial=preload("res://systems/trial.gd")

static func speed(db,u):
	var rate=db.math.slow/100.0 if u.state in ["缓","麻"] else 1.0
	if u.buff=="速":rate*=db.math.haste/100.0
	return db.stat(u,5)*rate

static func bonus(db,a,b,m):
	match m.effect:
		"绊":
			if b.buff:return db.threads.unravel
		"拍":
			if a.energy==m.cost:return db.tech.exact_power
		"振":
			if a.buff!="":return db.tech.boosted_power
		"拦":
			if b.fresh:return db.tech.intercept
		"砺":
			if a.barrier:return db.tech.tempered
		"溯":
			if a.hp*db.stat(b,0)<b.hp*db.stat(a,0):return db.tech.upstream_power
		"截":
			if a.energy<b.energy:return db.tech.cut_power
		"迎":
			if a.fresh:return db.tech.opening_power
		"昂":
			if a.hp*100<=db.stat(a,0)*db.tech.brave_hp:return db.tech.brave_power
		"顺":
			if db.climate_factor(a,m.element)>1.0:return db.tech.clear_power
		"隙":
			if b.energy<=db.tech.empty_energy:return db.tech.empty_power
		"裂":
			if b.barrier:return db.d.campaign[0].breakpower
		"追":
			if b.hp*100<=db.stat(b,0)*db.math.execute_hp:return db.d.campaign[0].finish
		"乘":
			if speed(db,a)>speed(db,b):return db.tactics.faster
		"逆":
			if speed(db,a)<speed(db,b):return db.tactics.slower
		"借":
			if b.state!="":return db.tactics.condition_bonus
		"奏":
			if a.energy==db.rules.energy_max:return db.tactics.full_power
	return 100

static func resonates(b,m):
	return m.power>0 and b.mark!="" and m.element not in ["无",b.mark]

static func hold_back(db,b,m,wild):
	return wild and (m.effect=="留" or b.hp*100>db.stat(b,0)*db.math.safe_hp)

static func damage(db,a,b,m):
	if not m.power:return 0
	var cfg=db.math
	var i=1 if m.kind=="物" else 3
	var ratio=float(db.stat(a,i+int(m.effect=="垒"))+cfg.ratio_offset)/(db.stat(b,i+1)+cfg.ratio_offset)
	var affinity=db.d.spirits[a.id]
	var mod=db.rules.stab/100.0 if m.element in [affinity.primary,affinity.secondary] else 1.0
	if a.buff=="强":mod*=cfg.boost/100.0
	if a.state=="弱" or (a.state=="灼" and i==1):mod*=cfg.penalty/100.0
	if b.state=="破":mod*=cfg.boost/100.0
	if b.barrier and m.effect not in ["裂","离"]:mod*=cfg.shield/100.0
	mod*=bonus(db,a,b,m)/100.0
	if resonates(b,m):mod*=db.tech.mark_power/100.0
	mod*=db.climate_factor(a,m.element)
	if a.boss and a.id in db.trials:mod*=db.trials[a.id].percent/100.0
	var base=(cfg.attack_flat+db.battle_level(a)*cfg.attack_growth)/100.0
	return maxi(1,roundi(base*ratio*m.power/cfg.power_basis*mod*db.factor(m.element,b)))

static func can_inflict(b,effect):
	return b.state=="" and not ((b.boss or b.awake>0) and effect=="眠")

# Link matches run both copies of a turn on a private RNG. Neither peer
# imports combat state or a script object from the other computer.
static func roll(rng):
	return rng.randi_range(1,100) if rng else randi_range(1,100)

static func on_hit(db,a,b,m,amount):
	var text=""
	var item=db.passive(a)
	if item!=null:
		var label=db.d.items[a.gear].name
		if item.trigger=="起梭" and m.cost==item.threshold and a.energy<db.rules.energy_max:
			var before=a.energy
			a.energy=mini(db.rules.energy_max,before+item.power)
			a.spent=true
			text=label+" +%d能"%(a.energy-before)
		elif item.trigger=="含露" and m.cost>=item.threshold and a.hp<db.stat(a,0):
			var before=a.hp
			var cap=db.stat(a,0)
			a.hp=mini(cap,a.hp+ceili(cap*item.power/100.0))
			a.spent=true
			text=label+" +%d"%(a.hp-before)
	if amount>0 and b.hp>0:
		item=db.passive(b)
		if item!=null and item.trigger=="护心" and b.hp*100<=db.stat(b,0)*item.threshold:
			b.barrier=true
			b.spent=true
			text+=" "+db.d.items[b.gear].name+"起盾"
	return text.strip_edges()

static func strike(db,a,b,m,safe=false,applied=null,rng=null):
	if a.state=="眠":return "熟睡中"
	if a.state=="麻" and roll(rng)<=db.math.paralysis:return "麻痹"
	# An earlier action can drain energy after both sides chose their moves.
	if a.energy<m.cost:return "能量被夺，招式中断"
	var n=damage(db,a,b,m)
	var boost=bonus(db,a,b,m)
	var link=resonates(b,m)
	var opening=a.fresh
	a.fresh=false
	var cfg=db.math
	a.energy=clampi(a.energy-m.cost+(cfg.hit_energy if m.cost==0 else 0),0,db.rules.energy_max)
	if roll(rng)>m.accuracy:return m.name+" 未中"
	var crit=n>0 and roll(rng)<=db.rules.critical
	if crit:n=roundi(n*db.rules.crit_power/100.0)
	var shield=b.barrier
	if n:b.barrier=false
	if link:b.mark=""
	var spared=hold_back(db,b,m,safe) and n>=b.hp
	if spared:n=maxi(0,b.hp-1)
	n=mini(n,b.hp)
	b.hp-=n
	var extra=""
	if m.chance and roll(rng)<=m.chance:
		match m.effect:
			"织":
				if link:
					var before=a.energy
					a.energy=mini(db.rules.energy_max,a.energy+db.threads.link_return)
					extra="回能 +%d"%(a.energy-before)
				elif b.hp:
					b.mark=m.element
					extra=m.element+"印"
			"绊":
				if b.buff:
					b.buff=""
					b.duration=0
					extra="解结"
			"润":
				if db.climate_factor(a,m.element)>1.0:
					var before=a.hp
					var cap=db.stat(a,0)
					a.hp=mini(cap,a.hp+ceili(cap*db.threads.drizzle/100.0))
					if a.hp>before:extra="润泽 +%d"%(a.hp-before)
			"篷":
				if opening:
					a.barrier=true
					extra="开篷护盾"
			"合":
				if link:
					a.barrier=true
					extra="护盾"
			"休":
				if speed(db,a)<speed(db,b):
					var was=a.hp
					a.hp=mini(db.stat(a,0),a.hp+ceili(db.stat(a,0)*db.tech.sustain_hp/100.0))
					if a.hp>was:extra="慢板 +%d"%(a.hp-was)
			"引":
				if link:
					var was=a.hp
					a.hp=mini(db.stat(a,0),a.hp+ceili(db.stat(a,0)*db.tech.link_heal/100.0))
					if a.hp>was:extra="回春 +%d"%(a.hp-was)
			"映":
				if b.buff and b.duration:
					a.buff=b.buff
					a.duration=b.duration
					if applied!=null:applied.renew=true
					b.buff=""
					b.duration=0
					extra="移取"+("强攻" if a.buff=="强" else "加速")
			"印":
				if b.hp>0:
					b.mark=m.element
					extra=m.element+"印"
			"援":
				a.pass_guard=true
				extra="传盾准备"
			"倾":
				var recoil=mini(maxi(0,a.hp-1),ceili(n*db.tech.recoil/100.0))
				a.hp-=recoil
				if recoil:extra="反冲 -"+str(recoil)
			"洄":
				if link:
					var before=a.energy
					a.energy=mini(db.rules.energy_max,a.energy+db.tech.echo_energy)
					extra="接力回能 +%d"%(a.energy-before)
			"沐":
				if a.state:
					var before=a.hp
					a.state=""
					a.left=0
					a.hp=mini(db.stat(a,0),a.hp+ceili(db.stat(a,0)*db.tech.clean_hp/100.0))
					extra="净化 +%d"%(a.hp-before)
			"充":
				var was=a.energy
				a.energy=mini(db.rules.energy_max,a.energy+db.d.campaign[0].drain)
				if a.energy>was:extra="回能"
			"汲":
				var take=mini(b.energy,db.d.campaign[0].drain)
				if take:
					b.energy-=take
					a.energy=mini(db.rules.energy_max,a.energy+take)
					extra="夺能"
			"吸","愈":
				var was=a.hp
				var heal=ceili(n*cfg.leech/100.0) if m.effect=="吸" else ceili(db.stat(a,0)*cfg.restore/100.0)
				a.hp=mini(db.stat(a,0),a.hp+heal)
				if a.hp>was:extra="回复 +"+str(a.hp-was)
			"盾":
				a.barrier=true
				extra="护盾"
			"净","涤":
				if a.state!="":extra="净化"
				a.state=""
				a.left=0
				if m.effect=="净":a.hp=mini(db.stat(a,0),a.hp+cfg.cleanse)
			"离":
				if b.buff!="" or shield:extra="驱散"
				b.buff=""
				b.duration=0
			"强","速":
				a.buff=m.effect
				a.duration=cfg.buff_turns
				if applied!=null:applied.renew=true
				extra="强攻" if m.effect=="强" else "加速"
			"眠","灼","毒","缓","麻","破","弱":
				if b.hp>0 and can_inflict(b,m.effect):
					b.state=m.effect
					b.left=db.tactics.sleep_turns if m.effect=="眠" else cfg.ailment_turns
					extra={"眠":"睡眠","灼":"灼伤","毒":"中毒","缓":"减速","麻":"麻痹","弱":"虚弱","破":"破防"}[m.effect]
					if db.blocks_status(b):
						b.spent=true
						b.state=""
						b.left=0
						extra=db.d.items[b.gear].name+" 化解"+extra
	if a.gear in db.bindings or b.gear in db.bindings:
		extra=(extra+" "+on_hit(db,a,b,m,n)).strip_edges()
	if boost>100:extra=("增伤 "+extra).strip_edges()
	if link:extra=("接力 "+extra).strip_edges()
	if spared:extra=("留手 "+extra).strip_edges()
	return m.name+(" 暴击" if crit else "")+(" -"+str(n) if n else "")+(" "+extra if extra else "")

static func action(db,a,b,mid,safe=false,rng=null):
	if a.state in ["毒","灼"]:
		var dot=db.math.poison if a.state=="毒" else db.math.burn
		if a.boss and a.id in db.trials:dot=dot*db.trials[a.id].dot_scale/100.0
		a.hp=maxi(1,a.hp-ceili(db.stat(a,0)*dot/100.0))
	var before=a.state
	var applied={}
	a.awake=maxi(0,a.awake-1)
	if before=="眠":a.awake=db.math.sleep_guard
	var result=strike(db,a,b,db.d.skills[mid],safe,applied,rng) if mid>=0 else "待机"
	if a.left>0 and before==a.state:
		a.left-=1
		if a.left==0:a.state=""
	if a.duration and not applied.has("renew"):
		a.duration-=1
		if not a.duration:a.buff=""
	return result

# Plan one charge ahead, using only public combat values. Don't draw RNG or
# inspect the other trainer's pending move. Only count newly affordable attacks.
static func charge_value(db,u,v,hit,scale):
	if u.energy==0 or not hit:return 0.0
	var next_energy=mini(db.rules.energy_max,u.energy+db.math.hit_energy)
	var direct=0.0
	var pending=0.0
	var goal=v.hp-hit
	for mid in u.moves:
		var move=db.d.skills[mid]
		if move.cost>next_energy or not move.power:continue
		var dealt=damage(db,u,v,move)
		var expected=mini(dealt,goal)*move.accuracy/100.0
		if move.effect=="倾" and dealt<goal:expected*=1-db.tech.recoil/100.0
		if dealt>=goal:expected+=scale*db.tactics.lethal_bonus/100.0
		if move.cost<=u.energy:direct=maxf(direct,expected)
		else:pending=maxf(pending,expected)
	return maxf(0.0,pending-direct)*db.tactics.planning/scale

static func ai(db,u,v,rng=null):
	var top=-INF
	var id=u.moves[0]
	var cfg=db.tactics
	var scale=(db.math.attack_flat+db.battle_level(u)*db.math.attack_growth)/100.0
	var speed_delta=speed(db,u)-speed(db,v)
	for k in u.moves:
		var m=db.d.skills[k]
		if m.cost>u.energy:continue
		var hit=damage(db,u,v,m)
		var value=0.0
		var bonus_score=0.0
		if hit>=v.hp:
			bonus_score=cfg.finish_value
			if m.priority and speed_delta<=0:bonus_score+=cfg.finish_value
		elif not m.cost and u.energy<db.rules.energy_max:
			bonus_score=cfg.charge+charge_value(db,u,v,hit,scale)
		match m.effect:
			"润":
				if db.climate_factor(u,m.element)>1.0 and u.hp<db.stat(u,0):value=cfg.recover
			"绊":
				if v.buff:value=cfg.control
			"篷":
				if u.fresh and not u.barrier:value=cfg.shield_value
			"印","织":
				if v.mark!=m.element and u.moves.any(func(mid):return db.d.skills[mid].power and db.d.skills[mid].element not in [m.element,"无"]):value=cfg.combo
				if m.effect=="织" and resonates(v,m):value=cfg.charge*db.threads.link_return
			"倾":
				if hit<v.hp:value=-minf(cfg.control,hit*db.tech.recoil/100.0/scale*100)
			"盾":
				if not u.barrier and m.power:value=cfg.shield_value
			"强","速":
				if not u.buff and m.power:value=cfg.control
			"沐":
				if u.state:value=cfg.control+(cfg.recover if u.hp<db.stat(u,0) else 0)
			"合":
				if resonates(v,m) and not u.barrier:value=cfg.shield_value
			"休":
				if speed_delta<0 and u.hp<db.stat(u,0):value=cfg.recover
			"引":
				if resonates(v,m) and u.hp<db.stat(u,0):value=cfg.recover
			"映":
				if v.buff:value=cfg.control
			"洄":
				if resonates(v,m):value=cfg.charge*db.tech.echo_energy
			"涤","净":
				if u.state:value=cfg.control
			"离":
				if v.buff!="":value=cfg.combo
			"汲":
				if v.energy:value=cfg.combo
			"充":value=cfg.charge
			"吸":
				if u.hp<db.stat(u,0):value=cfg.recover
			"愈":
				if u.hp*100<db.stat(u,0)*db.math.restore:value=cfg.recover
			"眠","麻","毒","灼","弱","破":
				if can_inflict(v,m.effect) and not db.blocks_status(v):value=cfg.control+(cfg.combo if m.effect in ["眠","毒"] else 0)
			"缓":
				if can_inflict(v,m.effect) and not db.blocks_status(v) and speed_delta<=0:value=cfg.control
		# A guardian can plan around visible shields, buffs and energy.
		# These decisions never use the player's pending action or loadout.
		if u.boss and u.id in db.trials and hit<v.hp:
			if m.effect=="离" and (v.barrier or v.buff):value+=cfg.shield_value
			if m.effect=="弱" and not v.state and v.buff=="强" and not db.blocks_status(v):value+=cfg.control
			if m.effect=="汲" and speed_delta>0 and v.energy:value+=cfg.initiative
			if m.effect in ["充","汲"] and (m.effect=="充" or v.energy):
				var after=u.energy-m.cost
				if u.moves.any(func(mid):return db.d.skills[mid].cost>after and db.d.skills[mid].cost<=after+db.d.campaign[0].drain):
					value+=cfg.planning
		var score=(mini(hit,v.hp)+scale*(bonus_score+value*m.chance/100.0)/100.0)*m.accuracy/100.0
		score+=(rng.randf() if rng else randf())*scale*cfg.jitter/100.0
		if score>top:
			top=score
			id=k
	return id

# Snapshot each action before victory, capture or switching resets combat state.
static func record(frames,player,kind,hp,line,u,v):
	if frames==null:return
	var effect="停" if line in ["熟睡中","麻痹","能量被夺，招式中断"] else kind
	frames.append([player,effect,hp-(v.hp if player else u.hp),line,u.duplicate(true),v.duplicate(true)])

static func duel(db,u,v,i,j,safe=false,frames=null,rng=null,trial_flags=null):
	var a=db.d.skills[i]
	var b=db.d.skills[j]
	var first=a.priority>b.priority if a.priority!=b.priority else speed(db,u)>speed(db,v) or (speed(db,u)==speed(db,v) and (rng.randi() if rng else randi())%2==0)
	var logs=[]
	for player in [first,not first]:
		if u.hp<=0 or v.hp<=0:break
		var hp=v.hp if player else u.hp
		var line=action(db,u,v,i,safe,rng) if player else action(db,v,u,j,false,rng)
		if trial_flags!=null:
			if player and a.effect in ["裂","离"] and v.hp<hp:trial_flags.cracked=true
			if u.barrier:trial_flags.guarded=true
		logs.append(("我方 " if player else "敌方 ")+line)
		record(frames,player,db.d.skills[i if player else j].element,hp,line,u,v)
	return "    /    ".join(logs)

static func begin(g,id,lv,boss=false):
	var db=g.db
	var v=db.create(id,lv,0)
	g.enemy=v
	g.picker=""
	g.inspect_turn=false
	g.flee_confirm=false
	g.restraint=true
	v.boss=boss
	g.remedy=0
	g.subject=g.active
	if (g.realm.trainer<0 or g.realm.round_index==0) and not g.tower.wave:
		g.used_items.clear()
		g.records.battles+=1
	g.records.observe(g,v)
	if boss and id in db.guardians:
		v.moves=db.guardians[id].roster.duplicate()
		v.energy=db.guardians[id].energy
	elif boss and id in db.trials:
		v.moves=db.trials[id].roster.duplicate()
		v.energy=db.trials[id].energy
	else:v.moves=db.suggested(v)
	v.hp=db.stat(v,0)
	var climate=g.realm.local_weather(g)
	g.climate=climate
	g.stage=g.realm.scene_key(g)
	v.sky=climate
	for u in g.party():
		if g.tower.wave or (g.realm.trainer>=0 and g.realm.round_index>0):break
		db.reset(u)
		u.sky=climate
		if u.uid==g.lead().uid and not g.tower.fight and g.zone in g.story.bells:u.energy=mini(db.rules.energy_max,u.energy+db.field.resonance)
	g.mode="battle"
	g.choice=0
	g.turn=1
	g.moving=false
	g.note=db.title(v)+" 出现了！"
	if g.tower.fight:g.tower.start_wave(g)
	g.audio.cue(g,"swirl")

static func can_catch(g):
	return g.realm.trainer<0 and not g.enemy.boss and g.tower.fight!="guard"

static func safe_action(g,m):
	return can_catch(g) and (g.restraint or m.effect=="留")

static func ball_active(g,id,hp=-1,turn=-1):
	if hp<0:hp=g.enemy.hp
	if turn<0:turn=g.turn
	if not g.db.ball_by_id.has(id):return false
	match g.db.ball_by_id[id].condition:
		"始终":return true
		"夜晚":return g.realm.night()
		"白昼":return not g.realm.night()
		"迅捷":return speed(g.db,g.enemy)>speed(g.db,g.lead())
		"双属":
			var target=g.db.d.spirits[g.enemy.id]
			if target.secondary=="-":return false
			var party=g.party()
			for u in party:
				if target.primary not in g.db.types(u.id):continue
				for v in party:
					if u.uid!=v.uid and target.secondary in g.db.types(v.id):return true
			return false
		"满能":return g.enemy.energy==g.db.rules.energy_max
		"草木":return "草" in g.db.types(g.enemy.id)
		"暗影":return "影" in g.db.types(g.enemy.id)
		"火岩":
			var types=g.db.types(g.enemy.id)
			return "火" in types or "岩" in types
		"冰星":
			var types=g.db.types(g.enemy.id)
			return "冰" in types or "星" in types
		"印记":return g.enemy.mark!=""
		"成年":return g.db.evolved(g.enemy)
		"水栖":return "水" in g.db.types(g.enemy.id)
		"同属":
			var ally=g.db.d.spirits[g.lead().id]
			var other=g.db.d.spirits[g.enemy.id]
			return ally.primary in [other.primary,other.secondary] or (ally.secondary!="-" and ally.secondary in [other.primary,other.secondary])
		"雨","雪","风","雾":return g.enemy.sky==g.db.ball_by_id[id].condition
		"缠斗":return turn>=g.db.tech.late_round
		"低血":return hp*100<=g.db.stat(g.enemy,0)*g.db.tech.low_hp
		"新种":return g.db.number(g.enemy) not in g.records.bonded
		"首轮":return turn==1
		"异常":return g.enemy.state!=""
	return false

static func chance(g,id,hp=-1,turn=-1):
	var cfg=g.db.d.campaign[0]
	var v=g.enemy
	if not can_catch(g) or not g.db.ball_by_id.has(id):return 0
	if hp<0:hp=v.hp
	if hp<=0:return 0
	var rate=cfg.base+roundi(cfg.weak*(1.0-float(hp)/g.db.stat(v,0)))
	if not v.state.is_empty():rate+=cfg.status
	if g.db.rare(v.id) or v.id in g.db.watchers:rate-=cfg.rare
	if ball_active(g,id,hp,turn):rate+=g.db.d.items[id].value
	return clampi(rate,g.db.math.min_catch,cfg.ceiling)

# Compare only owned balls. Tie break by the lower shop price so a
# special ball is never recommended when a standard bell works as well.
static func best_ball(g,hp=-1,turn=-1):
	if not can_catch(g):return -1
	var best=-1
	var rate=0
	for id in g.db.balls:
		if not g.bag[id]:continue
		var value=chance(g,id,hp,turn)
		if value>rate or (value==rate and best>=0 and g.db.d.items[id].price<g.db.d.items[best].price):
			best=id
			rate=value
	return best

static func bell(g):
	for id in g.db.balls:
		if g.bag[id]>0:return id
	return -1

static func counter(g,u,frames=null):
	var mid=ai(g.db,g.enemy,u)
	var hp=u.hp
	var line=action(g.db,g.enemy,u,mid)
	record(frames,false,g.db.d.skills[mid].element,hp,line,u,g.enemy)
	return line

static func act(g,frames=[],cleanse=false):
	var u=g.lead()
	var v=g.enemy
	var db=g.db
	var c=g.choice
	var flags=null
	if v.boss and v.id in db.trials:
		flags={"guarded":u.barrier,"swapped":false,"cracked":false,"marked":v.mark!=""}
	if cleanse or c==5:
		var id=1 if cleanse else g.remedy
		var index=g.active if cleanse else g.subject
		var issue=g.Inventory.remedy(g,id,index)
		if issue:g.note=issue;return
		if flags!=null:flags.guarded=u.barrier
		var item=db.d.items[id]
		var target="全队" if item.effect=="全队回复" else db.title(g.units[index])
		var line=target+" · "+item.name
		if not cleanse and frames!=null:frames.append([true,"补",0,line,u.duplicate(true),v.duplicate(true)])
		g.note=line+"   /   敌方 "+counter(g,u,frames)
	elif c==7:
		for partner in g.party():db.reset(partner)
		if g.tower.fight:g.tower.finish(g,false);return
		g.leave("已离开战斗")
		return
	elif c==6:
		if g.realm.trainer>=0 or g.tower.fight=="guard":
			g.note="不能收服训练师的伙伴"
			return
		if v.boss:
			g.note="击败神兽后自动结缘" if db.legendary(v.id) else "守护者不能被收服"
			return
		var item=g.ball
		if item not in db.balls or not g.bag[item]:
			g.note="库存不足"
			return
		g.Inventory.spend(g,item,1)
		u.participated=true
		if randi_range(1,100)<=chance(g,item):
			frames.append([true,"捕",item,db.d.items[item].name+" · 收服 "+db.title(v)])
			g.reward(true)
			return
		frames.append([true,"逃",item,db.title(v)+" 挣脱了"+db.d.items[item].name])
		g.note="挣脱了！   /   敌方 "+counter(g,u,frames)
	elif c>=0 and c<4:
		var mid=u.moves[c]
		if db.d.skills[mid].cost>u.energy:
			g.note="能量不足，使用零消耗招式回能。"
			return
		g.note=duel(db,u,v,mid,ai(db,v,u),safe_action(g,db.d.skills[mid]),frames,null,flags)
	elif c==4:
		if g.replacement<0 or g.replacement>=g.party().size() or g.replacement==g.active or not g.units[g.replacement].hp:
			g.note="暂无可替换伙伴"
			return
		var pass_guard=u.pass_guard
		if pass_guard:u.participated=true
		u.pass_guard=false
		g.active=g.replacement
		u=g.lead()
		u.fresh=true
		if pass_guard:u.barrier=true
		if flags!=null:
			flags.swapped=true
			flags.guarded=u.barrier
		if g.cast_pair.size():g.cast_pair[0]=u.duplicate(true)
		g.note=db.title(u)+("接盾出战" if pass_guard else "出战")+"   /   敌方 "+counter(g,u,frames)
	else:return
	u.participated=true
	if flags!=null and v.hp>0:
		var trigger=Trial.resolve(g,u,v,flags)
		if trigger:
			g.note=trigger
			if frames!=null:frames.append([false,"誓",0,trigger,u.duplicate(true),v.duplicate(true)])
	g.turn+=1
	g.delay=0.32
	if v.hp<=0:g.reward(false)
	elif u.hp<=0:
		if g.party().any(func(p):return p.hp>0):g.select_battle("替补")
		else:rescue(g)

static func rescue(g):
	if g.tower.fight:g.tower.finish(g,false);return
	var remote=g.zone>=g.db.mail.origin
	var cell=g.post.arrive(g,g.zone,"H") if remote else Vector2i(-1,-1)
	g.realm.room=0
	g.steps=0
	g.heal()
	g.guide.stop()
	if cell.x>=0 and not g.blocked(cell):
		g.pos=cell
		g.face=g.guide.point(g,g.zone,"H")-cell
		g.leave("全队已在"+g.guide.place(g,g.zone)+"营地恢复。按 Q 调整阵容，V 继续任务。")
	else:
		g.zone=0
		g.pos=Vector2i(10,9)
		g.leave("全队倒下，已由铃医师救回村庄。")
