extends "res://view/painter.gd"
# Two-head field sprites. Each limb is anchored to distance within the tile,
# so idle, a short tap and a long route share the same neutral pose.
const OUTLINE="302d45"
const SKIN="ffce98"
const BLUSH="eb8d75"
const BOOT="563743"
const COATS=["7f6cab","d77c4e","25888f","48855d","b75365","427ea4"]
var mirror=1
var cx=0
var cy=0

func pix(x,y,w,h,color):
	r(cx+(x if mirror>0 else 1-x-w),cy+y,w,h,color)

func actor(x,y,npc=false,shirt="965abe",resident=-1,guest=null):
	cx=roundi(x)
	cy=roundi(y)
	var dir=Vector2i.DOWN if npc else g.face
	var style="cap"
	var hair=Color("653946")
	var coat=Color("2482a8")
	var phase=0.0
	if not npc:
		if g.moving:
			var travel=1.0-clampf(g.delay*1000.0/g.db.d.exploration[0].step_ms,0.0,1.0)
			phase=sin(PI*travel)*(1 if g.records.steps%2 else -1)
	elif guest!=null:
		style=guest.look
		hair=Color(guest.hair)
		coat=Color(guest.shirt)
	elif resident>=0:
		var person=g.port.residents[resident]
		style=person.look
		hair=Color(person.hair)
		coat=Color(person.shirt)
		if g.port.slide[resident]>0:
			dir=g.port.at(resident)-g.port.at(resident,-1)
			phase=sin(PI*g.port.stride(resident))*(1 if g.port.index[resident]%2 else -1)
		elif g.zone==0 and g.pos.distance_squared_to(g.port.at(resident))<=2:
			dir=g.pos-g.port.at(resident)
	else:
		coat=Color(shirt)
		if shirt=="b73a48":style="band";hair=Color("3a3751")
		elif shirt=="965abe":
			coat=Color(COATS[g.zone%COATS.size()])
			style=["straw","tail","bun","captain","goggles","buns"][g.zone%6]
		elif shirt=="4e9079":style="nurse";hair=Color("704454")
		else:style="tail" if shirt=="c56749" else "bun"
	mirror=-1 if dir.x<0 else 1
	var side=dir.x!=0
	var back=not side and dir.y<0
	var gait=phase if g.ui.motion else 0.0
	var hop=int(absf(gait)>0.48)
	oval(cx,cy,7,2,"19384b55")
	oval(cx,cy-1,5,1,"162d4566")
	if style=="buns":cy+=2
	for leg in [-1,1]:
		var move=leg*gait
		var step=roundi(maxf(move,0.0)*2)
		var x0=leg*2-2
		if side:x0=-2+roundi(move*3.6)+leg
		var foot=-1-step if not side else -1-roundi(absf(minf(move,0.0))*2)
		if back:foot=-1-roundi(maxf(-move,0)*2)
		pix(x0,-6,4,6+foot,OUTLINE)
		pix(x0+1,-5,2,2,"50607b" if leg<0 else "42506b")
		pix(x0,foot-2,5 if side else 4,3,BOOT)
		pix(x0+1,foot-2,3 if side else 2,1,"c67947")
		pix(x0+1,foot-1,3 if side else 2,1,"eaa358" if move>0.2 else "94624b")
	cy-=hop+int(style=="buns")
	if side:
		pix(-5,-12,10,9,OUTLINE)
		pix(-4,-11,8,7,coat.darkened(0.27))
		pix(0,-9,4,4,coat)
		if not npc:
			pix(-7,-11,5,7,OUTLINE)
			pix(-6,-10,4,5,"a4563a")
			pix(-6,-10,3,2,"e28f48")
			pix(-5,-8,2,1,GOLD)
		var swing=roundi(gait*2)
		pix(-2+swing,-10,4,5,OUTLINE)
		pix(-1+swing,-10,2,3,coat.lightened(0.18))
		pix(-1+swing,-7,2,2,SKIN)
		if not npc:pix(2,-11,3,2,"ffbc46")
	else:
		pix(-5,-12,11,9,OUTLINE)
		pix(-4,-11,9,7,coat.darkened(0.24))
		pix(-3,-10,7,5,coat)
		pix(-4,-6,9,1,coat.lightened(0.34))
		for limb in [-1,1]:
			var d=roundi(limb*gait*(1 if back else -1))
			pix(limb*5-1,-11+d,3,6,OUTLINE)
			pix(limb*5-1,-10+d,3,3,coat)
			pix(limb*5,-10+d,1,2,coat.lightened(0.44))
			pix(limb*5-1,-7+d,2,2,SKIN)
		if not back:
			pix(-1,-11,3,6,PAPER if style!="band" else "302f4d")
			pix(0,-9,1,2,coat.darkened(0.36))
			pix(-4,-5,9,1,BOOT)
			pix(-1,-6,3,2,"d58c46")
			pix(0,-6,1,1,GOLD)
		if not npc and back:
			pix(-4,-12,9,8,OUTLINE)
			pix(-3,-11,7,6,"aa583a")
			pix(-3,-11,7,3,"db8245")
			pix(-2,-10,5,1,"ffbd63")
			pix(-1,-9,3,2,BOOT)
			pix(0,-9,1,1,GOLD)
		elif not npc or style=="band":
			pix(-4,-12,9,3,"d44b38" if npc else "f59135")
			pix(-3,-11,6,1,"ffdf60")
			pix(-4,-10,3,2,"ffb548")
			pix(-5,-9,2,2,"db5f34")
	head(style,hair,coat,side,back,npc,resident)

func head(style,hair,coat,side,back,npc,resident):
	var edge=hair.darkened(0.41)
	var glint=hair.lightened(0.25)
	var closed=g.ui.motion and fposmod(g.t+resident*0.76,5.3)>5.17
	pix(-5,-23,11,13,OUTLINE)
	pix(-7,-21,15,9,OUTLINE)
	pix(-6,-22,13,11,edge)
	pix(-6,-21,13,8,hair)
	pix(-4,-23,9,5,hair)
	pix(-3,-22,5,2,glint)
	pix(-5,-21,2,2,glint)
	if style in ["braids","buns","tail","bun"]:
		if style=="buns":
			for d in [-1,1]:
				pix(d*6-2,-24,5,5,edge)
				pix(d*6-1,-24,3,4,hair)
				pix(d*6-1,-23,2,1,glint)
				pix(d*5-1,-21,3,2,coat.lightened(0.34))
		if style in ["braids","tail"]:
			for d in [-1,1]:
				if style=="tail" and d>0:continue
				pix(d*6-1,-16,3,8,edge)
				pix(d*6,-14,2,4,hair)
				pix(d*6-1,-10,3,2,coat.lightened(0.22))
		if style=="bun":
			pix(-3,-26,7,4,OUTLINE)
			pix(-2,-25,5,4,hair)
			pix(-1,-25,3,1,glint)
			pix(-3,-23,7,1,coat.lightened(0.18))
	if not back:
		var start=-1 if side else -5
		pix(start,-18,8 if side else 11,6,"e89073")
		pix(start+1,-12,6 if side else 9,2,OUTLINE)
		pix(start,-17,8 if side else 11,5,SKIN)
		pix(start+1,-13,6 if side else 9,3,"e89073")
		pix(start+1,-13,6 if side else 9,2,SKIN)
		if side:
			pix(-2,-16,3,3,SKIN)
			pix(-1,-15,1,1,BLUSH)
			pix(0,-18,2,4,hair)
			pix(4,-16,2,3 if not closed else 1,OUTLINE)
			if not closed:pix(4,-16,1,1,PAPER)
			pix(2,-13,2,1,BLUSH)
			pix(6,-14,1,1,"f8b07d")
			pix(-5,-14,3,2,glint)
		else:
			for d in [-1,1]:
				# Eyes and cheek highlights are individual, unfiltered pixels.
				var a=-3 if d<0 else 2
				pix(a,-16,2,3 if not closed else 1,OUTLINE)
				if not closed:pix(a,-16,1,1,PAPER)
				pix(a+d,-13,2,1,BLUSH)
			pix(-5,-18,2,2,hair)
			pix(-2,-18,3,1,hair)
			pix(4,-18,2,3,hair)
			pix(0,-12,1,1,"a64646")
			if style=="sailor":
				pix(-4,-13,9,3,"e9e3cd")
				pix(-2,-10,5,1,"b4c1b9")
				pix(0,-13,2,1,"a25e49")
	else:
		pix(-5,-16,11,4,edge)
		pix(-3,-15,6,3,hair)
		pix(-6,-13,2,2,hair)
	match style:
		"cap":
			pix(-7,-23,14,5,OUTLINE)
			pix(-5,-25,10,3,OUTLINE)
			pix(-4,-24,9,2,"fb6941")
			pix(-6,-22,12,4,"ed4b3b")
			pix(-4,-23,7,1,"ff8860")
			pix(-5,-22,2,2,"ffab67")
			pix(-3,-21,4,1,"f86b4e")
			pix(-6,-19,13,1,"ac3441")
			if side:
				pix(1,-19,9,2,OUTLINE)
				pix(1,-19,8,1,"f97844")
				pix(2,-22,3,3,PAPER)
				pix(3,-21,1,2,GOLD)
			elif not back:
				pix(-6,-19,13,2,OUTLINE)
				pix(-5,-19,11,1,"fe7545")
				pix(-1,-22,4,3,"fff7c1")
				pix(0,-23,2,4,PAPER)
				pix(0,-21,2,1,"ffba31")
			else:
				pix(-3,-21,7,3,OUTLINE)
				pix(-2,-20,5,2,hair)
				pix(-4,-19,9,1,"f1814f")
		"band":
			pix(-7,-21,15,3,"8d2241")
			pix(-7,-21,15,2,"ec5442")
			pix(-1,-22,3,4,GOLD)
			pix(-9,-21,3,4,"ec5442")
			pix(-10,-18,3,2,"b23d43")
		"straw":
			pix(-6,-23,13,5,"7d4d32")
			pix(-4,-24,9,5,"ffcf6f")
			pix(-5,-22,11,2,"dda34a")
			pix(-6,-20,13,2,coat)
			pix(-9,-19,19,2,OUTLINE)
			pix(-8,-19,17,1,"ffde81")
		"captain","sailor":
			pix(-7,-23,15,5,OUTLINE)
			pix(-5,-24,11,4,PAPER)
			pix(-6,-22,13,2,"91cee1")
			pix(-6,-20,13,1,coat)
			if not back:
				pix(0,-23,2,3,GOLD)
				pix(-4,-19,10,1,"345477")
		"goggles":
			pix(-7,-21,15,3,OUTLINE)
			for a in [-5,1]:
				pix(a,-22,5,5,"c5733c")
				pix(a+1,-21,3,3,"65c4c6")
				pix(a+1,-21,2,1,PAPER)
		"nurse":
			pix(-5,-24,11,6,PAPER)
			pix(0,-23,1,4,"da4c56")
			pix(-1,-22,3,2,"da4c56")
			pix(-6,-19,13,1,"8acbc1")
		"braids","tail","buns","bun":
			pix(3,-21,4,2,coat.lightened(0.25))
			pix(4,-22,2,4,coat.lightened(0.45))
			pix(4,-21,1,2,PAPER)
	if npc and style=="bun" and not side and not back:
		pix(-4,-15,3,2,"795349")
		pix(2,-15,3,2,"795349")
		pix(-2,-15,5,1,"795349")
