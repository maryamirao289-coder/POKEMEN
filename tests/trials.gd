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

func run_match(o,number,difference,geared,attempt):
	var db=g.db
	seed(7831+o.id*421+attempt*59)
	g.active=0
	g.units=[]
	var level=mini(db.d.growth.size(),o.level+difference)
	var ids=range(108)
	ids.shuffle()
	for j in number:
		var u=db.create(ids[j],level,j+1)
		u.moves=db.suggested(u)
		if geared:u.gear=30 if j%2 else 29
		g.units.append(u)
	g.zone=o.zone
	var window=g.realm.next_window(o.zone,o.condition)
	g.realm.day=window[0]
	g.realm.minutes=window[1]
	g.encounter(o.species,o.level,true)
	var tracing=OS.get_cmdline_user_args().has("--trace") and attempt==0 and difference==-12 and o.species in [113,121,127,128]
	if tracing:print(db.title(g.enemy)," max ",g.enemy.hp," sky ",g.enemy.sky," list ",str(g.enemy.moves))
	for i in 70:
		var u=g.lead()
		var mid=g.Combat.ai(db,u,g.enemy)
		g.choice=u.moves.find(mid)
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
	g.story.bells=range(2,g.db.d.zones.size())
	var argv=OS.get_cmdline_user_args()
	var n=argv[0].to_int() if argv.size() else 20
	var results=[]
	var kinds=[[1,0,false],[3,0,false],[6,-12,false],[6,-6,false],[6,0,false],[6,0,true]]
	for k in kinds:results.append(0)
	var games=0
	for o in g.db.d.omens:
		if not g.db.legendary(o.species):continue
		var row=[]
		for j in kinds.size():
			var spec=kinds[j]
			var wins=0
			for i in n:
				g.realm.day=1+i%6
				g.realm.minutes=(i*71)%1440
				wins+=run_match(o,spec[0],spec[1],spec[2],i)
				games+=1
			results[j]+=wins
			row.append("%3d"%roundi(100.0*wins/n))
		print(g.db.d.spirits[o.species].name,"  "," ".join(row))
	print("Teams: solo, trio, six -12, six -6, six equal, six geared")
	print("Rates: ",results.map(func(w):return "%.1f"%(w*100.0*kinds.size()/games))," mean turns %.2f faints %.2f"%[float(trial_turns)/games,float(fainted)/games])
	assert(not stalled,"trial timeout")
	g.free()
	await create_timer(0.38).timeout
	print("PASS TRIALS ",games," battles, no stalled matches")
	quit()
