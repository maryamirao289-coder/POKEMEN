extends "res://tests/harness.gd"
const C=preload("res://systems/combat.gd")
func hit(rect):
	var p=rect.get_center()
	click(p.x,p.y)
func go():
	seed(912)
	boot()
	key(KEY_SPACE)
	clear_text()
	var db=g.db
	for id in db.balls:g.bag[id]=4
	g.encounter(179,23)
	var v=g.enemy
	var checked=0
	for boost in ["雪","风","雾","雨","晴"]:
		v.sky=boost
		for level in [1,2,db.tech.late_round,db.tech.late_round+1]:
			g.turn=level
			for status in ["","毒","灼","眠"]:
				v.state=status
				for hp in [1,2,db.stat(v,0)/2,db.stat(v,0)]:
					var favorite=C.best_ball(g,hp,level)
					var rate=C.chance(g,favorite,hp,level)
					v.hp=hp
					assert(rate==C.chance(g,favorite))
					for id in db.balls:
						var rival=C.chance(g,id)
						assert(rival<rate or (rival==rate and db.d.items[favorite].price<=db.d.items[id].price))
					checked+=1
	g.turn=2
	v.hp=1
	v.state=""
	v.sky="晴"
	for id in db.balls:g.bag[id]=0
	assert(C.best_ball(g)==-1)
	g.bag[2]=4
	g.bag[46]=1
	key(KEY_B)
	var before=g.bag.duplicate()
	var turn=g.turn
	hit(g.Layout.PICK_SUGGEST)
	assert(g.picker=="收服" and db.balls[g.cursor]==46 and g.bag==before and g.turn==turn)
	key(KEY_LEFT)
	key(KEY_R)
	assert(g.picker=="收服" and db.balls[g.cursor]==46 and g.bag==before and g.turn==turn)
	key(KEY_ESCAPE)
	key(KEY_X)
	clear_text()
	g.units[0]=db.create(0,50,1)
	g.heal()
	g.encounter(36,1)
	assert(g.restraint)
	var debug=g.canvas.combat_view
	var attack=db.d.skills[1]
	assert("留 1" in debug.preview(g.lead(),g.enemy,attack))
	hit(g.Layout.RESTRAINT)
	assert(not g.restraint and not ("留 1" in debug.preview(g.lead(),g.enemy,attack)))
	assert("留 1" in debug.preview(g.lead(),g.enemy,db.d.skills[168]))
	assert(g.turn==1 and g.bag==before)
	g.lead().moves[0]=1
	key(KEY_1)
	assert(g.enemy.hp==0)
	g._process(1.6)
	clear_text()
	g.encounter(36,1)
	assert(g.restraint)
	key(KEY_1)
	assert(g.enemy.hp==1)
	g._process(1.6)
	key(KEY_X)
	g.encounter(119,45,true)
	key(KEY_R)
	assert(not C.safe_action(g,attack) and C.best_ball(g)==-1 and g.turn==1)
	g.free()
	await create_timer(0.2).timeout
	print("PASS CAPTURE ", checked," recommendations, manual confirmation, preview, mercy, boss protection")
	quit()
