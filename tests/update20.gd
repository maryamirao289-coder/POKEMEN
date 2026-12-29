extends "res://tests/harness.gd"
const C=preload("res://systems/combat.gd")
const Rules=preload("res://systems/league_rules.gd")
const Match=preload("res://systems/league_match.gd")

func moves():
	var db=g.db
	var rng=RandomNumberGenerator.new()
	rng.seed=7412332
	var crit=db.rules.critical
	db.rules.critical=0
	var slow=db.create(437,42,101)
	var quick=db.create(450,50,102)
	var observed={}
	for id in range(264,288):
		var m=db.d.skills[id]
		assert(m.accuracy==100 and m.chance==100)
		var a=slow
		var b=quick
		db.reset(a)
		db.reset(b)
		assert(C.speed(db,a)<C.speed(db,b))
		a.hp=8
		b.hp=db.stat(b,0)
		a.energy=m.cost+1
		assert(C.bonus(db,a,b,m)==100)
		var normal=C.damage(db,a,b,m)
		match m.effect:
			"拍":
				a.energy=m.cost
				assert(C.bonus(db,a,b,m)==db.tech.exact_power)
			"振":
				a.buff="速"
				a.duration=2
				assert(C.bonus(db,a,b,m)==db.tech.boosted_power)
			"合":
				b.mark=m.element
				C.strike(db,a,b,m,false,null,rng)
				assert(not a.barrier and b.mark==m.element)
				b.hp=db.stat(b,0)
				b.mark="光" if m.element!="光" else "风"
				a.energy=m.cost
			"休":
				b.hp=3
				b.energy=m.cost
				C.strike(db,b,a,m,false,null,rng)
				assert(b.hp==3)
				a.hp=8
				b.hp=db.stat(b,0)
			_:assert(false)
		var damage=C.damage(db,a,b,m)
		if m.effect!="休":assert(damage>normal,m.name)
		C.strike(db,a,b,m,false,null,rng)
		assert(db.stat(b,0)-b.hp==mini(damage,db.stat(b,0)))
		if m.effect=="拍":assert(not a.energy)
		if m.effect=="合":assert(a.barrier and not b.mark)
		if m.effect=="休":assert(a.hp==8+ceili(db.stat(a,0)*db.tech.sustain_hp/100.0))
		observed[m.effect]=observed.get(m.effect,0)+1
	assert(observed.size()==4)
	for times in observed.values():assert(times==6)
	db.rules.critical=crit

func teams():
	var db=g.db
	var rules=Rules.new(db)
	for f in db.dex:
		var base=rules.recommend(f.id)
		var values=rules.fighter(base,1).league_stats
		for style in db.d.styles:
			base.style=style.id
			assert(rules.legal(base))
			var signed=rules.fighter(base,2)
			for i in 6:
				var change=style.points*(int(i==style.plus)-int(i==style.minus))
				assert(values[i]+change==db.stat(signed,i) and db.stat(signed,i)>0)
		base.style=db.d.styles.size()
		assert(not rules.legal(base))
	for id in range(164,168):
		for format in 3:
			rules.format=format
			var entry=rules.recommend(rules.form_for(426))
			entry.gear=-1
			var baseline=rules.fighter(entry,1)
			entry.gear=id
			var u=rules.fighter(entry,2)
			for i in 6:
				var boost=db.d.items[id].value if Rules.FIELDS[i] in db.gear[id] else 0
				assert(db.stat(u,i)-db.stat(baseline,i)==boost)

func signals():
	var db=g.db
	var rules=Rules.new(db)
	rules.size=3
	var rosters=[rules.create_team(12),rules.create_team(13)]
	var fight=Match.new(rules)
	for bell in range(1,4):
		assert(fight.start(rosters))
		var u=fight.front(0)
		var move=0
		if bell==1:
			move=u.moves.find_custom(func(id):return db.d.skills[id].cost>0)
			assert(move>=0)
			u.energy=db.d.skills[u.moves[move]].cost-1
			assert(not fight.legal(0,move))
		elif bell==2:
			move=u.moves.find_custom(func(id):return not db.d.skills[id].cost)
			assert(move>=0 and not fight.legal(0,20+move))
			u.state="眠"
			u.left=2
		else:
			move=Match.SWITCH+1
			assert(not fight.legal(0,30))
			fight.teams[0][1].barrier=true
			assert(not fight.legal(0,30+move))
			fight.teams[0][1].barrier=false
		var order=bell*Match.RING+move
		assert(fight.legal(0,order) and not fight.resolve([order,99],1212))
		assert(fight.charges==[1,1] and not fight.turn)
		assert(fight.resolve([order,Match.SWITCH+1],1212))
		assert(fight.charges==[0,1] and not fight.legal(0,order))
		if bell==1:assert(u.energy==0)
		elif bell==2:assert(not u.state and not u.left)
		else:assert(fight.front(0).barrier and fight.active[0]==1)
		for next in range(10,40):assert(not fight.legal(0,next))
	assert(fight.start(rosters))
	fight.front(1).hp=0
	assert(fight.replace() and not fight.legal(1,35))
	assert(fight.resolve([Match.WAIT,5],125) and fight.charges==[1,1] and not fight.turn)

func supplies():
	var db=g.db
	for id in range(80,102):
		var row=db.d.recipes[id]
		var materials=row.cost_a*db.d.items[row.first].sell+row.cost_b*db.d.items[row.second].sell
		assert(db.d.items[row.item].sell*row.amount<=row.fee+materials)
		assert(row.item==id+82 and (row.item in db.restricted)==bool(row.exclusive))
	for id in range(172,184):
		var mid=db.d.items[id].value
		assert(db.books[mid]==id)
		for s in db.d.spirits:assert(db.book_ok(s,mid)==(db.d.skills[mid].element in [s.primary,s.secondary]))
	for id in range(162,172):g.bag[id]=4
	g.units.append(db.create(431,22,g.next_uid))
	g.next_uid+=1
	var reserve=g.units[1]
	reserve.hp=0
	reserve.state="眠"
	var full=g.lead().hp
	assert(not g.Inventory.apply(g,162,0))
	assert(g.Inventory.apply(g,163,0) and g.lead().hp==full)
	assert(reserve.hp==ceili(db.stat(reserve,0)*0.8) and not reserve.state)
	assert(not g.Inventory.apply(g,163,0) and g.bag[163]==3)
	g.encounter(427,11)
	reserve.hp=4
	assert(not g.Inventory.apply(g,163,1))
	assert(g.Inventory.apply(g,162,1) and reserve.barrier)
	assert(not g.Inventory.apply(g,162,1) and g.bag[162]==3)
	reserve.state="眠"
	reserve.left=1
	assert(g.Inventory.apply(g,170,1) and not reserve.state)
	g.lead().hp=1
	assert(g.Inventory.apply(g,171,0) and g.lead().hp==full)
	for f in db.dex:
		g.enemy=db.create(f.family,50 if f.advanced else 1,5050)
		var types=db.types(f.family)
		assert(C.ball_active(g,168)==("冰" in types or "星" in types))
		assert(not C.ball_active(g,169))
		var rate=C.chance(g,169)
		g.enemy.mark="草"
		assert(C.ball_active(g,169) and C.chance(g,169)>rate)
		assert(C.chance(g,169,0)==0)
		g.enemy.boss=true
		assert(C.chance(g,169)==0 and C.chance(g,168)==0)

func advice(db):
	var rules=Rules.new(db)
	var guide=preload("res://systems/league_advice.gd")
	var valid=[0,0,0,0]
	var checked=0
	for format in 3:
		rules.format=format
		for form in db.dex:
			if not rules.allowed(form.id):continue
			var member=rules.recommend(form.id)
			for style in db.d.styles:
				member.style=style.id
				var before=member.duplicate(true)
				var plans=guide.plans(rules,member)
				assert(plans.size()==guide.TITLES.size() and before==member)
				checked+=1
				var coverage=guide.attack_types(db,plans[0].moves)
				for i in plans.size():
					var idea=plans[i]
					if not idea.moves:
						assert(i in [1,3] and idea.tip)
						continue
					var candidate=member.duplicate(true)
					candidate.moves=idea.moves
					assert(not is_same(candidate.moves,member.moves) and rules.legal(candidate))
					assert(coverage.all(func(e):return e in guide.attack_types(db,idea.moves)))
					assert(idea.highlight.all(func(id):return id in idea.moves))
					valid[i]+=1
					if not i:continue
					var key=db.d.skills[idea.highlight[0]]
					assert(key.cost<=rules.cfg.energy)
					if i==1:assert(key.power and key.priority>0)
					if i==2:assert(key.effect in guide.STATUS and key.chance)
					if i==3:
						var follow=db.d.skills[idea.highlight[1]]
						assert(key.effect in ["印","织"] and follow.element not in [key.element,"无"] and follow.power)
						assert(key.cost+follow.cost<=rules.cfg.energy+db.d.cadence[0].energy)
	assert(valid[0]==checked and valid[2]==checked and valid[1]>0 and valid[3]>0)
	print("PASS ADVICE ",checked," legal entries, available plans ",valid)
	return checked

func go():
	seed(771054)
	boot()
	key(KEY_ENTER)
	clear_text()
	g.ui.effects=false
	moves()
	teams()
	var checked=advice(g.db)
	signals()
	supplies()
	print("PASS UPDATE20 24 techniques, ",checked," training plans, 3 signals, 22 recipes, 4 gear sets, 4 supplies, ",g.db.d.spirits.size()*12," book checks and ",g.db.dex.size()*2," ball checks")
	g.free()
	quit()
