extends RefCounted
# The only transferable roster data is a dex number, an equipment ID and
# four legal move IDs plus a training style. Stats, species and form are reconstructed locally.
var sizes=[]
var preview=false
const CLASSES=["均衡赛","原力赛","幼体赛"]
const FIELDS=["hp","atk","defense","magic","resist","speed"]
const MAX_SEED=999999999
const WIDTH=7
const OLD_WIDTH=6
var db
var cfg
var size=0
var series=1
var format=0
var stadium=0
var weather=0
var seed_pool=0
var pool=[]
var seed_rng=RandomNumberGenerator.new()
var moves_by_family={}
var starters={}
var presets={}
var config_id=0

func _init(catalog,check_version=true):
	db=catalog
	cfg=db.d.league[0].duplicate()
	size=cfg.pick_size
	sizes=[1,size,db.rules.max_party]
	seed_rng.randomize()
	# Check both build and rules data before either player chooses a squad.
	if check_version:config_id=posmod((str(ProjectSettings.get_setting("application/config/version"))+FileAccess.get_file_as_string("res://data/balance.json")).hash(),MAX_SEED)
	for s in db.d.spirits:
		if s.evolve:starters[s.id]=true

func new_seed():
	return seed_rng.randi_range(1,MAX_SEED)

# A preview battle registers the entire squad. Only the ordered selection
# enters the match. A saved squad or share code stays valid in either mode.
func registered():
	return db.rules.max_party if preview else size

func size_text():
	return "%d 选 %d"%[registered(),size] if preview else "%d 对 %d"%[size,size]

func config():
	return [size,series,format,stadium,weather,seed_pool,int(preview)]

func configure(values):
	if not values is Array or values.size()!=7 or not values.all(func(v):return v is int):return false
	if values[0] not in sizes or values[1] not in [1,cfg.best_of] or values[2] not in range(CLASSES.size()):return false
	if values[3] not in range(db.d.grounds.size()) or values[4]<0 or values[4]>db.d.climates.size() or values[5]<0 or values[5]>MAX_SEED:return false
	if values[6] not in [0,1] or values[6] and values[0]!=cfg.pick_size:return false
	preview=bool(values[6])
	size=values[0]
	series=values[1]
	format=values[2]
	stadium=values[3]
	weather=values[4]
	shuffle_pool(values[5])
	return true

func shuffle_pool(value):
	seed_pool=value
	pool=[]
	if not seed_pool:return
	var rng=RandomNumberGenerator.new()
	rng.seed=value
	var families=starters.keys() if format==2 else range(db.d.spirits.size())
	for index in mini(families.size(),cfg.draft_size):
		var slot=rng.randi_range(0,families.size()-1)
		pool.append(families.pop_at(slot))
	pool.sort()

func sky():
	return "" if weather==0 else db.d.climates[weather-1].condition

func arena():
	return db.d.grounds[stadium]

func allowed(form):
	if form<1 or form>db.dex.size():return false
	var f=db.dex[form-1]
	if format==2 and (f.advanced or f.family not in starters):return false
	return pool.is_empty() or f.family in pool

func moves(family):
	if not moves_by_family.has(family):
		var all_moves=db.known({"id":family,"lv":cfg.level})
		for mid in db.books:
			if mid not in all_moves and db.book_ok({"id":family},mid):all_moves.append(mid)
		moves_by_family[family]=all_moves
	return moves_by_family[family]

func legal(entry,restricted=true):
	if not entry is Dictionary or entry.size()!=4 or not entry.get("style") is int or entry.style<0 or entry.style>=db.d.styles.size() or not entry.get("form") is int or not entry.get("gear") is int or not entry.get("moves") is Array:return false
	if entry.form<1 or entry.form>db.dex.size() or restricted and not allowed(entry.form):return false
	if entry.gear!=-1 and not db.gear.has(entry.gear):return false
	if entry.moves.size()!=4:return false
	var family=db.dex[entry.form-1].family
	var free=false
	for mid in entry.moves:
		if not mid is int or mid not in moves(family) or entry.moves.count(mid)!=1:return false
		var m=db.d.skills[mid]
		if not m.cost and m.power:free=true
	return free

func valid_team(team,restricted=true,playing=false):
	var count=size if playing else registered()
	if not team is Array or team.size() not in sizes or (restricted and team.size()!=count):return false
	var seen={}
	for entry in team:
		if not legal(entry,restricted):return false
		var species=db.dex[entry.form-1].family
		if species in seen:return false
		seen[species]=true
	return true

func pack_team(team):
	var packed=[]
	for entry in team:packed.append_array([entry.form,entry.gear]+entry.moves+[entry.style])
	return packed

func unpack_team(packed,restricted=true,legacy=false):
	var width=OLD_WIDTH if legacy else WIDTH
	if not packed is Array or packed.size()%width or packed.size()/width not in sizes:return []
	var team=[]
	for i in range(0,packed.size(),width):
		team.append({"form":packed[i],"gear":packed[i+1],"moves":packed.slice(i+2,i+6),"style":0 if legacy else packed[i+6]})
	return team if valid_team(team,restricted) else []

func form_for(family):
	return db.form_start[family]+int(format!=2 and db.d.spirits[family].evolve>0)

func fighter(entry,uid):
	var f=db.dex[entry.form-1]
	var s=db.d.spirits[f.family]
	var u={"id":f.family,"species":entry.form,"uid":uid,"lv":cfg.level,"iv":[],"xp":0,"moves":entry.moves.duplicate(),"gear":entry.gear,"league_form":f.advanced}
	db.reset(u)
	u.iv.resize(6)
	u.iv.fill(cfg.iv)
	# Equal budget is applied before equipment. A legendary and an unevolved
	# partner both keep their natural strengths without an extra rarity bonus.
	if format!=1:
		var total=0
		var stats=db.stats
		var growth=db.d.growth[cfg.level-1]
		for field in FIELDS:total+=s[field]
		var sheet=[]
		for i in 6:
			var field=FIELDS[i]
			var value=float(s[field])*cfg.budget/total
			var bonus=db.d.items[u.gear].value if u.gear in db.gear and field in db.gear[u.gear] else 0
			if i==0:sheet.append(stats.hp_base+stats.evo_hp+roundi(value*stats.hp_pct/100.0)+growth.hp+cfg.iv)
			else:sheet.append(stats.stat_base+stats.evo_stat+roundi(value*stats.stat_pct/100.0)+growth.stat+cfg.iv+bonus)
		u.league_stats=sheet
	# Transfer a fixed budget, including in original-stat matches. Compute
	# both values before replacing the sheet used by Catalog.stat().
	u.style=entry.style
	if entry.style:
		var plan=db.d.styles[entry.style]
		var trained=[]
		for i in FIELDS.size():trained.append(db.stat(u,i))
		var gain=mini(trained[plan.minus]-1,plan.points)
		trained[plan.plus]+=gain
		trained[plan.minus]-=gain
		u.league_stats=trained
	u.hp=db.stat(u,0)
	u.energy=cfg.energy
	u.sky=sky()
	return u

func suggest(entry):
	var u=fighter(entry,1)
	u.books=moves(u.id)
	entry.moves=db.suggested(u)

func recommend(form):
	var key=Vector2i(form,format)
	if key not in presets:
		var f=db.dex[form-1]
		var s=db.d.spirits[f.family]
		var choice=db.potential[s.role]
		var gear=choice.phys_gear if s.atk>s.magic else choice.magic_gear if s.atk<s.magic else choice.equal_gear
		var entry={"form":form,"gear":gear,"moves":[],"style":0}
		suggest(entry)
		presets[key]=entry
	return presets[key].duplicate(true)

func create_team(index=-1):
	var choices=[]
	if index>=0:
		for id in db.d.lineups[index].roster.split("|"):
			if allowed(form_for(int(id))):choices.append(int(id))
	var families=pool.duplicate() if pool else (starters.keys() if format==2 else range(db.d.spirits.size()))
	while choices.size()<registered() and families:
		var id=families.pop_at(seed_rng.randi_range(0,families.size()-1))
		if id not in choices:choices.append(id)
	var team=[]
	for i in registered():team.append(recommend(form_for(choices[i])))
	return team

func enabled():
	return db.d.lineups.filter(func(row):
		var ids=row.roster.split("|")
		for i in registered():
			if not allowed(form_for(int(ids[i]))):return false
		return true)

# Attack coverage counts members, not moves. Evaluate attacks against
# one target type and incoming hits against the member's actual dual type.
func scouting(team,elements):
	var rows=[]
	for element in elements:
		var row={"element":element,"cover":0,"resist":0,"weak":0,"units":[]}
		for member in team:
			var family=db.dex[member.form-1].family
			var incoming=db.factor(element,{"id":family})
			var best=-1
			var outgoing=0.0
			for id in member.moves:
				var m=db.d.skills[id]
				if not m.power:continue
				var rate=db.affinity(m.element,element)
				if rate>outgoing or rate==outgoing and m.power>db.d.skills[best].power:
					best=id
					outgoing=rate
			row.cover+=int(outgoing>1.0)
			row.resist+=int(incoming<1.0)
			row.weak+=int(incoming>1.0)
			row.units.append({"incoming":incoming,"move":best,"outgoing":outgoing})
		rows.append(row)
	return rows

func team_code(team):
	return "SL%d:"%cfg.protocol+",".join(pack_team(team))

func from_code(code):
	var prefix="SL%d:"%cfg.protocol
	var legacy=code.begins_with("SL19:")
	if code.length()>360 or not (legacy or code.begins_with(prefix)):return []
	var packed=[]
	for token in code.substr(prefix.length()).split(","):
		if not token.is_valid_int() or token.length()>5 or token!=str(int(token)):return []
		packed.append(int(token))
	return unpack_team(packed,true,legacy)
