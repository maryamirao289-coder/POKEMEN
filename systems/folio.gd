extends RefCounted
# Navigation from the bestiary never grants "seen" or "owned".
# Entry numbers are one-based and include the evolved form.
var digits=""
var volume=0

func digit(k):
	if k>=KEY_0 and k<=KEY_9:return k-KEY_0
	if k>=KEY_KP_0 and k<=KEY_KP_9:return k-KEY_KP_0
	return -1

func jump(g,k,ok):
	var m=g.panels
	if m.pending!="index":
		m.pending="index"
		digits=""
	g.note=""
	if ok:
		var num=int(digits)
		if num<1 or num>g.db.dex.size():
			g.note="请填入 1 至 %d 的图鉴编号"%g.db.dex.size()
			return
		if not (num-1 in m.order):
			m.element=""
			m.tab=0
			m.rebuild(g)
		m.pending=""
		m.move_to(g,num-1)
	elif k in [KEY_DELETE,KEY_SLASH]:digits=""
	elif k in [KEY_BACKSPACE,KEY_LEFT,KEY_KP_SUBTRACT]:digits=digits.left(maxi(0,digits.length()-1))
	elif digit(k)>=0:
		if digits.length()>=str(g.db.dex.size()).length():digits=""
		digits+=str(digit(k))

func books(db,id):
	var pool=[]
	for mid in db.books:
		if db.book_ok({"id":id},mid):pool.append(db.books[mid])
	return pool

func begin(g):
	g.panels.pending="folio"
	g.note=""
	volume=0

# On a filtered list walk families, respecting "owned" or "first forms".
func turn(g,step):
	var m=g.panels
	var family=g.db.dex[g.choice].family
	var pos=m.order.find(g.choice)
	for i in m.order.size():
		pos=wrapi(pos+step,0,m.order.size())
		var target=m.order[pos]
		var next=g.db.dex[target]
		if next.family!=family:
			var original=g.db.form_start[next.family]-1
			if original in m.order:target=original
			m.move_to(g,target)
			volume=0
			return
	g.note="本分类只有这一个家族"

func open_source(g,id,item):
	var m=g.panels
	var recipient=g.active
	for i in g.units.size():
		if g.units[i].id==id:
			recipient=i
			if g.db.number(g.units[i])==g.choice+1:break
	var home="bag" if g.bag[item] else "workshop" if item in g.db.restricted else "shop"
	var target=g.work.key_recipe(g,item) if home=="workshop" else item
	m.subpage(g,home,target,recipient)

func input(g,k,ok,x,y):
	var m=g.panels
	if m.pending=="index":jump(g,k,ok);return
	if k==KEY_R:m.back(g);return
	var id=g.db.dex[g.choice].family
	var items=books(g.db,id)
	if x:turn(g,x)
	elif y and items:volume=wrapi(volume+y,0,items.size());g.note=""
	elif k==KEY_N:m.habitat_index=(m.habitat_index+1)%g.db.habitats[id].size();g.note=""
	elif k==KEY_G:
		var link=m.habitat(g)
		m.walk_to_habitat(g,link)
		if g.mode!="dex":m.pending=""
	elif k==KEY_L:m.from_folio=true;m.pending="learn";m.learn=0;g.note=""
	elif ok and items:open_source(g,id,items[volume])

func mouse(g,p):
	var r=g.Layout
	if g.panels.pending=="index":
		for i in 12:
			if r.numpad(i).has_point(p):return [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_BACKSPACE,KEY_0,KEY_ENTER][i]
		if r.INDEX_CLEAR.has_point(p):return KEY_DELETE
		if r.INDEX_CLOSE.has_point(p):return KEY_ESCAPE
		return 0
	for i in 6:
		if r.folio_key(i).has_point(p):return [KEY_LEFT,KEY_RIGHT,KEY_N,KEY_G,KEY_L,KEY_ESCAPE][i]
	var items=books(g.db,g.db.dex[g.choice].family)
	for i in items.size():
		if r.folio_book(i).has_point(p):
			if volume==i:return KEY_ENTER
			volume=i
			g.note=""
			return 0
	if r.FOLIO_OPEN.has_point(p):return KEY_ENTER
	return 0
