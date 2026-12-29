extends "res://tests/harness.gd"
const C=preload("res://systems/combat.gd")
const Match=preload("res://systems/league_match.gd")
const Rules=preload("res://systems/league_rules.gd")
var db
var trials=0

func moves():
	var a=db.create(557,19,10)
	var b=db.create(620,50,11)
	var kinds={}
	var normal=db.rules.critical
	db.rules.critical=0
	for mid in range(288,312):
		var m=db.d.skills[mid]
		assert(m.chance==100 and m.accuracy==100)
		kinds[m.effect]=kinds.get(m.effect,0)+1
		for flag in [false,true]:
			db.reset(a)
			db.reset(b)
			a.hp=4
			a.energy=m.cost
			b.hp=db.stat(b,0)
			var usual=C.damage(db,a,b,m)
			match m.effect:
				"织":
					if flag:b.mark="火" if m.element!="火" else "草"
				"绊":
					if flag:b.buff="强";b.duration=2
					assert(C.bonus(db,a,b,m)==(db.threads.unravel if flag else 100))
				"润":
					if flag:
						for climate in db.d.climates:
							if m.element in climate.element:a.sky=climate.condition
						assert(a.sky)
				"篷":a.fresh=flag
			var amount=C.damage(db,a,b,m)
			if flag and m.effect in ["织","绊"]:assert(amount>usual)
			var old=b.hp
			var text=C.strike(db,a,b,m)
			assert(text and old-b.hp==amount and not a.fresh)
			match m.effect:
				"织":
					assert(b.mark==("" if flag else m.element))
					assert(a.energy==(db.threads.link_return if flag else 0))
				"绊":assert(not b.buff and not b.duration)
				"润":assert(a.hp==4+(ceili(db.stat(a,0)*db.threads.drizzle/100.0) if flag else 0))
				"篷":
					assert(a.barrier==flag)
					a.energy=m.cost
					a.barrier=false
					C.strike(db,a,b,m)
					assert(not a.barrier)
			trials+=1
	assert(kinds=={"织":6,"绊":6,"润":6,"篷":6})
	db.rules.critical=normal

func gear():
	var a=db.create(571,34,1)
	var b=db.create(620,50,2)
	var zero=db.d.skills[0]
	var strong=db.d.skills[301]
	var status=db.d.skills[127]
	assert(not zero.cost and status.effect=="弱")
	a.gear=192
	a.energy=db.rules.energy_max
	C.strike(db,a,b,zero)
	assert(not a.has("spent"))
	a.energy=0
	var miss=zero.duplicate()
	miss.accuracy=0
	C.strike(db,a,b,miss)
	assert(not a.has("spent"))
	a.energy=0
	b.hp=db.stat(b,0)
	assert("引梭扣" in C.strike(db,a,b,zero))
	assert(a.spent and a.energy==db.math.hit_energy+db.bindings[192].power)
	a.energy=0
	C.strike(db,a,b,zero)
	assert(a.energy==db.math.hit_energy)
	a.participated=true
	db.reset(a,true)
	assert(a.spent and a.participated)
	db.reset(a)
	assert(not a.has("spent") and not a.has("participated"))
	b.gear=193
	b.hp=db.stat(b,0)
	C.strike(db,a,b,zero)
	assert(not b.barrier and not b.has("spent"))
	b.hp=db.stat(b,0)*db.bindings[193].threshold/100
	C.strike(db,a,b,zero)
	assert(b.hp>0 and b.barrier and b.spent)
	C.strike(db,a,b,zero)
	assert(not b.barrier)
	db.reset(b)
	b.hp=1
	C.strike(db,a,b,zero)
	assert(not b.hp and not b.barrier and not b.has("spent"))
	a.gear=194
	db.reset(a)
	a.energy=db.rules.energy_max
	a.hp=db.stat(a,0)
	b.gear=-1
	b.hp=db.stat(b,0)
	C.strike(db,a,b,strong)
	assert(not a.has("spent"))
	a.hp=5
	C.strike(db,a,b,zero)
	assert(a.hp==5 and not a.has("spent"))
	C.strike(db,a,b,strong)
	var result=5+ceili(db.stat(a,0)*db.bindings[194].power/100.0)
	assert(a.spent and a.hp==result)
	a.energy=strong.cost
	C.strike(db,a,b,strong)
	assert(a.hp==result)
	db.reset(b)
	b.gear=195
	b.hp=db.stat(b,0)
	C.strike(db,a,b,status)
	assert(b.spent and not b.state and not b.left)
	C.strike(db,a,b,status)
	assert(b.state=="弱" and b.left>0)
	db.reset(b)
	var row=db.d.trials.filter(func(q):return q.effect in C.Trial.CONDITIONS and q.element not in db.types(b.id))[0]
	C.Trial.pulse(db,b,a,row,true)
	assert(not b.has("spent"))
	C.Trial.pulse(db,b,a,row,false)
	assert(b.spent and not b.state)
	C.Trial.pulse(db,b,a,row,false)
	assert(b.state==row.effect)

func arena():
	var rules=Rules.new(db)
	rules.size=3
	for mode in 3:
		rules.format=mode
		for v in db.d.slopes:
			for i in 8:
				var id=rules.form_for(v.family+i)
				var entry=rules.recommend(id)
				assert(rules.allowed(id) and rules.legal(entry))
				entry.gear=-1
				var base=rules.fighter(entry,1)
				for item in db.bindings:
					entry.gear=item
					assert(rules.legal(entry) and not "{" in db.bindings[item].text)
					var signed=rules.fighter(entry,2)
					assert(db.passive(signed).trigger==db.bindings[item].trigger)
					for n in 6:
						var boost=db.d.items[item].value if Rules.FIELDS[n] in db.gear[item] else 0
						assert(db.stat(signed,n)-db.stat(base,n)==boost)
		var team=[]
		for family in [557,574,620]:
			var entry=rules.recommend(rules.form_for(family))
			entry.gear=192+team.size()
			team.append(entry)
		var other=team.duplicate(true)
		other[0].gear=195
		var rosters=[team,other]
		var games=[Match.new(rules),Match.new(rules)]
		for fight in games:assert(fight.start(rosters))
		for i in games[0].limit*2:
			var pair=[games[0].computer(0,2),games[0].computer(1,2)]
			var roll=1000+mode*100+i
			for fight in games:assert(fight.resolve(pair,roll))
			assert(games[0].teams==games[1].teams and games[0].winner==games[1].winner)
			if games[0].winner>=0:break
		assert(games[0].winner>=0)

func remedies():
	for row in db.d.remedies:g.bag[row.item]=4
	g.units.append(db.create(560,27,g.next_uid))
	g.next_uid+=1
	g.encounter(601,20)
	var v=g.units[1]
	v.hp=0
	v.gear=194
	v.spent=true
	v.participated=true
	var sky=v.sky
	assert(not g.Inventory.remedy(g,199,1))
	assert(v.hp==ceili(db.stat(v,0)*db.d.items[199].value/100.0) and v.energy==db.rules.start+1)
	assert(v.participated and v.spent and v.sky==sky)
	v.hp=0
	assert(not g.Inventory.remedy(g,27,1))
	v.hp=0
	assert("类补给" in g.Inventory.remedy(g,50,1) and g.bag[50]==4 and not v.hp)
	v.hp=1
	v.energy=0
	assert(not g.Inventory.remedy(g,162,1) and v.barrier and v.energy==1)
	v.barrier=false
	assert(not g.Inventory.remedy(g,53,1) and v.barrier)
	v.barrier=false
	assert(g.Inventory.target(g,162)<0 and g.Inventory.target(g,53)<0)
	for item in [9,52]:
		v.hp=1
		assert(not g.Inventory.remedy(g,item,1))
	v.hp=1
	assert(g.Inventory.target(g,171)<0 and g.bag[171]==4)
	v.state="麻"
	assert(not g.Inventory.remedy(g,198,1))
	assert(not v.state and v.hp==mini(db.stat(v,0),1+db.d.items[198].value))
	g.encounter(620,35)
	assert(not v.has("spent") and g.used_items.is_empty())

func balls():
	var a=db.create(620,1,10)
	var b=db.create(620,1,11)
	g.units=[a]
	g.active=0
	g.enemy=db.create(620,35,0)
	assert(C.ball_active(g,196) and not C.ball_active(g,197))
	var chance=C.chance(g,197)
	g.units.append(b)
	assert(C.ball_active(g,197) and C.chance(g,197)>chance)
	g.enemy.boss=true
	assert(not C.chance(g,196) and not C.chance(g,197))
	g.enemy.boss=false
	for f in db.dex:
		g.enemy=db.create(f.family,50 if f.advanced else 1,0)
		var s=db.d.spirits[f.family]
		var first=s.primary in db.types(a.id)
		var second=s.secondary in db.types(b.id)
		assert(C.ball_active(g,197)==(first and second and s.secondary!="-"))
		assert(C.ball_active(g,196)==(C.speed(db,g.enemy)>C.speed(db,a)))
		assert(not C.chance(g,197,0) and not C.chance(g,196,0))
	for i in range(102,122):
		var recipe=db.d.recipes[i]
		var ingredients=recipe.cost_a*db.d.items[recipe.first].sell+recipe.cost_b*db.d.items[recipe.second].sell
		assert(recipe.item==i+90 and db.d.items[recipe.item].sell*recipe.amount<=recipe.fee+ingredients)
	for i in range(200,212):
		var move=db.d.items[i].value
		assert(db.books[move]==i)
		for s in db.d.spirits:assert(db.book_ok(s,move)==(db.d.skills[move].element in [s.primary,s.secondary]))

func go():
	seed(1210557)
	boot()
	key(KEY_ENTER)
	clear_text()
	db=g.db
	moves()
	gear()
	arena()
	remedies()
	balls()
	g.free()
	await create_timer(0.1).timeout
	print("PASS WEAVE GEAR ",trials," conditions, 4 once-per-match effects, 3 shared supply limits, 768 PvP builds, 2420 ball checks, 20 recipes, 7452 book affinities")
	quit()
