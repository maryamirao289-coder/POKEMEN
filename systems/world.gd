extends RefCounted

# Build a single static layer for rendering, path planning and the radar.
# Doors, opponents and moving residents are separate interactions.
static func build_grid(g,z):
	var rows=[]
	for y in g.realm.SIZE.y:
		var line=""
		for x in g.realm.SIZE.x:line+=cell(g,z,Vector2i(x,y))
		rows.append(line)
	return rows

static func cell(g,z,p):
	var road=g.realm.routes[z].has(p)
	if z>=2:
		if p in g.db.sites[z]:return "S"
		var tile=g.story.tile(z,p)
		if z>=g.db.river.origin and z<g.db.sand.origin:
			if tile in [":","B","O","F"] and not g.river.open(z-g.db.river.origin):return "~"
		if road:return "=" if tile in ["~","="] else "p"
		return tile
	var x=p.x
	var y=p.y
	if not z and x in [19,20,21]:return "=" if road or y==9 else "~"
	if road:return "p"
	if z==1:
		if p==Vector2i(g.db.river.entry_x,g.db.river.entry_y):return "F"
		if x>=12 and y<=8 and x<=27 and y>=3:
			if p==Vector2i(25,7):return "A"
			return "=" if x>=23 and x<=26 and y>=6 else "~"
		if x<2 or x>27 or y<3 or y>14 or p==Vector2i(21,12):return "#"
		if p==Vector2i(6,11):return "H"
		if Rect2i(3,5,5,4).has_point(p) or Rect2i(14,11,6,3).has_point(p):return "g"
		if y==9 or (x in [9,11] and y in [9,10,11]):return "p"
		return "."
	if p==Vector2i(12,8):return "H"
	if p==Vector2i(25,9):return "A"
	if y<=6 and y>=3 and (x in range(4,9) or x in range(12,17)):return "h"
	if x==5 and y in [11,12,13,14]:return "p"
	if Rect2i(3,11,6,4).has_point(p) or Rect2i(12,11,6,4).has_point(p) or Rect2i(23,4,5,3).has_point(p):return "g"
	if x<2 or x>27 or y<3 or y>14 or (x in [2,17,23,27] and y in [4,5,13,14]):return "#"
	if y==9 or (x in [6,14] and y in [7,8]):return "p"
	return "."

static func grass(g,p):return not g.realm.room and g.realm.ground(g.zone,p)=="g"
static func forest(g,p):return g.realm.ground(g.zone,p)=="#"
static func blocked(g,p):
	if g.realm.room>=3:return g.port.blocked(g.realm.room,p)
	if g.realm.room:return g.realm.interior_wall(p)
	if g.zone>=g.db.mail.origin:return g.realm.ground(g.zone,p) not in [".","p","=",":","g"]
	return g.realm.ground(g.zone,p) in ["#","~","H","N","L","B","A","h","S","R","F","E","P","J"] or g.realm.resident(g,g.zone,p)

static func walk(g,v):
	g.face=v
	g.delay=g.db.d.exploration[0].step_ms/1000.0
	var p=g.pos+v
	var world=g.realm
	if world.room>=3:
		if world.room>=g.db.mail.origin and world.room==g.zone and g.port.tile(world.room,p)=="X":
			g.post.travel(g,g.zone,"I" if world.room>=g.db.rail.origin else "D")
			return
		if world.room in [9,10] and p.y==14 and abs(p.x-14)<=1:
			g.port.go(g,3,6 if world.room==9 else 19,7)
			return
		if world.room==3 and v==Vector2i.UP and p.y==6 and p.x in [6,19]:
			g.port.go(g,9 if p.x==6 else 10,14,11)
			return
		if not g.blocked(p):
			g.pos=p
			g.Nursery.walk(g)
			g.moving=true
			g.port.cave_step(g)
		return
	if world.room:
		if p.y==14 and abs(p.x-15)<=1:
			world.exit_room(g)
			return
	elif g.zone==0 and p.y==6 and p.x in [6,14] and v==Vector2i.UP:
		world.enter(g,1 if p.x==6 else 2)
		return
	elif not Rect2i(Vector2i.ZERO,world.SIZE).has_point(p):
		var dest=world.neighbor(g.zone,v)
		if dest<0 or not world.routes[g.zone].has(g.pos):return
		var info=g.db.d.zones[dest]
		if info.badges>g.badges:
			g.msg(info.name+"  ·  通行需要 %d 枚徽章"%info.badges)
			return
		p-=v*world.SIZE
		if not world.routes[dest].has(p):return
		g.zone=dest
		g.steps=0
		g.pos=p
		g.Nursery.walk(g)
		g.moving=true
		g.msg("抵达 "+info.name+"   /   "+world.weather(dest))
		g.save_game()
		return
	if g.blocked(p):return
	var chance=rate(g,g.zone) if g.grass(p) and not g.story.quiet else 0
	g.pos=p
	g.Nursery.walk(g)
	g.moving=true
	if world.room:return
	if chance and randi_range(1,100)<=chance:
		var row=g.db.weighted(g.db.distribution(g,g.zone))
		g.encounter(row.species,randi_range(row.low,row.high))
static func rate(g,z):
	var cfg=g.db.d.exploration[0]
	var value=g.db.d.zones[z].rate+{"雨":cfg.rain,"雾":-cfg.fog}.get(g.realm.weather(z),0)
	if g.work.lure(g)>0:value=mini(g.db.mail.grass_cap,value+g.db.mail.lure_bonus)
	return clampi(value,0,100)

# A single resolution for the keyboard, action prompt and mouse clicks.
# Direct targets take precedence over bystanders within talking distance.
static func focus(g):
	var p=g.pos
	var w=g.realm
	var room=w.room
	var z=g.zone
	var u=g.ui
	var direct=u.targeted
	if room>=g.db.rail.origin:return g.museum.focus(g)
	if room>=g.db.mail.origin:return g.post.focus(g,true)
	if room>=3:
		var title=g.port.hint(g)
		return [title,"port"] if title else []
	if room:
		if p.y>=13 and abs(p.x-15)<=1:return ["返回风铃湾","exit"]
		if p.distance_to(Vector2i(8,9))<2.0:return ["交谈 · 旅商秋砚","guest"]
		if p.distance_to(Vector2i(21,10))<2:return ["幼体培育" if room==2 else "交谈 · 绘图员北辰","scribe"]
		if p.y<=9 and p.x>=10 and p.x<=19:return ["购买与出售" if room==1 else "查看委托","desk"]
		return []
	if z==0:
		if p.distance_to(g.port.ENTRY)<=1 and (not direct or u.target==g.port.ENTRY):return ["前往潮灯港","pier"]
		for i in 2:
			if p==Vector2i(6+8*i,7) and (not direct or u.target==p):return ["进入"+g.port.NAMES[i+1],"house",i+1]
		var best=-1
		var distance=1.45
		for i in 4:
			if direct and u.local!=i:continue
			var delta=g.port.at(i)-p
			if delta.length()<=distance:
				best=i
				distance=delta.length()
				if delta==g.face:break
		if best>=0:return ["交谈 · "+w.LOCALS[best][2],"local",best]
	if z>=g.db.monsoon.origin:return g.monsoon.focus(g)
	if z==g.db.monsoon.entry:
		var raft=g.monsoon.focus(g)
		if raft:return raft
	if z>=g.db.tour.origin:return g.tour.focus(g)
	if z==g.db.tour.entry:
		var ferry=g.tour.focus(g)
		if ferry:return ferry
	if z>=g.db.sand.origin:return g.sand.focus(g)
	if z==g.db.sand.entry:
		var camel=g.sand.focus(g)
		if camel:return camel
	if z>=g.db.river.origin:return g.river.focus(g)
	if z==g.db.river.entry:
		var boat=g.river.focus(g)
		if boat:return boat
	if z>=g.db.rail.origin:return g.rail.focus(g)
	if z==g.db.rail.entry:
		var train=g.rail.focus(g)
		if train:return train
	if z>=g.db.mail.origin:return g.post.focus(g)
	if w.trainers.has(z) and (not direct or u.target==w.trainers[z]) and p.distance_to(w.trainers[z])<=1.45:
		var verb="对战" if z not in w.defeated else "切磋" if g.story.finished else "交谈"
		return [verb+" · "+w.TRAINERS[z].npc,"trainer"]
	if z>=2:
		var sites=g.db.sites[z]
		var site=null
		if direct:site=sites.get(u.target)
		else:
			for d in [g.face,Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT]:
				if sites.has(p+d):
					site=sites[p+d]
					break
		if site!=null:return [g.witness(site) if g.gate(site)=="可以赴约" else "调查 · "+site.name,"site",site]
		var code=g.story.near(g)
		match code:
			"N":return ["交谈 · "+g.story.PEOPLE[z-2],"gears" if z==7 and w.delivered==1 else "ruin",code]
			"H":return ["营地休整","ruin",code]
			"L":return ["调查 · "+g.story.fields[z-2].land,"ruin",code]
			"B":return ["空宝箱" if z in g.story.chests else "开启宝箱","ruin",code]
		return []
	if p.distance_to(Vector2i(6,11) if z else Vector2i(12,8))<2.1:return ["月光泉 · 恢复体力" if z else "铃医师 · 恢复体力","heal"]
	if p.distance_to(Vector2i(25,7 if z else 9))<2.2:return ["挑战 · "+g.db.d.guardians[z].name,"guard"]
	return []

static func interact(g):
	var action=focus(g)
	if g.realm.room>=g.db.rail.origin:
		if action:g.museum.visit(g,action[2])
		else:g.msg(g.museum.hint(g))
		return
	if g.realm.room>=g.db.mail.origin:
		if action:g.post.cabin(g,action[2])
		else:g.msg("调查来信、订单板、炉火或工作台。南侧的门通往室外。")
		return
	if g.realm.room>=3:
		g.port.interact(g)
		return
	if action.is_empty():
		if g.realm.room:g.msg("走到柜台前按 E 办理业务。向下走出门。")
		elif g.zone>=g.db.monsoon.origin:g.msg("靠近地标、人物或路口按 E。V 第八页追踪迁徙，L 查阅南麓手绘图。")
		elif g.zone>=g.db.tour.origin:g.msg("靠近乐器、人物或站口按 E。V 第七页追踪巡演，L 查看节目单。")
		elif g.zone>=g.db.sand.origin:g.msg("靠近人物、探方或驼道按 E。V 第六页追踪沙海，L 查看手册。")
		elif g.zone>=g.db.river.origin:g.msg("靠近守闸人、水闸或乌篷船按 E。V 第五页查看河岸委托。")
		elif g.zone>=g.db.rail.origin:g.msg("靠近站务员、站台或查线点按 E。V 第四页查看云岭线。")
		elif g.zone>=g.db.mail.origin:g.msg("靠近信灯、居民、素材或渡口按 E。C 工坊    V 邮路")
		elif g.zone>=2:g.msg("靠近向导、遗迹、宝箱或营地按 E。按 L 查看手记。")
		elif g.zone==1:g.msg("月光泉可恢复体力。月辉鸮正守在湖畔的码头。")
		else:g.msg("红顶屋买卖，蓝顶屋接委托。按 L 查看旅途手记。")
		return
	match action[1]:
		"pier":g.port.go(g,3,14,3)
		"isle":g.post.activate(g,action[2])
		"monsoon":g.monsoon.activate(g,action[2])
		"tour":g.tour.activate(g,action[2])
		"sand":g.sand.activate(g,action[2])
		"river":g.river.activate(g,action[2])
		"rail":g.rail.activate(g,action[2])
		"site":g.myths.visit(g,action[2])
		"ruin":g.story.interact(g,action[2])
		"heal":
			g.heal()
			g.save_game()
			g.msg("已恢复全队体力。按 J 查看委托，按 B 补给。")
		"guard":
			if g.zone==1 and not g.badges:g.msg("先通过风铃湾考验。")
			elif g.units.size()<g.db.d.guidance[0].party:g.msg("带上至少 %d 位伙伴再来挑战。"%g.db.d.guidance[0].party)
			else:g.encounter(g.db.d.guardians[g.zone].species,g.db.d.campaign[0].second if g.zone else g.db.d.campaign[0].first,true)
		_:g.realm.interact(g,action)
