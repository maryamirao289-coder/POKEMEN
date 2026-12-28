extends RefCounted
# The full squads are fixed for the series. Only the three chosen positions
# and their order change between games. Neither side sees a pending choice.
var rules
var teams
var picks=[[],[]]
var blocked=[-1,-1]

func _init(settings,squads):
	rules=settings
	teams=squads

func valid(indices):
	if not indices is Array or indices.size()!=rules.size:return false
	for i in indices:
		if not i is int or i<0 or i>=rules.registered() or indices.count(i)!=1:return false
	return true

func toggle(side,index):
	if index<0 or index>=rules.registered() or index==blocked[side]:return false
	if index in picks[side]:picks[side].erase(index)
	elif picks[side].size()<rules.size:picks[side].append(index)
	else:return false
	return true

func lineup():
	if not valid(picks[0]) or not valid(picks[1]) or blocked[0] in picks[0] or blocked[1] in picks[1]:return []
	var active=[[],[]]
	for side in 2:
		for index in picks[side]:active[side].append(teams[side][index])
	return active

# Base the choice exclusively on visible opposing forms. The AI doesn't
# read opponents' equipment, moves or the positions a player locked in.
func matchups(member,side):
	var db=rules.db
	var unit={"id":db.dex[member.form-1].family,"sky":rules.sky()}
	var scores=[]
	for rival in teams[1-side]:
		var species=db.dex[rival.form-1].family
		var row=db.d.spirits[species]
		var danger=0.0
		for element in [row.primary,row.secondary]:
			if element!="-":danger=maxf(danger,db.factor(element,unit)*db.climate_factor(unit,element))
		var attack=0.0
		for move in member.moves:
			var m=db.d.skills[move]
			if m.power:attack=maxf(attack,db.factor(m.element,{"id":species})*db.climate_factor(unit,m.element))
		scores.append(attack-danger)
	return scores

# Veto is simultaneous. Score only the visible opposing forms. Don't let
# the trainer see the player's hidden moves, held gear or pending veto.
func veto_target(side,level):
	var slots=teams[1-side].size()
	if not level:return rules.seed_rng.randi_range(0,slots-1)
	var sums=[]
	sums.resize(slots)
	sums.fill(0.0)
	for member in teams[side]:
		var danger=matchups(member,side)
		for i in slots:sums[i]+=danger[i]
	return sums.find(sums.min())

func plan(side,level):
	var remaining=range(teams[side].size())
	remaining.erase(blocked[side])
	var result=[]
	if not level:
		while result.size()<rules.size:
			result.append(remaining.pop_at(rules.seed_rng.randi_range(0,remaining.size()-1)))
		return result
	var ratings=teams[side].map(func(member):return matchups(member,side))
	# Give extra weight to one possible opposing trio, drawn blind.
	var focus=[]
	var rivals=range(teams[1-side].size())
	rivals.erase(blocked[1-side])
	if blocked[1-side]>=0:
		for row in ratings:row[blocked[1-side]]=0.0
	for i in rules.size:focus.append(rivals.pop_at(rules.seed_rng.randi_range(0,rivals.size()-1)))
	var coverage=[]
	while result.size()<rules.size:
		var choice=-1
		var best=-INF
		for index in remaining:
			var score=ratings[index].reduce(func(sum,value):return sum+value,0.0)
			for rival in focus:score+=ratings[index][rival]
			if level>1:
				# Favor a reserve that covers a matchup the current party lacks.
				for i in coverage.size():score+=maxf(0.0,ratings[index][i]-coverage[i])
			if score>best:
				choice=index
				best=score
		if not coverage:coverage=ratings[choice].duplicate()
		else:
			for i in coverage.size():coverage[i]=maxf(coverage[i],ratings[choice][i])
		result.append(choice)
		remaining.erase(choice)
	return result
