extends "res://tests/harness.gd"
# Generate independent expectations for the optional offline calculator test.
func go():
	seed(845)
	boot()
	key(KEY_ENTER)
	clear_text()
	var args=OS.get_cmdline_user_args()
	var data={"capture":[],"weather":[],"affinity":[],"codes":[],"training":[],"pools":[]}
	var rules=preload("res://systems/league_rules.gd").new(g.db)
	for s in g.db.d.spirits:data.pools.append(rules.moves(s.id))
	for form in g.db.dex.size():
		var member=rules.create_team(0)[0]
		member.form=form+1
		member.style=form%g.db.d.styles.size()
		member.gear=g.db.gear.keys()[form%g.db.gear.size()]
		var u=rules.fighter(member,1)
		var sheet=[]
		for index in 6:sheet.append(g.db.stat(u,index))
		data.training.append([member.form,member.gear,member.style,sheet])
	for size in rules.sizes:
		rules.size=size
		for group in g.db.d.lineups:data.codes.append(rules.team_code(rules.create_team(group.id)))
	g.units.append(g.db.create(620,20,g.next_uid))
	g.next_uid+=1
	for family in [2,131,273,277,336,337,352,363,388,399,403,408,409,416,436,456,457,464,465,515,556,557,564,571,589,610,620]:
		g.encounter(family,23)
		var target=g.db.number(g.enemy)
		var limit=g.db.stat(g.enemy,0)
		for mode in 96:
			var active=mode%2==0
			var fresh=mode%3==0
			if fresh:g.records.bonded.erase(target)
			else:g.records.bonded[target]=true
			g.realm.minutes=g.db.field.rest_am if mode%5<2 else g.db.field.rest_pm
			g.enemy.sky=g.db.d.climates[mode%g.db.d.climates.size()].condition
			g.enemy.state="毒" if active else ""
			g.enemy.mark="火" if mode%5==4 else ""
			g.lead().id=[0,273,277,336,620][mode%5]
			g.lead().lv=5 if mode%3 else 50
			g.units[1].id=family if mode%4 else 1
			g.enemy.energy=mode%(g.db.rules.energy_max+1)
			var affinities=g.db.types(g.enemy.id).split("/")
			var water="水" in affinities
			var charged=g.enemy.energy==g.db.rules.energy_max
			var shared=false
			for element in g.db.types(g.lead().id).split("/"):
				if element in g.db.types(g.enemy.id).split("/"):shared=true
			g.turn=mode%7+1
			g.enemy.hp=[1,limit,g.db.tech.low_hp*limit/100,randi_range(1,limit)][mode%4]
			var values=[]
			for id in g.db.balls:values.append(g.Combat.chance(g,id))
			var lead_type=g.db.types(g.lead().id)
			var second_type=g.db.types(g.units[1].id)
			var twin=affinities.size()==2 and ((affinities[0] in lead_type and affinities[1] in second_type) or (affinities[0] in second_type and affinities[1] in lead_type))
			var faster=g.db.stat(g.enemy,5)>g.db.stat(g.lead(),5)
			data.capture.append([g.enemy.hp,limit,g.turn,g.enemy.sky,g.realm.night(),active,fresh,g.db.rare(family) or family in g.db.watchers,water,charged,shared,"草" in affinities,"影" in affinities,"火" in affinities or "岩" in affinities,g.db.evolved(g.enemy),"冰" in affinities or "星" in affinities,g.enemy.mark!="",faster,twin,values])
	for zone in g.db.d.zones.size():
		g.realm.room=0
		g.zone=zone
		for day in [1,5,16]:
			g.realm.day=day
			for minute in range(0,1440,g.db.field.forecast_minutes):
				g.realm.minutes=minute
				for bait in [0,1]:
					g.work.lure_until=g.records.steps+bait
					data.weather.append([zone,day,minute,g.realm.weather(zone),bait,g.World.rate(g,zone)])
	for species in g.db.d.spirits:
		for attr in "草火水雷岩风冰毒钢光影星":
			data.affinity.append([species.id,attr,g.db.factor(attr,{"id":species.id})])
	if args:
		var out=FileAccess.open(args[0].path_join("expected.json"),FileAccess.WRITE)
		assert(out)
		out.store_string(JSON.stringify(data))
		out.close()
	print("PASS ALMANAC ",data.capture.size()," capture, ",data.weather.size()," weather, ",data.affinity.size()," factors")
	g.free()
	quit()
