extends RefCounted
# Save orders and RNG seeds, not video or combat state. Every action is
# played against the original teams and the current build must match.
const Rules=preload("res://systems/league_rules.gd")
const Selection=preload("res://systems/league_selection.gd")
const Match=preload("res://systems/league_match.gd")
var rules
var events=[]
var starts=[]
var index=0
var speeds=[]
var speed=0
var playing=true
var teams:
	get:return now.teams
var limit=0
var score=[0,0]
var side=0

var now:
	get:return events[index]
var frames:
	get:return now.shots
var turn:
	get:return now.turn

func _init(db):
	rules=Rules.new(db)
	var scale=db.d.presentation[0]
	speeds=[scale.normal_speed,scale.brisk_speed,scale.fast_speed]

func decode(book,tape,entry):
	if not tape is Array or tape.size()!=5 or not book.int_array(tape[0],2):return false
	if tape[0][0]!=rules.config_id or tape[0][1] not in [0,1]:return false
	side=tape[0][1]
	if not book.int_array(tape[1],rules.config().size()) or not rules.configure(tape[1]):return false
	if rules.size!=entry[2] or rules.format!=entry[3] or int(rules.preview)!=entry[6]:return false
	var rosters=[]
	for i in [2,3]:
		if not book.int_array(tape[i],rules.registered()*rules.WIDTH,-1):return false
		var team=rules.unpack_team(tape[i])
		if not team:return false
		rosters.append(team)
	if not tape[4] is Array or tape[4].size() not in range(1,rules.series+1):return false
	var selection=Selection.new(rules,rosters) if rules.preview else null
	for game in tape[4]:
		if not game is Array or game.size()!=2 or not book.int_array(game[0],2*rules.size if selection else 2):return false
		var entrants=rosters
		var leads=game[0]
		if selection:
			selection.picks=[leads.slice(0,rules.size),leads.slice(rules.size)]
			entrants=selection.lineup()
			leads=[0,0]
		var duel=Match.new(rules)
		if score.max()>rules.series/2 or not duel.start(entrants,leads):return false
		limit=duel.limit
		if not game[1] is Array or game[1].size()>limit+rules.size*2:return false
		starts.append(events.size())
		var fainted=[]
		for action in game[1]:
			if not book.int_array(action,3,-1) or not duel.resolve(action.slice(0,2),action[2]):return false
			for frame in duel.frames.size():
				for unit in duel.frames[frame].slice(4):
					if unit.hp==0 and unit.uid not in fainted:fainted.append(unit.uid)
				events.append({"teams":duel.teams,"shots":duel.frames,"frame":frame,"turn":duel.turn,"round_id":starts.size(),"fainted":fainted.duplicate(),"score":score.duplicate()})
		if duel.winner<0:return false
		if duel.winner<2:score[duel.winner]+=1
	if score.max()<=rules.series/2 and starts.size()!=rules.series:return false
	if [score[side],score[1-side]]!=entry.slice(4,6):return false
	return not events.is_empty()

func last():
	return index==events.size()-1

func next_round(delta):
	return starts[wrapi(now.round_id-1+delta,0,starts.size())]

func seek(pos,play=false):
	index=clampi(pos,0,events.size()-1)
	playing=play

func percent():
	return speeds[speed]
