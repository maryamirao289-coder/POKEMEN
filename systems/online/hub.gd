extends RefCounted
# Pure room directory and pairing logic. All clocks and authenticated identities
# are supplied by the server loop, never by messages from a player.
const Wire=preload("res://systems/online/wire.gd")
const Ladder=preload("res://systems/online/ladder.gd")
const Contest=preload("res://systems/online/contest.gd")
const Rules=preload("res://systems/league_rules.gd")
var db
var cfg
var ladder
var version
var online={}
var queue={}
var games={}
var seats={}
var invites={}
var replies=[]
var next_search=0

func _init(catalog):
	db=catalog
	cfg=db.d.relay[0]
	ladder=Ladder.new(db)
	version=Rules.new(db).config_id

func rules_for(options):
	var rules=Rules.new(db,false)
	rules.config_id=version
	return rules if rules.configure(options) else null

func reply(key,data):
	# Both seats can lock during a single poll. Freeze the public frame
	# before the second action mutates the authoritative battle timeline.
	if key in online:replies.append([key,data.duplicate(true)])

func reject(key,reason):
	reply(key,{"op":"reject","reason":reason})

func connect_user(key,avatar,now):
	# A poll may process the old client, the opponent and the replacement
	# before flushing any replies. Always start a new stream with hello
	# followed by one authoritative snapshot, never an earlier room frame.
	for i in range(replies.size()-1,-1,-1):
		if replies[i][0]==key:replies.remove_at(i)
	online[key]=avatar
	reply(key,{"op":"hello","season":ladder.cfg.season,"you":ladder.profile(key,avatar)})
	if key in seats:
		var game=seats[key]
		game.presence(game.users.find(key),true,now)
		send_game(game,now)
	elif key in queue:queue_status(key,now)
	else:lobby(key)

func disconnect_user(key,now):
	if not key in online:return
	online.erase(key)
	queue.erase(key)
	if key in seats:
		var game=seats[key]
		game.presence(game.users.find(key),false,now)
		send_game(game,now)

func totals():
	var result=[online.size(),0,0]
	for ticket in queue.values():result[ticket.kind]+=1
	return result

func lobby(key):
	var board=ladder.board()
	reply(key,{"op":"lobby","you":ladder.profile(key,online[key]),"counts":totals(),"board":board,
			"ranked":not ladder.damaged,"recent":ladder.recent.get(key,[]),
			"standing":[ladder.standing.get(key,0),ladder.standing.size()]})

# In small friend-hosted seasons, both people may requeue immediately.
# Explain the wait without revealing anyone's identity or team. A new
# opponent can always join the pool during this interval.
func wait_for_rematch(key):
	if key not in queue or queue[key].kind!=Wire.RANKED:return 0
	var seconds=int(Time.get_unix_time_from_system())
	var wait=0
	for opponent in queue:
		if opponent==key or queue[opponent].kind!=Wire.RANKED:continue
		var remaining=ladder.cooldown(key,opponent,seconds)
		if not remaining:return 0
		if not wait or remaining<wait:wait=remaining
	return wait

func queue_status(key,now):
	var ticket=queue[key]
	reply(key,{"op":"queue","kind":ticket.kind,"age":maxi(0,(now-ticket.at)/1000),"counts":totals(),"cooldown":wait_for_rematch(key)})

func put_game(game,now):
	games[game.id]=game
	for key in game.users:seats[key]=game
	if game.phase=="invite":
		var code=Wire.code(cfg.code_length)
		while code in invites:code=Wire.code(cfg.code_length)
		invites[code]=game
		game.invite=code
	send_game(game,now)

func remove_game(game):
	if game.invite:invites.erase(game.invite)
	games.erase(game.id)
	for key in game.users:
		if seats.get(key)==game:seats.erase(key)

func send_game(game,now):
	if game.phase=="end" and not game.settled:
		game.settled=true
		if game.invite:invites.erase(game.invite)
		if game.kind==Wire.RANKED and game.reason<=3:
			var stamp=int(Time.get_unix_time_from_system())
			game.rated=ladder.settle(game.id,game.users,game.avatars,game.winner,stamp,game.reason,game.turns)
			if game.rated:game.delta=ladder.results[game.id]
			else:printerr("Rank storage failed. Stopped rated play.")
	var profiles=[]
	for i in game.users.size():profiles.append(ladder.profile(game.users[i],game.avatars[i]))
	for i in game.users.size():
		var key=game.users[i]
		if key not in online or game.dismissed[i]:continue
		var data=game.view_for(i,now)
		data.profiles=profiles
		reply(key,data)

func dismiss(game,side,now):
	var key=game.users[side]
	game.dismissed[side]=true
	seats.erase(key)
	if game.users.size()==1 or game.dismissed[1-side]:remove_game(game)
	else:send_game(game,now)
	if key in online:lobby(key)

func in_game(key,parts,now):
	var game=seats[key]
	var side=game.users.find(key)
	if game.advance(now):send_game(game,now);return
	if parts.size()<2 or parts[1]!=game.id:reject(key,"stale");return
	if parts[0]=="leave" and parts.size()==2:
		if game.phase=="end":dismiss(game,side,now);return
		game.leave(side,now)
		if game.reason==5:dismiss(game,side,now)
		else:send_game(game,now)
		return
	var values=Wire.numbers(parts.slice(2))
	if not values or values[0]!=game.revision:reject(key,"stale");return
	if not game.submit(side,parts[0],values.slice(1),now):reject(key,"illegal");return
	if game.phase=="end" and game.submitted==[true,true]:
		remove_game(game)
		var fresh=Contest.new(game.rules,Wire.FRIEND,game.users,game.avatars,now,game.veto)
		put_game(fresh,now)
		return
	send_game(game,now)

func request(key,parts,now):
	if key not in online or not parts:return
	if parts[0]=="sync" and parts.size()==1:
		if key in seats:send_game(seats[key],now)
		elif key in queue:queue_status(key,now)
		else:lobby(key)
		return
	if key in seats:in_game(key,parts,now);return
	if key in queue:
		if parts==["cancel"]:queue.erase(key);lobby(key)
		else:reject(key,"queued")
		return
	match parts[0]:
		"create":
			var values=Wire.numbers(parts.slice(1))
			if values.size()!=8 or values[7] not in [0,1] or values[7] and not values[6]:reject(key,"illegal");return
			var rules=rules_for(values.slice(0,7))
			if not rules:reject(key,"illegal");return
			if rules.seed_pool:rules.shuffle_pool(rules.new_seed())
			put_game(Contest.new(rules,Wire.FRIEND,[key],[online[key]],now,bool(values[7])),now)
		"join":
			if parts.size()!=2 or not Wire.valid_code(parts[1],cfg.code_length) or not parts[1] in invites:reject(key,"missing");return
			var game=invites[parts[1]]
			if game.advance(now):
				send_game(game,now)
				reject(key,"missing")
				return
			if not game.join(key,online[key],now):reject(key,"missing");return
			invites.erase(parts[1])
			game.invite=""
			seats[key]=game
			send_game(game,now)
		"queue":
			var values=Wire.numbers(parts.slice(1))
			if not values or values[0] not in [Wire.QUICK,Wire.RANKED]:reject(key,"illegal");return
			if values[0]==Wire.RANKED and ladder.damaged:reject(key,"storage");return
			var rules=rules_for(Wire.standard(db,values[0]))
			var team=rules.unpack_team(values.slice(1))
			if not team:reject(key,"illegal");return
			queue[key]={"at":now,"kind":values[0],"team":team}
			queue_status(key,now)
			next_search=now
		_:reject(key,"stale")

func search(now):
	var seconds=int(Time.get_unix_time_from_system())
	var season=ladder.cfg
	for key in queue.keys():
		var ranked=queue[key].kind==Wire.RANKED
		var limit=season.queue_limit if ranked else season.fast_limit
		if now-queue[key].at>=1000*limit or ranked and ladder.damaged:
			queue.erase(key)
			lobby(key)
			reject(key,"storage" if ladder.damaged and ranked else "expired")
	var keys=queue.keys()
	# Oldest ticket chooses its closest compatible opponent. The search window
	# widens with waiting time. An immediate ranked rematch cannot be forced.
	for i in keys.size():
		var a=keys[i]
		if a not in queue:continue
		var mode=queue[a].kind
		var best=""
		var low=INF
		for j in range(i+1,keys.size()):
			var b=keys[j]
			if b not in queue or queue[b].kind!=mode:continue
			if mode==Wire.QUICK:best=b;break
			if not ladder.allowed(a,b,seconds):continue
			var distance=absi(ladder.rating(a)-ladder.rating(b))
			var age=(now-queue[a].at)/1000
			if age<season.open_after and distance>Wire.band(season,age):continue
			if distance<low:
				best=b
				low=distance
		if not best:continue
		var pair=[a,best]
		if Crypto.new().generate_random_bytes(1)[0]%2:pair.reverse()
		var rules=rules_for(Wire.standard(db,mode))
		var game=Contest.new(rules,mode,pair,[online[pair[0]],online[pair[1]]],now,mode==Wire.RANKED)
		game.lock_teams([queue[pair[0]].team,queue[pair[1]].team],now)
		queue.erase(a)
		queue.erase(best)
		put_game(game,now)

func tick(now):
	if queue and now>=next_search:
		search(now)
		next_search=now+1000
	for game in games.values():
		if game.phase=="end" and now>=game.deadline:
			for i in game.users.size():
				var key=game.users[i]
				if game.dismissed[i] or key not in online:continue
				# Release the room without interrupting a player's result page.
				reply(key,{"op":"expired","id":game.id})
			remove_game(game)
		elif game.advance(now):send_game(game,now)
