extends "res://tests/harness.gd"
# Generate independent expectations for the optional offline calculator test.
func go():
	seed(845)
	boot()
	key(KEY_ENTER)
	clear_text()
	var args=OS.get_cmdline_user_args()
	var data={"capture":[],"weather":[],"affinity":[]}
	for family in [2,131,273,277,336]:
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
			g.lead().id=[0,273,277,336][mode%4]
			g.enemy.energy=mode%(g.db.rules.energy_max+1)
			var water="水" in g.db.types(g.enemy.id).split("/")
			var charged=g.enemy.energy==g.db.rules.energy_max
			var shared=false
			for element in g.db.types(g.lead().id).split("/"):
				if element in g.db.types(g.enemy.id).split("/"):shared=true
			g.turn=mode%7+1
			g.enemy.hp=[1,limit,g.db.tech.low_hp*limit/100,randi_range(1,limit)][mode%4]
			var values=[]
			for id in g.db.balls:values.append(g.Combat.chance(g,id))
			data.capture.append([g.enemy.hp,limit,g.turn,g.enemy.sky,g.realm.night(),active,fresh,g.db.rare(family),water,charged,shared,values])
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
