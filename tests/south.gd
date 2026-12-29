extends "res://tests/sand.gd"
# Live navigation for an eight-stop journey. No writing progression flags or
# injecting puzzle drafts. Use the on-screen hint to test the actual controls.
var completed=[]
var prompts_seen=[]
var choice=0
var paused_once=false
var crafted=false
var guided=0
var regroup=false

func context():
	var m=g.monsoon
	return str([g.zone,g.pos,g.mode,g.guide.destination,g.guide.follow_id,g.ui.busy,g.guide.waiting,g.note,g.realm.room,m.met,m.woven,m.master,m.jobs,m.pending,g.save_error])

func restore_south():
	var state=g.monsoon.serialize()
	var current=g.guide.node(g)
	assert(g.save_game(),context())
	var copy=g.Saves.read(g,file)
	assert(copy and copy.monsoon==state,context())
	g.free()
	boot()
	g.ui.effects=false
	assert(g.monsoon.serialize()==state and g.guide.node(g)==current,context())

func gesture(loom,a,b):
	var press=InputEventMouseButton.new()
	press.pressed=true
	press.button_index=MOUSE_BUTTON_LEFT
	press.position=loom.cell(a.x,a.y).get_center()
	g._input(press)
	var drag=InputEventMouseMotion.new()
	drag.position=loom.cell(b.x,b.y).get_center()
	drag.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(drag)
	press.position=drag.position
	press.pressed=false
	g._input(press)

func connect_lines():
	var loom=g.monsoon.loom
	var id=loom.piece
	if not id and not paused_once:
		key(KEY_ENTER)
		assert(loom.notice and g.mode=="loom")
		key(KEY_DOWN)
		assert(loom.notice and not loom.moves[0])
		gesture(loom,Vector2i.ZERO,Vector2i(3,0))
		assert(loom.done(0),str(loom.moves))
		key(KEY_Z)
		assert(loom.moves[0]=="RR")
		tap(loom.button(1))
		assert(loom.moves[0]=="")
		tap(loom.button(0))
		key(KEY_TAB)
		assert(loom.selected==1)
		tap(loom.cell(1,0))
		assert(loom.selected==0 and loom.moves[0]=="R")
		var draft=loom.moves.duplicate()
		tap(loom.BACK)
		assert(g.mode=="map" and g.monsoon.drafts[id]==draft)
		restore_south()
		assert(g.monsoon.drafts[id]==draft)
		paused_once=true
		g.guide.track(g,g.db.monsoon.task)
		return
	if not loom.replay:completed.append(id)
	for k in loom.moves.size():
		if k%2:tap(loom.thread(k))
		else:key(KEY_1+k)
		if loom.done(k):continue
		for j in 14:
			if loom.done(k):break
			if j%2:key(KEY_F)
			else:tap(loom.button(2))
			var aim=loom.preview
			var delta=aim-loom.path(k).back()
			assert(loom.selected==k and aim.x>=0 and delta in loom.W.DELTA,context())
			var before=loom.moves[k].length()
			if (j+k)%2:tap(loom.cell(aim.x,aim.y))
			else:key([KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT][loom.W.DELTA.find(delta)])
			guided+=1
			assert(loom.moves[k].length()==before+1,str([id,k,loom.moves,loom.notice]))
	assert(loom.solved(),str([id,loom.moves]))
	if id%2:tap(loom.button(3))
	else:key(KEY_E)
	assert(g.mode=="dialog" and not g.save_error,context())

func route(until=""):
	for tick in 5200:
		if g.mode==until:return
		if g.mode=="map" and not g.ui.busy and not g.guide.waiting:return
		match g.mode:
			"loom":connect_lines()
			"rain_prompt":
				var pending=g.monsoon.pending
				prompts_seen.append(pending)
				if pending=="ending" and choice==1:key(KEY_RIGHT)
				if pending in ["watch","observe","give"]:tap(g.monsoon.LEFT)
				else:key(KEY_ENTER)
			"workshop":
				assert(not crafted and g.choice==g.db.by_product[198].id,context())
				key(KEY_ENTER)
				assert(g.choice in g.work.made and g.bag[198]>=1,context())
				crafted=true
				key(KEY_ESCAPE)
				assert(g.mode=="map" and g.guide.waiting,context())
			"identify":
				var row=g.museum.row_at(g)
				assert(row.zone==54)
				tap(g.Layout.candidate(g.museum.options.find(row.species)))
			"dialog":
				if regroup and g.realm.pending>=0 and not g.story.page:
					prepare_starter(key)
					regroup=false
				step()
			_:step()
		assert(not g.save_error,context())
	assert(false,"Route stalled "+context())

func inspect_save():
	var sample=g.Saves.snapshot(g)
	assert(g.Saves.validate(g,sample.duplicate(true)))
	for key in sample.monsoon:
		var other=sample.duplicate(true)
		other.monsoon.erase(key)
		assert(not g.Saves.validate(g,other),str(key))
	for value in [[],[0,0,1,2,3,4,5,6],[0,1,3,2,4,5,6,7],[0,1,2,3,5,4,7,6]]:
		var other=sample.duplicate(true)
		other.monsoon.order=value
		assert(not g.Saves.validate(g,other))
	for value in [["L",""],["RRRR",""],["R",""],["","P"],["UD",1],[]]:
		var other=sample.duplicate(true)
		other.monsoon.drafts[0]=value
		assert(not g.Saves.validate(g,other))
	for field in ["met","woven","master","ending"]:
		for value in [-1,256,true,null]:
			var other=sample.duplicate(true)
			other.monsoon[field]=value
			assert(not g.Saves.validate(g,other))
	var before=sample.duplicate(true)
	before.monsoon.jobs[0]=1
	assert(not g.Saves.validate(g,before))

func watch(v):
	var family=v.family+7
	var job=g.db.d.rain_jobs[v.id]
	g.guide.start(g,[v.zone,"H"])
	route()
	var first=g.db.form_start[family]-1
	g.menu("dex")
	g.panels.move_to(g,first)
	key(KEY_G)
	route("battle")
	assert(g.mode=="battle" and g.enemy.id==family and g.enemy.lv==v.level and not g.db.evolved(g.enemy),context())
	var start=g.units.size()
	var before=g.coins
	var xp=g.lead().xp
	if v.id==0:
		key(KEY_X)
		route()
		assert(g.coins==before and not g.monsoon.bonded(g,v.id) and g.mode=="map",context())
		key(KEY_E)
		route("battle")
	assert(g.mode=="battle")
	catch_visitor()
	assert(g.units.size()==start+1 and g.units.back().id==family and g.monsoon.bonded(g,v.id),context())
	assert(g.coins==before and g.lead().xp==xp)
	g.guide.start(g,[v.zone,"K"])
	route("dialog")
	assert(g.mode=="dialog")
	assert(g.mode!="battle",context())
	route()
	assert(g.units.size()==start+1)

func catch_visitor():
	for tick in 24:
		if g.mode!="battle":break
		if g.picker=="替补":key(KEY_ENTER)
		if g.enemy.hp*100>g.db.math.safe_hp*g.db.stat(g.enemy,0):
			var u=g.lead()
			var strongest=0
			for k in u.moves.size():
				var move=g.db.d.skills[u.moves[k]]
				if move.cost>u.energy:continue
				var hit=g.Combat.damage(g.db,u,g.enemy,move)
				if hit>strongest:g.choice=k;strongest=hit
			assert(strongest>0)
			key(KEY_ENTER)
		else:
			key(KEY_B)
			key(KEY_R)
			key(KEY_ENTER)
		g._process(2.0)
	assert(g.mode!="battle",context())
	route()

func rest_at(v,point):
	key(KEY_R)
	g.guide.start(g,[v.zone,"H"])
	route()
	g.guide.start(g,[v.zone,[point.x,point.y]])
	route()
	assert(g.zone==v.zone and g.pos==point and g.story.quiet,context())
	key(KEY_R)

func survey_grass():
	# Physical steps, standard grass rolls, normal move and ball choice.
	# No survey whistle, forced encounters, changes to weather or enemy HP.
	assert(g.story.quiet and not (g.sea.flags&g.db.d.survey[0].flag))
	var total=0
	var wild=0
	var base=g.units.size()
	var used=g.bag[196]+g.bag[197]
	var seen=[]
	for v in g.db.d.slopes:
		var first=v.family
		var z=v.zone
		g.guide.start(g,[z,"H"])
		route()
		key(KEY_I)
		key(KEY_X)
		var grid=g.panels.album
		tap(grid.category(grid.REGIONS.find("南麓")))
		tap(grid.group(grid.STATUS.find("未结缘")))
		assert(grid.selected()==first,str([grid.selected(),first]))
		tap(grid.GO)
		route()
		assert(g.zone==z and g.grass(g.pos) and g.story.quiet,context())
		var pair=[]
		for y in g.realm.SIZE.y:
			if pair:break
			for x in g.realm.SIZE.x-1:
				var pt=Vector2i(x,y)
				if not g.grass(pt) or not g.grass(pt+Vector2i.RIGHT):continue
				if g.blocked(pt) or g.blocked(pt+Vector2i.RIGHT):continue
				pair=[pt,pt+Vector2i.RIGHT]
				break
		assert(pair,context())
		g.guide.start(g,[z,[pair[0].x,pair[0].y]])
		route()
		assert(g.pos==pair.front(),context())
		key(KEY_R)
		assert(not g.story.quiet and g.db.tracking(g,z)<0)
		var collected=[]
		var rolls=0
		var walked=0
		for tick in 5000:
			if collected.size()==7:break
			var old=g.pos
			key(KEY_RIGHT if old==pair[0] else KEY_LEFT)
			assert(old!=g.pos and g.pos in pair and g.grass(g.pos),context())
			walked+=1
			if g.mode!="battle":continue
			rolls+=1
			var id=g.enemy.id
			var level=g.enemy.lv
			assert(id>=first and id<first+7 and not id in g.db.watchers,str([first,id]))
			var h=g.db.habitats[id][0]
			assert(level>=h.low and level<=h.high and h.node==z)
			var spot=g.pos
			if id in collected:
				key(KEY_X)
				route()
				continue
			var before=g.units.size()
			catch_visitor()
			if g.units.size()==before+1:
				var pal=g.units.back()
				assert(pal.id==id and pal.lv==level and g.guide.known(g,id))
				assert(g.db.battle_level(pal)==mini(level,g.db.command_limit))
				collected.append(id)
				seen.append(id)
			if g.pos!=spot or g.lead().hp*2<g.db.stat(g.lead(),0):rest_at(v,spot)
		assert(collected.size()==7 and rolls>=7 and rolls<walked,str([v.name,collected,walked,rolls]))
		key(KEY_R)
		wild+=rolls
		total+=walked
		restore_south()
		for id in collected:assert(g.guide.known(g,id))
		print("SURVEY ",v.name," grass=",walked," rolls=",rolls," first contacts=",collected)
	assert(seen.size()==56 and g.units.size()==base+56 and g.story.quiet)
	for id in g.db.south_families:assert(g.guide.known(g,id))
	for id in [84,85,86]:
		var q=g.db.d.quests[id]
		assert(g.Progress.goal(g,q)>=q.goal)
		key(KEY_J)
		g.panels.move_to(g,id)
		key(KEY_ENTER)
		assert(id in g.claimed and not g.save_error,context())
		key(KEY_ESCAPE)
	restore_south()
	print("PASS FIELD SURVEY 56 wild and 8 watchers, ",total," grass steps, ",wild," random battles, ",used-g.bag[196]-g.bag[197]," new balls used, 3 collection awards and restart")

func go():
	seed(431032)
	boot()
	key(KEY_ENTER)
	clear_text()
	party()
	g.ui.effects=false
	g.bag[196]=250
	g.bag[197]=250
	key(KEY_G)
	tap(g.Layout.ATLAS_SOUTH)
	assert(g.guide.south_page and g.guide.chart_ids(g)==range(52,60))
	tap(g.guide.cell(g,52))
	assert(g.mode=="atlas" and "徽章" in g.note,context())
	key(KEY_ESCAPE)
	g.badges=1
	g.Progress.sync_command(g)
	for u in g.units:g.db.recruit(u)
	key(KEY_V)
	for i in 7:key(KEY_TAB)
	var id=g.db.monsoon.task
	assert(g.choice==id,context())
	key(KEY_ENTER)
	route()
	assert(paused_once and g.monsoon.woven==15 and "徽章" in g.note,context())
	assert(g.post.gate(g,56) and g.post.gate(g,59))
	g.badges=2
	g.Progress.sync_command(g)
	g.guide.track(g,id)
	route("rain_prompt")
	for attempt in 4:
		if g.mode=="rain_prompt":break
		regroup=true
		resume_from_camp(id)
		route("rain_prompt")
	assert(g.mode=="rain_prompt" and g.monsoon.pending=="ending",context())
	assert(g.monsoon.woven==255 and g.monsoon.order==range(8) and not g.monsoon.ending,context())
	tap(g.monsoon.CLOSE)
	assert(g.mode=="map" and not g.monsoon.ending,context())
	var before=g.Saves.snapshot(g).duplicate(true)
	for branch in 2:
		if branch:g.Saves.restore(g,before)
		choice=branch
		g.guide.track(g,id)
		route()
		assert(g.monsoon.ending==branch+1 and g.guide.progress(g,id)==[9,9],context())
		assert(g.coins==before.coins+g.db.monsoon.coins and not g.guide.next(g,id))
		g.guide.start(g,[59,"N"])
		route("dialog")
		assert(g.monsoon.conclusion(g) in g.story.lines)
		route()
		assert(g.coins==before.coins+g.db.monsoon.coins)
		restore_south()
	for v in g.db.d.slopes:
		var i=v.id
		if i==0:g.realm.minutes=1250
		if i==1:g.bag[185]=0
		if i==4:g.bag[198]=0
		if i==6:g.realm.minutes=660
		key(KEY_L)
		assert(g.choice==g.guide.SOUTH_LOG)
		tap(g.Layout.river_row(i))
		tap(g.Layout.river_action(3))
		assert(g.mode=="tracking" and g.choice==id+1+i)
		key(KEY_ENTER)
		route()
		assert(g.monsoon.jobs[i]==3 and g.guide.progress(g,id+1+i)==[4,4],context())
		assert(not g.guide.next(g,id+1+i))
		if not g.monsoon.expert(i):
			key(KEY_L)
			tap(g.Layout.river_row(i))
			tap(g.Layout.river_action(1))
			route()
		assert(g.monsoon.expert(i),context())
		restore_south()
		if v.zone not in g.realm.defeated:
			g.guide.start(g,[v.zone,"T"])
			route()
		assert(v.zone in g.realm.defeated,context())
		g.guide.start(g,[v.zone,"B"])
		route()
		assert(v.zone in g.story.chests,context())
		var coins=g.coins
		var bag=g.bag.duplicate()
		for code in ["W","Q"]:
			g.guide.start(g,[v.zone,code])
			route()
		assert(g.coins==coins and g.bag==bag)
		watch(v)
	assert(completed==range(16) and crafted and g.monsoon.master==255,str(completed))
	assert("observe" in prompts_seen and "watch" in prompts_seen and prompts_seen.count("give")==2)
	inspect_save()
	if "--survey" in OS.get_cmdline_user_args():survey_grass()
	g.guide.start(g,[52,"X"])
	route()
	assert(g.zone==2 and not g.blocked(g.pos) and not g.guide.waiting,context())
	restore_south()
	print("PASS SOUTH 16 looms, ",guided," hints, 8 quests, 8 rare captures, 2 endings, ",turns," combat rounds, ",transitions," transitions, return to bamboo and corrupt drafts")
	g.free()
	quit()
