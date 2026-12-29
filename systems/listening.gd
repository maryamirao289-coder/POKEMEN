extends RefCounted
const Layout=preload("res://view/layout.gd")
const RECONNECT=Rect2(298,13,84,22)
var showing=false
var focus=0 # 0 track list, 1-3 mixers
var disc=0
var first=0
var dragging=-1

func open(g):
	showing=true
	dragging=-1
	g.audio.probe_output(true)
	focus=0
	disc=g.audio.choose(g)
	first=disc/Layout.LISTEN_PAGE*Layout.LISTEN_PAGE

func close(g):
	showing=false
	dragging=-1
	g.audio.preview=-1

func mute(g,i,value):
	if i==0:g.realm.muted=value
	elif i==1:g.ui.effects=not value

func level(g,i):
	if (i==0 and g.realm.muted) or (i==1 and not g.ui.effects):return 0
	return g.audio.volumes[i]

func change(g,i,v,flush=true):
	var a=g.audio
	v=clampi(v,0,a.mix.levels)
	mute(g,i,v==0)
	if v>0 or i==2:a.volumes[i]=v
	if i==1:
		if v>0:a.cue(g,"click")
		else:
			for node in a.voices:node.stop()
	if flush:g.ui.preferences(g)

func pointer_level(g,i,p):
	var rect=Layout.slider(i)
	var x=clampf((p.x-rect.position.x-61)/98.0,0.0,1.0)
	var value=roundi(x*g.audio.mix.levels)
	if value!=level(g,i):change(g,i,value,false)

func play(g):
	focus=0
	var a=g.audio
	if g.realm.muted or level(g,0)<=0:
		change(g,0,maxi(1,a.volumes[0] if a.volumes[0]>0 else a.defaults[0]))
	a.preview=disc

func step(g,n):
	focus=0
	disc=wrapi(disc+n,0,g.audio.scores.size())
	first=disc/Layout.LISTEN_PAGE*Layout.LISTEN_PAGE

func page(g,n):
	focus=0
	var pages=ceili(float(g.audio.scores.size())/Layout.LISTEN_PAGE)
	first=wrapi(first/Layout.LISTEN_PAGE+n,0,pages)*Layout.LISTEN_PAGE
	disc=mini(first+disc%Layout.LISTEN_PAGE,g.audio.scores.size()-1)

func reset(g):
	g.audio.volumes=g.audio.defaults.duplicate()
	g.realm.muted=false
	g.ui.effects=true
	g.ui.preferences(g)
	g.audio.cue(g,"click")

func input(g,e):
	if e is InputEventMouseMotion:
		if dragging!=-1:pointer_level(g,dragging,e.position)
		return
	if e is InputEventMouseButton:
		if not e.pressed:
			if e.button_index==MOUSE_BUTTON_LEFT and dragging!=-1:
				dragging=-1
				g.ui.preferences(g)
			return
		var p=e.position
		match e.button_index:
			MOUSE_BUTTON_RIGHT:close(g)
			MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
				var n=1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1
				for i in 3:
					if Layout.slider(i).has_point(p):
						focus=i+1
						change(g,i,level(g,i)+n)
						return
				step(g,-n)
			MOUSE_BUTTON_LEFT:
				if Layout.LISTEN_CLOSE.has_point(p):close(g)
				elif RECONNECT.has_point(p):g.audio.reconnect()
				elif Layout.LISTEN_PREV.has_point(p):page(g,-1)
				elif Layout.LISTEN_NEXT.has_point(p):page(g,1)
				elif Layout.LISTEN_RESET.has_point(p):reset(g)
				elif Layout.LISTEN_AUTO.has_point(p):g.audio.preview=-1
				else:
					for i in 3:
						var rect=Layout.slider(i)
						if not rect.has_point(p):continue
						focus=i+1
						if p.x<rect.position.x+52:
							change(g,i,0 if level(g,i)>0 else g.audio.defaults[i])
						else:
							dragging=i
							pointer_level(g,i,p)
							g.ui.preferences(g)
						return
					for i in mini(Layout.LISTEN_PAGE,g.audio.scores.size()-first):
						if Layout.disc(i).has_point(p):
							disc=first+i
							play(g)
							return
		return
	if not (e is InputEventKey and e.pressed):return
	var k=e.keycode
	if e.echo and k not in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:return
	if k in [KEY_ESCAPE,KEY_R]:close(g);return
	if k==KEY_F5:g.audio.reconnect();return
	if k==KEY_TAB:
		focus=wrapi(focus+(-1 if e.shift_pressed else 1),0,4)
		return
	if k==KEY_P:g.audio.preview=-1;return
	if k==KEY_HOME:reset(g);return
	var x=int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A])
	var y=int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W])
	var ok=k in [KEY_Z,KEY_E,KEY_ENTER,KEY_SPACE]
	if focus:
		if y:focus=wrapi(focus+y,0,4)
		elif x:change(g,focus-1,level(g,focus-1)+x)
		elif ok:
			var i=focus-1
			change(g,i,0 if level(g,i)>0 else g.audio.defaults[i])
	elif x:page(g,x)
	elif y:step(g,y)
	elif ok:play(g)
