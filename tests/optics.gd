extends "res://tests/harness.gd"
var layouts=0
var light_passes=0

func verify(l):
	var solved=l.trace()
	assert(l.beam==l.lit.size())
	var cell=Vector2i(0,l.spec.entry)
	var incoming=Vector2i.LEFT
	var lit={}
	# Reference walker starts at the emitter. Rotate each port vector
	# from its two neighboring positions, independently of the bit mask.
	while l.lookup.has(cell):
		var i=l.lookup[cell]
		if i in lit:break
		var a=l.path[i-1]-cell if i else Vector2i.LEFT
		var b=l.path[i+1]-cell if i+1<l.path.size() else Vector2i.RIGHT
		for _quarter in int(l.angle[i]):
			a=Vector2i(-a.y,a.x)
			b=Vector2i(-b.y,b.x)
		if incoming!=a and incoming!=b:break
		var outgoing=a if incoming==b else b
		assert(l.lit.has(i) and l.lit[i][0]==lit.size())
		lit[i]=true
		cell+=outgoing
		incoming=-outgoing
	assert(lit.size()==l.beam)
	var end=cell==l.path[-1]+Vector2i.RIGHT
	assert(l.reached==end)
	assert(solved==(end and lit.size()==l.path.size()))
	if solved:light_passes+=1
	layouts+=1

func go():
	seed(5289)
	boot()
	key(KEY_ENTER)
	clear_text()
	var l=g.post.lamps
	for spec in g.db.d.lenses:
		var size=spec.roster.length()
		l.begin(g,spec.id)
		var original=l.angle
		key(KEY_ENTER)
		var angled=l.angle
		key(KEY_R)
		assert(l.angle==original and not l.turns)
		key(KEY_BACKSPACE)
		assert(l.angle==angled and l.turns==1)
		var target=l.UNDO.get_center()
		click(target.x,target.y)
		assert(l.angle==original and l.turns==0)
		key(KEY_BACKSPACE)
		assert(l.angle==original)
		for code in (4096 if spec.id==0 else 500):
			l.angle=""
			for i in size:l.angle+=str((code>>(i*2))&3 if spec.id==0 else randi_range(0,3))
			verify(l)
		l.angle="0".repeat(size)
		verify(l)
		assert(l.solved)
		for i in size:
			for k in 3:
				l.angle="0".repeat(i)+str(k+1)+"0".repeat(size-i-1)
				verify(l)
				assert(l.solved==((k+1)==2 and l.shape[i] in [5,10]))
		l.angle=original
		l.trace()
		for j in size:
			if l.solved:break
			key(KEY_H)
		assert(l.solved)
	g.free()
	await create_timer(0.1).timeout
	print("PASS OPTICS ",layouts," independent port walks, ",light_passes," solutions, hint, undo, reset")
	quit()
