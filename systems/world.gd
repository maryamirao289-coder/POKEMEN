extends RefCounted

static func grass(g,p):
	if g.zone==0 and p.x==5 and p.y in [11,12,13,14]:return false
	if g.realm.room or g.realm.routes[g.zone].has(p):return false
	if g.zone>=2:return g.story.tile(g.zone,p)=="g"
	if g.lakeside():return Rect2i(3,5,5,4).has_point(p) or Rect2i(14,11,6,3).has_point(p)
	return Rect2i(3,11,6,4).has_point(p) or Rect2i(12,11,6,4).has_point(p) or Rect2i(23,4,5,3).has_point(p)

static func forest(g,p):
	if p.x==10 and p.y<3:return false
	return p.x<2 or p.x>27 or p.y<3 or p.y>14 or (p.x in [2,17,23,27] and p.y in [4,5,13,14] and not g.grass(p))

static func blocked(g,p):
	if g.realm.room>=3:return g.port.blocked(g.realm.room,p)
	if g.realm.room:return g.realm.interior_wall(p)
	if g.realm.resident(g,g.zone,p):return true
	if g.realm.routes[g.zone].has(p):return false
	if g.zone>=2:return g.story.tile(g.zone,p) in ["#","~","H","N","L","B"]
	if p.x<2 or p.x>27 or p.y<2 or p.y>14:return true
	if g.lakeside():return p.y<3 or (p.x>=12 and p.y<=8 and not (p.x in [23,24,25,26] and p.y>=6)) or p==Vector2i(25,7) or p in [Vector2i(6,11),Vector2i(21,12)]
	return (g.forest(p) and p.x not in [19,20,21]) or (p.x in [19,20,21] and p.y!=9) or (p.y<=6 and (p.x in range(4,9) or p.x in range(12,17))) or p==Vector2i(12,8) or p==Vector2i(25,9)

static func walk(g,v):
	g.face=v
	g.delay=g.db.d.exploration[0].step_ms/1000.0
	var p=g.pos+v
	var world=g.realm
	if world.room>=3:
		if world.room in [9,10] and p.y==14 and abs(p.x-14)<=1:
			g.port.go(g,3,6 if world.room==9 else 19,7)
			return
		if world.room==3 and v==Vector2i.UP and p.y==6 and p.x in [6,19]:
			g.port.go(g,9 if p.x==6 else 10,14,11)
			return
		if not g.blocked(p):
			g.pos=p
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
		g.moving=true
		g.msg("抵达 "+info.name+"   /   "+world.weather(dest))
		g.save_game()
		return
	if g.blocked(p):return
	g.pos=p
	g.moving=true
	if world.room:return
	if g.grass(p) and not g.story.quiet and randi_range(1,100)<=rate(g,g.zone):
		var row=g.db.roll(g.zone)
		g.encounter(row.species,randi_range(row.low,row.high))
static func rate(g,z):
	var cfg=g.db.d.exploration[0]
	return clampi(g.db.d.zones[z].rate+{"雨":cfg.rain,"雾":-cfg.fog}.get(g.realm.weather(z),0),0,100)
static func interact(g):
	if g.realm.room>=3:
		g.port.interact(g)
		return
	if g.zone==0 and not g.realm.room and g.pos.distance_to(g.port.ENTRY)<=1:
		g.port.go(g,3,14,3)
		return
	if g.realm.interact(g):return
	if g.zone>=2:
		g.story.interact(g)
		return
	if (g.lakeside() and g.pos.distance_to(Vector2i(6,11))<2.1) or (not g.lakeside() and g.pos.distance_to(Vector2i(12,8))<2.2):
		g.heal()
		g.save_game()
		g.msg("已恢复全队体力。按 J 查看委托，按 B 补给。")
	elif g.pos.distance_to(Vector2i(25,7 if g.lakeside() else 9))<2.2:
		if g.zone>=2:g.menu("quests")
		elif g.zone==1 and not g.badges:g.msg("先通过风铃湾考验。")
		elif g.units.size()<g.db.d.guidance[0].party:g.msg("带上至少三位伙伴再来挑战。")
		else:g.encounter(99 if g.zone else 90,7 if g.zone else 3,true)
	else:g.msg("村中红顶屋买卖，蓝顶屋接委托。按 L 查看旅途手记。")
