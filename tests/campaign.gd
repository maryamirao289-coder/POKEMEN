extends "res://tests/harness.gd"

# Drive a new game through the ordinary movement, encounter, growth, rest,
# shop and menu paths. No granting levels, monsters, XP, quest bits or money.
var battles=0
var rounds=0
var steps=0
var losses=0
var rests=0
var thrown=0
var start_index=0
var last_save=0
var stages=[]

func log_stage(name):
	var line="%s | fights %d (+%d) | turns %d | tiles %d | rests %d | faints %d | throws %d | party %s | money %d"%[name,battles,battles-last_save,rounds,steps,rests,losses,thrown,str(g.party().map(func(u):return u.lv)),g.coins]
	print(line)
	stages.append(line)
	last_save=battles

func press(k):
	while g.playing() or g.delay>0:
		g._process(0.1)
	key(k)

func battle():
	battles+=1
	var boss=g.enemy.boss
	var old_money=g.coins
	for turn in 160:
		if g.mode!="battle":break
		if g.picker=="替补":
			# Use the manual picker and the visible matchup, not party order.
			var best_score=-1.0
			for i in g.party().size():
				var ally=g.units[i]
				if not ally.hp or i==g.active:continue
				var incoming=0.0
				for move in g.enemy.moves:
					var skill=g.db.d.skills[move]
					if skill.power:incoming=maxf(incoming,g.db.factor(skill.element,ally))
				for move in ally.moves:
					var m=g.db.d.skills[move]
					var score=g.Combat.damage(g.db,ally,g.enemy,m)*m.accuracy/maxf(incoming,0.5)
					if score>best_score:
						best_score=score
						g.cursor=i
			press(KEY_ENTER)
			continue
		var u=g.lead()
		var v=g.enemy
		var catchable=not boss and g.realm.trainer<0 and g.units.size()<g.db.rules.max_party and g.Combat.bell(g)>=0
		if catchable and (v.hp*2<=g.db.stat(v,0) or g.Combat.damage(g.db,u,v,g.db.d.skills[u.moves[0]])>=v.hp):
			g.choice=6
			press(KEY_ENTER)
			assert(g.picker=="收服")
			var best=0
			for j in g.db.balls.size():
				var id=g.db.balls[j]
				if g.bag[id]>0 and g.Combat.chance(g,id)>best:
					best=g.Combat.chance(g,id)
					g.cursor=j
			press(KEY_ENTER)
			thrown+=1
		else:
			var move=g.Combat.ai(g.db,u,v)
			g.choice=u.moves.find(move)
			press(KEY_ENTER)
		rounds+=1
		while g.playing():g._process(0.2)
	assert(g.mode!="battle","battle stalled")
	if old_money==g.coins:losses+=1

func finish_route():
	for frame in 4200:
		if g.playing():g._process(0.2);continue
		match g.mode:
			"map":
				if not g.ui.busy and not g.guide.waiting:break
				var p=g.pos
				g._process(0.16)
				if p!=g.pos:steps+=1
			"dialog","result":
				press(KEY_ENTER)
			"tune":
				var sequence=g.story.TUNES[g.zone-2]
				for n in sequence:
					g.choice=int(n)
					press(KEY_ENTER)
			"battle":battle()
			_:
				assert(false,"unexpected mode "+g.mode)
				break
	assert(not g.ui.busy and not g.guide.waiting and g.mode=="map","stuck route: %s %s %s"%[g.mode,g.zone,g.pos])
	assert(not g.save_error)

func travel(z):
	if g.zone==z and not g.realm.room:return
	key(KEY_M)
	g.choice=z
	key(KEY_ENTER)
	assert(g.zone==z and not g.realm.room)

func rest():
	key(KEY_T)
	rests+=1

func solve_weave():
	var line_steps=0
	var board=g.monsoon.loom
	for line in board.moves.size():
		key(KEY_1+line)
		for j in 20:
			if board.done(line):break
			key(KEY_F)
			var delta=board.preview-board.path(line).back()
			assert(delta in board.W.DELTA)
			key([KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT][board.W.DELTA.find(delta)])
			line_steps+=1
	assert(board.solved())
	press(KEY_E)
	return line_steps

func training_pair():
	var best=[]
	var score=99999
	for j in 17:
		for i in 30:
			var p=Vector2i(i,j)
			if g.blocked(p) or not g.grass(p):continue
			for d in [Vector2i.RIGHT,Vector2i.DOWN]:
				if g.grass(p+d) and not g.blocked(p+d) and g.pos.distance_squared_to(p)<score:
					best=[p,p+d]
					score=g.pos.distance_squared_to(p)
	return best

func train(z,level,size_required=1):
	level=mini(level,g.db.command_limit)
	travel(z)
	var pair=training_pair()
	assert(not pair.is_empty(),"no grass at %d"%z)
	for attempt in 10000:
		if g.units[0].lv>=level and g.units.size()>=size_required:break
		if g.zone!=z:travel(z)
		if g.units.size()<size_required and g.Combat.bell(g)<0 and g.coins>=g.db.d.items[2].price:
			key(KEY_B)
			g.choice=2
			key(KEY_ENTER)
			key(KEY_ESCAPE)
		if g.lead().hp*2<g.db.stat(g.lead(),0) or g.party().any(func(u):return u.hp==0):rest()
		if g.pos not in pair:
			g.guide.start(g,[z,[pair[0].x,pair[0].y]])
			finish_route()
			continue
		var delta=pair[1-int(g.pos==pair[1])]-g.pos
		key(KEY_RIGHT if delta.x==1 else KEY_LEFT if delta.x==-1 else KEY_DOWN if delta.y==1 else KEY_UP)
		steps+=1
		finish_route()
	assert(g.units[0].lv>=level and g.units.size()>=size_required,"training stuck %d %d"%[z,level])

func undertake(z,code):
	travel(z)
	rest()
	g.guide.start(g,[z,code])
	finish_route()

func trial(z,target_level):
	for i in 6:
		rest()
		g.guide.start(g,g.guide.next(g,0))
		finish_route()
		if (g.badges>z if z<2 else g.story.finished):return
		train([2,7,13][mini(z,2)],target_level+1+i)
	assert(false,"guardian progression failed at "+str(z))

func fresh_bay(index):
	start_index=index
	battles=0
	rounds=0
	steps=0
	losses=0
	rests=0
	thrown=0
	last_save=0
	seed(448207+index*373 if "alternate" in OS.get_cmdline_user_args() else 87431+index*121)
	boot()
	g.ui.effects=false
	g.ui.title(g)
	if not g.units.is_empty():
		g.choice=1
		key(KEY_ENTER)
	key(KEY_ENTER)
	assert(g.mode=="pick")
	g.choice=index
	key(KEY_ENTER)
	finish_route()
	assert(g.units.size()==1 and g.lead().lv==g.db.training.starter)
	print("START ",g.db.title(g.lead()))
	train(0,4,4)
	assert(not g.db.evolved(g.units[0]))
	trial(0,4)
	log_stage("Bay")

func reach_lake():
	for z in [2,7]:
		undertake(z,"N")
		undertake(z,"L")
		assert(z in g.story.bells)
		train(z,8 if z==2 else 13,6)
	trial(1,13)
	log_stage("Lake")

func play(index,stop_at_lake=false):
	fresh_bay(index)
	reach_lake()
	g.free()
	if stop_at_lake:return
	boot()
	g.ui.effects=false
	assert(g.badges==2 and 2 in g.story.bells and 7 in g.story.bells)
	for z in [10,11,12]:
		undertake(z,"N")
		undertake(z,"L")
		train(z,17 if z==10 else 21 if z==11 else 25)
	trial(13,25)
	log_stage("Star")
	assert(g.story.finished and g.db.evolved(g.units[0]))
	g.guide.track(g,0)
	finish_route()
	assert(g.sea.flags&16)
	g.free()
	boot()
	assert(g.story.finished and g.sea.flags&16 and g.badges==2)
	g.free()

func go():
	for i in 3:play(i)
	await create_timer(0.5).timeout
	print("PASS CAMPAIGN")
	quit()
