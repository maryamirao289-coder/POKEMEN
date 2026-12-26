extends SceneTree
# Compare only legal, level-appropriate moves. No book, gear, weather or boss
# modifier. The second leg re-rolls IVs and reverses who acts as player.
const C=preload("res://systems/combat.gd")
# In an unequipped duel the six stats never change. Rolls, hit checks,
# statuses, targeting and the combat code still run for every turn.
class LeagueCatalog:
	extends "res://systems/catalog.gd"
	var setups={}
	func stat(u,i):
		if u.has("_sheet"):return u._sheet[i]
		return super.stat(u,i)
	func prepare(id,level,uid):
		var u=create(id,level,uid)
		var sheet=[]
		for i in 6:sheet.append(stat(u,i))
		u._sheet=sheet
		# Of the IVs only the resulting physical/special style affects a
		# recommendation for a fixed level, no books and no equipment.
		var style=Vector3i(id,level,int(sheet[1]>=sheet[3]))
		if not setups.has(style):
			u.moves=suggested(u)
			assert(u.moves.size()==4 and equip(u,0,u.moves[0]))
			setups[style]=u.moves
		else:u.moves=setups[style].duplicate()
		return u

var db=LeagueCatalog.new()
var focus={}
var moves={}

func _initialize():
	var flags=OS.get_cmdline_user_args()
	for flag in flags:
		if not flag.begins_with("--focus="):continue
		for part in flag.trim_prefix("--focus=").split(","):
			if not part.is_valid_int() or int(part)<0 or int(part)>=db.d.spirits.size() or "--write" in flags:
				printerr("Choose valid family IDs for --focus, without --write")
				quit(1)
				return
			focus[int(part)]=true
	seed(83920)
	var early=league(7)
	var late=league(50)
	if "--write" in OS.get_cmdline_user_args():
		var file=FileAccess.open("res://design/preview.csv",FileAccess.WRITE)
		if not file:
			quit(1)
			return
		file.store_string("\ufeff")
		file.store_csv_line(["物种ID","物种","进化","属性","定位","学招数","进化等级","七级胜率%","满级胜率%"])
		for s in db.d.spirits:
			file.store_csv_line(PackedStringArray([str(s.id),s.name,s.evolved,db.types(s.id),s.role,str(db.pools[s.id].size()),str(s.evolve),"%.1f"%early[s.id],"%.1f"%late[s.id]]))
		file.close()
	print("PASS SIMULATE")
	quit()

func league(level):
	var wins=[]
	var duration=0
	var draws=0
	var games=0
	var n=db.d.spirits.size()
	wins.resize(n)
	wins.fill(0.0)
	for i in n:
		for j in range(i+1,n):
			if focus and i not in focus and j not in focus:continue
			for rep in 2:
				var a=db.prepare(j if rep else i,level,1)
				var b=db.prepare(i if rep else j,level,2)
				if focus:
					for u in [a,b]:
						if u.id in focus:moves[u.id]=u.moves
				for t in 50:
					duration+=1
					C.duel(db,a,b,C.ai(db,a,b),C.ai(db,b,a))
					if not a.hp or not b.hp:break
				if a.hp and b.hp:
					wins[i]+=0.5
					wins[j]+=0.5
					draws+=1
				else:wins[a.id if a.hp else b.id]+=1
				games+=1
	print("Lv.",level," GAMES ",games," average ",float(duration)/games," draws ",draws)
	if focus:
		for id in focus:
			var names=moves[id].map(func(mid):return db.d.skills[mid].name)
			print("Lv.%d %d %s %.1f%% "%[level,id,db.d.spirits[id].name,wins[id]*50.0/(n-1)],"、".join(names))
		return wins
	assert(games==n*(n-1))
	var roles={}
	var types={}
	for s in db.d.spirits:
		wins[s.id]=wins[s.id]*50.0/(n-1)
		if not roles.has(s.role):roles[s.role]=[]
		if not types.has(s.primary):types[s.primary]=[]
		roles[s.role].append(wins[s.id])
		types[s.primary].append(wins[s.id])
	for group in [roles,types]:
		var summary=[]
		for k in group:
			var mean=group[k].reduce(func(a,b):return a+b,0.0)/group[k].size()
			summary.append("%s %.1f"%[k,mean])
		print("   ".join(summary))
	print("MIN %.1f %s MAX %.1f %s"%[wins.min(),db.d.spirits[wins.find(wins.min())].name,wins.max(),db.d.spirits[wins.find(wins.max())].name])
	return wins
