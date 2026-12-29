extends "res://tests/harness.gd"
const Teams=preload("res://systems/formations.gd")

# The reported snowball: six villagers, a Lv.24 rare, then a succession of
# higher recruits. Exercise the actual reward and save paths, not a mock cap.
func go():
	seed(1228)
	boot()
	assert(g.Saves.start_new(g,9))
	clear_text()
	var db=g.db
	assert(db.command_limit==9)
	g.badges=1
	g.Progress.sync_command(g)
	assert(db.command_limit==12)
	g.lead().lv=10
	for family in [37,28,0,2,18]:
		g.units.append(db.recruit(db.create(family,10,g.next_uid)))
		g.next_uid+=1
	g.heal()
	var start=g.coins
	g.encounter(136,24)
	for i in 3:g.units[i].participated=true
	g.units[1].hp=0
	g.reward(true)
	clear_text()
	var rare=g.units.back()
	assert(rare.lv==24 and db.battle_level(rare)==12 and rare.hp==db.stat(rare,0))
	assert(g.coins-start==db.rules.wild_coins+24*db.training.coin_scale)
	assert(g.units[0].xp==44 and g.units[1].xp==44 and g.units[5].xp==28)
	assert(not g.units[1].hp and not g.units[1].has("participated"))
	for mid in db.known(rare):assert(db.d.skills[mid].power<77)
	var twin=rare.duplicate(true)
	twin.lv=12
	for i in 6:assert(db.stat(rare,i)==db.stat(twin,i))
	var m=db.d.skills[rare.moves[0]]
	assert(g.Combat.damage(db,rare,g.lead(),m)==g.Combat.damage(db,twin,g.lead(),m))
	var hp=rare.hp
	rare.hp=hp/2
	assert(g.save_game())
	var one_badge=g.Saves.read(g,file)
	assert(one_badge and not g.Saves.parse(file).units.back().has("enrolled"))
	g.story.bells=[2]
	g.lead().lv=12
	g.Progress.deliver(g,{"coins":0,"item":0,"amount":1,"xp":60})
	assert(db.command_limit==15 and g.lead().xp==104)
	assert(rare.hp==roundi(float(hp/2)*db.stat(rare,0)/hp))
	g.badges=2
	g.tour.played=31
	g.story.bells=range(2,14)
	g.Progress.sync_command(g)
	assert(db.command_limit==29 and db.battle_level(rare)==24)
	assert(db.known(rare).any(func(id):return db.d.skills[id].power==77))
	g.story.finished=true
	g.Progress.sync_command(g)
	assert(db.command_limit==32)
	g.realm.defeated=g.realm.TRAINERS.keys()
	g.Progress.sync_command(g)
	assert(db.command_limit==50)
	g.Saves.restore(g,one_badge)
	assert(db.command_limit==12 and g.units.back().hp==hp/2)
	assert(db.known(g.units.back()).all(func(id):return db.d.skills[id].power<77))
	# Assume every throw succeeds. Put five distinct high-level captures
	# straight into the front five slots, then recall and reload the team.
	assert(Teams.exchange(g,g.units.size()-1,0))
	for i in 4:
		var target=db.omens[137+i]
		g.encounter(target.species,target.level)
		g.lead().participated=true
		g.reward(true)
		clear_text()
		assert(Teams.exchange(g,g.units.size()-1,i+1))
		assert(g.Progress.best_level(g)==12)
	assert(Teams.store(g,0) and Teams.exchange(g,g.units.size()-1,0))
	assert(Teams.recall(g,0) and g.lead().id==136)
	g.Saves.restore(g,g.Saves.read(g,file))
	assert(g.party().filter(func(u):return u.lv>=24 and db.battle_level(u)==12).size()==5)
	assert(g.party().all(func(u):return u.moves.all(func(mid):return mid in db.known(u))))
	assert(g.units[5].lv==10 and g.units[5].xp<db.needed(g.units[5]))
	for row in db.d.omens:
		var u=db.recruit(db.create(row.species,row.level,999))
		assert(db.battle_level(u)<=12 and u.moves.size()==4)
		assert(u.moves.all(func(id):return id in db.known(u)))
		assert(db.known(u).all(func(id):return db.d.skills[id].power<77))
		assert(not u.boss and not u.get("windup",false))
	# A late visit scales the actual trial, not the level brought home.
	g.badges=2
	g.story.finished=true
	g.story.bells=range(2,14)
	g.realm.defeated=g.realm.TRAINERS.keys()
	g.Progress.sync_command(g)
	for u in g.party():u.lv=50
	g.heal()
	var omen=db.omens[113]
	assert(g.Progress.trial_level(g,omen)==48)
	g.encounter(113,48,true)
	g.reward(false)
	clear_text()
	assert(g.units.back().lv==35 and not g.units.back().boss)
	var size=g.units.size()
	var coins=g.coins
	key(KEY_Y)
	g.choice=omen.id
	key(KEY_R)
	assert(g.summon==omen.id)
	clear_text()
	assert(g.mode=="battle" and g.enemy.lv==48)
	g.reward(false)
	assert(g.mode=="map" and g.units.size()==size and g.coins==coins)
	key(KEY_Y)
	g.choice=omen.id
	var pin=g.Layout.MYTH_PIN.get_center()
	click(pin.x,pin.y)
	assert(g.mode=="dialog" and g.summon==omen.id)
	key(KEY_ESCAPE)
	assert(g.summon<0 and g.units.size()==size and g.coins==coins)
	g.free()
	await create_timer(0.1).timeout
	print("PASS BADGES original and effective levels, shares, gates, all 32 recruits, slots, rematch")
	quit()
