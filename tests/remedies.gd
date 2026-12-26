extends "res://tests/harness.gd"
func go():
	seed(6301)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.ui.effects=false
	g.units[0]=g.db.create(9,49,1)
	for id in [0,27,18]:
		g.units.append(g.db.create(id,36,g.next_uid))
		g.next_uid+=1
	for row in g.db.d.remedies:g.bag[row.item]=5
	g.realm.trainer=0
	g.realm.match_level=1
	g.realm.next_enemy(g)
	var knocked=g.units[2]
	knocked.hp=0
	knocked.state="毒"
	knocked.left=2
	g.units[1].hp=8
	var healthy=g.lead().hp
	key(KEY_H)
	assert(g.picker=="补给")
	key(KEY_2)
	assert(g.picker=="用药" and g.cursor==1)
	key(KEY_1)
	assert(g.picker=="用药" and g.turn==1 and g.lead().hp==healthy)
	key(KEY_ESCAPE)
	assert(g.picker=="补给" and g.cursor==1 and g.bag[26]==5)
	key(KEY_ESCAPE)
	assert(not g.picker)
	click(175,249)
	assert(g.picker=="补给")
	click(198,88)
	click(198,88)
	assert(g.bag[26]==4 and g.used_items[26]==1 and g.units[1].hp==98)
	assert(g.active==0 and g.turn==2 and g.playing())
	g._process(2.0)
	key(KEY_H)
	key(KEY_4)
	assert(g.cursor==2 and g.picker=="用药")
	key(KEY_ENTER)
	g._process(2.0)
	assert(knocked.hp>0 and knocked.state=="" and g.used_items[27]==1)
	knocked.hp=0
	key(KEY_H)
	key(KEY_4)
	assert(g.picker=="补给" and g.bag[27]==4 and g.turn==3)
	key(KEY_6)
	assert(g.bag[28]==4 and not g.picker and g.turn==4 and g.units[1].hp>98 and not knocked.hp)
	g._process(2.0)
	g.lead().state="缓"
	g.lead().left=2
	key(KEY_C)
	assert(g.lead().state=="" and g.turn==5 and g.bag[1]==4)
	g._process(2.0)
	g.enemy.hp=1
	key(KEY_1)
	g._process(2.0)
	assert(g.realm.round_index==1 and g.realm.trainer==0)
	assert(g.used_items[27]==1 and g.Inventory.target(g,27)<0)
	key(KEY_X)
	key(KEY_X)
	g.encounter(0,1)
	assert(g.used_items.is_empty() and g.Inventory.target(g,27)==2)
	key(KEY_H)
	key(KEY_4)
	key(KEY_3)
	g._process(2.0)
	assert(knocked.hp>0 and g.bag[27]==3)
	key(KEY_X)
	assert(g.mode=="map" and not g.save_error)
	g.free()
	await create_timer(0.42).timeout
	print("PASS REMEDIES targeted heal, cancel, revive, cleanse, party supply, trainer-wave limits, new battle reset")
	quit()
