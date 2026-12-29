extends SceneTree
var g
var file
const QA_DIR="res://tests/.runs"
func _initialize():
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	var base=QA_DIR
	# The runner passes only a random ID, never a user-controlled save path.
	var run=OS.get_environment("WINDBELL_RUN_ID")
	if not run.is_empty():
		if run.length()!=32 or not run.is_valid_hex_number(false):
			printerr("Invalid test run ID")
			quit(1)
			return
		base=QA_DIR+"/wb-"+run+"/saves"
		if not FileAccess.file_exists(base.get_base_dir()+"/.windbell-run"):
			printerr("Missing test workspace")
			quit(1)
			return
	var dir=ProjectSettings.globalize_path(base)
	if DirAccess.make_dir_recursive_absolute(dir)!=OK:
		printerr("Cannot create isolated test saves: ",dir)
		quit(1)
		return
	file=base+"/%s-%d-%d.json"%[get_script().resource_path.get_file().get_basename(),OS.get_process_id(),Time.get_ticks_usec()]
	go.call_deferred()
func go():
	assert(false,"Override go in a test")
func _finalize():
	if not file:return
	var base=ProjectSettings.globalize_path(file) # isolated fixture, never user://
	for tail in ["",".legacy",".league",".online",".slot1",".slot2",".slot3",".checkpoint1",".checkpoint2",".checkpoint3"]:
		for ext in ["",".tmp",".bak",".bak.tmp"]:
			if FileAccess.file_exists(base+tail+ext):
				DirAccess.remove_absolute(base+tail+ext)
func drain_audio():
	# The Dummy driver mixes on its own thread, even in a hidden window.
	# Wait for the last audio block instead of relying on a single GPU frame.
	if DisplayServer.get_name()!="headless":await create_timer(0.32).timeout

func boot():
	g=load("res://Main.tscn").instantiate()
	g.path=file
	root.add_child(g)
	# Tests dispatch their own events. Never let desktop input steer a fixture.
	g.set_process_input(false)
# Map/UI fixtures that need every downstream area accessible. Full play and
# save migration tests reach these same states through normal key events.
func open_river():
	var data=g.river.serialize().duplicate(true)
	for r in g.db.d.fishways:
		if r.duel and r.zone not in g.realm.defeated:g.realm.defeated.append(r.zone)
		data.met|=1<<r.id
		data.opened|=1<<r.id
		data.levels[r.id]=r.ladder
		data.turns[r.id]=g.river.pool.distance(r.initial,r.ladder)
		data.best[r.id]=data.turns[r.id]
	g.river.restore(g,data)
func open_sand():
	for row in g.db.d.ruins:
		if row.duel and row.zone not in g.realm.defeated:g.realm.defeated.append(row.zone)
		g.sand.met|=1<<row.id
		g.sand.opened|=1<<row.id
		g.sand.boards[row.id]=g.db.d.strata[row.id].pattern
func open_tour():
	for v in g.db.d.venues:
		if v.duel and v.zone not in g.realm.defeated:g.realm.defeated.append(v.zone)
		g.tour.met|=1<<v.id
		g.tour.played|=1<<v.id
		g.tour.parts[v.id]=[0,0,0]
func open_south():
	for v in g.db.d.slopes:
		if v.duel and v.zone not in g.realm.defeated:g.realm.defeated.append(v.zone)
		g.monsoon.met|=1<<v.id
		g.monsoon.woven|=1<<v.id
		if v.id not in g.monsoon.order:g.monsoon.order.append(v.id)
		g.monsoon.drafts[v.id]=g.monsoon.Weave.initial(g.db.d.weaves[v.id])
func own_south():
	open_south()
	for v in g.db.d.slopes:
		var job=g.db.d.rain_jobs[v.id]
		g.monsoon.jobs[v.id]=3
		if job.condition=="手艺":g.work.made.append(g.db.by_product[job.product].id)
		if job.condition=="精绣":g.monsoon.master|=1<<v.id
		if job.condition=="馆印":g.museum.stages[v.zone-g.db.rail.origin]=g.museum.SEALED
func shot(name):
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().is_empty():return
	g.timer=0
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	pic.resize(960,540,Image.INTERPOLATE_NEAREST)
	pic.save_png(OS.get_cmdline_user_args()[0]+"/"+name+".png")
func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g.delay=0
	g._input(e)
func clear_text():
	for i in 25:
		if g.mode not in ["result","dialog"]:break
		key(KEY_SPACE)
func prepare_starter(advance:Callable,counter=false):
	var panel=g.prep
	var kit=panel.refit
	advance.call(KEY_F)
	assert(panel.visible)
	var chosen=g.active
	var best=-1.0
	for i in g.party().size():
		var u=g.units[i]
		if not u.hp:continue
		if i!=panel.selected:
			var cell=g.Layout.prep_slot(i).get_center()
			click(cell.x,cell.y)
		assert(panel.selected==i)
		advance.call(KEY_K)
		assert(kit.visible)
		advance.call(KEY_T if counter else KEY_R)
		assert(kit.confirm and kit.proposal.size()==4)
		# Keep manuals if the recommendation would remove the only
		# advantageous move already on the current bar.
		var row=panel.lineup[i]
		if row.factor>1 and not kit.proposal.any(func(mid):return g.db.d.skills[mid].power and g.db.factor(g.db.d.skills[mid].element,panel.target)>=row.factor):
			assert(not counter,"A stronger type matchup was left out")
			advance.call(KEY_ESCAPE)
		else:advance.call(KEY_ENTER)
		advance.call(KEY_ESCAPE)
		row=panel.lineup[i]
		var score=row.factor/row.incoming * float(u.hp)/g.db.stat(u,0)
		if score>best:
			chosen=i
			best=score
	var rect=g.Layout.prep_slot(chosen)
	click(rect.get_center().x,rect.get_center().y)
	advance.call(KEY_ENTER)
	advance.call(KEY_ESCAPE)
	assert(g.active==chosen and g.realm.pending>=0 and g.mode=="dialog" and not g.save_error)

func resume_from_camp(task):
	assert(g.mode=="map" and "营地恢复" in g.note and g.guide.tracked==task)
	assert(g.party().all(func(u):return u.hp==g.db.stat(u,0)))
	key(KEY_V)
	assert(g.mode=="tracking" and g.choice==task)
	key(KEY_ENTER)
func walk_to(x,y):
	var dest=Vector2i(x,y)
	var steps={g.pos:[]}
	var queue=[g.pos]
	while not queue.is_empty():
		var p=queue.pop_front()
		if p==dest:break
		for d in g.realm.DIRS:
			if not steps.has(p+d) and not g.blocked(p+d):
				steps[p+d]=steps[p]+[d]
				queue.append(p+d)
	assert(steps.has(dest),"blocked "+str(dest))
	for d in steps[dest]:g.World.walk(g,d)
	g.moving=false
	assert(g.pos==dest)
func visit(x,y):
	walk_to(x,y)
	key(KEY_E)
	clear_text()
func click(x,y):
	var e=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g.delay=0
	g._input(e)
