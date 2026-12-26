extends "res://view/river_signs.gd"
# Each district's riverbed has two forms. The collision grid and the active
# texture change together, while landmark coordinates stay fixed for routing.
const SEA="122d43"
const CREST="99f4e6"
const WOOD="6b4341"
const CANE="efc17a"
const BODY="234762"
var time:
	get:return view.animation_time
var index:
	get:return g.zone-g.db.river.origin
var zone_objects={}
var glows=[]

func hit(x,y,w,h,p):
	view.port_view.hit(Vector2(x,y),w,h,p)

func landing(x,y,p,dest,reverse=false):
	var outside=g.zone<g.db.river.origin
	var bob=roundi(sin(time*2.4+x))
	var lock=not g.post.gate(g,dest).is_empty()
	var facing=-1 if reverse else 1
	var px=x+facing*(7 if not outside else 0)
	oval(px,y,17,4,"1239668c")
	for k in [-1,1]:
		r(x+k*13-1,y-3,3,7,WOOD)
		r(x+k*13-1,y-4,3,2,CANE)
	r(x-13,y+2,27,2,WOOD)
	r(x-12,y+1,24,2,"d69f60")
	r(px-16,y-1+bob,33,1,CREST)
	scenery(50,9,px,y+bob,"a1b2bb" if lock else Color.WHITE,reverse)
	if not outside or g.zone==g.db.river.entry:hit(px,y,32,20,p)
	if g.ui.markers:
		var left=clampi(x-26,1,427)
		var top=y-36
		if top+view.offset.y<50:top=y+6
		var word=g.guide.place(g,dest)
		if outside:word="洄声水道"
		elif lock:word="锁 "+word
		else:word=("‹ " if reverse else "")+word+("" if reverse else " ›")
		if outside:
			chip(word,left,top,52,"425573" if lock else SEA,FADED if lock else GOLD,9)
			if g.zone==g.db.river.entry:g.ui.signs.append([Rect2(view.offset+Vector2(left,top),Vector2(52,14)),p])
		else:queue_sign(word,px,y,52,"425573" if lock else SEA,FADED if lock else GOLD,p,9)
	if not outside:glows.append([px+facing*11,y-9+bob])

func person(x,y,p,code):
	var npc=g.db.d.river_crew[index*3+"NQT".find(code)]
	view.actors.actor(x,y,true,"",-1,npc)
	hit(x,y,17,26,p)
	if not g.ui.markers:return
	var text=""
	var tint=GOLD
	var river=g.river
	match code:
		"N":
			if not river.met&(1<<index):text="!"
			if not index and not river.returned and river.count(river.opened)==river.levels.size():text="!"
			for a in g.db.d.river_jobs:
				if a.condition=="捎信" and a.ref==g.zone and river.jobs[a.id]==1 and not river.marks[a.id]:text="信"
		"T":
			if not g.zone in g.realm.defeated:text="战"
			tint="ffab7a"
		"Q":
			if river.jobs[index]!=2:text="!" if river.jobs[index] and river.amount(g,index)>=g.db.d.river_jobs[index].goal else "?"
			tint=MINT
	if text:
		var shift=0
		if code=="N":shift=12 if g.guide.point(g,g.zone,"I").x<p.x else -12
		view.marker(x+shift,y-24,text,tint,p)

func house(x,y,p):
	oval(x,y-8,28,5,"12273e50")
	scenery(50,index,x,y-10)
	if index==0 and g.river.open(index):
		for k in 4:
			var a=time*1.75+k*PI/2
			r(x+14+roundi(cos(a)*8),y-22+roundi(sin(a)*8),2,2,"f8cd74")
	if index==3:
		for k in 3:
			var t=fposmod(time*0.55+k*0.333,1.0)
			oval(x+12+roundi(sin(time+t)*t*8),y-55-roundi(20*t),2+roundi(t*4),2+roundi(t*2),Color(1,0.93,0.82,0.54*(1.0-t)))
	if index==7:
		for k in 4:
			var t=time+k*TAU/4
			star(x+cos(t)*18,y-45+sin(t)*7,GOLD)
	for k in [-1,1]:glows.append([x+15*k,y-26])
	hit(x,y-11,47,43,p)

func control(x,y,p,live):
	r(x-12,y-2,24,4,WOOD)
	r(x-12,y-1,24,2,CANE)
	scenery(50,8,x,y)
	if live:
		for k in 3:
			var py=y-8+posmod(roundi(time*15)+k*3,11)
			r(x-7,py,14,2,"4fbcc6")
			r(x-6+k*4,py,4,2,CREST)
		r(x-7,y-8,14,1,"fff1c6")
	else:
		r(x-3,y-18,6,3,"e08440")
	hit(x,y,28,25,p)
	if g.ui.markers:
		queue_sign("已通" if live else "水闸",x,y,26,MINT if live else GOLD,INK,p)
	if live and g.river.flow_zone==g.zone and g.ui.motion:
		var t=(g.t-g.river.flow_at)*1000.0/g.db.river.flow_ms
		if t>=0.0 and t<1.0:
			var ux=x-34+roundi(t*68)
			var uy=y-4-roundi(sin(t*PI)*42)
			scenery_fish(ux,uy)
			for k in 6:
				r(ux-k*3,uy+2+k*2,2,2,CREST)

func scenery_fish(x,y):
	var id=g.db.d.fishways[index].family
	var tex=view.sprite(id,false)
	if tex:view.draw_texture_rect(tex,Rect2(view.offset+Vector2(x-14,y-14),Vector2(28,28)),false)
	star(x+9,y-8,PAPER)

func fishing(x,y,p):
	oval(x,y,12,3,"13384b70")
	for k in [-1,1]:
		r(x+9*k-1,y-7,3,10,WOOD)
		r(x+9*k-1,y-8,3,2,PAPER)
	for k in 3:
		r(x-10,y-7+k*3,21,3,WOOD)
		r(x-9,y-6+k*3,20,2,"daa66c")
	for j in 10:r(x-6+j,y-5-j*2,2,3,"56363d")
	r(x+3,y-23,6,1,PAPER)
	r(x+9,y-23,1,14,PAPER)
	r(x+8,y-10,3,4,"f24643")
	r(x+8,y-7,3,2,PAPER)
	hit(x,y,26,24,p)
	if g.ui.markers:queue_sign("钓",x,y,14,"1a4a5b",CREST,p)

func harvest(x,y,p,code,c):
	var left=g.work.remaining(g,g.db.d.isles.size()+index,code)
	oval(x,y,8,2,"14344153")
	if not left:
		scenery(49,index,x,y)
		if sin(time*3+x)>-0.4:star(x+5,y-15,PAPER)
	else:
		for k in 3:
			r(x-5+k*4,y-4+k%2,4,4,c.shade)
			r(x-4+k*4,y-4+k%2,3,2,c.tip)
	hit(x,y,16,16,p)

func margins(terrain):
	var c=terrain.c
	for end in [0,16]:
		var pos=-82 if not end else 272
		for i in 30:
			var is_water=terrain.grid[end][i]=="~"
			var tint=c.water if is_water else c.bark.lerp(c.leaf,0.35) if terrain.forested else c.cliff
			r(i*16,pos,16,82,tint)
			for j in 7:
				var s=terrain.sample(i,end,j)
				var px=i*16+s%11
				var py=pos+j*12+s%5
				r(px,py,5,2,tint.lightened(0.14))
				r(px+1,py+3,3,1,tint.darkened(0.1))
		r(0,pos if not end else pos+44,480,38,"15254040")

func grove(x,y,p,c,terrain):
	if p.x in [0,29] or p.y<1 or p.y>15:return
	var seed=terrain.sample(p.x,p.y)
	if terrain.grid[p.y-1][p.x] not in ["#","~",".","g"]:return
	if index==5 and seed%4==1:
		for k in 3:
			var h=6+(seed+k*7)%13
			r(x-6+k*4,y-h,3,h,"624298")
			r(x-6+k*4,y-h,2,h-3,"a97fe1")
			r(x-6+k*4,y-h,2,3,"f3bcff")
		return
	if seed%4!=1:return
	if terrain.code(p.x,p.y-1) in [".","g"]:return
	if p.x>0 and (terrain.code(p.x-1,p.y) in g.river.STOPS or terrain.code(p.x+1,p.y) in g.river.STOPS):return
	oval(x,y,12,3,"182a4f47")
	scenery(51,index,x,y,Color.WHITE if seed%2 else "cbebf1",bool(seed%2))

func ornaments(terrain):
	var c=terrain.c
	for decor in g.story.fields[g.zone-2].decor:
		var x=int(decor[0])*16+8
		var y=int(decor[1])*16+14
		var which=int(decor[2])
		if which in [8,13,24,25,27,28,29,31]:oval(x,y,9,3,"182a4f4c")
		if which==26:y+=roundi(sin(time*2.3+x))
		scenery(51 if which>=16 else 50,which%16,x,y)
		if which==29:glows.append([x-4,y-12])
		if which==31:
			star(x-1,y-15,GOLD if sin(time*3)>0 else CREST)
			glows.append([x,y-14])
		if which==28:
			for j in 12:r(x+6+roundi(sin(time*4-j*0.3)*j*0.5),y-3+j,2,1,"f24643" if j%4<2 else GOLD)
		if which==11:glows.append([x+5,y-13])
		if which==15:
			for k in 5:
				var dx=x-6+k*3
				var dy=y-17+posmod(int(time*38)+k*5,14)
				r(dx,dy,2,4,"f1fff9ab")
	for i in 22:
		var x=posmod(i*73+roundi(sin(time+i)*5),480)
		var y=(i*47+roundi(cos(time+i*3)*3))%260
		if index in [2,7] and sin(time*1.8+i)>-0.1:
			r(x,y,2,2,GOLD)
			glows.append([x,y])
		if index in [0,1,2] and terrain.code(x/16,y/16)=="~" and i%2:
			oval(x,y,4,2,c.leaf)
			r(x-2,y-1,4,1,c.tip)
			if not i%3:r(x,y-2,2,2,"ffa5a1")

func objects():
	if not zone_objects.has(index):
		var list=[]
		var rows=g.story.fields[g.zone-2].grid
		for y in rows.size():
			for x in rows[y].length():
				if rows[y][x] in g.river.STOPS+"#":list.append([rows[y][x],Vector2i(x,y)])
		zone_objects[index]=list
	return zone_objects[index]

func draw(feet):
	var z=g.zone
	var base=view.overworld
	var live=g.river.open(index)
	base.cache(z)
	var terrain=base.areas[z]
	var c=terrain.c
	glows.clear()
	g.ui.camera=Vector2(0,clampi(148-roundi(feet.y),-45,42))
	view.offset=g.ui.camera
	prepare_signs(feet)
	margins(terrain)
	base.field_base(z)
	for obj in objects():
		var p=obj[1]
		if obj[0]=="#":grove(p.x*16+8,p.y*16+14,p,c,terrain)
	ornaments(terrain)
	for obj in objects():
		var p=obj[1]
		var x=p.x*16+8
		var y=p.y*16+14
		var code=obj[0]
		if not live and code in "BOF":
			if code=="O":r(x-5,y-9,10,2,c.stone);r(x-6,y-7,12,1,CREST)
			if sin(time*2+x)>0.4:r(x-5,y-5,11,1,"cdf4ff99")
			continue
		match code:
			"I":
				house(x,y+10,p)
				r(x-6,y-1,12,3,"7b4232")
				r(x-5,y-1,10,2,GOLD)
				if g.ui.markers:queue_sign("馆",x,y,17,MINT if g.museum.done(z-g.db.rail.origin) else GOLD,INK,p,9)
			"N","T","Q":person(x,y,p,code)
			"W":control(x,y,p,live)
			"X","V","D","Y","U":landing(x,y,p,g.river.crossing(g,z,code)[0],code in ["X","V"])
			"F":fishing(x,y,p)
			"H":
				base.camp(x,y)
				hit(x,y,26,24,p)
				glows.append([x-11,y-6])
			"B":
				base.chest(x,y,z in g.story.chests)
				hit(x,y,19,18,p)
			"O":
				scenery(50,10,x,y)
				hit(x,y,17,21,p)
				if not g.river.stones&(1<<index):star(x+6,y-19,GOLD)
			"a","b","c":harvest(x,y,p,code,c)
			"u","v","w":
				scenery(50,14,x,y)
				hit(x,y,22,22,p)
				if g.ui.markers:queue_sign(g.river.TONES[code],x,y,26,MINT,INK,p)
	view.person(feet.x,feet.y)
	if g.grass(g.pos):base.underfoot(feet)
	view.islands.season([0,1,7,5,3,6,4,7][index],feet,c)
	view.offset=Vector2.ZERO
	view.climate(g.realm.weather(z))
	view.offset=g.ui.camera
	if g.realm.night() or index in [2,5]:
		for light in glows:
			for k in [11,7,3]:oval(light[0],light[1],k,k,"ffca5623")
	# Keep place names, lock state and interaction hints clear after nightfall.
	draw_signs()
	view.offset=Vector2.ZERO
