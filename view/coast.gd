extends "res://view/terrain.gd"
# The land mask is sampled at the *centres* of map cells. Its isocontour
# rounds the surf while every cell centre remains on its own side.
const PAD=96
const W=480
const H=416
var surf=[]
var features=[]
var swells=[]
var dry={}
var bank=[]
var samples=[]
var ocean=false
var shoals=Color("42cec7")
var teal=Color("298eb8")
var white=Color("efffe3")

func setup(rows,colors):
	grid=rows
	z=colors.id
	for k in colors:
		if k not in ["id","name","climate"]:c[k]=Color(colors[k])
	ocean=z==11
	shoals=c.water.lerp(Color("69eeda"),0.73 if z!=13 else 0.54)
	teal=c.water.lerp(shoals,0.47)
	bank=[c.water.lerp(teal,0.72),teal.lerp(shoals,0.45),shoals,shoals.lightened(0.34),white,c.ground.lerp(c.cliff,0.30),c.ground.lerp(c.cliff,0.18),c.ground.lightened(0.13),c.ground]
	# Layered, deterministic low-frequency variations in the tide line.
	for x in range(-8,W+8):
		samples.append(0.037*sin(x*0.13+z)+0.019*sin(x*0.31)+0.008*sin(x*0.88))
	for j in range(-1,18):
		for i in range(-1,31):
			var ch=code(i,j)
			var is_land=ch=="f" if ocean else ch not in ["","~","=","X"]
			dry[Vector2i(i,j)]=float(is_land)
			if ch in ["A","B","X","F","Q","L","U","W","H"]:features.append([ch,i*16+8,j*16+12])

func rect(x:int,y:int,w:int,h:int,color:Color):
	if w>0 and h>0:img.fill_rect(Rect2i(x,y+PAD,w,h),color)

func build():
	img=Image.create(W,H,false,Image.FORMAT_RGB8)
	img.fill(c.water)
	deep()
	for j in range(-1,17):
		for i in range(-1,30):
			var a=dry[Vector2i(i,j)]
			var b=dry[Vector2i(i+1,j)]
			var d=dry[Vector2i(i,j+1)]
			var e=dry[Vector2i(i+1,j+1)]
			var sum=a+b+d+e
			if sum==0:continue
			var x=i*16+8
			var y=j*16+8
			if sum==4:rect(x,y,16,16,c.ground)
			else:tideline(x,y,a,b,d,e)
	for j in 17:
		for i in 30:
			var s=sample(i,j)
			var ch=code(i,j)
			var x=i*16+8
			var y=j*16+8
			if dry[Vector2i(i,j)]:
				sand(x,y,s)
				if z in [12,13] and ch=="." and j in range(5,12) and i in range(7,23):
					var span=absf(i-14.5)*0.85+absf(j-8)*1.1
					if span<6.4+sin(j+i*0.23):
						grassy(x,y,s)
			if ch=="=" or ch in ["X","A","B"]:jetty(i,j,s)
			if ch=="#" and ocean:
				oval(x,y+1,11,6,shoals)
				oval(x,y,10,5,white)
			if ch=="#":reef(x,y+5,s)
	for j in 17:
		for i in 30:
			if code(i,j)!="f":continue
			var x=i*16+8
			var y=j*16+8
			var s=sample(i,j)
			if z==13 or ocean and i>15:
				reef(x,y+4,s)
				if s%4==0 or i==19 and j==7:spire(x,y,s)
			else:
				oval(x,y+2,11,6,c.shade)
				bush(x-2,y,9,6,s)
				if i%2==0 and j%2==0:
					palm(x-3+s%6,y+5,s)
				elif s%3==1:flower(x+4,y-2,c.bloom)
	if z==7:
		for n in 3:reef(92+n*9,161+n*8,sample(n,4))
	return img

func deep():
	for j in range(-6,20):
		for i in 30:
			var x=i*16
			var y=j*16
			var s=sample(i,j)
			if dry.get(Vector2i(i,j),false):continue
			var d=sin(i*0.20+j*0.68+z*2)*0.07+cos(i*0.57-j*0.21)*0.07+0.24
			var color=c.water.lerp(teal,d)
			rect(x,y,16,16,color)
			for n in 4:
				var u=x+(s*3+n*23)%14
				var v=y+(s+n*9)%15
				var w=2+(s*5+n*7)%10
				rect(u,v,w,1,color.lerp(shoals,0.16) if n%2 else color.darkened(0.09))
				if s%5==1:rect(u+2,v-1,w/2,1,color.lerp(shoals,0.21))
			if s%9==1:
				var col=color.lerp(teal,0.47)
				oval(x+6,y+8,7,2,col)
				oval(x+14,y+7,4,1,col)
				rect(x+6,y+6,4,1,col)
			if s%6==0:
				var p=x+s%9
				var q=y+3+s%7
				var tone=color.lerp(white,0.35)
				rect(p,q,5,1,tone)
				rect(p+5,q-1,8,1,tone)
				rect(p+9,q+2,7,1,color.lerp(white,0.18))
			if s%4==0 and code(i,j)=="~":swells.append(Vector3i(x+6,y+8,s))

func tideline(x:int,y:int,a:float,b:float,d:float,e:float):
	for line in 16:
		var point=y+line
		var start=lerpf(a,d,line*0.0625)
		var end=lerpf(b,e,line*0.0625)
		var offset=0.041*sin(point*0.23+z)+0.018*sin(point*0.48)+0.011*sin(point*0.97)
		for col in 16:
			var px=x+col
			if px<0 or px>=W:continue
			var f=lerpf(start,end,col*0.0625)+offset+samples[px+8]
			if f<0.045:continue
			var index=0 if f<0.12 else 1 if f<0.20 else 2 if f<0.29 else 3 if f<0.37 else 4 if f<0.46 else 5 if f<0.54 else 6 if f<0.66 else 7 if f<0.76 else 8
			if index==3 and (px+point*3+z)%19==0:surf.append(Vector2i(px,point))
			img.set_pixel(px,point+PAD,bank[index])

func sand(x,y,s):
	var base=c.ground
	var dark=base.lerp(c.cliff,0.26)
	for i in 4:
		var a=x-6+(s+i*7)%12
		var b=y-6+(s*3+i*11)%13
		rect(a,b,1+(s+i)%3,1,dark if i%3==0 else base.lightened(0.42))
	if s%13==4:
		# Shell, with the underside tucked into the sand.
		rect(x-3,y+2,7,1,dark)
		rect(x-2,y-1,5,3,Color("f38a68"))
		rect(x-1,y-2,3,5,Color("fff1cc"))
		rect(x,y,1,2,Color("f2b588"))
	elif s%17==2:
		for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i(-1,1),Vector2i(1,1)]:
			rect(x+d.x*2,y+d.y*2,2,2,Color("df7762"))
			rect(x+d.x,y+d.y,2,2,Color("ff9962"))
		rect(x,y,2,1,white)

func grassy(x,y,s):
	var dark=c.grass.lerp(c.shade,0.32)
	oval(x,y+1,12,11,dark)
	oval(x,y,12,10,c.grass)
	oval(x-6,y+2,7,5,c.grass)
	for i in 4:
		var u=x+(s+i*13)%15-7
		var v=y+(s*19+i*11)%15-7
		rect(u,v,2,3,dark)
		rect(u+1,v-1,2,2,c.grass.lightened(0.28))
		if s%4==2 and i%2:flower(u,v,c.bloom)
	if s%8==1:
		oval(x+3,y+2,5,3,dark)
		oval(x+3,y,4,3,c.ground.darkened(0.07))
		rect(x+2,y-2,4,1,c.ground.lightened(0.22))

func jetty(i,j,s):
	var x=i*16
	var y=j*16
	var wood=Color("b86645")
	var edge=Color("6e4046")
	var trim=Color("fee1a0")
	rect(x,y,16,17,edge)
	for k in 4:
		var tone=wood.lightened(0.06*((k+s)%3))
		rect(x,y+4*k,16,3,tone)
		rect(x,y+4*k,16,1,Color("ffbe76"))
		rect(x+2+(s+k*11)%9,y+4*k+2,4,1,wood.darkened(0.14))
	for side in [-1,1]:
		if code(i+side,j) in ["=","A","B","X"]:continue
		var xx=x+6+side*7
		rect(xx,y,4,16,edge)
		rect(xx+1,y,1,16,Color("ffa562"))
		for j0 in (2 if code(i,j) in ["A","B","X"] else 1):
			var yy=y+2+j0*12
			rect(xx-1,yy-7,6,10,edge)
			rect(xx,yy-5,4,6,wood)
			rect(xx-1,yy-7,6,3,trim)
			rect(xx,yy-6,3,1,Color("d1834d"))
			if code(i,j) in ["A","B","X"]:
				rect(xx,yy-4,4,2,white)
				rect(xx,yy-2,4,2,Color("cc4e4e"))

func reef(x,y,s):
	var mid=c.stone
	var shade=c.cliff
	var pale=mid.lightened(0.32)
	var h=6+s%5
	oval(x,y,10,5,shade)
	oval(x-2,y-1,8,4,mid.darkened(0.24))
	for i in h:
		var w=8-i/2
		var u=x-8+i/3
		rect(u,y-1-i,2*w,1,shade)
		rect(u+1,y-1-i,w,1,mid)
		rect(u+w,y-1-i,w-1,1,mid.darkened(0.2))
		if i>h/2:rect(u+2,y-1-i,w-2,1,pale)
	rect(x-3,y-1-h,6,2,shade)
	rect(x-3,y-h,5,2,pale)
	rect(x-4,y-h+1,4,1,mid.lightened(0.61))
	rect(x+2,y-4,2,4,mid)
	oval(x+5,y,4,2,mid.darkened(0.21))
	oval(x+5,y-2,3,1,pale)
	if s%4==0:
		for d in 4:
			rect(x-5+d*3,y-4-d%2,2,1,c.grass)

func spire(x,y,s):
	for k in [-5,5,0]:
		var h=12+s%7+(9 if k==0 else 0)
		var shift=signi(k)
		for i in h:
			var a=x+k+int(i/6.0)*shift
			var b=y+2-i
			var w=mini(3,h-i)
			rect(a-w,b,2*w+1,1,c.bark)
			rect(a-w+1,b,w,1,Color("ac8fee"))
			rect(a+1,b,maxi(0,w-1),1,Color("675faa"))
			if i>4 and i<h-2:rect(a-1,b,1,1,c.tip)
		rect(x+k+int(h/6.0)*shift,y+2-h,1,4,Color("fff8f0"))
	glints.append(Vector3i(x,y-18,s))

func palm(x,y,s):
	# A curved trunk and offset fronds. Tips bend below the crown.
	var side=1 if s%2 else -1
	var h=27+s%12
	var trim=Color("ffd47d")
	var edge=Color("583f3b")
	oval(x+3,y+1,10,3,c.shade)
	for i in h:
		var dx=roundi(6*sin(i*PI/h*0.73)*side)
		rect(x+dx-3,y-i,7,1,edge)
		rect(x+dx-2,y-i,4,1,Color("bb7042") if i%4 else Color("844b39"))
		rect(x+dx-2,y-i,2,1,trim if i%4==2 else Color("da9252"))
	var cx=x+roundi(6*sin(PI*0.73)*side)
	var cy=y-h
	for j in 4:
		for d in [-1,1]:
			var span=[17,21,16,8][j]
			var rise=[15,8,2,-3][j]
			for i in span:
				var curve=float(i)/span
				var xx=cx+i*d
				var yy=cy-roundi(rise*sin(curve*PI*0.82)-curve*curve*(4+3*j))
				var depth=ceili(sin(curve*PI)*3.0)+1
				rect(xx,yy-1,1,depth+3,c.bark)
				rect(xx,yy,1,depth+1,c.shade)
				if i%5!=0:
					rect(xx,yy-1,1,depth,c.leaf)
					rect(xx,yy-1,1,1,c.tip if j<2 else c.grass.lightened(0.18))
				if i%5==2 and depth>1:rect(xx-d,yy+depth,1,3,c.shade)
	for i in [-1,1]:
		oval(cx+i*3,cy+4+i,3,3,edge)
		oval(cx+i*3,cy+3+i,2,2,Color("bc6840"))
		rect(cx+i*3-1,cy+2+i,2,1,trim)
