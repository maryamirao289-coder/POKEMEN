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
		# Use the clickable sprite, including its hat or roof, as the anchor.
		# A fixed offset would collide with taller actors and put their
		# labels at the feet of a different landmark.
		var top=y-23
		var bottom=y+4
		var width=20
		var hovered=false
		for region in g.ui.signs:
			if region[1]!=data[6]:continue
			top=mini(top,int(region[0].position.y-view.offset.y))
			bottom=maxi(bottom,int(region[0].end.y-view.offset.y))
			width=maxi(width,ceili(region[0].size.x/2))
			if region[0].has_point(g.ui.pointer):hovered=true
		var points=[Vector2(x-w/2,top-18),Vector2(x-w/2,bottom+4),Vector2(x-w-width-4,y-16),Vector2(x+width+4,y-16)]
		if y+view.offset.y<48 or y+view.offset.y>265:continue
		for i in points.size():
			var corner=points[i]
			corner.x=clampi(corner.x,2,478-w)
			var area=Rect2(corner+view.offset,Vector2(w,14))
			if not clear_area(area.grow(1)):continue
			hovered=hovered or area.has_point(g.ui.pointer)
			var shade=GOLD if hovered else data[4]
			chip(data[0],corner.x,corner.y,w,shade,INK if hovered else data[5],data[7])
			for j in 3:
				if i<2:r(corner.x+w/2-2+j,corner.y+14+j if i==0 else corner.y-1-j,5-j*2,1,shade)
				else:r(corner.x+w+j if i==2 else corner.x-1-j,corner.y+5+j,1,5-j*2,shade)
			g.ui.signs.append([area,data[6]])
			break
