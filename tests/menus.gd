extends "res://tests/harness.gd"
# Exercise the same pointer rectangles and keyboard actions the renderer uses.
func hit(rect):
	var p=rect.get_center()
	click(p.x,p.y)
func trip():
	for step in 750:
		if g.mode=="dialog":clear_text()
		if not g.ui.busy and not g.guide.waiting:break
		g.delay=0
		g._process(0.04)
	assert(not g.ui.busy and not g.guide.waiting)
func roster():
	var lead=g.lead()
	key(KEY_Q)
	key(KEY_END)
	var last=g.choice
	var recruit=g.units[last]
	hit(g.Layout.SECONDARY)
	assert(recruit.favorite)
	for i in 3:hit(g.Layout.FILTER)
	assert(g.panels.order==[last])
	key(KEY_ENTER)
	assert(g.panels.pending=="swap" and g.lead()==lead)
	hit(g.Layout.MODAL_NO)
	assert(g.units[last]==recruit)
	key(KEY_ENTER)
	recruit.hp=0
	key(KEY_ENTER)
	assert(g.lead()==lead and g.panels.pending=="swap")
	hit(g.Layout.swap(3))
	hit(g.Layout.MODAL_OK)
	assert(g.units[3]==recruit and g.lead()==lead and g.choice==3)
	key(KEY_ENTER)
	assert(g.lead()==lead)
	recruit.hp=g.db.stat(recruit,0)
	key(KEY_K)
	assert(g.member==3 and g.mode=="skills")
	var before=recruit.moves.duplicate()
	key(KEY_R)
	assert(not g.panels.proposal.is_empty())
	key(KEY_ESCAPE)
	assert(recruit.moves==before)
	key(KEY_R)
	key(KEY_ENTER)
	assert(recruit.moves==g.db.suggested(recruit) and recruit.moves.size()==4)
	key(KEY_END)
	hit(g.Layout.slot(2))
	assert(recruit.moves[2]==g.db.known(recruit).back())
	key(KEY_ESCAPE)
	assert(g.mode=="team" and g.choice==3)
	hit(g.Layout.action(3,4))
	assert(g.mode=="bag" and g.member==3)
	key(KEY_ESCAPE)
	assert(g.mode=="team" and g.choice==3)
	key(KEY_ESCAPE)
	assert(g.mode=="map")
func shopping():
	var lead=g.lead()
	var target=g.units[1]
	g.coins=2000
	key(KEY_B)
	g.choice=33
	key(KEY_ENTER)
	assert(g.bag[33]==0 and g.coins==2000)
	g.choice=4
	for qty in [-2,0,1.5,1000]:
		g.Inventory.trade(g,false,qty)
		g.Inventory.trade(g,true,qty)
	assert(g.coins==2000 and g.bag[4]==0)
	hit(g.Layout.INCREMENT)
	key(KEY_PLUS)
	assert(g.panels.quantity==3)
	hit(g.Layout.action(0,3))
	assert(g.bag[4]==3 and g.coins==2000-3*130)
	hit(g.Layout.NEXT_UNIT)
	var attack=g.db.stat(target,1)
	key(KEY_U)
	assert(target.gear==4 and lead.gear==-1 and g.bag[4]==2)
	assert(g.db.stat(target,1)==attack+g.db.d.items[4].value)
	key(KEY_U)
	key(KEY_X)
	assert(g.bag[4]==2 and g.coins==1610)
	key(KEY_R)
	key(KEY_X)
	assert(g.bag[4]==0 and g.coins==1775 and target.gear==-1)
	g.choice=15
	key(KEY_MINUS)
	hit(g.Layout.DECREMENT)
	key(KEY_ENTER)
	hit(g.Layout.PREV_UNIT)
	key(KEY_U)
	assert(g.bag[15]==1 and not lead.has("books"))
	key(KEY_D)
	key(KEY_U)
	assert(g.bag[15]==0 and g.db.d.items[15].value in g.db.known(target))
	key(KEY_ENTER)
	key(KEY_U)
	assert(g.bag[15]==1)
	key(KEY_K)
	assert(g.mode=="skills" and g.member==1)
	key(KEY_ESCAPE)
	assert(g.mode=="shop" and g.member==1 and g.choice==15)
	key(KEY_ESCAPE)
	g.badges=2
	g.bag[27]=1
	target.hp=0
	key(KEY_H)
	key(KEY_D)
	g.choice=27
	key(KEY_ENTER)
	assert(g.bag[27]==0 and target.hp==ceili(g.db.stat(target,0)*0.45))
	assert(27 not in g.panels.order and g.choice in g.panels.order)
	g.choice=0
	var health=target.hp
	key(KEY_ENTER)
	assert(target.hp>health and lead.hp==g.db.stat(lead,0))
	g.badges=0
	key(KEY_ESCAPE)
func atlas():
	var m=g.panels
	key(KEY_I)
	hit(g.Layout.FILTER)
	assert(m.order.size()==2*g.db.areas[0].size())
	hit(g.Layout.SECONDARY)
	for i in m.order:assert("草" in g.db.types(g.db.dex[i].family))
	key(KEY_ESCAPE)
	key(KEY_I)
	key(KEY_END)
	key(KEY_T)
	assert(g.records.pin==g.db.dex.size()-1)
	key(KEY_L)
	key(KEY_END)
	assert(m.learn==g.db.pools[g.db.dex.back().family].size()-1)
	key(KEY_ESCAPE)
	m.move_to(g,257)
	key(KEY_T)
	assert(g.records.pin==257)
	key(KEY_L)
	key(KEY_END)
	assert(m.learn==g.db.pools[144].size()-1)
	key(KEY_ESCAPE)
	key(KEY_G)
	assert(g.mode=="omens" and g.choice==31)
	key(KEY_ESCAPE)
	key(KEY_M)
	hit(g.Layout.habitat(1))
	assert(g.mode=="dex" and g.db.dex[g.choice].family==9)
	key(KEY_ESCAPE)
	assert(g.mode=="travel" and g.choice==0)
	key(KEY_END)
	key(KEY_G)
	assert(g.mode=="travel" and not g.ui.busy)
	g.badges=2
	g.story.quiet=true
	g.post.stamps=g.db.d.isles.size()
	g.sea.flags|=g.db.d.survey[0].flag
	g.rail.stops=g.db.d.railstops.size()
	for r in g.db.d.railstops:
		if r.duel:g.realm.defeated.append(r.zone)
	open_river()
	open_sand()
	open_tour()
	for z in g.db.d.zones.size():
		g.menu("travel")
		g.choice=z
		key(KEY_G)
		trip()
		assert(g.zone==z and g.grass(g.pos),"No grass route %s %s"%[z,g.pos])
	for id in [108,110,111,112]:
		g.menu("dex")
		g.choice=g.db.form_start[id]-1
		var dest=m.habitat(g).node
		key(KEY_G)
		trip()
		assert(g.guide.node(g)==dest,"No room route %s %s %s"%[id,g.guide.node(g),g.pos])
		if dest<=-11:
			assert(g.mode=="cast")
			key(KEY_ESCAPE)
	g.travel(0)
func goals():
	key(KEY_J)
	key(KEY_TAB)
	assert(0 in g.panels.order and g.choice==0)
	hit(g.Layout.action(0,2))
	assert(0 in g.claimed and 0 not in g.panels.order)
	g.menu("quests")
	var prior=g.coins
	key(KEY_ENTER)
	assert(g.coins==prior)
	key(KEY_ESCAPE)
	assert(g.Saves.read(g,file)!=null)
func go():
	seed(1047)
	boot()
	key(KEY_SPACE)
	clear_text()
	for id in [9,18,27,36,45,54,63]:
		g.units.append(g.db.create(id,30,g.next_uid))
		g.next_uid+=1
	g.save_game()
	roster()
	shopping()
	atlas()
	goals()
	g.free()
	boot()
	assert(g.records.pin==257 and g.units[3].favorite and g.claimed==[0])
	g.free()
	await create_timer(0.4).timeout
	print("PASS MENUS swap, favorites, books, gear, bulk trade, claims, 52 grass and 4 indoor routes")
	quit()
