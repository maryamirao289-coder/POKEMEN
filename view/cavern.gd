extends "res://view/terrain.gd"
# Irregular strata are a single baked texture. All exits and caches are
# drawn separately, so their state can change without rebuilding the cave.
const PAD=48
var features=[]
var veins=[]
var waterline=[]
var pale
var rockshade
var fill

func setup(rows,colors):
	grid=rows
	z=colors.id
	for key in colors:
		if key not in ["id","name","climate"]:c[key]=Color(colors[key])
	rockshade=c.cliff.lerp(c.bark,0.54)
	pale=c.stone.lightened(0.16)
	fill=c.stone.lerp(c.cliff,0.54)

func rect(x:int,y:int,w:int,h:int,color:Color):
	if w>0 and h>0:img.fill_rect(Rect2i(x,y+PAD,w,h),color)

func open(i,j):return code(i,j) not in ["#",""]
func build():
	img=Image.create(480,368,false,Image.FORMAT_RGB8)
	img.fill(rockshade)
	for j in range(-3,20):
		for i in 30:
			var s=sample(i+1,j,3)
			var x=i*16
			var y=j*16
			if open(i,j):
				floor_stone(i,j,s)
				var k=code(i,j)
				if k not in [".","p"]:features.append([k,x+8,y+12])
			else:
				rect(x,y,16,16,c.cliff)
				for t in 4:
					var col=fill if (s+t)%2 else rockshade
					rect(x+(s*5+11*t)%14,y+(s+t*13)%15,5,2,col)
	for j in range(-2,19):
		for i in 30:
			if open(i,j):continue
			var n=sample(i-3,j+1,1)
			if open(i,j+1):face(i,j,n)
			else:
				if open(i+1,j) or open(i-1,j):flank(i,j,n)
				if open(i,j-1):lip(i,j,n)
	for j in range(-2,18):
		for i in 30:
			if open(i,j) or open(i,j+1):continue
			var s=sample(i,j,5)
			var x=i*16+7
			var y=j*16+10
			if open(i+1,j) or open(i-1,j) or open(i,j-1):continue
			if z==8 and i in [8,9,21,22]:continue
			if s%9!=1:
				mineral(x-3+s%6,y+2,s,false)
			if s%11==1 and j in range(1,16):
				quartz(x,y+1,s)
			elif s%8==3:
				seam(x-7,y-4,s)
	if z==8:inlay()
	return img

func floor_stone(i,j,s):
	var x=i*16
	var y=j*16
	var base=c.ground
	var shade=base.lerp(c.cliff,0.19)
	var bright=base.lightened(0.23)
	if z==8:
		rect(x,y,16,16,shade.darkened(0.11))
		rect(x+1,y+1,15,15,base if (i+j)%2 else base.lightened(0.055))
		rect(x+2,y+1,14,1,bright)
		rect(x+1,y+2,1,13,bright)
		if s%2==0:rect(x+3,y+13,6,1,shade)
		return
	rect(x,y,16,16,base)
	if s%2:
		rect(x+5,y+6,8,6,base.darkened(0.055))
		rect(x+3,y+8,8,2,base.darkened(0.055))
	for n in 4:
		var dx=x+2+(n*7+s*5)%12
		var dy=y+2+(s+n*3)%13
		var width=2 if (s+n)%2 else 3
		rect(dx,dy,width,1,shade)
		if n==0:rect(dx+1,dy+1,width,1,bright)
	if s%12==1:
		oval(x+8,y+9,6,3,shade)
		oval(x+8,y+9,5,2,base.lerp(c.water,0.56))
		rect(x+3,y+9,4,1,c.bloom)
		waterline.append(Vector3i(x+8,y+9,s))
	if not open(i-1,j):
		rect(x,y,3,16,shade)
		rect(x,y,1,16,fill)
	if not open(i+1,j):rect(x+14,y,2,16,shade)
	if not open(i,j+1):
		rect(x,y+14,16,2,shade)
		rect(x+4,y+13,4,1,shade)

func face(i,j,s):
	var x=i*16
	var y=j*16
	var rim=c.stone.lerp(c.ground,0.21)
	rect(x,y+15,16,4,c.ground.lerp(c.cliff,0.45))
	rect(x,y+15,16,2,rockshade)
	rect(x,y+4,16,11,fill)
	for n in 4:
		var u=x+n*4
		var h=2+(s*3+n*7)%5
		rect(u,y+h,4,13-h,c.stone if (s+n)%3 else fill)
		rect(u+1,y+h+1,3,7-h/2,fill)
		rect(u+1,y+8+n%3,2,6-n%3,rockshade)
		rect(u,y+h,4,2,rim)
		rect(u,y+h,2,1,pale)
		rect(u,y+13,4,3,c.cliff)
		if n%2==1:rect(u+1,y+11,3,2,c.bark)
	if s%4==1:
		rect(x+4,y+7,5,3,c.stone)
		rect(x+5,y+8,3,1,pale)
		rect(x+8,y+10,5,2,c.stone)
	if s%8==2 and z!=8:quartz(x+8,y+12,s)
	if s%9==1 and z!=8:
		rect(x+7,y+6,2,9,c.bark)
		rect(x+8,y+10,2,4,c.bloom)
		waterline.append(Vector3i(x+8,y+19,s))
	if open(i,j-1):
		rect(x,y,16,3,rockshade)
		rect(x+1,y+1,15,2,rim)
	else:
		oval(x+6,y+1,8,3,c.cliff)
		oval(x+5,y,7,3,fill)

func flank(i,j,s):
	var x=i*16
	var y=j*16
	for d in [-1,1]:
		if not open(i+d,j):continue
		var u=x+(0 if d<0 else 10)
		rect(u,y,6,16,rockshade)
		for t in 3:
			var b=y+t*5
			rect(u+1,b+1,4,4,fill)
			rect(u+1+(s+t)%2,b,2,3,c.stone)
			rect(u+2,b+1,2,1,pale)
			rect(u+2-d,b+3,3,1,c.cliff)
		rect(u+(0 if d<0 else 5),y,1,16,c.bark)
	mineral(x+8,y+11,s,true)
func lip(i,j,s):
	var x=i*16
	var y=j*16
	rect(x,y,16,3,rockshade)
	for k in 2:
		var u=x+3+k*8
		oval(u,y+4,4,3,c.stone)
		oval(u-1,y+3,3,1,pale)
		rect(u,y+5,4,3,fill)
		if (s+k)%2:rect(u-2,y+1,4,1,c.ground)
func mineral(x,y,s,small):
	var w=4 if small else 6+s%4
	var h=4+s%3 if small else 5+s%4
	var mid=fill.lerp(c.stone,0.26+0.12*(s%3))
	oval(x,y+1,w,h,rockshade)
	oval(x,y-2,w,h-1,mid.darkened(0.12))
	oval(x-1,y-3,w-1,h-2,mid)
	rect(x-w+1,y-5,maxi(2,w-1),2,c.stone)
	rect(x-3,y-h-1,w,1,c.stone)
	if s%4==0:rect(x-2,y-h,4,1,pale)
	rect(x+1,y,w-2,2,c.cliff)
	rect(x+2,y-1,2,3,rockshade)
	if not small:
		rubble(x-3,y+2,s)
		if s%2:rubble(x+5,y+1,s+3)

func rubble(x,y,s):
	rect(x-1,y,5,2,rockshade)
	rect(x,y-1,3,2,c.stone if s%2 else fill)

func quartz(x,y,s):
	var tone=c.bloom
	oval(x,y-4,10,7,fill.lerp(tone,0.22))
	for i in [-4,5,0]:
		var height=6+(s*3+abs(i)*7)%5+(4 if i==0 else 0)
		var side=signi(i)
		for t in height:
			var u=x+i+side*t/4
			var b=y-t
			var half=mini(2,height-t)
			rect(u-half,b,2*half+1,1,rockshade)
			rect(u-half+1,b,half,1,tone)
			rect(u+1,b,1,1,tone.darkened(0.27))
			if t>1 and t<height-2:rect(u-1,b,1,1,c.tip)
		rect(x+i+side*height/4,y-height,1,3,c.tip.lightened(0.3))
	rect(x-7,y,14,2,rockshade)
	glints.append(Vector3i(x,y-9,s))

func seam(x,y,s):
	for k in 7:
		var u=x+k*2
		var v=y+k/3+(s+k)%2
		rect(u,v,2,2,c.bark)
		rect(u,v,2,1,c.bloom.darkened(0.28))
		if k%3==0:rect(u+1,v-1,2,1,c.bloom)
	veins.append(Vector3i(x+6,y+1,s))

func inlay():
	var gold=Color("ffca77")
	for x in [189,275]:
		rect(x,69,3,142,rockshade)
		rect(x+1,69,1,142,gold)
		for j in 10:rect(x-1,70+j*15,5,2,gold)
	for t in range(-22,23):
		var dx=22-absi(t)
		for side in [-1,1]:
			rect(231+side*dx,88+t,3,3,rockshade)
			rect(232+side*dx,89+t,1,1,gold)
	for j in 5:
		var y=115+j*20
		for d in 9:
			rect(223+d*2,y+abs(4-d),2,2,Color("cd9869"))
