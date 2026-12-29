extends "res://tests/voyage.gd"
# Continue a real campaign save. All levels, coins, items, notes, event
# conditions and recruits come from player-accessible actions.
var rematches=0
var condition_waits=0
var failed_appointments=0
var cumulative_attempts=0

func supply_balls():
	if g.bag[3]>=4:return
	var n=mini(10,g.coins/g.db.d.items[3].price)
	if n<1:return
	key(KEY_B)
	g.choice=3
	for i in n-1:key(KEY_PLUS)
	key(KEY_ENTER)
	key(KEY_ESCAPE)
	assert(g.bag[3]>=n)

func battle():
	if not g.db.rare(g.enemy.id) or g.realm.trainer>=0:
		super.battle()
		return
	battles+=1
	for turn in 100:
		if g.mode!="battle":break
		if g.picker=="替补":
			press(KEY_ENTER)
			continue
		var u=g.lead()
		var v=g.enemy
		if g.Combat.bell(g)<0:
			press(KEY_X)
			press(KEY_X)
			break
		if v.hp*100<=g.db.stat(v,0)*g.db.math.safe_hp:
			press(KEY_B)
			var best=0
			for j in g.db.balls.size():
				var id=g.db.balls[j]
				var chance=g.Combat.chance(g,id)
				if g.bag[id] and chance>best:
					g.cursor=j
					best=chance
			press(KEY_ENTER)
			thrown+=1
		else:
			var mid=g.Combat.ai(g.db,u,v)
			press(KEY_1+u.moves.find(mid))
		rounds+=1
		while g.playing():g._process(0.18)
	assert(g.mode!="battle")

func collect():
	key(KEY_J)
	for q in g.db.d.quests:
		if q.id in g.claimed or g.Progress.goal(g,q)<q.goal:continue
		g.choice=q.id
		key(KEY_ENTER)
		assert(q.id in g.claimed)
	key(KEY_ESCAPE)

func equip_team():
	rest()
	for i in g.party().size():
		key(KEY_Q)
		g.choice=i
		key(KEY_K)
		key(KEY_R)
		key(KEY_ENTER)
		key(KEY_ESCAPE)
		key(KEY_ESCAPE)
		if g.units[i].gear>=0:continue
		key(KEY_B)
		g.choice=30 if i%2 else 29
		if not g.bag[g.choice] and g.coins>=g.db.d.items[g.choice].price:key(KEY_ENTER)
		for j in posmod(i-g.member,g.units.size()):key(KEY_D)
		key(KEY_U)
		key(KEY_ESCAPE)
	assert(g.mode=="map")

func expedition():
	for z in range(2,g.db.mail.origin):
		if z not in g.story.scores:undertake(z,"N")
		if z not in g.story.chests:undertake(z,"B")
		if z not in g.story.bells:undertake(z,"L")
		assert(z in g.story.bells and z in g.story.chests)
	for j in g.guide.stages.size():
		if g.guide.stages[j]==3:continue
		g.guide.track(g,j+3)
		finish_route()
		assert(g.guide.stages[j]==3)
	collect()
	log_stage("All relics and travel jobs")
	var league=g.realm.TRAINERS.keys().filter(func(z):return z<g.db.mail.origin)
	assert(league.size()==13)
	for i in 40:
		if league.all(func(z):return z in g.realm.defeated):break
		rest()
		g.guide.track(g,g.guide.LEAGUE)
		finish_route()
	assert(league.all(func(z):return z in g.realm.defeated))
	collect()
	log_stage("All trainer stamps")
	equip_team()

func rematch():
	var z=[12,10,13,7,9][rematches%5]
	var before=g.coins
	rest()
	g.guide.start(g,[z,"trainer"])
	finish_route()
	rematches+=1
	if before==g.coins:print("  rematch lost in ",z)
	assert(rematches<110,"postgame training stalled")

# Reselect via the ordinary team screen when a fixed six cannot counter
# a matchup. No injected members, items or levels.
func adapt(o):
	rest()
	var target_unit=g.prep.sample_opponent(g.db,o.species,g.Progress.trial_level(g,o),true)
	var roster=g.db.trials[o.species].roster
	var scores=[]
	for u in g.units:
		var damage=0
		var risk=1
		for mid in u.moves:
			var m=g.db.d.skills[mid]
			damage=maxi(damage,g.Combat.damage(g.db,u,target_unit,m)*m.accuracy)
		for mid in roster:
			risk=maxi(risk,g.Combat.damage(g.db,target_unit,u,g.db.d.skills[mid]))
		scores.append([u,damage*float(u.hp)/risk])
	scores.sort_custom(func(a,b):return a[1]>b[1])
	var selected=scores.slice(0,g.party().size()).map(func(a):return a[0])
	press(KEY_Q)
	for u in selected:
		var k=g.units.find(u)
		if k<g.party().size():continue
		g.panels.move_to(g,k)
		press(KEY_ENTER)
		assert(g.panels.pending=="swap")
		for i in g.party().size():
			if g.units[i] not in selected:
				g.panels.swap=i
				break
		press(KEY_ENTER)
	g.panels.move_to(g,g.units.find(selected[0]))
	press(KEY_ENTER)
	press(KEY_ESCAPE)
	assert(g.mode=="map" and g.lead()==selected[0])
	equip_team()

func meet(o):
	var legendary=g.db.legendary(o.species)
	var level=o.level
	if legendary:
		assert(g.db.command_limit>=level-2,"Explore more before training")
		while g.party().map(func(u):return u.lv).max()<level-2:rematch()
		if o.id%4==0:equip_team()
	for attempt in 18:
		assert(g.mode=="map")
		if not legendary:supply_balls()
		rest()
		travel(o.zone)
		key(KEY_Y)
		g.choice=o.id
		if not g.condition(o):
			key(KEY_T)
			condition_waits+=1
		assert(g.gate(o)=="可以赴约","time window "+str([o.id,g.gate(o),g.note]))
		var before=battles
		var size_before=g.units.size()
		key(KEY_ENTER)
		finish_route()
		cumulative_attempts+=1
		if battles==before:
			failed_appointments+=1
			continue
		if g.gate(o)=="已结缘":
			assert(g.units.size()==size_before+1)
			var u=g.units.back()
			assert(not u.boss and u.id==o.species and u.lv==level and u.hp==g.db.stat(u,0))
			assert(not u.get("awakened",false) and u.state=="" and u.buff=="" and not u.barrier)
			assert(g.omen<0)
			collect()
			return
		if legendary:
			rematch()
			if attempt%3==1:adapt(o)
	assert(false,"failed encounter "+str(o.id))

func scenic(index):
	# Compare exploration with the grass-focused path in campaign.gd.
	# Once the initial party is full, only take encounters along the route.
	fresh_bay(index)
	train(2,5,6)
	undertake(0,"trainer")
	collect()
	for z in [2,3,4,7,6,5,8,9,10,11,12,13]:
		for retry in 4:
			if z not in g.story.scores:undertake(z,"N")
			if z not in g.story.chests:undertake(z,"B")
			if z not in g.story.bells:undertake(z,"L")
			if z in g.story.bells:break
		assert(z in g.story.bells)
		collect()
		outfit()
		if z not in g.realm.defeated:undertake(z,"trainer")
		collect()
		if z in [6,5] and g.badges==1:
			rest()
			g.guide.track(g,0)
			finish_route()
			log_stage("Scenic lake")
	assert(g.badges==2)
	for j in g.guide.stages.size():
		if g.guide.stages[j]==3:continue
		rest()
		g.guide.track(g,j+3)
		finish_route()
	collect()
	log_stage("Twelve bells")
	for i in 4:
		var z=g.db.mail.origin+i
		rest()
		arrive(z,"N")
		arrive(z,"B")
		for retry in 4:
			if z in g.realm.defeated:break
			rest()
			arrive(z,"trainer")
		rest()
		arrive(z,"L")
		assert(g.post.stamps==i+1,str([i,g.note]))
		collect()
		outfit()
	log_stage("Four islands")
	for row in g.db.d.railstops.slice(0,4):
		var z=row.zone
		rest()
		for code in ["N","O","Q"]:arrive(z,code)
		for retry in (4 if row.duel else 1):
			if z in g.realm.defeated:break
			rest()
			arrive(z,"trainer")
		rest()
		arrive(z,"N")
		assert(g.rail.stops==row.id+1,str([row.id,g.note]))
		collect()
		outfit()
	log_stage("Four stations")
	for z in range(8,14):
		if z not in g.realm.defeated:undertake(z,"trainer")
	collect()
	outfit()
	if g.badges==2:
		for retry in 3:
			if g.story.finished:break
			rest()
			g.guide.track(g,0)
			finish_route()
	log_stage("Scenic star")
	assert(g.story.finished and g.units.size()==6 and g.story.bells.size()==12)
	print("Scenic outcome ",g.story.finished," trainers ",g.realm.defeated.size()," quests ",g.claimed.size())
	g.free()

func go():
	if OS.get_cmdline_user_args().has("--scenic"):
		for i in 3:scenic(i)
		print("PASS SCENIC three starts")
		await create_timer(0.45).timeout
		quit()
		return
	voyage(0)
	boot()
	g.ui.effects=false
	if not g.story.quiet:key(KEY_R)
	expedition()
	for o in g.db.d.omens:
		if g.db.rare(o.species):meet(o)
	log_stage("Rare 16")
	for o in g.db.d.omens:
		if not g.db.legendary(o.species):continue
		meet(o)
		if o.id%4==3:log_stage("Trial #"+str(o.id+1))
	g.free()
	boot()
	assert(g.story.finished and g.sea.flags&16 and g.story.bells.size()==12)
	for o in g.db.d.omens:assert(g.gate(o)=="已结缘")
	assert(15 in g.claimed and 16 in g.claimed)
	assert(not g.save_error)
	var high=g.party().map(func(u):return u.lv).max()
	assert(high<=50)
	g.free()
	await create_timer(0.45).timeout
	print("PASS POSTGAME all 32, max level ",high,", attempts ",cumulative_attempts,", waits ",condition_waits,", missed windows ",failed_appointments,", rematches ",rematches)
	quit()
