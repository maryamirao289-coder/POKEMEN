extends "res://tests/harness.gd"
const C=preload("res://systems/combat.gd")
func go():
	seed(2026)
	boot()
	g.db.d.campaign[0].base=100
	g.db.d.campaign[0].ceiling=100
	key(KEY_SPACE)
	var db=g.db
	# This fixture captures every family, including weather-gated visitors.
	g.badges=2
	own_south()
	await shot("v4map")
	for i in db.d.spirits.size():
		g.encounter(i,7)
		g.enemy.hp=1
		g.bag[2]+=1
		g.choice=6
		C.act(g)
		assert(g.units.size()==i+2)
		var u=g.units[-1]
		assert(u.id==i and u.uid==i+2)
		for link in db.pool_for(u):
			if link.level<=db.battle_level(u):
				assert(db.equip(u,1,link.move))
				assert(u.moves.size()==4)
		g.events.clear()
		g.mode="map"
	print("capture pass")
	g.menu("team")
	g.choice=36
	var original=g.lead()
	key(KEY_ENTER)
	assert(g.panels.pending=="swap" and g.lead()==original)
	key(KEY_ENTER)
	assert(g.lead().id==35)
	await shot("v4team")
	key(KEY_K)
	await shot("v4skills")
	key(KEY_ESCAPE)
	g.encounter(44,8)
	await shot("v4combat")
	g.choice=0
	C.act(g)
	g.leave("")
	for key in [KEY_Q,KEY_B,KEY_J,KEY_M,KEY_I]:
		key(key)
		g.choice=g.size_of()-1
		await shot("v4"+g.mode)
		key(KEY_ESCAPE)
	for id in 14:
		g.travel(id)
		assert(not g.blocked(g.pos))
		for i in 8:assert(db.roll(id).zone==id)
	g.menu("shop")
	var n=g.coins
	g.choice=4
	key(KEY_ENTER)
	key(KEY_U)
	assert(g.lead().gear==4 and g.coins==n-130)
	key(KEY_R)
	key(KEY_X)
	assert(g.coins==n-75)
	g.menu("quests")
	key(KEY_ENTER)
	n=g.coins
	key(KEY_ENTER)
	assert(g.coins==n)
	g.save_game()
	g.free()
	boot()
	assert(g.units.size()==db.d.spirits.size()+1 and g.lead().id==35 and g.coins==n)
	g.free()
	var f=FileAccess.open(file,FileAccess.WRITE)
	f.store_string("bad")
	f.close()
	boot()
	assert(g.units.size()==db.d.spirits.size()+1)
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	boot()
	assert(g.Saves.validate(g,[2,[0,1,2],[40,40,40],[3,3,2],[0,0,0],1,true,false,0,10,9,0])==null)
	assert(g.units.is_empty() and not g.badges)
	g.free()
	for ext in ["",".bak"]:
		if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS V4")
	quit()
