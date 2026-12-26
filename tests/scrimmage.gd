extends SceneTree
# Optional, paired balance diagnostic. Each opponent pairing has a stable
# seed regardless of the number of parallel Godot processes.
const C=preload("res://systems/combat.gd")
var db=preload("res://systems/catalog.gd").new()
var winners=[]
var uses=[]
var turns=0
var games=0
var draws=0
var openings=[]
var rosters=[]
var matrix=[]

func zeroes(n):
	var row=[]
	row.resize(n)
	row.fill(0)
	return row

func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.size()!=4:
		push_error("Run tools/scrimmage.ps1 with a destination directory.")
		quit(1)
		return
	var offset=int(args[0])
	var shards=int(args[1])
	var level=int(args[2])
	var n=db.d.spirits.size()
	for i in n:
		winners.append(0.0)
		uses.append({})
		openings.append({})
		rosters.append({})
		matrix.append(zeroes(n))
	for i in n:
		for j in range(i+1,n):
			if (i+j)%shards!=offset:continue
			for rep in 2:
				seed(70357+level*101+i*2311+j*2+rep)
				var a=db.create(j if rep else i,level,1)
				var b=db.create(i if rep else j,level,2)
				for u in [a,b]:
					u.moves=db.suggested(u)
					for m in u.moves:rosters[u.id][m]=rosters[u.id].get(m,0)+1
				for t in 50:
					turns+=1
					var mi=C.ai(db,a,b)
					var mj=C.ai(db,b,a)
					count_move(a,mi,t)
					count_move(b,mj,t)
					C.duel(db,a,b,mi,mj)
					if not a.hp or not b.hp:break
				if a.hp and b.hp:
					winners[i]+=0.5
					winners[j]+=0.5
					draws+=1
				else:
					var victor=a if a.hp else b
					var other=b if a.hp else a
					winners[victor.id]+=1
					matrix[victor.id][other.id]+=1
				games+=1
	var f=FileAccess.open(args[3],FileAccess.WRITE)
	assert(f)
	f.store_string(JSON.stringify({"w":winners,"u":uses,"o":openings,"r":rosters,"m":matrix,"turns":turns,"games":games,"draws":draws,"lv":level}))
	f.close()
	print("PASS SCRIMMAGE Lv.",level," ",offset+1,"/",shards,": ",games," games with ",turns," turns")
	quit()

func count_move(u,id,t):
	uses[u.id][id]=uses[u.id].get(id,0)+1
	if not t:openings[u.id][id]=openings[u.id].get(id,0)+1
