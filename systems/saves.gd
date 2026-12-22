extends RefCounted
static func save_game(g):
	if not g.units.size():return
	var data={"bells":g.story.bells,"chests":g.story.chests,"finished":g.story.finished,"version":4,"units":g.units,"coins":g.coins,"bag":g.bag,"active":g.active,"next_uid":g.next_uid,"claimed":g.claimed,"zone":g.zone,"badges":g.badges,"pos":[g.pos.x,g.pos.y]}
	data.realm={"trails":g.guide.stages,"track":g.guide.tracked,"sea":g.sea.flags,"harbor":g.port.flags,"survey":g.port.survey,"quiet":g.story.quiet}
	for k in ["room","day","minutes","delivered","defeated","muted"]:data.realm[k]=g.realm.get(k)
	g.save_error=true
	var file=ProjectSettings.globalize_path(g.path)
	var f=FileAccess.open(file+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify(data))
	f.flush()
	if f.get_error()!=OK:return
	f.close()
	if read(g,file)!=null and DirAccess.copy_absolute(file,file+".bak")!=OK:return
	g.save_error=DirAccess.rename_absolute(file+".tmp",file)!=OK
static func normalize(v):
	if typeof(v)==TYPE_FLOAT:return int(v)
	if v is Array:
		for i in v.size():v[i]=normalize(v[i])
	if v is Dictionary:
		for i in v:v[i]=normalize(v[i])
	return v
static func parse(path):
	if not FileAccess.file_exists(path):return null
	var j=JSON.new()
	if j.parse(FileAccess.get_file_as_string(path))!=OK:return null
	return normalize(j.data)
static func ints(arr,n,high):
	if not arr is Array or arr.size()!=n:return false
	for i in arr:
		if not i is int or i<0 or i>high:return false
	return true
static func read(g,file):
	var a=parse(file)
	if not a is Dictionary or a.get("version")!=4:return null
	if not a.get("units") is Array or a.units.is_empty():return null
	for k in ["active","zone","coins","next_uid","badges"]:
		if not a.get(k) is int or a[k]<0:return null
	if a.zone>=g.db.d.zones.size() or a.badges>2 or a.active>=mini(g.db.rules.max_party,a.units.size()):return null
	if ints(a.get("bag"),8,99999999):a.bag.append_array([0,0])
	if not ints(a.get("bag"),g.db.d.items.size(),99999999) or not ints(a.get("pos"),2,30) or not a.get("claimed") is Array:return null
	var seen={}
	for u in a.units:
		if not u is Dictionary:return null
		for k in ["id","lv","xp","gear","hp","uid"]:
			if not u.get(k) is int:return null
		if u.uid<1 or u.uid>=a.next_uid or seen.has(u.uid) or u.id<0 or u.id>=g.db.d.spirits.size() or u.lv<1 or u.lv>15 or u.gear not in [-1,4,5,6,7] or u.hp<0 or u.xp<0:return null
		seen[u.uid]=1
		if not ints(u.get("iv"),6,3) or not ints(u.get("moves"),4,131):return null
		g.db.reset(u)
		var valid=true
		for mid in u.moves:
			if mid not in g.db.known(u) or u.moves.count(mid)>1:valid=false
		if not valid or not g.db.equip(u,0,u.moves[0]):u.moves=g.db.known(u).slice(0,4)
		u.hp=mini(u.hp,g.db.stat(u,0))
		u.xp=mini(u.xp,maxi(0,g.db.needed(u)-1))
	if not a.units[a.active].hp:return null
	var info=a.get("realm",{})
	if not info is Dictionary:return null
	for k in ["room","day","minutes","delivered"]:
		if not info.get(k,0) is int:return null
	if not info.get("harbor",0) is int or info.get("harbor",0)<0 or info.get("harbor",0)>511:return null
	if not info.get("quiet",false) is bool:return null
	var trail=info.get("trails",[])
	if not trail is Array or trail.size()>g.db.d.trails.size():return null
	while trail.size()<g.db.d.trails.size():trail.append(0)
	info.trails=trail
	if not ints(trail,g.db.d.trails.size(),3) or not info.get("track",0) is int or info.get("track",0) not in range(3+g.db.d.trails.size()):return null
	if not info.get("sea",0) is int or info.get("sea",0)<0 or info.get("sea",0)>127:return null
	if not info.get("survey",0) is int or info.get("survey",0)<0 or info.get("survey",0)>1023:return null
	if info.get("room",0) not in [0,1,2,3,4,5,6,7,8,9,10,11,12,13] or (info.get("room",0) and a.zone!=0):return null
	if info.get("minutes",480)<0 or info.get("minutes",480)>=1440 or info.get("day",1)<1:return null
	if info.get("delivered",0) not in [0,1,2,3] or not info.get("muted",false) is bool:return null
	var stamps=info.get("defeated",[])
	if not stamps is Array or stamps.size()>13:return null
	for id in stamps:
		if not id is int or id not in g.realm.TRAINERS or stamps.count(id)>1:return null
	var old_room=g.realm.room
	g.realm.room=info.get("room",0)
	var z=g.zone
	g.zone=a.zone
	var loc=Vector2i(a.pos[0],a.pos[1])
	var bad=g.port.wall(g.realm.room,loc) if g.realm.room>=3 else g.blocked(loc)
	if g.realm.room==0 and a.zone==0 and a.has("realm"):
		for i in 4:
			if g.port.at(i)==loc:bad=false
	g.zone=z
	g.realm.room=old_room
	
	if bad and not a.has("realm") and a.zone==0:
		a.pos=[10,9]
		bad=false
	if bad and a.zone>=2:a.pos=[14,13]
	elif bad:return null
	for key in ["bells","chests"]:
		if not a.get(key,[]) is Array:return null
		for n in a.get(key,[]):
			if not n is int or n<2 or n>13:return null
	return a
static func resume_game(g):
	var a=read(g,g.path)
	if a==null:a=read(g,g.path+".bak")
	if a==null and g.path=="user://windbell9.json":
		a=read(g,"user://windbell8.json")
		if a==null:a=read(g,"user://windbell8.json.bak")
		if a==null:a=read(g,"user://windbell7.json")
		if a==null:a=read(g,"user://windbell7.json.bak")
		if a==null:a=read(g,"user://windbell6.json")
		if a==null:a=read(g,"user://windbell6.json.bak")
		if a==null:a=read(g,"user://windbell5.json")
		if a==null:a=read(g,"user://windbell5.json.bak")
		if a==null:a=read(g,"user://windbell4.json")
		if a==null:a=read(g,"user://windbell4.json.bak")
	restore(g,a)
static func restore(g,a):
	if a!=null:
		g.guide.setup(g)
		g.guide.stages=a.get("realm",{}).get("trails",g.guide.stages)
		g.guide.tracked=a.get("realm",{}).get("track",0)
		g.guide.stop()
		g.guide.receipt=[]
		g.sea.flags=a.get("realm",{}).get("sea",0)
		for key in ["room","day","minutes","delivered","defeated","muted"]:
			if a.get("realm",{}).has(key):g.realm.set(key,a.realm[key])
		g.story.bells=a.get("bells",[])
		g.story.chests=a.get("chests",[])
		g.story.finished=a.get("finished",false)
		for k in ["units","coins","bag","active","next_uid","claimed","zone","badges"]:g.set(k,a[k])
		g.pos=Vector2i(a.pos[0],a.pos[1])
		g.port.flags=a.get("realm",{}).get("harbor",0)
		g.port.survey=a.get("realm",{}).get("survey",0)
		g.story.quiet=a.get("realm",{}).get("quiet",false)
		g.port.settle(g)
		g.mode="map"
		g.msg("进度已恢复   ·   风铃湾红顶屋向南走，按 E 前往潮灯港")
	elif g.path=="user://windbell9.json":
		migrate(g,parse("user://windbell2.json"))
static func migrate(g,a):
	if not a is Array or a.size()!=12 or a[0]!=2:return
	if not a[1] is Array or a[1].is_empty() or not ints(a[1],a[1].size(),2) or not ints(a[3],3,10) or not ints(a[4],3,999) or a[5] not in a[1]:return
	for i in a[1]:
		var u=g.db.create(i*9,maxi(1,a[3][i]),g.next_uid)
		g.next_uid+=1
		u.xp=mini(a[4][i],g.db.needed(u)-1)
		g.units.append(u)
	g.active=a[1].find(a[5])
	g.badges=2 if a[7] else int(bool(a[6]))
	g.leave("已继承旧队伍、等级、经验和徽章。新档从风铃湾出发。")
