extends SceneTree
const C=preload("res://systems/combat.gd")
var db=preload("res://systems/catalog.gd").new()
func _initialize():
	seed(83920)
	var wins=[]
	var duration=0
	var draws=0
	var games=0
	for i in db.d.spirits.size():wins.append(0.0)
	for i in db.d.spirits.size():
		for j in range(i+1,db.d.spirits.size()):
			for rep in 2:
				var a=db.create(i,7,1)
				var b=db.create(j,7,2)
				if rep:
					for u in [a,b]:db.equip(u,3,db.known(u)[5])
				for t in 30:
					duration+=1
					C.duel(db,a,b,C.ai(db,a,b),C.ai(db,b,a))
					if not a.hp or not b.hp:break
				if a.hp and b.hp:
					wins[i]+=0.5
					wins[j]+=0.5
					draws+=1
				else:wins[i if a.hp else j]+=1
				games+=1
	print("GAMES ",games," average ",float(duration)/games," draws ",draws)
	var roles={}
	var file=FileAccess.open("res://design/preview.csv",FileAccess.WRITE)
	file.store_string("\ufeff")
	file.store_csv_line(["编号","物种","进化","属性","定位","学招数","进化等级","七级胜率%"])
	for i in db.d.spirits.size():
		var s=db.d.spirits[i]
		if not roles.has(s.role):roles[s.role]=[]
		roles[s.role].append(wins[i])
		file.store_csv_line(PackedStringArray([str(i),s.name,s.evolved,db.types(i),s.role,str(db.pools[i].size()),str(s.evolve),"%.1f"%(wins[i]/((db.d.spirits.size()-1)*0.02))]))
	for k in roles:print(k," ",mean(roles[k]))
	for element in "草火水雷岩风冰毒钢光影星":
		var values=[]
		for s in db.d.spirits:
			if s.primary==element:values.append(wins[s.id])
		print(element," ",mean(values))
	print("MIN ",wins.min()/((db.d.spirits.size()-1)*0.02)," ",db.d.spirits[wins.find(wins.min())].name," MAX ",wins.max()/((db.d.spirits.size()-1)*0.02)," ",db.d.spirits[wins.find(wins.max())].name)
	quit()
func mean(arr):
	return arr.reduce(func(a,b):return a+b,0.0)/arr.size()/((db.d.spirits.size()-1)*0.02)
