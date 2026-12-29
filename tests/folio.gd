extends "res://tests/harness.gd"

func hit(rect):
	var p=rect.get_center()
	click(p.x,p.y)

func go():
	seed(2361)
	boot()
	key(KEY_ENTER)
	clear_text()
	var m=g.panels
	var db=g.db
	var r=g.Layout
	var known_before=g.records.seen.duplicate()
	var owned_before=g.records.bonded.duplicate()
	assert(db.notes.size()==db.d.spirits.size() and db.mail_families.size()==64)
	g.menu("dex")
	hit(r.FILTER)
	hit(r.SECONDARY)
	hit(r.INDEX)
	for i in [0,1,0,0,11]:hit(r.numpad(i))
	assert(m.pending=="index" and g.note)
	hit(r.INDEX_CLEAR)
	for i in [2,7,5,11]:hit(r.numpad(i))
	assert(not m.pending and g.choice==385 and m.tab==0 and not m.element)
	key(KEY_KP_0)
	key(KEY_KP_0)
	key(KEY_KP_4)
	key(KEY_BACKSPACE)
	key(KEY_KP_1)
	key(KEY_ENTER)
	assert(g.choice==0 and m.pending=="")
	key(KEY_SLASH)
	key(KEY_ESCAPE)
	assert(not m.pending)
	var checked=0
	for f in db.dex:
		for digit in str(f.id):key(KEY_0+int(digit))
		key(KEY_ENTER)
		assert(g.choice==f.id-1 and g.choice in m.order)
		hit(r.action(4,5))
		assert(m.pending=="folio")
		var books=m.folio.books(db,f.family)
		assert(books.size() in [8,16])
		assert(r.folio_book(books.size()-1).end.y<r.FOLIO_OPEN.position.y)
		for item in books:
			assert(db.book_ok({"id":f.family},db.d.items[item].value))
		var habitats=[]
		for link in db.habitats[f.family]:
			var spot=m.habitat(g)
			assert(spot not in habitats)
			habitats.append(spot)
			hit(r.folio_key(2))
		assert(m.habitat(g)==habitats[0])
		hit(r.folio_key(4))
		assert(m.pending=="learn")
		hit(r.MODAL_NO)
		assert(m.pending=="folio")
		key(KEY_ESCAPE)
		assert(not m.pending)
		checked+=1
	assert(known_before==g.records.seen and owned_before==g.records.bonded)
	key(KEY_HOME)
	key(KEY_R)
	key(KEY_N)
	var spot=m.habitat(g)
	hit(r.folio_book(5))
	var item=m.folio.books(db,0)[5]
	assert(m.folio.volume==5)
	hit(r.FOLIO_OPEN)
	assert(g.mode=="workshop" and db.d.recipes[g.choice].item==item)
	key(KEY_ESCAPE)
	assert(g.mode=="dex" and m.pending=="folio" and m.folio.volume==5 and m.habitat(g)==spot)
	hit(r.folio_book(0))
	hit(r.folio_book(0))
	assert(g.mode=="shop" and g.choice==14)
	var price=db.d.items[g.choice].price
	g.coins=price-1
	key(KEY_ENTER)
	assert(g.bag[14]==0 and g.coins==price-1 and "还差 1" in g.note)
	g.coins=price
	key(KEY_ENTER)
	assert(g.bag[14]==1 and not g.coins)
	key(KEY_ESCAPE)
	hit(r.FOLIO_OPEN)
	assert(g.mode=="bag" and g.choice==14 and g.member==0)
	key(KEY_ESCAPE)
	hit(r.folio_key(0))
	assert(db.dex[g.choice].family==db.d.spirits.back().id)
	hit(r.folio_key(1))
	assert(g.choice==0)
	key(KEY_R)
	m.tab=m.FILTERS.dex.find("邮路")
	m.rebuild(g)
	assert(m.order.size()==128)
	key(KEY_R)
	for i in 64:
		assert(db.dex[g.choice].family==145+i)
		key(KEY_RIGHT)
	assert(g.choice==258)
	key(KEY_ESCAPE)
	assert(g.Progress.goal(g,db.d.quests[30])==0)
	for f in db.dex:
		g.records.bonded[f.id]=true
	assert(g.Progress.goal(g,db.d.quests[30])==64)
	# A habitat on floor zero is valid. A link to a later floor must
	# select that floor without bypassing the story or badge requirements.
	for family in [465,556]:
		g.menu("dex")
		m.move_to(g,db.form_start[family]-1)
		var target=m.habitat(g)
		assert(target.has("tower") and target.tower==db.clock_families[family])
		key(KEY_G)
		assert(g.mode=="tower" and g.tower.page=="select" and g.tower.cursor==target.tower)
		key(KEY_ENTER)
		assert(g.mode=="tower" and g.tower.page=="select" and not g.tower.best)
		key(KEY_ESCAPE)
	g.free()
	await create_timer(0.1).timeout
	print("PASS FOLIO ",checked," form numbers, habitats, filters, mouse, books, history, 64 island families")
	quit()
