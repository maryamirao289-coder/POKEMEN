extends "res://tests/harness.gd"

# A fresh partner at full health in the first grass patch, ordinary damage
# rules, no bag. Compare using the first move and choosing tactically.
func go():
	var total=0
	boot()
	for i in 3:
		seed(7249)
		assert(g.Saves.start_new(g,g.starters[i]))
		clear_text()
		var id=g.lead().id
		var lv=g.lead().lv
		assert(id==g.starters[i])
		for smart in [false,true]:
			seed(7570)
			var won=0
			var actions=0
			var n=600
			for attempt in n:
				var player=g.db.create(id,lv,1)
				var row=g.db.roll(0)
				assert(not g.db.legendary(row.species))
				var enemy=g.db.create(row.species,randi_range(row.low,row.high),2)
				var weather=g.realm.weather_at(0,1+attempt/6,attempt%6*g.db.field.forecast_minutes)
				enemy.moves=g.db.suggested(enemy)
				player.sky=weather
				enemy.sky=weather
				for t in 25:
					var move=g.Combat.ai(g.db,player,enemy) if smart else player.moves[0]
					g.Combat.duel(g.db,player,enemy,move,g.Combat.ai(g.db,enemy,player))
					actions+=1
					if not enemy.hp or not player.hp:break
				assert(not enemy.hp or not player.hp)
				won+=int(player.hp>0)
			print(g.db.d.spirits[id].name," Lv.",lv," smart ",smart," won ",won,"/",n," turns %.2f"%(float(actions)/n))
			assert(won>=n*(0.75 if smart else 0.68))
			total+=n
	g.free()
	print("PASS FIRST STEPS ",total)
	quit()
