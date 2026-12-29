extends "res://view/painter.gd"
const Scene=preload("res://view/battle_scenery.gd")
var layers={}
var painted={}
const PORT_SCENES={-4:22,-5:23,-11:24,-12:25,-13:26}
func scene_id(node):
	if node>=g.db.monsoon.origin:return g.db.d.slopes[node-g.db.monsoon.origin].backdrop
	if node>=g.db.tour.origin:return g.db.d.venues[node-g.db.tour.origin].backdrop
	if node>=g.db.sand.origin:return g.db.d.ruins[node-g.db.sand.origin].backdrop
	if node>=g.db.river.origin:return g.db.d.fishways[node-g.db.river.origin].backdrop
	if node>=g.db.rail.origin:return g.db.d.railstops[node-g.db.rail.origin].backdrop
	return node if node>=0 else PORT_SCENES.get(node,-1)
func scenery_path(node):return "res://assets/panoramas/scene-%02d.png"%scene_id(node)
func panorama(node):
	if scene_id(node)<0 or not ResourceLoader.exists(scenery_path(node)):return null
	var tex=load(scenery_path(node))
	if not tex:return null
	var img=tex.get_image()
	if not img or img.get_size()!=Vector2i(480,176):return null
	if img.is_compressed():img.decompress()
	img.convert(Image.FORMAT_RGB8)
	return img
var time:
	get:return g.t if g.ui.motion else 0.0

func draw():
	draw_scene(g.stage,g.climate)

func draw_scene(key,sky):
	var node=key.x
	var id=str(key)+sky
	if not layers.has(id):
		var picture=Scene.new()
		picture.prepare(node,g.db.d.biomes[node] if node>=0 else g.db.d.harbor[-node],key.y,sky)
		var plate=panorama(node)
		if layers.size()>=12:
			var first=layers.keys()[0]
			painted.erase(first)
			layers.erase(first)
		painted[id]=plate!=null
		layers[id]=ImageTexture.create_from_image(picture.build(plate))
	view.draw_texture(layers[id],Vector2.ZERO)
	if painted[id]:ambience(node,key.y,sky)
	if not painted[id] and node in [0,7]:
		for i in 4:
			var angle=i*PI/2+time*(1.35 if sky=="风" else 0.58)
			var direction=Vector2.from_angle(angle)
			var normal=direction.orthogonal()
			for j in 23:
				var pos=Vector2(245,68)+direction*j
				r(pos.x,pos.y,2,2,"694455")
				if j>7 and j%5!=0:
					for k in 4:
						var pt=pos+normal*(k+1)
						r(pt.x,pt.y,2,2,"ffe9ae" if k<3 else "d59155")
		oval(246,69,4,4,"804a45")
		oval(246,68,2,2,GOLD)
	if node in [1,4,8,9,12,13,14,20,24,25,30,32,33,35,37] or node<=-11:
		for i in 18:
			var x=i*137%478+roundi(sin(time*1.4+i*7)*3)
			var y=98+i*53%53
			if x>259 or y>148 or x<13:continue
			if sin(i+time*1.5)>0.23:r(x,y,5,1,"98fbf1")
			if i%5==1 and cos(i+time*2)>0.46:star(x,y,PAPER)
	if sky=="洞":
		for i in 15:
			var x=i*31+5
			var y=62+i*7%30
			if sin(time*1.6+i)>0.64:star(x,y,"f8e7ff")
	elif sky=="雾":
		r(0,0,480,174,"dce9f433")
		for i in 6:
			var x=posmod(i*123+int(time*9),700)-110
			var y=72+i*17%77
			oval(x,y,82,6,"e8f9ff23")
	elif sky in ["雪","雨","风"]:
		for i in (43 if sky!="风" else 14):
			var seed0=i*113
			var v=i*97+i*i
			if sky=="雨":
				var x=fposmod(seed0-time*62,480)
				var y=fposmod(v+time*208,173)
				r(x,y,1,4,"cbe5ff98")
				r(x-1,y+4,1,3,"cbe5ff98")
			elif sky=="雪":
				r(seed0%480+sin(i+time)*6,fposmod(v+time*(14+i%9),170),2,2,PAPER)
			else:
				var xx=fposmod(seed0+time*85,480)
				var yy=v%143+15+5*sin(i+time*2)
				r(xx,yy,5,1,"ffe8a5")
				r(xx+3,yy-1,3,1,"96cc76")

func ambience(node,tint,sky):
	if sky!="洞":
		if tint==1:
			r(0,0,480,176,"ec76542d")
			for i in 6:r(0,16*i,480,16,Color(0.62,0.21,0.36,0.10-i*0.015))
		elif tint==2:
			r(0,0,480,176,"1524588b")
			for i in 8:r(0,16*i,480,16,Color(0.05,0.07,0.2,0.35-i*0.047))
			if sky in ["晴","风"] and node not in [2,16,20]:
				for i in 34:
					var px=i*137%480
					var py=(i*i*13+5)%36
					r(px,py,1,1,"efffffb2")
					if sin(time*2+i)>0.85:star(px,py,"ffebc3d5")
		if sky=="雨":r(0,0,480,176,"233a664c")
		elif sky=="雪":r(0,0,480,176,"cfe7f32e")
	for n in 13:
		var x=posmod(n*127+int(time*2),480)
		var y=posmod(n*77-int(time*8),175)
		if node in [0,2,7,11,14,16,19]:
			if node==19 or sky=="风":
				var xx=fposmod(n*67+time*18+6*sin(time+n),480)
				var yy=fposmod(n*117+time*12+4*sin(2*time+n),174)
				r(xx,yy,3,1,"fab439" if node==19 else "e9f5a1")
				r(xx+1,yy+1,2,1,"b85432" if node==19 else "cfea99")
			elif y>56 and sin(time*2+n)>0.4:star(x,y,"ffe894")
		elif node in [3,15]:
			if y>73 and sin(time+n)>0.15:r(x,y,2,2,"ffca62")
		elif node==20:
			var xx=x+roundi(sin(time*2+n)*2)
			oval(xx,y,3,3,"b9ffff2e")
			oval(xx,y,2,2,"cfefff23")
			r(xx-1,y-2,2,1,"c4fefb")
		elif node in [5,6,8,12,13,18,21,-13]:
			if sin(time*2+n)>0.86:star(x,y,"f6f6e6")
