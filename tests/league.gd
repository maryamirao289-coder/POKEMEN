extends "res://tests/harness.gd"
const Arena=preload("res://systems/league.gd")
const Match=preload("res://systems/league_match.gd")
const Book=preload("res://systems/league_book.gd")
const Menu=preload("res://systems/league_menu.gd")
var db
var games=0

func go():
	seed(51294)
	db=preload("res://systems/catalog.gd").new()
	var rules=Arena.Rules.new(db)
	rules.seed_rng.seed=4701
	practice_teams()
	var seen={}
	for f in db.dex:
		var row=rules.recommend(f.id)
		assert(rules.legal(row))
		var kit=db.d.league_kits[f.family]
		assert(row.gear==kit.gear and ",".join(row.moves)==kit.moves)
		var u=rules.fighter(row,1)
		assert(db.title(u)==f.name and db.number(u)==f.id and u.lv==50)
		assert(u.hp==db.stat(u,0) and u.energy==rules.cfg.energy)
		if f.family in seen:assert(u.league_stats==seen[f.family].league_stats)
		seen[f.family]=u
		var moves=rules.moves(f.family)
		for mid in moves:
			assert(mid in db.known(u) or db.book_ok(u,mid))
	assert(seen.size()==db.d.spirits.size() and seen.size()==621)
	var bad=rules.create_team()
	bad[0].moves[1]=bad[0].moves[0]
	assert(not rules.valid_team(bad))
	bad[0].gear=0
	assert(not rules.legal(bad[0]))
	bad=rules.create_team()
	bad[0]=bad[1]
	assert(not rules.valid_team(bad))
	assert(not rules.configure([12,3,0,0,0,0,0]))
	assert(not rules.unpack_team([1,3,null,"",4,5]))
	assert(not rules.unpack_team([1,-1,0,1,1000000000,3]))
	profile(rules)
	turns(rules)
	for format in 3:
		for size in rules.sizes:
			assert(rules.configure([size,1,format,size%4,1+format,0,0]))
			for row in db.d.lineups:
				var team=rules.create_team(row.id)
				assert(rules.valid_team(team))
				assert(rules.unpack_team(rules.pack_team(team))==team)
				assert(rules.from_code(rules.team_code(team))==team)
				assert(not rules.from_code(rules.team_code(team)+",999"))
				full_duel(rules,team,rules.create_team())
			for value in [1823,29131]:
				rules.shuffle_pool(value)
				assert(rules.pool.size()==rules.cfg.draft_size)
				full_duel(rules,rules.create_team(),rules.create_team())
	session()
	select_mode()
	veto_drills()
	var next_version=FileAccess.open(file+".league",FileAccess.WRITE)
	next_version.store_string(JSON.stringify({"version":Book.SCHEMA+1}))
	next_version.close()
	var kept=Book.new(rules,file+".league")
	assert(kept.locked and not kept.edit(0,rules.create_team()))
	print("PASS LEAGUE ",db.dex.size()," legal forms / ",games," paired match simulations + saved squads and hotseat")
	quit()

func profile(rules):
	var roster=rules.create_team(3)
	var book=Book.new(rules,file+".league")
	var stale=Book.new(rules,file+".league")
	assert(book.edit(2,roster))
	assert(not stale.edit(0,roster) and stale.locked and not stale.rows[0])
	for i in 3:book.record(0,0,[1,0])
	var saved=Book.new(rules,file+".league")
	assert(saved.rows[2]==roster and saved.stats[0]==[3,0,0] and saved.best==3)
	var f=FileAccess.open(file+".league",FileAccess.WRITE)
	f.store_string("bad")
	f.close()
	saved=Book.new(rules,file+".league")
	assert(saved.backup and saved.rows[2]==roster)
	assert(saved.edit(2,[]))
	assert(not Book.new(rules,file+".league").rows[2])

func turns(rules):
	var duel=Match.new(rules)
	var packed=[rules.create_team(0),rules.create_team(1)]
	assert(not duel.start(packed,[0,3]))
	assert(duel.start(packed,[1,2]) and duel.active==[1,2])
	assert(duel.start(packed))
	assert(not duel.resolve([4,0],1))
	var u=duel.front(0)
	u.pass_guard=true
	assert(duel.resolve([5,6],25) and duel.turn==1)
	assert(duel.front(0).barrier and not u.pass_guard)
	u=duel.front(1)
	var hp=duel.front(0).hp
	assert(duel.resolve([4,0],2))
	assert(duel.front(1)==u and duel.teams[0][1].hp==hp)
	duel.front(1).hp=0
	assert(not duel.required(0) and duel.required(1))
	assert(not duel.legal(0,0) and duel.legal(0,-1))
	var last=duel.turn
	assert(duel.resolve([-1,4],15) and last==duel.turn)
	assert(duel.front(1).hp>0 and not duel.replace())
	duel.turn=duel.limit-1
	assert(duel.resolve([5,5],100) and duel.winner==0)

func full_duel(rules,a,b):
	var one=Match.new(rules)
	var two=Match.new(rules)
	assert(one.start([a,b]) and two.start([a,b]))
	for step in one.limit+rules.size*2:
		var picks=[one.computer(0,2),one.computer(1,games%3)]
		assert(one.resolve(picks,step+1))
		assert(two.resolve(picks,step+1))
		assert(one.teams==two.teams and one.frames==two.frames)
		if one.winner>=0:break
	assert(one.winner>=0 and one.winner==two.winner and one.turn<=one.limit)
	games+=1

func session():
	var s=Arena.new()
	s.db=db
	s.rules=Arena.Rules.new(db)
	s.book=Book.new(s.rules,"")
	s.setup(s.MODE_SOLO)
	s.cycle("draft",1)
	s.start_session()
	assert(s.rules.pool.size()==s.rules.cfg.draft_size)
	s.home()
	s.setup(s.MODE_LOCAL)
	s.cycle("draft",1)
	assert(not s.draft() and not s.rules.pool)
	s.rules.series=3
	s.start_session()
	assert(s.page=="build")
	s.ready()
	assert(s.page=="cover" and s.side==1)
	s.uncover()
	s.ready()
	assert(s.page=="cover")
	var replacements=0
	for i in 1000:
		assert(Menu.has(Menu.list(s),s.focus))
		match s.page:
			"cover":
				assert(Menu.list(s).size()==1)
				s.uncover()
			"act","switch":
				if s.page=="switch":replacements+=1
				var move=s.fight.computer(s.side,1)
				s.choose(move)
				assert(s.modal=="order")
				s.confirm_yes(null)
				assert(s.page in ["cover","replay"])
			"replay":s.after_replay()
			"break":s.again()
			"end":break
			_:assert(false,s.page)
	assert(s.page=="end" and s.rounds in [2,3] and replacements>0)
	assert(s.book.recent.size()==1)
	var records=Book.new(s.rules,file+".league")
	records.record(1,s.result,s.score,-1,s.tape)
	records=Book.new(s.rules,file+".league")
	var film=Arena.Review.new(db)
	assert(film.decode(records,records.tapes[0],records.recent[0]))
	assert(film.starts.size()==s.rounds and film.score==s.score)
	film.seek(film.events.size()-1)
	assert(film.frames==s.fight.frames and film.last())
	assert(film.next_round(1)==0 and film.next_round(-1)<film.index)
	var damaged=records.tapes[0].duplicate(true)
	damaged[4][0][1][0][1]=999
	assert(not Arena.Review.new(db).decode(records,damaged,records.recent[0]))
	for n in s.rules.cfg.history+1:records.record(1,s.result,s.score,-1,s.tape)
	assert(records.tapes.size()==s.rules.cfg.history and records.tapes.size()==records.recent.size())
	assert(Book.new(s.rules,file+".league").tapes.size()==records.tapes.size())
	s.prepare_lead()
	for i in 2:
		assert(s.page=="cover" and s.side==i)
		s.uncover()
		assert(s.page=="captain")
		s.dispatch(null,"cell"+str(i+1))
	assert(s.page=="cover" and s.rounds==0 and s.fight.active==[1,2])
	s.home()
	s.setup(s.MODE_CUP)
	s.start_session()
	s.ready()
	for round_id in s.rules.cfg.stages:
		assert(s.stage==round_id and s.fight.teams[1].size()==s.rules.size)
		for unit in s.fight.teams[1]:unit.hp=0
		s.fight.winner=0
		s.after_replay()
		if not s.win_cup:s.again()
	assert(s.win_cup and s.book.medals[0]==1)

func select_mode():
	for level in 3:
		var s=Arena.new()
		s.db=db
		s.rules=Arena.Rules.new(db)
		s.rules.seed_rng.seed=599+level
		s.book=Book.new(s.rules,"")
		s.setup(s.MODE_SOLO)
		s.cycle("size",1)
		var team=s.rules.create_team(4)
		var code=s.rules.team_code(team)
		s.cycle("size",1)
		var rules=s.rules
		assert(rules.preview and rules.size==3 and rules.registered()==6)
		assert(rules.from_code(code)==team)
		assert(not rules.configure([6,1,1,0,0,0,1]))
		s.ai_level=level
		s.cycle("series",1)
		if level==2:s.cycle("draft",1)
		s.start_session()
		s.ready()
		assert(s.page=="select" and not s.fight)
		var brain=s.selection
		assert(not brain.valid([0,0,2]) and not brain.valid([1,2,6]))
		if level:
			var state=rules.seed_rng.state
			var plan=brain.plan(1,level)
			var saved=brain.teams[0].duplicate(true)
			brain.picks[0]=[3,4,5]
			for row in brain.teams[0]:
				row.gear=-1
				row.moves=[]
			rules.seed_rng.state=state
			assert(plan==brain.plan(1,level))
			brain.teams[0]=saved
			brain.picks[0]=[]
		for i in 500:
			match s.page:
				"select":
					assert(not brain.picks[0])
					for n in 3:assert(brain.toggle(0,(s.rounds+n)%6))
					s.select_party()
				"act","switch":
					s.choose(s.fight.computer(s.side,1))
					s.confirm_yes(null)
				"waiting":s.resolve_if_ready()
				"replay":s.after_replay()
				"break":s.prepare_lead()
				"end":break
				_:assert(false,s.page)
		assert(s.page=="end" and s.rounds>=2)
		var movie=Arena.Review.new(db)
		assert(movie.decode(s.book,s.tape,s.book.recent[0]) and movie.starts.size()==s.rounds)
		for i in s.rounds:
			movie.seek(movie.starts[i])
			assert(movie.teams[0].size()==3 and movie.teams[0][0].species==brain.teams[0][i].form)
		s.home()
		s.setup(s.MODE_CUP)
		assert(not s.rules.preview and not s.selection)
	print("PASS SELECTION three opponents / hidden squads / six-slot codes / replay with different leads")

func veto_drills():
	for level in 3:
		var s=Arena.new()
		s.db=db
		s.rules=Arena.Rules.new(db)
		s.rules.seed_rng.seed=18771+level
		s.book=Book.new(s.rules,"")
		s.practice()
		assert(s.drill and s.rules.size==3 and s.rules.series==1 and s.veto_enabled())
		s.ai_level=level
		s.start_session()
		s.ready()
		assert(s.page=="web_ban" and not s.fight)
		var picks=s.selection
		if level:
			var visible=picks.veto_target(1,level)
			var saved=picks.teams[0].duplicate(true)
			for row in picks.teams[0]:
				row.moves=[]
				row.gear=-1
				row.style=3
			assert(visible==picks.veto_target(1,level))
			picks.teams[0]=saved
		s.confirm_ban()
		assert(s.page=="web_ban" and s.note)
		s.ban_pick=level+1
		s.confirm_ban()
		assert(s.page=="select" and picks.blocked[1]==level+1)
		for i in 2:assert(not picks.toggle(i,picks.blocked[i]))
		picks.picks[0]=picks.plan(0,level)
		s.select_party()
		assert(s.page=="act")
		for i in 2:assert(picks.teams[i][picks.blocked[i]] not in s.rosters[i])
		for step in 230:
			match s.page:
				"act","switch":
					s.choose(s.fight.computer(s.side,1))
					s.confirm_yes(null)
				"waiting":s.resolve_if_ready()
				"replay":s.after_replay()
				"end":break
				_:assert(false,s.page)
		assert(s.page=="end" and s.book.stats[5]==[0,0,0] and s.book.recent[0][0]==0)
		s.home()
		s.setup(s.MODE_LOCAL)
		s.rules.configure([3,3,0,1,0,0,1])
		s.cycle("veto",1)
		s.start_session()
		s.ready()
		s.uncover()
		s.ready()
		var chosen=[]
		for i in 550:
			match s.page:
				"cover":s.uncover()
				"web_ban":
					assert(s.ban_pick==-1)
					if not s.side:assert(s.selection.blocked==[-1,-1])
					s.ban_pick=(s.side+s.rounds*2)%6
					chosen.append(s.ban_pick)
					s.confirm_ban()
				"select":
					assert(s.selection.blocked[s.side]==chosen[-1-s.side])
					s.selection.picks[s.side]=s.selection.plan(s.side,level)
					s.select_party()
				"act","switch":
					s.choose(s.fight.computer(s.side,level))
					s.confirm_yes(null)
				"replay":s.after_replay()
				"break":s.prepare_lead()
				"end":break
				_:assert(false,s.page)
		assert(s.page=="end" and chosen.size()==s.rounds*2 and s.rounds>=2)
		var preview=s.Review.new(db)
		assert(preview.decode(s.book,s.book.tapes[0],s.book.recent[0]))
	print("PASS DRILL offline ranked practice and hidden hotseat bans / series resets / no rated results")

# Exercise the advertised sequences against a real opponent that keeps
# its active unit in play. In a normal match a switch can deny the link.
func practice_teams():
	var school=Arena.new()
	school.db=db
	school.rules=Arena.Rules.new(db)
	school.lessons=school.Advice.lessons(db)
	assert(not school.can_lessons())
	school.practice()
	assert(school.can_lessons() and school.lessons.size()==3)
	for row in school.lessons:
		assert(school.rules.valid_team(row.team) and school.rules.team_code(row.team)==row.code)
	school.rules.format=2
	assert(not school.can_lessons())
	school.rules.format=0
	school.rules.shuffle_pool(1234)
	assert(not school.can_lessons())
	school.rules.shuffle_pool(0)
	assert(school.can_lessons())
	var bay=school.lessons[0].team
	var ice=school.lessons[1].team
	var fusion=school.lessons[2].team
	var fight=Match.new(school.rules)
	var opposition=[ice[2],ice[0],ice[3]]
	assert(db.d.skills[opposition[0].moves[2]].effect=="弱")
	assert(fight.start([[bay[2],bay[0],bay[1]],opposition]))
	assert(fight.resolve([3,2],7111) and fight.front(0).pass_guard)
	assert(fight.resolve([Match.SWITCH+1,2],7112))
	assert(fight.front(0).barrier and not fight.teams[0][0].pass_guard and fight.charges[0]==1)
	assert(fight.start([[ice[5],ice[1],ice[4]],opposition]))
	assert(fight.resolve([2,2],7113) and fight.front(1).mark=="星")
	assert(not fight.legal(0,3) and fight.legal(0,Match.RING+3))
	assert(fight.resolve([Match.RING+3,2],7114))
	assert(fight.front(0).barrier and not fight.front(1).mark and not fight.charges[0])
	assert(fight.start([[fusion[2],fusion[4],fusion[0]],opposition]))
	assert(fight.resolve([2,2],7115) and fight.front(1).mark=="雷")
	assert(fight.resolve([3,2],7116))
	assert(fight.front(0).energy>0 and not fight.front(1).mark)
	assert(fight.resolve([3*Match.RING+Match.SWITCH+1,2],7117))
	assert(fight.front(0).barrier and not fight.charges[0])
	print("PASS LESSONS 3 six-member codes, relay shield, star harmony, thunder link, guarded swap")
