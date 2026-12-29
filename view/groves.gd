extends RefCounted
# Terraces, water meadows, tiled lanes, tea rows and crystalline salt.
# Only the bases go into the cached image. Tips and glints move at runtime.
static func build(t,i,j,s):
	var c=t.c
	var x=i*16
	var y=j*16
	var n=t.south
	match t.grid[j][i]:
		"#":
			if n in [5,6]:
				t.cliff(i,j,s)
				if s%4==0:
					t.rect(x+3,y+4,6,1,c.tip)
					t.rect(x+6,y+3,2,3,c.bloom)
			else:
				t.rect(x,y,16,16,c.cliff)
				t.bush(x+7,y+7,9,8,s)
				if t.code(i,j+1)!="#":
					t.rect(x,y+13,16,3,c.cliff.darkened(0.09))
					t.rect(x+4+s%7,y+14,3,1,c.stone)
					t.rect(x+2,y+12,3,2,c.leaf)
					t.rect(x+12,y+13,2,2,c.leaf)
		"~":
			if n==7:
				var shade=c.water.lerp(Color("6d89c2"),0.3)
				t.rect(x,y,16,16,shade)
				t.oval(x+6,y+10,8,4,Color("97d5ec"))
				t.oval(x+7,y+8,6,3,Color("c2eef1"))
				t.rect(x+3,y+6,6,1,Color("ecf9ff"))
			else:
				t.water(i,j,s)
				if n in [0,1,2] and s%7==2:t.lily(x+8,y+10,s)
				if n==6:t.rect(x+1,y+4+s%9,10+s%4,1,Color("a0edfc"))
		"=":
			t.bridge(i,j,s)
			if n in [0,3] and s%2==0:
				t.rect(x+1,y+2,1,12,Color("ffda76"))
				t.rect(x+2,y+4,1,2,Color("855044"))
				t.rect(x+5,y+3,1,8,Color("ebc568"))
		"g":
			t.grass_floor(i,j,s)
			# Break the straight silhouette at the edges. The plant roots still
			# stop in the same cell used by the encounter and radar layers.
			if t.code(i,j-1)!="g":
				t.rect(x+1,y+2,14,3,c.ground)
				t.oval(x+6+s%4,y+5,5+s%2,2,c.grass)
				t.rect(x+5,y+3,4,1,c.tip)
			if t.code(i,j+1)!="g":
				t.rect(x,y+14,16,2,c.ground)
				t.oval(x+8,y+13,6,2,c.shade)
			if s%3==0:
				t.tuft(x+4+s%8,y+12,s)
			if n==1:
				t.rect(x+1,y+9,14,3,c.shade)
				t.rect(x+2,y+11,11,1,c.tip)
		"X","Y","V","U","D","I","p":t.road(i,j,s)
		_:
			t.floor_tile(x,y,s)
			if t.code(i,j-1) in ["l","h","#"]:t.rect(x,y,16,3,c.shade.lerp(c.ground,0.5))
			if s%4==2 and t.grid[j][i]==".":
				var a=x+4+s%8
				var b=y+4+s*5%10
				t.rect(a-2,b+1,5,1,c.ground.darkened(0.15))
				t.rect(a-1,b-1,3,2,c.grass)
				t.rect(a+1,b-2,2,1,c.tip)
				if s%3==1:
					t.rect(a-2,b-4,3,3,c.bloom)
					t.rect(a-1,b-3,1,1,Color("fff6bd"))
	if n==5 and t.grid[j][i]=="~":
		t.rect(x+3,y+11,8,2,Color("f8a540"))
		t.rect(x+6,y+8,3,1,Color("ffe68c"))

static func path(t,i,j,s,road):
	var x=i*16
	var y=j*16
	var n=t.south
	var soft=road.darkened(0.11)
	var bright=road.lightened(0.18)
	if n in [2,5]:
		for k in 3:
			var u=x+2+posmod(s*5+k*9,5)
			var v=y+2+k*4
			var w=5+posmod(s+k,4)
			t.rect(u,v+1,w,3,soft)
			t.rect(u+1,v,w-2,3,road.lightened(0.07))
			t.rect(u+1,v,w-3,1,bright)
	elif n==6:
		for k in 3:
			var u=x+4+posmod(s+k*7,9)
			var v=y+4+posmod(s*9+k*5,9)
			t.rect(u-2,v,4,2,soft)
			t.rect(u-1,v-1,2,2,bright)
	else:
		var u=x+3+s%6
		var v=y+4+s*5%6
		t.rect(u-1,v+1,5,2,soft)
		t.rect(u,v,4,2,bright)
		t.rect(u+5,v-3,2,1,soft)
		if s%3==2:
			t.rect(u+3,v+4,3,1,bright)
			t.rect(u+4,v+5,2,1,soft)
	if n in [1,4]:
		for dir in [-1,1]:
			if t.code(i,j+dir)!="g":continue
			var v=y+(1 if dir<0 else 14)
			t.rect(x,v,16,2,t.c.bark.lerp(road,0.45))
			t.rect(x,v,16,1,bright)
