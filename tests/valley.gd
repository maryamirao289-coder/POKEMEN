extends "res://tests/campaign.gd"
# Detour after badge one. Keep the original starter and five early catches.
# No grants, level edits, inventory edits, quest flags or pre-solved boards.
var line_steps=0
var gear=0
var manuals=0
var fought=[]
var tries=0
var plain=false
var tactical=false
var targeted=false
var errands=false
var practice_battles=0
var reviews=0

func unlocked(item):
	var recipe=g.db.by_product[item]
	for source in [recipe.first,recipe.second]:
		var material=g.db.d.items[source]
		if g.db.sources[material.value-1].zone not in g.records.visited:return false
	return true

func outfit():
	if plain:return
	# Use only resources from areas already reached in this playthrough.
	var db=g.db
	for id in [192,193,194,195]:
		if not unlocked(id) or db.d.items[id].badges>g.badges or g.coins<db.d.items[id].price+160:continue
		if g.party().any(func(u):return u.gear==id):continue
		var slot=g.party().find_custom(func(u):return u.gear<0)
		if slot<0:break
		craft(id,slot,0)
		if g.units[slot].gear!=id:return
		gear+=1
		break
	if manuals>=2:return
	for id in range(200,212):
		var a=db.d.items[id]
		if not unlocked(id) or a.badges>g.badges or g.coins<a.price+220:continue
		for slot in g.party().size():
			var u=g.units[slot]
			if u.get("books",[]) or not db.book_ok(u,a.value) or a.value in db.known(u):continue
			if g.Inventory.try_book(db,u,a.value,3)==null:continue
			craft(id,slot,3)
			if u.moves[3]!=a.value:return
			manuals+=1
			return

func craft(item,slot,move):
	assert(g.mode=="map")
	var recipe=g.db.by_product[item]
	for n in 8:
		press(KEY_C)
		assert(g.mode=="workshop")
		g.panels.move_to(g,recipe.id)
		if g.bag[item]:break
		if not g.work.reason(g,recipe,1):
			press(KEY_ENTER)
			break
		press(KEY_G)
		if g.mode=="workshop":
			press(KEY_ESCAPE)
			return
		navigate()
	assert(g.bag[item]>0,g.note)
	var message=g.Inventory.commit_fitting(g,item,slot,move)
	assert(message=="" and g.bag[item]>=0 and not g.save_error,str(message))
	press(KEY_ESCAPE)
	assert(g.mode=="map")

func navigate():
	for tick in 5200:
		if g.playing():g._process(0.2);continue
		match g.mode:
			"map":
				if not g.ui.busy and not g.guide.waiting:return
				var p=g.pos
				g._process(0.16)
				if p!=g.pos:steps+=1
			"dialog","result":
				if tactical and g.mode=="dialog" and g.realm.pending>=0 and not g.story.page:
					prepare_starter(press,targeted)
					reviews+=1
				press(KEY_ENTER)
			"battle":
				if g.realm.trainer>=0:fought.append([g.zone,g.realm.match_level,g.Progress.best_level(g)])
				battle()
			"loom":line_steps+=solve_weave()
			"rain_prompt":
				assert(g.monsoon.pending=="ending" or errands and g.monsoon.pending in ["give","observe"])
				press(KEY_ENTER)
			"workshop":
				var job=g.db.d.rain_jobs[g.zone-g.db.monsoon.origin]
				assert(errands and job.condition=="手艺" and g.choice==g.db.by_product[job.product].id)
				press(KEY_ENTER)
				assert(g.bag[job.product]>=job.goal,g.note)
				press(KEY_ESCAPE)
			"identify":
				assert(errands and g.zone==54)
				var specimen=g.museum.row_at(g)
				press(KEY_1+g.museum.options.find(specimen.species))
			_:assert(false,"unexpected mode "+g.mode)
		assert(not g.save_error)
	assert(false,"navigation stuck")

func side_trips(i):
	var site=g.db.d.slopes[i]
	# Continue via the local journal. Complete the mountain friend's job
	# first so that any required seal, recipe or extra weave is pursued.
	press(KEY_L)
	assert(g.guide.node(g)==site.zone and g.monsoon.page==i)
	press(KEY_Q)
	assert(g.mode=="tracking" and g.choice==g.db.monsoon.task+1+i)
	press(KEY_ENTER)
	navigate()
	assert(g.monsoon.jobs[i]==3,str([site.name,g.mode,g.note,g.monsoon.jobs]))
	if not g.monsoon.expert(i):
		press(KEY_L)
		assert(g.monsoon.page==i)
		press(KEY_B)
		navigate()
	assert(g.monsoon.expert(i))

func hike(i):
	var v=g.db.d.slopes[i]
	for attempt in 7:
		outfit()
		rest()
		g.guide.water_trip(g,[v.zone,"W"])
		navigate()
		if g.monsoon.open(i):
			if errands:side_trips(i)
			return
		tries+=1
		var goal=g.realm.level_for(g,v.zone)
		var stretch=mini(g.db.command_limit,goal-4+attempt)
		var where=g.db.d.slopes[maxi(0,i-1)].zone
		if g.units[0].lv>=stretch:stretch=g.units[0].lv+1
		if i<=1:where=2
		print("RETRY ",v.name," near ",g.zone," goal ",goal," party ",g.party().map(func(u):return u.lv)," note ",g.note)
		if g.units[0].lv<g.db.command_limit:
			var start=battles
			train(where,stretch)
			practice_battles+=battles-start
	assert(false,"cannot complete "+v.name)

func go():
	plain="--plain" in OS.get_cmdline_user_args()
	errands="--stories" in OS.get_cmdline_user_args()
	targeted=errands or "--scout" in OS.get_cmdline_user_args()
	tactical=targeted or "--tactical" in OS.get_cmdline_user_args()
	var starter=0
	for flag in OS.get_cmdline_user_args():
		if flag.begins_with("--starter="):starter=int(flag.get_slice("=",1))
	assert(starter in [0,1,2])
	fresh_bay(starter)
	train(2,8,6)
	var original=g.party().map(func(u):return u.uid)
	for i in 4:hike(i)
	log_stage("Before lake")
	assert(g.badges==1 and g.monsoon.woven==15 and g.post.gate(g,56))
	reach_lake()
	assert(g.db.command_limit==26)
	g.free()
	boot()
	g.ui.effects=false
	assert(g.badges==2 and g.monsoon.woven==15 and g.db.command_limit==26)
	for i in range(4,8):hike(i)
	outfit()
	g.guide.track(g,g.db.monsoon.task)
	navigate()
	log_stage("South summit")
	assert(g.monsoon.ending==1 and gear==(0 if plain else 4) and manuals==(0 if plain else 2))
	assert(g.party().map(func(u):return u.uid)==original)
	assert(g.db.command_limit==29 and g.units.all(func(u):return u.lv<=29))
	assert(g.save_game())
	g.free()
	boot()
	assert(g.monsoon.ending==1 and g.monsoon.order==range(8))
	if tactical:assert(reviews>=5)
	if errands:assert(g.monsoon.master==255 and g.monsoon.jobs.count(3)==8)
	print("PASS VALLEY starter ",starter,", ",("stories" if errands else "scout" if targeted else "review" if tactical else "plain" if plain else "gear"),", ",battles," battles, ",practice_battles," after losses, ",rounds," turns, two badges, ",gear," gear, ",manuals," books, ",line_steps," steps, ",tries," retries, ",reviews," reviews, ",fought)
	g.free()
	quit()
