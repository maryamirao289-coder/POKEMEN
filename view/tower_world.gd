extends "res://view/painter.gd"

# The walkable silhouette, minimap and pointer hit boxes all use clockmaps.csv.
# Bake masonry and distant scenery once per landing. Only water, lights,
# travelling dust, actors and the current trail need to move between frames.
const ORIGIN=Vector2i(50,40)
const SIDE=20
const BRASS="ffc769"
const NAVY="172842"
const PALE="fff6cb"
const THEMES=[
	["203a4b","306574","44959a","9cded1","e0aa6e","fff0a6"],
	["412540","69384c","ac6048","de924c","edb573","ffe292"],
	["31525a","458069","65af68","a7da78","b6dd81","e0f2a6"],
	["292548","494782","6c72b3","a5b4ec","889ddb","d8deff"]
]
var stage=-1
var chapter=0
var land
var paints
var terrain:Texture2D
var paper:Image
var clock=0.0
var sites={}
var lights=[]
var signs={}
const RADAR=Vector2i(436,40)
const SYMBOLS={"N":MINT,"W":"96ee86","T":"ff7766","X":"fff5dc","A":"ffe290","B":"ed9d58"}

func cell(p:Vector2i)->Rect2:
	return Rect2(Vector2(ORIGIN+p*SIDE),Vector2(SIDE,SIDE))

func mark_at(pointer:Vector2)->Vector2i:
	var miss=Vector2i(-1,-1)
	if stage!=g.tower.floor_id or terrain==null:return miss
	if Rect2(RADAR,Vector2(land[0].length(),land.size())*2).has_point(pointer):
		var p=Vector2i((pointer-Vector2(RADAR))/2)
		if open(p.x,p.y):return p
	if g.ui.markers:
		for mark in signs:
			if signs[mark].has_point(pointer):return mark
	return miss

func open(x:int,y:int):
	return y>=0 and y<land.size() and x>=0 and x<land[y].length() and land[y][x]!="#"

func noise(x:int,y:int,t:int=0):
	return posmod(x*7381+y*1567+x*y*71+y*y*53+x*x*97+t*137+t*t*23+stage*43,1999)

func block(x:int,y:int,w:int,h:int,c:Color):
	if w>0 and h>0:paper.fill_rect(Rect2i(x,y,w,h),c)

func disk(x:int,y:int,w:int,h:int,c:Color):
	for i in range(-h,h+1):
		var span=roundi(w*sqrt(1.0-float(i*i)/((h+0.45)*(h+0.45))))
		block(x-span,y+i,span*2+1,1,c)

func stroke(x:int,y:int,endx:int,endy:int,c:Color,size=1):
	var length=maxi(1,maxi(absi(endx-x),absi(endy-y)))
	for n in length+1:
		var t=float(n)/length
		block(roundi(lerpf(x,endx,t)),roundi(lerpf(y,endy,t)),size,size,c)

func sky(high:Color,low:Color):
	paper.fill(high)
	for i in 22:
		var a=high.lerp(low,i/21.0)
		block(0,29+i*10,480,10,a)
		for j in 40:
			var f=noise(i,j)
			block(12*j,27+i*10+f%3,5+f%11,2,a)

func shaft(x:int,y:int,h:int,colors):
	block(x-5,y,11,h,colors[0])
	block(x-4,y,8,h,colors[1])
	block(x-3,y,5,h,colors[2])
	block(x-2,y,2,h,colors[3])
	for k in range(4,h,34):
		block(x-7,y+k,15,7,colors[0])
		block(x-6,y+k,13,5,colors[2])
		block(x-6,y+k,13,1,colors[3])
		for off in [-5,0,4]:
			block(x+off,y+k+2,2,2,colors[1])
			block(x+off,y+k+2,1,1,colors[3])

func cog(x:int,y:int,radius:int,colors,teeth:int):
	var inside=roundi(radius*0.67)
	var tooth=maxi(3,roundi(radius*0.24))
	for j in teeth:
		var angle=TAU*j/teeth
		var a=x+roundi((radius+1)*cos(angle))-tooth/2
		var b=y+roundi((radius+1)*sin(angle))-tooth/2
		block(a-1,b-1,tooth+2,tooth+3,colors[0])
		block(a,b,tooth,tooth,colors[2])
		block(a,b,tooth,1,colors[3])
	disk(x,y+1,radius+1,radius+1,colors[0])
	disk(x,y,radius,radius,colors[3])
	disk(x,y+1,radius-1,radius-1,colors[2])
	disk(x,y+1,inside+1,inside+1,colors[1])
	disk(x,y,inside,inside,colors[0])
	for j in 6:
		var angle=PI*j/3
		var a=roundi(inside*cos(angle))
		var b=roundi(inside*sin(angle))
		stroke(x-1,y-1,x-1+a,y-1+b,colors[2],3)
		stroke(x-1,y-1,x-1+a,y-1+b,colors[3])
	disk(x,y,5,5,colors[1])
	disk(x,y,4,4,colors[3])
	disk(x,y+1,3,3,colors[2])
	disk(x,y,1,1,colors[0])

func pumps():
	sky("123451","128c9e")
	for row in 7:
		for col in 26:
			var x=col*20-(row%2)*10
			block(x,25+row*9,19,8,["24556a","265365","285969"][noise(col,row)%3])
			block(x,25+row*9,18,1,"336477")
	var metal=["163249","225463","398a88","75cfc0"]
	for i in 6:
		var x=44+i*78
		disk(x,51,23,24,"18445b")
		disk(x,51,19,20,"357780")
		disk(x,51,17,19,"16334c")
		block(x-17,51,35,34,"123047")
		for j in 7:block(x-15+5*j,46,2,32,"215564")
		block(x-18,64,37,3,"3a887e")
		block(x-18,65,37,1,"215063")
		shaft(x+40,23,69,metal)
		var h=103+noise(i,stage)%34
		block(x-13,72,27,h-72,"54c8ce")
		for j in 7:
			var n=noise(j,i)
			block(x-12+j*4,72,3,h-72,["3195ad","6fd4d0","3db1c2"][n%3])
			block(x-12+j*4,73+n%9,1,8+n%17,"99eada")
		disk(x,h,26,5,"3aaabe")
		disk(x,h,20,4,"60d1cd")
		for j in 8:disk(x-15+4*j,h-1,3,1+noise(i,j)%4,"9cead8")
	for i in 420:
		var x=noise(i,1)%480
		var y=87+noise(i,3)%145
		var n=noise(i,2)
		block(x,y,2+n%13,1+n%2,["1b819f","288ba8","379fb3","195f88"][n%4])
		if n%7==2:block(x+1,y-1,3,1,"60c6c7")
	for x in [16,463]:
		shaft(x,8,231,metal)
		shaft(x+(-9 if x<240 else 9),0,235,metal)
		var a=22 if x<240 else 457
		cog(a,102,18,["18324b","6a443e","b46943","d9a85d"],10)
		cog(a,186,13,metal,9)
		block(a-4,101,8,86,"102a44")
		block(a-2,102,4,84,"247890")
		block(a-1,102,1,83,"73d2ca")
		for k in 7:block(a+4,112+k*10,5 if k%2 else 3,1,"a1e9d9")

func workshop():
	sky("693646","201a38")
	var dark=["271c33","3b263a","67384a","8f4f50"]
	for i in 11:
		var x=18+i*45
		var h=145+noise(i,stage)%75
		disk(x,59,16,17,"432438")
		disk(x,59,12,13,"c3603d")
		block(x-12,59,25,h-59,"ffb852")
		for k in 7:block(x-12,59+k*13,25,12,Color("d37243").lerp("883646",k/7.0))
		for a in range(-9,11,5):block(x+a,51,2,h-52,"5a283a")
		for y in range(61,h,19):block(x-12,y,25,3,"472639")
		shaft(x+22,0,256,dark)
		block(x-16,h-7,33,12,dark[0])
		block(x-16,h-7,33,2,dark[2])
	for i in 6:
		var y=34+i*43
		block(0,y,480,9,dark[0])
		block(0,y,480,4,dark[1])
		block(0,y,480,1,dark[3])
		for x in range(3,480,15):block(x,y+2,2,2,dark[2])
	for i in 12:
		var s=noise(i,stage)
		cog(39+i*35,46+s%149,13+s%24,dark if i%3 else ["382037","6c3041","944140","b74e3e"],12)
	for i in 12:
		var x=32+i*37+noise(i,2)%12
		for y in range(26,229,8):
			block(x-1,y,5,6,"261c36")
			block(x,y+1,3,4,"6d3b43")
			block(x+1,y+2,1,3,"291d33")
			block(x+1,y-2,1,5,"ad6450")
	for a in [23,456]:
		cog(a,114,19,paints,12)
		cog(a,150,12,paints,8)
		cog(a,191,22,paints,12)
		for j in [-1,1]:
			block(a+j*17,18,2,74,"241832")
			block(a+j*17,18,1,74,"b16837")
		block(a-9,43,19,24,NAVY)
		block(a-7,45,15,20,"d56836")
		block(a-5,48,11,15,"ffad42")
		block(a-4,48,7,12,"ffdd6b")
		for y in [46,55,62]:block(a-8,y,17,2,"5b2d36")

func clouds():
	sky("479abd","feecd5")
	for band in 3:
		var c=["72b7be","92c8c4","aaddd3"][band]
		for i in 12:
			var x=i*45
			var y=68+band*41+noise(i,band+stage)%35
			for j in range(-26,26):
				var k=absi(j)*2+noise(i,j)%4
				block(x+j,y+k,1,63-k,c)
			for j in 8:
				var n=noise(j,i)
				block(x-3+n%9,y+n%38,1+n%3,2+n%7,Color(c).lightened(0.12))
	for i in 30:
		var x=noise(i,2)%480
		var y=39+noise(i,3)%187
		var fog=Color("abdae3").lerp("fff2d4",(y-30)/210.0)
		for k in 6:
			var n=noise(i,k)
			var a=x-22+k*10
			disk(a,y,12+n%10,3+n%6,fog)
			disk(a,y-3,10+n%9,3+n%5,fog.lightened(0.35))
			block(a,y+5,18+n%16,2,fog)
	for side in [0,1]:
		var x=14 if not side else 466
		shaft(x,0,270,["31536b","527c89","84aba3","cbd3b1"])
		for k in 5:
			var y=44+k*43
			block(x-12,y,25,10,"386f7b")
			block(x-11,y+1,23,7,"8fae98")
			block(x-11,y+1,23,2,"dee8b6")
		for n in 28:
			var y=30+n*7
			var a=x+roundi(sin(n*0.7)*9)
			disk(a,y,6+n%6,6+n%4,"396f59")
			disk(a+1,y-2,6+n%5,5+n%4,"5da865")
			disk(a-1,y-3,4+n%2,3,"96d976")
			if n%3==0:flower(a+5,y+1,n)

func heavens():
	sky("201f4c","735a9e")
	for i in 390:
		var x=noise(i,4)%480
		var y=noise(i,7)%216+19
		var n=noise(i,stage)
		block(x,y,1+n%2,1,["8080c0","bdb9e7","ceecff","918cd9"][n%4])
		if n%11==0:
			block(x-1,y,3,1,"aadfed")
			block(x,y-1,1,3,"fff6de")
	for j in 4:
		var x=53+j*103
		var y=42+noise(j,9)%107
		for k in 5:
			var a=x+20
			var b=y+noise(k,j)%41-20
			stroke(x,y,a,b,"706fb1")
			disk(x,y,2,2,"a5a8e8")
			block(x,y,1,1,PAPER)
			x=a
			y=b
	disk(27,60,18,18,"cdbcea")
	disk(27,58,16,16,"fff0cb")
	disk(33,55,15,15,"332d69")
	for i in 23:
		var x=i*23+5
		var y=158+noise(i,8)%43
		block(x-10,y,21,95,"29234e")
		for k in 18:block(x-k/2,y-18+k,k+1,1,"29234e")
		block(x,y-25,1,16,"29234e")
		block(x,y-25,4,2,BRASS)
		for j in 13:
			var a=x-7+j%4*4
			var b=y+3+j/4*8
			block(a,b,2,4,"e29774" if noise(i,j)%5==2 else "514780")
	for a in [19,460]:
		for dx in [-11,11]:
			block(a+dx,73,2,138,"28254f")
			for j in 17:
				block(a+dx,j*8+73,2,3,"c49167")
				block(a+dx-1,j*8+76,4,2,"8b5963")
		cog(a,133,16,["272045","614163","a87671","e5b572"],12)
		disk(a,133,11,11,"201e4c")
		for n in 12:
			var angle=n*PI/6
			block(a+roundi(cos(angle)*9),133+roundi(sin(angle)*9),1,1,PALE)
		stroke(a,133,a,125,PALE)
		stroke(a,133,a+4,136,GOLD)
		block(a-1,132,3,3,BRASS)

func flower(x,y,variant):
	var hue=["fff7dc","ff957a","ffcc6e","f4abdb"][variant%4]
	block(x-1,y-2,3,5,hue)
	block(x-2,y-1,5,3,hue)
	block(x-1,y,2,2,"ee8e49")
	block(x-1,y,2,1,"ffce4a")

func shelf(x:int,y:int,kind:int):
	# A solid fascia below each exposed edge makes platforms read as islands,
	# even where two ramps are separated by a single gap.
	block(x-1,y+18,22,11,paints[0])
	block(x,y+20,20,7,paints[1])
	block(x,y+22,20,2,paints[2])
	block(x+1,y+22,3,2,paints[3])
	block(x,y+25,20,1,paints[0])
	match chapter:
		0:
			block(x+1,y+20,5,11,"193c51")
			block(x+2,y+20,3,10,"367773")
			block(x+2,y+20,1,8,"77ada0")
			block(x+8,y+30,8,1,"68cbd1")
		1:
			for n in 4:
				block(x+n*5+1,y+21,3,4,"643445")
				block(x+n*5+1,y+21,2,2,"341f35")
			block(x,y+26,20,1,"d97544")
		2:
			for n in 4:
				var depth=kind%(12+n)+7
				var px=x+n*5
				block(px,y+19,5,depth,"376566")
				block(px+1,y+19,4,depth-2,"569382")
				block(px+1,y+19,3,depth-3,"7cb795")
			for j in 8:
				var px=x+noise(j,x)%19
				var h=kind%5+j
				block(px,y+18,1,h,"488150")
				block(px,y+18+h,2,3,"4f9257")
				block(px-1,y+17+h,2,2,"8bd158")
		3:
			for n in [1,17]:
				block(x+n,y+21,2,6,"9a79ac")
				block(x+n,y+22,1,4,"e0a568")
			block(x+8,y+23,5,1,"6869b7")
			block(x+9,y+22,3,3,"99a0e5")
			block(x+10,y+23,1,1,"e0fdfc")

func boards(x,y,vertical,s):
	# Vary the weathering without touching the combat RNG.
	var base=Color(paints[4])
	var seam=base.lerp(paints[1],0.38)
	block(x,y,20,20,seam)
	for i in 4:
		var salt=noise(x,y,i)
		var a=x if vertical else x+5*i
		var b=y+5*i if vertical else y
		var board=base.lerp(paints[5],(salt%28)/100.0)
		block(a,b,19 if vertical else 4,4 if vertical else 19,board)
		block(a,b,19 if vertical else 1,1 if vertical else 19,board.lightened(0.2))
		if vertical:
			block(a+2+salt%8,b+2,3+salt%5,1,board.darkened(0.08))
			block(a+1,b+2,1,1,seam)
		else:
			block(a+2,b+2+salt%8,1,3+salt%5,board.darkened(0.08))
			block(a+2,b+1,1,1,seam)
	if s%5==2:block(x+8,y+9,2,1,"e3a469")

func brass_tile(x,y,s):
	block(x,y,20,20,"93503e")
	block(x+1,y+1,19,18,paints[4])
	block(x+1,y+1,19,1,paints[5])
	block(x+1,y+1,1,18,"ffd183")
	block(x+1,y+18,19,2,"d68852")
	block(x+19,y+2,1,16,"cd7e4e")
	for i in 5:
		block(x+3+noise(i,x)%13,y+3+noise(i,y)%14,3,1,["e4a366","ffcb85"][i%2])
	for i in [2,16]:
		block(x+i,y+3,2,1,"b36345")
		block(x+i,y+2,2,1,"ffeca4")
	if s%6==0:
		for i in 5:
			block(x+6+i*2,y+8,1,6,"ae6243")
			block(x+6+i*2,y+8,1,2,"944640")

func turf(x,y,s,border):
	block(x,y,20,20,Color("a9dc7c").lerp("c4e28b",(s%12)/12.0))
	for j in 7:
		var a=x+noise(j,x)%17
		var b=y+noise(y,j)%18
		block(a,b,2,1,"9bcd6c")
		block(a+1,b+1,2,1,"d7ea91")
	if s%4==1 and not border:
		block(x+3,y+6,14,9,"8abb76")
		block(x+2,y+5,14,9,"ebdfa1")
		block(x+3,y+5,12,1,"fff4c8")
		block(x+11,y+13,6,1,"95c579")

func marble(x,y,s):
	var base=Color("8293cd").lerp("b6c5f0",(s%45)/100.0)
	block(x,y,20,20,"4c5688")
	block(x,y,19,19,base)
	block(x,y,1,19,base.lightened(0.17))
	block(x,y,19,1,base.lightened(0.26))
	for i in 3:
		var a=x+2+noise(s,i)%12
		var b=y+4+noise(i,s)%12
		block(a,b,4,1,base.lightened(0.09))
		block(a+2,b-1,3,1,base.lightened(0.07))
	if s%4==0:
		for n in range(-5,6):
			var dx=5-absi(n)
			block(x+10-dx,y+10+n,dx*2+1,1,"7889ba")
		block(x+9,y+7,2,6,"cad5f6")
		block(x+7,y+9,6,2,"c6d7f3")

func bollard(x,y):
	block(x-2,y-3,5,7,"263a4c")
	block(x-1,y-2,3,5,"936347")
	block(x-2,y-3,5,2,"ffda81")
	block(x-1,y-3,2,1,"fff0c1")
	block(x-2,y+1,5,1,"6d4740")

func pennant(x,y):
	# The paired swallowtails only appear at the four watch captains' floors.
	var field=["21657b","a5353c","326e62","554193"][chapter]
	for i in range(-11,12):
		var length=32+absi(i)
		block(x+i,y,1,length,NAVY)
		block(x+i,y+1,1,length-3,BRASS if absi(i)==10 else field)
		block(x+i,y+length-6,1,2,BRASS)
	block(x-13,y-2,27,4,NAVY)
	block(x-13,y-2,27,2,BRASS)
	# Embroidered ship's bell and clapper.
	block(x-1,y+6,3,18,BRASS)
	disk(x,y+13,5,5,BRASS)
	block(x-5,y+13,11,6,BRASS)
	block(x-6,y+19,13,2,BRASS)
	block(x-3,y+11,2,6,PALE)
	block(x+4,y+11,1,7,"c17844")
	block(x-5,y+18,11,1,"c17844")
	for d in [-1,1]:
		block(x+d*7,y+12,1,4,PALE)
		block(x+d*8,y+13,1,2,PALE)

func tile(i,j):
	var x=ORIGIN.x+i*SIDE
	var y=ORIGIN.y+j*SIDE
	var north=not open(i,j-1)
	var south=not open(i,j+1)
	var west=not open(i-1,j)
	var east=not open(i+1,j)
	var s=noise(i,j)
	var bridge=(west and east and not north and not south) or (north and south and not east and not west)
	if bridge or chapter==0:boards(x,y,west and east,s)
	elif chapter==1:brass_tile(x,y,s)
	elif chapter==2:turf(x,y,s,north or south or east or west)
	else:marble(x,y,s)
	var border=paints[3] if chapter<2 else "77b345" if chapter==2 else "e2ab70"
	var lip=paints[5] if chapter<3 else "ffe790"
	for side in 4:
		if not [north,south,west,east][side]:continue
		var a=x+(18 if side==3 else 0)
		var b=y+(18 if side==1 else 0)
		block(a,b,2 if side>=2 else 20,20 if side>=2 else 2,border)
		block(a,b,1 if side>=2 else 20,20 if side>=2 else 1,lip)
		if chapter==2 and not bridge:
			for n in 5:
				var px=a+4*n if side<2 else a
				var py=b+4*n if side>=2 else b
				disk(px,py,2,2,"639f4a")
				block(px-1,py-2,3,2,"7cc14e")
				block(px,py-2,1,2,"b0df57")
			if s%4==side:flower(a+9 if side<2 else a,b if side<2 else b+8,s)
		elif side==0 or side==1:
			block(a+2,b,2,2,paints[1])
			block(a+2,b,2,1,"ffed96")
	if chapter==0 and land[j][i]==".":
		for offset in [1,18]:
			if offset==1 and not west or offset==18 and not east:continue
			if north:bollard(x+offset,y+1)
			if south:bollard(x+offset,y+18)

func bake(tower):
	stage=tower.floor_id
	chapter=tower.row(g).chapter
	paints=THEMES[chapter]
	land=tower.tiles
	sites.clear()
	lights.clear()
	paper=Image.create(480,270,false,Image.FORMAT_RGB8)
	match chapter:
		0:pumps()
		1:workshop()
		2:clouds()
		3:heavens()
	var layers=g.db.d.clockfloors
	if stage+1==layers.size() or layers[stage+1].chapter!=chapter:
		pennant(29,76)
		pennant(450,76)
	for j in land.size():
		for i in land[j].length():
			var p=Vector2i(i,j)
			var top=ORIGIN+p*SIDE
			if not open(i,j):
				if noise(i,j)%3==1:lights.append(top+Vector2i(8,12))
				continue
			if land[j][i]!=".":sites[land[j][i]]=p
			block(top.x-2,top.y-2,24,24,paints[0])
			if not open(i,j+1):shelf(top.x,top.y,noise(i,j))
	for j in land.size():
		for i in land[j].length():
			if open(i,j):tile(i,j)
	terrain=ImageTexture.create_from_image(paper)
	paper=null

func glints():
	if not g.ui.motion:return
	for k in lights.size():
		var p=lights[k]
		var phase=clock*1.5+k*2.27
		var x=p.x+roundi(4*cos(phase))
		var y=p.y+roundi(4*sin(phase))
		match chapter:
			0:
				r(x-3,y,7,1,"beece7b0")
				r(x-1,y-2,3,1,"ecffed85")
			1:
				y=p.y-posmod(roundi(phase*7),14)
				r(x,y,1,3,"ff8049")
				r(x,y,1,1,PALE)
			2:
				r(x,y,3,1,"fff9d5")
				r(x+1,y+1,2,1,"ffb1bd")
			3:
				if cos(phase)>0.72:star(x,y,"fff5cb")
				else:r(x,y,1,1,"d5effd")
	if chapter==0:
		for x in [22,457]:r(x-1,180-int(clock*11)%70,3,3,"c5f6d2")
	if chapter==1:
		for x in [23,456]:
			for sign_x in [-1,1]:
				var a=x+roundi(sign_x*12*cos(clock))
				var b=114+roundi(sign_x*12*sin(clock))
				r(a-1,b-1,3,3,BRASS)
				r(a,b,1,1,PAPER)

func hatch(x,y,up,unlocked):
	var highlight=MINT if unlocked else "c07148"
	oval(x,y,10,3,"14213a55")
	r(x-10,y-14,21,14,NAVY)
	for i in 4:
		var w=6+i
		var top=y-13+i*3
		r(x-w,top,w*2+1,2,"8ba4af" if up else "69879c")
		r(x-w,top,w*2+1,1,"d4eee5" if up else "a1c2bd")
	for sign_x in [-1,1]:
		var edge=x+sign_x*8
		r(edge-2,y-19,5,16,NAVY)
		r(edge-1,y-17,3,13,"95634f")
		r(edge-1,y-17,1,13,"e8ac59")
		r(edge-2,y-19,5,5,BRASS)
		r(edge-1,y-18,3,3,highlight)
	r(x-7,y-19,15,7,NAVY)
	if up:
		for i in 4:r(x-i,y-18+i,2*i+1,1,highlight)
		r(x-1,y-15,3,3,highlight)
		if not unlocked:
			r(x-6,y-9,13,2,"a63c44")
			r(x-2,y-11,5,5,BRASS)
			r(x,y-10,1,3,NAVY)
	else:
		for i in 4:r(x-i,y-14-i,2*i+1,1,"a8d6ef")
		r(x-1,y-19,3,3,"a8d6ef")

func coffer(x,y,taken):
	oval(x,y,10,3,"14213a55")
	var cover=y-14 if taken else y-11
	r(x-7,cover-2,15,9,NAVY)
	r(x-8,cover,17,7,NAVY)
	r(x-7,cover,15,5,"995045" if taken else "d55141")
	r(x-6,cover-1,13,1,"a37657" if taken else "ff9961")
	r(x-8,y-7,17,8,NAVY)
	r(x-7,y-6,15,6,"965349")
	r(x-7,y-6,15,1,"d58d4a" if taken else "ffe984")
	for side in [-5,5]:r(x-1+side,cover-1,2,y-cover,"a37146" if taken else BRASS)
	if taken:r(x-5,y-9,11,3,"342039")
	else:
		r(x-2,y-8,5,5,"ffdc5b")
		r(x,y-7,1,3,"6b413c")
		star(x+6,y-14+roundi(sin(clock*3)),PAPER)

func bell(x,y,lit):
	oval(x,y,10,3,"14213a60")
	var color="41dac5" if lit else "ee9e37"
	r(x-9,y-4,19,5,"303654")
	r(x-8,y-4,17,2,"aa91a2")
	for side in [-8,8]:
		r(x-1+side,y-18,3,15,"3b354b")
		r(x-1+side,y-17,1,13,"a47159")
	r(x-10,y-20,21,4,"382f49")
	r(x-9,y-20,19,2,"b26b41")
	r(x-6,y-21,13,2,BRASS)
	r(x-1,y-17,3,4,PALE)
	oval(x,y-11,5,5,"684741")
	oval(x,y-11,4,4,color)
	r(x-4,y-11,9,5,color)
	r(x-2,y-14,2,6,PALE)
	r(x+3,y-11,2,5,"307e89" if lit else "bb6535")
	r(x-6,y-8,13,3,"664248")
	r(x-5,y-8,11,2,MINT if lit else "ffdc65")
	r(x-1,y-5,3,2,PALE)
	for dx in [-10,10]:
		if lit:star(x+dx,y-12+roundi(sin(clock*4)),MINT)
		else:r(x+dx,y-13,1,4,"ffe496")

func beacon(p,x,y,mark,color):
	if not g.ui.markers:return
	var top=maxi(30,y+roundi(sin(clock*3)*0.7))
	signs[p]=Rect2(x-8,top-1,17,13)
	r(x-7,top-1,15,14,NAVY)
	r(x-8,top,17,12,NAVY)
	r(x-6,top,13,12,color)
	r(x-7,top+1,15,10,color)
	r(x-2,top+12,5,2,NAVY)
	r(x-1,top+13,3,2,NAVY)
	r(x-1,top+12,3,1,color)
	label(mark,x,top+9,8,NAVY,true)

func landmark(tower,kind,p):
	var x=ORIGIN.x+SIDE*p.x+10
	var y=ORIGIN.y+SIDE*p.y+17
	var same=p==tower.pos
	var won=tower.cleared(stage)
	match kind:
		"S":
			hatch(x,y,false,true)
			if not same:beacon(p,x,y-40,"返","b4e4f8")
		"X":
			hatch(x,y,true,won)
			beacon(p,x,y-40,"升",MINT if won else "fbc170")
		"A":
			var active=tower.tuned(stage)
			bell(x,y,active)
			if not active:beacon(p,x,y-40,"鸣","ffe69a")
		"B":coffer(x,y,tower.found(stage))
		"W":
			oval(x,y,10,3,"13244250")
			for j in 5:
				var a=x-9+j*4
				r(a,y-5-j%2*2,2,6,"298961")
				r(a,y-5-j%2*2,2,2,"abe36a")
			if same:x+=7
			var sight=tower.row(g)
			thumbnail(sight.wild,x,y-9+roundi(sin(4*clock)),0.27,sight.wild_lv>=g.db.d.spirits[sight.wild].evolve)
		"N":
			if same:x+=8
			var dress={"look":["captain","goggles","straw","braids"][chapter],"hair":["735352","874232","584041","5d506f"][chapter],"shirt":["318ca4","de7c48","41815e","7356b3"][chapter]}
			view.actors.actor(x,y,true,"",-1,dress)
			beacon(p,x,y-40,"谈" if tower.talked(stage) else "!",MINT)
		"T":
			if same:x+=8
			view.person(x,y,true,"b73a48")
			beacon(p,x,y-40,"胜" if won else "战",MINT if won else "ff926b")

func radar(tower):
	var x=RADAR.x
	var y=RADAR.y
	banner(x-3,y-4,44,26,"152638","7f9db3")
	for j in land.size():
		for i in land[j].length():
			if open(i,j):r(x+i*2,y+j*2,2,2,"748ea2")
	for code in SYMBOLS:
		var p=sites[code]
		var color=SYMBOLS[code]
		if code=="B" and tower.found(stage) or code=="A" and tower.tuned(stage):continue
		if code=="T" and tower.cleared(stage):color=MINT
		r(x+p.x*2,y+p.y*2,2,2,color)
	var a=x+tower.pos.x*2
	var b=y+tower.pos.y*2
	r(a-1,b-1,4,4,NAVY)
	r(a,b,2,2,GOLD if sin(clock*6)>0 else PAPER)

func draw():
	var tower=g.tower
	if stage!=tower.floor_id or terrain==null:bake(tower)
	clock=g.t if g.ui.motion else 0.0
	view.draw_texture(terrain,Vector2.ZERO)
	glints()
	for p in tower.path:
		var dot=cell(p).get_center()
		oval(dot.x,dot.y,3,2,"255578")
		oval(dot.x,dot.y,2,1,PALE)
	signs.clear()
	for code in sites:landmark(tower,code,sites[code])
	var here=cell(tower.pos).get_center()
	if tower.moving and g.ui.motion:
		here-=Vector2(tower.face)*SIDE*clampf(g.delay*1000.0/g.db.d.exploration[0].step_ms,0.0,1.0)
	elif land[tower.pos.y][tower.pos.x] in ["T","N","W"]:here.x-=5
	oval(here.x,here.y+7,9,3,"184363")
	oval(here.x,here.y+7,8,2,"b5faff")
	view.person(here.x,here.y+7)
	radar(tower)
