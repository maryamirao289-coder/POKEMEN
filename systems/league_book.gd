extends RefCounted
# Separate from adventure saves and title checkpoints. Failed writes never
# replace the last valid profile, and practice can still be played read-only.
const FILENAME="league21.json"
const SCHEMA=2
const MAX_BYTES=65536
const TYPES=["练习","同机","局域","杯赛","公网","排位"]
var rules
var path
var rows=[]
var stats=[]
var recent=[]
var tapes=[]
var match_ids=[]
var medals=[]
var streak=0
var best=0
var locked=false
var backup=false
var notice=""
var saved_digest=""

func _init(settings,filename,legacy_file=""):
	rules=settings
	path=filename
	for i in rules.cfg.slots:rows.append([])
	for i in TYPES.size():stats.append([0,0,0])
	medals.resize(rules.db.d.cups.size())
	medals.fill(0)
	if not path:return
	saved_digest=digest()
	var found=false
	var source=path
	if legacy_file and not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"):source=legacy_file
	for ext in ["",".bak"]:
		if not FileAccess.file_exists(source+ext):continue
		found=true
		var file=FileAccess.open(source+ext,FileAccess.READ)
		if not file or file.get_length()>MAX_BYTES:continue
		var json=JSON.new()
		var content=json.data if json.parse(file.get_as_text())==OK else null
		file.close()
		if content is Dictionary and typeof(content.get("version")) in [TYPE_INT,TYPE_FLOAT] and content.version>SCHEMA:
			locked=true
			notice="竞技场资料由较新版本创建，本次不写入"
			return
		if not load_book(content):continue
		backup=ext!=""
		if backup:notice="已恢复竞技场备份"
		return
	if found:
		locked=true
		notice="竞技场记录无法读取，本次不写入"

func int_array(values,n,minimum=0):
	if not values is Array or values.size()!=n:return false
	for i in n:
		var v=values[i]
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or v<minimum or v>999999999 or v!=int(v):return false
		values[i]=int(v)
	return true

func load_book(d):
	if not d is Dictionary or (d.get("version")!=1 and d.get("version")!=SCHEMA):return false
	if not d.get("teams") is Array or d.teams.size()!=rows.size():return false
	if not d.get("stats") is Array or d.stats.size()!=(4 if d.version==1 else TYPES.size()) or not int_array(d.get("medals"),3 if d.version==1 else medals.size()):return false
	if not d.get("recent") is Array or d.recent.size()>rules.cfg.history or not int_array(d.get("streak"),2):return false
	for record in d.recent:
		if record is Array and record.size()==6:record.append(0)
		if not int_array(record,7) or record[6] not in [0,1] or record[0]>=TYPES.size() or record[1]>2 or record[2] not in rules.sizes or record[3]>=rules.CLASSES.size():return false
	for record in d.stats:
		if not int_array(record,3):return false
	var teams=[]
	for packed in d.teams:
		if not packed is Array:return false
		if not packed:teams.append([]);continue
		if not int_array(packed,packed.size(),-1):return false
		var team=rules.unpack_team(packed,false,d.version==1)
		if not team:return false
		teams.append(team)
	rows=teams
	medals=d.medals
	while medals.size()<rules.db.d.cups.size():medals.append(0)
	stats=d.stats
	while stats.size()<TYPES.size():stats.append([0,0,0])
	recent=d.recent
	tapes=[]
	var ids=d.get("match_ids",[])
	match_ids=[]
	if ids is Array:
		for id in ids:
			if id is String and id.length()==24 and id.is_valid_hex_number(false) and match_ids.size()<rules.cfg.history:match_ids.append(id)
	var saved=d.get("tapes",[])
	for i in recent.size():
		var tape=saved[i] if saved is Array and i<saved.size() else []
		# A changed balance table should only invalidate the old playback,
		# never the team builder or the user's record.
		if not tape is Array or tape.size()!=5 or not int_array(tape[0],2) or tape[0][0]!=rules.config_id:tape=[]
		tapes.append(tape)
	streak=d.streak[0]
	best=d.streak[1]
	return true

func digest():
	return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""

func store_book():
	if locked:return false
	if not path:return true
	if digest()!=saved_digest:
		locked=true
		notice="其他窗口已修改竞技场资料，请从标题重新进入"
		return false
	var data={"teams":rows.map(func(team):return rules.pack_team(team)),"version":SCHEMA,"stats":stats,"recent":recent,"tapes":tapes,"match_ids":match_ids,"medals":medals,"streak":[streak,best]}
	var bytes=JSON.stringify(data)
	var oldest=tapes.size()-1
	while bytes.to_utf8_buffer().size()>MAX_BYTES and oldest>=0:
		tapes[oldest]=[]
		oldest-=1
		bytes=JSON.stringify(data)
	if bytes.to_utf8_buffer().size()>MAX_BYTES:return false
	var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file:return false
	file.store_string(bytes)
	file.flush()
	file.close()
	if FileAccess.get_file_as_string(path+".tmp")!=bytes:return false
	var main=ProjectSettings.globalize_path(path)
	if not backup and FileAccess.file_exists(main):
		if DirAccess.rename_absolute(main,main+".bak")!=OK:return false
	if DirAccess.rename_absolute(main+".tmp",main)!=OK:
		if not backup and FileAccess.file_exists(main+".bak"):DirAccess.rename_absolute(main+".bak",main)
		return false
	backup=false
	saved_digest=digest()
	notice=""
	return true

func edit(index,team):
	if index<0 or index>=rows.size() or (team and not rules.valid_team(team)):return false
	var before=rows[index]
	rows[index]=team.duplicate(true)
	if store_book():return true
	rows[index]=before
	return false

func record(kind,result,score,cup=-1,tape=[],match_id=""):
	if match_id:
		if match_id in match_ids:return
		match_ids.push_front(match_id)
		if match_ids.size()>rules.cfg.history:match_ids.pop_back()
	stats[kind][result]+=1
	recent.push_front([kind,result,rules.size,rules.format,score[0],score[1],int(rules.preview)])
	tapes.push_front(tape.duplicate(true))
	if recent.size()>rules.cfg.history:
		recent.pop_back()
		tapes.pop_back()
	if kind in [0,3]:
		streak=streak+1 if result==0 else 0
		best=maxi(streak,best)
	if cup>=0:medals[cup]+=1
	if not store_book() and not locked:notice="战绩写入失败，仅本次保留"
