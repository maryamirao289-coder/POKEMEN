extends "res://view/painter.gd"
# The water and tackle use the same logical pixel grid as the region panoramas.
var time:
	get:return view.animation_time
const SURF="c1fff1"
const DEEP="102a43"

func shoreline(dark):
	var crest="769dce" if dark else "c1ffff"
	var surface="456697" if dark else "66cddd"
	var colors=["344f83","2b4675","203762","192e54"] if dark else ["3faed0","329cbf","2884b0","226d98"]
	for i in 60:
		var h=roundi(sin(i*0.7+time*1.8)*1.6+cos(i*2.4+time)*0.9)
		r(i*8,115+h,8,9,crest if i%6==1 else surface)
		r(i*8,117+h,8,9,surface)
	for j in 4:r(0,120+13*j,480,13,colors[j])
	for i in 84:
		var x=posmod(i*131+roundi(6*sin(time*1.2+i*3)),480)
		var y=118+posmod(i*89+i*i,50)
		var w=5+(i*13)%21
		var fade=0.14+0.09*sin(i+time*1.6)
		r(x,y,w,1,Color(crest,fade+0.13))
		if i%4==1:r(x+w-4,y+2,7,1,Color(crest,fade+0.12))
		if i%9==3 and sin(i+time*2)>0.45:star(x,y,crest)
	for i in 3:
		var dir=1 if i==0 else -1
		var x=roundi(fposmod(113+i*143+dir*time*(18+i*3),540))-30
		var y=143+i*8+roundi(sin(time*2+i)*2)
		var tail=roundi(sin(i+time*9))
		var shade="0a244740"
		oval(x,y,12,3,shade)
		for k in 5:r(x-dir*(12+k),y-k+tail,1,2*k+1,shade)
		r(x-4,y-5,7,2,shade)
		r(x+dir*4,y-1,1,1,"a5fff974")

func rod(x,y,bite):
	var tip=57+roundi(cos(time*1.8)*2)+(7 if bite else 0)
	for i in 113:
		var h=roundi(tip+(y-tip)*i/112.0+sin(i*PI/112.0)*(1 if bite else 15))
		r(x-112+i,h,1,3,"203755ab")
		r(x-112+i,h,1,1,PAPER)
	for i in 139:
		var mid=roundi(tip+(1-i/138.0)*(132-i*0.49))
		var length=10-i/20
		var joint=i in [27,28,29,30,67,68,69,98,99,121,122,134,135]
		r(i,mid-1,1,length+3,"412c3b")
		r(i,mid,1,length,"c0583d" if joint else "9a5139")
		r(i,mid,1,maxi(1,length-3),"f5914a" if joint else "dda256")
		r(i,mid,1,1,"ffebb0")
	for center in [31,70,100,123,136]:
		var mid=roundi(tip+(1-center/138.0)*(132-center*0.49))
		r(center,mid-2,2,13-center/20,INK)
		r(center,mid-1,1,10-center/20,GOLD)
	for i in 2:
		var phase=fposmod(time*0.91+i*0.5,1.0)
		var width=roundi(13+phase*(36 if bite else 23))
		var col=Color(SURF,1.0-phase)
		var h=roundi(width*0.16)
		for d in [-1,1]:
			r(x-width,y-h*d,width*2,1,col)
			r(x-width-4,y-(h-1)*d,5,1,col)
			r(x+width,y-(h-1)*d,5,1,col)
	oval(x,y+1,11,2,"143b6666")
	r(x-1,y-26,3,17,INK)
	r(x,y-25,1,12,PAPER)
	r(x-2,y-27,5,4,INK)
	r(x-1,y-26,3,3,"ff693f")
	oval(x,y-7,7,10,"1c3753")
	oval(x,y-7,6,9,"de3741")
	r(x-5,y-12,9,9,"ff7652")
	r(x-2,y-15,4,4,"ff9971")
	r(x-5,y-11,2,3,PAPER)
	r(x-6,y-8,13,5,"ffa57c")
	r(x-5,y-8,10,4,PAPER)
	r(x-7,y,15,2,SURF)
	if bite:
		for d in [-1,1]:
			for i in 5:
				var q=fposmod(time*3+i*0.24,1.0)
				var rise=roundi(36*sin(q*PI)*(0.45+i*0.13))
				r(x+d*roundi(8+q*(14+i*6)),y-rise-4,3,4,SURF)
		var top=y-61+roundi(sin(time*12)*2)
		oval(x,top,15,15,INK)
		oval(x,top,13,13,GOLD)
		for j in 5:r(x-4+j,top+13+j,9-j*2,1,GOLD)
		r(x-2,top-9,5,11,INK)
		r(x-1,top+1,3,2,INK)
		r(x-2,top+5,5,4,INK)

func header(row,spot):
	var place=g.db.d.zones[g.zone].name if g.sea.inland(g) else g.port.NAMES[g.realm.room]
	var phase="夜钓" if g.realm.night() else "昼钓"
	banner(9,9,148,24)
	chip(phase,15,14,34,"b1c5ff" if g.realm.night() else GOLD)
	fit(place+"  ·  "+g.realm.local_weather(g),57,25,94,10,PAPER)
	var cell=g.Layout.FISH_CLOSE
	var over=cell.has_point(g.ui.pointer)
	banner(cell.position.x,cell.position.y,cell.size.x,cell.size.y,GOLD if over else INK)
	label("Esc  收竿离开",cell.get_center().x,24,9,INK if over else PAPER,true)
	banner(307,117,163,43,DEEP,"5f889d")
	oval(330,139,17,17,"466b83")
	thumbnail(spot,330,138,0.45,g.sea.advanced(g,spot,row))
	fit(g.sea.catch_name(g,spot,row),353,135,110,10,PAPER)
	var mark=""
	if g.sea.inland(g):
		var bit=2 if g.realm.night() else 1
		mark="已记" if g.river.fishing[row.id]&bit else "未记"
	label("Lv.%d–%d"%[row.low,row.high],353,150,9,MINT)
	right(mark,461,150,9,GOLD)

func button(cell,title,desc,key,stock):
	var over=cell.has_point(g.ui.pointer)
	var bg=("fce4a5" if key=="B" else "b6e8de") if stock else "365570"
	var color=INK if stock else FADED
	var p=cell.position
	banner(p.x,p.y,cell.size.x,cell.size.y,GOLD if stock and over else bg,PAPER if over else "52718a")
	keycap(key,p.x+12,p.y+26,20,true)
	fit(title,p.x+41,p.y+21,174,12,color)
	fit(desc,p.x+41,p.y+38,174,9,color)

func controls(row):
	var bait=g.db.d.navigation[0].bait
	var item=g.db.d.items[bait]
	var stock=g.bag[bait]
	r(0,168,480,102,DEEP)
	r(0,168,480,2,"639ca8")
	if g.mode=="cast":
		var tip="选择鱼饵抛竿。浮漂下沉时按 E 或点击收竿。"
		fit(g.sea.feedback if g.sea.feedback else tip,240,185,454,10,GOLD if g.sea.feedback else PAPER,true)
		button(g.Layout.BAIT_FREE,"普通拟饵   ·   免费","可反复使用    收竿时间 %.2f 秒"%(row.bite_ms/1000.0),"E",true)
		var hint="每竿消耗 1 份    延长 %.1f 秒"%(item.value/1000.0) if stock else "暂无库存    回到地图按 B 购买"
		button(g.Layout.BAIT_PAID,item.name+"   × %d"%stock,hint,"B",stock>0)
		fit("鱼上钩后进入对战，成功提竿即可点亮钓记。" if g.sea.inland(g) else "鱼上钩后进入对战，可在战斗中尝试收服。",240,258,454,9,FADED,true)
		return
	var bite=g.t>=g.sea.until
	label("咬钩了！  按 E 或点击收竿" if bite else "等一等，浮漂还没有沉下去……",240,199,14,GOLD if bite else PAPER,true)
	var ratio=1-(g.t-g.sea.until)*1000.0/g.sea.window if bite else 1-(g.sea.until-g.t)*1000.0/row.wait_ms
	banner(59,210,362,17,"1c3f54")
	meter(63,214,354,9,ratio,"1c3f54",GOLD if bite else MINT)
	fit((item.name if g.sea.baited else "普通拟饵")+"    ·    "+("金色进度条走完前收竿" if bite else "青条满时咬钩，听到提示音再收竿"),240,249,450,10,GOLD if bite else FADED,true)

func draw():
	var casting=g.mode=="fish"
	var bite=casting and g.t>=g.sea.until
	var weather=g.realm.local_weather(g)
	view.landscape_battle.draw_scene(g.realm.scene_key(g),weather)
	shoreline(g.realm.night() or weather=="洞")
	if casting:rod(250,149 if bite else 137+roundi(sin(time*3)*2),bite)
	var row=g.sea.fishery(g)
	header(row,g.sea.fish_id(g))
	controls(row)
