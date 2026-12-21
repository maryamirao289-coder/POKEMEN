extends SceneTree
const C=preload("res://systems/combat.gd")
func _initialize():go.call_deferred()
func go():
	seed(947)
	var g=load("res://Main.tscn").instantiate()
	g.path="user://scenario_"+str(OS.get_process_id())+str(Time.get_ticks_usec())+".json"
	var gpath=g.path
	root.add_child(g)
	for i in g.starters:
		g.units.append(g.db.create(i,2,g.next_uid))
		g.next_uid+=1
	g.mode="map"
	for i in 2:
		g.travel(i)
		g.heal()
		if i:
			for u in g.party():u.lv=6
			g.heal()
		g.pos=Vector2i(24,7 if i else 9)
		g.World.interact(g)
		assert(g.mode=="battle" and g.enemy.boss)
		for j in 45:
			if g.mode!="battle":break
			var u=g.lead()
			g.choice=u.moves.find(C.ai(g.db,u,g.enemy))
			C.act(g)
		assert(g.badges==i+1)
		print("Guardian ",i," passed in ",g.turn-1)
	for s in g.db.d.spirits:
		var u=g.db.create(s.id,15,999)
		var v=g.db.create((s.id+1)%g.db.d.spirits.size(),15,1000)
		assert(g.db.known(u).size()>=12)
		for m in g.db.known(u):
			g.db.reset(u)
			g.db.reset(v)
			u.energy=4
			v.hp=200
			C.action(g.db,u,v,m)
			assert(g.db.equip(u,3,m))
			assert(u.moves.size()==4)
		assert(not g.db.equip(u,4,u.moves[0]))
		assert(not g.db.equip(u,0,999))
	var a=g.db.create(0,4,1)
	assert(not g.db.equip(a,0,8) or a.moves.any(func(id):return g.db.d.skills[id].cost==0 and g.db.d.skills[id].power>0))
	var b=g.db.create(9,3,2)
	b.state="眠"
	b.left=1
	C.action(g.db,b,a,b.moves[0])
	assert(b.state=="" and b.awake==2)
	g.free()
	await create_timer(0.3).timeout
	for ext in ["",".bak"]:
		if FileAccess.file_exists(gpath+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(gpath+ext))
	print("PASS all moves + guardian checks")
	quit()
