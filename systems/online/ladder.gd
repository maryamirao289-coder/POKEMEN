extends RefCounted
# One season, one writer. A complete, verified append is the sole source of
# both players' ranking. No client result, timestamp or rating is accepted.
const Wire=preload("res://systems/online/wire.gd")
var cfg
var db
var file=""
var offset=0
var damaged=false
var players={}
var results={}
var last={}
var top=[]
var standing={}
var recent={}
var dirty=true

func _init(catalog):
	db=catalog
	cfg=db.d.ladder_rules[0]

func start(path):
	file=path
	offset=0
	damaged=false
	reset()
	if not file or restore():return true
	# A partial season can give the wrong seed to every subsequent match.
	# Expose neither partial standings nor a writer until the operator restores it.
	reset()
	damaged=true
	return false

func reset():
	players.clear()
	results.clear()
	last.clear()
	standing.clear()
	recent.clear()
	top=[]
	dirty=true

func restore():
	if not FileAccess.file_exists(file):
		var blank=FileAccess.open(file,FileAccess.WRITE)
		if not blank:return false
		blank.close()
	var f=FileAccess.open(file,FileAccess.READ_WRITE)
	if not f:return false
	while f.get_position()<f.get_length():
		var line=f.get_line()
		if not line or not read_row(line):return false
	offset=f.get_length()
	if offset:
		f.seek(offset-1)
		if f.get_8()!=10:return false
	f.close()
	return true

# A profile is [public id, portrait, Elo, W, L, D, streak, best streak, peak].
# Only fingerprints appear on disk. Public ids are deliberately not credentials.
func profile(key,avatar):
	var p=players.get(key,[key.left(8),avatar,cfg.rating,0,0,0,0,0,cfg.rating]).duplicate()
	p[1]=avatar
	return p

func rating(key):
	return players[key][2] if key in players else cfg.rating

func change(a,b,winner):
	var expected=1.0/(1.0+pow(10.0,(b-a)/float(cfg.scale)))
	var actual=[1.0,0.0,0.5][winner]
	var delta=roundi(cfg.k*(actual-expected))
	if winner==0:delta=maxi(1,delta)
	if winner==1:delta=mini(-1,delta)
	return clampi(delta,cfg.floor_rating-a,b-cfg.floor_rating)

func pair(a,b):
	return a+b if a<b else b+a

func cooldown(a,b,now):
	return clampi(cfg.rematch_wait+last.get(pair(a,b),-cfg.rematch_wait)-now,0,cfg.rematch_wait)

func allowed(a,b,now):
	return a!=b and cooldown(a,b,now)==0

func read_row(line):
	var record=Wire.decode(line.to_utf8_buffer())
	var id=record.get("match")
	var users=record.get("players")
	var avatars=record.get("avatars")
	var winner=record.get("winner")
	var delta=record.get("delta")
	var stamp=record.get("at")
	var reason=record.get("reason",0)
	var turns=record.get("turns",0)
	if not Wire.ints([reason],1,0,3) or not Wire.ints([turns],1):return false
	if not Wire.hex(id,24) or id in results or record.get("season")!=cfg.season:return false
	if not users is Array or users.size()!=2 or not Wire.hex(users[0],64) or not Wire.hex(users[1],64) or users[0]==users[1]:return false
	if not Wire.ints(avatars,2,1,db.dex.size()) or not Wire.ints([winner],1,0,2):return false
	if not stamp is int or stamp<0 or not delta is int:return false
	if delta!=change(rating(users[0]),rating(users[1]),winner):return false
	for i in 2:
		var key=users[i]
		var p=profile(key,avatars[i])
		p[2]+=delta if not i else -delta
		p[5 if winner==2 else 3 if winner==i else 4]+=1
		p[6]=p[6]+1 if winner==i else 0
		p[7]=maxi(p[7],p[6])
		p[8]=maxi(p[8],p[2])
		players[key]=p
		if not key in recent:recent[key]=[]
		var outcome=2 if winner==2 else int(winner!=i)
		# Only a public tag and portrait identify the other seat. The full
		# fingerprint never leaves the server.
		recent[key].push_front([id,users[1-i].left(8),avatars[1-i],outcome,reason,delta if not i else -delta,p[2],turns])
		if recent[key].size()>db.d.league[0].history:recent[key].pop_back()
	last[pair(users[0],users[1])]=stamp
	results[id]=delta
	dirty=true
	return true

func settle(id,users,avatars,winner,stamp,reason=0,turns=0):
	if id in results:return true
	if damaged or not Wire.hex(id,24) or not Wire.ints([winner],1,0,2):return false
	if not users is Array or users.size()!=2 or not Wire.hex(users[0],64) or not Wire.hex(users[1],64) or users[0]==users[1]:return false
	if not Wire.ints(avatars,2,1,db.dex.size()) or not stamp is int or stamp<0:return false
	if not Wire.ints([reason],1,0,3) or not Wire.ints([turns],1):return false
	var delta=change(rating(users[0]),rating(users[1]),winner)
	var line=JSON.stringify({"match":id,"season":cfg.season,"players":users,"avatars":avatars,"winner":winner,"delta":delta,"at":stamp,"reason":reason,"turns":turns})
	if file:
		var f=FileAccess.open(file,FileAccess.READ_WRITE)
		if not f or f.get_length()!=offset:
			damaged=true
			return false
		f.seek_end()
		f.store_line(line)
		f.flush()
		if f.get_error()!=OK or f.get_position()!=offset+line.length()+1:
			damaged=true
			return false
		f.seek(offset)
		if f.get_line()!=line:
			damaged=true
			return false
		offset=f.get_length()
		f.close()
	if not read_row(line):damaged=true
	return not damaged

func board():
	if dirty:
		var keys=players.keys().filter(func(k):return Wire.games(players[k])>=cfg.placements)
		keys.sort_custom(func(a,b):
			if players[a][2]!=players[b][2]:return players[a][2]>players[b][2]
			if players[a][3]!=players[b][3]:return players[a][3]>players[b][3]
			return a<b)
		standing.clear()
		top=[]
		for i in keys.size():
			standing[keys[i]]=i+1
			if i<cfg.board:top.append(players[keys[i]])
		dirty=false
	return top
