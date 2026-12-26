extends "res://tests/harness.gd"

func reject(data,reason):
	assert(not g.Saves.write(g,file,data),str(reason))
	assert(g.Saves.recover(g,file)[1]=="")
	assert(not g.save_error)

func navigate():
	for i in 1800:
		if g.mode=="dialog":clear_text()
		if not g.ui.busy and not g.guide.waiting:return
		g.delay=0
		g._process(0.16)
	assert(false,"navigation stalled")

func hit(rect):
	var p=rect.get_center()
	click(p.x,p.y)

func go():
	seed(188)
	boot()
	key(KEY_ENTER)
	clear_text()
	var r=g.Layout
	var original=FileAccess.get_file_as_string(file)
	var link=g.Layout.LETTER_READ
	key(KEY_L)
	hit(r.log_tab(g.guide.SCRAPBOOK))
	hit(r.letter(7))
	hit(link)
	assert(g.mode=="journal" and g.note and g.guide.letter_index==7)
	key(KEY_ESCAPE)
	var valid=g.Saves.snapshot(g)
	var failed=0
	for keyname in ["post","work"]:
		for field in valid[keyname]:
			var data=valid.duplicate(true)
			data[keyname].erase(field)
			reject(data,field)
			data[keyname][field]=["x"]
			reject(data,field)
			failed+=2
	for j in 28:
		var a=valid.duplicate(true)
		match j:
			0:a.post.stamps=9
			1:a.post.met=true;a.post.stamps=8
			2:a.post.delivered=true
			3:a.post.jobs[0]=3
			4:a.post.marks[0]=1
			5:a.post.jobs[0]=2;a.post.marks[0]=3
			6:a.post.lenses[0]="0012"
			7:a.post.lenses[0]="00040x"
			8:a.post.letters=[1,1]
			9:a.post.ordered[0]=a.realm.day+1
			10:a.post.orders=1
			11:a.post.ordered[0]=1
			12:a.work.lure=100000
			13:a.work.ready[0]=g.db.mail.renew_steps+1
			14:a.work.ready[0]=g.db.mail.renew_steps
			15:a.work.made=[1,1]
			16:a.post.jobs[7]=2;a.post.marks[7]=1
			17:a.zone=21;a.pos=[4,5]
			18:a.realm.room=14
			19:a.realm.day=2147483648
			20:a.work.plan=2
			21:a.work.batches=2
			22:a.work.plan=g.db.d.recipes.size();a.work.batches=1
			23:a.work.plan=0;a.work.batches=g.db.economy.purchase_limit+1
			24:a.erase("exhibits")
			25:a.claimed=[50]
			26:a.claimed=[51]
			27:a.claimed=[52]
		reject(a,j)
		failed+=1
	assert(FileAccess.get_file_as_string(file)==original)
	# Both actions in the letters page resolve into live cabin interactions.
	g.badges=2
	g.sea.flags=127
	g.post.stamps=g.db.d.isles.size()
	g.story.quiet=true
	for i in 8:
		key(KEY_L)
		hit(r.log_tab(g.guide.SCRAPBOOK))
		hit(r.letter(i))
		assert(g.guide.letter_index==i)
		hit(link)
		navigate()
		assert(g.mode=="map" and i in g.post.letters)
		key(KEY_L)
		hit(r.log_tab(g.guide.SCRAPBOOK))
		hit(r.LETTER_JOB)
		navigate()
		assert(g.mode=="shipping" and g.post.modal=="order")
		var row=g.post.today(g,i)
		key(KEY_C)
		assert(g.mode=="workshop" and g.choice==row.id)
		key(KEY_ESCAPE)
		var old=g.coins
		g.bag[row.item]=row.amount
		assert(g.post.order(g,i)=="")
		assert(g.coins>old and g.bag[row.item]==0)
		assert(not g.save_error)
		g.free()
		boot()
		assert(i in g.post.letters and g.post.orders==i+1)
		assert(g.post.order(g,i)!="")
	var last=g.post.today(g,7)
	g.realm.day+=1
	assert(g.post.today(g,7).id!=last.id)
	g.free()
	await create_timer(0.2).timeout
	print("PASS MAILGUARD ",failed," malformed records, 16 journal routes, 8 reboots, daily lock")
	quit()
