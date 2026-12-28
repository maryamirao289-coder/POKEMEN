extends "res://view/river_signs.gd"

var index:
	get:return g.zone-g.db.tour.origin
var time:
	get:return view.animation_time
var placed={}
var lanterns=[]
var tint=Color.WHITE
var traces=[]
var last_zone=-1
var last_cell=Vector2i(-1,-1)
const GRASS_TINT=[Color.WHITE,Color("d0eeff"),Color("ffebbd"),Color("b8d3ee"),Color("d1fffd")]

func hit(x,y,w,h,cell):
	view.port_view.hit(Vector2(x,y),w,h,cell)

func entrance(x,y,cell):
	oval(x,y,17,4,"15295266")
	scenery(89,8,x,y)
	if g.zone!=g.db.tour.entry:return
	hit(x,y,34,29,cell)
	if not g.ui.markers:return
	var area=Rect2(view.offset+Vector2(x-26,y-47),Vector2(52,14))
	if area.position.y>=51 and area.end.y<=237:
		chip("极光巡演",x-26,y-47,52,"304478",GOLD)
		g.ui.signs.append([area,cell])

func objects(terrain):
	if index in placed:return placed[index]
	var data=g.story.fields[g.zone-2]
	var items=[]
	var n=0
	for y in 17:
		for x in 30:
			var code=data.grid[y][x]
			var pt=Vector2i(x,y)
			var seed=terrain.sample(x,y)
			if code=="l":
				items.append([code,pt,int(data.props[n][0]),int(data.props[n][1])])
				n+=1
			elif code in g.tour.STOPS:items.append([code,pt])
			elif code=="#" and y>1 and x in range(1,29):
				if data.grid[y-1].substr(x-1,3)!="###":continue
				if data.grid[y-2][x]!="#":continue
				if y==3 and x in [3,26] and index in [0,3,5]:
					items.append(["l",pt,89,[6,6,10,11,12,14][index]])
				elif (seed%6==0 or (y==2 and x%2==1)):
					items.append(["tree",pt,index if seed%4 else [4,6,4,7,0,2][index]])
	placed[index]=items
	return items

func crossing(x,y,pt,code):
	var dest=g.tour.crossing(g,g.zone,code)[0]
	var locked=g.post.gate(g,dest)!=""
	var icon=8 if dest==g.db.tour.entry else 10 if dest==48 else 12 if dest==51 else 15
	oval(x,y,14,4,"15245066")
	scenery(89,icon,x,y,tint*Color("b4adcc") if locked else tint)
	hit(x,y,32,28,pt)
	if not locked:lanterns.append([x,y-16])
	if g.ui.markers:
		queue_sign(g.db.d.zones[dest].name,x,y,49,"3b405d" if locked else "17486b",FADED if locked else GOLD,pt,9)
	var dir=Vector2i.UP if pt.y<=2 else Vector2i.LEFT if pt.x<15 else Vector2i.RIGHT
	for a in range(-2,3):
		var p=Vector2i(x,y-8)+dir*(1-absi(a))+Vector2i(dir.y,dir.x)*a
		r(p.x-1,p.y-1,3,3,"253151")
	for a in range(-2,3):
		var p=Vector2i(x,y-8)+dir*(1-absi(a))+Vector2i(dir.y,dir.x)*a
		r(p.x,p.y,2,2,"b5b0c9" if locked else "fffaba")

func actor(x,y,pt,code):
	var npc=g.db.d.tour_crew[index*3+"NQT".find(code)]
	view.actors.actor(x,y,true,"",-1,npc)
	hit(x,y,17,27,pt)
	if not g.ui.markers:return
	var main=not g.tour.met&(1<<index)
	var finale=index==g.tour.jobs.size()-1 and g.tour.open(index) and not g.tour.ending
	if code=="N" and (main or finale):
		queue_sign("终演" if finale else "!",x,y,26 if finale else 15,GOLD,INK,pt,9)
	elif code=="Q" and g.tour.open(index) and g.tour.jobs[index] in [0,2]:
		queue_sign("交付" if g.tour.jobs[index]==2 else "?",x,y,26 if g.tour.jobs[index]==2 else 15,MINT,INK,pt,9)
	elif code=="T" and g.zone not in g.realm.defeated:
		queue_sign("战",x,y,16,"ff9384",INK,pt,9)

func platform(x,y,pt,terrain):
	if not terrain.Snow.is_pier(terrain,pt.x,pt.y):return
	# A wider cap across the end of the ramp, moored to both piles.
	oval(x,y,15,5,"1d335f50")
	r(x-13,y-7,26,10,"543655")
	for i in 3:
		r(x-12,y-8+3*i,24,2,"bd6e4b")
		r(x-12,y-8+3*i,24,1,"f7b868")
	for dx in [-13,10]:
		r(x+dx,y-3,4,8,"563051")
		r(x+dx+1,y-2,2,6,"98524d")
		r(x+dx,y-4,4,2,"fff1ba")
	r(x-9,y+4,7,1,"c4faf6")
	r(x+4,y+5,5,1,"c4faf6")

func music(x,y,pt,code):
	var heard=g.tour.recorded(index)
	var completed=g.tour.open(index)
	var job=g.tour.jobs[index]
	oval(x,y-1,12,3,"273b6060")
	var icon=index if code=="W" else 6 if code=="K" else 8+index
	scenery(91,icon,x,y,tint)
	hit(x,y,24,24,pt)
	var title=""
	var color=GOLD
	if code=="W":
		title="首演" if not completed else "重温" if g.tour.solved(index) else "返场"
		if completed:color=MINT
	elif code=="K":
		if completed:title="回访" if heard and g.tour.ending else "" if heard else "采音"
		color="a2e8ff"
	elif job==1:
		title=g.db.d.credits[index].landmark
		color=MINT
	if title and g.ui.markers:queue_sign(title,x,y,maxi(title.length()*9+8,27),"253453",color,pt,9)
	if code=="W" or code=="K" and completed:
		var t=fposmod(time*0.72+x,1.0)
		var a=x+7+roundi(sin(t*5)*2)
		var b=y-19-roundi(t*13)
		var note=GOLD if code=="W" else MINT
		oval(a,b,2,1,"263a5a")
		r(a+1,b-6,2,7,"263a5a")
		r(a-1,b-1,3,2,note)
		r(a+1,b-6,1,6,note)
		r(a+1,b-6,3,2,note)
	elif title and sin(time*3+x)>0.2:star(x+6,y-18,PAPER)

func draw_object(obj,terrain,feet):
	var code=obj[0]
	var pt=obj[1]
	var x=pt.x*16+8
	var y=pt.y*16+14
	var height=42 if code in ["I","tree"] else 38 if code=="l" and obj[2]!=91 else 27 if code not in ["a","b","c","B"] else 17
	var half=14 if code=="l" and obj[2]==91 or code in ["a","b","c"] else 20
	var behind=y>feet.y and y-feet.y<height and absf(feet.x-x)<half
	tint=Color("ffffff68") if behind else Color.WHITE
	match code:
		"tree":
			oval(x,y,10,3,"17294954")
			scenery(90,obj[2],x,y,tint,pt.x%2==1)
		"l":
			oval(x,y,8,2,"17294954")
			scenery(obj[2],obj[3],x,y,tint)
			if obj[2]==91 and obj[3]==8:lanterns.append([x,y-19])
		"N","T","Q":actor(x,y,pt,code)
		"X","V","Y","U","D":crossing(x,y,pt,code)
		"I":
			oval(x,y,25,6,"15284f66")
			scenery(89,index,x,y+1,tint)
			hit(x,y+1,49,44,pt)
			r(x-7,y,14,3,"734963")
			r(x-6,y,12,1,GOLD)
			lanterns.append([x,y-13])
			if g.ui.markers:queue_sign(g.port.NAMES[g.zone],x,y,55,"175866",MINT,pt)
		"W","K","O":
			if code!="W":platform(x,y,pt,terrain)
			music(x,y,pt,code)
		"a","b","c":
			var item=g.db.d.items[g.db.d.venues[index].material]
			if not g.work.remaining(g,item.value-1,code):
				scenery(item.sheet,item.icon,x,y,tint)
				if sin(time*2+x)>-0.1:star(x+5,y-14,PAPER)
			else:oval(x,y-2,4,2,terrain.c.shade)
			hit(x,y,16,17,pt)
		"H":
			scenery(89,7,x,y,tint)
			hit(x,y,32,30,pt)
			lanterns.append([x,y-15])
			if g.ui.markers:queue_sign("营地",x,y,25,"374f77",PAPER,pt)
		"B":
			platform(x,y,pt,terrain)
			view.overworld.chest(x,y,g.zone in g.story.chests)
			hit(x,y,21,20,pt)

func atmosphere():
	var night=g.realm.night()
	if night or index==2:
		for light in lanterns:
			for rad in [12,8,5]:oval(light[0],light[1],rad,rad,"ffca4626")
			star(light[0],light[1],"ffdf89")
	for i in 23:
		var x=fposmod(i*137+sin(i+time)*4+time*3,486)
		var y=fposmod(i*97+time*(10+i%11),290)-10
		if index in [2,5]:
			if sin(i*61+time*2)>0.5:star(x,y,"d6fffa")
		elif index==3:
			oval(x,270-y,2+i%3,1+i%2,"fffbf099")
		elif not i%5:star(x,y,"f6ffffbc")
		else:r(x,y,2,2,"f4ffffc6")
	if index==5 and night:
		for i in 120:
			var wave=sin(time*0.83+i*0.1)
			var y=15+roundi(wave*6+sin(i*0.06-time)*5)
			var h=17+roundi(sin(time*2+i*0.2)*9)
			r(i*4,y,4,h,"65ffcc38")
			r(i*4,y+h,4,3,"70ffcc58")
			r(i*4,y+h+3,4,7,"ad80ff2a")

# Treat each grass patch as one bed. Slight offsets and sunlit clumps
# soften the tile boundaries, but every encounter cell keeps tall leaves.
func reeds(terrain):
	var c=terrain.c
	var wind=g.realm.weather(g.zone)=="风"
	for p in terrain.blades:
		var i=p.x/16
		var j=p.y/16
		var s=p.z
		var a=p.x+8+(s%3-1)
		var b=p.y+16-(s*9%4)
		var color=GRASS_TINT[s%GRASS_TINT.size()]
		scenery(90,8+index,a,b,color,s%2==1)
		if terrain.code(i,j+1)!="g":
			var drift=c.ground.lightened(0.2)
			var shadow=c.ground.lerp(c.shade,0.34)
			r(p.x,p.y+15,16,1,shadow)
			r(p.x+2+s%4,p.y+14,6,2,drift)
			r(p.x+4+s%4,p.y+13,3,1,drift)
			r(p.x+11,p.y+14,3,1,shadow)
		if s%3:continue
		var swing=roundi((2 if wind else 1)*sin(time*2.3+p.x*0.09+p.y*0.067))
		var stem=a+2
		var h=b-5
		r(stem-1,h-5,2,6,c.shade)
		r(stem+swing,h-9,1,5,c.grass)
		r(stem+swing-1,h-11,3,3,c.bloom if s%2==0 else c.tip)
		r(stem+swing,h-12,1,2,PAPER)

# Snow briefly remembers the actual steps across it. Never bridge a warp,
# a save reload or a change of district with a long line of footprints.
func footprints(terrain):
	var c=terrain.c
	if not g.ui.motion or last_zone!=g.zone or time<(traces.back()[2] if traces else 0.0):
		traces.clear()
		last_zone=g.zone
		last_cell=g.pos
	if last_cell!=g.pos:
		var delta=g.pos-last_cell
		if delta.length_squared()!=1:traces.clear()
		elif terrain.code(last_cell.x,last_cell.y)=="." and g.moving:
			traces.append([last_cell,delta,time])
			if traces.size()>12:traces.pop_front()
		last_cell=g.pos
	while traces and time-traces[0][2]>3.5:traces.pop_front()
	for mark in traces:
		var strength=1.0-smoothstep(1.2,3.5,time-mark[2])
		var shadow=c.ground.lerp(c.shade,strength*0.48)
		var rim=c.ground.lightened(strength*0.45)
		var step=mark[1]
		for side in [-1,1]:
			var spot=mark[0]*16+Vector2i(8,11)+side*(step*3+Vector2i(step.y,-step.x)*2)
			r(spot.x-1,spot.y-1,2+absi(step.x),2+absi(step.y),shadow)
			r(spot.x-1,spot.y+1+absi(step.y),2,1,rim)

func player(feet):
	view.person(feet.x,feet.y)
	if g.grass(g.pos):view.overworld.underfoot(feet)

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
	reeds(terrain)
	footprints(terrain)
	lanterns.clear()
	var drawn=false
	for obj in objects(terrain):
		if not drawn and obj[1].y*16+14>feet.y:
			drawn=true
			player(feet)
		draw_object(obj,terrain,feet)
	if not drawn:player(feet)
	view.offset=Vector2.ZERO
	view.climate(g.realm.weather(z))
	view.offset=g.ui.camera
	atmosphere()
	draw_signs()
	view.offset=Vector2.ZERO
