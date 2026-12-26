extends "res://view/painter.gd"
# A label is a click target. Place the text and its hit area together, after
# reserving room for people, the minimap, the avatar and the bottom prompt.
var labels=[]
var radar=Rect2(9,51,90,51)
var area_id=-1
var hero=Rect2()

func prepare_signs(feet):
	hero=Rect2(feet+view.offset-Vector2(10,28),Vector2(20,32))
	labels.clear()

func choose_corner():
	if not g.guide.mini:return
	var candidates=[Rect2(9,72 if g.records.pin>=0 else 51,90,51),Rect2(380,51,90,51),Rect2(9,165,90,51),Rect2(380,165,90,51),Rect2(9,109,90,51),Rect2(380,109,90,51)]
	var best=INF
	var chosen=radar
	for i in candidates.size():
		var a=candidates[i]
		var score=6 if i>=4 else 2 if i>=2 else 0
		# Leave a little slack before moving the radar as the camera pans.
		if area_id==g.zone and radar==a:score-=4
		if a.grow(4).intersects(hero):score+=200
		if i==2 and g.guide.receipt:score+=90
		for hit in g.ui.signs:
			if not a.grow(2).intersects(hit[0]):continue
			var code=g.realm.ground(g.zone,hit[1])
			score+=3 if code in "abc" else 16 if code in "WQNTFXYUDVI" else 7
		if score<best:
			best=score
			chosen=a
	radar=chosen
	area_id=g.zone

func queue_sign(text,x,y,w,fill,ink,p,size=8):
	labels.append([text,x,y,w,fill,ink,p,size])

func clear_area(area):
	if area.position.y<51 or area.end.y>242:return false
	if area.grow(2).intersects(hero):return false
	if g.guide.mini and area.grow(3).intersects(radar):return false
	if g.records.pin>=0 and area.intersects(g.Layout.HUD_PIN):return false
	if area.intersects(g.Layout.HUD_FOCUS):return false
	if g.guide.receipt and area.intersects(Rect2(7,174,188,40)):return false
	for hit in g.ui.signs:
		if area.intersects(hit[0]):return false
	return true

func draw_signs():
	choose_corner()
	for data in labels:
		var x=data[1]
		var y=data[2]
		var w=data[3]
		var top=y-(39 if w<50 else 37)
		var points=[Vector2(x-w/2,top),Vector2(x-w/2,y+6),Vector2(x-w-24,y-16),Vector2(x+24,y-16)]
		if y+view.offset.y<48 or y+view.offset.y>265:continue
		for corner in points:
			corner.x=clampi(corner.x,2,478-w)
			var area=Rect2(corner+view.offset,Vector2(w,14))
			if not clear_area(area):continue
			chip(data[0],corner.x,corner.y,w,data[4],data[5],data[7])
			g.ui.signs.append([area,data[6]])
			break
