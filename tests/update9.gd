extends "res://tests/harness.gd"
const C=preload("res://systems/combat.gd")
const Rules=preload("res://systems/league_rules.gd")

func techniques():
	var db=g.db
	var crit=db.rules.critical
	db.rules.critical=0
	var a=db.create(337,28,1001)
	var b=db.create(405,50,1002)
	var rng=RandomNumberGenerator.new()
	rng.seed=55782
	for id in range(240,264):
		var m=db.d.skills[id]
		assert(m.accuracy==100 and m.chance==100)
		db.reset(a)
		db.reset(b)
		var full=db.stat(a,0)
		a.hp=5
		b.hp=db.stat(b,0)
		a.energy=db.rules.energy_max
		b.fresh=false
		assert(C.bonus(db,a,b,m)==100)
		var normal=C.damage(db,a,b,m)
		match m.effect:
			"拦":
				b.fresh=true
				assert(C.bonus(db,a,b,m)==db.tech.intercept and C.damage(db,a,b,m)>normal)
				C.action(db,b,a,b.moves[0],false,rng)
				assert(not b.fresh and C.bonus(db,a,b,m)==100)
			"砺":
				a.barrier=true
				assert(C.bonus(db,a,b,m)==db.tech.tempered)
				var damage=C.damage(db,a,b,m)
				var hp=b.hp
				C.action(db,a,b,id,false,rng)
				assert(damage>normal and hp-b.hp==damage and a.barrier)
			"映":
				b.buff="速"
				b.duration=2
				a.buff="强"
				a.duration=1
				C.action(db,a,b,id,false,rng)
				assert(a.buff=="速" and a.duration==2 and not b.buff and not b.duration)
				C.action(db,a,b,-1,false,rng)
				assert(a.duration==1)
			"引":
				b.mark=m.element
				C.action(db,a,b,id,false,rng)
				assert(a.hp==5 and b.mark==m.element)
				b.mark="水" if m.element!="水" else "草"
				var hp=b.hp
				C.action(db,a,b,id,false,rng)
				assert(a.hp==5+ceili(full*db.tech.link_heal/100.0) and b.mark=="" and hp-b.hp>normal)
			_:assert(false)
	db.rules.critical=crit

func gear():
	var db=g.db
	var rules=Rules.new(db)
	var entry=rules.recommend(db.form_start[406])
	for format in 3:
		rules.format=format
		entry.gear=-1
		var baseline=rules.fighter(entry,1)
		for item in range(140,144):
			entry.gear=item
			var u=rules.fighter(entry,1)
			for i in 6:
				var boost=db.d.items[item].value if rules.FIELDS[i] in db.gear[item] else 0
				assert(db.stat(u,i)-db.stat(baseline,i)==boost)
	for id in range(60,80):
		var row=db.d.recipes[id]
		var materials=row.cost_a*db.d.items[row.first].sell+row.cost_b*db.d.items[row.second].sell
		assert(db.d.items[row.item].sell*row.amount<=row.fee+materials)
		assert(row.item==id+76 and (row.item in db.restricted)==bool(row.exclusive))
	for i in range(144,156):
		var m=db.d.items[i].value
		assert(db.books[m]==i)
		for f in db.d.spirits:
			assert(db.book_ok(f,m)==(db.d.skills[m].element in [f.primary,f.secondary]))

func capture():
	var db=g.db
	g.encounter(337,20)
	for f in db.dex:
		var family=db.d.spirits[f.family]
		g.enemy.id=f.family
		g.enemy.lv=50 if f.advanced else 1
		g.enemy.hp=db.stat(g.enemy,0)
		var types=[family.primary,family.secondary]
		var effects=["草" in types,"影" in types,"火" in types or "岩" in types,f.advanced]
		for j in 4:
			var ball=136+j
			assert(C.ball_active(g,ball)==effects[j])
			assert(C.chance(g,ball,0)==0)
			var base=db.d.campaign[0].base
			if db.rare(f.family) or f.family in db.watchers:base-=db.d.campaign[0].rare
			assert(C.chance(g,ball)==clampi(base+int(effects[j])*db.d.items[ball].value,db.math.min_catch,db.d.campaign[0].ceiling))
	g.enemy=db.create(343,50,0)
	for ball in db.balls:g.bag[ball]=3
	key(KEY_B)
	for i in 3:
		var point=g.Layout.PICK_NEXT.get_center()
		click(point.x,point.y)
	assert(g.cursor==18 and g.picker=="收服")
	key(KEY_7)
	assert(g.picker=="收服" and g.cursor==18 and g.bag[138]==3)
	key(KEY_KP_2)
	assert(g.bag[139]==2 and g.picker=="")

func go():
	seed(5291)
	boot()
	key(KEY_ENTER)
	clear_text()
	g.ui.effects=false
	techniques()
	gear()
	capture()
	print("PASS UPDATE9 24 moves / ",g.db.dex.size()*4," form-ball pairs / ",g.db.d.spirits.size()*12," book checks / 20 recipe costs / 4 gear sets in 3 leagues / page 4")
	g.free()
	quit()
