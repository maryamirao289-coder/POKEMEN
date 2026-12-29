extends RefCounted
# These are client-side proposals. Only the four confirmed move IDs are
# submitted to the server, through the normal roster checks.
const TITLES=["定位推荐","先制抢攻","异常控场","印记连携"]
const STATUS={"眠":"睡眠","毒":"中毒","灼":"灼伤","麻":"麻痹","弱":"虚弱","破":"破防","缓":"迟缓"}

# Curated practice teams use ordinary portable squad codes. Load them with
# the same checks used for pasted teams. No save slots or match rules change.
static func lessons(db):
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/league_lessons.json"))
	if not data is Array or data.size()!=3:return []
	var rules=preload("res://systems/league_rules.gd").new(db,false)
	rules.size=db.rules.max_party
	var titles=[]
	for row in data:
		if not row is Dictionary:return []
		for key in ["name","code","opener","combo","caution"]:
			if not row.get(key) is String or not row[key].strip_edges():return []
		if row.name in titles or row.name.length()>8:return []
		titles.append(row.name)
		var team=rules.from_code(row.code)
		if not team or rules.team_code(team)!=row.code:return []
		row.team=team
	return data

# Rank equal-priority opening attacks before type matchups are known. Use
# the equipped fighter (including training) and the selected arena's weather.
static func opening(db,u,m):
	var family=db.d.spirits[u.id]
	var value=float(m.power*m.accuracy)*(db.stat(u,1 if m.kind=="物" else 3)+db.math.ratio_offset)
	if m.element in [family.primary,family.secondary]:value*=db.rules.stab/100.0
	if m.effect=="迎":value*=db.tech.opening_power/100.0
	if m.effect=="拦":value*=db.tech.intercept/100.0
	return value*db.climate_factor(u,m.element)

static func attack_types(db,moves):
	var result=[]
	for id in moves:
		var m=db.d.skills[id]
		if m.power and m.element!="无" and m.element not in result:result.append(m.element)
	return result

# Keep the original high-power and zero-energy slots wherever possible.
# Try the tactical slot first, without losing a second attacking type.
static func insert_move(rules,base,skill,keep=-1):
	if skill.id in base.moves:return base
	var types=attack_types(rules.db,base.moves)
	for slot in [2,3,1,0]:
		if base.moves[slot]==keep:continue
		var next=base.duplicate(true)
		next.moves[slot]=skill.id
		if not rules.legal(next):continue
		var after=attack_types(rules.db,next.moves)
		if types.all(func(element):return element in after):return next
	return null

static func proposal(base,tip,highlight=[]):
	return {"moves":base.moves.duplicate() if base else [],"tip":tip,"highlight":highlight}

static func plans(rules,entry):
	var db=rules.db
	var base=entry.duplicate(true)
	rules.suggest(base)
	var u=rules.fighter(base,1)
	var actions=rules.moves(u.id).map(func(mid):return db.d.skills[mid])
	var role=db.d.spirits[u.id].role
	var result=[proposal(base,"按「"+role+"」定位选招，兼顾回能、主攻与属性覆盖。")]
	var priority=[]
	var control=[]
	var marks=[]
	for m in actions:
		if m.cost>u.energy:continue
		if m.priority>0 and m.power:priority.append(m)
		if m.effect in STATUS and m.chance:control.append(m)
		if m.effect in ["印","织"]:marks.append(m)
	priority.sort_custom(func(a,b):return opening(db,u,a)>opening(db,u,b))
	control.sort_custom(func(a,b):
		var chance=a.accuracy*a.chance-b.accuracy*b.chance
		return chance>0 if chance else opening(db,u,a)>opening(db,u,b))
	var fast=proposal(null,"这位伙伴没有开局就能用的先制攻击。")
	for m in priority:
		var quick=insert_move(rules,base,m)
		if quick:
			fast=proposal(quick,"%s  ·  先制 +%d，开局可用。适合抢在对手前收尾。"%[m.name,m.priority],[m.id])
			break
	result.append(fast)
	var status=proposal(null,"没有开局可用的异常招式。")
	for m in control:
		var option=insert_move(rules,base,m)
		if option:
			status=proposal(option,"%s  ·  命中 %d%%，命中后有 %d%% 概率造成%s。"%[m.name,m.accuracy,m.chance,STATUS[m.effect]],[m.id])
			break
	result.append(status)
	var combo=proposal(null,"需要印记和另一属性的攻击，且两回合内能接上。")
	marks.sort_custom(func(a,b):return opening(db,u,a)>opening(db,u,b))
	for mark in marks:
		var tagged=insert_move(rules,base,mark)
		if not tagged:continue
		var left=u.energy-mark.cost
		var limit=mini(db.rules.energy_max,left+db.d.cadence[0].energy)
		var follow=actions.filter(func(m):return m.power and m.element not in [mark.element,"无"] and m.cost<=limit)
		follow.sort_custom(func(a,b):
			var bonus=int(a.effect in ["合","引","洄","织"])-int(b.effect in ["合","引","洄","织"])
			if bonus:return bonus>0
			if a.cost!=b.cost:return a.cost<b.cost
			return opening(db,u,a)>opening(db,u,b))
		for m in follow:
			var pair=insert_move(rules,tagged,m,mark.id)
			if not pair:continue
			var bell="K 蓄音后用" if m.cost>left else "接"
			var text="%s命中后，%s%s触发异属性印记，增伤 %d%%。"%[mark.name,bell,m.name,db.tech.mark_power-100]
			combo=proposal(pair,text,[mark.id,m.id])
			break
		if combo.moves:break
	result.append(combo)
	return result
