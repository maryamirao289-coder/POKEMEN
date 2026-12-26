extends "res://tests/harness.gd"
# Unlike key(), these helpers respect the actual in-game input cooldown.
func tap(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g._input(e)
func point(p,button=MOUSE_BUTTON_LEFT):
	var e=InputEventMouseButton.new()
	e.position=p
	e.button_index=button
	e.pressed=true
	g._input(e)
func go():
	seed(713)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.heal()
	g._process(0.3)
	g.units.append(g.db.create(9,20,g.next_uid))
	g.next_uid+=1
	g.encounter(4,1)
	point(g.Layout.INFO.get_center())
	assert(g.inspect_turn and g.turn==1)
	tap(KEY_ESCAPE)
	assert(not g.inspect_turn)
	tap(KEY_Q)
	assert(g.picker=="换人")
	tap(KEY_1)
	assert(g.picker=="换人" and g.active==0)
	tap(KEY_2)
	assert(g.playing() and g.active==1)
	var n=g.turn
	point(g.Layout.battle(0).get_center())
	assert(not g.playing() and g.turn==n and g.mode=="battle")
	tap(KEY_B)
	assert(g.picker=="收服")
	point(g.Layout.selector(1).get_center(),MOUSE_BUTTON_RIGHT)
	assert(not g.picker and g.turn==n)
	tap(KEY_1)
	assert(g.playing() and g.turn==n+1)
	tap(KEY_SPACE)
	assert(not g.playing() and g.turn==n+1)
	if g.mode=="battle":tap(KEY_X)
	clear_text()
	assert(g.mode=="map")
	g._process(0.3)
	g.encounter(18,3)
	g.lead().state="毒"
	g.lead().left=3
	var used=g.bag[1]
	point(g.Layout.PURIFY.get_center())
	assert(g.bag[1]==used-1 and g.turn==2 and g.playing())
	g._process(1.0)
	g.choice=7
	tap(KEY_X)
	g._process(0.3)
	g.encounter(115,36,true)
	tap(KEY_X)
	assert(g.flee_confirm and g.mode=="battle")
	point(Vector2(4,3),MOUSE_BUTTON_RIGHT)
	assert(not g.flee_confirm and g.turn==1)
	tap(KEY_X)
	tap(KEY_X)
	assert(g.mode=="map")
	g.free()
	await create_timer(0.4).timeout
	print("PASS CONTROLS real action cooldown, turn skip, picker, info, cancel")
	quit()
