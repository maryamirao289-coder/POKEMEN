extends "res://tests/harness.gd"
func tap(area):
	var point=area.get_center()
	click(point.x,point.y)

func coverage(panel):
	var db=g.db
	var skills=db.d.skills
	var reads=0
	var hold=0
	var power=0
	var sky=panel.refit.Matchup.weather(g,panel)
	for s in db.d.spirits:
		var target=panel.sample_opponent(db,(s.id+1)%db.d.spirits.size(),50,false)
		var fixture={"target":target,"origin":"dialog","kind":"对决","challenge":null}
		for lv in [7,50]:
			var u=db.create(s.id,lv,1)
			u.books=[]
			if lv==50:
				for mid in db.books:
					if db.book_ok(u,mid):u.books.append(mid)
			var original=u.duplicate(true)
			var known=db.known(u)
			var ratio=1.0
			for mid in known:
				if skills[mid].power:ratio=maxf(ratio,db.factor(skills[mid].element,target))
			fixture.kind="对决"
			var a=panel.refit.Matchup.build(g,u,fixture)
			assert(a.sky==sky and a.moves.size()==4 and a.labels.size()==4)
			assert(a.moves.all(func(mid):return mid in known and a.moves.count(mid)==1))
			assert(skills[a.moves[0]].power and not skills[a.moves[0]].cost)
			if ratio>1:
				assert(a.moves.any(func(mid):return skills[mid].power and db.factor(skills[mid].element,target)==ratio))
				power+=1
			fixture.kind="收服"
			var b=panel.refit.Matchup.build(g,u,fixture)
			if known.any(func(mid):return skills[mid].effect=="留"):
				assert(b.moves.any(func(mid):return skills[mid].effect=="留"))
				hold+=1
			assert(b.moves.all(func(mid):return mid in known and b.moves.count(mid)==1))
			assert(u==original)
			reads+=2
	print("PASS MATCHUPS ",reads," counterplans, ",hold," hold-back pairs, ",power," effective pairs")

func go():
	boot()
	key(KEY_ENTER)
	clear_text()
	var u=g.lead()
	var panel=g.prep
	var kit=panel.refit
	var original=u.moves.duplicate()
	assert(u.id==0 and u.gear==-1)
	g.pos=g.realm.trainers[0]+Vector2i.UP
	key(KEY_E)
	assert(g.realm.pending==0 and g.mode=="dialog")
	var text=g.story.lines.duplicate()
	var level=g.realm.match_level
	key(KEY_F)
	key(KEY_RIGHT)
	assert(panel.visible and panel.opponent==1)
	var first=panel.target.id
	seed(142)
	var roll=randi()
	seed(142)
	tap(g.Layout.PREP_REFIT)
	assert(kit.visible and kit.tab==kit.MOVES)
	for i in 2:
		key(KEY_TAB)
		assert(kit.rows.is_empty())
		key(KEY_ENTER)
		assert(kit.visible)
	key(KEY_TAB)
	var shown=kit.rows.duplicate()
	# Swap two known moves. Refuse to commit if the save path is blocked.
	tap(kit.position(1))
	tap(kit.cell(shown.find(original[0])))
	assert(kit.item()==original[0] and kit.slot==1 and original==u.moves)
	g.path=file+"/blocked"
	tap(kit.ACCEPT)
	assert(g.save_error and u.moves==original and "保存失败" in kit.notice)
	g.path=file
	tap(kit.ACCEPT)
	assert(not g.save_error and u.moves[1]==original[0] and u.moves[0]==original[1])
	assert(randi()==roll)
	var swapped=u.moves.duplicate()
	key(KEY_R)
	assert(kit.confirm and kit.proposal.size()==4 and u.moves==swapped)
	key(KEY_ESCAPE)
	assert(not kit.confirm and kit.visible and u.moves==swapped)
	key(KEY_R)
	key(KEY_ENTER)
	assert(u.moves==g.db.suggested(u) and not kit.confirm)
	g.bag[200]=2
	g.bag[201]=1
	g.bag[193]=1
	g.bag[195]=1
	tap(kit.category(1))
	assert(kit.rows==[200])
	var slot=0
	while not g.Inventory.try_book(g.db,u,300,slot):slot+=1
	assert(slot<4)
	tap(kit.position(slot))
	key(KEY_ENTER)
	assert(kit.confirm and 300 not in u.moves and g.bag[200]==2)
	tap(g.Layout.PREP_CLOSE)
	assert(not kit.confirm and kit.visible and 300 not in u.moves)
	g.path=file+"/blocked"
	key(KEY_ENTER)
	key(KEY_ENTER)
	assert(g.save_error and 300 not in g.db.known(u) and g.bag[200]==2)
	g.path=file
	key(KEY_ENTER)
	tap(kit.ACCEPT)
	assert(not g.save_error and u.moves[slot]==300 and 300 in g.db.known(u) and g.bag[200]==1)
	assert(not kit.rows)
	var saved=u.moves.duplicate()
	seed(59)
	var expected=randi()
	seed(59)
	tap(kit.COUNTER)
	assert(kit.confirm and kit.plan and u.moves==saved and randi()==expected)
	var suggested=kit.proposal.duplicate()
	key(KEY_R)
	assert(kit.confirm and not kit.plan)
	key(KEY_T)
	assert(kit.confirm and kit.plan and kit.proposal==suggested)
	key(KEY_ENTER)
	assert(u.moves==suggested and g.bag[200]==1 and not kit.plan and not kit.confirm)
	assert(not g.Inventory.revise(g,0,saved))
	key(KEY_H)
	assert(kit.item()==193)
	key(KEY_ENTER)
	assert(u.gear==193 and not g.bag[193] and kit.item()==-1)
	key(KEY_END)
	key(KEY_ENTER)
	assert(u.gear==195 and g.bag[193]==1 and not g.bag[195])
	key(KEY_HOME)
	key(KEY_ENTER)
	assert(u.gear==-1 and g.bag[195]==1)
	for id in g.db.gear:g.bag[id]=1
	key(KEY_H)
	tap(kit.NEXT)
	assert(kit.page()==1 and kit.cursor==kit.PAGE)
	tap(kit.PREVIOUS)
	key(KEY_UP)
	assert(kit.cursor==kit.rows.size()-1 and kit.item()==195)
	key(KEY_DOWN)
	assert(kit.cursor==0)
	key(KEY_END)
	key(KEY_ENTER)
	assert(u.gear==195)
	var stored=g.Saves.read(g,file)
	assert(stored.units[0].moves==u.moves and stored.units[0].gear==195 and stored.bag[200]==1)
	key(KEY_ESCAPE)
	assert(not kit.visible and panel.visible and panel.target.id==first and panel.opponent==1)
	assert(panel.lineup[0].best.id in u.moves)
	key(KEY_ESCAPE)
	assert(g.realm.pending==0 and g.realm.match_level==level and g.story.lines==text and g.mode=="dialog")
	coverage(panel)
	clear_text()
	assert(g.mode=="battle" and g.realm.trainer==0 and u.gear==195 and 300 in u.moves)
	g.free()
	print("PASS REFIT pending trainer, reversed saves, manual confirmation, gear swap, paging, recommended moves, unchanged RNG")
	quit()
