extends SceneTree
# Same rosters, all weathers and both sides of each matchup. Exercise the
# actual battle engine (reserves, switching, energy, ailments and gear).
const Arena=preload("res://systems/league.gd")
var db
var rules
var battle_count=0
var draws=0
var timeouts=0
var turns=0
var shifts=0

func play(a,b,first,second):
	var game=Arena.Match.new(rules)
	assert(game.start([a,b]))
	for t in game.limit+rules.size*2:
		var picks=[game.computer(0,first),game.computer(1,second)]
		if not game.replace():
			for move in picks:shifts+=int(game.base(move)>=game.SWITCH)
		assert(game.resolve(picks,rules.new_seed()))
		if game.winner>=0:break
	assert(game.winner>=0 and game.turn<=game.limit)
	if game.turn==game.limit:timeouts+=1
	if game.winner==2:draws+=1
	turns+=game.turn
	battle_count+=1
	return [1.0,0.0,0.5][game.winner]

func trials(size):
	rules.size=size
	var teams=db.d.lineups.map(func(row):return rules.create_team(row.id))
	var points=[]
	points.resize(teams.size())
	points.fill(0.0)
	var before=battle_count
	var old_turns=turns
	var old_shifts=shifts
	for sky in range(db.d.climates.size()+1):
		rules.weather=sky
		for i in teams.size():
			for j in teams.size():
				if i==j:continue
				var result=play(teams[i],teams[j],2,2)
				points[i]+=result
				points[j]+=1-result
	var n=battle_count-before
	var values=[]
	for i in points.size():
		var rate=points[i]*50.0*teams.size()/n
		assert(rate>=25 and rate<=75,"A preset needs review: "+db.d.lineups[i].name)
		values.append("%s %.1f"%[db.d.lineups[i].name,rate])
	print("PASS ROUND ROBIN ",size,"v",size," ",n," games, mean turns %.2f"%[float(turns-old_turns)/n],", voluntary switches ",shifts-old_shifts," / "," · ".join(values))
	for level in [0,2]:
		before=battle_count
		var earned=0.0
		for i in teams.size():
			for j in teams.size():
				if i==j:continue
				rules.weather=0
				earned+=play(teams[i],teams[j],level,1)
				earned+=1-play(teams[j],teams[i],1,level)
		var rate=earned*100/(battle_count-before)
		print("PASS DIFFICULTY ",size,"v",size," ",Arena.LEVELS[level]," vs standard ",battle_count-before," games %.1f%%"%rate)
		assert(rate<50 if level==0 else rate>50)

func preview_trials(ranked=false):
	rules.preview=true
	rules.size=rules.cfg.pick_size
	if ranked:
		var wire=preload("res://systems/online/wire.gd")
		assert(rules.configure(wire.standard(db,wire.RANKED)))
	var teams=db.d.lineups.map(func(row):return rules.create_team(row.id))
	var points=[]
	points.resize(teams.size())
	points.fill(0.0)
	var before=battle_count
	var old_turns=turns
	var frequency=[]
	var bans=[]
	for team in teams:
		frequency.append([0,0,0,0,0,0])
		bans.append([0,0,0,0,0,0])
	for sky in range(db.d.climates.size()+1):
		if not ranked:rules.weather=sky
		for i in teams.size():
			for j in teams.size():
				if i==j:continue
				var selection=Arena.Selection.new(rules,[teams[i],teams[j]])
				if ranked:
					selection.blocked=[selection.veto_target(1,2),selection.veto_target(0,2)]
					bans[i][selection.blocked[0]]+=1
					bans[j][selection.blocked[1]]+=1
				for side in 2:
					selection.picks[side]=selection.plan(side,2)
					assert(selection.blocked[side] not in selection.picks[side])
					for index in selection.picks[side]:frequency[[i,j][side]][index]+=1
				var entrants=selection.lineup()
				assert(entrants.size()==2)
				var result=play(entrants[0],entrants[1],2,2)
				points[i]+=result
				points[j]+=1-result
	var n=battle_count-before
	var values=[]
	for i in points.size():
		var rate=points[i]*50.0*teams.size()/n
		values.append("%s %.1f"%[db.d.lineups[i].name,rate])
		if "detail" in OS.get_cmdline_user_args():print("PICKS ",values.back()," ",frequency[i]," veto ",bans[i])
		assert(rate>=25 and rate<=75,"Review the six-pick-three lineup: "+db.d.lineups[i].name)
	print("PASS RANKED " if ranked else "PASS SELECTED ",n," games, mean turns %.2f"%[float(turns-old_turns)/n]," / "," · ".join(values))
	rules.preview=false

func _initialize():
	db=preload("res://systems/catalog.gd").new()
	rules=Arena.Rules.new(db)
	rules.seed_rng.seed=18363
	for size in [rules.cfg.pick_size,db.rules.max_party]:trials(size)
	preview_trials()
	preview_trials(true)
	var pairs=db.d.lineups.size()*(db.d.lineups.size()-1)
	assert(battle_count==pairs*(4*(db.d.climates.size()+1)+8))
	assert(not timeouts and not draws)
	print("PASS CHAMPIONSHIP ",battle_count," matches / ",turns," turns / ",shifts," voluntary switches / ",draws," ties / ",timeouts," at limit")
	quit()
