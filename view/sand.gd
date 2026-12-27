extends "res://view/river_signs.gd"
var time:
	get:return view.animation_time
var index:
	get:return g.zone-g.db.sand.origin
var data={}
var lamps=[]

func hit(x,y,w,h,cell):
	view.port_view.hit(Vector2(x,y),w,h,cell)

func entrance(x,y,cell):
	oval(x,y,17,4,"45233666")
	scenery(71,8,x,y)
	if g.zone!=g.db.sand.entry:return
	hit(x,y,34,31,cell)
	if g.ui.markers:
		var area=Rect2(view.offset+Vector2(x-26,y-47),Vector2(52,14))
		if area.position.y>=51 and area.end.y<=237:
			chip("逐星沙海",x-26,y-47,52,"653847",GOLD)
			g.ui.signs.append([area,cell])

func objects():
	if index not in data:
		var items=[]
		var rows=g.story.fields[g.zone-2].grid
		var props=g.story.fields[g.zone-2].props
		var n=0
		for y in 17:
			for x in 30:
				var code=rows[y][x]
				var pt=Vector2i(x,y)
				if code=="l":
					items.append([code,pt,int(props[n][0]),int(props[n][1])])
					n+=1
				elif code in g.sand.STOPS:items.append([code,pt])
				elif code=="#" and x in range(1,29) and y>1:
					var seed=(x*7919+y*1049+index*37)%29
					if rows[y-1][x]!="#" or rows[y-2][x]!="#":continue
					if rows[y-1][x-1]!="#" or rows[y-1][x+1]!="#":continue
					if y in [3,4] and x%7==index%7:items.append(["house",pt,(index+x)%4])
					elif seed%6==0:items.append(["tree",pt,index])
					elif seed%4==0:items.append(["tree",pt,8+index])
		data[index]=items
	return data[index]

func neighbor(x,y,pt,code):
	var npc=g.db.d.sand_crew[index*3+"NQT".find(code)]
	view.actors.actor(x,y,true,"",-1,npc)
	hit(x,y,17,27,pt)
	if not g.ui.markers:return
	var text=""
	var tint=GOLD
	match code:
		"N":
			if not (g.sand.met&(1<<index)) or (not index and g.sand.count(g.sand.opened)==g.sand.jobs.size() and not g.sand.ending):text="!"
		"Q":
			if g.sand.jobs[index]==0:text="?" if not g.sand.open(index) else "复原"
			tint=MINT
		"T":
			if not g.zone in g.realm.defeated:text="战"
			tint="ff9976"
	if text:queue_sign(text,x,y,27 if text.length()>1 else 15,tint,INK,pt,9)

func gate(x,y,pt,code):
	var dest=g.sand.crossing(g,g.zone,code)[0]
	var lock=g.post.gate(g,dest)!=""
	oval(x,y,10,3,"45233666")
	if dest==g.db.sand.entry:
		scenery(71,8,x,y)
		hit(x,y,32,29,pt)
	else:
		scenery(71,11,x,y,"b0a5a8" if lock else Color.WHITE)
		r(x-5,y-9,10,6,"5f4051")
		var dir=Vector2i.RIGHT if code=="Y" else Vector2i.UP if code=="U" else Vector2i.DOWN if code=="D" else Vector2i.LEFT
		if pt.y<=2:dir=Vector2i.UP
		if pt.y>=14:dir=Vector2i.DOWN
		for j in range(-2,3):
			var p=Vector2i(x,y-7)+dir*(1-absi(j))+Vector2i(dir.y,dir.x)*j
			r(p.x,p.y,2,2,"e1b8a0" if lock else "fff49b")
		hit(x,y,21,24,pt)
	lamps.append([x,y-19])
	if g.ui.markers:queue_sign(g.db.d.zones[dest].name,x,y,45,"534254" if lock else "563142",FADED if lock else GOLD,pt,9)

func site(x,y,pt):
	var done=g.sand.open(index)
	oval(x,y,16,4,"6a332761")
	scenery(71,9,x,y)
	hit(x,y,30,24,pt)
	if g.ui.markers:queue_sign("探方" if not done else "深层" if not g.sand.solved(index) else "已拓",x,y,28,"47354a",GOLD if not done else MINT,pt)
	if not done and sin(time*2.8)>-0.3:star(x+6,y-18,"ffed9e")

func observatory(x,y,pt):
	var ready=g.sand.jobs[index]>=2
	oval(x,y,11,3,"6c3c3244")
	scenery(71,15,x,y)
	hit(x,y,22,23,pt)
	if ready:return
	var when=g.db.d.relics[index].condition
	if g.sand.jobs[index] and g.ui.markers:queue_sign(when,x,y,26,"185865",MINT,pt)
	if cos(time*3+x)>0:star(x+4,y-16,"a2fff4")

func home(x,y,pt):
	oval(x,y,25,5,"63283462")
	scenery(71,index,x,y+1)
	hit(x,y+1,51,44,pt)
	r(x-6,y-1,12,4,"743d3b")
	r(x-5,y,10,2,GOLD)
	lamps.append([x,y-15])
	if g.ui.markers:queue_sign("研究室",x,y-16,32,"205562",MINT,pt,8)

func echo_site(x,y,pt):
	var echo=g.db.d.echoes[index]
	oval(x,y-1,15,4,"4f193966")
	scenery(echo.sheet,echo.icon,x,y)
	hit(x,y,36,32,pt)
	if g.sand.open(index) and echo.icon==13 and echo.sheet==71:
		for i in 3:
			var pulse=roundi(sin(time*3+i)*2)
			r(x-5+i*4,y-6+pulse,4,2,"77d9de")
			r(x-4+i*4,y-7+pulse,3,1,"c0fffe")
	if g.sand.ending:
		var top=y-26+roundi(sin(time*2+x))
		oval(x+11,top,8,8,"422634")
		if g.sand.ending==1:
			r(x+10,top-5,2,10,"ffbb58")
			r(x+8,top-3,6,6,GOLD)
			r(x+7,top+1,8,2,"ffac55")
			r(x+9,top-2,1,2,PAPER)
		else:
			r(x+6,top-3,10,7,PAPER)
			for j in 4:
				r(x+6+j,top-3+j,2,1,"d79d65")
				r(x+14-j,top-3+j,2,1,"d79d65")
			r(x+10,top,3,2,"da6341")
		hit(x+11,top+8,16,16,pt)
	if g.ui.markers:
		queue_sign("回访" if g.sand.ending or g.sand.jobs[index]==3 else "听",x,y-2,26 if g.sand.ending or g.sand.jobs[index]==3 else 16,"51344f",MINT,pt,9)

func draw(feet):
	var z=g.zone
	var base=view.overworld
	base.cache(z)
	var terrain=base.areas[z]
	g.ui.camera=Vector2(0,clampi(150-roundi(feet.y),-47,45))
	view.offset=g.ui.camera
	prepare_signs(feet)
	view.river_view.margins(terrain)
	base.field_base(z)
	lamps.clear()
	var items=objects()
	for obj in items:
		var pt=obj[1]
		var x=pt.x*16+8
		var y=pt.y*16+14
		var code=obj[0]
		match code:
			"tree":
				oval(x,y,9,3,"43223a42")
				scenery(72,obj[2],x,y,Color.WHITE,pt.x%2==1)
			"house":scenery(74,obj[2],x,y)
			"l":
				oval(x,y,9,2,"4c24343b")
				scenery(obj[2],obj[3],x,y)
				if obj[2]==74 and obj[3]==5:lamps.append([x,y-18])
			"I":home(x,y,pt)
			"X","V","Y","U","D":gate(x,y,pt,code)
			"N","Q","T":neighbor(x,y,pt,code)
			"O":observatory(x,y,pt)
			"K":echo_site(x,y,pt)
			"W":site(x,y,pt)
			"a","b","c":
				var item=g.db.d.items[g.db.d.ruins[index].material]
				if not g.work.remaining(g,item.value-1,code):
					scenery(70,item.icon,x,y)
					if sin(time*2+x)>-0.3:star(x+6,y-14,PAPER)
				else:oval(x,y-2,5,2,terrain.c.shade)
				hit(x,y,16,17,pt)
			"H":
				scenery(71,12,x,y)
				hit(x,y,27,24,pt)
				lamps.append([x-8,y-7])
				if g.ui.markers:queue_sign("营",x,y,15,"303e58",PALE_HUE,pt)
			"B":
				if z in g.story.chests:base.chest(x,y,true)
				else:scenery(74,15,x,y)
				hit(x,y,21,20,pt)
	view.person(feet.x,feet.y)
	if g.grass(g.pos):base.underfoot(feet)
	for i in 15:
		var x=fposmod(i*49+time*(21+i*3),488)
		var y=fposmod(i*133+sin(time+i)*3,263)
		if index>=6 and sin(time*2+i*3)>0.3:star(x,y,"fff5d9")
		elif index==5:r(x,y,2,2,"fff1dd88")
		elif index==4:r(x,y,1,3,"ffb848ca")
		else:r(x,y,3+i%4,1,"fff4c06a")
	view.offset=Vector2.ZERO
	view.climate(g.realm.weather(z))
	view.offset=g.ui.camera
	if g.realm.night() or index in [6,7]:
		for light in lamps:
			for rad in [12,7,4]:oval(light[0],light[1],rad,rad,"ffd4522a")
			star(light[0],light[1],"ffdc67")
	draw_signs()
	view.offset=Vector2.ZERO
const PALE_HUE="fceabd"
