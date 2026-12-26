extends "res://tests/harness.gd"
const C=preload("res://systems/combat.gd")

func techniques():
	var db=g.db
	var old_crit=db.rules.critical
	db.rules.critical=0
	var a=db.create(146,44,1)
	var b=db.create(154,42,2)
	a.energy=db.rules.energy_max
	b.hp=2
	C.strike(db,a,b,db.d.skills[168],true)
	assert(b.hp==1)
	C.strike(db,a,b,db.d.skills[168],true)
	assert(b.hp==1)
	C.strike(db,a,b,db.d.skills[168],false)
	assert(b.hp==0)
	b.hp=db.stat(b,0)
	C.strike(db,a,b,db.d.skills[169])
	assert(b.mark=="火")
	var move=db.d.skills[20]
	var linked=C.damage(db,a,b,move)
	assert(C.resonates(b,move) and not C.resonates(b,db.d.skills[10]) and not C.resonates(b,db.d.skills[120]))
	var before=b.hp
	C.strike(db,a,b,move)
	assert(b.mark=="" and before-b.hp==mini(before,linked))
	assert(C.damage(db,a,b,move)<linked)
	b.hp=db.stat(b,0)
	a.energy=db.rules.energy_max
	a.fresh=true
	assert(C.bonus(db,a,b,db.d.skills[171])==db.tech.opening_power)
	C.strike(db,a,b,db.d.skills[171])
	assert(C.bonus(db,a,b,db.d.skills[171])==100)
	var wall=db.d.skills[172].duplicate()
	var force=wall.duplicate()
	force.effect="无"
	assert(C.damage(db,a,b,wall)>C.damage(db,a,b,force))
	a.hp=1
	assert(C.bonus(db,a,b,db.d.skills[193])==db.tech.brave_power)
	a.sky="风"
	assert(C.bonus(db,a,b,db.d.skills[180])==db.tech.clear_power)
	b.energy=0
	assert(C.bonus(db,a,b,db.d.skills[178])==db.tech.empty_power)
	a.energy=db.rules.energy_max
	var recoil=db.d.skills[195].duplicate()
	recoil.accuracy=100
	b.hp=db.stat(b,0)
	C.strike(db,a,b,recoil)
	assert(a.hp==1)
	a.hp=db.stat(a,0)
	before=a.hp
	a.energy=db.rules.energy_max
	b.hp=db.stat(b,0)
	var hp=b.hp
	C.strike(db,a,b,recoil)
	assert(before-a.hp==ceili((hp-b.hp)*db.tech.recoil/100.0))
	db.rules.critical=old_crit

func selector():
	var db=g.db
	g.units[0]=db.create(145,49,1)
	g.units.append(db.create(156,49,g.next_uid))
	g.next_uid+=1
	g.encounter(153,24)
	var v=g.enemy
	for mid in db.balls:
		g.bag[mid]=3
		assert(C.chance(g,mid)>0 and db.ball_by_id[mid].shade.length()==6)
	g.turn=db.tech.late_round
	assert(C.ball_active(g,45))
	v.hp=1
	assert(C.ball_active(g,46) and C.ball_active(g,47))
	g.records.observe(g,v,true)
	assert(not C.ball_active(g,47))
	for field in ["雪","风","雾"]:
		v.sky=field
		assert(C.ball_active(g,{"雪":43,"风":44,"雾":42}[field]))
	key(KEY_B)
	assert(g.picker=="收服" and g.cursor==0)
	click(255,32)
	assert(g.cursor==6)
	key(KEY_6)
	assert(g.bag[47]==2 and g.bag[13]==3 and g.picker=="")
	if g.mode=="battle":g.choice=7;C.act(g)
	clear_text()
	g.encounter(154,10)
	g.bag[53]=1
	g.bag[49]=1
	g.bag[48]=0
	g.lead().hp-=4
	key(KEY_H)
	key(KEY_RIGHT)
	assert(g.picker=="补给" and g.cursor==6)
	key(KEY_1)
	assert(g.turn==1 and g.picker=="补给")
	key(KEY_2)
	assert(g.picker=="用药" and g.remedy==49)
	key(KEY_ESCAPE)
	assert(g.cursor==7 and g.picker=="补给")
	click(125,204)
	assert(g.picker=="用药" and g.remedy==53)
	key(KEY_2)
	assert(g.turn==2 and g.bag[53]==0 and g.units[1].barrier)
	key(KEY_H)
	key(KEY_RIGHT)
	key(KEY_2)
	key(KEY_2)
	assert(g.units[1].energy==db.rules.start+2 and g.bag[49]==0)
	g.units[1].barrier=false
	g.lead().energy=4
	C.strike(db,g.lead(),g.enemy,db.d.skills[170])
	assert(g.lead().pass_guard)
	g.enemy.moves=[120]
	g.units[1].fresh=false
	var hp=g.units[1].hp
	var expected=C.damage(db,g.enemy,g.units[1],db.d.skills[120])
	key(KEY_Q)
	key(KEY_2)
	assert(g.active==1 and g.lead().fresh and not g.units[0].pass_guard and not g.lead().barrier)
	assert(hp-g.lead().hp<expected)
	g.choice=7
	C.act(g)

func go():
	seed(1649)
	boot()
	key(KEY_SPACE)
	clear_text()
	techniques()
	selector()
	g.free()
	await create_timer(0.2).timeout
	print("PASS TECHNIQUES 9 battle effects, shield relay, wild-only restraint, 12 balls + supplies, numeric & pointer paging")
	quit()
