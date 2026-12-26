extends "res://tests/harness.gd"
const C=preload("res://systems/combat.gd")
func go():
	seed(120148)
	boot()
	key(KEY_ENTER)
	clear_text()
	var db=g.db
	var a=db.create(18,50,1)
	var b=db.create(9,50,2)
	var uses=0
	var physical={}
	for s in db.d.spirits:
		for level in [1,7,22,30,42,50]:
			var u=db.create(s.id,level,2)
			var moves=db.suggested(u)
			assert(moves.size()==4)
			var free=false
			for m in moves:
				assert(m in db.known(u) and moves.count(m)==1)
				if db.d.skills[m].cost==0 and db.d.skills[m].power:free=true
			assert(free)
			u.moves=moves
			for energy in range(db.rules.energy_max+1):
				u.energy=energy
				var id=C.ai(db,u,b)
				assert(id in u.moves and db.d.skills[id].cost<=energy)
	for climate in db.d.climates:
		for skill in db.d.skills:
			db.reset(a)
			db.reset(b)
			a.hp=db.stat(a,0)
			b.hp=db.stat(b,0)
			a.sky=climate.condition
			a.energy=db.rules.energy_max
			var move=skill.duplicate()
			move.accuracy=100
			var prev=db.rules.critical
			db.rules.critical=0
			var expected=C.damage(db,a,b,move)
			var hp=b.hp
			var log_line=C.strike(db,a,b,move)
			assert(hp-b.hp==mini(hp,expected),"%s [%s] preview %d got %d"%[skill.name,climate.condition,expected,hp-b.hp])
			assert(not log_line.ends_with("无"))
			assert(db.effect_text(skill)!="")
			physical[move.effect]=true
			uses+=1
			db.rules.critical=prev

	# The slower side commits to a high-cost spell, then loses its energy.
	db.reset(a)
	db.reset(b)
	a.hp=db.stat(a,0)
	b.hp=db.stat(b,0)
	a.energy=2
	b.energy=2
	var steal=db.d.skills[134].duplicate()
	steal.accuracy=100
	C.strike(db,a,b,steal)
	var hp=a.hp
	assert(b.energy==1 and a.energy==1)
	assert(C.action(db,b,a,16).contains("中断") and a.hp==hp)
	assert(C.action(db,b,a,10)!="" and b.energy==2)
	b.state="毒"
	b.left=3
	b.energy=3
	C.action(db,b,a,125)
	assert(b.buff=="强" and b.state=="毒" and b.left==2)
	C.action(db,b,a,130)
	assert(not b.state and b.buff=="强" and b.duration==db.math.buff_turns-1)
	b.barrier=true
	a.energy=4
	C.action(db,a,b,147)
	assert(not b.barrier and not b.buff)
	assert(a.energy==2)
	g.encounter(0,1)
	g.enemy.hp=1
	assert(C.chance(g,2)<C.chance(g,3))
	assert(C.ball_active(g,12) and not C.ball_active(g,13))
	g.enemy.buff="强"
	assert(not C.ball_active(g,13))
	g.enemy.state="眠"
	assert(C.ball_active(g,13))
	g.turn=2
	assert(not C.ball_active(g,12))
	g.enemy.sky="雨"
	assert(C.ball_active(g,11))
	g.realm.minutes=1200
	assert(C.ball_active(g,10))
	g.enemy.boss=true
	assert(C.chance(g,3)==0)
	g.choice=7
	key(KEY_SPACE)
	assert(g.flee_confirm and g.mode=="battle")
	key(KEY_ESCAPE)
	assert(not g.flee_confirm)
	key(KEY_X)
	key(KEY_X)
	assert(g.mode=="map")
	assert(g.lead().state=="" and g.lead().sky=="")
	g.units.append(db.create(9,10,g.next_uid))
	g.next_uid+=1
	g.units[1].hp=0
	g.encounter(18,5)
	var old=g.lead().hp
	g.replacement=-1
	g.choice=4
	C.act(g)
	assert(g.turn==1 and g.active==0 and g.lead().hp==old)
	g.replacement=1
	C.act(g)
	assert(g.turn==1 and g.active==0)
	g.choice=7
	C.act(g)
	g.heal()
	g.lead().lv=30
	g.heal()
	g.realm.defeated=[0]
	g.story.finished=true
	g.badges=2
	g.pos=g.realm.trainers[0]+Vector2i.UP
	var coins=g.coins
	var balls=g.bag[2]
	key(KEY_E)
	clear_text()
	assert(g.mode=="battle" and g.realm.trainer==0 and g.enemy.lv==33)
	g.reward(false)
	assert(g.mode=="battle" and g.coins==coins)
	g.reward(false)
	clear_text()
	assert(g.realm.defeated==[0] and g.bag[2]==balls)
	assert(g.coins-coins==roundi(g.realm.TRAINERS[0].coins*db.training.repeat_coin/100.0))
	g.free()
	await create_timer(0.4).timeout
	print("PASS COMBAT ",uses," previews, ",physical.size()," effects, ",db.d.spirits.size()*6*(db.rules.energy_max+1)," decisions, rematch")
	quit()
