extends "res://view/terrain.gd"
# Keep silhouettes in the strip between the stat cards. The sky palette
# changes at the same times used by wildlife and scheduled meetings.
var night=false
var sunset=false
var weather=""
var node=0
var shore=false
var grove=false
var hue
var horizon
var top
var back
var near
var facing
var light
var dark
var earth
var sky_blue
var mount
const SUN=Color("fff4bb")
const MOON=Color("ffedc8")
const WHITE=Color("fffbea")

func prepare(id,palette,tint,sky):
	node=id
	z=absi(node)
	for key in palette:
		if key not in ["name","id","climate"]:c[key]=Color(palette[key])
	night=tint==2
	sunset=tint==1
	weather=sky
	shore=node in [1,4,8,9,12,13,14,20] or node<=-11
	grove=node in [0,2,7,9,11,12,14,16,19]
	hue=c.leaf if grove else c.water
	earth=c.ground
	if node in [3,5,6,10,15,17,18]:hue=c.stone
	if node<0 and shore:hue=c.water
	top=Color("172451") if night else Color("90669d") if sunset else Color("54b6e2")
	horizon=Color("9174ac") if night else Color("ffbc84") if sunset else Color("fceebc")
	if node==8:top=top.lerp(Color("92c7db"),0.18)
	if node==3:top=top.lerp(Color("fc8450"),0.46)
	top=top.lerp(hue,0.16)
	var overcast=Color("303d6c" if night else "817fa1" if sunset else "839ab1")
	if weather in ["雨","雪","雾"]:
		top=top.lerp(overcast,0.65)
		horizon=horizon.lerp(overcast.lightened(0.2),0.51)
	back=top.lerp(horizon,0.62).lerp(hue,0.26)
	near=back.lerp(c.leaf if grove else c.stone,0.52)
	mount=near.lerp(c.bark,0.42)
	light=MOON if night else SUN
	dark=Color("2a335e")
	sky_blue=c.water.lerp(top,0.25)
	if sunset:earth=earth.lerp(Color("e79e7b"),0.31)
	if night:
		earth=earth.lerp(dark,0.58)
		back=back.lerp(dark,0.45)
		near=near.lerp(dark,0.54)
		sky_blue=sky_blue.lerp(dark,0.54)
		mount=mount.lerp(dark,0.32)
	facing=earth.lerp(c.trail,0.34).lightened(0.16)

func build(paint=null):
	img=Image.create(480,176,false,Image.FORMAT_RGB8)
	if paint:
		img.blit_rect(paint,Rect2i(0,0,480,176),Vector2i.ZERO)
		if weather=="洞":
			facing=c.stone.lerp(c.tip,0.42)
			mount=c.cliff
		# Moderate contrast behind the fighters; the sky and scenery keep
		# the ground palette that unifies them with the current region.
		img.convert(Image.FORMAT_RGBA8)
		var glaze=Image.create(480,176,false,Image.FORMAT_RGBA8)
		glaze.fill(Color("e5f7ea19"))
		img.blend_rect(glaze,Rect2i(0,0,480,176),Vector2i.ZERO)
	elif weather=="洞":cave()
	else:
		sky()
		hills()
		basin()
		features()
	platform(354,113,87,14)
	platform(108,169,109,17)
	return img

func sky():
	for k in 27:
		rect(0,k*4,480,4,top.lerp(horizon,k/26.0))
	if night:
		for i in 72:
			var u=sample(i,0)%480
			var v=sample(i,2)%82
			rect(u,v,1+int(i%3==0),1,MOON if i%4==0 else back.lightened(0.43))
			if i%9==3:
				rect(u-1,v,3,1,MOON)
				rect(u,v-1,1,3,MOON)
	var x=255+z*23%52
	var y=28 if night else 62 if sunset else 32
	for i in range(4,0,-1):
		var radius=15+5*i
		oval(x,y,radius,radius,top.lerp(horizon,float(y)/106).lerp(light,0.33-0.065*i))
	oval(x,y,15,15,light)
	if night:
		oval(x+6,y-4,13,14,top.lerp(horizon,0.26))
	for i in 10:
		var u=(i*79+z*27)%535-23
		var v=20+(i*17+z*31)%54
		var color=top.lerp(horizon,float(v)/106).lerp(light,0.16 if night else 0.68)
		var w=24+i*13%17
		oval(u,v,w,3,color)
		oval(u+2,v-4,w/3,6+(i%3),color)
		oval(u-10,v-2,8,5,color)
		rect(u+w-4,v+6,15,1,color)

func hills():
	var cliffs=node in [3,5,6,8,10,13]
	for i in range(-1,15):
		var u=36*i
		var h=13+sample(i,1)%27
		if cliffs:
			for j in h:
				var w=maxi(0,(h-j)*5/4)
				var x=u+j/4
				rect(x-w,84-j,2*w+1,2,back)
				rect(x,84-j,w+1,2,back.lerp(horizon,0.22))
				if node==8 and j>h*3/4:rect(x-w,84-j,w+2,2,back.lightened(0.34))
		else:oval(u,86,42,h-4,back)
	for i in 22:
		var x=i*24
		var h=9+sample(i,4)%18
		if cliffs:
			var count=15 if node==3 else 5
			for j in h:
				var w=count+(h-j)*2/3
				rect(x-w,91-j,2*w,1,near)
				rect(x,91-j,w-2,1,near.darkened(0.11))
				if j>h-3:rect(x-w,91-j,w*2,1,near.lightened(0.1))
		else:
			oval(x,91,22,h,near)
			if grove:
				oval(x+6,89-h,6,5,near)
				oval(x-4,91-h,6,6,near)
	if node in [1,2,8,9,12]:
		for i in 44:
			var x=i*11
			var h=11+sample(i,6)%18
			for j in h:
				var w=(h-j)/3-int(j%6==0)
				rect(x-w,95-j,w*2+1,2,mount)
			rect(x-1,94,3,6,mount)

func basin():
	if shore:
		rect(0,92,480,84,sky_blue)
		for i in 16:
			var y=93+i*5
			rect(0,y,480,5,sky_blue.lerp(horizon,0.10+i*0.006))
		if node==8:
			for i in 19:
				var u=sample(i,3)%480
				var v=98+sample(i,7)%52
				oval(u,v,10+i%4,3,sky_blue.lightened(0.2))
				oval(u,v-2,10+i%4,2,earth)
		for i in 19:
			var x=248+z*23%52+roundi(sin(i*1.72)*7)
			var y=94+4*i
			rect(x-8,y,20-i/2,1,sky_blue.lerp(light,0.63))
			rect(x-2,y+1,4,1,sky_blue.lerp(light,0.47))
		for i in 124:
			var x=sample(i,8)%480
			var y=94+sample(i,2)%82
			rect(x,y,3+i%12,1,sky_blue.lerp(horizon,0.30 if i%3 else 0.45))
		return
	var mid=earth.lerp(mount,0.36)
	rect(0,89,480,87,mid)
	for i in 20:
		var x=26*i
		var y=96+i*11%17
		oval(x,y,30,12+sample(i,7)%15,mount if i%2 else mount.lightened(0.06))
		oval(x-4,y-6,19,12,mount.lerp(near,0.28))
	rect(0,111,480,66,mid)
	for i in 24:
		var x=i*21
		oval(x,126+roundi(sin(i)*4),45,16,earth)
	rect(0,130,480,45,earth)
	for i in 116:
		var x=sample(i,0)%480
		var y=117+sample(i,2)%57
		var a=earth.lerp(mount,0.31)
		rect(x,y,3+i%6,1,a)
		rect(x+1,y-1,4,1,earth.lightened(0.2))
		if i%5==3:
			rect(x,y-4,1,4,a)
			rect(x-2,y-3,5,1,a)
			rect(x,y-4,2,2,c.bloom if not night else c.tip)

func features():
	if node in [0,7]:
		# Distant village and a mill visible between the two parties.
		for i in 4:
			var x=[42,186,434,122][i]
			var y=86+i%2*7
			rect(x-13,y-6,26,20,mount)
			rect(x-11,y-8,22,19,near.lerp(c.trail,0.55))
			for j in 10:rect(x-4-j,y-16+j,9+j*2,2,mount if j>8 else c.bloom.lerp(mount,0.39))
			for d in [-1,1]:
				rect(x+d*6-2,y-4,5,6,mount)
				rect(x+d*6-1,y-3,3,4,light)
		for j in 34:
			var w=6+j/7
			rect(245-w,66+j,w*2+1,1,mount)
			rect(246-w,66+j,w*2-2,1,c.trail.lerp(mount,0.3))
			rect(246,66+j,w-1,1,c.stone)
		for j in 10:rect(243-j,57+j,j*2+5,2,c.cliff)
		rect(243,85,6,12,mount)
		rect(243,77,4,5,light)
	if node in [3,5,6,10]:
		for x in [22,231,442]:
			for sign0 in [-1,1,0]:
				var h=35 if sign0==0 else 21
				for j in h:
					var w=mini(h-j,5)
					var u=x+sign0*(8+j/4)
					rect(u-w,113-j,2*w+1,1,c.cliff.lerp(dark,0.3))
					rect(u-w+1,113-j,w,1,c.bloom.lerp(WHITE,0.2))
					rect(u+1,113-j,w-1,1,c.bloom.darkened(0.20))
					if j>5:rect(u-1,113-j,1,1,WHITE)
	if node in [2,9,12]:
		for i in 14:
			var x=i*9 if i<7 else 480-(i-6)*9
			var h=52+sample(i,5)%53
			rect(x,136-h,5,h,mount)
			rect(x+1,136-h,2,h,near)
			for j in 5:
				var y=120-j*15
				rect(x-1,y,7,2,back)
				rect(x-6,y-5,7,2,mount)
				rect(x+5,y-7,9,2,near)
	if node in [1,4,8,9,11,12,13] or node<=-11:
		for x in [19,211,449]:
			oval(x,99,52,6,mount)
			oval(x,97,48,5,near)
			if node==11 or node==13:
				for dx in [-13,13]:
					rect(x+dx-3,56,6,41,mount)
					rect(x+dx-2,57,2,39,light)
					rect(x+dx-5,55,10,3,near)
				rect(x-25,49,51,6,mount)
				rect(x-21,46,43,4,near)
				rect(x,58,1,10,light)
				oval(x,72,4,5,light)
			elif node in [4,-11,-12,-13]:
				rect(x-6,59,13,37,mount)
				for k in 4:rect(x-5,66+k*8,11,8,c.bloom if k%2 else light)
				rect(x-4,61,9,4,light)
				for k in 7:rect(x-k,52+k,k*2+1,1,mount)

func cave():
	img.fill(c.bark)
	for i in 20:
		var x=i*25
		var h=17+sample(i,0)%64
		for j in h:
			var w=2+(h-j)/6
			rect(x-w,j,2*w+1,1,c.cliff)
			rect(x,j,w,1,c.stone.darkened(0.12))
		oval(x,114,21,20+sample(i,7)%38,c.cliff)
		oval(x+3,114,17,16+sample(i,7)%28,c.stone.darkened(0.17))
	rect(0,111,480,66,c.water)
	for i in 63:
		var x=sample(i,4)%480
		var y=115+sample(i,9)%60
		rect(x,y,4+i%12,1,c.water.lerp(c.bloom,0.34))
	for i in 16:
		var x=i*32
		var h=18+sample(i,5)%37
		for j in h:
			var u=x+roundi(j*((i%3)-1)*0.30)
			var w=mini(8,ceili((h-j)/1.7))
			rect(u-w,111-j,w*2+1,1,c.bark)
			rect(u-w+1,111-j,w,1,c.bloom.darkened(0.18))
			rect(u-1,111-j,2,1,c.tip)
			rect(u+1,111-j,w-1,1,c.bloom.darkened(0.38))
		oval(x,112,18,7,c.stone)
		oval(x+3,115,19,6,c.cliff)
	facing=c.stone.lerp(c.tip,0.42)
	mount=c.cliff

func platform(x,y,w,h):
	var edge=facing.lerp(c.bark,0.56)
	var deck=shore and node<=-11
	var fill=facing
	if deck:
		fill=Color("ca8957").lerp(earth,0.23)
		edge=Color("804953")
	oval(x,y+5,w,h+1,edge.darkened(0.11))
	oval(x,y+2,w,h+1,edge)
	oval(x,y,w,h,fill.lightened(0.19))
	oval(x,y+1,w-2,h-1,fill)
	if deck:
		for j in range(-h+4,h,5):
			var dx=roundi((w-4)*sqrt(1.0-float(j*j)/(h*h)))
			rect(x-dx,y+j,dx*2,1,edge)
			rect(x-dx,y+j+1,dx*2,1,fill.lightened(0.3))
			for k in range(-dx+15,dx,26):rect(x+k,y+j-4,1,4,edge)
	for k in 18:
		var u=x-w+8+(k*29)%(w*2-18)
		var v=y+sample(k,w)%10-4
		rect(u,v,k%4+2,1,edge if deck else fill.lerp(edge,0.19))
		if not deck:rect(u+1,v-1,3,1,fill.lightened(0.3))
	oval(x,y+1,w/2,6,edge.lerp(fill,0.44))
	oval(x,y+1,w/3,4,edge.lerp(fill,0.23))
	if deck:return
	for side in [-1,1]:
		for k in 5:
			var u=x+side*(w-16-5*k)
			var v=y-3-k
			var ht=3+sample(k,3)%4
			rect(u,v-ht,2,ht,edge)
			rect(u+1,v-ht-1,2,3,c.tip)
			if k%3==0:rect(u-2,v-ht,3,2,c.bloom)
