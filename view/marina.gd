extends "res://view/terrain.gd"
const PAD=48
var features=[]
var swells=[]
var surf=[]
var white=Color("edffed")
var teal
var deck=false

func setup(rows,colors):
	grid=rows
	z=colors.id
	for k in colors:
		if k not in ["id","name","climate"]:c[k]=Color(colors[k])
	teal=c.water.lerp(Color("4adebd"),0.48)
	forested=true
	deck=z==3

func rect(x:int,y:int,w:int,h:int,color:Color):
	if w>0 and h>0:img.fill_rect(Rect2i(x,y+PAD,w,h),color)
func path_tile(i,j):
	return code(i,j) in ["p","X","A","B","h","C","=","L","T","S","R"]

func build():
	img=Image.create(480,368,false,Image.FORMAT_RGB8)
	img.fill(c.ground)
	for j in range(-3,20):
		for i in 30:
			var tile=code(i,j)
			var s=sample(i,j)
			var x=i*16
			var y=j*16
			if tile=="":tile="~" if deck and j>16 else "#"
			if tile in ["X","A","B","C","T","F","H","S","b","U","L","R"]:features.append([tile,x+8,y+12])
			if tile=="~":
				if deck:wave(i,j,s)
				else:
					water(i,j,s)
					if s%4==0:swells.append(Vector3i(x+5,y+8,s))
			elif tile=="#":
				rect(x,y,16,16,c.bark.lerp(c.leaf,0.23))
				for m in 6:
					rect(x+(s+m*11)%14,y+(s*11+m*3)%15,3,2,c.leaf.darkened(0.26))
			elif tile in ["=","S","L","T","R"] or j==11 and tile=="b":plank(i,j,s)
			elif tile in ["p","X","h","A","B","C"]:
				road(i,j,s)
				if j in [9,10] and tile=="p":
					for m in 2:
						var u=x+2+s%4+7*m
						var v=y+4+m*6
						rect(u,v,4,3,c.trail.darkened(0.13))
						rect(u,v-1,4,3,c.trail.lightened(0.21))
			else:floor_tile(x,y,s)
	for j in range(-1,20):
		for i in 30:
			var tile=code(i,j)
			if tile=="":tile="~" if deck and j>16 else "#"
			var s=sample(i+9,j,3)
			var x=i*16
			var y=j*16
			if tile=="#":
				wood(i,j,s)
			elif tile=="~" and not deck:
				if s%3==0:lily(x+8+s%5-2,y+8+s%7,s)
				if code(i+1,j)=="." or code(i-1,j)==".":
					var u=x+13 if code(i+1,j)=="." else x+2
					for k in 4:
						var h=4+(s*7+k*5)%9
						rect(u+k-2,y+14-h,1,h,c.shade)
						rect(u+k-2,y+13-h,1,4,c.tip)
						if k%2:rect(u+k-3,y+11-h,2,4,Color("a7613c"))
			elif tile=="f":flowers(x,y,s)
			elif tile=="." and s%7==0:
				for t in 3:
					flower(x+3+t*5,y+7+posmod(s+7*t,5),c.bloom if t%2==0 else c.tip.lightened(0.7))
			elif tile=="F":
				bush(x+6,y+5,10,7,s)
				for k in 5:flower(x+2+k*3,y+(s*k+3)%11,white)
			if tile in ["=","T","S","L","R"] and j>9:rope(i,j)
	if not deck:elder()
	return img

func wave(i,j,s):
	var x=i*16
	var y=j*16
	var base=c.water.lerp(teal,clampf(0.7-(j-12)*0.08+0.11*cos(i*0.6+j*0.5),0.0,1))
	rect(x,y,16,16,base)
	for k in 4:
		var shade=base.darkened(0.08) if k%2 else base.lightened(0.15)
		rect(x+(s+k*5)%14,y+3*k+s%4,4+k,1,shade)
	if s%3==0:swells.append(Vector3i(x+4,y+9,s))
	if j==12 and code(i,j-1) not in ["=","b"]:
		rect(x,y,16,7,base.darkened(0.27))
		rect(x,y-2,16,8,c.cliff)
		rect(x,y-2,16,1,c.trail)
		for q in 2:
			rect(x+q*8+1,y,7,4,c.stone)
			rect(x+q*8+1,y,7,1,c.trail)
			rect(x+q*8+2,y+3,4,1,c.stone.darkened(0.24))
		rect(x,y+6,16,1,base.lightened(0.56))
		rect(x+s%6,y+7,7,1,white)
		surf.append(Vector2i(x+5,y+8))
	if j>12 and code(i,j-1)!="~":
		rect(x,y,16,4,base.darkened(0.26))
		rect(x,y+4,16,1,base.lightened(0.45))
		surf.append(Vector2i(x+5,y+5))

func plank(i,j,s):
	var x=i*16
	var y=j*16
	var ink=Color("663f46")
	rect(x,y,16,16,ink)
	for k in 4:
		var wood=Color("c67e4f").lightened(float((s*3+k)%3)*0.06)
		var v=y+4*k
		rect(x,v,16,3,wood)
		rect(x,v,16,1,Color("f7bd7d"))
		rect(x+(s+k*7)%9,v+2,6,1,wood.darkened(0.13))
		rect(x+(8 if k%2 else 0),v,1,3,ink)
		rect(x+(10 if k%2 else 2),v+1,1,1,ink)
	for d in [-1,1]:
		if code(i+d,j)!="~":continue
		var u=x+(14 if d>0 else 0)
		rect(u,y,3,16,ink)
		rect(u,y,1,16,Color("e8ab65"))
	if code(i,j+1)=="~":
		rect(x,y+13,16,4,ink)
		rect(x,y+14,16,1,Color("e5a66f"))
func rope(i,j):
	var x=i*16
	var y=j*16
	for d in [-1,1]:
		if code(i+d,j)!="~":continue
		var u=x+(15 if d==1 else 0)
		rect(u-2,y-5,5,11,Color("754247"))
		rect(u-1,y-3,3,8,Color("b46c44"))
		rect(u-2,y,5,2,Color("ffdfaa"))
		oval(u,y-6,3,2,Color("734146"))
		oval(u,y-7,2,1,Color("ffce7f"))
		if code(i+d,j+1)=="~" and code(i,j+1) in ["=","T","L"]:
			for t in 8:
				rect(u+d*(t*(8-t)/10),y+1+t*2,1,2,Color("ffe2ac"))

func flowers(x,y,s):
	oval(x+7,y+9,9,7,c.shade)
	oval(x+8,y+7,9,7,c.grass)
	for i in 8:
		var a=x+1+(i*5+s*3)%15
		var b=y+2+(i*11+s+i*i)%13
		var tone=[Color("f593c1"),Color("fff1a4"),Color("d598fb"),white][(s+i)%4]
		flower(a,b,tone)
	if s%2==0:glints.append(Vector3i(x+7,y+3,s))

func elder():
	var root=232
	var umber=Color("683f41")
	var dark=Color("3e3847")
	var sun=Color("d58c53")
	var honey=Color("efb361")
	oval(root,82,25,6,c.shade)
	oval(root,81,21,5,dark)
	for d in [-1,1]:
		for n in 17:
			var dx=d*(12+n)
			var y=69+roundi(10*sqrt(n/16.0))
			var h=12-n/2
			rect(root+dx,y,1,h,dark)
			rect(root+dx,y+1,1,h-3,umber)
			rect(root+dx,y+2,1,2,sun)
		for n in 33:
			var x=root+d*n
			var y=49-n*2/3
			rect(x,y,2,11,dark)
			rect(x,y+1,2,7,umber)
			rect(x,y+1,2,2,sun)
	for j in 42:
		var w=11+absi(j-22)/3
		var y=j+39
		var x=root+roundi(1.4*cos(j*0.15))
		rect(x-w,y,w*2+1,1,dark)
		rect(x-w+2,y,w*2-3,1,umber)
		rect(x-w+2,y,3,1,sun)
		rect(x-w+6,y,1,1,honey)
		rect(x+6,y,w/4,1,sun.darkened(0.23))
	oval(root,73,9,14,Color("af713d"))
	oval(root,74,8,12,dark)
	oval(root,76,6,9,Color("303341"))
	rect(root-8,81,17,2,honey)
	for i in 16:
		var x=root-45+i*6
		var y=39+roundi(4*sin(i))+i%4
		bush(x,y,11,9,sample(i,5))
	for i in 11:
		var x=root-49+i*10
		var y=36-((5-absi(i-5))*4)
		bush(x,y,15,12,sample(i,6))
		bush(x+2,y-4,11,10,sample(i,7))
		if i%2==0:flower(x-4,y-9,Color("ffd2c3"))
	for i in range(-4,5):
		if abs(i)<2:continue
		var x=root+i*10
		var y=58+posmod(i*13,11)
		rect(x,46,1,y-46,c.shade)
		for j in range(45,y,5):
			rect(x-2,j,3,2,c.leaf)
			rect(x,j+2,3,2,c.grass)
		oval(x,y,3,3,umber)
		oval(x,y-1,2,3,honey)
		rect(x-3,y+1,7,1,Color("ffde82"))
		rect(x,y+2,1,4,Color("ffa782"))
		rect(x-1,y+5,3,3,Color("f6675d"))
