extends "res://view/painter.gd"
# All particles use the current action's progress rather than a second clock.
# Fast-forwarding or skipping an animation never rolls an extra hit.
func spell(event,p):
	var a=Vector2(108,135)
	var b=Vector2(354,80)
	var n=g.db.d.presentation[0].sparks
	if event[1]=="停":return
	if not g.ui.motion:
		if event[1] in ["捕","逃"]:
			var item=g.db.d.items[event[2]]
			scenery(item.sheet,item.icon,b.x+35,b.y+12)
			if event[1]=="捕":star(b.x+32,b.y-5,GOLD)
		elif event[2]>0 and event[1]!="逃":value(b if event[0] else a,event[2],0.0,false)
		return
	if event[1]=="补":
		for i in 9:
			var pt=a+Vector2(i*13%73-36,30-((i*18+int(60*p))%64))
			r(pt.x-2,pt.y,5,1,"83e3c1" if i%2 else PAPER)
			r(pt.x,pt.y-2,1,5,"83e3c1" if i%2 else PAPER)
		return
	if event[1]=="誓":
		for i in n:
			var angle=TAU*i/n+p
			var radius=56-22*sin(PI*p)
			var pos=b+Vector2.from_angle(angle)*radius
			star(roundi(pos.x),roundi(pos.y),GOLD if i%2 else PAPER)
		return
	if event[1] in ["捕","逃"]:
		var q=clampf(p/0.51,0,1)
		var orb=a.lerp(b,q)+Vector2(0,-56*sin(q*PI)+26*smoothstep(0.56,0.79,p))
		if p>0.70:orb.x+=roundi(2*sin(45*p)*(1.0-p)/0.30)
		var brass=g.db.ball_by_id[event[2]].shade
		if event[1]=="逃" and p>0.74:
			for i in 7:
				var spark=b+Vector2.from_angle(i*TAU/7)*128*(p-0.74)
				star(spark.x,spark.y,"ff9872")
			return
		if p<0.54:
			for i in range(1,7):
				var f=maxf(0,q-0.029*i)
				var pt=a.lerp(b,f)+Vector2(0,-56*sin(PI*f))
				r(pt.x-1,pt.y-1,4-i/3,3-i/3,brass if i%2 else PAPER)
		elif p>0.75:
			oval(orb.x,111,11,2,"16304450")
		if p>0.38:
			for i in n:
				var vec=Vector2.from_angle(i*TAU/n+p*4)
				var mote=b+vec*52*(1-smoothstep(0.38,0.7,p))
				star(mote.x,mote.y,brass)
			if p>0.72 and event[1]=="捕":
				for i in 5:
					var spark=orb+Vector2.from_angle(PI+i*PI/4)*32*smoothstep(0.72,1,p)
					star(spark.x,spark.y,GOLD)
		var item=g.db.d.items[event[2]]
		oval(orb.x,orb.y,10,10,Color(brass,0.27))
		scenery(item.sheet,item.icon,orb.x,orb.y+8)
		if p>0.82 and event[1]=="捕":star(orb.x-4,orb.y-5,PAPER)
		return

	var element=event[1]
	var hue=type_color(element) if element!="无" else GOLD
	if not event[0]:
		a=Vector2(354,80)
		b=Vector2(108,135)
	var sign0=1 if event[0] else -1
	var miss=event[3].ends_with("未中")
	if event[2]<=0 and not miss:
		for j in 9:
			var pos=a+Vector2.from_angle(j*TAU/9+p*2)*lerpf(29,16,p)
			pos.y-=p*10
			star(pos.x,pos.y,hue if j%2 else PAPER)
		return
	if miss:b+=Vector2(32*sign0,-47)
	if p<=0.64:
		trail(a,b,p,element,hue,sign0)
	if p>=0.52 and not miss:
		var q=(p-0.52)/0.48
		var crit=event[3].contains("暴击")
		for i in n:
			var dir=Vector2.from_angle(TAU*i/n+0.22)
			var radius=8+(36 if crit else 27)*sqrt(q)
			var pos=b+dir*radius
			if q<0.82 and i%3==0:
				star(pos.x,pos.y,hue)
			else:
				for j in 3:
					var spark=pos+dir*(j*3)
					r(spark.x,spark.y,4-j,4-j,hue if j else PAPER)
		if q<0.38:
			for j in range(-11,12):
				var w=2+int(20.0/(1+abs(j)))
				r(b.x-w,b.y+j,w*2,1,PAPER if j%3==1 else hue)
		value(b,event[2],q,crit)

func value(b,n,q,crit):
	var title=("暴击 " if crit else "")+"-"+str(n)
	var y=b.y-17-17*sqrt(q)
	var size=16 if crit else 14
	for o in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN,Vector2.UP]:label(title,b.x+o.x,y+o.y,size,INK,true)
	label(title,b.x,y,size,"ff9570" if crit else GOLD,true)

func trail(a,b,p,element,hue,side):
	var t=minf(1.0,p/0.57)
	var middle=a.lerp(b,t)
	var drop=-sin(PI*t)
	var arc=22 if element in ["草","水","毒","岩","冰"] else 9
	middle.y+=drop*arc
	var shadow=Color(hue).darkened(0.34)
	if element=="风":
		for i in 3:
			var q=clampf(t-i*0.12,0.0,1.0)
			var at=a.lerp(b,q)+Vector2(0,(i-1)*9-9*sin(q*PI))
			for j in range(-13,14):
				var dx=roundi((j*j)*0.083)
				var px=at.x-dx*side
				r(px-1,at.y+j,3,1,shadow)
				r(px,at.y+j,2,1,PAPER if i==0 else hue)
				if absi(j)<6:r(px-side*3,at.y+j,1,1,hue)
		return
	if element=="雷":
		var last=a
		var count=ceili(t*18)
		for j in range(1,count+1):
			var knot=a.lerp(b,j/18.0)
			if j<18:knot.y+=sin(j*17+int(t*7))*11
			for i in 8:
				var v=last.lerp(knot,i*0.125)
				r(v.x-1,v.y-1,4,6,"ff9a47")
				r(v.x,v.y,3,3,"fff7b7")
			last=knot
		star(middle.x,middle.y,PAPER)
		return
	for i in 10:
		var f=clampf((p-i*0.024)/0.57,0.0,1.0)
		var point=a.lerp(b,f)
		point.y-=sin(PI*f)*arc
		var wiggle=sin(f*18+i*4)*7
		var x=point.x
		var y=point.y
		match element:
			"草":
				y+=wiggle
				for k in range(-4,5):
					var h=1+int(absi(k)<3)
					r(x+k*side,y-k/2,1,h+1,shadow)
					r(x+k*side,y-k/2-1,1,h,hue)
				r(x,y-1,3,1,"ecffaf")
			"毒","水":
				y+=wiggle
				var h=6-i/2
				oval(x,y,h+1,h+1,shadow)
				oval(x,y,h,h,hue)
				r(x-2,y-2,3,2,PAPER)
				r(x,y+2,3,1,Color(hue).lightened(0.28))
			"冰":
				y+=wiggle
				if i%2==0:
					var size=8-i/2
					for j in range(-size,size+1):
						var width=1+(size-absi(j))/2
						r(x-width,y+j,width*2+1,1,shadow)
						r(x-width+1,y+j,width,1,"c2fcff")
						r(x+1,y+j,width-1,1,hue)
					star(x-2,y-3,PAPER)
			"钢":
				y+=wiggle
				for k in range(-4,5):
					var w=5-abs(k)
					r(x-w*2,y+k,4*w,1,hue if k<1 else shadow)
				r(x-4,y-2,9,1,PAPER)
			"岩":
				y+=wiggle
				var w=5-i/3
				r(x-w,y-w,w*2,w*2+1,shadow)
				r(x-w+1,y-w-1,w+2,w+2,hue)
				r(x-w+2,y-w-2,w,2,"ffe0a6")
			"火":
				var w=7-i/2
				y+=wiggle*0.7
				oval(x,y,w,w,hue if i<7 else "ea4a2f")
				oval(x,y,w-2,w-2,"ffb145")
				r(x-w+3,y-2,3,4,"fff285")
			"影":
				y+=wiggle
				oval(x,y,6-i/2,6-i/2,"463777")
				r(x-2,y-3,4,3,"c592ff")
			"光":
				r(x-6,y-2,12,4,"ffd858")
				r(x-5,y-1,10,2,PAPER)
				if i%2==0:star(x+3,y+wiggle*1.4,PAPER)
			"星":
				star(x,y+wiggle,hue)
				star(x,y-wiggle,PAPER)
			_:
				r(x-2,y-2,5,5,GOLD)
				r(x-1,y-1,3,3,PAPER)
	if element in ["星","光","无"]:
		for j in range(-8,9):
			var len0=2+roundi(8.0/(abs(j)+1))
			r(middle.x-len0,middle.y+j,len0*2+1,1,GOLD)
		star(middle.x,middle.y,PAPER)
