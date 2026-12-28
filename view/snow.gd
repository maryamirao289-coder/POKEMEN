extends RefCounted
# North coast tiles are baked into the same deterministic base as the other
# regions. All relief follows the collision grid, including stepped shores.
static func floor_tile(t,i,j,s):
	var c=t.c
	var x=i*16
	var y=j*16
	var frost=c.ground.lightened(0.22)
	var hollow=c.ground.lerp(c.stone,0.24)
	var dark=c.ground.lerp(c.cliff,0.24)
	var tile=c.ground
	if s%4==1:tile=c.ground.lightened(0.025)
	t.rect(x,y,16,16,tile)
	if t.code(i,j-1) in ["#","h","l"]:
		t.rect(x,y,16,4,hollow)
		t.rect(x,y,16,2,dark)
		t.rect(x+1+s%6,y+4,7,1,hollow)
	if t.code(i,j+1)=="~":t.rect(x,y+14,16,2,frost)
	if t.code(i-1,j)=="~":t.rect(x,y,2,16,frost)
	if t.code(i+1,j)=="~":t.rect(x+14,y,2,16,frost)
	var a=x+3+s%6
	var b=y+4+s*19%9
	if t.code(i,j)=="." and s%5==0:
		# Drifts pile along the edges of the packed paths.
		var right=t.code(i+1,j)=="p"
		if right or t.code(i-1,j)=="p":a=x+(10 if right else 2)
		t.rect(a-2,b,7,3,hollow)
		t.rect(a-1,b-1,6,3,frost)
		t.rect(a,b-2,3,1,frost)
		t.rect(a+4,b+1,2,1,tile)
		if t.z in [47,49]:
			for q in 3:
				t.rect(a+q,b-q,1,2,c.bark)
				t.rect(a-2+q,b-q,2,1,c.bloom if q==2 else c.leaf)
			t.rect(a+2,b-3,2,1,c.leaf)
		return
	match s%9:
		0,1:
			t.rect(a-2,b,7,2,hollow)
			t.rect(a,b-1,4,2,frost)
			t.rect(a+4,b-2,2,1,frost)
		2:
			t.rect(a,b,2,4,hollow)
			t.rect(a+3,b-3,2,4,hollow)
			t.rect(a,b+3,2,1,frost)
			t.rect(a+3,b,2,1,frost)
		3:
			for n in 3:
				t.rect(a+n*2,b+abs(n-1),1,2,c.grass)
				t.rect(a+n*2,b-1+abs(n-1),1,1,c.bloom if n==1 else c.tip)
		_:
			t.rect(a,b,2,1,frost)
			t.rect(a+4,b+1,1,1,frost)
			if s%5==0:t.rect(a+3,b-1,3,1,hollow)

# A gramophone or lamp on a finger pier should have a visible base. As with
# bridges, these planks follow the existing map. Objects remain impassable.
static func is_pier(t,i,j):
	var edges=[t.code(i,j-1),t.code(i,j+1),t.code(i-1,j),t.code(i+1,j)]
	return edges.count("~")>=2 or "~" in edges and "=" in edges

static func pier(t,i,j,s):
	var x=i*16
	var y=j*16
	var base=Color("543655")
	t.rect(x,y,16,16,base)
	for n in 4:
		var sy=y+n*4
		t.rect(x+1,sy,14,3,Color("b06a50") if (s+n)%2 else Color("cd8159"))
		t.rect(x+1,sy,14,1,Color("edaa6e"))
		t.rect(x+2+(s+n*5)%8,sy+1,4,1,Color("a65750"))
	for a in [x,x+12]:
		t.rect(a,y+11,4,5,base)
		t.rect(a,y+11,4,2,Color("f0cf90"))
		t.rect(a+1,y+11,2,1,Color("fff3c8"))
		t.rect(a+1,y+13,1,2,Color("b16952"))

static func way(t,i,j,s,paving):
	var x=i*16
	var y=j*16
	var dark=paving.darkened(0.16)
	var light=paving.lightened(0.22)
	var rim=paving.lerp(t.c.ground,0.43)
	var a=x+3+s%4
	var b=y+3+s*3%6
	var mode=t.z-46
	if mode==3:
		# Expansion joints in the foundry's metal walkway.
		var vertical=t.path_tile(i,j+1) and t.path_tile(i,j-1)
		if vertical or i%2==1:
			if vertical:
				t.rect(x+2,y+7,12,2,dark)
				t.rect(x+2,y+9,12,1,light)
			else:
				t.rect(x+7,y+2,2,12,dark)
				t.rect(x+9,y+2,1,12,light)
			for dx in [3,11]:
				for dy in [3,11]:
					t.rect(x+dx,y+dy,2,2,dark)
					t.rect(x+dx,y+dy,1,1,Color("ffd977"))
			return
	elif mode in [2,5] and s%4==0:
		var glow=paving.lerp(t.c.tip,0.52)
		for k in range(-3,4):
			t.rect(x+8-(3-absi(k)),y+8+k,7-2*absi(k),1,dark)
		t.rect(x+8,y+5,1,6,glow)
		t.rect(x+6,y+8,5,1,glow)
		t.rect(x+8,y+8,1,1,Color("f6ffda"))
		return
	elif mode in [0,1,4] and s%5==2:
		for k in 2:
			t.rect(a+k*4,b+k*3,2,3,dark)
			t.rect(a+k*4,b+k*3+2,2,1,rim)
		return
	if s%3:
		t.rect(a,b+1,4+s%3,2,dark)
		t.rect(a+1,b,2+s%3,2,light)
		t.rect(a+5,b+4,2,1,dark)
	else:
		t.rect(a,b,2,1,light)
		t.rect(a+5,b+4,2,1,dark)
	if t.code(i,j+1) in [".","g"]:
		t.rect(x+2+s%5,y+13,6,2,rim)
		t.rect(x+3+s%5,y+12,3,1,rim)
	if t.code(i,j-1) in [".","g"]:t.rect(x+4+s%6,y+1,4,2,rim)

static func bluff(t,i,j,s):
	var c=t.c
	var x=i*16
	var y=j*16
	var face=t.code(i,j+1)!="#"
	var tone=c.stone.lerp(c.cliff,0.25)
	var deep=c.stone.lerp(c.cliff,0.73)
	var cap=c.ground.lerp(c.stone,0.38)
	var ice=c.ground.lightened(0.46)
	t.rect(x,y,16,16,tone)
	if face:
		t.rect(x,y+9,16,7,deep)
		t.rect(x,y+14,16,2,c.cliff)
		for k in 4:
			var h=4+(s*3+k*29)%7
			t.rect(x+4*k,y+3,3,h,tone if k%2 else c.stone)
			t.rect(x+4*k,y+h,3,2,deep)
		t.rect(x,y,16,4,cap)
		t.rect(x,y,16,2,ice)
		for k in 3:
			var a=x+2+k*5
			var d=(s*11+k*7)%6
			t.rect(a,y+2,2,d+3,cap)
			t.rect(a,y+2,1,d+1,ice)
	else:
		for k in 4:
			var a=x+(s+k*7)%12
			var b=y+(s*11+k*3)%13
			t.rect(a,b,4,2,deep)
			t.rect(a,b-1,3,1,c.stone)
		if t.code(i,j-1)!="#":
			t.rect(x,y,16,3,deep)
			t.rect(x,y+2,16,1,cap)
	if t.code(i-1,j)!="#":
		t.rect(x,y,2,16,deep)
		t.rect(x,y,1,16,cap)
	if t.code(i+1,j)!="#":
		t.rect(x+13,y,3,16,deep)
		t.rect(x+15,y,1,16,c.cliff)

static func lagoon(t,i,j,s):
	var c=t.c
	var x=i*16
	var y=j*16
	var deep=c.water.lerp(c.cliff,0.3)
	var pale=c.water.lerp(c.ground,0.28)
	var ice=c.ground.lightened(0.48)
	t.rect(x,y,16,16,deep)
	if t.code(i,j-1)!="~" or t.code(i,j+1)!="~":
		t.rect(x,y,16,16,c.water)
		t.rect(x+2+s%4,y+6,8,1,pale)
	if t.z==49:
		# The furnaces reflect off the warm channel.
		for k in 3:
			var col=c.water.lerp(Color("ffcd90"),0.25 if k==0 else 0.13)
			t.rect(x+2+(k+s)%6,y+3+k*3,8-k*2,1,col)
	elif s%8==0:
		var b=y+4+s%7
		t.rect(x+2,b+1,12,4,pale)
		t.rect(x+2,b,12,3,c.ground)
		t.rect(x+4,b-1,8,3,ice)
		t.rect(x+12,b+3,2,1,ice)
	else:
		for k in 2:t.rect(x+(s+k*7)%10,y+(s*2+k*5)%15,5,1,pale if k else c.water)
	# Strips of blue ice break up the straight snow line along the water.
	if t.code(i,j-1) not in ["~","="]:
		var side=x+1+s%6
		t.rect(side,y+5,8,3,pale)
		t.rect(side+1,y+5,6,2,c.ground)
		t.rect(side+2,y+5,4,1,ice)
	if t.code(i,j+1) not in ["~","="] and s%3==0:
		t.rect(x+4,y+11,8,3,pale)
		t.rect(x+6,y+10,4,3,c.ground)
