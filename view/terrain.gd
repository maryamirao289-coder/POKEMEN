extends RefCounted
# Deterministic pixel terrain. The computed tiles are also the collision map.
# No calls to the gameplay RNG. A new frame only animates water and foliage.
var south=-1
const Groves=preload("res://view/groves.gd")
const Snow=preload("res://view/snow.gd")
const Dunes=preload("res://view/dunes.gd")
var img:Image
var grid:Array
var c={}
var z=0
var waters=[]
var blades=[]
var glints=[]
var landmarks=[]
var forested=false
var warm=false

func rect(x:int,y:int,w:int,h:int,color:Color):
	if w>0 and h>0:img.fill_rect(Rect2i(x,y,w,h),color)

func oval(x:int,y:int,w:int,h:int,color:Color):
	for i in range(-h,h+1):
		var q=roundi(w*sqrt(1.0-float(i*i)/((h+0.5)*(h+0.5))))
		rect(x-q,y+i,q*2+1,1,color)

func code(i:int,j:int):
	if i<0 or j<0 or i>=30 or j>=17:return ""
	return grid[j][i]

func sample(i:int,j:int,k:int=0):
	return posmod(i*83+j*47+i*j*31+i*i*53+j*j*7+k*59+z*81+k*k*3,997)

func setup(rows,colors):
	grid=rows
	z=colors.id
	for key in colors:
		if key!="id":c[key]=Color(colors[key])
	forested=z in [0,1,2,7,9,11,12,14,16,18,19,21,23,25,26,29,30,31,32,33,34,37]
	warm=z in [3,4,5,6,10,15,17,22,24,31,33,38,39,40,41,42,43,44,45]
	for j in 17:
		for i in 30:
			var s=sample(i,j)
			var tile=grid[j][i]
			match tile:
				"~":
					waters.append(Vector3i(i*16,j*16,s))
				"g":
					blades.append(Vector3i(i*16,j*16,s))
				".":
					if s%11==0:glints.append(Vector3i(i*16,j*16,s))
				"H","L","N","B","R","E","P","J":landmarks.append([tile,i*16+8,j*16+12])

func build():
	img=Image.create(480,272,false,Image.FORMAT_RGB8)
	img.fill(c.ground)
	for j in 17:
		for i in 30:
			var tile=grid[j][i]
			var s=sample(i,j)
			var x=i*16
			var y=j*16
			if south>=0:
				Groves.build(self,i,j,s)
				continue
			if z>=46:
				match tile:
					"#":Snow.bluff(self,i,j,s)
					"~":water(i,j,s)
					"=":bridge(i,j,s)
					"g":grass_floor(i,j,s)
					"X","Y","V","U","D","I","p":road(i,j,s)
					"K","O","l","B":
						if Snow.is_pier(self,i,j):Snow.pier(self,i,j,s)
						else:Snow.floor_tile(self,i,j,s)
					_:Snow.floor_tile(self,i,j,s)
				continue
			if z>=38:
				match tile:
					"#":Dunes.wall(self,i,j,s)
					"~":water(i,j,s)
					"=":bridge(i,j,s)
					"g":grass_floor(i,j,s)
					"X","Y","V","U","D","I","p":road(i,j,s)
					_:Dunes.floor_tile(self,x,y,s)
				continue
			if z>=30 and z<38:
				if tile in [":","O","B","F"]:
					shoal(i,j,s)
					continue
				if tile in ["u","v","w","D"]:
					bridge(i,j,s)
					continue
			match tile:
				"#":
					if forested:
						rect(x,y,16,16,c.bark.lerp(c.leaf,0.27))
						for k in 5:rect(x+(s+k*11)%14,y+(s*11+k*3)%14,3,2,c.leaf.darkened(0.24))
					else:cliff(i,j,s)
				"~":water(i,j,s)
				"=","X","Y","V","U","W":bridge(i,j,s)
				"p","H","N","L","B","h","A","D","l","T","Q","O","F","u","v","w":road(i,j,s)
				"g":grass_floor(i,j,s)
				_:floor_tile(x,y,s)
	# Draw tall silhouettes from north to south, with gaps at every crossing.
	for j in 17:
		for i in 30:
			var s=sample(i,j)
			var x=i*16
			var y=j*16
			if z>=46:continue
			match grid[j][i]:
				"#":
					if forested:
						if z<14:wood(i,j,s)
						else:
							oval(x+8,y+12,8,4,c.bark.darkened(0.26))
							bush(x+8,y+8,9,7,s)
				"g":tufts(x,y,s)
				".":
					if s%7==0 or s%17==1:detail(x,y,s)
				"~":
					if s%8==1 and z in [0,1,2,4,7,9,11,13,14,16,19,25,26,30,31,32,37,39]:lily(x+8,y+10,s)
	for j in 17:
		for i in 30:
			if grid[j][i] in ["p","="] and (j==0 or j==16 or i==0 or i==29):
				var vertical=j==0 or j==16
				for d in range(-3,4):
					var x=i*16+8
					var y=j*16+8
					if vertical:rect(x+d,y+(1 if j==0 else -1)*abs(d),1,2,c.trail.darkened(0.35))
					else:rect(x+(1 if i==0 else -1)*abs(d),y+d,2,1,c.trail.darkened(0.35))
	return img

func ground_decor(x,y,s):
	var light=c.ground.lightened(0.14)
	var shade=c.ground.darkened(0.096)
	var a=x+3+s%10
	var b=y+3+s*13%10
	if warm:
		rect(a-2,b,4,1,shade)
		rect(a,b-1,2,1,light)
		rect(a+4,b+3,2,1,shade)
		if s%4==0:rect(a-2,b+3,1,1,light)
	else:
		rect(a-2,b-1,2,2,shade)
		rect(a+1,b-2,1,3,shade)
		rect(a+2,b-3,1,2,light)
		if s%3:
			rect(a-3,b-2,2,1,light)
			rect(a+4,b+3,2,1,light)

func floor_tile(x,y,s):
	var i=x/16
	var j=y/16
	if s%3==0:
		var a=c.ground.lerp(c.leaf,0.09)
		rect(x+2,y+3,11,7,a)
		rect(x,y+6,16,6,a)
		rect(x+5,y+2,6,12,a)
	if s%4:ground_decor(x,y,s)
	if code(i,j-1)=="#":
		rect(x,y,16,3,c.ground.darkened(0.23))
		rect(x+2,y+3,8+s%7,2,c.ground.darkened(0.13))
	if code(i-1,j)=="#":rect(x,y,2,16,c.ground.darkened(0.14))

func path_tile(i,j):
	if z>=38:return code(i,j) in ["p","=","X","Y","V","U","D","I",""]
	return code(i,j) in ["p","=","h","H","N","B","L","A","D","l","T","Q","O",""]
func road(i,j,s):
	var x=i*16
	var y=j*16
	var main=z>=38 or i==10 or j==10 or (z<2 and j==9)
	var paving=c.trail if main else c.trail.lerp(c.ground,0.23)
	var rim=paving.lerp(c.ground,0.45).darkened(0.13)
	var dusty=paving.lerp(c.ground,0.26)
	var top=not path_tile(i,j-1)
	var bottom=not path_tile(i,j+1)
	var left=not path_tile(i-1,j)
	var right=not path_tile(i+1,j)
	rect(x,y,16,16,paving)
	for edge in [0,1]:
		if top if not edge else bottom:
			var yo=y+edge*15
			rect(x,yo,16,1,rim)
			rect(x,yo+1-edge*2,16,1,dusty)
			rect(x+2+s%7,yo,3,1,dusty)
		if left if not edge else right:
			var xo=x+edge*15
			rect(xo,y,1,16,rim)
			rect(xo+1-edge*2,y,1,16,dusty)
			rect(xo,y+3+s%8,1,3,dusty)
	for corner in [[left and top,0,0],[right and top,1,0],[left and bottom,0,1],[right and bottom,1,1]]:
		if not corner[0]:continue
		for k in 3:
			var a=x+(16-(3-k))*corner[1]
			var b=y+15*corner[2]+(1-2*corner[2])*k
			rect(a,b,3-k,1,c.ground)
			rect(a+(3-k if not corner[1] else -1),b,1,1,rim)
	if south>=0:
		Groves.path(self,i,j,s,paving)
		return
	if z>=46:
		Snow.way(self,i,j,s,paving)
		return
	var stone=paving.darkened(0.10)
	var sun=paving.lightened(0.18)
	var u=x+2+s%6
	var v=y+3+s*3%7
	if main or s%3==0:
		rect(u,v+1,6,2,stone)
		rect(u+1,v,4,2,sun)
		rect(u+2,v+1,3,1,paving)
		rect(u+5,v+4,3,1,stone)
		rect(u+6,v+3,2,1,sun)
	else:
		rect(u,v,3,1,stone)
		rect(u+5,v+5,2,1,sun)
	if s%6==0:rect(x+13,y+5,1,1,rim)

func water(i,j,s):
	var x=i*16
	var y=j*16
	var shore=Color("ffdb91") if z==3 else c.water.lerp(Color("c5ffff"),0.48)
	var foam=Color("fff0ad") if z==3 else c.water.lerp(Color("efffe7"),0.8)
	var bank=c.cliff.lerp(c.ground,0.3)
	var top=code(i,j-1) not in ["~","=",""]
	var bottom=code(i,j+1) not in ["~","=",""]
	var left=code(i-1,j) not in ["~","=",""]
	var right=code(i+1,j) not in ["~","=",""]
	rect(x,y,16,16,c.water)
	if south>=0:river_surface(i,j,s,top,bottom,left,right)
	elif z>=46:Snow.lagoon(self,i,j,s)
	elif z>=38:
		Dunes.pool(self,i,j,s,top,bottom,left,right)
		if z==42:
			shore=Color("ffbd5a")
			foam=Color("ffef90")
	elif z>=30:
		river_surface(i,j,s,top,bottom,left,right)
	if z in [18,24,29] and s%4==1:
		for k in 3:rect(x+2+k*2,y+6-k,4+k,1,shore)
		rect(x+5,y+4,5,1,foam)
		rect(x+4,y+7,7,1,c.water.darkened(0.14))
	elif s%5==0:
		rect(x+3,y+7,10,3,c.water.darkened(0.055))
		rect(x+7,y+5,7,2,c.water.darkened(0.05))
	if top:
		rect(x,y,16,6,c.water.darkened(0.19))
		rect(x,y,16,4,bank.darkened(0.24))
		rect(x,y,16,2,bank)
		rect(x+2+s%5,y+2,6,1,bank)
		rect(x,y+4,16,1,shore)
		rect(x+3,y+4,4,1,foam)
	if bottom:
		rect(x,y+13,16,3,shore)
		rect(x,y+14,16,1,foam)
		rect(x,y+15,16,1,bank)
	for side in 2:
		if (right if side else left):
			var a=x+side*15
			var d=1-side*2
			rect(a,y,1,16,bank)
			rect(a+d,y,1,16,shore)
			rect(a+d*2,y+3+s%6,1,5,shore)
			rect(a+d,y+s%9,1,3,foam)
			if s%3==0 and z not in [3,5,6,10,42]:
				for k in 3:
					var h=3+(s+k)%5
					rect(a+d*k,y+10-h,1,h,c.shade)
					rect(a+d*k,y+9-h,1,2,c.tip)

# Low water exposes damp sand and a band of polished shingle. Use the
# same cells as the collision layer so only real bridges are planked.
func shoal(i,j,s):
	var x=i*16
	var y=j*16
	var open_sand=Color("ecd498").lerp(c.trail,0.32)
	if z in [35,36,37]:open_sand=c.stone.lerp(Color("eaf9ed"),0.58)
	var wet=open_sand.lerp(c.water,0.29).darkened(0.07)
	var edge=wet.lerp(c.water,0.45)
	var shine=open_sand.lightened(0.47)
	rect(x,y,16,16,open_sand)
	for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
		if code(i+d.x,j+d.y)!="~":continue
		for n in 16:
			var u=x+(n if d.y else 15 if d.x>0 else 0)
			var v=y+(n if d.x else 15 if d.y>0 else 0)
			var depth=2+(s+n/5+abs(n-8)/4)%3
			for k in range(depth):
				rect(u-d.x*k,v-d.y*k,1,1,edge if not k else wet)
			if (s+n/3)%3:rect(u-d.x*depth,v-d.y*depth,1,1,shine)
	var dark=wet.lerp(c.cliff,0.32)
	for k in 4:
		var u=x+2+(s+k*7)%12
		var v=y+3+(s*7+k*5)%12
		var w=1+(s+k)%3
		rect(u,v,w,1,wet)
		rect(u,v-1,w,1,shine)
	if s%3:
		var u=x+4+s%8
		var v=y+3+s*3%10
		rect(u-2,v,5,2,dark)
		rect(u-1,v-1,3,1,c.stone)
		rect(u-1,v-1,2,1,shine)
		rect(u+1,v+2,3,1,wet)
	else:
		rect(x+4,y+7,5,2,wet)
		rect(x+5,y+6,3,2,Color("ec9b83"))
		rect(x+6,y+6,1,2,shine)

func river_surface(i,j,s,top,bottom,left,right):
	var x=i*16
	var y=j*16
	var far=c.water.lerp(c.cliff,0.28)
	var bright=c.water.lerp(Color("adfff4"),0.19)
	var near=c.water.lerp(c.tip,0.12)
	if top or left or right or bottom:
		var tint=c.water.lightened(0.055)
		if left:rect(x,y,5+s%4,16,tint)
		if right:rect(x+8+s%4,y,8-s%4,16,tint)
		if top:rect(x,y,16,9,tint)
		if bottom:rect(x,y+10,16,6,tint)
		for n in 4:
			var a=x+3+(s+n*7)%9
			var b=y+3+(s*5+n*11)%10
			rect(a-1,b,3,1,near)
			rect(a,b+1,2,1,far)
		if s%4==1:
			oval(x+7,y+8,5,2,c.water.darkened(0.16))
			oval(x+7,y+7,4,2,far)
			rect(x+6,y+5,3,1,bright)
			rect(x+3,y+9,6,1,bright)
	else:
		# Offset vertical bands by different amounts so the reflected sky
		# breaks into horizontal patches across tile boundaries.
		for r in 8:
			var line=y+r*2
			var offset=(line/4)*3+(line/22)*9
			var streak=posmod(x+offset,69)
			var bank=clampi(26-streak,0,16)
			if bank:rect(x,line,bank,2,c.water.lerp(far,0.33))
			if streak>53:rect(x+69-streak,line,streak-53,2,c.water.lerp(far,0.33))
	if s%3==1:
		rect(x+2,y+8,7,1,bright)
		rect(x+8,y+7,4,1,bright)
		rect(x+5,y+10,3,1,near)

func bridge(i,j,s):
	var x=i*16
	var y=j*16
	var along=code(i-1,j) in ["=","p"] and code(i+1,j) in ["=","p"]
	if z in [0,1]:along=z==0
	elif z>=14:along=code(i-1,j) in ["p","=","X"] or code(i+1,j) in ["p","=","Y"]
	rect(x,y,16,16,Color("69404a"))
	for k in 4:
		var shade=Color("be7048") if (s+k)%3 else Color("d58450")
		if along:
			rect(x+k*4+1,y,3,16,shade)
			rect(x+k*4+1,y,1,16,Color("f5b36c"))
			rect(x+k*4+2,y+(s+k*7)%11,1,4,Color("a9614a"))
		else:
			rect(x,y+k*4+1,16,3,shade)
			rect(x,y+k*4+1,16,1,Color("f5b36c"))
			rect(x+(s+k*7)%11,y+k*4+2,4,1,Color("a9614a"))
	for side in [-1,1]:
		if along and code(i,j+side)!="=":
			var b=y+6+side*6
			rect(x,b,16,4,Color("633844"))
			rect(x,b+1,16,1,Color("ffbb70"))
			rect(x+2,b,2,2,Color("975b43"))
		elif not along and code(i+side,j)!="=":
			var a=x+6+side*6
			rect(a,y,4,16,Color("633844"))
			rect(a+1,y,1,16,Color("ffbb70"))
			rect(a,y+3,2,2,Color("975b43"))
func grass_floor(i,j,s):
	var x=i*16
	var y=j*16
	var root=c.shade.lerp(c.grass,0.36)
	var middle=c.shade.lerp(c.grass,0.69)
	rect(x,y,16,16,root)
	if code(i,j-1)!="g":rect(x,y,16,3,c.ground)
	if code(i,j+1)!="g":
		rect(x,y+14,16,2,c.shade)
		for k in 4:rect(x+k*4,y+14+(s+k)%2,2,1,middle)
	if code(i-1,j)!="g":
		rect(x,y,1,16,c.ground)
		rect(x+1,y,1,16,c.shade)
	if code(i+1,j)!="g":rect(x+15,y,1,16,c.ground)
	for k in 3:rect(x+(s*7+k*3)%12,y+3+(s+k*7)%12,4,1,middle)

func tuft(x,y,s):
	var low=c.shade
	var mid=c.grass
	var top=c.tip
	var pale=mid.lerp(top,0.5)
	var height=6+s%3
	var tilt=1 if s%7>3 else -1
	# A dark shared root, two stepped side leaves and a taller folded blade.
	rect(x-3,y-2,7,3,low)
	rect(x-2,y-3,5,2,low)
	rect(x-1,y-height+1,3,height-1,low)
	rect(x,y-height,1,height-2,pale)
	rect(x+tilt,y-height-1,1,3,top)
	rect(x+tilt,y-height+2,1,3,mid)
	for side in [-1,1]:
		var h=3+(s+side)%3
		rect(x+side*2-1,y-h+1,3,h-1,mid)
		rect(x+side*3-1,y-h,2,2,pale)
		rect(x+side*4-1,y-h-1,2,1,top if s%3 else pale)
		rect(x+side*2,y-2,1,2,low)
	rect(x-1,y-3,2,3,mid)
	if s%8==0:
		rect(x+1,y-5,2,3,c.bloom)
		rect(x,y-4,4,1,c.bloom)
		rect(x+1,y-5,1,1,Color("fff2bb"))

func tufts(x,y,s):
	tuft(x+4,y+7,s)
	tuft(x+12,y+6+s%2,s+3)
	tuft(x+5,y+14-s%2,s*3+1)
	tuft(x+12,y+14,s*13+2)

func lily(x,y,s):
	oval(x,y+1,6,3,c.water.darkened(0.34))
	oval(x,y,6,3,Color("277766"))
	rect(x-4,y-2,7,2,Color("6cb863"))
	rect(x,y,6,1,c.water)
	if s%4!=1 or z in [1,9,13]:
		rect(x-2,y-5,5,4,Color("d56496"))
		rect(x-3,y-5,7,2,Color("ffa4aa"))
		rect(x-1,y-7,3,4,Color("fff1c2"))

func cliff(i,j,s):
	var x=i*16
	var y=j*16
	var foot=code(i,j+1) not in ["#",""]
	var ridge=c.stone.lightened(0.22)
	var mid=c.stone
	var low=c.cliff
	var surface=c.ground if z==8 else c.stone
	rect(x,y,16,16,low)
	if not foot:
		rect(x,y,16,16,surface)
		if s%3==0:
			rect(x+2,y+5,8,1,surface.darkened(0.14))
			rect(x+3,y+4,6,1,surface.lightened(0.19))
			rect(x+11,y+10,2,2,mid.darkened(0.18))
		if code(i-1,j)!="#":rect(x,y,2,16,low)
		if code(i+1,j)!="#":rect(x+14,y,2,16,low)
		if code(i,j-1)!="#":rect(x,y,16,2,low)
		if s%5==0:rock(x+8,y+10,s)
		return
	for k in 4:
		var h=7+(s*17+k*3)%7
		var a=x+k*4
		rect(a,y,4,h,mid.darkened(0.22))
		rect(a,y,2,h-1,mid)
		rect(a+1,y+h-2,3,2,mid.darkened(0.17))
		if k%2:rect(a,y+h-3,4,1,low)
	var high=3+s%3
	rect(x,y,16,high,surface)
	rect(x,y+high,16,1,ridge)
	rect(x+s%7,y+high+1,5,1,ridge)
	if z==8:
		rect(x,y+high-2,16,2,Color("f7fcff"))
		rect(x+3,y+high,2,s%5+1,Color("c5f3fa"))
	if s%4==0:
		rect(x+1,y+12,6,2,mid)
		rect(x+2,y+11,4,1,ridge)
		rect(x+3,y+14,2,1,low)
	if z in [5,6,10,13] and s%3==0:crystals(x+9,y+7,s)

func rock(x,y,s):
	var mid=c.stone
	oval(x,y,6,3,c.cliff)
	rect(x-4,y-5,8,5,mid)
	rect(x-2,y-7,6,4,mid.lightened(0.16))
	rect(x-2,y-6,4,1,c.ground if z==8 else mid.lightened(0.42))
	rect(x+1,y-4,4,3,mid.darkened(0.13))
	rect(x-3,y,6,1,mid.darkened(0.28))
	if s%2:
		rect(x-7,y+1,5,2,c.cliff)
		rect(x-6,y,3,1,mid)

func crystals(x,y,s):
	for i in [-4,3,0]:
		var h=11-abs(i)+s%4
		rect(x+i-2,y-h,5,h,c.cliff)
		rect(x+i-1,y-h-1,3,h,c.bloom.darkened(0.15))
		rect(x+i-1,y-h,1,h-2,c.bloom.lightened(0.44))
		rect(x+i,y-h-2,1,4,c.tip.lightened(0.35))

func flower(x,y,col):
	rect(x-1,y+1,2,4,c.shade)
	rect(x-3,y+2,2,1,c.grass)
	rect(x+1,y+3,2,1,c.grass)
	rect(x-2,y-1,5,2,col)
	rect(x-1,y-2,3,4,col)
	rect(x-1,y-1,2,2,Color("ffdb62"))
	rect(x-1,y-2,1,1,Color("ffefd2"))

func detail(x,y,s):
	x+=8
	y+=11
	match z:
		0,1,7,11,16,23,26,30,34,37:
			flower(x-4,y-2,c.bloom)
			flower(x+3,y-5,Color("fff3b9"))
			if s%2:flower(x+4,y,c.bloom.lightened(0.14))
		2:
			if s%2:
				for k in 2:
					var a=x-4+6*k
					var h=10+s%8+k*5
					rect(a-1,y-h,4,h,c.bark)
					rect(a,y-h,2,h-1,c.tip)
					for l in 3:
						var b=y-h+3+l*7
						if b>y:break
						rect(a-1,b,4,1,c.shade)
						rect(a+2,b-2,3,2,c.leaf)
						rect(a+4,b-3,2,1,c.grass)
			else:flower(x,y-3,Color("ffefa7"))
		3:
			if s%2:rock(x,y,s)
			else:
				rect(x-2,y-10,5,12,Color("557947"))
				rect(x-1,y-12,3,13,Color("87ac58"))
				for i in [-1,1]:
					rect(x+i*4-1,y-7+i,3,5,Color("779441"))
					rect(x+i*3-1,y-4+i,3,2,Color("5e783e"))
				rect(x-1,y-12,3,2,c.bloom)
		4,20:
			rect(x-4,y-2,8,3,c.stone)
			rect(x-3,y-4,6,4,Color("fff0ca"))
			for i in [-2,0,2]:rect(x+i,y-4,1,3,Color("f3967b"))
			rect(x-1,y,3,1,Color("e17e6e"))
		5,6,8,10,13,17,21,27,35,36:
			if s%3==0:crystals(x,y,s)
			else:rock(x,y,s)
		14,25,31,32:
			oval(x,y,6,2,c.ground.darkened(0.12))
			for i in [-3,0,3]:
				var h=4+(s+i*2)%5
				rect(x+i,y-h,1,h,c.shade)
				rect(x+i+1,y-h+2,1,h-2,c.grass)
				rect(x+i-1,y-h-2,2,3,Color("934439") if i else Color("ce7246"))
				rect(x+i-1,y-h-2,1,1,Color("ffdf94"))
			if s%3==0:flower(x+5,y-2,c.bloom)
		15,28,22,19,24,33:
			for i in 3:
				var px=x-5+i*4
				var py=y-2-(s+i*3)%6
				match z:
					15,28:
						var glaze=Color("bbe6f1") if z==28 else Color("f59e5d")
						rect(px-1,py,4,3,c.cliff)
						rect(px-2,py-1,4,3,glaze)
						rect(px-1,py-1,1,2,Color("3969a2") if z==28 else c.stone)
						rect(px,py-2,2,2,glaze.lightened(0.32))
					19:
						var hue=c.leaf if (i+s)%2 else c.tip
						rect(px,py,4,2,hue)
						rect(px+1,py-1,2,4,hue.darkened(0.09))
						rect(px+2,py+2,1,2,c.bark)
					22:
						rect(px-2,py-1,6,3,Color("553b43"))
						rect(px-1,py-3,4,4,Color("464053"))
						rect(px-1,py-3,3,1,Color("938389"))
						rect(px-2,py-2,1,1,Color("a7988a"))
					24:
						rect(px-1,py,4,y-py,Color("859ab5"))
						rect(px-1,py,3,y-py-1,Color("c7e4ec"))
						rect(px-1,py-1,3,2,Color("fffdf7"))
		18,29:
			oval(x,y,6,2,c.ground.darkened(0.15))
			oval(x,y-2,5,2,c.ground.lightened(0.23))
			rect(x-3,y-4,5,2,Color("f5fcff"))
			if s%2:
				rect(x+2,y-7,1,5,c.shade)
				rect(x,y-7,3,2,c.leaf)
				rect(x+3,y-9,3,2,c.leaf)
				rect(x+4,y-10,2,1,Color("ffffff"))
		9,12:
			oval(x,y,6,2,c.shade)
			rect(x-1,y-7,3,7,Color("eadfcf"))
			oval(x,y-7,6,3,c.bark)
			oval(x,y-8,5,3,c.bloom.darkened(0.12))
			rect(x-2,y-10,2,2,c.tip.lightened(0.6))
			rect(x+2,y-8,2,1,Color("ffe8cb"))

func wood(i,j,s):
	var x=i*16+8
	var y=j*16+16
	var edge=code(i,j+1) not in ["#",""]
	var isolated=code(i-1,j)!="#" or code(i+1,j)!="#"
	if not isolated and j%2!=i%2:
		if edge:
			rect(x-8,y-9,16,9,c.ground.darkened(0.20))
			bush(x,y-5,8,5,s)
		return
	y+=1-s%3
	if edge:rect(x-8,y-7,16,9,c.ground.darkened(0.28))
	oval(x,y-1,9,3,c.bark)
	rect(x-4,y-12,9,12,Color("563c42"))
	rect(x-3,y-10,5,10,Color("9b5940"))
	rect(x-3,y-4,1,4,Color("dd8955"))
	rect(x-6,y-2,4,2,Color("85523d"))
	if z in [1,12] or (z==2 and s%3==0):
		for n in 3:
			var w=13-n*2
			var base=y-5-n*8
			for a in range(w-1,-1,-1):
				var width=w-a
				rect(x-width,base-a,2*width+1,2,c.bark)
				rect(x-width+1,base-a,width*2-1,1,c.leaf.darkened(0.34))
				rect(x-width+1,base-a,width,1,c.leaf)
				if a%3==1:rect(x-width+1,base-a-1,4,1,c.leaf.lightened(0.28))
		return
	bush(x,y-14,13,10,s)
	bush(x-6,y-18,8,7,s+5)
	bush(x+5,y-20,9,8,s+7)
	bush(x-1,y-26,10,8,s+11)
	if s%7==0:flower(x-4,y-21,c.bloom)

func bush(x,y,w,h,s):
	var mid=c.leaf.lerp(c.grass,0.08+0.12*(s%2))
	var shade=mid.lerp(c.bark,0.49)
	var light=mid.lerp(c.tip,0.56)
	oval(x,y,w,h,c.bark)
	oval(x,y-1,w-1,h-2,shade)
	oval(x-1,y-2,w-2,h-2,mid)
	oval(x-3,y-3,w-5,maxi(2,h-5),light)
	rect(x-3,y-h+1,4,2,c.tip)
	for k in 4:
		var a=x-w+2+posmod(s+k*11,2*w-5)
		var b=y+posmod(s*3+k*7,h)-h/2
		rect(a,b,2+(k%2),2,shade if k%2 else light)
		rect(a+1,b-1,1,1,mid)
