extends "res://view/painter.gd"
# Pixel platforms anchor the two directions to the outer edges of each stop.
const NAVY="243342"
const RED="af4740"
const WOOD="6b4a3b"
const BRASS="de9949"
var time:
	get:return view.animation_time
func hit(x,y,w,h,cell):
	view.port_view.hit(Vector2(x,y),w,h,cell)
func platform(x,y,cell,code):
	var right=code!="X"
	var direction=1 if right else -1
	var edge=480 if right else 0
	var end=mini(x,edge)
	var length=absi(edge-x)
	var open=code!="Y" or g.rail.stops>g.zone-g.db.rail.origin
	var active=g.zone==g.db.rail.entry or code=="Y" and open
	for i in range(end,edge if right else x,6):
		r(i,y-7,4,11,NAVY)
		r(i+1,y-6,2,9,WOOD)
	for off in [-6,1]:
		r(end,y+off,length,3,NAVY)
		r(end,y+off,length,1,"d6d4b9")
	var a=x+direction*12
	oval(a,y-1,20,4,"15283c5b")
	r(a-15,y-20,31,17,NAVY)
	r(a-14,y-19,29,13,"1d625b" if not right else RED)
	r(a-14,y-8,29,2,BRASS)
	r(a-16,y-21,33,3,NAVY)
	r(a-14,y-22,29,2,"546273")
	for i in 3:
		var px=a-12+9*i
		r(px,y-17,8,8,NAVY)
		r(px+1,y-16,6,6,"fbd68d" if g.realm.night() else "88bbbe")
		r(px+1,y-16,4,1,PAPER)
	for i in [-9,9]:
		oval(a+i,y-3,4,4,NAVY)
		oval(a+i,y-3,2,2,"93887a")
		r(a+i,y-3,1,1,PAPER)
	r(a-9,y-4,18,2,"707e87")
	for j in [-13,13]:
		r(a+j,y-18,1,11,"eeac61")
		r(a+j,y-7,1,1,PAPER)
	r(a-12,y-21,24,1,"8594a3")
	r(a-16,y-6,33,1,"482c3c")
	r(a-8,y-3,16,1,"d6af81")
	for j in [-9,9]:r(a+j-1,y-4,2,2,BRASS)
	var lamp=x-3*direction
	r(lamp-2,y-17,4,16,NAVY)
	r(lamp-4,y-25,8,11,NAVY)
	oval(lamp,y-20,2,3,"7bffd2" if open else "ff6c46")
	r(lamp-1,y-22,2,1,PAPER)
	if g.realm.night() and open:oval(lamp,y-20,6,7,"75ffe33a")
	if active and open:
		r(a+4,y-28,6,6,NAVY)
		r(a+3,y-29,8,2,BRASS)
		for i in 4:
			var progress=fposmod(time*8+i*5,20)
			oval(a+7-direction*progress*0.28,y-29-progress,2+int(progress/8),2+int(progress/7),Color(1,0.95,0.87,0.65-0.028*progress))
	hit(a,y,32,26,cell)
	hit(lamp,y,12,25,cell)
	if g.ui.markers:
		var hint="交" if code=="R" and g.rail.stops==g.db.d.railstops.size() and not g.rail.returned else "乘" if code=="R" else "返" if not right else "行" if open else "锁"
		view.marker(x,y-27,hint,GOLD if right and open else "ffd4a5" if right else MINT,cell)
func landmark(x,y,p,a):
	oval(x,y,14,3,"19314d52")
	var art=a.id
	match art:
		0:
			r(x-10,y-16,21,16,NAVY)
			r(x-9,y-15,19,13,"906947")
			r(x-8,y-14,17,6,"e2b66e")
			for j in 3:
				r(x-6+j*6,y-6,3,5,NAVY)
				r(x-6+j*6,y-11,2,4,"fff7be" if j==1 else RED)
			r(x-12,y-18,25,3,RED)
			r(x+1,y-24,2,7,NAVY)
			r(x+2,y-24,9,5,"ec4d3a")
		1:
			for j in [-10,10]:
				r(x+j-2,y-15,5,15,WOOD)
				r(x+j-1,y-14,2,13,BRASS)
			r(x-13,y-12,27,5,NAVY)
			for j in 6:r(x-12+j*4,y-11,4,3,RED if j%2 else PAPER)
			r(x-12,y-20,6,6,RED)
		2:
			for j in 3:
				var h=[12,22,18][j]
				var px=x-12+j*8
				r(px,y-h,9,h,"466382")
				r(px+1,y-h+1,7,h-2,"8addf6")
				r(px+1,y-h+1,3,h-4,"e1fff8")
				r(px+1,y-h+1,7,4,PAPER)
		3:
			r(x-3,y-26,7,26,NAVY)
			r(x-2,y-25,5,24,PAPER)
			for i in 7:r(x-2,y-23+i*3,4 if i%2==0 else 2,1,RED)
			r(x-8,y-19,17,4,RED)
			r(x-6,y-18,12,1,"ffc577")
			r(x-9,y-2,19,2,"79dfd4")
		4:
			r(x-14,y-16,29,12,NAVY)
			r(x-13,y-15,27,10,"a4ece4")
			for j in 8:r(x-13+j,y-16-j,27-j*2,1,NAVY if j==7 else "b4f4f5")
			for j in [-10,0,10]:
				r(x+j,y-16,1,12,TEAL)
				r(x+j-3,y-9,6,5,"3f8559")
				star(x+j,y-11,"f77c83")
			r(x-15,y-4,31,4,WOOD)
			r(x-14,y-4,29,1,BRASS)
			r(x-5,y-23,11,2,PAPER)
		7:
			# Snow under the old roof gives way to fresh shoots after inspection.
			var open=g.rail.stops>a.id or g.rail.stops==a.id and g.rail.stage>=2
			r(x-15,y-10,31,10,NAVY)
			r(x-14,y-9,29,7,WOOD)
			r(x-13,y-5,27,2,"bc7952")
			for j in [-11,0,11]:r(x+j-1,y-7,2,6,BRASS)
			oval(x,y-10,14,4,"86a9c6")
			oval(x,y-12,14,3,"f5fcff")
			if open:
				for j in [-8,0,8]:
					var h=10-abs(j)/2
					var top=y-11-h
					r(x+j-1,top,2,h,WOOD)
					oval(x+j-2,top+1,3,2,"23806b")
					oval(x+j+2,top-1,3,2,"49aa60")
					r(x+j+1,top-2,3,1,MINT)
			else:
				r(x-12,y-14,25,3,"46536b")
				r(x-12,y-15,25,2,"82afbc")
				oval(x-4,y-16,9,3,"e6f8ff")
				r(x+7,y-18,2,4,"327050")
				r(x+8,y-19,4,2,"68af61")
		5:
			for j in 8:
				for s in [-1,1]:r(x+s*j-1,y-28+j*3,3,5,NAVY)
				r(x-j,y-26+j*3,2*j+1,1,"90a8ae")
			for k in [14,22]:
				r(x-11,y-k,23,2,NAVY)
				for j in [-9,9]:r(x+j-1,y-k-3,3,3,BRASS)
			if sin(time*4.1)>-0.1:star(x,y-30,GOLD)
			else:r(x-1,y-31,3,3,RED)
		6:
			r(x-10,y-21,21,19,NAVY)
			r(x-9,y-20,19,17,"c8def1")
			r(x-12,y-3,25,3,"4b5b75")
			r(x-11,y-23,23,4,"3079ad")
			for i in 7:r(x-7+i*2,y-12+roundi(sin(i)*3),3,3,"325988")
	hit(x,y,28,25,p)
	var step=g.rail.objective(g,g.db.rail.task)
	if g.ui.markers and step and step[0]==g.zone and step[1]=="O":view.marker(x,y-30,"!",GOLD,p)
func person(x,y,p,code,a):
	var npc=g.db.d.crew[a.art*3+"NQT".find(code)]
	view.actors.actor(x,y,true,"",-1,npc)
	hit(x,y,16,25,p)
	if not g.ui.markers:return
	var current=g.rail.stops==a.id
	var need=current and g.rail.objective(g,g.db.rail.task)[1]==code
	if need:view.marker(x,y-26,"!",GOLD,p)
	elif code=="T" and a.zone not in g.realm.defeated:view.marker(x,y-26,"战","ffac80",p)
	elif code=="N":view.marker(x,y-26,"站",MINT,p)
	elif code=="Q" and current:view.marker(x,y-26,"?",PAPER,p)
const TEAL="478d98"
