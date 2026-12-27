extends RefCounted
# Small, repeatable details baked into the outdoor tiles. A separate hash per
# feature keeps the ripple pattern independent from encounters and combat.
static func floor_tile(t,x,y,s):
	var c=t.c
	var i=x/16
	var j=y/16
	var warm=t.z in [38,40,41,42]
	var bloom=t.z in [39,43]
	var dark=t.z in [44,45]
	var shade=c.ground.lerp(c.cliff,0.17)
	var light=c.ground.lerp(c.trail,0.56)
	var gold=light.lightened(0.14)
	var ring=sin(x*0.06+y*0.035)+sin(y*0.11+i)
	if s%3==0:
		var wash=c.ground.lerp(c.trail,0.16) if ring>0 else c.ground.lerp(c.stone,0.075)
		t.oval(x+8,y+8,7,4,wash)
		t.rect(x+1,y+8,12,4,wash)
	# An asymmetric lee side and one bright edge on a dune.
	if s%4!=2 and (warm or s%3==1):
		for k in 8:
			var amount=roundi(sin((x+k*2)*0.074+j*5)*1.8)
			var yy=y+6+amount
			t.rect(x+k*2,yy,2,1,light)
			if s%3==0:t.rect(x+k*2,yy+1,2,1,shade)
			if s%4==1 and k<5:t.rect(x+k*2,yy+4,2,1,light)
	for n in 3:
		var a=x+1+(s*7+n*4)%12
		var b=y+1+(s*19+n*7)%13
		t.rect(a,b,1+s%2,1,shade if n else gold)
	if s%7==3 and warm:
		# Two sets of tracks from different-sized travellers.
		for k in 3:
			var left=x+1+k*5
			var high=y+4+k*2
			t.rect(left,high,2,2,shade)
			t.rect(left,high,1,1,c.stone)
			t.rect(left+2,high+3,2,1,shade)
			t.rect(left+2,high+4,1,1,gold)
	if dark and s%4==0:
		for k in 3:
			var px=x+2+(s*7+k*5)%11
			var py=y+5+(s*13+k*3)%8
			t.rect(px-1,py,4,2,c.stone)
			t.rect(px,py-2,2,3,c.grass)
			t.rect(px,py-2,2,1,c.tip)
	if t.code(i,j-1)=="#":
		t.rect(x,y,16,4,shade)
		t.rect(x+2,y+4,7+s%6,1,shade)
		t.rect(x,y,16,2,c.ground.lerp(c.cliff,0.36))
	if t.code(i-1,j)=="#":t.rect(x,y,2,16,shade)
	if t.code(i,j+1)=="#":t.rect(x+3,y+14,9,1,light)
	if bloom and (s%5==0 or t.code(i+1,j)=="~" or t.code(i-1,j)=="~"):
		brush(t,x+7,y+10,s)

static func brush(t,x,y,s):
	var c=t.c
	t.oval(x,y+1,5,1,c.stone)
	for k in 4:
		var height=3+(s+7*k)%6
		var xx=x+k*2-3
		var tilt=1 if k>1 else -1
		t.rect(xx,y-height,1,height+1,c.leaf)
		t.rect(xx+tilt,y-height,1,height-2,c.grass)
		t.rect(xx+tilt,y-height,1,1,c.tip)
		if s%3==0 and k%2==0:
			t.rect(xx-1,y-height-1,3,2,c.bloom)
			t.rect(xx-1,y-height-2,2,1,Color("fff5cd"))

static func wall(t,i,j,s):
	var c=t.c
	var x=i*16
	var y=j*16
	var edge=t.code(i+1,j)!="#" or t.code(i-1,j)!="#"
	var peak=t.code(i,j-1)!="#"
	var foot=t.code(i,j+1)!="#"
	var rim=c.stone.lerp(c.trail,0.43)
	var side=c.stone.lerp(c.cliff,0.67)
	var fall=c.cliff.darkened(0.13)
	var base=c.stone
	t.rect(x,y,16,16,base)
	if not foot:
		# Wind-cut rock strata. Bands span several tiles, with isolated chips.
		for n in 2:
			var h=4+n*7
			var cut=2+(s*5+n*11)%12
			t.rect(x+cut,y+h,16-cut,1,base.lerp(c.cliff,0.32))
			t.rect(x,y+h-1,cut,1,base.lerp(c.trail,0.16))
		if peak:
			t.rect(x,y,16,2,c.cliff)
			t.rect(x,y+2,16,2,rim)
			t.rect(x+2+s%5,y+4,6,1,rim)
		if edge:
			var left=t.code(i-1,j)!="#"
			var px=x if left else x+12
			t.rect(px,y,4,16,side)
			t.rect(px if left else px+2,y,2,16,c.cliff)
			t.rect(px+3 if left else px,y+2,1,9,rim)
		if s%4==1:
			t.rect(x+4,y+7,7,2,side)
			t.rect(x+5,y+6,5,2,rim)
			t.rect(x+11,y+10,2,2,c.cliff)
		return
	t.rect(x,y+4,16,12,fall)
	for k in 3:
		var h=[12,10,14][(s+k)%3]
		var px=x+k*5
		t.rect(px,y+5,5,h-4,side)
		t.rect(px+1,y+5,2,h-6,base)
		t.rect(px,y+h,3,2,c.cliff)
		t.rect(px+1,y+h-3,4,1,c.cliff)
	t.rect(x,y+3,16,2,rim)
	t.rect(x+2,y+5,4+s%6,1,rim)
	t.rect(x+s%8,y+14,7,1,side)

static func pool(t,i,j,s,top,bottom,left,right):
	var c=t.c
	var x=i*16
	var y=j*16
	var lava=t.z==42
	var night=t.z>=44
	var deep=c.water.lerp(c.cliff,0.43 if lava else 0.27)
	var shine=Color("ffdc71") if lava else c.water.lerp(Color("acfff3"),0.28)
	var rim=Color("ff983c") if lava else c.water.lerp(c.tip,0.17)
	var shade=c.water.lerp(deep,0.6)
	for k in 8:
		var wave=roundi(sin((x+k*2)*0.14+j)*2)
		if left or right:
			var w=6+wave
			t.rect(x if left else x+16-w,y+k*2,w,2,rim)
		if top or bottom:
			var h=7+wave
			t.rect(x+k*2,y if top else y+16-h,2,h,rim)
	if not (left or right or top or bottom):
		t.rect(x,y,16,16,deep)
		t.rect(x+1+s%3,y+4,11,4,shade)
		t.rect(x+3,y+7,8,3,c.water)
	if lava:
		for k in 3:
			var px=x+3+(s*11+k*3)%10
			var py=y+4+(s*3+k*7)%9
			t.rect(px-2,py,4,2,c.cliff)
			t.rect(px-1,py-1,2,1,c.stone)
			t.rect(px-2,py+2,3,1,shine)
	elif s%4==0 or night:
		t.rect(x+2,y+6+s%3,7,1,shine)
		t.rect(x+5,y+7+s%3,5,1,shine)
		if s%2:
			t.rect(x+11,y+4,1,3,shine)
			t.rect(x+10,y+5,3,1,shine)
