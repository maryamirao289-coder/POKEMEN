extends "res://view/painter.gd"
# The ferry stops are self-contained. Every clickable landmark uses its
# collision cell, even where the illustrated roof extends across the next row.
var time:
	get:return view.animation_time
var charts={}
var walls={}
var effect=[]
const DARK="182d43"
const WOOD="733c35"
const LIGHT="fff0c1"
const WALNUT="8d4a36"

func hit(x,y,width,height,cell):
	view.port_view.hit(Vector2(x,y),width,height,cell)

func list(grid,indoors=false):
	var points=[]
	for row in grid.size():
		for col in grid[row].length():
			var code=grid[row][col]
			if code in ("JWUZXG" if indoors else "NQHLTXYDBOIabcuvw#"):
				points.append([code,Vector2i(col,row)])
	return points

func landscape(feet):
	var z=g.zone
	var mountain=z>=g.db.rail.origin
	var island=g.db.d.railstops[z-g.db.rail.origin] if mountain else g.db.d.isles[z-g.db.mail.origin]
	var index=island.art if mountain else island.id
	var w=g.realm
	var base=view.overworld
	var grid=w.ground_map[z]
	if not charts.has(z):charts[z]=list(grid)
	g.ui.camera=Vector2(0,clampi(180-roundi(feet.y),-48,56))
	view.offset=g.ui.camera
	base.cache(z)
	var data=base.areas[z]
	var c=data.c
	if mountain:
		r(0,-60,480,392,c.cliff)
		for i in 62:
			var x=posmod(i*47,480)
			var y=posmod(i*53,50)-55 if i%2 else 273+posmod(i*31,48)
			r(x,y,i%9+3,2,c.stone)
	else:ocean(c)
	base.field_base(z)
	effect.clear()
	for obj in charts[z]:
		if obj[0]!="#":continue
		var pt=obj[1]
		var seed=data.sample(pt.x,pt.y)
		if pt.y<1 or pt.x<1 or pt.x>28 or pt.y>15:continue
		var top=grid[pt.y-1][pt.x]
		if top not in ["#","~",".","g"]:continue
		if (not data.forested and seed%4>0) or (data.forested and grid[pt.y][pt.x-1]=="#" and pt.x%2==pt.y%2):continue
		var px=pt.x*16+8
		var py=pt.y*16+15
		oval(px,py,11,3,"22283f51")
		if mountain and island.id in [0,2,5,6]:
			# Different rock cuts, not the lowland palm and coral silhouettes.
			var hue=c.cliff if island.id!=2 else Color("8b98c7")
			for j in 3:
				var dx=px+j*7-7
				var h=6+posmod(seed+j*11,13)
				r(dx-3,py-h,7,h,hue)
				r(dx-2,py-h-1,4,h-3,c.stone)
				r(dx-2,py-h,1,h-4,c.stone.lightened(0.2))
				r(dx-2,py-h-2,4,3,c.tip if island.id==2 else c.stone.lightened(0.36))
				if island.id in [5,6] and j==1:r(dx+2,py-h+2,1,h/2,c.bloom)
		elif mountain and island.id==4:
			scenery(11,2,px,py,"daf7d7",seed%2==1)
		else:scenery(11,index,px,py,Color.WHITE if seed%3 else "e1f1dc",seed%2==1)
	for obj in charts[z]:
		var code=obj[0]
		if code=="#":continue
		var cell=obj[1]
		var x=cell.x*16+8
		var y=cell.y*16+14
		match code:
			"I":
				oval(x,y,25,5,"162a4257")
				scenery(52,island.id,x,y)
				hit(x,y,48,42,cell)
				r(x-8,y-2,16,3,"673e39")
				r(x-7,y-2,14,2,"ffd777")
				effect.append([x,y-11,1])
				if g.ui.markers:view.marker(x+14,y-9,"馆",MINT if g.museum.done(island.id) else GOLD,cell)
			"D":
				oval(x,y-1,41,5,"18283753")
				r(x-11,y-1,22,4,WOOD)
				r(x-10,y-1,20,2,"f1b769")
				scenery(9,index,x,y)
				hit(x,y,80,54,cell)
				effect.append([x-22,y-15,1])
				effect.append([x+22,y-15,1])
			"X","Y":
				if mountain:view.trains.platform(x,y,cell,code)
				else:boat(x,y,cell,code,index)
			"N","Q","T":
				if mountain:view.trains.person(x,y,cell,code,island)
				else:person(x,y,cell,code,island)
			"H":
				base.camp(x,y)
				hit(x,y,29,24,cell)
				effect.append([x-11,y-5,1])
			"B":
				base.chest(x,y,z in g.story.chests)
				hit(x,y,23,19,cell)
			"L":tower(x,y,cell,index)
			"O":
				if mountain:
					view.trains.landmark(x,y,cell,island)
					continue
				oval(x,y,13,3,"1a2b394c")
				scenery(10,index+8,x,y)
				if index==1:effect.append([x-2,y-7,2])
				if index==0:
					for j in 5:
						var rad=j*TAU/5.0+time
						r(x-1+6*cos(rad),y-11+6*sin(rad),2,2,"c0804d")
				if index==7:star(x+cos(time)*8,y-15+sin(time)*4,GOLD)
				hit(x,y,25,23,cell)
			"a","b","c":harvest(x,y,cell,code,index,c)
			"u","v","w":side(x,y,cell,code,island)
	view.person(feet.x,feet.y)
	if g.grass(g.pos):base.underfoot(feet)
	season([1,0,7,3,2,1,6,4][island.id] if mountain else index,feet,c)
	view.offset=Vector2.ZERO
	view.climate(w.weather(z))
	view.offset=g.ui.camera
	for light in effect:
		if not w.night() and light[2]==1:continue
		var size=10 if light[2]==1 else 18
		for ring in [size,size*2/3,size/3]:
			oval(light[0],light[1],ring,ring,"ffce5c23")
		if light[2]==2:star(light[0],light[1],LIGHT)
	view.offset=Vector2.ZERO

func ocean(c):
	r(0,-60,480,392,c.water)
	for i in 136:
		var x=posmod(i*73+roundi(sin(i+time*2)*3),480)
		var y=(i*37+i*i*3)%53+(-54 if i%2 else 272)
		if sin(time*1.4+i)>-0.55:
			r(x,y,4+i%5,1,c.water.lightened(0.24))
			if i%3==0:r(x+3,y+2,3,1,c.water.lightened(0.34))
		elif i%3==1:r(x,y,9,3,c.water.darkened(0.06))

func boat(x,y,cell,code,index):
	var left=code=="X"
	var d=-1 if left else 1
	var id=[0,0,1,2,1,0,3,2][index]
	var bob=roundi(sin(time*2+d)*1.3)
	var px=x+15*d
	var label_x=clampi(x,31,449)
	var next=g.zone-1 if left else g.zone+1
	var locked=not left and g.post.gate(g,next)!=""
	var destination=g.guide.place(g,-3 if left and not index else next)
	oval(px,y+2,19,3,"1639687e")
	r(px-15,y+bob,30,1,"99f0e5")
	scenery(12,id,px,y+1+bob,"d1cfda" if locked else Color.WHITE,left)
	hit(px,y,44,35,cell)
	if not g.ui.markers:return
	var name=("‹ " if left else "")+destination+("" if left else " ›")
	var top=y+5
	if top+view.offset.y>204:top=y-46
	chip(name,label_x-27,top,54,"455974" if locked else DARK,FADED if locked else GOLD)
	g.ui.signs.append([Rect2(view.offset+Vector2(label_x-27,top),Vector2(54,14)),cell])

func person(x,y,cell,code,island):
	var i=island.id
	var guest=g.db.d.crew[i*3+"NQT".find(code)]
	view.actors.actor(x,y,true,"",-1,guest)
	hit(x,y,16,25,cell)
	if not g.ui.markers:return
	var text=""
	var fill=GOLD
	if code=="N" and g.post.stamps==i and not g.post.met:text="!"
	if code=="N" and g.db.d.isles.any(func(a):return a.condition=="回信" and a.ref==island.zone and g.post.jobs[a.id]==1 and g.post.marks[a.id]==0):text="信"
	if code=="T" and island.zone not in g.realm.defeated:
		fill="ffa276"
		text="战"
	if code=="Q" and g.post.jobs[i]!=2:
		text="!" if g.post.jobs[i] and g.post.task_amount(g,i)>=island.goal else "?"
		fill=MINT
	if text:view.marker(x,y-26,text,fill,cell)

func tower(x,y,cell,index):
	var lit=g.post.stamps>index
	oval(x,y,15,4,"1b2d434f")
	scenery(10,index,x,y,Color.WHITE if lit else "c3bfc6")
	var lens=y-[28,30,29,29,28,27,28,28][index]
	if lit:
		effect.append([x,lens,2])
		var t=fposmod(time*0.7,1.0)
		oval(x,lens,6+roundi(t*10),6+roundi(t*10),Color(1,0.95,0.59,0.18*(1.0-t)))
	else:
		oval(x,lens,5,5,"463746")
		oval(x,lens,4,4,"40627b")
		r(x-2,lens-3,3,2,"a5c5da")
	hit(x,y,27,42,cell)
	if not lit and g.post.met and g.ui.markers:view.marker(x+14,lens+5,"!",GOLD,cell)

func harvest(x,y,cell,code,index,c):
	var steps=g.work.remaining(g,index,code)
	oval(x,y,9,3,"2638444e")
	if steps:
		for i in 3:
			r(x-5+i*4,y-3-i%2,3,3,c.shade)
			r(x-5+i*4,y-4-i%2,2,2,c.tip)
		return
	scenery(11,index+8,x,y)
	if sin(time*3+x)>-0.25:star(x+6,y-14+roundi(cos(time*3+x)),PAPER)
	hit(x,y,16,16,cell)

func side(x,y,cell,code,a):
	var progress=g.post.marks[a.id]
	var n="uvw".find(code)
	var body=roundi(sin(time*3+n))
	var finished=g.post.jobs[a.id]==2
	oval(x,y,9,3,"102f475c")
	match a.condition:
		"寻鸭":
			if progress&(1<<n):
				r(x-4,y-2,6,2,"f1e0b5")
				r(x-1,y-4,5,2,PAPER)
				r(x+3,y-6,2,3,"efd083")
				return
			var tex=view.sprite(a.ref)
			if tex:view.draw_texture_rect(tex,Rect2(view.offset+Vector2(x-12,y-22+body),Vector2(24,24)),false)
		"校铃":
			var color=["b76a3a","e49848","75a9b8"][n]
			r(x-8,y-26,3,26,WOOD)
			r(x+5,y-26,3,26,WOOD)
			r(x-10,y-26,20,4,"4e3543")
			r(x-9,y-25,18,2,"f09b45")
			r(x-1,y-23,2,8,DARK)
			oval(x+body,y-14,5,6,DARK)
			oval(x+body,y-14,4,5,color)
			r(x-6+body,y-12,13,4,DARK)
			r(x-5+body,y-12,11,2,color)
			r(x-1+body,y-8,3,2,GOLD)
			r(x-3+body,y-16,2,4,GOLD)
			if g.ui.markers:chip(g.post.BELL_NAMES[code],x-11,y-42,23,MINT if g.post.chimes.find(code)<progress else PAPER)
		"雨":
			r(x-1,y-15,2,15,"34584c")
			oval(x-3,y-15,8,4,DARK)
			oval(x+3,y-15,8,4,DARK)
			oval(x,y-15,10,4,"489e64")
			r(x-7,y-13,13,2,"c4e670")
			oval(x,y-16,6,2,"85d9d8")
			if g.realm.weather(a.zone)=="雨":
				var wave=roundi(fposmod(time*7,6))
				r(x-2,y-26+wave,3,5,"92edef")
				r(x-wave,y-16,wave*2+1,1,PAPER)
		"潜捞":
			r(x-9,y-4,18,5,WOOD)
			r(x-6,y-11,3,11,WALNUT)
			oval(x,y-11,8,8,DARK)
			oval(x,y-11,6,6,GOLD)
			oval(x,y-11,4,4,WALNUT)
			r(x-1,y-12,3,3,LIGHT)
			r(x+7,y-10,2,17,GOLD)
			r(x+3,y+5,6,2,"9eebd9")
			r(x+3,y+2,2,5,"9eebd9")
		"夜晚":
			scenery(12,11,x,y)
			if g.realm.night():star(x+7,y-20+body,PAPER)
	if not finished and g.post.jobs[a.id]==1 and a.condition!="校铃" and progress<a.goal:star(x+9,y-20+body,GOLD)
	hit(x,y,18,39 if a.condition=="校铃" else 24,cell)

func season(index,feet,c):
	for i in 19:
		var x=fposmod(i*77+time*(5+i%5)+sin(i+time)*6,480)
		var y=fposmod(i*29+time*(7+i%4),280)
		if index in [0,2,5]:
			var col=["fff0a7","","ffd5e4","","","c64c2c"][index]
			if i%3==0 or index==5:
				r(x,y,3,1,col)
				r(x+1,y-1,2,1,"fff4c6" if index!=5 else "ffb134")
		elif index==6:
			y=fposmod(i*31-time*(9+i%8),280)
			if i%2==0:
				r(x-1,y,3,1,"94f3ed82")
				r(x,y-2,1,3,"ccfeffe5")
		elif index==7:
			if sin(time*2+i)>0.5:star(x,y,c.tip)
		elif index==4:
			r(x,y,2,2,"faffffb0")
		elif index in [1,3]:
			if i%3==0:r(x,y,3,1,"ffe0adbf")
	if index==4 and g.moving:
		r(feet.x-4,feet.y+1,4,2,"7295b480")
		r(feet.x+3,feet.y-2,3,2,"7295b480")

# All cabin props use the same solid squares as indoor pathfinding.
func indoor(feet):
	var z=g.zone
	var i=z-g.db.mail.origin
	var station=g.db.d.stations[i]
	var grid=g.port.maps[str(z)]
	if not walls.has(z):walls[z]=list(grid,true)
	var a=g.db.d.harbor[z]
	var floor_col=Color(a.ground)
	var trim=Color(a.trail)
	var night=g.realm.night()
	view.offset=Vector2.ZERO
	g.ui.camera=Vector2.ZERO
	r(0,0,480,270,"12263b")
	for j in 48:
		var xx=j*79%480
		var yy=posmod(j*j*3+j*77,271)
		r(xx,yy,8,1,"213e50")
		if j%5==0:star(xx,yy,"294257")
	r(69,47,342,182,"101f32")
	r(74,45,332,181,WOOD)
	r(79,49,322,172,trim.darkened(0.31))
	for j in 10:
		var col=floor_col.lightened(0.12) if j%2==0 else floor_col
		r(80+j*32,51,31,52,col)
		r(81+j*32,51,1,52,col.lightened(0.27))
	r(79,52,322,4,trim.darkened(0.12))
	r(79,88,322,11,trim.darkened(0.1))
	r(79,92,322,2,trim.lightened(0.14))
	for k in 4:
		var x=82+104*k
		r(x-3,48,8,54,WOOD)
		r(x-1,49,3,52,"c27c4e")
		r(x-6,48,14,7,WOOD)
		r(x-5,50,12,2,"ebaa65")
	for cx in [138,341]:
		r(cx-18,58,36,31,WOOD)
		r(cx-16,60,32,27,LIGHT)
		r(cx-15,61,30,25,"314777" if night else "78bed4")
		r(cx-15,77,30,9,"3f5985" if night else a.water)
		for n in 7:
			var px=cx-11+n*3
			var py=65+(n*n*5+int(time))%18
			if night:r(px,py,2,1,LIGHT)
			else:r(px,79+n%3,4,1,a.tip)
		r(cx-1,60,2,26,WOOD)
		r(cx-16,73,32,2,WOOD)
		r(cx-20,86,40,3,WOOD)
		for s in [-1,1]:
			r(cx+s*16-2,57,5,29,trim)
			r(cx+s*13-2,58,5,11,trim.lightened(0.22))
			r(cx+s*16-3,77,7,2,GOLD)
	banner(208,58,65,20,trim.darkened(0.28),WOOD)
	fit(g.port.NAMES[z],240,71,59,10,LIGHT,true)
	for j in 16:
		var py=96+j*8
		r(80,py,320,8,floor_col.darkened(0.21))
		r(80,py+1,320,7,floor_col)
		for k in 10:
			var x=80+32*k+j%2*15
			r(x,py+1,1,7,floor_col.darkened(0.24))
			r(x+3,py+2,8+(k+j)%5,1,floor_col.lightened(0.15))
			r(x+(k+j)%11,py+6,5,1,floor_col.darkened(0.08))
	r(80,96,320,7,"62392f32")
	r(80,96,6,128,"66323435")
	r(394,96,6,128,"66323435")
	r(196,136,88,72,trim.darkened(0.32))
	r(198,138,84,68,trim)
	r(202,142,76,60,LIGHT)
	r(203,143,74,58,trim)
	for n in range(201,283,6):
		r(n,134,3,2,LIGHT)
		r(n,208,3,2,LIGHT)
	for k in 17:
		var w=17-absi(8-k)*2
		r(240-w,164+k,2*w+1,1,trim.lightened(0.16))
		r(240-w,164+k,2,1,LIGHT)
		r(240+w,164+k,2,1,LIGHT)
	star(240,172,GOLD)
	for x in [191,223,255,287]:
		scenery(12,13,x,111)
	for x in [86,393]:
		scenery(12,14,x,110)
		oval(x,95,18,15,"ffcf591d")
		planter(x,221,i)
	scenery(12,12,161,108)
	scenery(12,12,318,108)
	for side in 2:
		var x=176+128*side
		desk(x,191,i,side,trim)
	# Furniture and characters are sorted along the two interactive rows.
	for obj in walls[z]:
		var code=obj[0]
		var cell=obj[1]
		var x=cell.x*16+8
		var y=cell.y*16+15
		var title=""
		match code:
			"U":
				view.actors.actor(x,y,true,"",-1,station)
				hit(x,y,17,26,cell)
			"J":
				scenery(12,10,x,y)
				title="已寄出" if g.post.ordered[i]>=g.realm.day else "驿单"
			"G":
				scenery(12,15,x,y)
				if i not in g.post.letters:star(x+8,y-23+int(sin(time*4)),GOLD)
				title="来信"
			"W":
				scenery(12,9,x,y)
				title="工坊"
			"Z":
				scenery(12,8,x,y)
				for n in 3:
					var d=fposmod(time*6+n*5,14)
					r(x+n*3-3,y-3-d,1,2,LIGHT if d<9 else GOLD)
				oval(x,y-8,13,11,"ffb95030")
				title="恢复"
			"X":
				r(x-19,y-9,39,12,WOOD)
				r(x-18,y-8,37,10,trim)
				for step in 4:r(x-5+step,y-8+step*2,11-step*2,2,GOLD)
				hit(x,y,37,12,cell)
		if title:
			hit(x,y,26,27,cell)
			if g.ui.markers and absi(g.pos.y-cell.y)+absi(g.pos.x-cell.x)>1:
				chip(title,x-16,y-41,32,DARK,PALE)
				g.ui.signs.append([Rect2(x-16,y-41,32,14),cell])
	view.person(feet.x,feet.y)
	if night:r(0,0,480,240,"341a4612")

const PALE="ffedaa"
func desk(x,y,index,side,trim):
	oval(x,y-1,18,5,"3323374a")
	r(x-16,y-29,32,29,WOOD)
	r(x-15,y-28,30,26,WALNUT)
	r(x-15,y-28,30,19,"edb878")
	r(x-14,y-27,28,2,"ffdc8d")
	r(x-15,y-9,30,3,"b26945")
	for d in [-1,1]:
		r(x+d*13-1,y-7,3,7,WOOD)
	if not side:
		r(x-13,y-24,26,14,trim)
		scenery(11,8+index,x,y-12)
	else:
		scenery(12,[7,12,7,6,6,15,9,11][index],x,y-10)

func planter(x,y,index):
	oval(x,y,10,3,"48253c54")
	r(x-5,y-10,11,11,WOOD)
	r(x-4,y-9,9,8,"b45538")
	r(x-7,y-11,15,4,WOOD)
	r(x-6,y-10,13,2,"ffa558")
	var a=g.db.d.biomes[g.db.mail.origin+index]
	for j in [-1,0,1]:
		oval(x+j*5,y-17+absi(j)*3,5,6,a.bark)
		oval(x+j*5,y-18+absi(j)*3,4,4,a.leaf)
		star(x+j*5,y-19+absi(j)*3,a.bloom)
