extends "res://tests/harness.gd"
# Every book must teach exactly once, without displacing a move automatically.
func go():
	seed(6032)
	boot()
	key(KEY_ENTER)
	clear_text()
	g.coins=70000
	g.badges=2
	var readers={}
	var shop=0
	var artisan=0
	var tests=0
	for book in g.db.d.items:
		if book.effect!="技能书":continue
		var row=g.db.d.skills[book.value]
		var right=-1
		var wrong=-1
		for s in g.db.d.spirits:
			var allowed=row.element in [s.primary,s.secondary]
			assert(g.db.book_ok({"id":s.id},row.id)==allowed)
			tests+=1
			if s.id in g.db.watchers:continue # recipient fixtures predate the southern story flags
			if allowed and (right<0 or s.primary!=row.element):right=s.id
			if not allowed:wrong=s.id
		assert(right>=0 and wrong>=0)
		for id in [wrong,right]:
			g.units.append(g.db.create(id,5,g.next_uid))
			g.next_uid+=1
		var idx=g.units.size()-1
		var student=g.units[idx]
		var original=student.moves.duplicate()
		var before=g.coins
		var bag=g.bag[book.id]
		key(KEY_B)
		g.panels.move_to(g,book.id)
		if book.badges:
			g.badges=book.badges-1
			key(KEY_ENTER)
			assert(g.bag[book.id]==bag and g.coins==before)
			g.badges=2
		if book.id in g.db.restricted:
			key(KEY_ENTER)
			assert(g.coins==before and g.bag[book.id]==bag)
			g.Inventory.receive(g,book.id,2)
			artisan+=1
		else:
			key(KEY_PLUS)
			key(KEY_ENTER)
			assert(g.coins==before-book.price*2 and g.bag[book.id]==bag+2,book.name+" "+g.note)
			shop+=1
		g.member=idx-1
		key(KEY_U)
		assert(g.bag[book.id]==bag+2 and not g.units[idx-1].has("books"))
		key(KEY_D)
		assert(g.member==idx)
		key(KEY_U)
		assert(g.panels.pending=="fitting" and g.panels.book_slot==-1)
		assert(g.bag[book.id]==bag+2 and not student.has("books"))
		key(KEY_ENTER)
		assert(g.bag[book.id]==bag+1 and student.books==[row.id])
		assert(student.moves==original and g.db.known(student).count(row.id)==1)
		key(KEY_U)
		assert(g.bag[book.id]==bag+1 and student.books.size()==1)
		assert(g.db.equip(student,3,row.id) and student.moves.size()==4)
		student.lv=50
		student.species=g.db.number(student)
		assert(g.db.known(student).count(row.id)==1)
		readers[idx]=row.id
		key(KEY_ESCAPE)
	assert(shop+artisan==g.db.books.size())
	assert(g.save_game())
	g.free()
	boot()
	for who in readers:
		var u=g.units[who]
		assert(u.books==[readers[who]] and u.moves[3]==readers[who])
	g.free()
	await create_timer(0.1).timeout
	print("PASS MANUALS ",shop," available, ",artisan," workshop only, ",tests," affinities, badge gate, stock, duplicate, equipped and restored")
	quit()
