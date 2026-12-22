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

var offset=Vector2.ZERO
func r(x,y,w,h,c):
	x+=offset.x
	y+=offset.y
	if x+w<0 or x>=480 or y+h<0 or y>=270:return
	draw_rect(Rect2(round(x),round(y),w,h),Color(c))

func label(s,x,y,size=9,c=INK,center=false):
	draw_set_transform(Vector2(x,y)+offset,0,Vector2.ONE/3)
	var left=0.0
	if center: left=-font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size*3).x/2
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

func pet(id,x,y,z,flip=false,evo=false):
	var pal={"o":INK,"a":COLORS[id],"d":DARK[id],"w":"fff7da","h":"c1f58c" if id==0 else ["","ffbc66","a5f6ff","f1c6ff"][id],"g":GOLD,"p":"ff9080"}
	var rows=PIX[id]
	if id==3 and g.zone:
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

func tree(x,y):
	oval(x,y-2,14,4,"579c60")
	r(x-4,y-12,9,12,"553f40")
	r(x-2,y-7,3,6,"ad7045")
	for a in [[0,-16,14,11],[-6,-20,9,9],[6,-21,9,9],[0,-28,10,9]]:
		oval(x+a[0],y+a[1],a[2],a[3],"20545a")
		oval(x+a[0],y+a[1]-1,a[2]-1,a[3]-2,"278366")
	for a in [[-7,-21],[5,-22],[0,-29]]:
		oval(x+a[0],y+a[1],7,6,"4eb65f")
		oval(x+a[0]-1,y+a[1]-3,5,3,"90d958")
		r(x+a[0]-3,y+a[1]-5,4,2,"c7e767")
	r(x-10,y-15,4,2,"9cde60")
	r(x+2,y-12,3,2,"62c965")

func house(x,y,blue):
	r(x-3,y+57,86,9,"629d59")
	r(x,y+20,80,43,"643f40")
	r(x+2,y+23,76,36,"f9cd88")
	for i in 5:r(x+2,y+36+i*5,76,2,"ffe3a5")
	for i in [3,73,29,47]:r(x+i,y+33,4,27,"ad6341")
	for i in [10,56]:
		r(x+i,y+39,14,15,"814244")
		r(x+i+2,y+41,10,10,"4386a5")
		r(x+i+2,y+46,10,5,"8de3dd")
		r(x+i+6,y+41,2,10,PAPER)
		r(x+i-1,y+53,16,2,"a3513d")
	r(x+32,y+38,16,24,"5f3742")
	r(x+34,y+40,12,21,"a65740")
	r(x+42,y+50,2,2,GOLD)
	r(x+29,y+61,22,4,"fff0c4")
	r(x+58,y-6,10,19,"884749")
	r(x+56,y-7,14,4,"ffdc97")
	for j in 6:
		var u=x+5-j*2
		r(u-2,y+j*5,74+j*4,9,"513748")
		r(u,y+j*5+1,70+j*4,6,"237099" if blue else "bf4241")
		r(u,y+j*5+1,70+j*4,4,"42b8c0" if blue else "f67449")
		for k in 9:r(u+2+k*8,y+j*5+1,5,1,"90e3cf" if blue else "ffb664")
	r(x+31,y+13,18,18,"673c47")
	r(x+33,y+15,14,14,"ffdf94")
	star(x+40,y+22,"d25440")

func person(x,y,npc=false,shirt="965abe"):
	oval(x,y-1,7,2,"25443266")
	var coat=Color(shirt) if npc else Color("2b84bd")
	var step=2 if g.moving and not npc and int(g.t*10)%2 else 0
	r(x-5,y-9,4,9-step,INK)
	r(x+1,y-9,4,9,INK)
	r(x-7,y-13,14,9,INK)
	r(x-6,y-12,12,6,shirt if npc else "2b84bd")
	r(x-2,y-12,4,5,GOLD)
	r(x-7,y-21,14,13,"402e41")
	if npc or g.face!=Vector2i.UP:
		r(x-5,y-17,10,7,"ffcb91")
		for i in [-3,2]:r(x+i+(0 if npc else g.face.x),y-16,2,3,INK)
	r(x-7,y-24,14,7,INK)
	r(x-6,y-23,12,5,coat if npc and shirt!="965abe" else "ffcf66" if npc else "f05242")
	r(x-4,y-24,8,2,coat.lightened(0.45) if npc and shirt!="965abe" else "ffe898" if npc else "ff8860")
	r(x-8,y-19,16,2,"a56848" if npc else "a7313b")
	r(x-2,y-22,4,3,PAPER)
	r(x-6,y-17,2,4,"663943")
	r(x+4,y-17,2,4,"663943")
	r(x-7,y-9,2,3,"ffc38e")
	r(x+5,y-9,2,3,"ffc38e")
	if shirt in ["e45d54","db80a7","4e9079"]:
		for i in [-8,5]:
			r(x+i,y-17,3,8,"753b39")
			r(x+i,y-11,3,2,shirt)
		star(x+5,y-21,PAPER)
	elif shirt=="457ea4":
		r(x-4,y-13,8,4,PAPER)
		r(x-2,y-13,4,1,"845040")
	elif shirt=="b73a48":
		r(x-6,y-12,12,2,"ff894e")
		r(x-10,y-12,5,3,"db4135")
		r(x-8,y-20,16,2,"30364d")

func world():
	r(0,0,480,272,"99d864")
	for i in 480:
		var x=(i*137)%480
		var y=(i*71+i*i*13)%269
		r(x,y,3,2,"b1e46c" if i%3 else "7ec754")
		if i%9==0:star(x,y,PAPER if i%2 else "ff8691")
	for a in [[28,141,408,23],[156,23,24,242],[90,100,13,46],[219,100,13,46]]:
		r(a[0]-2,a[1]-2,a[2]+4,a[3]+4,"cfb563")
		r(a[0],a[1],a[2],a[3],"f6d789")
	for i in 48:r(38+i*8,145+i*7%17,4,2,"eabd74")
	r(303,0,50,270,"996243")
	r(305,0,46,270,"68eddb")
	r(308,0,40,270,"36bad2")
	r(313,0,30,270,"329ada")
	for i in 43:
		r(307+i*17%38,(i*47+int(g.t*14))%270,5,1,"a5fafa")
	for i in 10:
		r(298+i*6,139,6,26,"85473c")
		r(299+i*6,140,5,24,"ebaa5f")
		r(299+i*6,144,2,14,"ffd47a")
	for y in [136,162]:
		r(294,y,68,4,"693f3c")
		r(294,y,68,2,"e69a55")
		for x in [294,354]:
			r(x,y-4,8,9,"733f3d")
			r(x+1,y-4,6,4,"ffcd7a")
	for j in 17:
		for i in 30:
			var p=Vector2i(i,j)
			var x=i*16
			var y=j*16
			if i in [19,20,21]:continue
			if g.forest(p):
				if (i+j)%2==0 or i in [1,28] or (j>=3 and j<=14):tree(x+8,y+20)
			elif g.grass(p):
				r(x,y,16,16,"65b853")
				for k in 4:
					var a=x+k%2*8
					var b=y+floori(k/2.0)*8
					r(a+1,b+3,6,5,"298661")
					r(a,b+1,2,4,"3a9952")
					r(a+6,b+1,2,5,"3a9952")
					r(a+3,b,2,6,"94d843")
					r(a+3,b,2,2,"dbf56c")
	house(64,48,false)
	house(192,48,true)
	for base in [64,192]:
		for j in 9:
			var yy=75+roundi(sin(j*PI/8)*5)
			r(base+j*8,yy,8,1,"69444a")
			r(base+j*8+1,yy+1,5,4,["ffe286","f37169","82f3d3"][j%3])
			r(base+j*8+2,yy+5,3,2,PAPER)
		for xx in [base+2,base+66]:
			r(xx,97,12,6,"894938")
			for h in 3:star(xx+2+h*4,95+h%2*2,"fff49d")
	person(200,143,true)
	box(192,100,16,16)
	r(199,103,3,10,"ed5652")
	r(195,107,11,3,"ed5652")
	oval(408,157,15,5,"896953")
	for x in [49,79,258,280,365,426]:
		r(x,176,4,12,"8c5540")
		r(x,176,4,3,"ffe4a1")
		if x in [49,258,365]:r(x,180,24,3,"c78e54")
	if g.zone<2:pet(3,408,155,2)
	else:person(408,155,true)
	star(408,117,GOLD)
	for x in [55,115,200,242,355]:flowers(x,119)
	lamp(146,69)
	lamp(189,69)
	for i in [0,1,2,4]:
		oval(312+i%2*30,48+i*39,6,3,"339a78")
		star(312+i%2*30,46+i*39,"ff91a1")
	for i in 6:oval(126+sin(g.t+i)*3,41-(int(g.t*9)+i*6)%32,3,2,"fff4dd99")

func sky():
	for i in 44:r(0,i*4,480,4,Color("63bfea").lerp(Color("fff1be"),i/44.0))
	oval(382,58,26,26,"fff4c2")
	for i in 6:
		var x=(i*119+int(g.t*4))%580-50
		var y=36+i*39%74
		oval(x,y,35,6,"fffbdf")
		oval(x-10,y-5,15,10,"fffbdf")
		oval(x+8,y-7,12,14,"fffbdf")
	for i in 13:oval(i*43,160,56,40+i*21%47,"68b69b")
	r(0,150,480,120,"b1dc65")
	for i in 17:tree(i*32,160+i*7%14)
	for i in 110:r(i*113%480,176+i*23%96,6,2,"8fc956")

func pick():
	label("星 灵 物 语",240,37,25,INK,true)
	label("风 铃 归 湾    /    选择你的第一位伙伴",240,56,10,INK,true)
	for i in 3:
		var x=104+i*136
		var y=79 if i!=g.choice else 70
		if i==g.choice:box(x-63,y-4,126,146,GOLD)
		box(x-60,y,120,138)
		oval(x,y+51,43,39,Color(COLORS[i]).lerp(Color(PAPER),0.54))
		oval(x,y+79,27,5,DARK[i])
		creature(g.starters[i],x,y+79,4)
		label(g.db.d.spirits[g.starters[i]].name,x,y+105,14,INK,true)
		label(g.db.d.spirits[g.starters[i]].primary+" 系    /    "+g.db.d.skills[g.db.pools[g.starters[i]][0].move].name,x,y+123,10,INK,true)
		if i==g.choice:
			star(x-42,y+16,DARK[i])
			star(x+39,y+66,DARK[i])
	box(106,232,268,25,INK)
	label("←  →   切换伙伴          Enter / 空格   确认",240,249,10,PAPER,true)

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

func grove(x,y):
	r(x-4,y-19,8,23,"493856")
	for a in [[0,-18],[-9,-22],[9,-22],[0,-33]]:
		oval(x+a[0],y+a[1],13,11,"302f64")
		oval(x+a[0],y+a[1]-2,12,9,"674b99")
		oval(x+a[0],y+a[1]-6,10,6,"aa72cb")
		r(x+a[0]-5,y+a[1]-11,8,2,"f5a0e0")

func lake():
	r(0,0,480,272,"46988b")
	for i in 300:r(i*139%480,(i*83+i*i)%270,4,2,"64b596")
	r(24,150,414,21,"afa593")
	r(153,48,28,210,"afa593")
	for i in 49:r(39+i*8,153+i*7%15,4,2,"d2c3ac")
	for i in 22:r(156+i*7%21,53+i*8,4,2,"cfb8a4")
	r(192,0,288,146,"5dc8ce")
	for j in 35:r(194,j*4,286,4,Color("28366c").lerp(Color("357ba7"),j/35.0))
	oval(283,68,34,34,"95cafe33")
	oval(283,68,24,24,"ffeac1")
	oval(293,61,20,20,"304d81")
	for i in 7:
		var x=207+i*22+sin(g.t+i)*2
		var y=103+i*17%32
		oval(x,y+4,7,2,"508c94")
		oval(x,y,7,3,"42806a")
		r(x-3,y-4,6,4,"ff99ad")
		r(x-1,y-6,2,5,PAPER)
	for i in 85:
		r(198+i*83%270,32+(i*67)%106,7+int(sin(g.t+i)*4),1,"92deec")
	for i in 12:r(260+i*13%29,96+i*3,16+int(7*sin(g.t+i)),2,"ffe5ad")
	for i in 7:
		var x=210+i*22
		oval(x,129-i%3*7,8,3,"258079")
		star(x,125-i%3*7,"ff95ba")
	for i in 10:
		r(368,96+i*6,64,6,"532f50")
		r(370,96+i*6,60,5,"b36e60")
	for x in [368,432]:lamp(x,104)
	for i in 16:
		grove(12,i*21)
		grove(464,i*21)
	for i in 16:
		grove(i*32,44)
		if i!=5:grove(i*32,285)
	for j in 14:
		for i in 21:
			if g.grass(Vector2i(i,j)):
				for k in 4:
					var x=i*16+k%2*8
					var y=j*16+floori(k/2.0)*8
					r(x,y,8,8,"235956")
					r(x+1,y+2,6,5,"309070")
					r(x+3,y,2,5,"98f096")
	lamp(142,233)
	lamp(192,233)
	grove(344,204)
	oval(104,188,24,9,"313d69")
	oval(104,186,21,7,"68eeed")
	for i in 4:star(94+i*7,174+sin(g.t*2+i)*5,GOLD)
	label("月光泉",104,207,9,PAPER,true)
	if g.zone<2:pet(3,408,128,2)
	else:person(408,128,true)
	star(408,89,GOLD)
	for i in 22:
		star(i*73%450+10,55+i*49%165+sin(g.t+i)*5,GOLD)

func hud():
	box(354,29,121,16,INK)
	label("G 路网  %d日 %s %s"%[g.realm.day,g.realm.clock_text(),g.realm.weather(g.zone) if g.realm.room in [0,3,6,7,11,12,13] else "地下" if g.realm.room in [4,5,8] else "室内"],414,40,8,PAPER,true)
	if g.story.quiet:
		box(224,5,44,23,GOLD)
		label("避敌",246,20,9,INK,true)
	var u=g.lead()
	box(5,5,215,23)
	label("%s   /   %s L%d   %d/%d"%[g.port.NAMES[g.realm.room] if g.realm.room>=3 else g.db.d.zones[g.zone].name,g.db.title(u),u.lv,u.hp,g.db.stat(u,0)],14,20)
	box(272,5,203,23)
	label("伙伴 %d    徽章 %d/2    金币 %d"%[g.units.size(),g.badges,g.coins],374,20,9,INK,true)
	box(6,244,468,22,INK)
	box(5,29,165,20,INK)
	label("◆ "+g.guide.summary(g,g.guide.tracked),12,42,9,GOLD)
	box(170,29,40,20,GOLD)
	label("V 任务",190,42,9,INK,true)

	var prompt=g.port.hint(g) if g.realm.room>=3 else "E  前往潮灯港" if g.zone==0 and not g.realm.room and g.pos.distance_to(g.port.ENTRY)<=1 else ""
	if prompt=="" and g.realm.room in [4,5]:prompt="R 切换避敌   ·   "+("上层  晶砂鼹 / 铜铃蝠  Lv.2–3" if g.realm.room==4 else "深层  铜铃蝠 / 石鳃螈  Lv.3–5")
	if g.ui.busy:
		var p=g.pos
		for step in g.ui.route:
			p+=step
			var at=Vector2(p*16)+Vector2(8,8)+g.ui.camera
			r(at.x-2,at.y-2,5,5,INK)
			r(at.x-1,at.y-1,3,3,GOLD)
	if g.guide.mini:radar()
	if g.guide.receipt.size():
		var id=g.guide.receipt.front()
		box(10,172,202,44,INK)
		label("◆ 已到账   "+g.guide.title(g,id),19,189,10,GOLD)
		label(g.guide.loot(g,id),19,205,10,PAPER)
		r(14,211,194*g.guide.left*1000/g.db.d.atlas[0].receipt_ms,2,GOLD)
	var hint="存档失败" if g.save_error else g.note if g.timer>0 else prompt
	if hint!="":
		box(50,222,380,19,INK)
		label(hint,240,235,9,PAPER,true)
	for i in 8:
		box(i*60,244,59,25,"255269" if i%2 else INK)
		label(g.ui.LABELS[i],30+i*60,261,10,PAPER,true)

const PALETTE={"草":"65be62","火":"fa7148","水":"43baf3","雷":"ffbf32","岩":"be8658","风":"58d8b6","冰":"8cdbed","毒":"ba74de","钢":"95a9c2","光":"ffd167","影":"7966ad","星":"9d8cff"}
func creature(id,x,y,z,evo=false,back=false):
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
	var sprite_texture=g.sprite_cache[path]
	if sprite_texture:
		var flip=not back and g.mode=="battle"
		var anchor=Vector2(round(x),round(y)-72+int(g.mode=="battle")*3)
		draw_set_transform(anchor,0,Vector2(-1 if flip else 1,1))
		draw_texture(sprite_texture,Vector2(-40,0))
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
func stats(u,x,y):
	box(x,y,193,44)
	var cap=g.db.stat(u,0)
	label("%s L%d  %s "%[g.db.title(u),u.lv,g.db.types(u.id)],x+9,y+15,9)
	label("%d/%d"%[u.hp,cap],x+161,y+15,9,INK,true)
	r(x+9,y+20,174,6,"b2b5a6")
	r(x+9,y+20,roundi(174.0*u.hp/cap),6,"46b87e" if u.hp*2>cap else "ed854d")
	label("能量 %d/%d   %s %s"%[u.energy,g.db.rules.energy_max,u.state,"盾" if u.barrier else ""],x+9,y+38,8)
func battle():
	var u=g.lead()
	var v=g.enemy
	var underground=g.realm.room in [4,5]
	if g.realm.room>=11:
		r(0,82,480,100,"2186ab")
		for j in 120:r(j*101%480,84+j*57%95,8+sin(j+g.t)*5,2,"65cad1")
		for j in [45,220,456]:
			oval(j,84,42,9,"f8d294")
			tree(j,82)
			tree(j+14,80)
		skiff(247,130)
	elif underground:grotto_battle()
	elif g.zone in [1,12,13]:
		for j in 32:r(0,j*5,480,5,Color("1a2051").lerp(Color("9868ae"),j/32.0))
		for i in 50:
			var sx=i*103%479
			var sy=(i*83+i*i)%126
			if i%6==0:star(sx,sy,GOLD)
			else:r(sx,sy,2,1,PAPER)
		oval(253,45,26,26,"e5c9ed")
		oval(263,39,22,22,"503b79")
		for j in 14:oval(j*38,123,39,18+j*31%30,"383369")
		r(0,123,480,70,"335184")
		for i in 56:r(i*83%480,124+i*37%55,10+roundi(cos(g.t+i)*6),2,"649bbe")
		for i in 7:r(230+sin(i+g.t)*7,125+i*5,32-i*3,2,"f9daaf")
		for i in [0,1,2,12,13,14]:grove(i*35,146)
	elif g.zone:r(0,0,480,200,Color(PALETTE[g.db.d.zones[g.zone].element],0.23))
	oval(354,117,91,16,"38415e" if underground else "639e72")
	oval(354,114,91,15,"889dc0" if underground else "d9eb88")
	oval(354,112,42,6,"526c94" if underground else "95c461")
	if v.boss and v.id!=102:pet(3,354,112,5,true)
	else:creature(v.id,354,112,5,g.db.evolved(v),true)
	oval(108,173,114,18,"8497bc" if underground else "e7ed8e")
	oval(108,169,50,7,"526c94" if underground else "95c461")
	creature(u.id,108,168,5,g.db.evolved(u))
	stats(v,14,11)
	if g.zone in g.story.bells:
		box(14,58,113,17,GOLD)
		label("遗迹共鸣   初始能量 +1",70,70,8,INK,true)
	stats(u,274,130)
	r(0,178,480,92,INK)
	label(g.note,240,191,9,PAPER,true)
	var labels=["换人","回春果 ×"+str(g.bag[0]),"收服","离开"]
	var tips=["切换到下一位可出战伙伴","恢复 30 体力   /   C 使用净露","星纹铃 ×%d  ≤50%%    琥珀铃 ×%d  ≤75%%"%[g.bag[2],g.bag[3]],"安全离开"]
	if g.realm.trainer>=0:
		var a=g.realm.TRAINERS[g.realm.trainer]
		box(14,78,134,19,INK)
		label(a[0]+"   %d / %d"%[g.realm.round_index+1,a[2].size()],81,91,9,PAPER,true)
		labels[2]="禁止收服"
		labels[3]="认输"
		tips[2]="训练师的伙伴不能收服"
		tips[3]="结束这次挑战，下次从第一只重新开始"
	for i in 8:
		var x=7+i%4*117
		var y=211+floori(i/4.0)*27
		var m=g.db.d.skills[u.moves[i]] if i<4 else {}
		var selected=g.choice==i
		var color=PALETTE.get(m.element,"aac2d8") if i<4 else "82b8c4"
		var dim=i<4 and u.energy<m.cost
		r(x,y,114,25,GOLD if selected else "405e76")
		r(x+2,y+2,110,21,"fff0c1" if selected else "223e57")
		r(x+3,y+3,4,19,color)
		var ink=INK if selected else PAPER
		if i<4:
			label(m.element,x+12,y+17,10,INK if selected else color)
			label(m.name,x+29,y+17,10,ink)
			label("%d能"%m.cost,x+98,y+17,8,"d56c53" if dim else ink,true)
		else:label(labels[i-4],x+58,y+17,10,ink,true)
		if selected:
			var tip=g.db.description(m)+"   属性 ×%.2f"%g.db.factor(m.element,v) if i<4 else tips[i-4]
			label("第 %d 回合    "%g.turn+tip,240,205,9,GOLD,true)
func _draw():
	if g.mode=="tracking":tracker();return
	if g.mode in ["title","options"]:front_page();return
	if g.mode=="slots":slots_ui();return
	if g.mode in ["cast","fish"]:landscape();fishing_ui();return
	if g.mode=="pick":
		sky()
		pick()
		label("F6 存档",10,17,9,INK)
	elif g.mode=="battle":
		sky()
		battle()
	elif g.mode=="result":
		sky()
		var event=g.events.front()
		box(44,24,392,222)
		label("成长记录  /  "+str(g.events.size()),240,53,15,INK,true)
		creature(event[0].id,240,156,5,g.db.evolved(event[0]))
		label(event[1],240,182,13,INK,true)
		label(g.note,240,207,10,INK,true)
		label("空格继续  ·  回到地图后按 K 配招",240,232,9,INK,true)
	else:
		if g.mode=="atlas":
			atlas()
			return
		landscape()
		if g.mode=="map":
			hud()
			if g.ui.transition>0:r(0,0,480,270,Color(0.08,0.15,0.23,0.6*g.ui.transition*1000/g.db.d.exploration[0].fade_ms))
		elif g.mode in ["dialog","tune"]:narrative()
		else:panel()
func panel():
	var d=g.db.d
	var mode=g.mode
	var c=g.choice
	var n=g.size_of()
	var headings={"bag":"旅行背包","team":"伙伴与仓库","skills":"技能配置","shop":"行旅商店","quests":"调查委托","travel":"调查地图","dex":"星灵图鉴"}
	var helps={"bag":"确认使用或装备   R 卸下   B 去商店","team":"确认设首发或换入仓库伙伴    K 配招","skills":"左右选槽   上下选招   确认装入或换位","shop":"确认买   X 卖   U 使用或装备   R 卸下","quests":"确认领取已完成的委托","travel":"确认前往   ·   在深草中移动遇敌","dex":"点击右侧切换形态   滚轮选择   左右翻页"}
	r(0,0,480,270,"11244188")
	box(10,9,460,253)
	label(headings[mode],24,33,14)
	label("%d / %d     金币 %d    徽章 %d/2"%[c+1,n,g.coins,g.badges],349,32,10,INK,true)
	box(21,44,156,180,"e1ecdb")
	r(181,48,2,170,"c1cfb3")
	var base=clampi(c-3,0,maxi(0,n-7))
	for i in range(base,mini(base+7,n)):
		var y=51+(i-base)*24
		var txt=""
		match mode:
			"team":txt=("* " if i==g.active else "队 " if i<g.db.rules.max_party else "库 ")+g.db.title(g.units[i])+"  L"+str(g.units[i].lv)
			"skills":
				var u=g.units[g.member]
				var id=g.db.known(u)[i]
				txt=("[%d] "%(1+u.moves.find(id)) if id in u.moves else "      ")+d.skills[id].name
			"shop","bag":txt=d.items[i].name+"    ×"+str(g.bag[i])
			"quests":txt=d.quests[i].npc+("  已领" if i in g.claimed else "")
			"travel":txt=("♪ " if i in g.story.bells else "")+d.zones[i].name+("   锁" if d.zones[i].badges>g.badges else "")
			"dex":txt="%03d   %s"%[i+1,d.spirits[i].name]
		if i==c:box(25,y,148,23,GOLD)
		elif i%2:r(25,y,148,23,"f5f4dc")
		label(txt,36,y+16,10)
	if mode in ["dex","team"]:
		var team=mode=="team"
		var u=g.units[c] if team else {}
		var id=u.id if team else c
		var a=d.spirits[id]
		oval(236,97,45,42,Color(PALETTE[a.primary]).lerp(Color(PAPER),0.6))
		creature(id,236,127,4,g.db.evolved(u) if team else g.ui.evolved)
		label(g.db.title(u) if team else a.evolved if g.ui.evolved else a.name,297,68,14)
		label(g.db.types(id)+"   /   "+a.role+"型",297,87)
		label("Lv.%d → %s"%[a.evolve,a.evolved],297,105)
		if team:
			label("HP %d/%d    XP %d/%d"%[u.hp,g.db.stat(u,0),u.xp,g.db.needed(u)],297,123)
			r(194,135,85,5,"d5d1c0")
			r(194,135,85*u.hp/g.db.stat(u,0),5,"45a881")
			label("装备 "+(d.items[u.gear].name if u.gear>=0 else "无")+"   No."+str(u.uid),297,140)
		else:
			var zones=[]
			for link in d.encounters:
				if link.species==id:zones.append(d.zones[link.zone].name+"·"+tier(link.weight))
			for link in d.caves:
				if link.species==id:zones.append("回声洞上层" if link.room==4 else "回声洞深层")
			for link in d.ocean:
				if link.species==id:zones.append(g.port.NAMES[link.room])
			label("分布 "+"  ".join(zones),297,123)
			label("种族值   /   可学 %d 招"%g.db.pools[id].size(),297,140)
		for i in 6:
			var v=g.db.stat(u,i) if team else a[["hp","atk","defense","magic","resist","speed"][i]]
			var x=194+(i%3)*87
			var y=160+floori(i/3.0)*23
			label(["体力","物攻","物防","特攻","特防","速度"][i]+"   "+str(v),x,y)
			r(x,y+4,73,4,"d5d1c0")
			r(x,y+4,mini(73,roundi(v*0.78)),4,"469b86")
		var names=[]
		if team:
			for mid in u.moves:names.append(d.skills[mid].name)
		else:
			for row in g.db.pools[id].slice(0,4):names.append(d.skills[row.move].name)
		if team:actions("设为首发","配置技能")
		else:label("  ".join(names),321,212,9,INK,true)
	elif mode=="skills":
		var u=g.units[g.member]
		var m=d.skills[g.db.known(u)[c]]
		label(g.db.title(u)+"   /   已学习 "+str(n)+" 招",192,63,12)
		for i in 4:
			var x=192+131*(i%2)
			var y=76+floori(i/2.0)*32
			box(x,y,128,30,GOLD if i==g.slot else "dae7db")
			label(str(i+1)+"    "+d.skills[u.moves[i]].name,x+12,y+20,10)
		label(m.name+"   优先级 +"+str(m.priority),193,162,12)
		label(g.db.description(m),193,184,10)
		label("零消耗技能回能 1 点，至少保留一招免费攻击。",193,209,9)
	elif mode=="travel":
		var z=d.zones[c]
		label(z.name+"  /  "+z.element,192,65,14)
		label("遇敌 %d%%  ·  Lv.%d–%d  ·  需要 %d 枚徽章"%[g.World.rate(g,c),g.db.areas[c].map(func(link):return link.low).min(),g.db.areas[c].map(func(link):return link.high).max(),z.badges],192,86,9)
		for j in g.db.areas[c].size():
			var a=g.db.areas[c][j]
			label("%s  %s %d%%"%[d.spirits[a.species].name,tier(a.weight),a.weight],190+j%2*134,111+floori(j/2.0)*22,9,"a54042" if tier(a.weight) in ["稀有","珍稀"] else INK)
	elif mode in ["shop","bag"]:
		var a=d.items[c]
		if mode=="bag":
			actions("使用 / 装备","卸下装备")
		for i in (3 if mode=="shop" else 0):
			box(190+i*86,194,82,26,"a9ded0")
			label(["买入","出售","使用"][i],231+i*86,211,10,INK,true)
		label(a.name,193,72,15)
		label(("买入 %d     卖出 %d"%[a.price,a.sell]) if mode=="shop" else "持有 %d 件    ·    %s"%[g.bag[c],a.effect],193,98,11)
		box(377,53,65,30,"aedcca")
		label(a.effect,409,73,10,INK,true)
		label(["回复 %d 体力"%a.value,"战斗中按 C 解除异常","体力 ≤%d%% 可收服"%a.value,"体力 ≤%d%% 可收服"%a.value,"物攻 +%d"%a.value,"特攻 +%d"%a.value,"双防 +%d"%a.value,"速度 +%d"%a.value,"咬钩窗口延长 %d 毫秒，钓鱼时按 B"%a.value,"恢复出战队伍各 %d 体力"%a.value][c],193,124)
		label("首发  /  "+g.db.title(g.lead()),193,162,11)
		label("装备  /  "+(d.items[g.lead().gear].name if g.lead().gear>=0 else "无"),193,187)
	else:
		var q=d.quests[c]
		label(q.npc,193,71,14)
		label(q.ending if q.id in g.claimed else q.intro,193,92,9)
		label(q.text,193,113,10)
		label(q.condition+"    %d / %d"%[g.Progress.goal(g,q),q.goal],193,144,12)
		label("报酬    金币 %d   %s ×%d"%[q.coins,d.items[q.item].name,q.amount],193,173,10)
	label(g.note if g.note else helps[mode],24,245,10)
	label("Esc 返回",409,245,9)








func marker(x,y,s,c=GOLD):
	y+=roundi(sin(g.t*3)*1.5)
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
				var h=roundi(9+sin(g.t*6+i)*5)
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
				var angle=g.t*(1.3 if lit else 0.23)+i*PI/2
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
			for i in 9:star(x+cos(g.t+i*TAU/9)*15,y-20+sin(g.t+i*TAU/9)*7,c)
			oval(x,y-27,6,7,"9068da")
			star(x,y-29,PAPER)
	marker(x,y-46 if z!=7 else y-59,"♪" if lit else "!",c)
func field():
	var z=g.zone
	var data=g.story.fields[z-2]
	var a=Color(data.colors[0])
	var b=Color(data.colors[1])
	var d=Color(data.colors[2])
	var hi=Color(data.colors[3])
	r(0,0,480,272,a)
	var objects=[]
	for j in 17:
		for i in 30:
			var code=data.grid[j][i]
			var x=i*16
			var y=j*16
			var seed_value=(i*47+j*23+i*j*17)%97
			match code:
				"#":
					r(x,y,16,16,d)
					if z in [2,7,9,12]:
						if (i+j)%2==0:
							if z in [9,12]:grove(x+8,y+28)
							else:tree(x+8,y+28)
					else:
						r(x+1,y+1,14,12,d.lightened(0.18))
						r(x+2,y+1,12,3,hi.darkened(0.16))
						r(x+4,y+5,4,2,d.lightened(0.26))
				"~":
					r(x,y,16,16,b)
					if g.story.tile(z,Vector2i(i,j-1))!="~":
						r(x,y,16,4,d)
						r(x,y+4,16,2,hi)
					r(x+3+sin(g.t+seed_value)*3,y+7+seed_value%7,8,1,b.lightened(0.33))
					if seed_value%9==0:star(x+9,y+9,hi)
					if g.story.tile(z,Vector2i(i,j+1)) not in ["~","="]:
						r(x,y+14,16,2,hi)
					if g.story.tile(z,Vector2i(i-1,j)) not in ["~","="]:r(x,y,2,16,hi)
					if g.story.tile(z,Vector2i(i+1,j)) not in ["~","="]:r(x+14,y,2,16,hi)
					if z in [4,9,13] and seed_value%5==1:
						oval(x+8,y+9,7,3,"277468")
						star(x+9,y+6,"ff9ebe")
				"=":
					r(x,y,16,16,"633f3b")
					for l in 4:r(x+1,y+l*4,14,3,"dda060")
				"g":
					r(x,y,16,16,a.darkened(0.18))
					for n in 4:
						var xx=x+(n%2)*8
						var yy=y+(n/2)*8
						r(xx+1,yy+4,7,4,d)
						r(xx,yy+2,2,4,d)
						r(xx+6,yy+1,2,5,d)
						r(xx+2,yy+4,4,3,a.lightened(0.17))
						r(xx+3,yy+1,2,5,hi)
						r(xx+3+roundi(sin(g.t*2+i)),yy,2,2,hi)
				".":
					r(x+seed_value%11,y+seed_value%13,4,2,a.darkened(0.13))
					r(x+4,y+6,3,2,a.lightened(0.16))
					if seed_value%6==0:star(x+8,y+6,hi)
					if seed_value%5==1:
						match z:
							2:
								for k in 3:
									var bx=x+2+k*5
									r(bx,y-9+k*3,4,24-k*3,"34623d")
									r(bx+1,y-9+k*3,2,22-k*3,"b2de64")
									r(bx,y+6,4,2,d)
									r(bx-3,y+2-k,3,2,"3e9754")
							3,5,6,8,10:
								oval(x+8,y+10,8,4,d)
								oval(x+8,y+8,6,4,d.lightened(0.32))
								r(x+5,y+4,6,2,hi)
							9,12:
								r(x+6,y+6,3,8,PAPER)
								oval(x+7,y+6,6,4,hi)
								r(x+4,y+3,3,2,PAPER)
							_:
								star(x+4,y+6,"fff6db")
								star(x+11,y+9,"ffc36a")
				_:
					var road=a.lerp(Color("f4cf90"),0.67)
					r(x,y,16,16,road)
					r(x+seed_value%11,y+seed_value%13,4,2,road.darkened(0.12))
					if code!="p":objects.append([code,x+8,y+12])
			if code=="=" and (i+j)%2==0:
				r(x,y+1,3,14,"75493c")
				r(x,y+2,3,2,"ffe395")
				r(x+12,y+11,2,2,"795644")
			if code=="#" and seed_value%3==1:
				var tint=g.guide.data.colors[z]
				if z in [2,7,9,12]:
					r(x+4,y+6,5,2,tint)
					r(x+6,y+5,2,4,tint)
					r(x+6,y+6,1,1,PAPER)
				else:
					r(x+4,y+7,2,4,tint)
					r(x+6,y+5,2,3,tint)
					r(x+8,y+5,3,1,PAPER)
	roads(z)
	for item in objects:
		var x=item[1]
		var y=item[2]
		match item[0]:
			"L":landmark(x,y,z,z in g.story.bells)
			"N":
				person(x,y,true)
				marker(x,y-27,"?",PAPER)
			"H":
				lamp(x-13,y)
				box(x-10,y-17,22,18,PAPER)
				r(x-6,y-10,14,4,"dd4a4d")
				r(x-1,y-15,4,14,"dd4a4d")
			"B":
				box(x-10,y-12,21,14,"825040" if z in g.story.chests else "e48c41")
				if z not in g.story.chests:
					r(x-8,y-8,17,2,GOLD)
					r(x-1,y-9,4,6,GOLD)
					star(x+7,y-16,PAPER)
	for i in 18:
		r(fmod(i*71+g.t*8,480),43+i*31%186+sin(i+g.t)*4,2,2,hi)
func narrative():
	hud()
	r(0,0,480,270,"17264566")
	if g.mode=="dialog":
		box(18,153,444,104)
		box(28,143,280,25,GOLD)
		label(g.story.heading,39,160,10)
		var txt=g.story.lines[g.story.page]
		label(txt.left(37),36,192,10)
		label(txt.substr(37),36,211,10)
		label("%d / %d      空格继续    Esc 返回"%[g.story.page+1,g.story.lines.size()],325,241,9,INK,true)
	else:
		box(60,47,360,175)
		label(g.story.fields[g.zone-2].land+"    /    遗迹调音",240,74,14,INK,true)
		for i in 3:
			var x=99+i*96
			box(x,95,89,49,GOLD if i==g.choice else "bcdfdc")
			label(g.story.NOTES[i],x+44,127,16,INK,true)
			label(g.story.NOTES[int(g.story.answer[i])] if i<g.story.answer.length() else "—",x+44,169,11,INK,true)
		label(g.note,240,201,9,INK,true)
var focus_zone=0
func landscape():
	g.ui.signs=[]
	var w=g.realm
	var feet=Vector2(g.pos)*16+Vector2(8,15)
	if g.moving:feet-=Vector2(g.face)*roundf(16*maxf(0,g.delay)*1000/g.db.d.exploration[0].step_ms)
	g.ui.camera=Vector2.ZERO
	if not w.room:g.ui.camera=Vector2(240,145)-feet
	elif w.room>=11:g.ui.camera.y=clampf(155-feet.y,-40,94)
	elif w.room in range(3,9):g.ui.camera.y=clampf(143-feet.y,-34,34)
	if w.room>=11:sea_map(feet,w.room);return
	if w.room in [9,10]:
		harbor_interior(feet)
		return
	if w.room>=3:
		district(feet)
		return
	if w.room:
		indoors()
		person(feet.x,feet.y)
		return
	var anchor=Vector2(240,145)
	var cam=anchor-feet
	var home=g.zone
	focus_zone=home
	r(0,0,480,270,"317ea2")
	for i in 130:
		r(fposmod(i*89+cam.x+g.t*6,480),posmod(i*53+int(cam.y),272),9,2,"60b9c7")
	for j in range(-1,2):
		for i in range(-1,2):
			var id=w.region(w.coords[home]+Vector2i(i,j))
			if id<0:continue
			offset=cam+Vector2(i*480,j*272)
			if abs(offset.x)>=480 or abs(offset.y)>=272:continue
			g.zone=id
			if id>=2:field()
			elif id==1:lake()
			else:
				world()
				for a in [[104,"杂货铺"],[232,"会馆"]]:
					box(a[0]-19,65,38,14)
					label(a[1],a[0],75,8,INK,true)
				if g.story.finished:
					for k in 11:star(30+k*41,47+sin(g.t+k)*9,GOLD)
			if id<2:roads(id)
	g.zone=home
	offset=Vector2.ZERO
	person(anchor.x,anchor.y)
	climate(w.weather(home))
	if w.night() and home==0:
		for x in [146,189,104,232]:
			var at=cam+Vector2(x,55 if x in [146,189] else 105)
			for size in [24,16,9]:oval(at.x,at.y,size,size,"ffca4b24")
			star(at.x,at.y,"fff1a5")

func roads(id):
	var w=g.realm
	var path=w.routes[id]
	var sand=Color("efcf89") if id<2 else Color(g.story.fields[id-2].colors[0]).lerp(Color("f4cf90"),0.76)
	for p in path:
		var x=p.x*16
		var y=p.y*16
		if (id==0 and p.x in [19,20,21]) or (id>=2 and g.story.tile(id,p) in ["~","="]):
			r(x,y,16,16,"74423c")
			for k in 4:
				r(x+1,y+4*k,14,3,"ca8147")
				r(x+1,y+4*k,14,1,"f4bb6b")
		else:
			r(x,y,16,16,sand)
			for d in w.DIRS:
				if path.has(p+d) or not Rect2i(0,0,30,17).has_point(p+d):continue
				r(x+maxi(0,d.x)*14,y+maxi(0,d.y)*14,2 if d.x else 16,2 if d.y else 16,sand.darkened(0.2))
			r(x+2+(p.x*3+p.y*7)%9,y+4,4,2,sand.darkened(0.09))
			r(x+9,y+11,3,2,sand.lightened(0.15))
	for a in [[0,204,24,"↑"],[1,206,251,"↓"],[2,32,149,"←"],[3,448,149,"→"]]:
		if not g.ui.markers or Vector2(g.pos*16).distance_to(Vector2(a[1],a[2]))>80:continue
		if id!=focus_zone or offset.y+a[2]<56 or offset.y+a[2]>238:continue
		var to=w.neighbor(id,w.DIRS[a[0]])
		if to<0:continue
		g.ui.signs.append([Rect2(offset+Vector2(a[1]-28,a[2]-11),Vector2(56,18)),[Vector2i(10,-1),Vector2i(10,17),Vector2i(-1,10),Vector2i(30,10)][a[0]]])
		var info=g.db.d.zones[to]
		var lock=info.badges>g.badges
		r(a[1]-2,a[2],5,12,"754434")
		box(a[1]-28,a[2]-11,56,16,"ffab85" if lock else PAPER)
		label(a[3]+info.name+("·%d"%info.badges if lock else ""),a[1],a[2],8,INK,true)
	if id==0:
		dock_entry()
		for i in 4:
			var pt=g.port.feet(i)
			var xx=pt.x
			var yy=pt.y
			person(xx,yy,true,g.port.SHIRTS[i])
			if i==0 and (w.delivered==2 or (w.delivered==0 and not w.night())):marker(xx,yy-26,"!")
	if id in w.trainers:
		var f=w.trainers[id]*16+Vector2i(8,15)
		person(f.x,f.y,true,"b73a48")
		marker(f.x,f.y-27,"胜" if id in w.defeated else "战","93e7af" if id in w.defeated else "ff9968")

func climate(kind):
	var hour=g.realm.minutes/60.0
	var darkness=clampf(minf(hour-17,4.0)/3,0,1) if hour>12 else clampf((7-hour)/2,0,1)
	if hour>=16 and hour<20:r(0,0,480,270,Color(1,0.47,0.15,0.24*sin((hour-16)*PI/4)))
	r(0,0,480,270,Color(0.07,0.1,0.32,darkness*0.56))
	if kind=="雨":r(0,0,480,270,"25406a36")
	if kind=="雾":r(0,0,480,270,"d4f3ec44")
	for i in 85:
		var x=i*113
		var y=i*i*7+i*37
		match kind:
			"雨":
				for j in 3:r(fposmod(x-g.t*55,480)-j,fposmod(y+g.t*226,270)+j*3,1,3,"e0fbff98")
			"风":
				if i<23:r(fposmod(x+g.t*83,480),posmod(y,270)+sin(i+g.t*4)*7,5,2,"fcf29bb0")
			"雪":r(fposmod(x+sin(i+g.t)*10,480),fposmod(y+g.t*(17+i%20),270),2,2,PAPER)
			"雾":
				if i<20:oval(fposmod(x+g.t*9,640)-80,posmod(y,270),78,9,"ffffff13")
			_:
				if darkness>0.6 and i<26:r(posmod(x,480),posmod(y,270)+sin(g.t+i)*4,2,2,GOLD)

func indoors():
	var shop=g.realm.room==1
	var hue="b84640" if shop else "286987"
	r(0,0,480,270,"17253b")
	box(86,39,308,193,"714541")
	r(92,44,296,178,"f1c78b")
	for i in 18:
		for j in 8:
			var x=96+i*16
			var y=96+j*16
			r(x,y,16,16,"a46447")
			r(x+1,y,15,15,"d49059" if (i+j)%2 else "e29f63")
			r(x+3,y+3,9,1,"f6bb76")
			r(x+7,y+10,7,1,"bd784f")
	for x in [94,151,325,380]:r(x,45,6,51,"8f5141")
	for x in [106,337]:
		box(x,53,34,31,"385278" if g.realm.night() else "8ce1e7")
		r(x+16,54,3,29,PAPER)
		r(x+2,66,30,3,PAPER)
		r(x-2,82,38,5,"7a443d")
	for x in [161,275]:
		box(x,50,45,44,"77433b")
		for j in 3:
			for i in 5:
				var u=x+4+i*8
				var v=55+j*13
				r(u,v,6,8,[GOLD,"71c589","ed7171","81b5ee"][(i+j)%4])
				r(u+1,v-2,4,3,PAPER)
			r(x+1,63+j*13,43,2,"dc8f52")
	box(208,49,65,20,hue)
	label("潮声杂货铺" if shop else "风铃会馆",240,63,10,PAPER,true)
	person(240,100,true,hue)
	box(160,96,160,32,"8a4a3b")
	r(162,98,156,12,"ffcd83")
	for i in 9:r(166+i*17,113,14,10,"c27746")
	for x in [172,189,283,300]:
		oval(x,103,6,3,"9e583c")
		if shop:
			oval(x,98,5,5,"d74943")
			r(x,91,5,3,"499055")
		else:r(x-5,95,11,8,PAPER)
	box(176,160,48,32,"783f37")
	r(178,162,44,21,"e19d66")
	r(182,165,16,12,PAPER)
	for j in 3:r(184,167+3*j,11,1,"89615a")
	flowers(210,177)
	box(226,131,44,94,hue)
	for x in [230,264]:r(x,134,2,86,GOLD)
	for y in [141,192]:star(248,y,GOLD)
	person(136,159,true,"4e9079")
	person(344,175,true,"c56749")
	label("↓ 出口",248,220,9,PAPER,true)

func atlas():
	var w=g.realm
	var nav=g.guide
	var a=nav.next(g,nav.tracked)
	r(0,0,480,270,"214c64")
	for i in 120:r(i*79%480,i*67%270,8,1,"33617a")
	var trail=[g.zone]
	if a.size():
		for edge in nav.chain(g,g.zone,a[0]):trail.append(edge[0])
	for id in w.coords.size():
		var p=nav.cell(g,id).get_center()
		for d in [Vector2i.RIGHT,Vector2i.DOWN]:
			var other=w.neighbor(id,d)
			if other<0:continue
			var q=nav.cell(g,other).get_center()
			var active=id in trail and other in trail and abs(trail.find(id)-trail.find(other))==1
			r(p.x-2,p.y-2,q.x-p.x+4,q.y-p.y+4,GOLD if active else "79acae")
	for id in w.coords.size():
		var bounds=nav.cell(g,id)
		var p=bounds.position
		var size=bounds.size
		var mid=bounds.get_center()
		var z=g.db.d.zones[id]
		var lock=z.badges>g.badges
		if id in trail:r(p.x-2,p.y-2,size.x+4,size.y+4,GOLD)
		box(p.x,p.y,size.x,size.y,GOLD if id==g.zone else "42617a" if lock else PAPER)
		r(p.x+4,p.y+4,4,size.y-8,nav.data.colors[id])
		label(("◆" if id==g.zone else "")+z.name,mid.x+3,mid.y-3,11 if nav.zoom==100 else 13,PAPER if lock else INK,true)
		label("需 %d 徽章"%z.badges if lock else w.weather(id)+(" · 已胜" if id in w.defeated else " · "+z.element),mid.x+3,mid.y+11,9,PAPER if lock else INK,true)
		if size.y>=60:
			label("胜印已取得" if id in w.defeated else "训练师待战" if id in w.trainers else "湖心码头",mid.x+3,mid.y+24,8,PAPER if lock else INK,true)
	r(0,0,480,42,INK)
	label("群岛航图",15,26,14,PAPER)
	label("第%d日  %s    %d%%"%[w.day,w.clock_text(),nav.zoom],104,25,10,GOLD)
	for b in [[250,78,"全景"],[332,46,"－"],[382,44,"＋"],[430,46,"返回"]]:
		box(b[0],7,b[1],27,"aeddd3")
		label(b[2],b[0]+b[1]/2,25,11,INK,true)
	r(0,197,480,73,INK)
	for i in 4:
		var id=[-3,-11,-12,-13][i]
		box(11+i*116,202,110,22,GOLD if id==nav.node(g) else "93d6dc")
		label(nav.place(g,id),66+i*116,217,10,INK,true)
	label("◆ "+nav.summary(g,nav.tracked),16,242,10,GOLD)
	label("点击地区出发    滚轮缩放    拖动海面平移    G 返回",16,260,9,PAPER)

func glow(x,y,col):
	for k in [18,12,7]:
		oval(x,y,k,k,Color(Color(col),0.13))
	star(x,y,col)

func skiff(x,y):
	y+=roundi(sin(g.t*2+x)*2)
	oval(x,y+5,24,4,"225988")
	for i in 5:r(x-22+i,y+i*2,44-2*i,2,["ffcd85","8f4a3e","ce6550","8d4240","513448"][i])
	r(x-3,y-37,3,38,"633647")
	for i in 12:
		r(x+1,y-30+i*2,i+3,2,"fff5d4" if i<9 else "ff875e")
		r(x-6-i,y-27+i*2,i+2,2,"ffe4a9")
	r(x-1,y-37,10,4,"ef5340")
	for i in 4:r(x-22+i*11,y+11+i%2*3,6,1,"80fff0")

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

func rocky(x,y,n,deep):
	var base=Color("483b69" if deep else "344b65").lightened((n%4)*0.038)
	r(x,y,16,16,"1b1d3b")
	r(x+1,y+1,14,11,base.darkened(0.3))
	r(x+2,y,12,8,base)
	r(x+1,y+2,14,4,base)
	r(x+3,y+1,9,2,base.lightened(0.21))
	r(x+2,y+8,4,4,base.darkened(0.12))
	r(x+8,y+9,6,5,base.darkened(0.35))
	if n%15==1:
		var color="de95ff" if deep else "74ebff"
		for i in 3:
			var h=5+(n+i*3)%7
			r(x+2+i*4,y+12-h,3,h,color)
			r(x+3+i*4,y+10-h,1,h,PAPER)
		if n%2:glow(x+7,y+6,color)

func district(feet):
	var id=g.realm.room
	var cave=id in [4,5,8]
	var grid=g.port.maps[str(id)]
	var lift=clampf(143-feet.y,-34,34)
	offset=Vector2(0,lift)
	r(0,-40,480,355,"161b34" if cave else "23556b")
	for j in range(-2,20):
		for i in 30:
			var x=i*16
			var y=j*16
			var c=grid[clampi(j,0,16)][i]
			var n=posmod(i*83+j*41+i*j*9,113)
			if c=="~":
				r(x,y,16,16,Color("256ba3").lerp(Color("33c5c5"),0.45+sin(j*0.92)*0.23))
				r(x+n%6,y+4+n%7,6+sin(n+g.t*2)*3,1,"92eddf")
				if j>0 and j<17 and grid[j-1][i]!="~":
					r(x,y,16,4,"7be5d3")
					r(x,y,16,2,"e6f6cd")
				if id==3 and n%13==1:
					var yy=y+7+roundi(sin(g.t*2+n))
					r(x+5,yy,6,6,"f16b51")
					r(x+5,yy+2,6,2,PAPER)
					r(x+3,yy+7,10,1,"b4fcff")
				if n%11==0:star(x+7,y+8+sin(g.t+n)*2,"a1f4eb")
			elif c=="#":
				if cave:rocky(x,y,n,id!=4)
				else:
					r(x,y,16,16,"30705a")
					if (i+j)%2==0:tree(x+7,y+21)
			elif c=="=":
				r(x,y,16,16,"824544")
				for k in 3:
					r(x+1,y+k*5,15,4,"d18d57")
					r(x+1,y+k*5,15,1,"ffc478")
					r(x+3,y+k*5+1,1,1,INK)
			elif cave:
				r(x,y,16,16,"9b769a" if id!=4 else "8397a2")
				r(x,y,16,2,"534967" if grid[j-1][i]=="#" else "ffffff10")
				r(x+3+n%7,y+3,4,2,"38325344")
				r(x+4,y+10,3,2,"eee3c966")
			else:
				var soil=Color("f4d493" if id==7 or c in ["p","X","C","A","B"] else "7ec671" if id==6 else "add776")
				r(x,y,16,16,soil)
				r(x+n%9,y+5,5,2,soil.darkened(0.09))
				r(x+3,y+11,n%5+3,2,soil.lightened(0.25))
				if c=="f":
					for k in 5:
						var u=x+2+(n+k*11)%13
						var v=y+3+(n*k+k*3)%11
						r(u,v,2,4,"28865d")
						star(u,v,["f4669c","ffd67a","ebaeff","fffbe9"][(n+k*k)%4])
				elif c=="." and n%6==1 and id!=7:flowers(x,y+6)
				if id==7 and n%4==1:star(x+8,y+7,"ed956a")
	if id==6:
		for i in 19:
			var x=153+i*47%175
			var y=77+i*33%110
			if x>200 and x<276:continue
			oval(x,y,7,4,"248975")
			oval(x,y-2,6,3,"5ac777")
			if i%3==0:star(x,y-4,"ffd1df")
		for x in [209,264]:
			r(x,53,7,44,"804737")
			r(x+2,55,3,41,"d7814b")
			r(x-2,76,11,3,GOLD)
			lamp(x+3,86)
		for i in 5:
			r(193+i*3,46+i*3,95-i*6,4,"954645" if i%2 else "dc6654")
		for i in 11:star(199+i*8,52+i%2*4,"ffeeaa")
	if id==7:
		skiff(92,154)
		for i in 8:
			oval(312+sin(i)*14,42+i*4,6,4,"37576b")
			oval(312+sin(i)*14,40+i*4,5,2,"75a7a1")
		for j in 3:
			for i in 12:
				r(66+i*6,62+sin(g.t+i*0.4)*3+j*7,4,1,"effffd")
	if id==8:
		for x in [136,346]:
			for y in [87,135,183]:
				r(x-7,y-18,30,33,"503b65")
				r(x-4,y-17,24,26,"916684")
				r(x-1,y-16,4,25,"bb89a0")
				r(x-9,y-22,34,7,GOLD)
				lamp(x+9,y+8)
		for i in 7:
			var x=183+i*16
			r(x,48,1,15,"efb34e")
			oval(x,63,5,6,"f4bd63")
			r(x-6,66,13,3,"b56039")
			star(x,70,PAPER)
	if id==3:
		pier_sign(280,200,"出海")
		house(64,48,false)
		house(272,48,true)
		for a in [[104,"修灯铺"],[312,"航海馆"]]:
			box(a[0]-19,65,38,14)
			label(a[1],a[0],75,8,INK,true)
		r(145,80,46,32,"663c49")
		for i in 8:
			r(144+i*6,78,6,15,"fff2c8" if i%2 else "db5851")
			r(144+i*6,91,6,4,"ffcd83" if i%2 else "b04647")
			oval(148+i*5,103,3,3,"ef6b4b" if i%3 else "c4dc54")
		r(145,106,46,4,"eea563")
		for i in [28,90,181,290,371,444]:lamp(i,191)
		skiff(98,226)
		skiff(330,232)
		oval(408,76,20,16,"485466")
		oval(408,78,13,13,"18223c")
		r(395,77,27,6,"18223c")
		pier_sign(448,90,"回声洞")
		for i in 7:
			var xx=384+i*7
			r(xx,51+abs(i-3)*3,7,7,"667285")
			r(xx,51+abs(i-3)*3,7,2,"a7b198")
		for xx in [392,424]:r(xx,68,3,16,"935b3f")
		r(390,65,39,5,"ab6940")
		r(390,65,39,1,"efb46b")
		for x in [42,76,116,310,353,427,452]:
			r(x,177,6,17,"814c3d")
			r(x+1,177,4,15,"eca861")
		for x in [43,312,429]:
			r(x,181,73 if x==43 else 41 if x==312 else 24,3,"8d5739")
			r(x,181,73 if x==43 else 41 if x==312 else 24,1,"ffcf82")
		for i in range(4,8):
			var f=g.port.feet(i)
			person(f.x,f.y,true,g.port.SHIRTS[i])
	for j in 17:
		for i in 30:
			var x=i*16+8
			var y=j*16+12
			var c=grid[j][i]
			match c:
				"X","D":
					if id==3:
						for dx in [-14,14]:
							r(x+dx,y-8,5,25,"824343")
							r(x+dx+1,y-7,2,23,"ffb260")
						r(x-19,y-5,43,4,"7a3c35")
						pier_sign(x,y+21,"回村")
					else:
						for k in 4:r(x-7,y-12+k*4,14,3,"e9daae" if k%2 else INK)
						marker(x,y-10,"下" if c=="D" else "返",PAPER)
				"L":
					for k in 6:r(x-9+k,y-k*5,18-2*k,5,PAPER if k%2 else "e55542")
					box(x-8,y-39,16,14,GOLD if g.port.has(16) else INK)
					r(x-11,y-40,22,3,"89424d")
					if g.port.has(16):glow(x,y-32,GOLD)
				"1","2","3":
					var lit=g.port.has(1<<(int(c)-1))
					r(x-5,y-7,10,9,INK)
					r(x-7,y-8,14,3,"f0bf75")
					glow(x,y-12,"77ffff" if lit else "ffc160")
					marker(x,y-15,"亮" if lit else c,"72ebdd" if lit else GOLD)
				"H","K","b":
					var claimed=g.port.has(8 if c=="K" else 256 if c=="b" else 1<<(id-1))
					box(x-8,y-11,16,13,"805351" if claimed or id==3 else "bf603b")
					r(x-6,y-6,12,2,GOLD)
					if id!=3 and not claimed:glow(x,y-12,GOLD)
				"O","P":
					if not (g.port.survey & (64 if c=="O" else 128)):
						for k in 3:
							var h=7+6*(k%2)
							r(x-6+k*5,y-h,4,h,"ffcc64" if c=="O" else "69ddff")
							r(x-5+k*5,y-h-2,2,5,PAPER)
						glow(x,y-15,GOLD)
					else:r(x-5,y-3,10,3,INK)
				"U","W":
					r(x-6,y-3,12,4,INK)
					for k in 5:r(x-2,y-22+k*4,5,4,PAPER if k%2 else "e14643")
					r(x,y-22,11,7,"78e9b4" if g.port.survey&(256 if c=="U" else 512) else "ee5238")
				"Y":
					box(x-8,y-15,17,17,"986047")
					for k in 3:r(x-5+k*5,y-13,2,12,INK)
					marker(x,y-17,"升",GOLD if g.port.survey&2 else PAPER)
				"r","a":
					box(x-6,y-13,13,14,"dad2ae")
					for k in 3:r(x-3,y-10+k*3,7,1,INK)
				"V","T","F":
					if c=="F":flowers(x-9,y-8)
					if c=="T":oval(x,y-5,6,4,"99deff")
					if int(g.t*3)%4<2:star(x,y-9,"f6acff" if c=="V" else PAPER)
	person(feet.x,feet.y)
	offset=Vector2.ZERO
	if not cave:climate(g.realm.weather(0))
	if id==6:
		for i in 38:star(23+i*53%430,60+i*47%155+sin(g.t+i)*6,"fff787")
	if g.realm.night() and id==3:
		for x in [28,90,181,290,371,444]:glow(x,173+lift,"ffdf87")
		for x in [81,125,289,333]:
			r(x-5,89+lift,10,10,"ffd887")
			r(x-1,89+lift,2,10,"b47049")
			r(x-5,93+lift,10,2,"b47049")
			oval(x,94+lift,13,13,"ffcd6b30")
	if id==3 and g.port.has(16):
		glow(232,220+lift,GOLD)
		for i in 48:r(238+i*5,219+lift+sin(g.t)*i,5,2+i*0.26,"fffba833")

func harbor_interior(feet):
	var forge=g.realm.room==9
	var trim="b94c35" if forge else "23778a"
	var shade="573347" if forge else "263960"
	r(0,0,480,270,"152235")
	box(72,44,336,186,shade)
	r(78,49,324,173,"cf8454" if forge else "88b1b5")
	for j in range(6,14):
		for i in range(5,25):
			var x=i*16
			var y=j*16
			r(x,y,16,16,"7c4541" if forge else "396477")
			r(x,y,15,15,["d88e58","df995e"][(i+j)%2] if forge else ["77a4a9","7faeb1"][(i+j)%2])
			r(x+1,y+1,14,1,"ffffff40")
			r(x+3,y+11,8,1,"39345130")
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
			var h=10+roundi(7*sin(i*3+g.t*6))
			r(128+i*4,176-h,4,h,"f2693c")
			r(128+i*4,178-h/2,4,h/2,GOLD)
		glow(144,166,"ffcf65")
		for i in 6:r(124+i*7,147-posmod(int(g.t*15)+i*13,20),2,2,GOLD)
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

func grotto_battle():
	var deep=g.realm.room==5
	var color="ca99ff" if deep else "6bf5f3"
	for j in 36:r(0,j*5,480,5,Color("131631").lerp(Color("664776" if deep else "346186"),j/35.0))
	for i in 32:
		var h=22+(i*73)%59
		for j in 8:
			r(i*16+j,j*h/8,18-j*2,h/8+2,"292544")
	for i in 12:
		var x=i*43
		var y=126+i*53%23
		oval(x,y,43,28,"24213d")
		if i%3==1:
			for k in 3:
				var h=34+(i*19+k*17)%48
				r(x+k*12,y-h,11,h,"646ca5")
				r(x+k*12,y-h,5,h,color)
				r(x+2+k*12,y-h-4,6,10,color)
			glow(x+13,y-42,color)
	r(0,141,480,38,"29405e")
	for i in 58:r(i*79%480,143+i*37%36,9+sin(g.t*2+i)*5,1,"4f8ba4")
	for i in 21:star(12+i*67%460,27+i*43%102+sin(g.t+i)*4,color)

func sea_map(feet,id):
	var lift=clampf(155-feet.y,-40,94)
	offset=Vector2(0,lift)
	var grid=g.port.maps[str(id)]
	for j in range(-5,20):
		for i in 30:
			var c=grid[j][i] if j>=0 and j<17 else "~"
			var x=i*16
			var y=j*16
			var n=posmod(i*47+j*31+i*j*7,89)
			if c=="~" or (id==11 and c!="f"):
				var coast=false
				if id!=11:
					for d in g.realm.DIRS:
						if g.port.tile(id,Vector2i(i,j)+d) in [".","=","X"]:coast=true
				r(x,y,16,16,"50d4cf" if coast else Color("2265ae").lerp(Color("20adb9"),0.5+sin(j*0.75+i*0.18)*0.32))
				r(x+3,y+4+n%9,6+sin(g.t*2+n)*3,1,"9beee6")
				if coast or n%11==1:r(x+2,y+3,8,2,"c7fff0")
				if n%17==4:star(x+9,y+sin(g.t*3+n)*3,PAPER)
			else:
				r(x,y,16,16,"f5d48f" if id!=13 else "e6b0a2")
				r(x+2+n%6,y+6,5,2,"bf83584a")
				if n%5==0:star(x+6,y+8,PAPER)
				if id!=11 and c=="." and i>=9 and i<=20 and j>=6 and j<=10:
					r(x,y,16,16,"a0d771" if id==12 else "9699ce")
					if n%3==0:flowers(x,y+6)
			if c in ["=","X","A","B"]:
				for k in 4:r(x,y+k*4,16,3,"c78954")
			if c=="#":
				oval(x+8,y+11,10,6,"294268")
				oval(x+8,y+8,8,5,"7382a2")
				r(x+4,y+5,8,2,"afc9df")
			if c=="f" and n%2==0:
				if id==13 or (id==11 and i>15):rocky(x,y,n,true)
				else:
					for k in 6:r(x+6+k/2,y+10-k*4,6,3,"925443")
					for side in [-1,1]:
						for k in 5:
							r(x+6+k*side*4,y-13+k*k/2,7,6,"26725a")
							r(x+6+k*side*4,y-15+k*k/2,6,4,"78cf57")
					oval(x+8,y-8,4,4,"bb683e")
			match c:
				"A","B","X":pier_sign(x+8,y+5,"帆羽岛" if c=="A" else "雷礁岛" if c=="B" else "返航")
				"F":
					oval(x+8,y+9,17,7,"80f2ec")
					oval(x+8,y+9,15,5,"2e93b7")
					oval(x+8+sin(g.t*3)*6,y+9,5,2,INK)
					marker(x+8,y,"钓")
				"L":
					for k in 6:r(x-2+k,y+10-k*5,20-k*2,5,PAPER if k%2 else "d95c45")
					box(x,y-29,16,14,GOLD if g.sea.flags&(1<<(id-12)) else INK)
					if g.sea.flags&(1<<(id-12)):glow(x+8,y-21,GOLD)
					r(x-3,y-31,22,4,INK)
				"Q":
					r(x+6,y-6,4,19,"774447")
					box(x,y-11,17,15,"73ba91" if g.sea.flags&(4<<(id-12)) else "ef5948")
					r(x+3,y-6,11,2,PAPER)
	if id>=12:
		for a in [[120,84],[311,92],[265,172],[352,179]]:
			r(a[0],a[1],4,3,"ef9c68")
			r(a[0]+1,a[1]-1,2,2,PAPER)
		for x in [197,264]:lamp(x,212)
		for j in 7:
			r(225+j%2*9,95+j*13,6,3,"dbb178")
			r(242-j%2*7,102+j*13,5,2,"fbe9b3")
	if id==11:skiff(feet.x,feet.y-3)
	else:person(feet.x,feet.y)
	offset=Vector2.ZERO
	climate(g.realm.weather(0))

func slots_ui():
	r(0,0,480,270,"162d45")
	label("航行记录   /   手动存档",42,32,14,GOLD)
	label("↑ ↓ 选择    Esc 返回    手动档与自动档独立",43,49,9,PAPER)
	for i in g.sea.rows.size():
		var y=60+i*40
		box(40,y,400,36,GOLD if g.choice==i else PAPER)
		label("0%d     "%(i+1)+g.sea.rows[i],54,y+22,11)
	if g.sea.pending!="":
		label("确认"+g.sea.pending+"？   Esc 取消",240,201,11,GOLD,true)
		box(165,215,150,30,"f6ad83")
		label("确认  Enter",240,235,11,INK,true)
	else:
		label(g.note,240,200,10,PAPER,true)
		for i in 3:
			box(44+i*132,210,124,32,"e99783" if i==2 else "9edccd")
			label(["F5  保存","F9  读取","Del  删除"][i],106+i*132,231,11,INK,true)
func fishing_ui():
	box(66,162,348,84,INK)
	if g.mode=="cast":
		label("选择鱼饵    ·    右键取消",240,184,11,PAPER,true)
		for i in 2:
			box(77+i*166,198,158,34,GOLD if i else PAPER)
			label("B  磷虾饵 ×%d"%g.bag[g.db.d.navigation[0].bait] if i else "E  普通拟饵 · 免费",156+i*166,220,10,INK,true)
	else:
		var bite=g.t>=g.sea.until
		label("咬钩！点击或按 E 收竿" if bite else "浮标还没沉下去……",240,194,13,GOLD if bite else PAPER,true)
		r(90,211,300,9,"40627a")
		if bite:r(90,211,300*clampf(1-(g.t-g.sea.until)*1000/g.sea.window,0,1),9,GOLD)
		else:r(230+sin(g.t*6)*100,207,12,16,"ff7357")

func tier(weight):
	for row in g.db.d.rarity:
		if weight<=row.weight:return row.name
	return ""
func actions(left,right):
	for i in 2:
		box(191+i*130,195,126,25,GOLD if i==0 else "92d6cf")
		label(right if i else left,254+i*130,212,10,INK,true)
func front_page():
	sky()
	r(0,137,480,133,"288db4")
	for i in 90:r(fmod(i*57+g.t*9,480),140+i*71%130,14,2,"60cbd2")
	skiff(35,170)
	oval(119,244,150,55,"ffda90")
	oval(112,236,149,48,"82c569")
	for x in [5,224]:tree(x,199)
	for x in [14,50,100,147,191]:flowers(x,237)
	for i in 3:
		oval(47+i*70,214,26,5,"589354")
		creature(g.starters[i],47+i*70,213+roundi(sin(g.t*2+i)*2),4)
	label("星 灵 物 语",119,67,27,PAPER,true)
	label("星 灵 物 语",119,64,27,INK,true)
	box(50,79,137,24,INK)
	label("风 铃 归 湾    /    1.2",118,95,10,GOLD,true)
	for i in 4:star(45+i*53,117+sin(i+g.t)*6,GOLD)
	box(244,39,216,204,INK)
	var options=g.mode=="options"
	label("游戏设置" if options else "双帆海峡   ·   冒险手记",352,63,12,PAPER,true)
	var names=["继续游戏","新游戏","读取存档","设置"]
	if options:names=["背景音乐    "+("关" if g.realm.muted else "开"),"音效    "+("开" if g.ui.effects else "关"),"近处路牌    "+("开" if g.ui.markers else "关"),"返回"]
	for i in 4:
		box(256,76+i*35,192,30,GOLD if i==g.choice else "cce7d6")
		if i==g.choice:label("▶",269,96+i*35,10)
		label(names[i],352,96+i*35,12,"7e938e" if i==0 and not options and g.units.is_empty() else INK,true)
	label("T  保存并回到标题" if options and g.ui.origin=="map" else g.note if g.note else "鼠标选择  /  ↑ ↓  Enter",352,231,9,PAPER,true)

func tracker():
	var nav=g.guide
	r(0,0,480,270,"132b41")
	label("旅途手记",24,24,14,PAPER)
	label("点击追踪并出发    /    右键返回",301,23,10,GOLD)
	for i in 3+nav.stages.size():
		var y=36+i*20
		var a=nav.next(g,i)
		box(24,y,432,20,GOLD if i==g.choice else "9ecbc0" if a.is_empty() else PAPER)
		label(("◆ " if i==nav.tracked else "   ")+nav.title(g,i),32,y+14,10,INK)
		label(nav.summary(g,i),175,y+14,9,INK)
		var status="前往" if i<3 else "%d / 3"%nav.stages[i-3]
		if a.is_empty():status="已领取"
		elif a[0]>=0 and g.db.d.zones[a[0]].badges>g.badges:status="需%d徽章"%g.db.d.zones[a[0]].badges
		label(status,416,y+14,9,INK,true)
	box(24,222,432,39,"255269")
	var done=nav.next(g,g.choice).is_empty()
	label(("已到账" if done else "终章奖励" if not g.choice else "委托奖励")+"    "+nav.loot(g,g.choice),37,239,11,GOLD)
	label("已完成，奖励已存入背包" if done else "途中遇敌或对话后自动续走    ·    右键停止",37,253,9,PAPER)

func radar():
	var z=g.guide.node(g)
	r(378,46,94,55,INK)
	for y in 17:
		for x in 30:
			var p=Vector2i(x,y)
			var c=g.port.tile(-z,p) if z<=-3 else g.story.tile(z,p) if z>=2 else ""
			var col="86bf98"
			if z>=0 and g.realm.routes[z].has(p):col="ead5a4"
			elif c=="~" or (z==0 and x in [19,20,21] and y!=9) or (z==1 and x>=12 and y<=8 and g.blocked(p)):col="4281b2"
			elif c in ["X","D","C","A","B"] or (z==0 and p==g.port.ENTRY):col="86f8ff"
			elif c in ["N","S","Q","L","K"] or (z>=0 and g.realm.resident(g,z,p)):col="ff8775"
			elif g.blocked(p):col="365464"
			elif g.grass(p):col="3f9362"
			elif c in ["p","="]:col="ead5a4"
			r(380+x*3,48+y*3,3,3,col)
	var cursor=g.pos
	for d in g.ui.route:
		cursor+=d
		r(381+cursor.x*3,49+cursor.y*3,2,2,"ffe791")
	var a=g.guide.next(g,g.guide.tracked)
	if g.ui.busy or (a.size() and a[0]==z):
		var goal=g.ui.target if g.ui.busy else g.guide.point(g,z,a[1])
		if sin(g.t*5)>0:r(378+goal.x*3,46+goal.y*3,7,7,PAPER)
		r(379+goal.x*3,47+goal.y*3,5,5,GOLD)
	r(379+g.pos.x*3,47+g.pos.y*3,5,5,INK)
	r(380+g.pos.x*3,48+g.pos.y*3,3,3,PAPER)
