extends RefCounted
# New adventure rules have a separate namespace. Never scan or modify
# autosaves, checkpoints or manual slots from previous editions.
const VERSION=11
const CURRENT_NAME="windbell21.json"
const UNIT_FIELDS=["id","uid","lv","xp","iv","gear","moves","books","hp","favorite"]

static func pack_units(units):
	var packed=[]
	for unit in units:
		var item={}
		for key in UNIT_FIELDS:
			if unit.has(key):item[key]=unit[key]
		packed.append(item)
	return packed

static func snapshot(g):
	var data={
		"version":VERSION,"bells":g.story.bells,"scores":g.story.scores,"chests":g.story.chests,"finished":g.story.finished,
		"units":pack_units(g.units),"coins":g.coins,"bag":g.Inventory.totals(g),"active":g.active,"next_uid":g.next_uid,
		"claimed":g.claimed,"zone":g.zone,"badges":g.badges,"pos":[g.pos.x,g.pos.y],
		"monsoon":g.monsoon.serialize(),"tower":g.tower.serialize(),"exhibits":g.museum.stages.duplicate(),"sand":g.sand.serialize(),"tour":g.tour.serialize(),
		"river":g.river.serialize(),"rail":g.rail.serialize(),"post":g.post.serialize(),"work":g.work.serialize(),
		"records":g.records.serialize(g),"saved_at":int(Time.get_unix_time_from_system())
	}
	data.realm={"trails":g.guide.stages,"track":g.guide.tracked,"sea":g.sea.flags,"harbor":g.port.flags,"survey":g.port.survey,"quiet":g.story.quiet}
	for k in ["room","day","minutes","delivered","defeated","muted"]:data.realm[k]=g.realm.get(k)
	data.realm.minutes=int(data.realm.minutes)
	return data

# A load restores live combat fields for display. Do not persist those
# transient values when copying a manual slot into the current autosave.
static func publish_loaded(g,a):
	var data=a.duplicate()
	data.units=pack_units(a.units)
	data.erase("checkpoint_time")
	return write(g,g.path,data)

# Cache only the small menu card for a validated file. Always compare the
# contents, including edits within one second. Loading still validates anew.
static func remember(g,file,digest,a):
	var card={
		"checkpoint_time":a.get("checkpoint_time",0),"saved_at":a.get("saved_at",0),
		"realm":{"room":a.realm.room,"day":a.realm.day,"minutes":a.realm.minutes},
		"lead":a.units[a.active].duplicate(true),"count":a.units.size(),
		"zone":a.zone,"coins":a.coins,"badges":a.badges
	}
	g.save_cards[file]=[digest,card]
	return card

static func card(g,path):
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		var file=ProjectSettings.globalize_path(path+suffix)
		if not FileAccess.file_exists(file):continue
		var text=FileAccess.get_file_as_string(file)
		var digest=text.sha256_text()
		var known=g.save_cards.get(file)
		if known and known[0]==digest:return [known[1],suffix]
		var a=validate(g,parse_text(text))
		if a!=null:return [remember(g,file,digest,a),suffix]
	return [null,""]

# Keep a bounded set of pre-switch snapshots, independent from the single
# rolling .bak. Ordinary walking and quick saves never rotate these copies.
static func checkpoints(g):
	var paths=[]
	for i in g.db.d.navigation[0].slots:
		paths.append(g.path+".checkpoint"+str(i+1))
	return paths

static func history_pages(g):
	var rows=[]
	for path in checkpoints(g):
		var data=card(g,path)[0]
		rows.append({"path":path,"stamp":data.get("checkpoint_time",0) if data else -1})
	rows.sort_custom(func(a,b):return a.stamp>b.stamp)
	return rows

static func checkpoint(g):
	if g.units.is_empty():return true
	var records=history_pages(g)
	if records.is_empty():return false
	var data=snapshot(g)
	data.checkpoint_time=maxi(roundi(Time.get_unix_time_from_system()*1000.0),records.front().stamp+1)
	return write(g,records.back().path,data)

static func start_new(g,id):
	# Reset in memory only after archiving the party. If an incompatible
	# file, disk failure or interrupted write prevents publication, return
	# to the original title and leave the party playable.
	var before=snapshot(g).duplicate(true) if g.units else null
	if not checkpoint(g):
		g.ui.title(g)
		g.note="无法保留原进度。检查磁盘后再重试。"
		return false
	g.ui.reset(g)
	g.Progress.sync_command(g,true)
	g.units.append(g.db.create(id,g.db.training.starter,g.next_uid))
	g.db.recruit(g.units[0])
	g.next_uid+=1
	if not save_game(g):
		if before:
			for u in before.units:
				u.enrolled=true
				u.species=g.db.number(u)
				g.db.reset(u)
			restore(g,before)
		else:g.ui.reset(g)
		g.ui.title(g)
		g.note="自动档写入失败，原进度未替换。"
		return false
	g.mode="map"
	g.delay=0.19
	g.msg("南侧草丛可收服伙伴。I 图鉴   K 配招   G 地图   V 追踪")
	g.story.intro(g)
	return true

static func save_game(g):
	if g.units.is_empty():return false
	var success=write(g,g.path,snapshot(g))
	g.save_error=not success
	if success:g.save_notice=1.25
	return success

# The last validated primary becomes the backup. Never rotate a truncated
# file over the good backup. Only publish a flushed, byte-verified write.
static func write(g,path,data):
	var file=ProjectSettings.globalize_path(path)
	var original=FileAccess.get_file_as_string(file) if FileAccess.file_exists(file) else ""
	var encoded=JSON.stringify(data)
	if not encoded or not data.get("units") is Array or data.units.is_empty():return false
	if original==encoded and g.trusted.get(file)==original:return true
	if original and g.trusted.get(file)!=original:
		var current=parse_text(original)
		if current is Dictionary and current.get("version",VERSION)!=VERSION:return false
		if validate(g,current)!=null:g.trusted[file]=original
	var box={}
	var verified=validate(g,parse_text(encoded),box)
	if verified==null:return false
	var tmp=file+".tmp"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_string(encoded)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if not ok or FileAccess.get_file_as_string(tmp)!=encoded:return false
	if original and original==g.trusted.get(file):
		if DirAccess.copy_absolute(file,file+".bak.tmp")!=OK:return false
		if DirAccess.rename_absolute(file+".bak.tmp",file+".bak")!=OK:return false
	if DirAccess.rename_absolute(tmp,file)!=OK:return false
	g.trusted[file]=encoded
	g.saved_box=box
	if path!=g.path:remember(g,file,encoded.sha256_text(),verified)
	return true

static func unique_range(list,low,high):
	if not list is Array or list.size()>high-low+1:return false
	var indices={}
	for v in list:
		if not v is int or v<low or v>high or indices.has(v):return false
		indices[v]=true
	return true

static func records_ok(g,data):
	if not data is Dictionary:return false
	for k in ["seconds","battles","wins","catches","steps","fishing"]:
		if not data.get(k,0) is int or data.get(k,0)<0:return false
	for k in ["seen","bonded"]:
		if not unique_range(data.get(k,[]),1,g.db.dex.size()):return false
	if not unique_range(data.get("visited",[]),1-g.port.NAMES.size(),g.db.d.zones.size()-1):return false
	for k in ["tracker","pin"]:
		if not data.get(k,-1) is int or data.get(k,-1)<-1:return false
	if data.get("tracker",-1)>=g.db.d.omens.size() or data.get("pin",-1)>=g.db.dex.size():return false
	var nest=data.get("nest",-1)
	var start=data.get("nest_start",0)
	if not nest is int or nest< -1 or nest>=g.db.d.spirits.size():return false
	if not start is int or start<0 or start>data.get("steps",0):return false
	if nest>=0 and (not g.db.d.spirits[nest].evolve or g.db.form_start[nest]+1 not in data.get("bonded",[])):return false
	return true

static func normalize(v):
	if typeof(v)==TYPE_FLOAT and is_finite(v) and v==floor(v):return int(v)
	if v is Array:
		for i in v.size():v[i]=normalize(v[i])
	if v is Dictionary:
		for i in v:v[i]=normalize(v[i])
	return v
static func parse(path):
	if not FileAccess.file_exists(path):return null
	return parse_text(FileAccess.get_file_as_string(path))

static func parse_text(text):
	var j=JSON.new()
	if j.parse(text)!=OK:return null
	return normalize(j.data)
static func ints(arr,n,high):
	if not arr is Array or arr.size()!=n:return false
	for i in arr:
		if not i is int or i<0 or i>high:return false
	return true
static func postal_ok(g,a,info):
	var p=a.get("post")
	var w=a.get("work")
	var n=g.db.d.isles.size()
	if not p is Dictionary or not w is Dictionary:return false
	if not p.get("delivered") is bool or not p.get("met") is bool:return false
	if not p.get("stamps") is int or p.stamps<0 or p.stamps>n:return false
	if (p.delivered and p.stamps<n) or (p.met and p.stamps==n):return false
	if not p.get("orders") is int or p.orders<0 or p.orders>n*info.day:return false
	if not unique_range(p.get("letters"),0,n-1) or not ints(p.get("ordered"),n,info.day):return false
	# Every station accepts at most one parcel per day, including after a reload.
	var min_orders=0
	var max_orders=0
	for paid in p.ordered:
		if paid>0:min_orders+=1
		max_orders+=paid
	if p.orders<min_orders or p.orders>max_orders:return false
	if not ints(p.get("jobs"),n,2) or not ints(p.get("marks"),n,7):return false
	if not p.get("lenses") is Array or p.lenses.size()!=n:return false
	for i in n:
		var island=g.db.d.isles[i]
		var limit=(1<<island.goal)-1 if island.condition=="寻鸭" else island.goal
		if island.condition in ["结缘","送物"]:limit=0
		if p.marks[i]>limit or (p.marks[i]>0 and not p.jobs[i]):return false
		if p.jobs[i]==2 and p.marks[i]!=limit:return false
		if island.condition=="夜晚" and p.marks[i] and p.stamps<=i:return false
		var angle=p.lenses[i]
		if not angle is String or angle.length()!=g.db.d.lenses[i].roster.length():return false
		for value in angle:
			if value not in "0123":return false
	var steps=a.get("records",{}).get("steps",0)
	var duration=0
	for item in g.db.d.items:
		if item.effect=="引灵":duration=maxi(duration,item.value)
	if not ints(w.get("ready"),g.db.sources.size()*g.work.BEDS.length(),steps+g.db.mail.renew_steps):return false
	if not unique_range(w.get("made"),0,g.db.d.recipes.size()-1):return false
	var plan=w.get("plan")
	var qty=w.get("batches")
	if not plan is int or plan< -1 or plan>=g.db.d.recipes.size():return false
	if not qty is int or qty<0 or qty>g.db.economy.purchase_limit or (plan<0)!=(qty==0):return false
	if not w.get("lure") is int or w.lure<0 or w.lure>steps+duration:return false
	if not w.get("harvested") is int or w.harvested<0:return false
	if w.harvested<w.ready.size()-w.ready.count(0):return false
	if a.zone>=g.db.mail.origin and a.zone<g.db.rail.origin:
		var i=a.zone-g.db.mail.origin
		if p.stamps<i or a.badges<g.db.d.zones[a.zone].badges:return false
		if g.db.d.isles[i].home and not info.get("sea",0)&g.db.d.survey[0].flag:return false
	return true

static func read(g,file):
	return validate(g,parse(file))

# Both earlier releases used v11. Only expand the complete old layout.
# A truncated current file must fall through to recovery, never conjure data.
static func expand_south(g,a):
	if a.has("monsoon"):return true
	if not a.get("work") is Dictionary:return false
	var held=a.get("bag")
	var beds=a.work.get("ready")
	var seals=a.get("exhibits")
	if not held is Array or held.size()!=184 or not beds is Array or beds.size()!=90 or not seals is Array or seals.size()!=30:return false
	var state=preload("res://systems/monsoon_state.gd").new()
	state.setup(g.db)
	a.monsoon=state.serialize()
	while held.size()<g.db.d.items.size():held.append(0)
	while beds.size()<g.db.sources.size()*g.work.BEDS.length():beds.append(0)
	while seals.size()<g.db.d.exhibits.size():seals.append(0)
	return true

static func validate(g,a,box=null):
	if not a is Dictionary or a.get("version")!=VERSION:return null
	if not expand_south(g,a):return null
	if not a.get("saved_at",0) is int or a.get("saved_at",0)<0:return null
	if not a.get("checkpoint_time",0) is int or a.get("checkpoint_time",0)<0 or a.get("checkpoint_time",0)>32503680000000:return null
	if not a.get("units") is Array or a.units.is_empty():return null
	for k in ["active","zone","coins","next_uid","badges"]:
		if not a.get(k) is int or a[k]<0:return null
	if a.zone>=g.db.d.zones.size() or a.badges>2 or a.active>=mini(g.db.rules.max_party,a.units.size()):return null
	if not ints(a.get("bag"),g.db.d.items.size(),99999999) or not ints(a.get("pos"),2,30) or not a.get("claimed") is Array:return null
	var seen={}
	for u in a.units:
		if not u is Dictionary or not u.get("favorite",false) is bool:return null
		for k in ["id","lv","xp","gear","hp","uid"]:
			if not u.get(k) is int:return null
		if u.uid<1 or u.uid>=a.next_uid or seen.has(u.uid) or u.id<0 or u.id>=g.db.d.spirits.size() or u.lv<1 or u.lv>g.db.d.growth.size() or (u.gear!=-1 and u.gear not in g.db.gear) or u.hp<0 or u.xp<0:return null
		seen[u.uid]=1
		# Only the writer passes a fresh box. Compare the complete round-tripped
		# row with the last successful write, after checking global UID bounds.
		# The party, all disk reads and any changed row are always rebuilt.
		if box!=null and seen.size()>g.db.rules.max_party:
			if g.saved_box.get(u.uid)==u:
				box[u.uid]=u
				continue
			box[u.uid]=u.duplicate(true)
		if not ints(u.get("iv"),6,g.db.stats.iv_cap) or not ints(u.get("moves"),4,g.db.d.skills.size()-1):return null
		# Check at the file's natural level, not the badges of the currently
		# active slot. No runtime, override or league fields are trusted.
		for key in u.keys():
			if key not in UNIT_FIELDS:u.erase(key)
		u.enrolled=true
		u.limit_override=g.db.d.growth.size()
		if not u.get("books",[]) is Array:return null
		for mid in u.get("books",[]):
			if not mid is int or not g.db.book_ok(u,mid) or u.books.count(mid)>1:return null
		u.species=g.db.number(u)
		g.db.reset(u)
		var valid=true
		var free=false
		var known=g.db.known(u)
		for mid in u.moves:
			if mid not in known or u.moves.count(mid)>1:valid=false
			elif not g.db.d.skills[mid].cost and g.db.d.skills[mid].power>0:free=true
		if not valid or not free:u.moves=known.slice(0,4)
		u.hp=mini(u.hp,g.db.stat(u,0))
		u.xp=mini(u.xp,maxi(0,g.db.needed(u)-1))
		u.erase("limit_override")
	if not a.units[a.active].hp or not records_ok(g,a.get("records")):return null
	if not preload("res://systems/formations.gd").valid(g,a.get("records",{}).get("formations",[]),seen):return null
	var info=a.get("realm")
	if not info is Dictionary:return null
	for k in ["room","day","minutes","delivered"]:
		if not info.get(k) is int:return null
	if not info.get("harbor",0) is int or info.get("harbor",0)<0 or info.get("harbor",0)>511:return null
	if not info.get("quiet",false) is bool:return null
	var trail=info.get("trails")
	if not ints(trail,g.db.d.trails.size(),3) or not info.get("track",0) is int or info.get("track",0) not in range(g.guide.count(g)):return null
	if not info.get("sea",0) is int or info.get("sea",0)<0 or info.get("sea",0)>127:return null
	if not info.get("survey",0) is int or info.get("survey",0)<0 or info.get("survey",0)>1023:return null
	var room=info.get("room",0)
	if room<0 or room>=g.db.d.harbor.size():return null
	if room and a.zone!=(room if room>=g.db.mail.origin else 0):return null
	if info.get("minutes",480)<0 or info.get("minutes",480)>=1440 or info.get("day",1)<1 or info.get("day",1)>2147483647:return null
	if info.get("delivered",0) not in [0,1,2,3] or not info.get("muted",false) is bool:return null
	if not a.get("finished",false) is bool:return null
	for id in a.claimed:
		if not id is int or id<0 or id>=g.db.d.quests.size() or a.claimed.count(id)>1:return null
	var stamps=info.get("defeated")
	if not stamps is Array or stamps.size()>g.realm.TRAINERS.size():return null
	for id in stamps:
		if not id is int or id not in g.realm.TRAINERS or stamps.count(id)>1:return null
	if not g.tower.valid(g.db,a):return null
	if not postal_ok(g,a,info) or not g.rail.valid(g.db,a) or not g.river.valid(g.db,a) or not g.sand.valid(g.db,a) or not g.tour.valid(g.db,a) or not g.monsoon.valid(g.db,a) or not g.museum.valid(g.db,a):return null
	var old_room=g.realm.room
	g.realm.room=info.get("room",0)
	var z=g.zone
	g.zone=a.zone
	var loc=Vector2i(a.pos[0],a.pos[1])
	var bad=g.port.wall(g.realm.room,loc) if g.realm.room>=3 else g.blocked(loc)
	if not room and a.zone>=g.db.river.origin and a.zone<g.db.sand.origin and g.story.tile(a.zone,loc)==":":
		bad=not bool(a.river.opened&(1<<(a.zone-g.db.river.origin)))
	if g.realm.room==0 and a.zone==0:
		for i in 4:
			if g.port.at(i)==loc:bad=false
	g.zone=z
	g.realm.room=old_room
	if bad and a.zone>=2 and a.zone<g.db.mail.origin:a.pos=[14,13]
	elif bad:return null
	for key in ["bells","chests","scores"]:
		var upper=g.db.d.zones.size()-1 if key=="chests" else g.db.mail.origin-1
		if not unique_range(a.get(key,[]),2,upper):return null
	for chest in a.get("chests",[]):
		if chest>=g.db.river.origin and chest<g.db.sand.origin and not a.river.opened&(1<<(chest-g.db.river.origin)):return null
	return a
static func recover(g,path):
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		var candidate=read(g,path+suffix)
		if candidate!=null:return [candidate,suffix]
	return [null,""]

static func available(path):
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(path+suffix):return true
	return false

static func resume_game(g):
	var found=recover(g,g.path)
	if found[1]!="":g.recovery="已从备份恢复上次进度"
	if available(g.path) and found[0]==null:g.recovery="自动档不可用，请检查手动档"
	restore(g,found[0])
static func restore(g,a):
	if a is Dictionary and a.get("version")==VERSION:
		g.picker=""
		g.inspect_turn=false
		g.flee_confirm=false
		g.cast_pair=[]
		g.frames=[]
		g.events=[]
		g.enemy={}
		g.story.after=[]
		g.story.lines=[]
		g.story.start_fight=false
		g.steps=0
		g.moving=false
		g.timer=0
		g.delay=0
		g.realm.trainer=-1
		g.realm.pending=-1
		g.realm.round_index=0
		g.ui.cancel()
		g.omen=-1
		g.summon=-1
		g.guide.setup(g)
		g.guide.stages=a.get("realm",{}).get("trails",g.guide.stages)
		g.guide.tracked=a.get("realm",{}).get("track",0)
		g.guide.stop()
		g.guide.receipt=[]
		g.guide.left=0.0
		g.panels.pending=""
		g.ui.evolved=false
		g.ui.wait_release=true
		g.sea.flags=a.get("realm",{}).get("sea",0)
		for key in ["room","day","minutes","delivered","defeated","muted"]:
			if key=="muted" and g.ui.production:continue
			if a.get("realm",{}).has(key):g.realm.set(key,a.realm[key])
		g.story.bells=a.get("bells",[])
		g.story.scores=a.get("scores",g.story.bells.duplicate())
		g.story.chests=a.get("chests",[])
		g.story.finished=a.get("finished",false)
		for k in ["units","coins","active","next_uid","claimed","zone","badges"]:g.set(k,a[k])
		g.Inventory.restore(g,a.bag)
		g.pos=Vector2i(a.pos[0],a.pos[1])
		g.port.flags=a.get("realm",{}).get("harbor",0)
		g.port.survey=a.get("realm",{}).get("survey",0)
		g.story.quiet=a.get("realm",{}).get("quiet",false)
		g.port.settle(g)
		g.records=preload("res://systems/records.gd").new()
		g.records.restore(g,a.get("records",{}))
		g.tower.restore(a.get("tower",{}))
		g.rail.restore(a.get("rail",{}))
		g.sand.restore(g.db,a.get("sand",{}))
		g.tour.restore(g.db,a.get("tour",{}))
		g.monsoon.restore(g.db,a.get("monsoon",{}))
		g.river.restore(g,a.get("river",{}))
		g.museum.restore(g.db,a.get("exhibits",[]))
		g.post.setup(g.db)
		g.work.setup(g.db)
		if a.has("post"):g.post.restore(a.post)
		if a.has("work"):g.work.restore(a.work)
		g.Progress.sync_command(g,true)
		g.mode="map"
		g.msg("进度已恢复   ·   "+g.guide.place(g,g.guide.node(g))+"    V 任务    G 世界地图")
