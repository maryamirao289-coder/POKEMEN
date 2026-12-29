extends "res://view/painter.gd"
const Ground=preload("res://view/terrain.gd")
var areas={}
var textures={}
var time:
	get:return g.t if g.ui.motion else 0.0

func cache(id):
	if id in areas:return
	var data=Ground.new()
	data.south=id-g.db.monsoon.origin
	data.setup(g.realm.ground_map[id],g.db.d.biomes[id])
	textures[id]=ImageTexture.create_from_image(data.build())
	data.img=null
	areas[id]=data

func field_base(id):
	cache(id)
	view.draw_texture(textures[id],view.offset)
	var data=areas[id]
	var c=data.c
	for p in data.waters:
		if sin(time*1.4+p.z)<-0.4:continue
		var x=p.x+6+roundi(sin(time+p.z)*3)
		var y=p.y+6+p.z%7
		r(x,y,4+p.z%3,1,c.water.lightened(0.28))
		if p.z%4==0:r(x+3,y+2,3,1,c.water.lightened(0.41))
		if p.z%5==0 and sin(time*2+p.z)>0.72:star(x,y,c.tip)
	for p in data.glints:
		if sin(time*2+p.z)>0.88:star(p.x+7,p.y+5,c.bloom)
	if id>=g.db.tour.origin:return # The coast animates its own reeds.
	var breeze=2 if g.realm.weather(id)=="风" else 1
	for p in data.blades:
		var swing=roundi(breeze*sin(time*2.6+p.x*0.083+p.y*0.06))
		var x=p.x+4+(8 if p.z%2==0 else 0)
		var y=p.y+8-p.z%3
		r(x+swing,y,2,1,c.tip)
		r(x+swing/2,y+1,1,3,c.grass)

func draw(id):
	field_base(id)
	var data=areas[id]
	if id==0:town()
	elif id==1:lake()
	else:ruins(id,data)
	posts(id)

func fence(x,y,len_px):
	r(x,y+1,len_px,4,"804c43")
	r(x,y+1,len_px,1,"ffd089")
	r(x,y+2,len_px,1,"c47547")
	for dx in range(0,len_px+2,12):
		r(x+dx-2,y-3,5,11,"74443d")
		r(x+dx-1,y-3,3,9,"d99858")
		r(x+dx-2,y-4,5,2,"ffe28c")

func town():
	view.building(8,104,112,Vector2i(6,7) if not g.zone else null,"杂货铺","ffe6a4")
	view.building(9,232,112,Vector2i(14,7) if not g.zone else null,"会馆","b9ebe3")
	for a in [[49,175,24],[260,175,24],[368,173,36],[418,173,12]]:fence(a[0],a[1],a[2])
	for x in [56,125,183,246,361]:view.flowers(x,119)
	for x in [156,181]:view.lamp(x,97)
	for j in 6:
		var yy=87+roundi(sin(j*PI/5)*3)
		r(157+j*4,yy,4,1,"69444a")
		r(157+j*4,yy+1,3,3,["ffe286","f37169","82f3d3"][j%3])
	# One shared timber span over the brook. The two rows are both walkable.
	for y in [141,174]:
		for x in [302,350]:
			r(x-3,y-6,8,10,"733f3d")
			r(x-2,y-6,6,4,"ffcd7a")
			r(x-1,y-1,4,4,"b76948")
	view.person(200,143,true,"4e9079")
	if g.zone==0:g.ui.signs.append([Rect2(view.offset+Vector2(191,100),Vector2(18,42)),Vector2i(12,8)])
	view.box(192,101,16,16)
	r(199,104,3,10,"ed5652")
	r(195,108,11,3,"ed5652")
	oval(408,157,15,5,"896953")
	view.pet(3,408,155,2,false,false,0)
	if g.badges==0:star(408,117,GOLD)
	view.dock_entry()
	for i in 4:
		var pt=g.port.feet(i)
		view.person(pt.x,pt.y,true,g.port.SHIRTS[i],i)
		if i==0 and (g.realm.delivered==2 or (g.realm.delivered==0 and not g.realm.night())):view.marker(pt.x,pt.y-27,"!",GOLD,g.port.at(i) if g.zone==0 else null,i)
	if g.story.finished:
		for k in 11:star(30+k*41,47+sin(time+k)*9,GOLD)

func lake():
	# Crescent and reflection only after dusk. The daytime jetty remains bright.
	if g.realm.night():
		oval(283,76,24,19,"95cafe33")
		oval(283,76,17,16,"ffeac1")
		oval(289,72,14,14,"4866a2")
		for i in 12:r(264+i*13%23,96+i*3,16+int(7*sin(time+i)),1,"edd9c1")
	else:
		for i in 10:
			var a=215+i*14
			oval(a,88+i*17%42,6,3,"217675")
			star(a,85+i*17%42,"ffe8b0" if i%2 else "ffabb6")
	var pier=Vector2i(g.db.river.entry_x,g.db.river.entry_y)
	view.river_view.landing(pier.x*16+8,pier.y*16+14,pier,g.db.river.origin)
	for x in [368,432]:view.lamp(x,104)
	view.lamp(142,233)
	view.lamp(192,233)
	oval(104,188,24,9,"313d69")
	oval(104,185,22,8,"dafae0")
	oval(104,185,20,6,"49c8ce")
	for i in 4:star(94+i*7,174+sin(time*2+i)*5,GOLD)
	if g.ui.markers:chip("月光泉",81,197,46,INK,PAPER)
	view.pet(3,408,128,2,false,false,1)
	if g.badges<2:star(408,89,GOLD)

func ruins(id,data):
	for item in data.landmarks:
		var x=item[1]
		var y=item[2]
		match item[0]:
			"J":view.south.entrance(x,y,Vector2i(x/16,y/16))
			"P":view.tour_view.entrance(x,y,Vector2i(x/16,y/16))
			"E":view.sand_view.entrance(x,y,Vector2i(x/16,y/16))
			"R":
				if g.zone==id:view.trains.platform(x,y,Vector2i(x/16,y/16),"R")
			"L":view.landmark(x,y,id,id in g.story.bells)
			"N":
				view.person(x,y,true,"965abe")
				view.marker(x,y-27,"?",PAPER,Vector2i(x/16,y/16) if g.zone==id else null)
			"H":camp(x,y)
			"B":chest(x,y,id in g.story.chests)

	for site in g.db.sites[id]:
		var o=g.db.sites[id][site]
		var x=site.x*16+8
		var y=site.y*16+15
		var gate=g.gate(o)
		var bright=gate=="可以赴约"
		var marked=g.omen==o.id
		var color=type_color(g.db.d.spirits[o.species].primary)
		oval(x,y-1,9,3,"172e475e")
		r(x-6,y-6,13,6,"5f6077")
		r(x-7,y-7,15,3,"3d445e")
		r(x-6,y-7,13,2,"bbb6a8")
		r(x-1,y-4,3,3,color)
		if bright:
			view.actors.actor(x,y-4,true,"",-1,g.db.witnesses[o.condition])
			view.marker(x,y-31,"★",GOLD if g.db.legendary(o.species) else MINT,site if g.zone==id else null)
		else:
			r(x-4,y-16,9,9,"4c536d")
			r(x-3,y-17,7,9,"a4a6ab")
			r(x-2,y-16,5,7,"637285")
			if marked or gate=="已结缘":
				star(x,y-13,color)
				if marked:view.marker(x,y-20,"★",GOLD,site if g.zone==id else null)
			else:r(x-1,y-14,3,3,"c9c6af")
		if bright or marked:
			for j in 3:star(x-9+j*9,y-11-posmod(int(time*13)+j*7,24),GOLD if j%2 else PAPER)

func chest(x,y,opened):
	oval(x,y+1,12,3,"192f4959")
	scenery(12,5 if opened else 4,x,y+1)
	if not opened:star(x+7,y-16+sin(time*3),PAPER)

func camp(x,y):
	oval(x,y+1,17,4,"1f40464a")
	scenery(9,12,x,y+1)
	r(x-1,y-30,2,8,"6d4148")
	r(x,y-31,12,9,"fff5d8")
	r(x+5,y-30,2,7,"d54b48")
	r(x+3,y-28,6,3,"d54b48")
	if g.realm.night():view.lamp(x-13,y)

func posts(id):
	var w=g.realm
	if id in w.trainers:
		var f=w.trainers[id]*16+Vector2i(8,15)
		view.person(f.x,f.y,true,"b73a48")
		if g.ui.markers:view.marker(f.x,f.y-27,"胜" if id in w.defeated else "战","93e7af" if id in w.defeated else "ff9968",w.trainers[id] if g.zone==id else null)

# Draw labels after every neighboring field. An east or south neighbor must
# never overpaint the road sign or hide its clickable destination.
func waymarks(id):
	if id!=g.zone or not g.ui.markers:return
	var w=g.realm
	var origins=[Vector2i(10,-1),Vector2i(10,17),Vector2i(-1,10),Vector2i(30,10)]
	for i in 4:
		var dest=w.neighbor(id,w.DIRS[i])
		if dest<0:continue
		var gate=origins[i]-w.DIRS[i]
		if Vector2(g.pos).distance_to(gate)>5.6:continue
		var anchor=Vector2(gate*16+Vector2i(8,8))
		anchor+=Vector2(34,0) if i<2 else Vector2(0,-18)
		var screen=view.offset+anchor
		if screen.y<57 or screen.y>231 or screen.x<34 or screen.x>446:continue
		var label_rect=Rect2(screen-Vector2(33,11),Vector2(66,20))
		if g.guide.mini and label_rect.intersects(g.Layout.radar(g)):continue
		if g.records.pin>=0 and label_rect.intersects(g.Layout.HUD_PIN):continue
		var info=g.db.d.zones[dest]
		var lock=info.badges>g.badges
		g.ui.signs.append([label_rect,origins[i]])
		r(anchor.x-2,anchor.y,5,12,"734941")
		view.box(anchor.x-33,anchor.y-10,66,18,"ffc092" if lock else PAPER)
		var caption=["↑","↓","←","→"][i]+info.name+("·%d章"%info.badges if lock else "")
		fit(caption,anchor.x,anchor.y+3,60,8,INK,true)

func underfoot(at):
	var c=areas[g.zone].c
	for i in 6:
		var x=at.x-8+i*3
		var y=at.y-1-(i*7)%4
		r(x,y,2,4,c.shade)
		r(x+1,y-1,2,2,c.tip)
		if g.moving and i%2==0:r(x+roundi(sin(time*12+i)*4),y-6,3,2,c.tip)
