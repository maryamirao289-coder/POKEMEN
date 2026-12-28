extends "res://tests/harness.gd"
const Wire=preload("res://systems/online/wire.gd")
const Hub=preload("res://systems/online/hub.gd")
const Ladder=preload("res://systems/online/ladder.gd")
const Snapshot=preload("res://systems/online/snapshot.gd")
const Host=preload("res://systems/online/server.gd")
const Review=preload("res://systems/league_replay.gd")
const Book=preload("res://systems/league_book.gd")
var db
var server
var a="a".repeat(64)
var b="b".repeat(64)
var c="c".repeat(64)
var now=0
var taken=0

func command(key,parts):
	server.request(key,Array(" ".join(parts).split(" ")),now)

func latest(key):
	var message={}
	for reply in server.replies:
		if reply[0]==key:message=reply[1]
	return message

func submit(game,side,values):
	command(game.users[side],[game.phase,game.id,game.revision]+values)

func go():
	db=preload("res://systems/catalog.gd").new()
	server=Hub.new(db)
	assert(server.ladder.start(file))
	for url in ["ws://example.com","wss://","https://user@host","ws://127.0.0.1.evil","wss://host:012","bad path","wss://host?token","ws://example.com:80/arena","wss://test:99999","wss://one/other"]:
		assert(not Wire.endpoint(url),url)
	assert(not Wire.endpoint(("a".repeat(53)+".").repeat(3)+"example"))
	assert(Wire.endpoint("ExAmPle.COM")=="wss://example.com/arena")
	assert(Wire.endpoint("ws://127.0.0.1:7900")=="ws://127.0.0.1:7900/arena")
	assert(Wire.endpoint("https://example.com:443/arena/")=="wss://example.com/arena")
	assert(not Wire.parts("hello  bad".to_ascii_buffer()) and not Wire.parts("hello\n".to_ascii_buffer()))
	assert(Wire.valid_code(Wire.code(6),6) and not Wire.valid_code("0IakSL",6))
	assert(not Wire.numbers(["1","-0"]) and not Wire.numbers(["-2"]))
	server.connect_user(a,1,now)
	server.connect_user(b,2,now)
	server.connect_user(c,3,now)
	command(a,["create",3,3,0,1,0,0,1,1])
	var game=server.seats[a]
	var code=latest(a).code
	assert(game.phase=="invite" and code.length()==6)
	command(a,["join",code])
	assert(latest(a).op=="reject")
	command(b,["join",code])
	assert(game.phase=="build")
	command(c,["join",code])
	assert(latest(c).op=="reject" and not c in server.seats)
	submit(game,0,[1,0])
	assert(latest(a).op=="reject" and game.submitted[0]==null)
	var r=game.rules
	var first=r.create_team(0)
	first[0].style=3
	submit(game,0,r.pack_team(first))
	assert("mine" not in latest(b) and "forms" not in latest(b))
	submit(game,1,r.pack_team(r.create_team(1)))
	assert(game.phase=="ban")
	now+=1000
	submit(game,0,[2])
	assert(latest(b).blocked==[-1,-1] and "choice" not in latest(b))
	server.disconnect_user(a,now)
	now+=41000
	server.tick(now)
	server.connect_user(a,1,now)
	assert(server.replies.filter(func(pair):return pair[0]==a).map(func(pair):return pair[1].op)==["hello","room"])
	assert(latest(a).choice==2 and latest(a).credit[0]==server.cfg.grace-41)
	submit(game,0,[3])
	assert(latest(a).op=="reject" and game.submitted[0]==2)
	submit(game,1,[1])
	assert(game.phase=="select" and game.banned==[1,2])
	submit(game,0,[1,2,4])
	assert(latest(a).op=="reject")
	complete(game)
	assert(not game.rated and not server.ladder.players)
	submit(game,0,[])
	submit(game,1,[])
	assert(server.seats[a].id!=game.id and server.seats[a].phase=="build")
	command(a,["leave",server.seats[a].id])
	assert(not a in server.seats)
	command(b,["leave",server.seats[b].id])
	ranked()
	history()
	queues()
	protocol()
	print("PASS ONLINE room codes, private bans, style teams, reconnect credit, series, %d actions, Elo persistence"%taken)
	quit()

func complete(game):
	for step in 900:
		if game.phase=="end":break
		now+=100
		server.replies.clear()
		server.tick(now)
		var phase=game.phase
		var rev=game.revision
		for i in 2:
			if game.revision!=rev:break
			if game.submitted[i]!=null:continue
			match phase:
				"ban":submit(game,i,[i])
				"select":
					var party=[]
					for p in 6:
						if p!=game.banned[i]:party.append(p)
					submit(game,i,party.slice(0,3))
				"turn":
					var action=game.duel.computer(i,1)
					submit(game,i,[action])
					taken+=1
				"lead":submit(game,i,[1])
			assert(latest(game.users[i]).op=="room")
			for k in game.users:
				var msg=Wire.decode(JSON.stringify(latest(k)).to_utf8_buffer())
				assert(Snapshot.new().load_room(db,server.version,msg),str([msg.phase,msg.side,msg.rounds,msg.ready]))
	assert(game.phase=="end" and game.reason==0 and game.settled)
	for i in 2:
		var msg=latest(game.users[i])
		var copy=Wire.decode(JSON.stringify(msg).to_utf8_buffer())
		assert(copy and copy.tape[0]==[game.rules.config_id,i])
		var review=Review.new(db)
		var entry=[2,0,game.rules.size,game.rules.format,game.score[i],game.score[1-i],int(game.rules.preview)]
		assert(review.decode(Book.new(game.rules,""),copy.tape,entry))

func enqueue(key,kind):
	var opts=server.rules_for(Wire.standard(db,kind))
	command(key,["queue",kind]+opts.pack_team(opts.create_team(1)))
	assert(key in server.queue)

func ranked():
	enqueue(a,2)
	enqueue(b,1)
	server.tick(now)
	assert(server.queue.size()==2)
	command(b,["cancel"])
	enqueue(b,2)
	server.tick(now)
	var game=server.seats[a]
	assert(game.kind==2 and game.phase=="ban")
	complete(game)
	assert(game.rated and server.ladder.results.size()==1)
	assert(server.ladder.rating(a)+server.ladder.rating(b)==server.ladder.cfg.rating*2)
	var check=Ladder.new(db)
	assert(check.start(file) and check.players==server.ladder.players)
	assert(check.settle(game.id,[a,b],[1,2],2,0) and check.players==server.ladder.players)
	for k in [a,b]:command(k,["leave",game.id])
	enqueue(a,2)
	enqueue(b,2)
	server.tick(now)
	assert(server.queue.size()==2)
	assert(server.wait_for_rematch(a)>0 and server.wait_for_rematch(b)>0 and latest(b).cooldown>0)
	command(b,["cancel"])
	assert(not server.wait_for_rematch(a))
	enqueue(c,2)
	assert(not server.wait_for_rematch(a))
	server.tick(now)
	game=server.seats[a]
	server.disconnect_user(c,now)
	now+=55000
	server.connect_user(c,3,now)
	server.disconnect_user(c,now)
	now+=server.cfg.grace*1000-55000
	server.tick(now)
	assert(game.winner==game.users.find(a) and game.reason==3 and game.rated)
	assert(Wire.games(server.ladder.players[c])==1)
	server.connect_user(c,3,now)
	assert(latest(c).reason==3 and latest(c).delta<0)
	assert(server.ladder.results.size()==2)
	# The first reader is now stale and cannot overwrite a later result.
	assert(not check.settle(Wire.token(12),[a,b],[1,2],0,1700000000) and check.damaged)
	check=Ladder.new(db)
	assert(check.start(file) and check.players==server.ladder.players)
	for i in 6:
		assert(check.settle(Wire.token(12),[a,b],[1,2],0,1700000000+i))
	assert(check.board()[0][0]==a.left(8) and Wire.valid_profile(db,check.board()[0]))

func save_rows(data):
	var stream=FileAccess.open(file,FileAccess.WRITE)
	stream.store_string(data)
	stream.close()

func history():
	var valid=FileAccess.get_file_as_string(file)
	var ledger=Ladder.new(db)
	assert(ledger.start(file))
	var top=ledger.board().duplicate(true)
	var final=ledger.players.duplicate(true)
	var rows=valid.strip_edges().split("\n")
	var edited=Wire.decode(rows[1].to_utf8_buffer())
	edited.delta+=1
	var invalid=valid.replace(rows[1],JSON.stringify(edited))
	for data in [valid.left(-1),valid+"{",valid+rows[0]+"\n",invalid,valid+"\n"]:
		save_rows(data)
		assert(not ledger.start(file) and ledger.damaged and not ledger.board() and not ledger.players)
		assert(not ledger.settle(Wire.token(12),[a,b],[1,2],1,1900000000))
		assert(FileAccess.get_file_as_string(file)==data)
	var host=Host.new()
	assert(host.start(db,0,file))
	server=host.hub
	server.connect_user(a,1,now)
	assert(not latest(a).ranked and not latest(a).board)
	command(a,["queue",Wire.RANKED])
	assert(latest(a).reason=="storage" and not server.queue)
	command(a,["create",1,1,0,0,0,0,0,0])
	assert(latest(a).phase=="invite")
	host.stop()
	save_rows(valid)
	assert(ledger.start(file) and not ledger.damaged and ledger.players==final and ledger.board()==top)
	assert(ledger.standing[a]==1 and ledger.standing[b]==2)
	assert(ledger.recent[c].front()[4]==3)
	for k in [a,b,c]:
		assert(Wire.valid_recent(db,ledger.recent[k],ledger.players[k]))
		assert(not k in JSON.stringify(ledger.recent[k]))
	var wrong=ledger.recent[a].duplicate(true)
	wrong[0][5]+=1
	assert(not Wire.valid_recent(db,wrong,ledger.players[a]))
	assert(ledger.change(ledger.cfg.floor_rating,ledger.cfg.rating,1)==0)
	assert(ledger.change(1300,1300,2)==0 and ledger.change(1400,1200,2)<0)
	assert(not ledger.settle(Wire.token(12),[a,a],[1,2],0,1700000010))
	assert(FileAccess.get_file_as_string(file)==valid)

func queues():
	server=Hub.new(db)
	var season=server.ladder.cfg
	for k in [a,b,c]:server.connect_user(k,1,now)
	enqueue(a,Wire.RANKED)
	enqueue(b,Wire.RANKED)
	enqueue(c,Wire.RANKED)
	server.ladder.players[b]=server.ladder.profile(b,1)
	server.ladder.players[b][2]+=season.band
	server.tick(now)
	var game=server.seats[a]
	assert(server.seats[c]==game and b in server.queue)
	command(b,["cancel"])
	now=game.deadline
	server.tick(now)
	assert(game.reason==4 and not game.rated)
	for k in [a,c]:command(k,["leave",game.id])
	server.ladder.players[b][2]+=season.expand
	enqueue(a,Wire.RANKED)
	enqueue(b,Wire.RANKED)
	server.tick(now)
	assert(server.queue.size()==2)
	now+=season.expand_every*1000
	server.tick(now)
	game=server.seats[a]
	assert(not server.queue and server.seats[b]==game)
	submit(game,game.users.find(b),[0])
	now=game.deadline
	server.tick(now)
	assert(game.reason==2 and game.winner==game.users.find(b) and game.rated)
	now=game.deadline
	server.tick(now)
	assert(not server.seats and not server.games)
	enqueue(c,Wire.QUICK)
	now+=season.fast_limit*1000
	server.tick(now)
	assert(not server.queue and latest(c).reason=="expired")

func protocol():
	server=Hub.new(db)
	for k in [a,b]:server.connect_user(k,1,now)
	command(a,["create",3,3,0,2,0,0,0,0])
	var msg=latest(a)
	assert(Snapshot.new().load_room(db,server.version,msg))
	for field in ["side","profiles","ready","cfg","id","code","away","blocked","turns","credit","rounds"]:
		var bad=msg.duplicate(true)
		bad.erase(field)
		assert(not Snapshot.new().load_room(db,server.version,bad))
	command(b,["join",msg.code])
	var game=server.seats[a]
	for i in 2:submit(game,i,game.rules.pack_team(game.rules.create_team(i)))
	msg=latest(a)
	assert(msg.phase=="turn" and Snapshot.new().load_room(db,server.version,msg))
	var bad=msg.duplicate(true)
	bad.phase="lead"
	bad.mine=bad.battle[0]
	bad.forms=[1,3,5]
	bad.erase("battle")
	assert(not Snapshot.new().load_room(db,server.version,bad))
	bad=msg.duplicate(true)
	bad.battle[3]=[[0,999,1]]
	assert(not Snapshot.new().load_room(db,server.version,bad))
	# Opponents can lock while a player is offline. No action leaks before resolution.
	server.disconnect_user(a,now)
	submit(game,1,[game.duel.computer(1,2)])
	now+=30000
	server.connect_user(a,1,now)
	msg=latest(a)
	assert(msg.ready==[false,true] and not msg.battle[3] and "choice" not in msg)
	assert(msg.left==server.cfg.turn_time and msg.credit[0]==server.cfg.grace-30)
	complete(game)
