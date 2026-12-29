extends "res://view/painter.gd"
# The chart uses the actual shorelines, trails and tree lines of the fields.
# The extra coast mask on mainland tiles only separates overlapping borders.
var atlas={}
var nav:
	get:return g.guide
var time:
	get:return view.animation_time
const DEEP="13304b"
const TINT="305b73"
const SKY="b5efe2"
const PORTS=[-3,-11,-12,-13]

func mapart(id):
	if id in atlas:return atlas[id]
	var island=id>=g.db.mail.origin
	var grid=g.realm.ground_map[id]
	var mountain=id>=g.db.rail.origin and id<g.db.river.origin
	var north=id>=g.db.tour.origin and id<g.db.monsoon.origin
	var desert=id>=g.db.sand.origin and id<g.db.tour.origin
	var biome=g.db.d.biomes[id]
	var ground=Color(biome.ground).lerp(Color("eade84"),0.18)
	var shade=Color(biome.shade).lerp(ground,0.3)
	var leaf=Color(biome.leaf)
	var path=Color("ffeaac")
	var rock=Color(biome.stone)
	var sand=rock.lightened(0.22) if mountain else Color("e5f7ff") if north else Color("e5d49a")
	var img=Image.create(100,61,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	var land=[]
	for j in 17:
		for i in 30:
			var tile=grid[j][i]
			var seed1=posmod(i*23+j*63+i*j+id,29)
			var cut=pow((i-14.5)/14.5,2)+pow((j-8.0)/8.0,2)
			if island and tile=="#" and cut>0.93+0.16*sin(i*1.8+id+j):continue
			if not island and cut>1.07-0.22*sin((i+j+id)*1.3)+0.16*sin(j*0.6+id):continue
			if tile=="~":continue
			var x=i*3+5
			var y=j*3+4
			land.append([x,y,tile,seed1])
			img.fill_rect(Rect2i(x-3,y-2,9,10),Color("b36f4e") if desert else Color("758896") if mountain else Color("55b4b7"))
	for item in land:
		var x=item[0]
		var y=item[1]
		img.fill_rect(Rect2i(x-1,y,5,7),Color("24415b"))
		img.fill_rect(Rect2i(x-1,y-1,5,6),sand)
	for item in land:
		var x=item[0]
		var y=item[1]
		var tile=item[2]
		var sample=item[3]
		var col=ground
		match tile:
			"#":col=leaf if sample%5 else shade
			"g":col=shade
			"=","p","N","Q","T","B",":":col=path
			"h","D":col=rock
			_:
				if sample%5==0:col=ground.lightened(0.12)
		img.fill_rect(Rect2i(x,y,3,3),col)
		if tile in ["#","g"] and sample%2:img.fill_rect(Rect2i(x,y,2,1),col.lightened(0.4))
	for item in land:
		var x=item[0]
		var y=item[1]
		if item[2]==("N" if id>=g.db.river.origin else "D"):
			img.fill_rect(Rect2i(x-3,y-7,9,9),Color(INK))
			img.fill_rect(Rect2i(x-2,y-3,7,4),Color(PAPER))
			img.fill_rect(Rect2i(x-4,y-6,11,3),Color("cc5447"))
		if item[2] in ["L","O","R","W"]:
			img.fill_rect(Rect2i(x-1,y-5,5,8),Color(INK))
			img.fill_rect(Rect2i(x,y-4,3,6),Color(PAPER))
			img.fill_rect(Rect2i(x-1,y-6,5,3),Color("ff8720"))
	atlas[id]=ImageTexture.create_from_image(img)
	return atlas[id]

func draw():
	var cfg=g.db.mail
	var target=nav.atlas_goal(g)
	var here=nav.node(g)
	var local=absi(here) if here<=-cfg.origin else here
	var trail=[local]
	if target:
		for edge in nav.chain(g,here,target[0]):
			var n=absi(edge[0]) if edge[0]<=-cfg.origin else edge[0]
			if n!=trail[-1]:trail.append(n)
	var ids=nav.chart_ids(g)
	if nav.south_page:terraces()
	elif nav.tour_page:fjords()
	elif nav.sand_page:dunes()
	elif nav.rail_page:highlands()
	else:ocean()
	for id in ids:
		if nav.river_page or nav.sand_page or nav.tour_page or nav.south_page:
			for link in nav.data.links:
				if int(link[0])==id and int(link[1]) in ids:connection(id,int(link[1]),trail)
		elif nav.mail_page:
			if id+1 in ids:connection(id,id+1,trail)
		else:
			for d in [Vector2i.RIGHT,Vector2i.DOWN]:
				var other=g.realm.neighbor(id,d)
				if other>=0:connection(id,other,trail)
	var hover=-1
	var goal=target[0] if target else -1000
	if goal<=-cfg.origin:goal=absi(goal)
	for id in ids:
		var area=nav.cell(g,id)
		if not area.intersects(Rect2(0,42,480,155)):continue
		var focus=area.has_point(g.ui.pointer) and g.ui.pointer.y>=42 and g.ui.pointer.y<197
		if focus:hover=id
		place(id,area,focus,local==id,goal==id,id in trail)
	toolbar(trail,local)
	footer(target,trail,here,hover)

# Contour lines stay registered to the route when the map is panned.
func highlands():
	r(0,41,480,156,"224957")
	var dx=roundi(nav.pan.x)
	var dy=roundi(nav.pan.y)
	for i in 54:
		var x=posmod(97*i+dx,514)-17
		var y=posmod(67*i+i*i+dy,196)+21
		var w=4+(i*17)%8
		for d in w:
			r(x-d,y+d,d*2+1,1,"2b5864" if i%3 else "2b5361")
			r(x-d,y+d,d+1,1,"37646e")
			if d<3:r(x-d,y+d,d*2+1,1,"58818a")
	for i in 24:
		var x=posmod(131*i+dx,518)-19
		var y=posmod(41*i+dy,172)+29
		r(x,y,11+i%17,1,"3a6570")
		r(x-5,y+2,6+i%7,1,"305966")

func fjords():
	r(0,0,480,270,"22345e")
	for band in 4:
		for x in range(0,480,4):
			var w=sin(x*0.034+band+time*0.23)*9+sin(x*0.014+time*0.5)*6
			var y=roundi(98+w+band*9+x*0.09)
			r(x,y,4,12,["2881af62","53e7d757","63dcb074","8563c655"][band])
			r(x,y,4,2,"93ffe050")
	for j in 55:
		var a=j*137%477
		var b=46+j*113%146
		r(a,b,2,1,"99bded")
		if sin(time*1.3+j)>0.83:star(a,b,"b6ffff")
	if nav.zoom==100:
		scenery(91,5,324,165)
		fit("首演 %d/%d   ·   返场 %d/%d"%[g.tour.count(g.tour.played),g.tour.jobs.size(),g.tour.count(g.tour.encores),g.tour.jobs.size()],395,157,110,9,PAPER,true)
		fit("乐友 %d/%d   ·   采音 %d/%d"%[g.tour.jobs.count(3),g.tour.jobs.size(),g.tour.count(g.tour.heard),g.tour.jobs.size()],395,172,110,9,MINT,true)

func dunes():
	r(0,41,480,156,"623e44")
	for j in 8:
		var bottom=26+j*25
		for i in 121:
			var top=bottom+roundi(sin((i*4-nav.pan.x)/36.0+j)*6)+posmod(int(nav.pan.y),25)
			r(i*4,top,4,25,"784c45" if j%2 else "724246")
			r(i*4,top,4,1,"99604a")
	for i in 68:
		var x=posmod(i*101+int(nav.pan.x),492)-6
		var y=posmod(i*67+int(nav.pan.y),170)+31
		r(x,y,3+i%6,1,"b87b4d")
		if i%5==1:r(x-6,y+3,5,1,"b87b4d")

func ocean():
	r(0,0,480,270,"245773")
	var shift=nav.pan
	for j in 13:
		var x=posmod(j*43+int(shift.x),485)
		var y=posmod(j*21+int(shift.y),270)
		r(0,y,480,1,"33647d")
		r(x,40,1,157,"33647d")
	for i in 115:
		var x=fposmod(i*71+time*(1+i%2)+shift.x,480)
		var y=posmod(i*67+int(shift.y),270)
		r(x,y,5+i%6,1,"488397")
		r(x+5,y+1,3,1,"347389")
		if i%7==0:r(x-2,y-2,3,1,"4b8995")

func terraces():
	r(0,0,480,270,"246978")
	for b in 5:
		for i in 60:
			var x=i*8
			var y=roundi(56+b*35+sin(i*0.27+b*0.92)*12+sin(i*0.11+b)*7)
			r(x,y,8,24,["347982","358387","367f75","2a7570","235865"][b])
			r(x,y,8,2,"5f9e91")
			r(x,y+4,8,2,"87b88f")
			if (i+b)%5==1:r(x+4,y+8,3,6,"265c62")
	for i in 20:
		var x=posmod(i*83+int(time*5),510)-20
		r(x,46+posmod(i*47,146),12+i%17,1,"9be4cf60")
		r(x-6,48+posmod(i*47,146),11,1,"cbffe046")

func connection(src,dst,path):
	var a=nav.cell(g,src).get_center().round()
	var b=nav.cell(g,dst).get_center().round()
	var active=src in path and dst in path and absi(path.find(src)-path.find(dst))==1
	var begin=Vector2(minf(a.x,b.x),minf(a.y,b.y))
	var delta=(b-a).abs()
	var limit=maxi(int(delta.x),int(delta.y))
	var step=(b-a).normalized()
	var col=GOLD if active else "93ccd0"
	if nav.river_page or nav.sand_page or nav.tour_page or nav.south_page:
		# Branching routes may cross the gaps between rows diagonally.
		for j in range(0,limit+1):
			var at=a.lerp(b,float(j)/maxi(limit,1))
			r(at.x-3,at.y-3,7,7,"482930" if nav.sand_page else "143c54")
		for j in range(0,limit+1):
			var at=a.lerp(b,float(j)/maxi(limit,1))
			r(at.x-1,at.y-1,3,3,GOLD if active else "df915b" if nav.sand_page else "5ab9ba")
			if j%11==0:r(at.x-1,at.y-1,2,1,PAPER)
	elif nav.rail_page:
		var normal=step.orthogonal()
		for j in range(0,limit,4):
			var p=a+step*j
			if step.x:r(p.x-1,p.y-4,2,9,"8b654c" if active else "112f3f")
			else:r(p.x-4,p.y-1,9,2,"8b654c" if active else "112f3f")
		for d in [-2,2]:
			var v=begin+normal*d
			r(v.x,v.y,delta.x+1,delta.y+1,col)
	elif active:
		r(begin.x-2,begin.y-2,delta.x+5,delta.y+5,DARK)
		r(begin.x-1,begin.y-1,delta.x+3,delta.y+3,col)
	else:
		for j in range(0,limit,5):
			var point=a+step*j
			r(point.x-1,point.y-1,3,3,col)
	if active or nav.mail_page:
		if active and path.find(src)>path.find(dst):step=-step
		var middle=(a+b)/2
		for j in 4:
			var point=middle+step*(j-1)
			if step.x:r(point.x,point.y-3+j,1,7-j*2,INK if active else SKY)
			else:r(point.x-3+j,point.y,7-j*2,1,INK if active else SKY)

const DARK="19334a"
func place(id,area,focus,current,target,along):
	var z=g.db.d.zones[id]
	var mail=nav.mail_page
	var idx=id-g.db.mail.origin
	var visited=id in g.records.visited
	var lock=g.post.gate(g,id)!=""
	var mid=area.get_center().round()
	var x=mid.x
	var y=mid.y
	var wide=roundi(area.size.x)
	var height=roundi(area.size.y)
	var large=nav.zoom>=150
	var lit=id-g.db.rail.origin<g.rail.stops if nav.rail_page else idx>=0 and idx<g.post.stamps
	if nav.south_page:lit=g.monsoon.open(id-g.db.monsoon.origin)
	elif nav.tour_page:lit=g.tour.open(id-g.db.tour.origin)
	elif nav.sand_page:lit=g.sand.open(id-g.db.sand.origin)
	elif nav.river_page:lit=g.river.open(id-g.db.river.origin)
	if along or focus or current:
		var ring=GOLD if along or current else MINT
		oval(x,y,wide/2-2,height/2,Color(ring,0.25))
		if focus:oval(x,y,wide/2-5,height/2-2,Color(ring,0.28))
	var thumb_w=wide
	var thumb_h=height-3 if not mail else height-10
	var target_y=y-height/2+(0 if mail else 1)
	view.draw_texture_rect(mapart(id),Rect2(x-thumb_w/2,target_y,thumb_w,thumb_h),false,Color("8295ad") if lock else Color.WHITE)
	# Keep labels inside the clickable portion of a panned region.
	var visible=area.intersection(Rect2(0,42,480,155))
	if visible.size.y<18 or visible.size.x<41:return
	var w=mini(floori(visible.size.x)-3,96 if large else 74)
	var compact=w<68
	x=roundi(visible.get_center().x)
	var by=y+(height/2-15 if mail else -3 if not large else 3)
	by=clampi(by,ceili(visible.position.y)+1,floori(visible.end.y)-16)
	var fill=GOLD if current else MINT if focus else "47627a" if lock else DARK
	var ink=INK if current or focus else PAPER if not lock else "d1e0eb"
	var name=z.name
	var tag=""
	if lock:tag="需%d章"%z.badges if z.badges>g.badges else "未开"
	elif nav.south_page:tag="精绣" if g.monsoon.expert(id-g.db.monsoon.origin) else "已织" if lit else "织径"
	elif nav.tour_page:tag="返场" if g.tour.solved(id-g.db.tour.origin) else "已演" if lit else "首演"
	elif nav.sand_page:tag="双层" if g.sand.solved(id-g.db.sand.origin) else "已拓" if lit else "发掘"
	elif nav.river_page:tag="已通" if lit else "调水"
	elif nav.rail_page:tag="通车" if lit else "查线"
	elif mail:tag="已亮" if lit else "待亮"
	elif id in g.realm.defeated:tag="胜"
	else:tag=g.realm.weather(id)
	r(x-w/2+1,by+1,w-2,15,"112844")
	r(x-w/2,by+2,w,12,"112844")
	r(x-w/2+1,by+1,w-2,12,fill)
	r(x-w/2+3,by+3,3,8,nav.data.colors[id])
	var side=28 if mail or lock else 17
	var l=x-w/2
	if compact:fit(name,l+8,by+11,w-10,8,ink)
	else:
		fit(name,l+9,by+11,w-side-10,10 if not large else 11,ink)
		fit(tag,x+w/2-side*0.51-2,by+11,side,8,ink if lock or current or focus else MINT,true)
	if by<visible.position.y+16:return
	if current or target:
		var top=by-9
		oval(x,top,8,8,DARK)
		if target:star(x,top,GOLD)
		else:
			oval(x,top,5,5,GOLD)
			oval(x,top,2,2,INK)
		for t in 3:r(x-2+t,top+7+t,5-t*2,1,GOLD)
	elif mail and not compact:
		if lit:star(x+22,by-13+roundi(sin(time*2+idx)),GOLD)
		if large and by>82 and nav.south_page:scenery(130,8+id-g.db.monsoon.origin,x-20,by-6)
		elif large and by>82 and nav.tour_page:scenery(91,id-g.db.tour.origin,x-20,by-6)
		elif large and by>82 and nav.sand_page:scenery(71,id-g.db.sand.origin,x-24,by-6)
		elif large and by>82 and nav.river_page:scenery(49,id-g.db.river.origin,x-17,by-6)
		elif large and by>82 and not nav.rail_page:scenery(11,8+idx,x-17,by-6)
	if large:
		var meta=g.realm.weather(id)+"  "+("已到访" if visited else "未到访")
		if nav.south_page:meta+=" · "+g.db.d.items[g.db.d.slopes[id-g.db.monsoon.origin].material].name
		elif nav.tour_page:meta+=" · "+g.db.d.items[g.db.d.venues[id-g.db.tour.origin].material].name
		elif nav.sand_page:meta+=" · "+g.db.d.items[g.db.d.ruins[id-g.db.sand.origin].material].name
		elif nav.river_page:meta+=" · "+g.db.d.items[g.db.d.fishways[id-g.db.river.origin].material].name
		elif nav.rail_page:meta+=" · Lv.%d"%g.db.d.regions[id].rank
		elif mail:meta+=" · "+g.db.d.items[g.db.d.isles[idx].material].name
		var width=91 if mail else 62
		var top=by-56 if mail else by+16
		if mail:
			top=maxi(top,ceili(visible.position.y)+1)
			if by-top<48:return
		if top<43 or top>183 or visible.size.x<width+1 or top<visible.position.y or top+12>visible.end.y:return
		r(x-width/2,top,width,12,"192f49da")
		fit(meta,x,top+9,width-3,8,PAPER,true)

func button(rect,name,selected=false,accent=false):
	var hover=rect.has_point(g.ui.pointer)
	var bg=GOLD if selected else "83e4cd" if hover else "335872"
	var fg=INK if selected or hover else PAPER
	var p=rect.position
	var w=rect.size.x
	var h=rect.size.y
	r(p.x+1,p.y,w-2,h,bg)
	r(p.x,p.y+2,w,h-4,bg)
	if accent:r(p.x+2,p.y+h-3,w-4,2,GOLD)
	fit(name,p.x+w/2,p.y+h/2+4,w-6,10,fg,true)

func toolbar(trail,here):
	r(0,0,480,42,DEEP)
	var base=trail.any(func(id):return absi(id)<g.db.mail.origin)
	var mail=trail.any(func(id):return absi(id)>=g.db.mail.origin and absi(id)<g.db.rail.origin)
	var rail=trail.any(func(id):return id>=g.db.rail.origin and id<g.db.river.origin)
	var water=trail.any(func(id):return id>=g.db.river.origin and id<g.db.sand.origin)
	var desert=trail.any(func(id):return id>=g.db.sand.origin and id<g.db.tour.origin)
	var north=trail.any(func(id):return id>=g.db.tour.origin and id<g.db.monsoon.origin)
	var south=trail.any(func(id):return id>=g.db.monsoon.origin)
	button(g.Layout.ATLAS_BASE,"群岛",not nav.mail_page,base)
	button(g.Layout.ATLAS_MAIL,"邮路",nav.mail_page and not nav.rail_page and not nav.river_page and not nav.sand_page and not nav.tour_page and not nav.south_page,mail)
	button(g.Layout.ATLAS_RAIL,"云岭线",nav.rail_page,rail)
	button(g.Layout.ATLAS_RIVER,"水道",nav.river_page,water)
	button(g.Layout.ATLAS_SAND,"沙海",nav.sand_page,desert)
	button(g.Layout.ATLAS_TOUR,"极光",nav.tour_page,north)
	button(g.Layout.ATLAS_SOUTH,"南麓",nav.south_page,south)
	var caption="信灯 %d/%d"%[g.post.stamps,g.db.d.isles.size()] if nav.mail_page else g.realm.clock_text()
	if nav.south_page:caption="L 南麓图"
	elif nav.tour_page:caption="L 节目单"
	elif nav.sand_page:caption="L 手册"
	elif nav.river_page:caption="L %d/%d"%[g.river.fishing_count(),g.river.fishing.size()*2]
	elif nav.rail_page:caption="车站 %d/%d"%[g.rail.stops,g.db.d.railstops.size()]
	button(Rect2(274,7,54,27),"%d%% 全景"%nav.zoom if nav.zoom!=100 else caption)
	for b in [[332,46,"－"],[382,44,"＋"],[430,46,"返回"]]:
		button(Rect2(b[0],7,b[1],27),b[2])

func footer(target,trail,here,hover):
	r(0,197,480,73,DEEP)
	var island=nav.chart_island(g)
	for i in 4:
		var name=nav.place(g,PORTS[i])
		var focus=PORTS[i]==here
		var route=PORTS[i] in trail
		if nav.south_page:
			name=["竹溪林 · 竹筏","织雨任务","南麓图鉴","南麓手绘图"][i]
			focus=i==0 and here==g.db.monsoon.entry
			route=i==0 and g.db.monsoon.entry in trail
		elif nav.tour_page:
			name=["浅潮湾 · 渡船","巡演任务","北岸图鉴","节目单"][i]
			focus=i==0 and here==g.db.tour.entry
			route=i==0 and g.db.tour.entry in trail
		elif nav.sand_page:
			name=["赤砂坡 · 驼队","旧海任务","沙海图鉴","发掘手册"][i]
			focus=i==0 and here==g.db.sand.entry
			route=i==0 and g.db.sand.entry in trail
		elif nav.river_page:
			name=["月影湖","洄游任务","水道图鉴","河岸工坊"][i]
			focus=i==0 and here==g.db.river.entry
			route=i==0 and g.db.river.entry in trail
		elif nav.rail_page:
			name=["古矿场","查线任务","云岭图鉴","编队"][i]
			focus=i==0 and here==g.db.rail.entry
			route=false
		elif nav.mail_page and i>0:
			name=["","邮路任务",nav.place(g,island)+" · 驿单","随行工坊"][i]
			focus=i==2 and here==-island
			route=false
		button(Rect2(11+i*116,202,110,22),name,focus,route)
	var action=g.Layout.ATLAS_GO
	r(action.position.x,action.position.y,action.size.x,action.size.y,"345c70" if action.has_point(g.ui.pointer) else "29485d")
	var caption="已完成 · 查看任务" if target.is_empty() else target[2] if target[1] is String and target[1]=="tower" else nav.place(g,target[0])+" · "+target[2]
	if g.omen>=0:
		var o=g.db.d.omens[g.omen]
		caption=("前置任务  " if g.myths.needs_story(g,o) else "异闻  ")+caption
	fit("◆ "+caption,18,241,345,10,GOLD)
	chip("E  前往目标" if target else "E  查看",376,230,90,GOLD,INK,9)
	var line="Tab 换页    点地区寻路    滚轮缩放    拖动或方向键平移    Home 全景    G 返回"
	var color=FADED
	if hover>=0:
		var why=g.post.gate(g,hover)
		var z=g.db.d.zones[hover]
		line=z.name+"   ·   "+(why if why else g.realm.weather(hover)+"    "+("已到访" if hover in g.records.visited else "未到访")+"    "+("点击前往兽径" if nav.south_page else "点击前往剧团" if nav.tour_page else "点击前往驼道" if nav.sand_page else "点击前往河岸" if nav.river_page else "点击前往站台" if nav.rail_page else "点击前往西渡口" if nav.mail_page else "点击前往当地"))
		if not why and (nav.river_page or nav.sand_page or nav.tour_page or nav.south_page):
			var region=g.db.d.slopes[hover-g.db.monsoon.origin] if nav.south_page else g.db.d.venues[hover-g.db.tour.origin] if nav.tour_page else g.db.d.ruins[hover-g.db.sand.origin] if nav.sand_page else g.db.d.fishways[hover-g.db.river.origin]
			line+="   ·   推荐 Lv.%d   ·   采集 %s"%[g.db.d.regions[hover].rank,g.db.d.items[region.material].name]
		elif not why and nav.rail_page:line+="   ·   推荐 Lv.%d"%g.db.d.regions[hover].rank
		elif not why and nav.mail_page:line+="    ·    采集 "+g.db.d.items[g.db.d.isles[hover-g.db.mail.origin].material].name
		color="ffc395" if why else MINT
	elif g.note:line=g.note;color=GOLD
	fit(line,240,262,460,9,color,true)
