extends "res://tests/harness.gd"
# Exercise the same logical-pixel hit boxes the view registers for tall objects.
func go():
	seed(5171)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.story.quiet=true
	g.ui.camera=Vector2.ZERO
	g.pos=Vector2i(5,8)
	var p=g.port.at(0)
	g.ui.signs=[[Rect2(104,79,19,19),p,0]]
	click(113,88)
	assert(g.ui.local==0 and g.ui.busy and g.ui.interact)
	g.ui.route=[]
	g.port.index[0]+=1
	g.ui.advance(g)
	assert(g.ui.target==g.port.at(0) and g.ui.target!=p and g.ui.busy)
	g.ui.cancel()
	g.ui.signs=[]
	g.travel(0)
	g.pos=Vector2i(10,9)
	key(KEY_G)
	assert(g.mode=="atlas")
	key(KEY_EQUAL)
	key(KEY_RIGHT)
	assert(g.guide.zoom>100 and g.guide.pan.x<0)
	key(KEY_HOME)
	assert(g.guide.zoom==100 and g.guide.pan==Vector2.ZERO)
	var a=g.guide.atlas_goal(g)
	assert(not a.is_empty())
	click(411,235)
	assert(g.mode=="map" and g.ui.busy and g.guide.destination==a)
	key(KEY_ESCAPE)
	assert(not g.ui.busy)
	g.badges=2
	g.story.finished=true
	g.story.bells=range(2,14)
	g.omen=3
	key(KEY_G)
	a=g.guide.atlas_goal(g)
	assert(a[1]=="site3")
	key(KEY_E)
	assert(g.mode=="map" and g.ui.busy and g.guide.follow_id==g.guide.OMEN and g.guide.destination==a)
	key(KEY_ESCAPE)
	g.travel(5)
	var site=g.db.d.omens[3]
	assert(site.zone==g.zone)
	var xy=Vector2i(site.x,site.y)
	g.ui.signs=[[Rect2(71,96,19,19),xy,-1]]
	click(80,107)
	assert(g.ui.target==xy and g.ui.busy and g.ui.interact)
	g.ui.cancel()
	g.ui.signs=[]
	g.travel(0)
	g.realm.room=2
	g.pos=Vector2i(15,12)
	g.ui.camera=Vector2.ZERO
	click(344,149)
	assert(g.ui.busy and g.ui.interact and g.ui.target==Vector2i(21,10))
	g.free()
	await create_timer(0.45).timeout
	print("PASS TARGETS mobile NPC, story and omen atlas routes, exact marker and nursery")
	quit()
