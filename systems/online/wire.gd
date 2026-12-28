extends RefCounted
# Clients only send small, flat ASCII messages. Never decode variants, object
# names or file paths from the wire. Public replies contain JSON data only.
const MAX_REQUEST=512
const MAX_REPLY=32768
const ALPHABET="23456789ABCDEFGHJKLMNPQRSTUVWXYZ"
const FRIEND=0
const QUICK=1
const RANKED=2
const TITLES=["好友房","快速对战","排位赛"]
const REASONS=["正常完赛","主动认输","操作超时","断线超时","双方超时","准备取消","服务中断"]
const RULES=preload("res://systems/league_rules.gd")

static func token(bytes=32):
	return Crypto.new().generate_random_bytes(bytes).hex_encode()

static func code(length):
	var chars=""
	for b in Crypto.new().generate_random_bytes(length):
		chars+=ALPHABET[b%ALPHABET.length()]
	return chars

static func valid_code(value,length):
	if not value is String or value.length()!=length:return false
	for c in value:
		if c not in ALPHABET:return false
	return true

static func hex(value,n):
	return value is String and value.length()==n and value==value.to_lower() and value.is_valid_hex_number(false) and not value.begins_with("-") and not value.begins_with("+")

static func numbers(parts):
	var result=[]
	for part in parts:
		if part.length()>10 or not part.is_valid_int():return []
		var n=int(part)
		if n< -1 or n>RULES.MAX_SEED or str(n)!=part:return []
		result.append(n)
	return result

static func parts(packet):
	if packet.size()<1 or packet.size()>MAX_REQUEST:return []
	for b in packet:
		if b<32 or b>126:return []
	var split=packet.get_string_from_ascii().split(" ")
	if "" in split or split.size()>48:return []
	return Array(split)

static func standard(db,kind):
	var net=db.d.relay[0]
	var ranked=kind==RANKED
	return [db.d.league[0].pick_size,1,0,net.public_stage if ranked else net.quick_stage,0,0,int(ranked)]

static func games(profile):
	return profile[3]+profile[4]+profile[5]

static func tier(db,points):
	var result=db.d.divisions[0]
	for row in db.d.divisions:
		if points>=row.threshold:result=row
	return result

static func division(db,profile):
	var left=db.d.ladder_rules[0].placements-games(profile)
	return "定位中 · 余%d场"%left if left>0 else tier(db,profile[2]).name

static func band(cfg,age):
	return cfg.band+int(age/cfg.expand_every)*cfg.expand

# Require a host, optional explicit port and one fixed service path. A pasted
# invitation only fills in the fields. It never auto-connects or embeds a key.
static func endpoint(address):
	if not address is String or address.length()>172:return ""
	var url=address.strip_edges().to_lower().trim_suffix("/")
	if not url:return ""
	if url.begins_with("https://"):url="wss://"+url.substr(8)
	if "://" not in url:url="wss://"+url
	var local=url.begins_with("ws://")
	if not local and not url.begins_with("wss://"):return ""
	var authority=url.substr(5 if local else 6).trim_suffix("/arena")
	var parts_list=authority.split(":")
	if not authority or parts_list.size()>2:return ""
	var host=parts_list[0]
	if not host or local and host not in ["localhost","127.0.0.1"]:return ""
	for part in host.split("."):
		if part.is_empty() or part.length()>63 or part.begins_with("-") or part.ends_with("-"):return ""
		for c in part:
			if c not in "abcdefghijklmnopqrstuvwxyz0123456789-":return ""
	var port=""
	if parts_list.size()>1:
		var raw=parts_list[1]
		if not raw.is_valid_int() or raw.length()>5 or raw!=str(int(raw)) or int(raw)<1 or int(raw)>65535:return ""
		if int(raw)!=(80 if local else 443):port=":"+raw
	var result=("ws://" if local else "wss://")+host+port+"/arena"
	return result if result.length()<=172 else ""

static func invite(url,room):
	return "WB20 "+url+" "+room

static func parse_invite(raw,length):
	if raw.length()>200:return []
	var fields=raw.strip_edges().split(" ",false)
	if fields.size()!=3 or fields[0]!="WB20" or not valid_code(fields[2],length):return []
	var url=endpoint(fields[1])
	if not url:return []
	return [url,fields[2]]

# Convert JSON numbers exactly once. Reject non-integral numbers and very
# large trees before any game state is touched.
static func normalize(value,depth=0):
	if depth>10:return false
	for index in value.keys() if value is Dictionary else value.size():
		var entry=value[index]
		match typeof(entry):
			TYPE_FLOAT,TYPE_INT:
				if not is_finite(entry) or absf(entry)>4294967295 or entry!=int(entry):return false
				value[index]=int(entry)
			TYPE_ARRAY,TYPE_DICTIONARY:
				if not normalize(entry,depth+1):return false
			TYPE_STRING,TYPE_BOOL:pass
			_:return false
	return true

static func decode(raw):
	if raw.size()>MAX_REPLY:return {}
	var json=JSON.new()
	if json.parse(raw.get_string_from_utf8())!=OK or not json.data is Dictionary:return {}
	if not normalize(json.data):return {}
	return json.data

static func ints(values,count,low=0,high=RULES.MAX_SEED):
	return values is Array and values.size()==count and values.all(func(i):return i is int and i>=low and i<=high)

static func valid_profile(db,profile):
	return (profile is Array and profile.size()==9 and hex(profile[0],8)
			and ints(profile.slice(1),8) and profile[1] in range(1,db.dex.size()+1))

static func valid_recent(db,rows,profile):
	var season=db.d.ladder_rules[0]
	var count=mini(games(profile),db.d.league[0].history)
	if not rows is Array or rows.size()!=count:return false
	var rating=profile[2]
	var used={}
	for row in rows:
		if not row is Array or row.size()!=8 or not hex(row[0],24) or not hex(row[1],8):return false
		if row[0] in used or not ints([row[2]],1,1,db.dex.size()):return false
		if not ints([row[3]],1,0,2) or not ints([row[4]],1,0,3):return false
		if not ints([row[5]],1,-season.k,season.k) or not ints(row.slice(6),2):return false
		if row[6]!=rating or rating<season.floor_rating:return false
		rating-=row[5]
		used[row[0]]=true
	return rating>=season.floor_rating
