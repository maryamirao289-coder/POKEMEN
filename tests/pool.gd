extends "res://tests/harness.gd"
# Concurrent local clients exercise the real WebSocket queue, not a mock hub.
# Clients decide from their own snapshots. Only final assertions inspect host
# state so that leaked seats or duplicate settlements fail this test.
const Host=preload("res://systems/online/server.gd")
const Client=preload("res://systems/online/client.gd")
const Wire=preload("res://systems/online/wire.gd")
const Snapshot=preload("res://systems/online/snapshot.gd")
var people=24
var db
var host
var users=[]
var outcomes={}
var disconnects=0
var submitted=0

func check_packet(u,packet):
	match packet.op:
		"hello","queue","pong":return
		"lobby":
			assert(Wire.valid_recent(db,packet.recent,packet.you))
			if u.left:
				assert(Wire.games(packet.you)==int(u.kind==Wire.RANKED))
				u.done=true
			else:
				assert(not u.room)
				u.waiting=true
		"room":
			var s=Snapshot.new()
			assert(s.load_room(db,host.hub.version,packet))
			assert(packet.profiles[packet.side][0]==u.tag and packet.kind==u.kind)
			assert(not u.room or u.room==packet.id)
			u.room=packet.id
			u.state=s
			if packet.phase=="end" and not u.left:
				assert(packet.reason==0 and packet.rated==(u.kind==Wire.RANKED))
				var score=[packet.winner,packet.turns,packet.rounds,packet.score,packet.tape.slice(1)]
				if u.room not in outcomes:outcomes[u.room]=[score,packet.delta,packet.side]
				else:
					var old=outcomes[u.room]
					assert(old==[score,-packet.delta,1-packet.side])
					outcomes[u.room]=[]
				assert(u.client.send(["leave",u.room]))
				u.left=true
		_:assert(false,str(packet.op))

func act(u,now):
	var s=u.state
	if not s or u.left or not u.client.online:return
	var frame=s.data
	if u.drop and frame.phase=="turn" and s.events>=1:
		# Once per designated player, recreate the socket mid-match.
		u.client.drop()
		u.client.next_retry=now+260
		u.drop=false
		u.state=null
		u.last_rev=0
		disconnects+=1
		return
	if frame.rev<=u.last_rev or frame.ready[s.side] or now<u.next:return
	var order=[frame.phase,frame.id,frame.rev]
	match frame.phase:
		"ban":order.append(u.index%s.rules.registered())
		"select":
			for j in s.rules.registered():
				if j!=frame.blocked[s.side]:order.append(j)
				if order.size()==3+s.rules.size:break
		"turn":order.append(s.duel.computer(s.side,1))
		_:assert(false,frame.phase)
	assert(u.client.send(order))
	u.last_rev=frame.rev
	u.next=now+210
	submitted+=1

func go():
	db=preload("res://systems/catalog.gd").new()
	if "capacity" in OS.get_cmdline_user_args():
		people=db.d.relay[0].max_clients
		assert(people>=4 and people%4==0 and people<=db.dex.size())
	host=Host.new()
	assert(host.start(db,0,file))
	var url="ws://127.0.0.1:%d/arena"%host.port
	for i in people:
		var client=Client.new(db)
		var key=Wire.token()
		assert(client.begin(url,key,host.hub.version,1+i))
		var kind=Wire.RANKED if i<people/2 else Wire.QUICK
		var rules=host.hub.rules_for(Wire.standard(db,kind))
		var request=["queue",kind]+rules.pack_team(rules.create_team(i%db.d.lineups.size()))
		users.append({"index":i,"client":client,"tag":key.sha256_text().left(8),"kind":kind,
				"request":request,"room":"","state":null,"last_rev":0,"next":0,"drop":i%4==1,
				"left":false,"done":false,"waiting":false})
	var end=Time.get_ticks_msec()+maxi(60000,people*1000)
	var queued=false
	while Time.get_ticks_msec()<end:
		host.poll()
		var now=Time.get_ticks_msec()
		for u in users:
			u.client.poll()
			assert(not u.client.error,u.client.error)
			while u.client.packets:check_packet(u,u.client.packets.pop_front())
			act(u,now)
		if not queued and users.all(func(u):return u.waiting):
			for u in users:assert(u.client.send(u.request))
			queued=true
		if users.all(func(u):return u.done):break
		OS.delay_msec(4)
	assert(users.all(func(u):return u.done))
	assert(disconnects==people/4 and outcomes.size()==people/2 and outcomes.values().all(func(o):return not o))
	assert(not host.hub.seats and not host.hub.queue and not host.hub.games and not host.hub.invites)
	for u in users:u.client.close()
	for i in 200:
		host.poll()
		if not host.clients:break
		OS.delay_msec(4)
	assert(not host.clients and not host.owners and not host.hub.online)
	var season=host.hub.ladder
	host.stop()
	assert(season.results.size()==people/4 and season.players.size()==people/2)
	var restart=Host.new()
	assert(restart.start(db,0,file))
	assert(not restart.hub.ladder.damaged and restart.hub.ladder.players==season.players)
	assert(restart.hub.ladder.results==season.results and restart.hub.ladder.recent==season.recent)
	restart.stop()
	print("PASS POOL ",people," sockets, ",outcomes.size()," simultaneous games, ",submitted," orders, ",disconnects," reconnects, paired tapes and ledger restart")
	quit()
