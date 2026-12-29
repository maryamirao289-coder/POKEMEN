extends "res://tests/harness.gd"

func press(a):
	var p=a.get_center()
	click(p.x,p.y)

func check_index():
	key(KEY_B)
	var m=g.panels
	var f=m.finder
	var l=g.Layout
	var quantity=g.bag.duplicate()
	var coins=g.coins
	for a in g.db.d.items:
		m.move_to(g,a.id)
		press(l.INDEX)
		assert(m.pending=="finder" and f.selected()==a.id)
		for id in f.related:
			var r=g.db.d.recipes[id]
			assert(a.id in [r.item,r.first,r.second])
		key(KEY_RIGHT)
		key(KEY_LEFT)
		press(l.find_item(f.cursor-f.first()))
		assert(g.mode=="shop" and m.pending=="" and g.choice==a.id)
		assert(quantity==g.bag and coins==g.coins)
	for screen in ["bag","shop","workshop"]:
		g.menu(screen)
		press(l.INDEX)
		var seen={}
		for i in f.GROUPS.size():
			press(l.find_group(i))
			for id in f.entries:
				assert(g.db.d.items[id].category==f.GROUPS[i] and not seen.has(id))
				seen[id]=true
			if f.books():
				for n in range(1,f.filters().size()):
					press(l.find_filter(n,true))
					assert(f.entries.size()==7)
					for id in f.entries:assert(g.db.d.skills[g.db.d.items[id].value].element==f.elements[n])
		assert(seen.size()==g.db.d.items.size())
		key(KEY_5)
		press(l.FIND_NEXT)
		assert(f.first()==21)
		press(l.FIND_PREV)
		assert(f.first()==0)
		key(KEY_END)
		assert(f.cursor==83)
		key(KEY_PAGEUP)
		assert(f.cursor==62)
		key(KEY_4)
		press(l.find_filter(2,false))
		assert(not f.entries)
		key(KEY_ENTER)
		press(l.find_action(1))
		assert(m.pending=="finder")
		key(KEY_T)
		assert(not f.entries)
		key(KEY_T)
		assert(f.entries.size()==30)
		key(KEY_END)
		var a=f.selected()
		press(l.find_action(3))
		assert(m.pending=="finder" and "徽章" in g.note and f.selected()==a)
		assert(f.related.size()>1)
		var first=f.related[0]
		press(l.FIND_RELATED)
		assert(f.match_index==1)
		var target=f.related[1]
		press(l.find_action(2))
		assert(g.mode=="workshop" and g.choice==target and g.choice!=first)
		assert(g.bag==quantity and g.coins==coins)
	# Open unowned stock, preserve selection and collapse bag/shop round trips.
	g.menu("shop")
	m.move_to(g,126)
	for step in 25:
		key(KEY_H)
		assert(g.mode=="bag" and g.choice==126 and g.choice in m.order and m.tab==m.FILTERS.bag.find("全部"))
		key(KEY_B)
		assert(g.mode=="shop" and g.choice==126 and not m.history)
	assert(g.bag==quantity and g.coins==coins)
	key(KEY_ESCAPE)
	assert(g.mode=="map")

func student():
	g.badges=2
	key(KEY_B)
	g.panels.move_to(g,15)
	press(g.Layout.SUITABLE)
	assert("暂无适用" in g.note)
	var reader=g.db.d.spirits.filter(func(s):return s.primary=="火")[0]
	g.units.append(g.db.create(reader.id,5,g.next_uid))
	g.next_uid+=1
	g.bag[15]=1
	press(g.Layout.SUITABLE)
	assert(g.member==1 and g.bag[15]==1)
	key(KEY_U)
	assert(g.panels.pending=="fitting" and g.bag[15]==1)
	press(g.Layout.MODAL_OK)
	assert(g.db.d.items[15].value in g.db.known(g.units[1]) and g.bag[15]==0)
	key(KEY_T)
	assert("暂无适用" in g.note)
	key(KEY_ESCAPE)

func pin_recipe():
	var r=g.db.d.recipes[41]
	g.coins=300
	g.story.quiet=true
	g.bag[r.first]=0
	key(KEY_C)
	g.panels.move_to(g,r.id)
	press(g.Layout.INCREMENT)
	press(g.Layout.PLAN)
	assert(g.work.plan==r.id and g.work.batches==2)
	var before=g.coins
	key(KEY_ENTER)
	assert(g.coins==before and g.work.batches==2)
	key(KEY_F)
	key(KEY_4)
	press(g.Layout.find_item(8))
	assert(g.panels.finder.selected()==r.first)
	press(g.Layout.find_action(3))
	assert(g.mode=="map")
	for i in 1000:
		if g.mode=="dialog":clear_text()
		if not g.ui.busy and not g.guide.waiting:break
		g.delay=0
		g._process(0.15)
	assert(g.zone==g.db.river.origin and g.bag[r.first]==g.db.mail.harvest)
	assert(not g.save_error)
	g.free()
	boot()
	assert(g.work.plan==r.id and g.work.batches==2)
	key(KEY_C)
	assert(g.mode=="workshop" and g.choice==r.id and g.panels.quantity==2)
	g.bag[r.first]=2*r.cost_a
	g.bag[r.second]=2*r.cost_b
	key(KEY_MINUS)
	key(KEY_ENTER)
	assert(g.coins==before-r.fee and g.work.plan==r.id and g.work.batches==1)
	key(KEY_ESCAPE)
	key(KEY_C)
	assert(g.choice==r.id and g.panels.quantity==1)
	key(KEY_ENTER)
	assert(g.coins==before-2*r.fee and g.work.plan==-1 and not g.work.batches)
	key(KEY_T)
	key(KEY_PLUS)
	key(KEY_T)
	assert(g.work.plan==r.id and g.work.batches==2)
	key(KEY_T)
	assert(g.work.plan==-1 and not g.work.batches)
	var data=g.Saves.read(g,file)
	assert(data and data.work.plan==-1 and data.work.batches==0 and data.coins==before-2*r.fee)
	key(KEY_ESCAPE)
	g.ui.reset(g)
	assert(g.work.plan==-1 and not g.work.batches)

func go():
	seed(71408)
	boot()
	key(KEY_ENTER)
	clear_text()
	check_index()
	student()
	pin_recipe()
	g.free()
	print("PASS FINDER 184 non-purchasing jumps, 3 menus, 12 book filters, empty filters, matching recipient, ingredient navigation, pinned quantities and reload")
	quit()
