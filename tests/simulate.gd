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

var version=FileAccess.get_sha256("res://data/balance.json")
var db=LeagueCatalog.new()
const PARTS=4
const REPORT="res://design/preview.csv"
var part=-1
var merge=false
var focus={}
var moves={}

func _initialize():
	var flags=OS.get_cmdline_user_args()
	for flag in flags:
		if flag.begins_with("--part="):
			part=int(flag.trim_prefix("--part="))
			assert(flag=="--part=%d"%part and part in range(PARTS))
			continue
		if not flag.begins_with("--focus="):continue
		for part in flag.trim_prefix("--focus=").split(","):
			if not part.is_valid_int() or int(part)<0 or int(part)>=db.d.spirits.size() or "--write" in flags:
				printerr("Choose valid family IDs for --focus, without --write")
				quit(1)
				return
			focus[int(part)]=true
	merge="--merge" in flags
	if (part>=0 and (merge or "--write" in flags or "--check" in flags)) or (focus and (merge or part>=0 or "--check" in flags)) or ("--write" in flags and "--check" in flags):
		printerr("Conflicting simulation modes")
		quit(1)
		return
	var early=league(7)
	var late=league(50)
	if part>=0:
		var f=FileAccess.open(scratch(part),FileAccess.WRITE)
		assert(f)
		f.store_string(JSON.stringify({"part":part,"version":version,"early":early,"late":late}))
		f.close()
		print("PASS SIMULATE part ",part+1,"/",PARTS," games ",early.games+late.games)
	elif "--write" in flags or "--check" in flags:
		var write="--write" in flags
		var output=REPORT
		if "--stage" in flags:
			assert(merge)
			output=scratch(0).get_base_dir()+"/preview.csv.tmp"
		var file=FileAccess.open(output,FileAccess.WRITE if write else FileAccess.READ)
		if not file:
			quit(1)
			return
		var header=PackedStringArray(["物种ID","物种","进化","属性","定位","学招数","进化等级","七级胜率%","满级胜率%"])
		if write:
			file.store_string("\ufeff")
			file.store_csv_line(header)
		else:
			var columns=file.get_csv_line()
			columns[0]=columns[0].trim_prefix("\ufeff")
			assert(columns==header)
		for s in db.d.spirits:
			var row=PackedStringArray([str(s.id),s.name,s.evolved,db.types(s.id),s.role,str(db.pools[s.id].size()),str(s.evolve),"%.1f"%early[s.id],"%.1f"%late[s.id]])
			if write:file.store_csv_line(row)
			elif file.get_csv_line()!=row:
				printerr("Stale design/preview.csv at ",s.name,". Run python -B -X utf8 tools/release.py preview")
				quit(1)
				return
		if not write:assert(file.get_position()==file.get_length())
		file.close()
	if part<0:print("PASS SIMULATE")
	quit()

func scratch(index):
	var id=OS.get_environment("WINDBELL_RUN_ID")
	assert(id.length()==32 and id.is_valid_hex_number())
	var path="res://tests/.runs/wb-%s/"%id
	assert(FileAccess.file_exists(path+".windbell-run"))
	return path+"sim-%d.json"%index

func league(level):
	var wins=[]
	var duration=0
	var draws=0
	var games=0
	var n=db.d.spirits.size()
	wins.resize(n)
	wins.fill(0.0)
	if merge:
		for index in PARTS:
			var data=JSON.parse_string(FileAccess.get_file_as_string(scratch(index)))
			assert(data.part==index and data.version==version)
			var stats=data.early if level==7 else data.late
			assert(stats.wins.size()==n)
			duration+=int(stats.duration)
			draws+=int(stats.draws)
			games+=int(stats.games)
			for k in n:wins[k]+=stats.wins[k]
	for i in range(maxi(0,part),0 if merge else n,PARTS if part>=0 else 1):
		for j in range(i+1,n):
			if focus and i not in focus and j not in focus:continue
			for rep in 2:
				# Fixed per match. Adding a family, focusing on one or splitting
				# rounds across processes cannot reroll the other fixtures.
				seed(83920+(((level*65536+i)*65536+j)*2+rep))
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
	if part>=0:return {"games":games,"duration":duration,"draws":draws,"wins":wins}
	print("Lv.",level," GAMES ",games," average ",float(duration)/games," draws ",draws)
	if focus:
		for id in focus:
			var names=moves[id].map(func(mid):return db.d.skills[mid].name)
			print("Lv.%d %d %s %.1f%% "%[level,id,db.d.spirits[id].name,wins[id]*50.0/(n-1)],"、".join(names))
		return wins
	assert(games==n*(n-1))
	assert(wins.reduce(func(a,b):return a+b,0.0)==games)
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
