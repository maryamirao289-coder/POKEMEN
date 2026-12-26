extends "res://tests/harness.gd"
func go():
	boot()
	g.db.d.campaign[0].base=100
	g.db.d.campaign[0].ceiling=100
	key(KEY_SPACE)
	clear_text()
	g.save_game()
	var legacy=g.Saves.parse(file)
	legacy.version=4
	legacy.erase("post")
	legacy.erase("work")
	legacy.bag.resize(8)
	legacy.realm.erase("sea")
	var tmp=FileAccess.open(file,FileAccess.WRITE)
	tmp.store_string(JSON.stringify(legacy))
	tmp.close()
	g.free()
	boot()
	g.db.d.campaign[0].base=100
	g.db.d.campaign[0].ceiling=100
	assert(g.mode=="map" and g.bag.size()==g.db.d.items.size() and g.sea.flags==0)
	key(KEY_B)
	g.choice=9
	click(212,205)
	assert(g.bag[9]==1,"purchase failed "+g.mode+" "+g.note)
	g.lead().hp=1
	click(386,206)
	assert(g.lead().hp==26 and g.bag[9]==0)
	g.choice=8
	click(210,202)
	assert(g.bag[8]==1)
	key(KEY_ESCAPE)
	g.port.go(g,3,14,10)
	visit(17,12)
	assert(g.realm.room==11)
	walk_to(14,9)
	await shot("ocean9")
	for i in 2:
		visit(4 if i==0 else 25,8)
		assert(g.realm.room==12+i)
		walk_to(14,9)
		await shot("island"+str(i))
		visit(14,4)
		visit(22,8)
		visit(6,8)
		assert(g.mode=="cast")
		click(312 if i==0 else 110,210)
		assert(g.mode=="fish")
		g.t=g.sea.until+0.1
		await shot("fish9")
		click(232,184)
		assert(g.mode=="battle" and g.enemy.id==111+i)
		await shot("marine"+str(i))
		g.enemy.hp=1
		click(288,249)
		click(160,60)
		clear_text()
		assert(g.units.size()==2+i)
		visit(14,14)
		assert(g.realm.room==11)
	visit(14,14)
	assert(g.realm.room==3)
	assert(g.sea.flags==15)
	g.story.finished=true
	for i in 3:visit(17,12)
	assert(g.sea.flags==127)
	key(KEY_F6)
	click(67,223)
	click(222,230)
	await shot("slots9")
	var n=g.coins
	g.coins=0
	key(KEY_F9)
	key(KEY_ENTER)
	assert(g.coins==n and g.realm.room==3)
	key(KEY_F6)
	key(KEY_DELETE)
	key(KEY_ESCAPE)
	assert(FileAccess.file_exists(file+".slot1"))
	key(KEY_DELETE)
	key(KEY_ENTER)
	assert(not FileAccess.file_exists(file+".slot1"))
	g.free()
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	await create_timer(0.3).timeout
	print("PASS OCEAN")
	quit()
