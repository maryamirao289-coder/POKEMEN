extends "res://view/painter.gd"
const Marina=preload("res://view/marina.gd")
const Cavern=preload("res://view/cavern.gd")
const Coast=preload("res://view/coast.gd")
const WHEAT="ffd38f"
const WOOD="88473b"
const DEEP="273654"
const BREEZE="8de5d6"
var areas={}
var textures={}
var time:
	get:return g.t if g.ui.motion else 0.0

func source(id):return Cavern if id in [4,5,8] else Marina if id in [3,6] else Coast

func cache(id):
	if id in areas:return
	var layer=source(id).new()
	layer.setup(g.port.maps[str(id)],g.db.d.harbor[id])
	textures[id]=ImageTexture.create_from_image(layer.build())
	layer.img=null
	areas[id]=layer

func water(data):
	for v in data.swells:
		var phase=sin(v.z+time*1.7)
		if phase<-0.48:continue
		var x=v.x+roundi(3*phase)
		var y=v.y+roundi(cos(time+v.z)*2)
		var col=data.teal.lerp(data.white,0.2+phase*0.24)
		r(x-4,y,5+v.z%4,1,col)
		r(x+2,y-1,4,1,col)
		if v.z%4==0:r(x-2,y+2,3,1,col)
		if phase>0.84 and v.z%5==1:star(x,y,"97f3e8")
	for p in data.surf:
		var a=cos(time*2+p.x*0.13+p.y*0.23)
		if a>0.41:r(p.x-1,p.y+roundi(a),3,1,"fffbd7")
		if a>0.95:r(p.x+2,p.y-2,2,1,"dafef4")
	for p in data.glints:
		if sin(time*2+p.z)>0.76:star(p.x,p.y,GOLD)

func hit(pos,w,h,dest=null):
	var cell=Vector2i(pos/16) if dest==null else dest
	g.ui.signs.append([Rect2(view.offset+pos-Vector2(w/2,h),Vector2(w,h+4)),cell])

func draw(feet,id):
	cache(id)
	var data=areas[id]
	view.offset=g.ui.camera
	view.draw_texture(textures[id],view.offset-Vector2(0,data.PAD))
	if id in [4,5,8]:
		cavern(data,feet,id)
		return
	water(data)
	if id in [3,6]:
		marina(data,feet,id)
		return
	if id==11:
		for spot in [Vector2i(38,89),Vector2i(260,200),Vector2i(328,103),Vector2i(150,65)]:
			buoy(spot.x,spot.y)
		for j in 4:
			gull(30+posmod(int(time*7)+52*j,398),54+j%2*8+roundi(6*sin(time*1.6+j)))
	if id>=12:
		for x in [198,266]:view.lamp(x,207)
		for j in 7:
			var x=223+j%2*6
			var y=111+j*13
			oval(x,y,4,2,"d0a07b" if id==12 else "857196")
			r(x-2,y-2,5,2,"f5cd9f")
			oval(240-j%2*5,y+5,3,2,"b88a78" if id==12 else "665e8e")
			r(238-j%2*5,y+3,4,2,"ffe0af")
		if id==12:
			for a in [[132,98],[315,139],[127,175]]:
				for i in 4:
					var v=Vector2(a[0]+i*7,a[1]+i%2*3)
					r(v.x,v.y-8,1,8,"326a50")
					r(v.x-1,v.y-6,2,1,"a0cc61")
					r(v.x-2,v.y-9,5,3,PAPER if i%2==0 else "ffa65d")
					r(v.x-1,v.y-10,3,5,"fff0a4")
		else:
			for i in 12:
				var x=261+posmod(i*39+floori(time*8),84)
				var y=90+posmod(i*37-floori(time*10),53)
				if sin(time+i)>0:r(x,y,1,3,"ffefa6")
	if id==7:
		boat(72,173,false)
		for p in [Vector2i(202,84),Vector2i(335,101),Vector2i(159,162)]:
			r(p.x-2,p.y,6,1,"da9871")
			r(p.x-3,p.y-1,4,1,"fff2c0")
	for f in data.features:
		var kind=f[0]
		var x=f[1]
		var y=f[2]
		match kind:
			"A","B","X":
				if id==7:
					door(x,y,"返")
				else:
					var s="帆羽岛" if kind=="A" else "雷礁岛" if kind=="B" else "返航"
					view.pier_sign(x,y-7,s)
					hit(Vector2(x,y),30,23)
			"F":
				fishing_hole(x,y)
				hit(Vector2(x,y),32,37)
			"L":
				lighthouse(x,y,light_active(id))
				hit(Vector2(x,y),28,55)
			"Q":
				mail(x,y,g.sea.flags&(4<<(id-12)))
				hit(Vector2(x,y),21,30)
			"H":
				view.overworld.chest(x,y,g.port.has(1<<(id-1)))
				hit(Vector2(x,y),22,17)
			"W":
				flag(x,y,g.port.survey&512)
				hit(Vector2(x,y),19,26)
	if id==11:boat(feet.x,feet.y,true)
	else:view.person(feet.x,feet.y)
	view.offset=Vector2.ZERO
	view.climate(g.realm.local_weather(g))
	if id>=12 and g.realm.night():
		for x in [198,266]:view.glow(x,189+g.ui.camera.y,GOLD)
	if id>=12 and light_active(id):beam(232,40+g.ui.camera.y)

func light_active(id):
	if id==3:return g.port.has(16)
	return bool(g.sea.flags&(1<<(id-12)))

func buoy(x,y):
	var bob=roundi(sin(time*3+x))
	y+=bob
	oval(x,y+1,7,2,"22669e")
	r(x-2,y-8,5,10,DEEP)
	r(x-2,y-8,5,7,"eb6251")
	r(x-2,y-5,5,2,PAPER)
	r(x-3,y-2,7,2,"cf5b49")
	r(x-4,y+1,6,1,BREEZE)
	r(x+4,y+2,4,1,BREEZE)

func gull(x,y):
	for d in [-1,1]:
		for i in 4:
			var height=roundi(sin(time*5+x*0.01)*i*0.85)
			r(x+d*i,y-height,2,1,"465982")
			r(x+d*i,y-height-1,2,1,PAPER)
	r(x-1,y,3,1,PAPER)

func mail(x,y,taken):
	var red="4c9383" if taken else "d74a43"
	oval(x,y,10,3,"845b5966")
	r(x-2,y-21,5,22,"704149")
	r(x-1,y-11,2,11,"db8655")
	r(x-8,y-21,17,15,DEEP)
	r(x-6,y-23,13,17,DEEP)
	r(x-7,y-20,15,12,red)
	r(x-6,y-22,13,4,red)
	r(x-7,y-20,15,2,"76d6b1" if taken else "ff885f")
	r(x-5,y-16,11,3,"722f41")
	r(x-5,y-16,11,1,PAPER)
	r(x+8,y-26,2,14,DEEP)
	r(x+9,y-26,5,4,"71e2bc" if taken else GOLD)
	if not taken:
		r(x-4,y-14,9,6,PAPER)
		for i in 4:
			r(x-4+i,y-14+i,2,1,"d79562")
			r(x+3-i,y-14+i,2,1,"da975f")
		if sin(time*4)>0:star(x-6,y-25,GOLD)

func flag(x,y,done):
	oval(x,y,7,2,DEEP)
	r(x-3,y-6,7,6,"966147")
	r(x-2,y-27,4,25,DEEP)
	for i in 6:r(x-1,y-26+i*4,2,4,PAPER if i%2 else "e66449")
	r(x-1,y-27,2,1,GOLD)
	for i in 6:
		var dy=roundi(sin(time*4+i)*1.0)
		r(x+i*2,y-26+dy,2,8-i,"5ab999" if done else "e7544c")
		r(x+i*2,y-26+dy,2,1,GOLD if not done else MINT)

func door(x,y,s):
	oval(x,y,12,3,DEEP)
	for i in 4:
		r(x-8,y-12+i*4,17,4,INK)
		r(x-7,y-12+i*4,15,2,"f2dba8")
	view.marker(x,y-13,s,PAPER)
	hit(Vector2(x,y),19,31)

func lighthouse(x,y,lit):
	var red="d85745"
	var base="ffe5bd"
	oval(x+2,y,18,5,"50365760")
	oval(x,y-1,15,4,DEEP)
	oval(x,y-4,14,4,"82707b")
	for h in 27:
		var w=11-h/8
		var bound=red if h/7%2 else base
		r(x-w-1,y-h-5,w*2+3,1,DEEP)
		r(x-w,y-h-5,w*2+1,1,bound)
		r(x+w-4,y-h-5,5,1,Color(bound).darkened(0.16))
		r(x-w+1,y-h-5,3,1,Color(bound).lightened(0.36))
	r(x-4,y-14,9,11,WOOD)
	r(x-3,y-16,7,12,WOOD)
	r(x-2,y-15,5,11,"64354a")
	r(x+1,y-10,1,2,GOLD)
	r(x-1,y-26,5,6,INK)
	r(x,y-25,3,4,BREEZE)
	r(x-12,y-35,25,4,DEEP)
	r(x-12,y-35,25,1,WHEAT)
	r(x-8,y-46,17,11,DEEP)
	r(x-6,y-45,13,10,"ffb94f" if lit else "447e95")
	if lit:
		oval(x,y-40,4,5,"fff78e")
		r(x-1,y-43,3,7,PAPER)
	else:r(x-5,y-44,4,7,"71b5cc")
	for d in [-1,1]:
		r(x+d*11,y-40,1,6,DEEP)
		r(x+d*7-2,y-40,6,1,DEEP)
		r(x+d*5,y-45,1,10,WOOD)
	for j in 6:
		r(x-j*2,y-51+j,4*j+1,2,DEEP)
		r(x-j*2+1,y-51+j,4*j-1,1,red if j>1 else WHEAT)
	r(x-1,y-55,2,5,INK)
	r(x-1,y-55,3,2,GOLD)
	if not lit and g.ui.markers and sin(time*3)>-0.3:star(x+3,y-41,GOLD)

func beam(x,y):
	view.glow(x,y,GOLD)
	var angle=-0.18+0.18*sin(time*0.9)
	var direction=1 if cos(time*0.5)>0 else -1
	for i in 46:
		var h=2+i/4
		var dx=x+i*5*direction
		var dy=y+i*angle*5
		r(dx,dy-h,5,h*2+1,Color(1,0.94,0.6,(1.0-i/46.0)*(0.3 if g.realm.night() else 0.12)))
		if i%3==1:r(dx,dy,4,1,"fbe69955")

func fishing_hole(x,y):
	var depth=y-2
	oval(x,depth+1,17,8,"52cacd")
	oval(x,depth,16,7,"cffff2")
	oval(x,depth,15,6,"298bb2")
	for i in 3:
		var f=time*1.9+i*2
		var d=1 if cos(f)>0 else -1
		var u=x+roundi(9*sin(f))
		var v=depth+roundi(3*cos(f))
		oval(u,v,3,1,"17497a")
		r(u-d*3-1,v-1,2,3,"15466b")
		r(u,v-1,2,1,"63e6de")
	for i in 3:r(x-9+i*8,depth+6-i%2,4,1,PAPER)
	if g.ui.markers and (g.realm.room!=11 or g.pos.distance_to(Vector2i(x/16,y/16))>1.1):view.marker(x,y-13,"钓",GOLD)
	if sin(time*3)>0:star(x+12,depth-6,PAPER)

func boat(x,y,player):
	var dir=g.face if player else Vector2i.RIGHT
	var bob=roundi(sin(time*2+x*0.02)*1.4)
	var wide=16 if player else 23
	if player:
		for i in 8:
			var n=posmod(roundi(time*26)+i*5,38) if g.moving and g.ui.motion else i*2
			if not g.moving and i>3:continue
			for side in [-1,1]:
				var u=x-dir.x*n+dir.y*side*(6+n/4)
				var v=y-dir.y*n+dir.x*side*(5+n/5)
				r(u-2,v+2,4,1,"d5fff1" if i%2 else "8cdfe0")
	y+=bob
	oval(x,y+2,wide+3,5,"1e5a87")
	oval(x,y+2,wide+1,4,"74c7c8")
	for j in 9:
		r(x-wide+j,y-6+j,wide*2-j*2+1,1,[DEEP,WHEAT,"ee9d60",WOOD,"d26245","e4784f",WOOD,"6b3743",DEEP][j])
	r(x-wide+2,y-8,wide*2-3,2,"6e3d46")
	r(x-wide+3,y-8,wide*2-6,1,WHEAT)
	var h=33 if player else 43
	r(x-2,y-h,3,h-8,DEEP)
	r(x-1,y-h,1,h-8,WHEAT)
	var d=-1 if dir.x<0 else 1
	for i in range(0,h-13):
		var w=2+(i*(wide-4))/(h-13)
		var y0=y-h+5+i
		r(x+(1 if d==1 else -1-w),y0,w,1,PAPER if i<h-18 else "e96646")
		r(x+w*d,y0,1,1,"f9ba82" if i<h-18 else WOOD)
		if i>2:
			var w2=1+w*2/3
			r(x+(-3-w2 if d==1 else 2),y0,w2,1,"ffe4a9" if i<h-16 else "e7a859")
	if player:
		star(x+d*4,y-17,"e39630")
		r(x+(-10 if d==1 else 7),y-10,4,3,"df6037")
	for j in 6:
		r(x+d*j*2,y-h-2+int(sin(time*4+j*0.6)),2,5-j/2,"ee5a4c")
	for i in 5:r(x-wide+i*wide/2,y+6+i%2*2,4,1,"85e9dc")

func cavern(data,feet,id):
	if id==8:vault()
	for p in data.veins:
		if sin(time*1.5+p.z)>0.67:r(p.x-1,p.y-1,3,1,data.c.tip)
	for p in data.glints:
		if sin(p.z+time*1.8)>0.8:star(p.x,p.y,data.c.tip)
	for p in data.waterline:
		var t=fposmod(time*0.6+p.z*0.13,1.0)
		if t<0.5:r(p.x,p.y-8+roundi(t*14),1,2,"beffff")
		elif t<0.9:
			var radius=roundi((t-0.5)*10)
			r(p.x-radius,p.y,2,1,"dcffff")
			r(p.x+radius,p.y,2,1,"dcffff")
	var candles=[]
	for a in data.features:
		var code=a[0]
		var x=a[1]
		var y=a[2]
		match code:
			"X","D":door(x,y,"下" if code=="D" else "返")
			"1","2","3":
				var lit=g.port.has(1<<(int(code)-1))
				beacon(x,y,lit,code)
				if lit:candles.append(Vector2(x,y-13))
			"H","K","b":
				var done=g.port.has(8 if code=="K" else 256 if code=="b" else 1<<(id-1))
				view.overworld.chest(x,y,done)
				if code=="K" and not done:
					oval(x,y-7,4,4,DEEP)
					oval(x,y-8,3,3,"7ce6e8")
					r(x-1,y-10,2,2,PAPER)
				if not done and g.ui.markers:view.glow(x,y-11,GOLD)
				hit(Vector2(x,y),21,18)
			"O","P":
				var taken=g.port.survey&(64 if code=="O" else 128)
				ore(x,y,taken,code=="P")
				hit(Vector2(x,y),19,21)
			"V":
				# The sealed chamber only reveals the rune when all three
				# guide lamps are lit. It remains inspectable before that.
				var known=g.port.count_lights()==3
				for k0 in range(-6,7):
					var u=absi(k0)
					r(x+k0,y-3-u,1,1,"bd96ed" if known else "66517e")
					r(x+k0,y-15+u,1,1,"78509a" if not known else "dfc1fd")
				if known:
					view.glow(x,y-9,"c79bff")
					if g.ui.markers:view.marker(x,y-16,"库",MINT)
				elif sin(time*2)>0.3:star(x,y-9,"d9a6ff")
				hit(Vector2(x,y),18,26)
			"Y":
				var open=bool(g.port.survey&2)
				r(x-9,y-19,19,21,DEEP)
				for k0 in 3:
					r(x-7+k0*5,y-17,4,17,"97553b")
					r(x-7+k0*5,y-17,1,17,WHEAT)
				r(x-10,y-19,21,4,WOOD)
				r(x-10,y-19,21,1,WHEAT)
				r(x-9,y-5,19,3,"57728a")
				r(x-3,y-14,7,6,INK)
				r(x-2,y-13,5,4,MINT if open else "ee6556")
				if g.ui.markers:view.marker(x,y-20,"升",MINT if open else PAPER)
				hit(Vector2(x,y),22,36)
			"r","a":
				var stone=code=="r"
				oval(x,y,8,2,DEEP)
				r(x-6,y-13,13,14,INK)
				r(x-4,y-15,9,15,INK)
				r(x-5,y-12,11,12,"9babb6" if stone else "ffe3a8")
				r(x-4,y-14,9,2,"c0ced0" if stone else PAPER)
				for k0 in 3:r(x-3,y-10+k0*3,6-k0%2*2,1,"485679" if stone else WOOD)
				star(x+4,y-11,"dff6e2")
				hit(Vector2(x,y),15,19)
	view.person(feet.x,feet.y)
	var center=feet+view.offset
	view.offset=Vector2.ZERO
	for p in candles:
		p+=g.ui.camera
		oval(p.x,p.y,17,13,"88ffff18")
	# Dust particles and small shafts of light at the cavern entrances.
	for j in 21:
		var px=posmod(j*73+id*13,475)
		var py=fposmod(297-(time*(2+j%5)+j*47),284)
		var c=data.c.bloom.lerp(data.c.tip,0.67)
		if sin(time*2+j)>0.35:r(px,py,1+(j%2),1,Color(c,0.6))
	for i in 6:
		var wide=7-i
		var alpha=0.012+0.024*i
		r(0,52+i*wide,480,wide,Color("151430",alpha))
		r(0,244-(i+1)*wide,480,wide,Color("151430",alpha))
		r(i*wide,52,wide,192,Color("151430",alpha))
		r(480-(i+1)*wide,52,wide,192,Color("151430",alpha))
	if id==5:oval(center.x,center.y-8,24,18,"edccc616")

func ore(x,y,done,cold):
	oval(x,y,9,3,DEEP)
	if done:
		r(x-6,y-2,12,2,"8293a3")
		r(x-2,y-3,5,2,"53667e")
		return
	var shade="268cd5" if cold else "da7736"
	var inner="66e8ff" if cold else GOLD
	for d in [-1,1,0]:
		var h=18 if d==0 else 10
		for j in h:
			var u=x+d*5+(j/5)*d
			r(u-2,y-j,5,1,INK)
			r(u-1,y-j,3,1,shade)
			r(u-1,y-j,2,1,inner)
			if j>2:r(u,y-j,1,1,PAPER)
		r(x+d*5+h/5*d-1,y-h,3,2,inner)
		r(x+d*5+h/5*d,y-h-2,1,4,PAPER)
	view.glow(x,y-14,inner)

func beacon(x,y,lit,number):
	oval(x,y+1,9,3,DEEP)
	r(x-5,y-9,11,10,WOOD)
	r(x-3,y-9,7,8,"c18458")
	r(x-7,y-12,15,5,DEEP)
	r(x-7,y-11,15,2,WHEAT)
	r(x-5,y-19,11,8,INK)
	r(x-4,y-17,9,6,"4fbac7" if lit else "c08339")
	if lit:
		view.glow(x,y-16,"64f5ed")
		for d in range(-2,3):
			var h=roundi(4+sin(time*8+d)*2.0-abs(d))
			r(x+d,y-16-h,1,h+4,MINT)
			r(x+d,y-13-h,1,h,PAPER)
	else:r(x-1,y-15,3,3,"ffdb91")
	if g.ui.markers:view.marker(x,y-21,"亮" if lit else number,MINT if lit else GOLD)
	hit(Vector2(x,y),17,39)

func vault():
	for x in [144,352]:
		for y in [109,157,205]:
			oval(x,y,20,5,"402946")
			r(x-14,y-35,29,36,"573956")
			r(x-11,y-34,23,32,"976678")
			r(x-8,y-33,5,30,"c79697")
			r(x+6,y-33,5,30,"79506b")
			for yy in [y-37,y-8]:
				r(x-17,yy,35,7,DEEP)
				r(x-16,yy+1,33,4,"d88f59")
				r(x-15,yy+1,31,2,GOLD)
			r(x-4,y-23,9,10,WOOD)
			star(x,y-18,GOLD)
			view.glow(x,y-18,GOLD)
	for i in 7:
		var x=184+i*16
		var y=57+roundi(4*sin(0.53*i))
		r(x,32,1,y-32,"dc9756")
		oval(x,y,6,7,"713847")
		oval(x,y-1,5,6,"e48738")
		oval(x-2,y-2,2,4,"ffd473")
		r(x-6,y+3,13,3,GOLD)
		r(x,y+6,1,6,WHEAT)
		star(x,y+10,PAPER)

func marina(data,feet,id):
	var night=g.realm.night()
	if id==3:
		view.building(10,104,112,Vector2i(6,6),"修灯铺","ffe6a4")
		view.building(11,312,112,Vector2i(19,6),"航海馆","b9ebe3")
		stall(145,80,night)
		for x in [32,90,181,298,369,444]:view.lamp(x,190)
		for a in [[42,179,25],[108,179,36],[321,179,24],[416,179,24]]:view.overworld.fence(a[0],a[1],a[2])
		mine()
		var bob=roundi(sin(time*1.9))
		scenery(12,0,87,239+bob)
		hit(Vector2(87,237),44,35,Vector2i(5,13))
		scenery(12,1,342,235-bob)
		hit(Vector2(342,233),46,39,Vector2i(17,12))
		for x in [60,136,303,386,438]:buoy(x,217+x%19)
		for i in 3:
			var xx=48+i*119
			r(xx,115,13,4,WOOD)
			r(xx-1,113,15,3,WHEAT)
			for d in 3:
				r(xx+d*4,107+d%2*2,4,6,"369762")
				star(xx+1+d*4,106+d%2*2,GOLD if d%2 else PAPER)
	for a in data.features:
		var code=a[0]
		var x=a[1]
		var y=a[2]
		match code:
			"X":
				if id==3:
					for dx in [-14,14]:
						r(x+dx-2,y-16,6,28,DEEP)
						r(x+dx,y-15,3,26,"cd7e51")
						r(x+dx-3,y-18,8,5,WHEAT)
					r(x-17,y-9,35,5,DEEP)
					r(x-17,y-9,34,2,WHEAT)
					view.pier_sign(x,y+15,"回村")
					hit(Vector2(x,y),38,20)
				else:door(x,y,"返")
			"R","S":
				var west=code=="R"
				var name="西渡口" if west else "出海"
				if west and g.post.stamps==g.db.d.isles.size() and not g.post.delivered:name="回信"
				r(x-2,y-13,4,10,WOOD)
				if g.ui.markers:
					chip(name,x-20,y-25,40,"ffda80" if west and g.badges else PAPER,INK,9)
				else:r(x-6,y-16,13,5,GOLD)
				hit(Vector2(x,y),40,25)
			"b":
				r(x-7,y-12,15,16,"633946")
				r(x-6,y-11,13,14,"c57c47")
				r(x-5,y-10,11,9,"9a573f")
				for i in 10:
					r(x-5+i,y-i-1,2,2,WHEAT)
					r(x+4-i,y-i-1,2,2,"dc9450")
				r(x-7,y-12,15,2,WHEAT)
				r(x-7,y,15,2,"e19752")
			"L":
				r(x+1,y-8,36,4,DEEP)
				r(x+1,y-8,36,1,WHEAT)
				r(x+3,y-7,34,2,WOOD)
				r(x-4,y-14,9,15,INK)
				r(x-3,y-13,7,9,WOOD)
				r(x-2,y-12,5,6,MINT if light_active(3) else GOLD)
				lighthouse(x+36,y,light_active(3))
				hit(Vector2(x+36,y),29,56,Vector2i(x/16,y/16))
			"F":
				if sin(time*3+x)>-0.4:star(x+2,y-6,PAPER)
				r(x-4,y-1,6,1,"dff1a6")
			"T":
				for j in 3:
					var v=y+5+4*j
					var xx=x-3+roundi(sin(time+j)*3)
					if night:
						oval(xx,v,6,2,"6bcfc1")
						r(xx-4,v-2,8,3,"eecd90")
					else:r(xx-2,v,8,1,"a1f1ff")
				oval(x,y-5,6,4,DEEP)
				oval(x,y-6,6,4,"69bcde")
				for dx in [-3,0,3]:r(x+dx,y-8,1,4,"c6fff4")
				if sin(time*2.3)>0:star(x-2,y-9,PAPER)
			"U":
				flag(x,y,g.port.survey&256)
				hit(Vector2(x,y),21,28)
			"H":
				view.overworld.chest(x,y,g.port.has(32))
				if not g.port.has(32):
					for k in 4:star(x-10+k*7,y-13+roundi(sin(time*2+k)*4),GOLD)
				hit(Vector2(x,y),24,26)
	if id==3:
		for i in range(4,8):
			var pos=g.port.feet(i)
			view.person(pos.x,pos.y,true,g.port.SHIRTS[i],i)
	view.person(feet.x,feet.y)
	var lift=view.offset.y
	view.offset=Vector2.ZERO
	view.climate(g.realm.local_weather(g))
	if id==3 and night:
		for x in [32,90,181,298,369,444]:
			view.glow(x,172+lift,"ffdf87")
			r(x-2,211+lift,4,1,"fedc8b")
		for x in [82,126,290,334]:
			oval(x,96+lift,13,12,"ffcd6b36")
	if id==3 and g.port.has(16):
		beam(268,212+lift)
	if id==6:
		for i in 36:
			var u=41+i*53%393+roundi(4*cos(time*0.92+i))
			var v=44+i*47%152+lift+roundi(5*sin(time+i))
			if sin(i+time*1.8)>0.5:
				oval(u,v,5,4,"fffaba20")
				star(u,v,"fff5a8")
			else:r(u,v,1,1,"fff57f")
		if night:
			for i in [-4,-3,-2,2,3,4]:view.glow(232+i*10,58+posmod(i*13,11)+lift,GOLD)

func mine():
	oval(408,84,24,5,"15244465")
	scenery(9,15,408,85)
	for i in 3:
		r(400,80+i*4,17,2,WOOD)
		r(400,80+i*4,17,1,WHEAT)
	for xx in [403,413]:
		r(xx,79,2,11,INK)
		r(xx+1,79,1,10,"c5caa6")
	hit(Vector2(408,88),45,37,Vector2i(25,4))
	view.pier_sign(446,94,"回声洞")

func stall(x,y,night):
	oval(x+24,y+34,24,3,"37283e42")
	scenery(9,13,x+24,y+33,"9c8899" if night else Color.WHITE)
	if night:
		for i in 4:r(x+6,y+15+i*3,36,2,"94563f")
		if g.ui.markers:chip("休市",x+11,y+14,28,INK,PAPER,8)
	else:
		for j in 3:
			var xx=x+8+j*12
			r(xx,y+23,6,3,["ffe5b6","f25e54","a8dc49"][j])
			r(xx+1,y+21,4,2,GOLD)
	hit(Vector2(x+24,y+33),43,31,Vector2i(10,6))
