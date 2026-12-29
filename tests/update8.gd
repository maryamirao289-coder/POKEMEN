extends "res://tests/river.gd"
const C=preload("res://systems/combat.gd")

func tap(rect):
	var p=rect.get_center()
	click(p.x,p.y)

func moves_and_gear():
	var db=g.db
	var crit=db.rules.critical
	db.rules.critical=0
	var a=db.create(273,32,1001)
	var b=db.create(336,46,1002)
	for id in range(216,240):
		var m=db.d.skills[id].duplicate()
		m.accuracy=100
		db.reset(a)
		db.reset(b)
		var max_a=db.stat(a,0)
		var max_b=db.stat(b,0)
		a.energy=db.rules.energy_max
		b.energy=db.rules.energy_max
		a.hp=max_a
		b.hp=max_b
		assert(C.bonus(db,a,b,m)==100)
		var normal=C.damage(db,a,b,m)
		match m.effect:
			"溯":
				a.hp-=1
				assert(C.bonus(db,a,b,m)==db.tech.upstream_power)
				assert(C.damage(db,a,b,m)>normal)
				b.hp=max_b/2
				assert(C.bonus(db,a,b,m)==100)
			"截":
				a.energy-=1
				assert(C.bonus(db,a,b,m)==db.tech.cut_power)
				var expected=C.damage(db,a,b,m)
				C.strike(db,a,b,m)
				assert(max_b-b.hp==expected and expected>normal)
			"沐":
				a.hp=5
				C.strike(db,a,b,m)
				assert(a.hp==5)
				a.state="毒"
				a.left=2
				C.strike(db,a,b,m)
				assert(not a.state and not a.left and a.hp==5+ceili(max_a*db.tech.clean_hp/100.0))
			"洄":
				b.mark=m.element
				C.strike(db,a,b,m)
				assert(b.mark==m.element and a.energy==db.rules.energy_max-m.cost)
				b.mark="草" if m.element!="草" else "水"
				a.energy=m.cost
				b.hp=max_b
				C.strike(db,a,b,m)
				assert(not b.mark and a.energy==db.tech.echo_energy and max_b-b.hp>normal)
			_:assert(false)
	db.rules.critical=crit
	for item in range(112,116):
		var stats=0
		for stat in 6:
			a.gear=-1
			var base=db.stat(a,stat)
			a.gear=item
			var change=db.stat(a,stat)-base
			if change:
				assert(change==db.d.items[item].value and stat)
				stats+=1
		assert(stats==3)

func balls():
	g.units[0]=g.db.create(336,43,g.units[0].uid)
	g.encounter(273,20)
	g.realm.minutes=510
	assert(C.ball_active(g,108) and C.ball_active(g,109) and C.ball_active(g,111))
	assert(not C.ball_active(g,110))
	var empty=C.chance(g,110)
	g.enemy.energy=g.db.rules.energy_max
	assert(C.ball_active(g,110) and C.chance(g,110)>empty)
	assert(C.chance(g,110,0)==0)
	g.realm.minutes=1200
	assert(not C.ball_active(g,108))
	g.encounter(276,21)
	assert(not C.ball_active(g,109) and not C.ball_active(g,111))
	for id in g.db.balls:g.bag[id]=2
	key(KEY_B)
	key(KEY_RIGHT)
	key(KEY_RIGHT)
	assert(g.cursor==12 and g.db.balls.size()==24)
	key(KEY_4)
	assert(g.bag[111]==1 and g.picker=="")
	g._process(2.5)
	if g.mode=="battle":
		g.choice=7
		key(KEY_ENTER)
	clear_text()

func recipes():
	var db=g.db
	for id in range(40,60):
		var row=db.d.recipes[id]
		var materials=row.cost_a*db.d.items[row.first].sell+row.cost_b*db.d.items[row.second].sell
		assert(db.d.items[row.item].sell*row.amount<=row.fee+materials,str(row))
		g.coins+=row.fee
		g.bag[row.first]=row.cost_a
		g.bag[row.second]=row.cost_b
		var before=g.bag[row.item]
		assert(not g.work.reason(g,row))
		assert("制成" in g.work.make(g,id))
		assert(g.bag[row.item]==before+row.amount and g.bag[row.first]==0 and g.bag[row.second]==0)

func ledger():
	var db=g.db
	g.badges=0
	key(KEY_G)
	tap(g.Layout.ATLAS_RIVER)
	click(288,18)
	assert(g.mode=="journal" and g.choice==g.guide.RIVER_LOG)
	key(KEY_1)
	assert(g.mode=="journal" and "徽章" in g.note)
	g.badges=2
	g.units.clear()
	for id in [154,149,195,173,174,148]:
		var u=db.create(id,50,g.next_uid)
		g.next_uid+=1
		u.moves=db.suggested(u)
		g.units.append(u)
	g.heal()
	# Select a night pool on the far side of both forks without preopening
	# any locks. The route has to re-evaluate every prerequisite.
	tap(g.Layout.river_row(7))
	tap(g.Layout.fishing_record(1))
	assert(g.guide.follow_id==g.guide.WATER_ROUTE and g.guide.destination[0]==30)
	key(KEY_ESCAPE)
	assert(not g.ui.busy and not g.guide.water_goal)
	g.guide.open_river_log(g)
	tap(g.Layout.river_row(7))
	tap(g.Layout.fishing_record(1))
	follow()
	assert(g.zone==37 and g.river.opened==255 and g.river.fishing[7]==2,context())
	for row in db.d.fisheries:
		for phase in 2:
			if g.river.fishing[row.id]&(1<<phase):continue
			key(KEY_L)
			assert(g.mode=="journal" and g.choice==g.guide.RIVER_LOG)
			tap(g.Layout.river_row(row.id))
			if phase:key(KEY_2)
			else:tap(g.Layout.fishing_record(0))
			follow()
			assert(g.zone==row.zone and g.river.fishing[row.id]&(1<<phase),context())
	assert(casts==16 and g.river.fishing_count()==16 and g.river.fishing.count(3)==8)
	var q=db.d.quests[49]
	assert(g.Progress.goal(g,q)==q.goal)
	key(KEY_J)
	g.panels.move_to(g,q.id)
	var money=g.coins
	key(KEY_ENTER)
	clear_text()
	assert(q.id in g.claimed and g.coins==money+q.coins)
	g.mode="map"
	key(KEY_L)
	key(KEY_UP)
	assert(g.river.page==6)
	tap(g.Layout.river_action(1))
	follow()
	assert(g.river.stones&64)
	key(KEY_L)
	tap(g.Layout.river_action(3))
	assert(g.mode=="tracking" and g.choice==db.river.task+7)
	key(KEY_ESCAPE)
	assert(g.save_game() and g.Saves.read(g,file).river.fishing.count(3)==8)

func camps():
	open_sand()
	open_tour()
	open_south()
	g.sea.flags|=g.db.d.survey[0].flag
	g.post.stamps=g.db.d.isles.size()
	g.rail.stops=g.db.d.railstops.size()
	for row in g.db.d.railstops:
		if row.duel:g.realm.defeated.append(row.zone)
	var before=g.coins
	for z in range(g.db.mail.origin,g.db.d.zones.size()):
		g.zone=z
		g.realm.trainer=z
		g.guide.waiting=true
		for u in g.party():u.hp=0
		C.rescue(g)
		assert(g.zone==z and not g.blocked(g.pos) and g.pos.distance_to(g.guide.point(g,z,"H"))==1.0,str(z))
		assert(g.lead().hp==g.db.stat(g.lead(),0) and g.realm.trainer<0 and not g.guide.waiting)
		assert(g.Saves.read(g,file).zone==z and g.coins==before)
	g.zone=1
	C.rescue(g)
	assert(not g.zone and not g.blocked(g.pos))

func go():
	seed(55591)
	boot()
	key(KEY_ENTER)
	clear_text()
	g.story.quiet=true
	moves_and_gear()
	balls()
	recipes()
	ledger()
	camps()
	g.free()
	await create_timer(0.1).timeout
	print("PASS UPDATE8 24 techniques, 4 conditional balls, 4 gear sets, 20 recipes, 16 timed fishing records, routed expedition, reward, 46 local rescues and reload")
	quit()
