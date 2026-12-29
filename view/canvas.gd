extends Node2D
@onready var g=get_parent()
const INK="203449"
const PAPER="fff5dc"
const GOLD="ffd36a"
const COLORS=["70ce79","ff8358","63c9f1","c1a0ff"]
const DARK=["328765","c44842","3774bf","7253b6"]
const PIX=[
[
"    oo      ooo   ",
"   ohho   oohho   ",
"   ohhaoooahao    ",
"    oaaadaado     ",
"  ooooddddoooo    ",
" ohaaoaaaaoaaho   ",
" oadooahhaoodao   ",
"  ooahhaaaaaoo    ",
"  oaaowawowaaao   ",
"  oaawooawooaao   ",
"  oapwwowwwpao    ",
"   odwwwwwwdo  oo ",
"    oaaggao  ooho ",
"   oahowwoaooaddo ",
"   odaowwoaoddo   ",
"    odoooodoo     ",
"     oo  oo       "],
[
" oo        oo      ",
" oho      oho      ",
" oago    ogao      ",
" oagoooooogao   oo ",
" odahhhaaaado  oho ",
" oahhaaaaaaao ohao ",
" oaaowaaowaaoodgao ",
" owaooaaooawooggaao",
"  owwwowwwwo ohaado",
"   odwwwwdo oaaado ",
"   oawwwwaooaaddo  ",
"  oaowgwwdaodddo   ",
"  odoawwaadoooo    ",
"   oodoodoo        ",
"    oo  oo         "],
[
"           oo     ",
"   oo     owho    ",
"  ohho     oo     ",
"   oo oooo        ",
"  oohoahhaooo     ",
" ogdohhhaaodgo    ",
"  ooaaaaaaaoo     ",
"  oaaowaaowao     ",
"  oawooawooao     ",
"  opwwwowwwpo  oo ",
"   odwwwwwdo  oaho",
"   ogggggggo ohao ",
"  oaaowwoaaooado  ",
"  oddowwwddoddo   ",
"   odawwaadoo     ",
"    ooo ooo       "],
[
"oo      g      oo",
"oho    ggg    oho",
" oao    g    oao ",
" ohaoooooooooaho ",
"  oahhaaahhhaao  ",
"  odwwaagaawwdo  ",
"  owggwwwwwggwo  ",
"  owgowwgwwogwo  ",
"  owwwdgggdwwwo  ",
" ooaddwwwwwddaoo ",
"ohadowwwgwwwodaho",
"oaadowwgggwwoddao",
"odddodwwgwwdodddo",
" ooooadddddaoooo ",
"    oggo ooggo   ",
"     oo   oo     "]]
var font=SystemFont.new()
var tower_ui=preload("res://view/tower_ui.gd").new(self)
var actors=preload("res://view/actors.gd").new(self)
var overworld=preload("res://view/overworld.gd").new(self)
var front_view=preload("res://view/front.gd").new(self)
var logbook=preload("res://view/journal.gd").new(self)
var adjust=preload("res://view/refit.gd").new(self)
var myths=preload("res://view/myths.gd").new(self)
var storage=preload("res://view/boxes.gd").new(self)
var notebooks=preload("res://view/panels.gd").new(self)
var charts=preload("res://view/cartography.gd").new(self)
var postal=preload("res://view/postal.gd").new(self)
var museum=preload("res://view/museum.gd").new(self)
var south=preload("res://view/south.gd").new(self)
var tour_view=preload("res://view/tour.gd").new(self)
var loom=preload("res://view/loom.gd").new(self)
var concert=preload("res://view/concert.gd").new(self)
var sand_view=preload("res://view/sand.gd").new(self)
var dig_view=preload("res://view/dig.gd").new(self)
var river_view=preload("res://view/river.gd").new(self)
var angling=preload("res://view/angling.gd").new(self)
var fishway=preload("res://view/fishway.gd").new(self)
var trains=preload("res://view/rail.gd").new(self)
var islands=preload("res://view/islands.gd").new(self)
var decor={}

func scenery(sheet,index,x,y,shade=Color.WHITE,flip=false):
	var key=Vector2i(sheet,index)
	if not decor.has(key):
		var path="res://assets/scenery/tile-%02d-%02d.png"%[sheet,index]
		decor[key]=load(path) if ResourceLoader.exists(path) else null
	var tex=decor[key]
	if not tex:return
	var w=tex.get_width()
	var h=tex.get_height()
	var origin=offset+Vector2(roundi(x)-w/2,roundi(y)-h)
	draw_texture_rect(tex,Rect2(origin,Vector2(-w if flip else w,h)),false,Color(shade))
var port_view=preload("res://view/harbors.gd").new(self)
var hud=preload("res://view/hud.gd").new(self)
var effects=preload("res://view/effects.gd").new(self)
var landscape_battle=preload("res://view/battlefield.gd").new(self)
var arena_view=preload("res://view/league.gd").new(self)
var combat_view=preload("res://view/battle.gd").new(self)
var width_cache={}
func width(s,size=9):
	var key=str(size)+"/"+s
	if width_cache.has(key):return width_cache[key]
	var value=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size*3).x/3.0
	if width_cache.size()>4096:width_cache.clear()
	width_cache[key]=value
	return value
func fit(s,x,y,w,size=9,color=INK,center=false):
	var tw=width(s,size)
	if tw<=w:
		label(s,x,y,size,color,center)
		return
	var sx=maxf(0.83,w/tw)
	if sx*tw>w+0.5:
		while s.length() and width(s+"…",size)*sx>w:s=s.left(-1)
		s+="…"
		tw=width(s,size)
	draw_set_transform((Vector2(x,y)+offset).round(),0,Vector2(sx,1)/3.0)
	draw_string(font,Vector2(-tw*1.5 if center else 0.0,0),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size*3,Color(color))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)


var offset=Vector2.ZERO
func r(x,y,w,h,c):
	x+=offset.x
	y+=offset.y
	if x+w<0 or x>=480 or y+h<0 or y>=270:return
	draw_rect(Rect2(round(x),round(y),w,h),Color(c))

func label(s,x,y,size=9,c=INK,center=false):
	draw_set_transform(Vector2(x,y)+offset,0,Vector2.ONE/3)
	var left=0.0
	if center:left=-width(s,size)*1.5
	draw_string(font,Vector2(left,0),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size*3,Color(c))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func box(x,y,w,h,c=PAPER):
	r(x+2,y+3,w-4,h,"162f4366")
	r(x+2,y,w-4,h,INK)
	r(x,y+2,w,h-4,INK)
	r(x+2,y+2,w-4,h-4,c)

func oval(x,y,w,h,c):
	for i in range(-h,h+1):
		var dx=roundi(w*sqrt(1.0-float(i*i)/((h+0.5)*(h+0.5))))
		r(x-dx,y+i,2*dx+1,1,c)

func star(x,y,c):
	r(x-2,y,5,1,c)
	r(x,y-2,1,5,c)
	r(x,y,1,1,"ffffff")

func pet(id,x,y,z,flip=false,evo=false,area=-1):
	var pal={"o":INK,"a":COLORS[id],"d":DARK[id],"w":"fff7da","h":"c1f58c" if id==0 else ["","ffbc66","a5f6ff","f1c6ff"][id],"g":GOLD,"p":"ff9080"}
	var rows=PIX[id]
	if id==3 and (g.zone if area<0 else area):
		pal["a"]="549ce5"
		pal["d"]="443794"
		for side in [-1,1]:
			for j in 5:
				var xx=x+side*(7+j)*z
				var yy=y-(6+j)*z
				r(xx,yy,2*z,5*z,INK)
				r(xx,yy,2*z,4*z,"67cbfa")
				r(xx,yy,z,z,GOLD)
	if id<3 and evo and not flip:
		var yy=y-z*12
		for side in [-1,1]:
			for j in 5:
				var xx=x+side*(6+j)*z
				r(xx,yy-j*z,2*z,4*z,INK)
				r(xx,yy-j*z,2*z,3*z,["8dd34b","ff6028","52d4ff"][id])
				r(xx,yy-j*z,z,z,["ff98af","ffdd62","e1faff"][id])
		for j in range(-2,3):r(x+j*z,yy-3*z,z,z*(3 if j%2==0 else 2),GOLD)
		star(x,yy-3*z,"ffffff")
		pal["a"]=["41b87e","ec4d35","398bea"][id]
	var bob=roundi(sin(g.t*3+id)*1.4)
	for j in rows.size():
		for i in rows[j].length():
			var k=rows[j][i]
			if k!=" ":
				r(x+(8-i if flip else i-8)*z,y+(j-rows.size())*z+bob,z,z,pal.get(k,INK))

func building(which,x,y,dest,title,tag):
	oval(x,y,44,4,"26324450")
	r(x-11,y-1,22,4,"754638")
	r(x-10,y,20,2,"fac476")
	scenery(9,which,x,y)
	if dest!=null:port_view.hit(Vector2(x,y),84,58,dest)
	if g.ui.markers and dest!=null:
		var top=y-42
		if top+offset.y<49:top=y-36
		chip_building(x,top,title,tag)
	if g.realm.night():
		for sx in [-1,1]:
			var px=x+sx*22
			for rad in [14,10,7]:
				oval(px,y-15,rad,rad,"ffdc8225")
func chip_building(x,y,title,tag):
	r(x-20,y,40,14,INK)
	r(x-19,y+1,38,12,tag)
	fit(title,x,y+10,36,9,INK,true)

func person(x,y,npc=false,shirt="965abe",resident=-1):
	actors.actor(x,y,npc,shirt,resident)

func lamp(x,y):
	r(x-2,y-20,5,21,"543e51")
	oval(x,y-18,13,13,"ffd06833")
	r(x-5,y-23,11,11,"ec7154")
	r(x-3,y-22,7,9,"ffe67b")
	r(x-6,y-25,13,3,INK)
	r(x-4,y-27,9,2,"874259")
	r(x-4,y-13,9,2,INK)

func flowers(x,y):
	for i in 5:
		var a=x+i*5
		var b=y+i%2*3
		r(a,b,2,5,"337749")
		star(a,b,"ff7191" if i%2 else "ffec92")

const PALETTE={"草":"65be62","火":"fa7148","水":"43baf3","雷":"ffbf32","岩":"be8658","风":"58d8b6","冰":"8cdbed","毒":"ba74de","钢":"95a9c2","光":"ffd167","影":"7966ad","星":"9d8cff"}
func sprite(id,evo=false):
	var row=g.db.d.spirits[id]
	var file=("%03d_%s_%s.png"%[id+1,"B" if evo else "A",row.evolved if evo else row.name])
	var path="res://assets/spirits/"+file
	if not g.sprite_cache.has(path):
		var sprite=null
		if ResourceLoader.exists(path):
			sprite=load(path)
		elif FileAccess.file_exists(path):
			var img=Image.load_from_file(path)
			if img:sprite=ImageTexture.create_from_image(img)
		g.sprite_cache[path]=sprite
	return g.sprite_cache[path]
var rims={}
var floors={}
func footing(tex):
	if not tex in floors:
		var src=tex.get_image()
		if src.is_compressed():src.decompress()
		floors[tex]=src.get_used_rect().end.y
	return floors[tex]

func mirror_in_battle(id,opponent):
	return bool(g.db.d.spirits[id].faces_right)==opponent
func rim(tex):
	if not tex in rims:
		var src=tex.get_image()
		if src.is_compressed():src.decompress()
		var mask=Image.create(src.get_width(),src.get_height(),false,Image.FORMAT_RGBA8)
		mask.fill(Color.WHITE)
		var out=Image.create(mask.get_width(),mask.get_height(),false,Image.FORMAT_RGBA8)
		out.fill(Color.TRANSPARENT)
		out.blit_rect_mask(mask,src,Rect2i(Vector2i.ZERO,src.get_size()),Vector2i.ZERO)
		if rims.size()>=48:rims.erase(rims.keys()[0])
		rims[tex]=ImageTexture.create_from_image(out)
	return rims[tex]

func creature(id,x,y,z,evo=false,back=false,hit=0.0):
	var sprite_texture=sprite(id,evo)
	if sprite_texture:
		var flip=(g.mode in ["battle","league"] or g.playing()) and mirror_in_battle(id,back)
		var anchor=Vector2(round(x),round(y)-footing(sprite_texture)+int(g.mode in ["battle","league"] or g.playing())*2)
		draw_set_transform(anchor,0,Vector2(-1 if flip else 1,1))
		if g.mode in ["battle","league"] or g.playing():
			var edge=rim(sprite_texture)
			for d in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT]:
				draw_texture(edge,Vector2(-40,0)+d,Color("fff4dba0"))
			draw_texture(edge,Vector2(-40,1),Color("152b4680"))
		draw_texture(sprite_texture,Vector2(-40,0))
		if hit>0.0:draw_texture(rim(sprite_texture),Vector2(-40,0),Color(1.0,0.9,0.71,hit))
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		return
	if id in g.starters:
		pet(g.starters.find(id),x,y,z,back,evo)
		return
	var s=g.db.d.spirits[id]
	var a=Color(PALETTE[s.primary]).darkened(0.12 if evo else 0.0)
	var b=Color(PALETTE.get(s.secondary,GOLD))
	var shade=a.darkened(0.33)
	var light=a.lightened(0.45)
	var form=s.shape
	var bob=roundi(sin(g.t*3+id)*1.6)
	draw_set_transform(Vector2(x,y+bob),0,Vector2(-z if back else z,z))
	for side in [-1,1]:
		if form in ["鸟","虫","龙","灵"]:
			for i in 5:
				r(side*(5+i)-1,-10-i,3,10-i,INK)
				r(side*(5+i),-9-i,1,8-i,b if i%2 else a)
		if form in ["鹿","虫","龙","灵"]:
			for i in (6 if evo else 4):
				r(side*(3+floori(i/2.0))-1,-12-i,3,3,INK)
				r(side*(3+floori(i/2.0)),-12-i,1,2,b)
			if form=="鹿":r(side*6-1,-15,3,2,b)
		if form in ["兽","熊","蛙","鹿"]:
			oval(side*4,-12,2,2,INK)
			oval(side*4,-12,1,1,b)
			if form=="兽":
				r(side*5-1,-15,2,4,a)
				r(side*5,-14,1,3,b)
		if form=="蟹":
			oval(side*8,-9,3,3,INK)
			oval(side*8,-10,2,2,b)
			r(side*8,-13,1,3,INK)
			for i in 3:r(side*7-1,-6+i*2,4,1,INK)
		if form not in ["鱼","灵","蛇"]:
			r(side*3-2,-4,4,4,INK)
			r(side*3-1,-3,2,2,b)
	if form=="鱼":
		for i in 5:r(5+i,-7-i,1,2*i+1,b if i<4 else INK)
		r(-1,-14,4,5,shade)
	if form=="蛇":
		oval(2,-2,7,2,INK)
		oval(2,-2,6,1,b)
		r(7,-6,2,4,shade)
	var w=7 if form in ["龟","蟹","熊","鱼","蛙"] else 3 if form=="蛇" else 5
	oval(0,-6,w,5,INK)
	oval(0,-6,w-1,4,shade)
	oval(0,-5,3,3,light if form!="龟" else b)
	if form=="龟":
		oval(0,-7,7,5,INK)
		oval(0,-7,6,4,shade)
		r(-4,-5,9,2,b)
	if form in ["兽","熊","鹿","龙"]:
		for j in 5:
			r(w-1+j,-4-j,3,4,INK)
			r(w+j,-3-j,1,2,b)
		r(w+4,-9,2,2,b)
	if form=="鸟":
		for j in 3:r(-2+j,-16+j,2,4,b)
	var h=-8 if form in ["蛙","蟹","鱼","龟"] else -10
	oval(-1,h,5,4,INK)
	oval(-1,h,4,3,a)
	r(-4,h-2,4,1,light)
	for side in [-1,1]:
		r(side*2-2,h-1,2,3,INK)
		r(side*2-2,h-1,1,1,PAPER)
		if evo:r(side*4-1,h+1,2,1,b)
	r(-2,h+2,2,1,GOLD if form=="鸟" else INK)
	if form=="鸟":r(-2,h+1,3,2,GOLD)
	if form=="兽" and id%3==0:r(-4,h+1,1,1,b)
	if form=="蛙":r(-3,h+2,5,1,INK)
	r(-1,h-3,1+id%2,2,b)
	if evo:
		for i in 3:r(i*2-3,h-5-i%2,1,3,b)
		r(-3,h-4,5,1,GOLD)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
func battle():
	var fx=g.playing()
	var u=g.cast_pair[0] if fx else g.lead()
	var v=g.cast_pair[1] if fx else g.enemy
	var progress=g.frames.size()-g.delay/g.frame_time if fx else 0.0
	var index=clampi(floori(progress),0,g.frames.size()-1) if fx else 0
	var phase=clampf(progress-index,0,1)
	var event=g.frames[index] if fx else []
	var catch=fx and event[1] in ["捕","逃"]
	if fx:
		var snap=index if phase>=0.57 else index-1
		if snap>=0 and g.frames[snap].size()>=6:
			u=g.frames[snap][4]
			v=g.frames[snap][5]
	var motion=[Vector2.ZERO,Vector2.ZERO]
	if fx and not catch and event[1] not in ["停","誓","补"] and g.ui.motion:
		var attacker=0 if event[0] else 1
		var sign_dir=1 if event[0] else -1
		motion[attacker]=Vector2(15*sign_dir,-5)*sin(minf(1,phase*1.8)*PI)
		if phase>0.52 and event[2]>0:
			motion[1-attacker]=Vector2(roundi(sin(phase*43)*4)+sign_dir*4,-3)*sin((phase-0.52)/0.48*PI)
	var foe=Vector2(354,112)+motion[1]
	var ally=Vector2(108,168)+motion[0]
	landscape_battle.draw()
	if not fx and g.ui.motion:
		ally.y+=roundi(1.2*sin(g.t*3.0+u.id))
		foe.y+=roundi(1.4*sin(g.t*2.5+v.id))
	var flash=0.0
	if fx and not catch and g.ui.motion and event[2]>0:
		flash=0.54*maxf(0.0,1.0-absf(phase-0.59)/0.13)
	if not catch or not g.ui.motion or phase<0.53 or (event[1]=="逃" and phase>0.76):
		if v.boss and v.id!=102 and v.id<113:pet(3,foe.x,foe.y,5,true)
		else:creature(v.id,foe.x,foe.y,5,g.db.evolved(v),true,flash if fx and event[0] else 0.0)
	creature(u.id,ally.x,ally.y,5,g.db.evolved(u),false,flash if fx and not event[0] else 0.0)
	if fx:effects.spell(event,phase)
	var prior=[-1,-1]
	if fx and phase>=0.57 and g.ui.motion and event.size()>=6:
		var last=g.frames[index-1] if index>0 else []
		for side in 2:
			var actor=last[side+4] if last.size()>=6 else g.cast_pair[side]
			var after=event[4+side]
			if actor.id==after.id and actor.hp!=after.hp:
				prior[side]=roundi(lerpf(actor.hp,after.hp,smoothstep(0.57,0.97,phase)))
	combat_view.stats(v,9,6,prior[1])
	combat_view.stats(u,268,123,prior[0])
	combat_view.context(u,v)
	if fx:
		r(0,175,480,95,INK)
		fit(event[3] if catch else ("我方   " if event[0] else "敌方   ")+event[3],240,212,444,13,GOLD,true)
		for i in g.frames.size():
			var start=240-g.frames.size()*31+i*62
			r(start,227,58,3,"57748b")
			r(start,227,58*clampf(progress-i,0,1),3,GOLD)
		label("空格  /  点击跳过",240,251,8,"a9cdd1",true)
		return
	combat_view.commands(u,v)
	if g.inspect_turn:combat_view.inspect(u,v)
var preload_maps
func _process(_dt):
	if DisplayServer.get_name()=="headless":set_process(false);return
	if not preload_maps:
		preload_maps=preload("res://view/baking.gd").new()
		preload_maps.start(g)
	if not preload_maps.pump(self):set_process(false)
func _exit_tree():
	if preload_maps:preload_maps.join()
func _draw():
	if g.mode=="league":arena_view.draw();return
	if g.playing():battle();return
	if g.prep.visible:myths.prepare();return
	if g.mode=="tower":tower_ui.draw();return
	if g.mode=="omens":myths.draw();return
	if g.mode in ["album","identify"]:museum.draw();return
	if g.mode in ["tracking","journal"]:logbook.draw();return
	if g.mode in ["title","options"]:front_view.draw();return
	if g.mode=="slots":slots_ui();return
	if g.mode=="dig":dig_view.dig();return
	if g.mode=="loom":loom.draw();return
	if g.mode=="rain_prompt":landscape();loom.prompt();return
	if g.mode=="score_desk":concert.draw();return
	if g.mode=="concert_prompt":landscape();concert.prompt();return
	if g.mode=="sand_prompt":landscape();dig_view.prompt();return
	if g.mode=="revive":dig_view.reveal();return
	if g.mode=="fishway":fishway.draw();return
	if g.mode=="river_prompt":landscape();fishway.prompt();return
	if g.mode=="lamps":postal.signal_panel();return
	if g.mode=="shipping":landscape();postal.shipping();return
	if g.mode in ["cast","fish"]:angling.draw();return
	if g.mode=="pick":
		front_view.pick()
	elif g.mode=="battle":
		battle()
		if g.picker!="":combat_view.selector()
	elif g.mode=="result":
		r(0,0,480,270,"20374f")
		landscape_battle.draw()
		combat_view.growth()
	else:
		if g.mode=="atlas":
			atlas()
			return
		landscape()
		if g.mode=="map":
			hud.draw()
			if g.ui.transition>0:r(0,0,480,270,Color(0.08,0.15,0.23,0.6*g.ui.transition*1000/g.db.d.exploration[0].fade_ms))
		elif g.mode in ["dialog","tune"]:logbook.narrative()
		else:notebooks.draw()
var animation_time:
	get:return g.t if g.ui.motion else 0.0
func marker(x,y,s,c=GOLD,cell=null,resident=-1):
	y+=roundi(sin(animation_time*3)*1.5)
	if cell!=null:
		# A visible marker takes precedence over a roof behind it.
		g.ui.signs.push_front([Rect2(offset+Vector2(x-9,y-16),Vector2(19,19)),cell,resident])
	box(x-8,y-15,17,16,c)
	label(s,x,y-3,10,INK,true)
func landmark(x,y,z,lit):
	var c=GOLD if lit else "95e1e7"
	oval(x,y,18,5,"16284277")
	for i in 3:
		r(x-16+i*3,y-i*4-4,33-i*6,5,INK)
		r(x-15+i*3,y-i*4-4,31-i*6,2,"dbac72")
	match z:
		2:
			for i in 5:
				var h=15+5*(i%3)
				r(x-12+i*5,y-11-h,5,h,"295a40")
				r(x-11+i*5,y-11-h,3,h,"c9df65")
				r(x-11+i*5,y-10-h,3,2,"425936")
			r(x-13,y-19,26,3,"ba6541")
		3:
			for i in 5:
				var h=roundi(9+sin(animation_time*6+i)*5)
				oval(x-8+i*4,y-20,3,h,"ef582b")
				oval(x-8+i*4,y-16,2,5,"ffed70")
			r(x-13,y-16,26,5,"65383c")
		4:
			oval(x,y-20,13,10,"dc6c70")
			for i in 5:r(x-10+5*i,y-29+abs(i-2)*2,3,15,"ffdfb8")
			oval(x,y-15,5,4,PAPER)
		5,10,12:
			for dx in [-11,9]:
				r(x+dx,y-37,5,26,INK)
				r(x+dx+1,y-36,2,25,"af7455")
			r(x-16,y-38,34,6,INK)
			r(x-16,y-38,34,2,"fdbe61")
			if z==5:
				r(x-1,y-49,3,26,GOLD)
				for i in 3:r(x-8,y-40+i*5,17,2,c)
			elif z==10:
				r(x,y-34,1,12,INK)
				box(x-5,y-27,11,12,GOLD)
			else:
				oval(x,y-25,9,9,"ffe9aa")
				oval(x+3,y-28,7,7,"614178")
		6,8:
			for i in [-1,1,0]:
				var xx=x+i*9
				for j in 23-abs(i)*8:
					var w=mini(6,j/2+1)
					r(xx-w,y-34+j+abs(i)*8,w*2,1,"9c71cb" if z==6 else "589dcd")
					r(xx-w,y-34+j+abs(i)*8,w,1,"f3cdff" if z==6 else "ccffff")
		7:
			r(x-9,y-37,19,27,"7f5543")
			r(x-7,y-36,15,25,"ffe3b1")
			for j in 11:r(x-2-j,y-46+j,5+j*2,1,"b04b43")
			for i in 4:
				var angle=animation_time*(1.3 if lit else 0.23)+i*PI/2
				for j in range(4,24):
					var xx=x+roundi(cos(angle)*j)
					var yy=y-35+roundi(sin(angle)*j)
					r(xx-3,yy-3,7,7,"754337")
					r(xx-2,yy-2,5,5,PAPER)
			oval(x,y-35,4,4,INK)
		9:
			for i in [-1,1,0]:
				var yy=y-27+abs(i)*8
				r(x+11*i-2,yy,5,14,PAPER)
				oval(x+11*i,yy,9,6,"9955b9")
				star(x+11*i-2,yy-3,"ffc7e5")
		11:
			oval(x,y-17,17,8,"af7c49")
			oval(x,y-19,16,6,"fff1ac")
			for i in 8:r(x+cos(i*PI/4)*13,y-19+sin(i*PI/4)*5,2,2,INK)
			r(x,y-36,3,18,"865437")
			star(x+1,y-36,GOLD)
		13:
			oval(x,y-20,17,7,"483b83")
			for i in 9:star(x+cos(animation_time+i*TAU/9)*15,y-20+sin(animation_time+i*TAU/9)*7,c)
			oval(x,y-27,6,7,"9068da")
			star(x,y-29,PAPER)
	marker(x,y-46 if z!=7 else y-59,"♪" if lit else "!",c,Vector2i(x/16,y/16) if z==g.zone else null)
var focus_zone=0
func landscape():
	g.ui.signs=[]
	var w=g.realm
	var feet=Vector2(g.pos)*16+Vector2(8,15)
	if g.moving:feet-=Vector2(g.face)*roundf(16*maxf(0,g.delay)*1000/g.db.d.exploration[0].step_ms)
	g.ui.camera=Vector2.ZERO
	if g.zone>=g.db.mail.origin:
		focus_zone=g.zone
		if w.room>=g.db.rail.origin:museum.indoor(feet)
		elif g.zone>=g.db.monsoon.origin:south.draw(feet)
		elif g.zone>=g.db.tour.origin:tour_view.draw(feet)
		elif g.zone>=g.db.sand.origin:sand_view.draw(feet)
		elif g.zone>=g.db.river.origin:river_view.draw(feet)
		elif w.room:islands.indoor(feet)
		else:islands.landscape(feet)
		return
	if not w.room:g.ui.camera=Vector2(240,164 if not g.zone else 145)-feet
	elif w.room>=11:g.ui.camera.y=clampf(155-feet.y,-40,94)
	elif w.room in range(3,9):g.ui.camera.y=clampf((168 if w.room==3 else 143)-feet.y,-42,48)
	if w.room>=11 or w.room in range(3,9):port_view.draw(feet,w.room);return
	if w.room in [9,10]:
		harbor_interior(feet)
		return
	if w.room:
		indoors()
		person(feet.x,feet.y)
		return
	var anchor=feet+g.ui.camera
	var cam=anchor-feet
	var home=g.zone
	focus_zone=home
	r(0,0,480,270,"317ea2")
	for i in 130:
		r(fposmod(i*89+cam.x+animation_time*6,480),posmod(i*53+int(cam.y),272),9,2,"60b9c7")
	for j in range(-1,2):
		for i in range(-1,2):
			var id=w.region(w.coords[home]+Vector2i(i,j))
			if id<0:continue
			offset=cam+Vector2(i*480,j*272)
			if abs(offset.x)>=480 or abs(offset.y)>=272:continue
			overworld.draw(id)
	offset=cam
	overworld.waymarks(home)
	offset=Vector2.ZERO
	person(anchor.x,anchor.y)
	if g.grass(g.pos):overworld.underfoot(anchor)
	climate(w.weather(home))
	if w.night() and home==0:
		for x in [146,189,104,232]:
			var at=cam+Vector2(x,55 if x in [146,189] else 105)
			for size in [24,16,9]:oval(at.x,at.y,size,size,"ffca4b24")
			star(at.x,at.y,"fff1a5")

func climate(kind):
	var hour=g.realm.minutes/60.0
	var darkness=smoothstep(17.0,20.0,hour) if hour>12 else 1.0-smoothstep(5.0,7.0,hour)
	var twilight=maxf(0.0,1.0-absf(hour-17.8)/2.0)
	if twilight>0:r(0,0,480,270,Color(1,0.54,0.22,0.20*twilight))
	if darkness>0:
		r(0,0,480,270,Color(0.065,0.105,0.34,darkness*0.32))
		# A low amber pool follows the travel lantern, even on the skiff.
		var a=Vector2(g.pos*16)+g.ui.camera+Vector2(8,9)
		if not g.realm.room and g.zone<g.db.mail.origin:a=Vector2(240,158 if not g.zone else 139)
		for rad in [44,35,27,18]:
			oval(a.x,a.y,rad,rad*3/4,Color(1.0,0.87,0.56,0.043*darkness))
	if kind=="雨":r(0,0,480,270,"25406a24")
	if kind=="雾":r(0,0,480,270,"c4e5ee1c" if darkness>0.5 else "d4f3ec26")
	var phase=animation_time
	for i in (72 if kind in ["雨","雪"] else 23):
		var x=i*113
		var y=i*i*7+i*37
		match kind:
			"雨":
				var k=fposmod(i*0.07+phase*(1.9+i%4*0.22),1.0)
				var xx=x%480+roundi((1-k)*21)
				var yy=y%302-roundi((1-k)*100)
				if k<0.84:
					for j in (3 if i%3 else 2):r(xx-j,yy+j*3,1,3,"e0fbff88" if i%3 else "c3edff55")
				else:
					var d=roundi((k-0.84)*23)
					r(x%480-d,y%302-10,2,1,"b1e7f89c")
					r(x%480+d,y%302-10,2,1,"b1e7f89c")
			"风":
				var xx=fposmod(x+phase*(55+i%3*11),480)
				var yy=posmod(y,270)+sin(i+phase*3)*7
				r(xx,yy,3,2,"ffe29ad2" if i%2 else "ddfb83d2")
				r(xx+3,yy+roundi(cos(phase*5+i)),2,1,PAPER)
				if i%4==0:r(xx-8,yy+1,6,1,"fffbd076")
			"雪":
				var size=1+i%2
				r(fposmod(x+sin(i+phase)*10,480),fposmod(y+phase*(17+i%20),270),size,size,PAPER)
			"雾":
				oval(fposmod(x+phase*(5+i%7),640)-80,posmod(y,270),78,9,"ffffff13")
			_:
				if darkness>0.6:
					var xx=posmod(x,480)
					var yy=posmod(y,270)+sin(phase+i)*4
					if sin(i*2+phase*2)>0.1:oval(xx,yy,4,4,"ffda6d26")
					r(xx,yy,2,1,GOLD)

func cabin_floor(left,right,blue):
	var colors=["75a6aa","739da6","84b1af","7eabae"] if blue else ["dda169","e2a468","dc9861","e5aa70"]
	for j in 16:
		var y=96+j*8
		var start=left-((j*17)%38)
		for x in range(start,right,38):
			var a=maxi(x,left)
			var b=mini(x+38,right)
			var width=b-a
			var n=posmod(37*x+13*j,53)
			r(a,y,width,8,"4d8087" if blue else "ad704e")
			if width<2:continue
			r(a+1,y,width-1,7,colors[n%4])
			r(a+1,y,width-1,1,"fffbd831")
			if width<18:continue
			r(a+3,y+3+n%2,5+n%9,1,"522e4423")
			r(b-9,y+5,7,1,"ffedbf37")
			if n%3==0:r(a+2,y+2,1,1,"522c458c")
	r(left,96,right-left,3,"36284246")
	for x in [left,right-4]:r(x,96,4,128,"2921382c")
	for x in [left+12,right-48]:
		for i in 14:
			var a=x-i
			var y=98+i*3
			var light="bfecff14" if g.realm.night() else "fff8cf30"
			r(a,y,14,3,light)
			r(a+17,y,15,3,light)
	for x in [left-10,right+7]:
		for j in range(2,10):
			var v=j*17
			r(x,56+v,2,7,"f4bd6840")
	r(163,127,155,5,"5622333d")

func window_trim(x,y,w,h,trim):
	for d in [0,1]:
		for j in 10:
			var width=4+absi(6-j)
			var xx=x-1 if d==0 else x+w-width+1
			r(xx,y+j*3,width,3,trim)
			r(xx+1,y+j*3,1,3,"ffefce5e")
		r(x-1 if d==0 else x+w-5,y+17,6,2,GOLD)
	r(x-3,y-2,w+6,3,"733f38")
	r(x-3,y-3,w+6,1,"ffc265")
	r(x-2,y+h,w+4,1,"fac184")
	if not g.realm.night():
		r(x+10,y+4,5,1,"fffded")
		r(x+8,y+5,7,1,"fffded")
		r(x+10,y+h-6,5,1,"fffded")
	else:
		star(x+11,y+9,GOLD)
		r(x+w-10,y+h-9,2,1,GOLD)

func indoors():
	var shop=g.realm.room==1
	var hue="b84640" if shop else "286987"
	r(0,0,480,270,"17253b")
	box(86,39,308,193,"714541")
	r(92,44,296,178,"f1c78b")
	cabin_floor(96,384,false)
	for x in [94,151,325,380]:r(x,45,6,51,"8f5141")
	for x in [106,337]:
		box(x,53,34,31,"385278" if g.realm.night() else "8ce1e7")
		r(x+16,54,3,29,PAPER)
		r(x+2,66,30,3,PAPER)
		r(x-2,82,38,5,"7a443d")
		window_trim(x,53,34,29,hue)
	for x in [161,275]:
		box(x,50,45,44,"77433b")
		for j in 3:
			for i in 5:
				var u=x+4+i*8
				var v=55+j*13
				var tint=[GOLD,"71c589","ed7171","81b5ee","da9559"][(i*3+j)%5]
				if shop:
					r(u,v+2,6,6,tint)
					r(u+1,v,4,3,tint)
					r(u+1,v-1,4,2,PAPER)
					r(u+1,v+3,4,2,"ffeacc")
				else:
					var rise=(i+2*j)%4
					r(u,v-rise,6,8+rise,tint)
					r(u+1,v+1-rise,4,1,PAPER)
					r(u+1,v+5,4,1,"7446406b")
				r(u,v+2,1,5,"ffd6978c")
			r(x+1,63+j*13,43,2,"dc8f52")
	box(208,49,65,20,hue)
	label("潮声杂货铺" if shop else "风铃会馆",240,63,10,PAPER,true)
	person(240,100,true,hue)
	box(160,96,160,32,"8a4a3b")
	r(162,98,156,12,"ffcd83")
	for i in 9:
		r(166+i*17,113,14,10,"c27746")
		r(167+i*17,113,12,1,"eeab6b")
		r(171+i*17,116,4,2,GOLD)
	r(162,108,156,2,"d8854d")
	if g.ui.markers:
		box(223,111,35,14,PAPER)
		label("买卖" if shop else "委托",240,121,8,INK,true)
	for x in [172,189,283,300]:
		oval(x,103,6,3,"9e583c")
		if shop:
			oval(x,98,5,5,"d74943")
			r(x,91,5,3,"499055")
		else:
			r(x-5,95,11,8,PAPER)
			r(x-4,97,8,1,"96735d")
			r(x-4,99,6,1,"96735d")
			r(x+2,101,3,2,"d45246")
	box(176,160,48,32,"783f37")
	r(178,162,44,21,"e19d66")
	r(182,165,16,12,PAPER)
	for j in 3:r(184,167+3*j,11,1,"89615a")
	flowers(210,177)
	box(226,131,44,94,hue)
	for x in [230,264]:r(x,134,2,86,GOLD)
	for y in [147,196]:
		for i in range(-6,7):
			var v=6-absi(i)
			r(248+i,y-v,1,1,"fed17e")
			r(248+i,y+v,1,1,"fed17e")
		star(248,y,GOLD)
	if g.ui.markers and not shop:
		box(328,133,32,14,"fff1bf")
		label("培育",344,143,8,INK,true)
		g.ui.signs.append([Rect2(328,133,32,14),Vector2i(21,10)])
	person(136,159,true,"4e9079")
	person(344,175,true,"c56749")
	label("↓ 出口",248,220,9,PAPER,true)

func atlas():charts.draw()

func glow(x,y,col):
	for k in [18,12,7]:
		oval(x,y,k,k,Color(Color(col),0.13))
	star(x,y,col)

func pier_sign(x,y,title):
	if title=="潮灯港" and g.zone!=focus_zone:return
	if not g.ui.markers or Vector2(g.pos*16).distance_to(Vector2(x,y))>105:
		r(x-2,y-7,4,12,"774d38")
		r(x-5,y-9,10,5,GOLD)
		return
	var dest={"潮灯港":Vector2i(5,13),"回村":Vector2i(14,2),"出海":Vector2i(17,12),"回声洞":Vector2i(25,4),"帆羽岛":Vector2i(4,8),"雷礁岛":Vector2i(25,8),"返航":Vector2i(14,14)}
	if dest.has(title) and (title!="潮灯港" or g.zone==focus_zone):
		g.ui.signs.append([Rect2(offset+Vector2(x-21,y-19),Vector2(42,20)),dest[title]])
	r(x-2,y-5,4,10,"784439")
	box(x-21,y-19,42,15,"ffe6a3")
	label(title,x,y-8,8,INK,true)

func dock_entry():
	r(80,176,16,61,"eaca83")
	for k in 7:
		r(72,198+k*6,32,6,"77433e")
		r(73,198+k*6,30,5,"d28d56")
		r(73,198+k*6,30,1,"ffcb75")
	for x in [72,102]:
		r(x,196,3,42,"7a4342")
		lamp(x,204)
	pier_sign(88,227,"潮灯港")

func harbor_interior(feet):
	var forge=g.realm.room==9
	var trim="b94c35" if forge else "23778a"
	var shade="573347" if forge else "263960"
	r(0,0,480,270,"152235")
	box(72,44,336,186,shade)
	r(78,49,324,173,"cf8454" if forge else "88b1b5")
	cabin_floor(80,400,not forge)
	for x in [82,147,326,393]:
		r(x,48,6,48,shade)
		r(x,48,2,48,"ffdb98")
	for x in [97,343]:
		box(x,54,42,36,"243a60" if g.realm.night() else "7bd3df")
		if g.realm.night():star(x+10,64,GOLD)
		else:r(x+3,75,36,11,"419bb9")
		r(x+19,56,3,31,PAPER)
		r(x+2,70,38,3,PAPER)
		r(x-2,88,46,4,shade)
		window_trim(x,54,42,34,trim)
		lamp(x-6,95)
	for x in [161,270]:
		box(x,53,49,42,shade)
		for k in 2:
			for j in 5:
				var xx=x+4+j*8
				var yy=57+k*18
				if forge:
					r(xx+2,yy,2,4,"c79b56")
					r(xx,yy+3,6,8,"f5aa4c")
					r(xx+2,yy+4,2,5,"fff5aa")
				else:
					r(xx,yy+2-j%3,6,11+j%3,[GOLD,"67b3be","de7066","85c698"][(k+j)%4])
					r(xx+1,yy+4,4,2,PAPER)
			r(x+2,70+k*18,45,3,"b1744d")
	box(209,49,62,20,trim)
	label(g.port.NAMES[g.realm.room],240,63,10,PAPER,true)
	person(232,100,true,trim)
	box(160,96,160,32,shade)
	r(162,98,156,12,"efb774")
	for i in 9:r(165+i*17,113,15,11,"b06c45")
	for x in [176,292]:
		if forge:
			oval(x,103,10,4,"855048")
			for i in 3:r(x-5+i*4,95+i%2*3,4,8,GOLD)
		else:
			r(x-12,98,24,9,PAPER)
			r(x-9,100,14,2,"4b9a89")
			star(x+6,103,"e3544b")
	box(209,131,47,94,trim)
	for x in [213,250]:r(x,134,2,86,GOLD)
	for y in [148,196]:
		oval(232,y,10,8,GOLD)
		oval(232,y,8,6,trim)
		star(232,y,PAPER)
	for x in [112,304]:
		box(x,160,64,32,shade)
		r(x+2,162,60,21,"da965d")
		r(x+5,186,54,3,"9e5f42")
	if forge:
		box(118,145,52,39,"834644")
		r(124,152,40,26,INK)
		for i in 8:
			var h=10+roundi(7*sin(i*3+animation_time*6))
			r(128+i*4,176-h,4,h,"f2693c")
			r(128+i*4,178-h/2,4,h/2,GOLD)
		glow(144,166,"ffcf65")
		for i in 6:r(124+i*7,147-posmod(int(animation_time*15)+i*13,20),2,2,GOLD)
		box(313,156,43,24,"507499")
		for j in 5:r(317,159+j*4,32,1,"7399b8")
		r(330,159,9,17,"9bdfe5")
		r(326,165,17,4,"dcfffe")
	else:
		for i in 3:
			var x=126+i*18
			r(x,154,2,20,INK)
			r(x-6,172,14,4,"703e3b")
			oval(x,160,7,10,["ffd55c","bf8aff","6ae5cf"][i])
			r(x-3,154,2,7,PAPER)
		r(312,160,48,20,PAPER)
		for i in 3:oval(319+i*13,170+i%2*4,6,4,"51a897")
		oval(342,163,10,10,INK)
		oval(342,163,8,8,GOLD)
		r(341,156,2,12,"c7453e")
	for a in [[232,124,"委托"],[144,190,"暖炉" if forge else "调查"],[336,190,"图纸" if forge else "潮汐"]]:
		box(a[0]-15,a[1]-10,30,13,PAPER)
		label(a[2],a[0],a[1],8,INK,true)
	label("↓ 出口",232,220,9,PAPER,true)
	person(feet.x,feet.y)

func slots_ui():
	var b=combat_view
	var slots=g.slots
	r(0,0,480,270,"142a42")
	for i in 56:r(i*97%480,i*i*7%270,2,1,"2e485f")
	b.banner(25,6,430,255,"203b52","54778b")
	label("存档管理    /    "+slots.source_title(),40,31,14,GOLD)
	b.chip("Esc 返回",387,16,54,"3b6275",PAPER)
	label("↑ ↓ 选择    读取前会留档    F6 打开存档管理",41,48,9,"b4d7dc")
	if slots.old_files:b.chip("V 切换页  %d/%d"%[slots.page+1,slots.sources.size()],343,37,95,"3b6275",PAPER)
	for i in slots.rows.size():
		var y=60+i*40
		var row=slots.rows[i]
		var selected=g.choice==i
		box(40,y,400,36,GOLD if selected else "d5e7dc")
		b.chip(row.get("source","0%d"%(i+1)),44,y+11,46 if row.has("source") else 26,INK,PAPER)
		if row.valid:
			if not row.has("source"):b.thumbnail(row.lead.id,91,y+17,0.44,g.db.evolved(row.lead))
			fit("%s  ·  %s"%[row.name,g.db.title(row.lead)],106,y+15,188,10)
			b.right("主档异常 · 可恢复" if row.backup else row.time,428,y+15,9,"ac3e49" if row.backup else "346176")
			fit(row.detail,106,y+28,318,9)
		else:label("数据损坏，备份不可用" if row.exists else "空白槽位",107,y+22,10,"9e3d48" if row.exists else "426379")
	if slots.pending!="":
		var reminder="？" if slots.pending in ["保存","覆盖","删除"] else "并替换自动档？"
		fit("确认"+slots.pending+"「%s」第 %d 条记录"%[slots.source_title(),g.choice+1]+reminder,240,201,400,11,GOLD,true)
		box(165,215,150,30,"f6ad83")
		label("确认  Enter",240,235,11,INK,true)
		box(325,215,78,30,"bee4dc")
		label("取消",364,235,10,INK,true)
	else:
		fit(g.note if g.note else slots.help(),240,200,396,9,PAPER,true)
		for i in 3:
			var enabled=[slots.can_save(g),slots.rows[g.choice].valid,slots.rows[g.choice].exists and slots.can_delete()][i]
			box(44+i*132,210,124,32,("f5a890" if i==2 else "9edccd") if enabled else "577183")
			label(["F5  保存","F9  读取","Del  删除"][i],106+i*132,231,11,INK if enabled else "bdd0d7",true)
func tier(weight):
	for row in g.db.d.rarity:
		if weight<=row.weight:return row.name
	return ""
