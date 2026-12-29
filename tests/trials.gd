extends "res://tests/harness.gd"
# Exercise actual opponent/turn logic. Replacing only post-match screen
# changes avoids writing thousands of simulated teams to the player's disk.
class Match extends "res://game.gd":
	func reward(_caught):mode="won"
	func leave(_message):mode="lost"
	func save_game():return true
	func beep(_hz):pass

var trial_turns=0
var fainted=0
var stalled=0

func phase_checks():
	var db=g.db
	var trial=g.Combat.Trial
	for row in db.trials.values():
		var o=db.omens[row.species]
		g.zone=o.zone
		g.active=0
		for prepared in [false,true]:
			var front=9 if row.element in db.types(0) else 0
			g.units=[db.create(front,10,1),db.create(18,50,2)]
			g.encounter(o.species,o.level,true)
			var u=g.lead()
			var v=g.enemy
			assert(g.party().size()==2 and u.energy==db.rules.start+db.field.resonance)
			assert(g.units[1].energy==db.rules.start)
			assert(trial.supplies_left(g)==row.supplies)
			assert(not trial.response(row).is_empty())
			var cap=db.stat(v,0)
			v.hp=floori(cap*row.charge_hp/100.0)
			g.turn=maxi(1,row.period)
			var flags={"marked":false,"guarded":false,"swapped":false,"cracked":false}
			assert("蓄势" in trial.resolve(g,u,v,flags))
			assert(v.windup and v.hp==floori(cap*row.charge_hp/100.0))
			g.turn+=1
			if prepared:
				match row.answer:
					"异常":v.state="毒"
					"减速":v.state="缓"
					"破甲":flags.cracked=true
					"卸能":u.energy=0
					"抗性":flags.guarded=true
					"护盾":flags.swapped=true
					"接力":flags.marked=true
			trial.resolve(g,u,v,flags)
			assert(not v.get("windup",false) and v.charged==g.turn)
			assert(v.energy==(0 if prepared else db.rules.energy_max) and v.barrier!=prepared,row.name)
			v.state=""
			g.turn+=1
			v.hp=floori(cap*db.d.campaign[0].rage/100.0)
			assert("觉醒" in trial.resolve(g,u,v,flags))
			assert(v.awakened and v.energy==db.rules.energy_max)
			assert(trial.upcoming(row,g.turn+1,v)==row.final_period)
			g.turn+=row.final_period
			assert(row.name in trial.resolve(g,u,v,flags))
			db.reset(v)
			assert(not v.boss and not v.has("charged") and not v.has("windup") and not v.has("awakened"))
	# Exercise the actual input branch. An active switch counters this windup,
	# only the incoming partner takes the hit and a refused item costs no turn.
	g.units=[db.create(0,50,1),db.create(18,50,2)]
	g.encounter(121,43,true)
	g.enemy.windup=true
	g.choice=4
	g.replacement=1
	g.Combat.act(g,[])
	assert(g.active==1 and g.lead().participated and not g.units[0].get("participated",false))
	assert(g.enemy.energy==0 and "打断" in g.note)
	g.used_items={0:1,1:db.trials[g.enemy.id].supplies-1}
	g.bag=db.initial_bag()
	g.bag[0]=2
	g.lead().hp-=1
	var turn=g.turn
	g.choice=5
	g.remedy=0
	g.subject=1
	g.Combat.act(g,[])
	assert(g.bag[0]==2 and g.turn==turn and "试炼补给" in g.note)
	g.encounter(0,5)
	assert(g.used_items.is_empty() and not g.lead().get("participated",false))
	# Trainer waves share participation, but only the opening lead gets
	# the regional bonus, and re-entering a battle rolls neither forward.
	g.realm.trainer=0
	g.realm.round_index=0
	g.encounter(0,5)
	g.choice=0
	g.Combat.act(g,[])
	assert(g.lead().participated)
	var energy=g.lead().energy
	g.realm.round_index=1
	g.encounter(9,6)
	assert(g.lead().participated and g.lead().energy==energy)
	g.realm.trainer=-1
	g.realm.round_index=0
	g.encounter(0,5)
	assert(not g.lead().get("participated",false))
	print("PASS TRIAL PHASES 16 windups, interruptions, clocks, awakening, remedies, switching")

func strongest(db,u,v):
	var best=-1
	var score=-1
	for mid in u.moves:
		var m=db.d.skills[mid]
		if m.cost>u.energy or not m.power:continue
		var value=g.Combat.damage(db,u,v,m)*m.accuracy
		if value>score:
			score=value
			best=mid
	assert(best>=0)
	return best

# Optional paired test: identical IVs, weather, enemy and order. Fit at most
# one response per partner from its actual learning pool or a compatible book.
enum Policy { AUTO, ATTACK, ANSWER, SUPPLY }

func responses(row):
	return {"接力":"印","异常":"印破毒","减速":"缓麻","抗性":"盾","护盾":"盾","破甲":"裂离破","卸能":"盾"}[row.answer]

func prepare_counter(u,row):
	var db=g.db
	var effects=responses(row)
	for mid in u.moves:
		var m=db.d.skills[mid]
		if m.effect in effects and m.chance==100:return
	var chosen=-1
	var peak=-1
	var learned=db.known(u)
	for mid in learned+db.books.keys():
		if mid not in learned and not db.book_ok(u,mid):continue
		var m=db.d.skills[mid]
		if m.effect not in effects or m.chance<100 or mid in u.moves:continue
		var score=m.accuracy*m.power/(1.0+m.cost)
		if score>peak:
			peak=score
			chosen=mid
	if chosen<0:return
	var slot=1
	for j in [2,3]:
		if db.d.skills[u.moves[j]].power<db.d.skills[u.moves[slot]].power:slot=j
	if chosen in learned:db.equip(u,slot,chosen)
	else:
		var test=g.Inventory.try_book(db,u,chosen,slot)
		if test:
			u.books=test.books
			u.moves=test.moves

func intervene(row,u,supplies):
	var db=g.db
	var v=g.enemy
	if not v.get("windup",false):return
	var ready=g.Combat.Trial.answered(g,u,v,row,{"cracked":false,"guarded":u.barrier,"swapped":false,"marked":v.mark!=""})
	if ready and not (row.answer=="卸能" and u.energy==0):return
	for i in 4:
		var m=db.d.skills[u.moves[i]]
		if m.cost>u.energy:continue
		if (m.effect in responses(row) and m.chance==100) or (row.answer=="卸能" and u.energy==m.cost and m.cost):
			g.choice=i
			return
	if row.answer in ["护盾","抗性","减速"]:
		for k in g.party().size():
			var p=g.units[k]
			if not p.hp or k==g.active:continue
			if row.answer=="抗性" and row.element not in db.types(p.id):continue
			if row.answer=="减速" and g.Combat.speed(db,p)<=g.Combat.speed(db,v):continue
			g.choice=4
			g.replacement=k
			return
	if supplies and row.answer in ["护盾","抗性","卸能"] and not g.Inventory.combat_reason(g,53,g.active):
		g.subject=g.active
		g.remedy=53
		g.choice=5

func run_match(o,number,difference,geared,attempt,policy,lineup=[]):
	var db=g.db
	var mixed=policy!=Policy.AUTO
	if policy==Policy.SUPPLY:g.bag[53]=1
	seed(7831+o.id*421+attempt*59)
	g.active=0
	g.units=[]
	var level=mini(db.d.growth.size(),o.level+difference)
	var ids=range(108)
	ids.shuffle()
	if mixed:ids=[9,130,134,135,136,138]
	if lineup:ids=lineup
	for j in number:
		if mixed:seed(122801+attempt*37+j)
		var u=db.create(ids[j],level,j+1)
		db.recruit(u)
		if geared:u.gear=30 if j%2 else 29
		if policy>=Policy.ANSWER:prepare_counter(u,db.trials[o.species])
		g.units.append(u)
	g.zone=o.zone
	if mixed:seed(8812100+o.species*201+attempt)
	var window=g.realm.next_window(o.zone,o.condition)
	g.realm.day=window[0]
	g.realm.minutes=window[1]
	g.encounter(o.species,o.level,true)
	var tracing=OS.get_cmdline_user_args().has("--trace") and attempt==0 and difference==-12 and o.species in [113,121,127,128]
	if tracing:print(db.title(g.enemy)," max ",g.enemy.hp," sky ",g.enemy.sky," list ",str(g.enemy.moves))
	for i in 70:
		var u=g.lead()
		var mid=strongest(db,u,g.enemy) if mixed else g.Combat.ai(db,u,g.enemy)
		g.choice=u.moves.find(mid)
		if policy>=Policy.ANSWER:intervene(db.trials[o.species],u,policy==Policy.SUPPLY)
		g.Combat.act(g,[])
		if tracing:print(i+1,"   ",db.title(u)," ",u.hp," | ",g.enemy.hp," E",g.enemy.energy," | ",g.note)
		trial_turns+=1
		if g.mode=="won":return 1
		if g.mode=="lost":fainted+=1;return 0
		if g.picker=="替补":
			fainted+=1
			g.active=g.cursor
			g.picker=""
	stalled+=1
	return 0

func go():
	g=Match.new()
	g.path=file
	root.add_child(g)
	g.ui.effects=false
	g.story.bells=range(2,g.db.mail.origin)
	g.badges=2
	g.story.finished=true
	g.realm.defeated=g.realm.TRAINERS.keys()
	g.Progress.sync_command(g)
	assert(g.db.command_limit==g.db.d.growth.size())
	phase_checks()
	var argv=OS.get_cmdline_user_args()
	var n=argv[0].to_int() if argv.size() else 20
	var results=[]
	var kinds=[[1,0,false],[3,0,false],[6,-12,false],[6,-6,false],[6,0,false],[6,0,true],[6,0,false,Policy.ATTACK]]
	if argv.has("--tactics"):
		kinds=[[6,0,false,Policy.ATTACK],[6,0,true,Policy.ATTACK],[6,0,true,Policy.ANSWER],[6,0,true,Policy.SUPPLY]]
	# Same combat level, order and seeds. The first replacement has the
	# same two types as its predecessor. Never fight a recruit in this set.
	var chain=argv.has("--chain")
	var legends=[127,114,118,119,120,122]
	if chain:
		kinds=[[6,0,false,Policy.ATTACK,[]],[6,0,false,Policy.ATTACK,[9,114,134,135,136,138]],[6,0,false,Policy.ATTACK,legends]]
	for k in kinds:results.append(0)
	var games=0
	for o in g.db.d.omens:
		if not g.db.legendary(o.species):continue
		if chain and o.species in legends:continue
		var row=[]
		for j in kinds.size():
			var spec=kinds[j]
			var wins=0
			for i in n:
				g.realm.day=1+i%6
				g.realm.minutes=(i*71)%1440
				wins+=run_match(o,spec[0],spec[1],spec[2],i,spec[3] if spec.size()>3 else Policy.AUTO,spec[4] if chain else [])
				games+=1
			results[j]+=wins
			row.append("%3d"%roundi(100.0*wins/n))
		print(g.db.d.spirits[o.species].name,"  "," ".join(row))
	if chain:print("Chain: mixed six, fire/rock recruit replaced by legendary, all six legendary")
	elif argv.has("--tactics"):print("Mixed six: attack, +gear, +counter builds and swaps, +one shield item")
	else:print("Teams: solo, trio, six -12, six -6, six equal, six geared, six mixed attack-only")
	print("Rates: ",results.map(func(w):return "%.1f"%(w*100.0*kinds.size()/games))," mean turns %.2f faints %.2f"%[float(trial_turns)/games,float(fainted)/games])
	assert(not stalled,"trial timeout")
	g.free()
	await create_timer(0.38).timeout
	print("PASS TRIALS ",games," battles, no stalled matches")
	quit()
