extends "res://view/river_signs.gd"

var index:
	get:return g.zone-g.db.monsoon.origin
var time:
	get:return view.animation_time
var placed={}
var tint=Color.WHITE
var lanterns=[]
var trails={}
const TREE=[0,1,2,1,1,3,3,3]
const SWATCH=["f9e680","fffcea","e9feff","d5f4fe","dcfcaf","ffdfc9","e0ecff","d8fff3"]

func hit(x,y,w,h,cell):
	view.port_view.hit(Vector2(x,y),w,h,cell)

func entrance(x,y,cell):
	oval(x,y,16,4,"15385577")
	r(x-11,y+1,23,1,"ccf8ee")
	scenery(130,8,x,y)
	if g.zone!=g.db.monsoon.entry:return
	hit(x,y,24,28,cell)
	if not g.ui.markers:return
	# Leave space below the raft for the trainer’s floating marker.
	var area=Rect2(view.offset+Vector2(x-81,y-16),Vector2(64,14))
	if area.position.y>=51 and area.end.y<=237:
		chip("南麓竹筏",x-81,y-16,64,"12555b",GOLD)
		g.ui.signs.append([area,cell])

func objects(t):
	if index in placed:return placed[index]
	var data=g.story.fields[g.zone-2]
	var items=[]
	var n=0
	for j in 17:
		for i in 30:
			var code=data.grid[j][i]
			var p=Vector2i(i,j)
			var seed=t.sample(i,j)
			if code=="l":
				items.append([code,p,int(data.props[n][0]),int(data.props[n][1])])
				n+=1
			elif code in g.monsoon.STOPS:items.append([code,p])
			elif code=="#" and j>1 and i in range(1,29):
				if data.grid[j-1].substr(i-1,3)!="###" or t.code(i,j-2)!="#":continue
				if seed%7==0 or (j==2 and i%2==1):items.append(["l",p,131,TREE[index]])
	placed[index]=items
	return items

func crossing(x,y,pt,code):
	var link=g.monsoon.crossing(g,g.zone,code)
	if not link:return
	var dest=link[0]
	var locked=g.post.gate(g,dest)!=""
	var returning=dest==g.db.monsoon.entry
	var west=pt.x<6
	oval(x,y,10,3,"17293f66")
	scenery(130 if returning else 132,8 if returning else 0,x,y,tint*Color("a7a4ce") if locked else tint,west)
	hit(x,y,24,27,pt)
	if not locked:lanterns.append([x,y-18])
	if g.ui.markers:
		queue_sign(g.db.d.zones[dest].name,x,y,46,"474355" if locked else "184c4f",FADED if locked else GOLD,pt,9)
	if returning:return
	var dir=Vector2i.UP if pt.y<=2 else Vector2i.DOWN if pt.y>=14 else Vector2i.LEFT if west else Vector2i.RIGHT
	for a in range(-3,4):
		var p=Vector2i(x,y-9)+dir*(2-absi(a))+Vector2i(dir.y,dir.x)*a
		r(p.x-1,p.y-1,4,4,"202843")
	for a in range(-3,4):
		var p=Vector2i(x,y-9)+dir*(2-absi(a))+Vector2i(dir.y,dir.x)*a
		r(p.x,p.y,2,2,FADED if locked else "fff0a6")

func actor(x,y,pt,code):
	var m=g.monsoon
	var npc=g.db.d.rain_crew[index*3+"NQT".find(code)]
	view.actors.actor(x,y,true,"",-1,npc)
	hit(x,y,17,27,pt)
	if not g.ui.markers:return
	var finale=index==m.jobs.size()-1 and m.open(index) and not m.ending
	if code=="N" and (not m.met&(1<<index) or finale):
		queue_sign("放雨" if finale else "!",x,y,26 if finale else 15,GOLD,INK,pt,9)
	elif code=="Q" and m.open(index) and m.jobs[index]<3:
		var task=g.db.monsoon.task+1+index
		var ready=m.jobs[index] and m.objective(g,task)[1]=="Q"
		queue_sign("交付" if ready else "?",x,y,26 if ready else 15,MINT,INK,pt,9)
	elif code=="T" and g.zone not in g.realm.defeated:
		queue_sign("战",x,y,16,"ff9384",INK,pt,9)

func show_object(obj,t,feet):
	var code=obj[0]
	var p=obj[1]
	var x=p.x*16+8
	var y=p.y*16+14
	var height=47 if code=="I" else 36 if code=="l" else 26 if code not in ["a","b","c","B"] else 16
	var behind=y>feet.y and y-feet.y<height and absf(feet.x-x)<(26 if code=="I" else 16)
	tint=Color("ffffff73") if behind else Color.WHITE
	var m=g.monsoon
	match code:
		"l":
			oval(x,y,9,3,"162d4d40")
			scenery(obj[2],obj[3],x,y,tint,p.x%2==1)
			if obj[3]==15 or index==3 and obj[3]==7:lanterns.append([x,y-8])
		"N","T","Q":actor(x,y,p,code)
		"X","V","Y","U","D":crossing(x,y,p,code)
		"I":
			oval(x,y,26,5,"16253e77")
			scenery(130,index,x,y+1,tint)
			hit(x,y,51,45,p)
			r(x-7,y,14,3,"70404a")
			r(x-6,y,12,1,"f9bd74")
			lanterns.append([x,y-13])
			if g.ui.markers:queue_sign(g.port.NAMES[g.zone],x,y,55,"175866",MINT,p)
		"W":
			oval(x,y,14,3,"13294f55")
			scenery(130,8+index,x,y,tint)
			hit(x,y,30,31,p)
			if g.ui.markers:queue_sign("已接通" if m.open(index) else "织径",x,y,37,"2d565d" if m.open(index) else GOLD,PAPER if m.open(index) else INK,p)
			if m.open(index):
				r(x-1,y-32,2,10,"814440")
				for j in 9:
					var dy=roundi(2*sin(time*3+j*0.38))
					r(x+j,y-33+dy,1,5,"f58567")
					r(x+j,y-31+dy,1,1,GOLD)
				lanterns.append([x,y-12])
		"K":
			oval(x,y,10,3,"182e5355")
			scenery(132,2,x,y,tint)
			hit(x,y,24,25,p)
			var avail=m.jobs[index]==3 and not m.bonded(g,index)
			if avail:star(x+6,y-26+roundi(sin(time*4)),GOLD)
			if g.ui.markers:queue_sign("望镜",x,y,26,"254379",GOLD if avail else PAPER,p)
		"O":
			oval(x,y,9,3,"16364e55")
			scenery(134,8+index,x,y,tint)
			hit(x,y,23,24,p)
			if g.ui.markers and m.jobs[index]==1:
				var a=m.objective(g,g.db.monsoon.task+1+index)
				if a[1]=="O":queue_sign("调查",x,y,26,MINT,INK,p)
		"a","b","c":
			var item=g.db.d.items[g.db.d.slopes[index].material]
			if not g.work.remaining(g,item.value-1,code):
				oval(x,y,8,3,"20304388")
				scenery(132,8+index,x,y,tint)
				if sin(time*2+x)>-0.1:star(x+4,y-16,GOLD)
			else:oval(x,y-2,4,2,t.c.shade)
			hit(x,y,16,17,p)
		"H":
			scenery(132,6,x,y,tint)
			hit(x,y,29,26,p)
			lanterns.append([x,y-13])
			if g.ui.markers:queue_sign("营地",x,y,25,"374f77",PAPER,p)
		"B":
			view.overworld.chest(x,y,g.zone in g.story.chests)
			hit(x,y,21,20,p)

func meadows(t):
	var wind=g.realm.weather(g.zone)=="风"
	for pt in t.blades:
		var s=pt.z
		var i=pt.x/16
		var j=pt.y/16
		var phase=t.sample(i,j,5)
		var x=pt.x+8+s%5-2
		var y=pt.y+15-phase%4
		var color=Color(SWATCH[index]).lerp(Color.WHITE,(phase%11)/10.0)
		if s%6==0:color=color.lerp(Color("b4caca"),0.33)
		var sway=roundi(sin(time*2.8+pt.x*0.059+pt.y*0.05)) if wind and g.ui.motion else 0
		scenery(134,index,x+sway,y,color,phase%2==0)
		if s%4==0:
			var swing=roundi((2 if wind else 1)*sin(time*2.4+pt.x*0.08+pt.y*0.15))
			r(x+3,y-7,1,5,t.c.shade)
			r(x+3+swing,y-10,1,4,t.c.grass)
			r(x+2+swing,y-12,3,3,t.c.bloom if s%8 else t.c.tip)
			r(x+3+swing,y-13,1,2,PAPER)
		if t.code(i,j+1)!="g":
			r(pt.x+1+s%4,pt.y+15,5,1,t.c.shade)
			r(pt.x+9,pt.y+13,4,1,t.c.grass)

func migration(t,walkers):
	var book=g.monsoon
	if not book.open(index):return
	var night=g.realm.night()
	var row=book.Migration.current(g.db,index,night)
	if not trails.has(row.id):trails[row.id]=book.Migration.trace(row,t.grid)
	var route=trails[row.id]
	var clock=time*1000.0/row.step_ms+(route.size()-1)*0.56
	var together=book.ending==(2 if night else 1)
	for k in (2 if together else 1):
		var pose=book.Migration.position_at(route,clock,k*1.6)
		walkers.append([pose[0].y,row,k,pose])

func walker(entry,t,feet):
	if entry.size()==1:
		player(feet)
		return
	var row=entry[1]
	var k=entry[2]
	var pose=entry[3]
	var family=row.species
	var sprite=view.sprite(family)
	if not sprite:return
	var ground=pose[0].round()
	var x=int(ground.x)
	var y=int(ground.y)
	var fly=row.motion=="飞"
	var swim=row.motion=="游"
	var opacity=clampf((feet.distance_to(ground)-6.0)/13.0,0.15,1.0)
	if swim:
		oval(x,y-2,10-k,3,"bcefee78")
		r(x-8,y-2,15,2,t.c.water)
	else:oval(x,y-1,7-2*k,2,"1d36465b")
	var bounce=pose[2] if g.ui.motion else 0
	var lift=roundi(6+1.8*sin(time*4.3-k)) if fly else roundi(bounce*(3 if row.motion=="蹦" else 1))
	var w=22-4*k
	var high=roundi(view.footing(sprite)*w/80.0)
	var flip=bool(g.db.d.spirits[family].faces_right)==pose[1]
	var point=view.offset+Vector2(x-w/2,y-high-lift)
	var box_size=Vector2(-w if flip else w,w)
	var rim=view.rim(sprite)
	for d in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT]:
		view.draw_texture_rect(rim,Rect2(point+d,box_size),false,Color(1,0.97,0.84,0.55*opacity))
	view.draw_texture_rect(sprite,Rect2(point,box_size),false,Color(1,1,1,opacity))
	if swim:
		r(x-6,y-3,13,2,t.c.water)
		r(x-4,y-4,6,1,"dbffff")
		r(x+3,y-1,3,1,"dcfbff")
	if g.ui.motion and g.realm.night() and sin(time*4.5-row.id-k)>0.5:star(x+7,y-lift-11,"fff1a0")

func air(t):
	if g.realm.night():
		for lamp in lanterns:
			oval(lamp[0],lamp[1],13,12,"ffba4830")
			oval(lamp[0],lamp[1],7,6,"ffbe5c48")
			r(lamp[0]-1,lamp[1]-1,3,3,"fffabb")
	if not g.ui.motion:return
	for i in 18:
		var drift=sin(i*0.9+time*1.6)
		var falling=index in [0,1,2,6,7]
		var x=posmod(i*83+roundi(time*6 if falling else 0)+roundi(6*drift),480)
		var y=posmod(i*37+int(time*(12 if falling else -8)),262)
		if index==3 or g.realm.night():
			if drift>0.25:star(x,y,"ffe681")
		elif index==2:
			r(x,y,3,2,"ffb7c8")
			r(x+2,y-1,2,2,"fff3e7")
		elif index==5:
			r(x,y,2,2,GOLD)
		elif index in [6,7]:r(x,y,4,1,"f7ffff")
		else:
			r(x,y,3,2,t.c.tip)
			r(x+2,y-1,2,2,t.c.leaf)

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
	meadows(terrain)
	var walkers=[[feet.y]]
	migration(terrain,walkers)
	walkers.sort_custom(func(a,b):return a[0]<b[0])
	lanterns.clear()
	for obj in objects(terrain):
		while walkers and obj[1].y*16+14>walkers[0][0]:
			walker(walkers.pop_front(),terrain,feet)
		show_object(obj,terrain,feet)
	for entry in walkers:walker(entry,terrain,feet)
	view.offset=Vector2.ZERO
	view.climate(g.realm.weather(z))
	view.offset=g.ui.camera
	air(terrain)
	draw_signs()
	view.offset=Vector2.ZERO
