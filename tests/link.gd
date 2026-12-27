extends SceneTree
const Arena=preload("res://systems/league.gd")
const Link=preload("res://systems/league_link.gd")

func peer(db,mode):
	var s=Arena.new()
	s.db=db
	s.rules=Arena.Rules.new(db)
	s.book=Arena.Book.new(s.rules,"")
	s.setup(mode)
	return s

func _initialize():
	var link=Link.new()
	assert(not Link.local_address("example.org") and not Link.local_address("192.168.1.300"))
	assert(Link.local_address("192.168.2.1") and Link.local_address("127.0.0.1"))
	assert(not link.receive("[1]") and not link.receive("0,-3") and not link.receive("9,9999999999"))
	assert(not link.receive("1,".repeat(50)))
	assert(link.receive("1,2,3") and link.packets==[[1,2,3]])
	var db=preload("res://systems/catalog.gd").new()
	for preview in [false,true]:
		series(db,preview)
	for slow_host in [true,false]:
		skip_final(db,slow_host)
	print("PASS LINK checked final frame survives either peer leaving early")
	quit()

func series(db,preview):
	var host=peer(db,Arena.MODE_HOST)
	var guest=peer(db,Arena.MODE_JOIN)
	host.rules.seed_rng.seed=5084
	guest.rules.seed_rng.seed=4668
	guest.start_session()
	assert(guest.page=="join" and not guest.link.listening and guest.note)
	guest.address="999.0.0.33"
	guest.start_session()
	assert(guest.page=="join" and not guest.link.listening)
	host.rules.cfg.port=0
	host.rules.size=3
	host.rules.format=2
	host.rules.series=3
	host.rules.preview=preview
	host.rules.seed_pool=12345
	host.rules.weather=3
	host.start_session()
	assert(host.page=="room")
	guest.rules.cfg.port=host.link.server.get_local_port()
	guest.address="127.0.0.1"
	guest.start_session()
	var finals=0
	var replacements=0
	var ready_tick=0
	var selections=0
	for step in 6000:
		for s in [host,guest]:
			s.network(0.001)
			match s.page:
				"room","waiting","sync":pass
				"build":
					assert(s.rules.pool.size()==18 and s.rules.format==2 and s.rules.weather==3)
					assert(s.rules.preview==preview and s.rosters[s.side].size()==(6 if preview else 3))
					if s==host or ready_tick>4:s.ready()
					ready_tick+=1
				"select":
					assert(preview and not s.locked and not s.selection.picks[s.side])
					if s==host and step%5 or s==guest and step%3:continue
					assert(not s.accept([Link.SELECT,s.seq,0,0,1]))
					assert(not s.accept([Link.SELECT,s.seq+1,0,1,2]))
					for index in 3:s.dispatch(null,"pick"+str((index+s.seq+s.side)%6))
					s.dispatch(null,"deploy")
					selections+=1
				"switch","act":
					if s.page=="switch":replacements+=1
					if s==host and step%3!=0:continue
					var pick=s.fight.computer(s.side,1)
					s.choose(pick)
					s.confirm_yes(null)
				"replay":
					if s==host or step%4==1:s.after_replay()
				"break":
					if preview:s.prepare_lead()
					else:s.again()
				"end":
					if finals<1:
						if host.page=="end" and guest.page=="end" and not host.locked and not guest.locked:
							assert(host.score==guest.score and host.fight.history==guest.fight.history)
							if preview:
								host.prepare_lead()
								guest.prepare_lead()
							else:
								host.again()
								guest.again()
							finals+=1
				_:assert(false,s.page+" "+s.note)
		if finals==1 and host.page=="end" and guest.page=="end" and not host.locked and not guest.locked:break
		if step%10==0:OS.delay_usec(500)
	assert(finals==1 and replacements>0 and host.book.recent.size()==2 and guest.book.recent.size()==2)
	assert(host.fight.teams==guest.fight.teams and host.score==guest.score and host.seq==guest.seq)
	assert(host.book.stats[2][0]==guest.book.stats[2][1])
	assert(not host.accept([Link.PICK,0,2]))
	assert(selections>=8 if preview else not selections)
	for s in [host,guest]:
		for i in 2:
			var film=Arena.Review.new(db)
			assert(film.decode(s.book,s.book.tapes[i],s.book.recent[i]))
			assert(film.rules.preview==preview)
			if preview:
				var broken=s.book.tapes[i].duplicate(true)
				broken[4][0][0][0]=broken[4][0][0][1]
				assert(not Arena.Review.new(db).decode(s.book,broken,s.book.recent[i]))
	host.dispatch(null,"log")
	guest.link.close()
	for i in 20:
		host.network(1.0)
		if not host.link.online:break
	assert(not host.link.online and host.page=="history")
	host.back(null)
	assert(host.page=="end" and not host.locked and host.book.recent.size()==2)
	host.home()
	print("PASS LINK two peers / two series / ",host.book.recent.size()," results / ",replacements," replacements / ",selections," hidden selections")

# The fast player can reach the lobby while the other watches the last hit.
func skip_final(db,slow_host):
	var host=peer(db,Arena.MODE_HOST)
	var guest=peer(db,Arena.MODE_JOIN)
	var slow=host if slow_host else guest
	var fast=guest if slow_host else host
	host.rules.cfg.port=0
	host.rules.size=1
	host.rules.seed_rng.seed=99
	host.start_session()
	guest.rules.cfg.port=host.link.server.get_local_port()
	guest.address="127.0.0.1"
	guest.start_session()
	var exited=false
	for step in 2000:
		for s in [slow,fast]:
			if exited and s==fast:continue
			s.network(0.002)
			match s.page:
				"room","waiting","sync":pass
				"build":s.ready()
				"act":
					s.choose(s.fight.computer(s.side,1))
					s.confirm_yes(null)
				"replay":
					if s==fast or s.fight.winner<0:s.after_replay()
				"end":assert(s==fast)
				_:assert(false,s.page+" "+s.note)
		if not exited and fast.page=="end" and slow.ack==slow.seq and slow.page=="replay":
			assert(fast.book.recent.size()==1 and slow.book.recent.size()==1)
			assert(slow.score==[0,0] and slow.rounds==0)
			fast.home()
			exited=true
		if exited and not slow.link.online:break
		OS.delay_usec(500)
	assert(exited and not slow.link.online and slow.page=="replay")
	slow.after_replay()
	assert(slow.page=="end" and slow.score==fast.score and slow.book.recent.size()==1)
	assert(slow.book.stats[2][0]==fast.book.stats[2][1] and slow.book.stats[2][1]==fast.book.stats[2][0])
	var film=Arena.Review.new(db)
	assert(film.decode(slow.book,slow.book.tapes[0],slow.book.recent[0]))
	slow.home()
