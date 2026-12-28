extends RefCounted
# The same LeagueMatch used by practice and hotseat runs here, once, under
# server control. The phase number stays put until every required choice has
# arrived. A second click cannot overwrite an earlier sealed decision.
const Wire=preload("res://systems/online/wire.gd")
const Match=preload("res://systems/league_match.gd")
const Selection=preload("res://systems/league_selection.gd")
var rules
var net
var users=[]
var avatars=[]
var id=""
var invite=""
var kind=0
var veto=false
var phase=""
var revision=0
var deadline=0
var submitted=[null,null]
var credit=[]
var away=[false,false]
var last_tick=0
var rosters=[[],[]]
var banned=[-1,-1]
var teams=[]
var leads=[]
var duel
var games=[]
var score=[0,0]
var rounds=0
var turns=0
var winner=-1
var reason=0
var settled=false
var rated=false
var delta=0
var dismissed=[false,false]

func _init(settings,mode,players,portraits,now,block=false):
	rules=settings
	net=rules.db.d.relay[0]
	kind=mode
	users=players.duplicate()
	avatars=portraits.duplicate()
	veto=block and rules.preview
	id=Wire.token(12)
	last_tick=now
	credit=[net.grace*1000,net.grace*1000]
	if users.size()==1:enter("invite",net.room_life,now)
	else:enter("build",net.build_time,now)

func join(key,avatar,now):
	if phase!="invite" or key in users or away[0]:return false
	users.append(key)
	avatars.append(avatar)
	enter("build",net.build_time,now)
	return true

func enter(target,seconds,now):
	phase=target
	revision+=1
	deadline=now+seconds*1000
	submitted=[null,null]

func lock_teams(squads,now):
	rosters=squads
	if rules.preview:
		if veto:enter("ban",net.select_time,now)
		else:enter("select",net.select_time,now)
	else:start_game([0,0],now)

func start_game(positions,now):
	teams=rosters
	leads=positions
	if rules.preview:
		var selection=Selection.new(rules,rosters)
		selection.picks=[positions.slice(0,rules.size),positions.slice(rules.size)]
		teams=selection.lineup()
		leads=[0,0]
	duel=Match.new(rules)
	if not duel.start(teams,leads):
		finish(2,6,now)
		return
	games.append([positions,[]])
	next_turn(now)

func next_turn(now):
	enter("turn",net.turn_time,now)
	for side in 2:
		if not duel.required(side):submitted[side]=Match.WAIT

func submit(side,verb,values,now):
	if side<0 or side>=users.size() or verb!=phase or submitted[side]!=null or away[side]:return false
	if now>=deadline and not away.has(true):return false
	match phase:
		"build":
			var team=rules.unpack_team(values)
			if not team:return false
			submitted[side]=team
		"ban":
			if not Wire.ints(values,1,0,rules.registered()-1):return false
			submitted[side]=values[0]
		"select":
			if banned[side] in values or not Selection.new(rules,rosters).valid(values):return false
			submitted[side]=values
		"lead":
			if not Wire.ints(values,1,0,rules.size-1):return false
			submitted[side]=values[0]
		"turn":
			if values.size()!=1 or not duel.legal(side,values[0]):return false
			submitted[side]=values[0]
		"end":
			if values or kind!=Wire.FRIEND or dismissed.has(true) or reason!=0:return false
			submitted[side]=true
		_:return false
	if submitted.has(null):return true
	match phase:
		"build":lock_teams(submitted,now)
		"ban":
			banned=[submitted[1],submitted[0]]
			enter("select",net.select_time,now)
		"select":start_game(submitted[0]+submitted[1],now)
		"lead":start_game(submitted,now)
		"turn":resolve_turn(now)
	return true

func resolve_turn(now):
	# Roll only after both actions are sealed. A fresh OS random source
	# prevents earlier published replay seeds from revealing the next roll.
	var seed_value=1+Crypto.new().generate_random_bytes(4).decode_u32(0)%rules.MAX_SEED
	if not duel.resolve(submitted,seed_value):
		finish(2,6,now)
		return
	games.back()[1].append(submitted+[seed_value])
	turns+=int(Match.WAIT not in submitted)
	if duel.winner<0:next_turn(now);return
	rounds+=1
	if duel.winner<2:score[duel.winner]+=1
	if score.max()>rules.series/2 or rounds==rules.series:
		finish(0 if score[0]>score[1] else 1 if score[1]>score[0] else 2,0,now)
		return
	banned=[-1,-1]
	enter(("ban" if veto else "select") if rules.preview else "lead",net.select_time,now)

func finish(result,why,now):
	if phase=="end":return
	winner=result
	reason=why
	away=[false,false]
	enter("end",net.final_time,now)

func leave(side,now):
	if phase=="end":dismissed[side]=true
	elif phase in ["invite","build"]:finish(2,5,now)
	else:finish(1-side,1,now)

func advance(now):
	var elapsed=maxi(0,now-last_tick)
	last_tick=now
	if phase=="end":return false
	if away.has(true):
		# Cumulative credit per side, never refilled by a reconnect.
		deadline+=elapsed
		for i in users.size():
			if away[i]:credit[i]=maxi(0,credit[i]-elapsed)
		if credit.has(0):
			if phase in ["invite","build"]:finish(2,5,now)
			elif away[0] and away[1]:finish(2,4,now)
			else:finish(1-credit.find(0),3,now)
			return true
		return false
	if now<deadline:return false
	if phase in ["invite","build"]:finish(2,5,now)
	elif submitted[0]==null and submitted[1]==null:finish(2,4,now)
	else:finish(1-submitted.find(null),2,now)
	return true

func presence(side,present,now):
	advance(now)
	if phase!="end":away[side]=not present

func remaining(now):
	return maxi(0,ceili((deadline-now)/1000.0))

func view_for(side,now):
	var rival=1-side
	var states=[submitted[0]!=null,submitted[1]!=null]
	var left=[ceili(credit[0]/1000.0),ceili(credit[1]/1000.0)]
	var state={"op":"room","id":id,"rev":revision,"phase":phase,"kind":kind,"side":side,
			"veto":veto,"cfg":rules.config(),"ready":states,"away":away.duplicate(),
			"credit":left,"left":remaining(now),"score":score.duplicate(),"rounds":rounds,
			"turns":turns,"blocked":banned.duplicate(),"code":invite if phase=="invite" else ""}
	if phase=="build" and states[side]:state.mine=rules.pack_team(submitted[side])
	if phase in ["ban","select","lead"]:
		state.mine=rules.pack_team(rosters[side])
		state.forms=rosters[rival].map(func(u):return u.form)
		if states[side]:state.choice=submitted[side]
	if duel:
		# Only the deployed parties have open sheets. Opponents never see
		# pending orders, or gear/skills on unplayed reserves while playing.
		state.battle=[rules.pack_team(teams[0]),rules.pack_team(teams[1]),leads,games.back()[1]]
		state.game=games.size()
	if phase=="end":
		state.winner=winner
		state.reason=reason
		state.rated=rated
		state.delta=delta if not side else -delta
		state.rematch=kind==Wire.FRIEND and reason==0 and not dismissed.has(true)
		if reason==0:
			state.tape=[[rules.config_id,side],rules.config(),rules.pack_team(rosters[0]),rules.pack_team(rosters[1]),games]
	return state
