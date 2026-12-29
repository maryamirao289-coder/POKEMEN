extends "res://tests/campaign.gd"

var tower
func state():
	return str([g.mode,tower.page,tower.floor_id,tower.pos,tower.best,tower.notice,g.note,g.save_error])

func tap(k):
	var button=g.canvas.tower_ui.controls()[k]
	click(button.get_center().x,button.get_center().y)
func walk(k):
	tap(k)
	for n in 100:
		if not tower.path:break
		g.delay=0
		g._process(0.2)
	assert(not tower.path and not g.save_error,state())
func close_message():
	assert(tower.page=="message",state())
	tap(KEY_E)

func review_guard():
	var book=g.prep
	var row=tower.row(g)
	var crew=Array(row.roster.split("|")).map(func(s):return int(s))
	var before=g.units.duplicate(true)
	var stock=g.bag.duplicate()
	var saved=tower.serialize().duplicate(true)
	tap(KEY_F)
	assert(book.visible and book.origin=="tower" and book.kind=="守卫" and book.group==crew)
	assert(book.level==tower.level(g) and row.weather in book.tip and str(tower.supplies(g)) in book.ability)
	for i in crew.size():
		assert(book.opponent==i and book.target.id==crew[i])
		key(KEY_K)
		key(KEY_T)
		var preview=book.refit.plan
		assert(preview.sky==row.weather and preview.moves.size()==4)
		key(KEY_ESCAPE)
		key(KEY_ESCAPE)
		key(KEY_RIGHT)
	key(KEY_ESCAPE)
	assert(not book.visible and g.mode=="tower" and tower.page=="fight")
	assert(tower.serialize()==saved and g.units==before and g.bag==stock)

func climbed(id):
	# Exercise the battle engine, manual replacements and the player's own equipment.
	for retry in 6:
		walk(KEY_T)
		assert(tower.page=="fight",state())
		review_guard()
		if not id:
			tap(KEY_Q)
			assert(g.mode=="team")
			key(KEY_ESCAPE)
			assert(g.mode=="tower" and tower.page=="fight",state())
		tap(KEY_E)
		assert(g.mode=="battle" and not g.Combat.can_catch(g) and g.climate==tower.row(g).weather)
		assert(g.Combat.chance(g,2)==0 and tower.wave==0)
		if tower.boon==1:assert(g.lead().barrier)
		if tower.boon==2:assert(g.party().all(func(u):return u.energy==g.db.rules.start+tower.rules(g).charges))
		var n=g.units.size()
		var before=g.coins
		battle()
		assert(g.mode=="tower" and g.units.size()==n and not tower.fight and not g.save_error,state())
		close_message()
		if tower.best==id+1:
			assert(g.coins==before+tower.row(g).coins)
			return
		assert(tower.pos==tower.find("S"))
	assert(false,state())

func go():
	# Reach the first guard with a party raised through normal play.
	fresh_bay(0)
	train(0,8,6)
	rest()
	tower=g.tower
	var family=g.db.clock_pool[0].back().species
	key(KEY_I)
	g.panels.move_to(g,g.db.form_start[family]-1)
	key(KEY_G)
	assert(tower.via_book and tower.cursor==0 and g.mode=="tower",state())
	key(KEY_ENTER)
	for step in 60:
		if not tower.path:break
		g._process(0.19)
	assert(tower.page=="wild" and not tower.via_book,state())
	key(KEY_ESCAPE)
	walk(KEY_N)
	close_message()
	climbed(0)
	assert(tower.best==1 and not g.save_error,state())
	log_stage("First bell")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	g.free()
	battles=0
	rounds=0
	# Isolated full tower fixture also covers both endings and damaged records.
	seed(3445)
	boot()
	g.ui.effects=false
	assert(g.Saves.start_new(g,9))
	clear_text()
	tower=g.tower
	var origin=g.pos
	click(g.Layout.HUD_TOWER.get_center().x,38)
	assert(g.mode=="tower" and tower.page=="select",state())
	tap(KEY_E)
	assert(tower.page=="select" and "徽章" in tower.notice)
	tap(KEY_ESCAPE)
	assert(g.mode=="map")
	g.badges=1
	key(KEY_F)
	assert(not tower.gate(g,0) and tower.gate(g,1) and "徽章" in tower.gate(g,5))
	key(KEY_ESCAPE)
	g.badges=2
	assert("星龙" in tower.gate(g,10))
	g.story.finished=true
	g.Progress.sync_command(g)
	assert("41" in tower.gate(g,15))
	g.story.bells=range(2,14)
	g.post.stamps=g.db.d.isles.size()
	g.rail.stops=g.db.d.railstops.size()
	g.realm.defeated=g.realm.TRAINERS.keys().filter(func(z):return z<g.db.river.origin)
	g.Progress.sync_command(g)
	for id in [18,1,130,124,122]:
		g.units.append(g.db.recruit(g.db.create(id,50,g.next_uid)))
		g.next_uid+=1
	for u in g.party():
		u.lv=50
		u.gear=30
		u.moves=g.db.suggested(u)
	g.bag[3]=40
	g.heal()
	key(KEY_F)
	tap(KEY_D)
	assert(tower.cursor==5)
	tap(KEY_A)
	assert(tower.cursor==0)
	await shot("list")
	tap(KEY_E)
	close_message()
	for id in 20:
		assert(tower.floor_id==id and tower.page=="field",state())
		if id in [0,5,10,15]:await shot("floor"+str(id))
		if not id:
			var spot=tower.pos
			key(KEY_H)
			key(KEY_B)
			assert(g.mode=="shop" and tower.menu_return,state())
			key(KEY_H)
			key(KEY_C)
			key(KEY_G)
			assert(g.mode=="workshop" and "离开钟塔" in g.note,state())
			for i in 5:
				if g.mode=="tower":break
				key(KEY_ESCAPE)
			assert(g.mode=="tower" and not tower.menu_return and tower.pos==spot,state())
			key(KEY_Q)
			key(KEY_C)
			key(KEY_I)
			key(KEY_G)
			assert(g.mode=="dex" and "离开钟塔" in g.note,state())
			for i in 5:
				if g.mode=="tower":break
				key(KEY_ESCAPE)
			assert(g.mode=="tower" and not tower.menu_return and tower.pos==spot,state())
			walk(KEY_X)
			close_message()
			walk(KEY_C)
			close_message()
			walk(KEY_T)
			close_message()
			var map=g.canvas.tower_ui.world
			var point=map.cell(tower.find("N")).get_center()
			click(point.x,point.y)
			assert(tower.path or tower.page=="message",state())
			for step in 60:
				if not tower.path:break
				g._process(0.19)
		else:walk(KEY_N)
		close_message()
		assert(tower.talked(id))
		walk(KEY_B)
		assert(tower.found(id))
		close_message()
		walk(KEY_C)
		assert(tower.page=="tune")
		if not id:
			for c in "123" if tower.row(g).pattern!="123" else "333":tap(KEY_0+int(c))
			assert(tower.page=="tune" and tower.melody=="")
		for c in tower.row(g).pattern:tap(KEY_0+int(c))
		assert(tower.page=="boon")
		tap(KEY_1+id%3)
		if tower.page=="message":close_message()
		assert(tower.tuned(id) and not g.save_error,state())
		walk(KEY_Z)
		assert(tower.page=="wild" and tower.sighting==-1)
		for n in 5:
			tap(KEY_1+n)
			assert(tower.sighting==n and g.db.clock_pool[id][n].lore.length()>0)
		if id==19:await shot("wild")
		tap(KEY_E)
		assert(g.mode=="battle" and g.db.clock_families[g.enemy.id]==id and g.Combat.can_catch(g))
		var coin=g.coins
		if id==0:
			var was=g.units.size()
			for i in 12:
				if g.mode!="battle":break
				g.enemy.hp=1
				key(KEY_B)
				assert(g.picker=="收服")
				g.cursor=g.db.balls.find(3)
				key(KEY_ENTER)
			assert(g.units.size()==was+1 and g.units.back().enrolled,state()+str([g.units.size(),was,g.picker,g.ball,g.bag[3]]))
		else:
			key(KEY_X)
		assert(g.mode=="tower" and g.coins==coin and not g.save_error,state())
		close_message()
		if id==2:
			tap(KEY_F5)
			var last=tower.pos
			g.free()
			boot()
			g.ui.effects=false
			tower=g.tower
			assert(tower.best==2 and tower.found(2))
			key(KEY_F)
			key(KEY_E)
			assert(last==tower.pos and tower.tuned(2))
		climbed(id)
		if id==0:
			var before=g.Inventory.totals(g)
			coin=g.coins
			walk(KEY_T)
			review_guard()
			await shot("rematch23")
			key(KEY_F)
			assert(g.prep.visible)
			await shot("towerprep23")
			key(KEY_ESCAPE)
			tap(KEY_E)
			assert(tower.hard and tower.supplies_left(g)==tower.rules(g).elite_supplies)
			g.used_items[0]=tower.supplies(g)
			g.reward(false)
			assert(tower.wave==1 and tower.supplies_left(g)==0)
			assert(g.Inventory.combat_reason(g,0,0)=="本层补给已用完")
			g.reward(false)
			assert(g.coins==coin and tower.elite(0) and g.Inventory.totals(g)==before)
			close_message()
		if id==19:break
		walk(KEY_X)
		if tower.page=="message":close_message()
	assert(tower.page=="ending" and tower.gifts==15)
	await shot("ending")
	var snapshot=g.Saves.snapshot(g)
	for option in [1,2]:
		if option==2:
			g.Saves.restore(g,g.Saves.validate(g,snapshot.duplicate(true)))
			key(KEY_F)
			key(KEY_E)
			walk(KEY_X)
		tap(KEY_0+option)
		assert(tower.ending==option)
		close_message()
		tap(KEY_ESCAPE)
		assert(g.mode=="map" and g.pos==origin and g.Saves.read(g,file).tower.ending==option,state())
	assert(tower.best==20)
	var missing=snapshot.duplicate(true)
	missing.tower.erase("choices")
	assert(not g.Saves.validate(g,missing))
	for pair in [["best",21],["x",300],["memories",0],["visits",0],["choices",[4]],["advanced",-1],["ending",3]]:
		var wrong=snapshot.duplicate(true)
		wrong.tower[pair[0]]=pair[1]
		assert(not g.Saves.validate(g,wrong))
	g.stop_session()
	g.free()
	await drain_audio()
	print("PASS TOWER 20 maps, wild pools, tune and blessings, ",battles," guard challenges, ",rounds," turns, 2 endings, 4 caches and save guards")
	quit()
