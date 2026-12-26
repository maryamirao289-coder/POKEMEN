extends RefCounted
# Small page objects share a single pixel canvas, font and texture cache.
var view
var g:
	get:return view.g
const INK="203449"
const PAPER="fff5dc"
const GOLD="ffd36a"
const MINT="83e3c1"
const FADED="a7c6ce"
func _init(canvas):view=canvas
func r(x,y,w,h,color):view.r(x,y,w,h,color)
func oval(x,y,w,h,color):view.oval(x,y,w,h,color)
func star(x,y,color):view.star(x,y,color)
func scenery(sheet,index,x,y,shade=Color.WHITE,flip=false):view.scenery(sheet,index,x,y,shade,flip)
func box(x,y,w,h,color=PAPER):view.box(x,y,w,h,color)
func label(s,x,y,size=9,color=INK,center=false):view.label(s,x,y,size,color,center)
func fit(s,x,y,w,size=9,color=INK,center=false):view.fit(s,x,y,w,size,color,center)
func right(s,x,y,size=9,color=INK):
	label(s,x-view.width(s,size),y,size,color)
func type_color(element):
	return view.PALETTE.get(element,"95b3ca")
func keycap(key,x,y,w=14,dark=false):
	var bg=INK if dark else "395a73"
	r(x+1,y-10,w-2,13,bg)
	r(x,y-9,w,11,bg)
	r(x+2,y+2,w-4,1,"547488" if not dark else "19263e")
	label(key,x+w/2.0,y,8,GOLD if not dark else PAPER,true)
func banner(x,y,w,h,shade=INK,edge="4b6b81"):
	r(x+2,y+3,w-4,h,"10243260")
	r(x+2,y,w-4,h,"14283e")
	r(x,y+2,w,h-4,"14283e")
	r(x+2,y+1,w-4,h-2,edge)
	r(x+1,y+2,w-2,h-4,edge)
	r(x+2,y+2,w-4,h-4,shade)
func chip(s,x,y,w,bg=GOLD,fg=INK,size=8):
	r(x+1,y,w-2,14,bg)
	r(x,y+1,w,12,bg)
	fit(s,x+w/2.0,y+10,w-3,size,fg,true)
func meter(x,y,w,h,rate,base,fill):
	r(x,y,w,h,base)
	var a=clampi(roundi(w*rate),0,w)
	if a:
		r(x,y,a,h,fill)
		if h>=4:r(x,y,a,1,Color(fill).lightened(0.32))
func thumbnail(id,x,y,scale=0.5,advanced=false):
	var tex=view.sprite(id,advanced)
	if tex:
		var w=roundi(tex.get_width()*scale)
		var h=roundi(tex.get_height()*scale)
		view.draw_texture_rect(tex,Rect2(roundi(x-w/2.0),roundi(y-h/2.0),w,h),false)
	else:view.creature(id,x,y+15,2,advanced)

# Wrap against the configured CJK font. Keep punctuation with the preceding
# character and avoid splitting numbers, skill levels and keyboard names.
var wrapped={}
func lines(s,w,size=10):
	var key="%s/%s/%s"%[size,w,s]
	if wrapped.has(key):return wrapped[key]
	var out=[]
	for paragraph in s.split("\n"):
		var part=""
		for ch in paragraph:
			if part and view.width(part+ch,size)>w:
				var cut=part.length()
				if ch in "，。、！？：）】」”’％…":cut-=1
				if part[-1] in "（【「“‘":cut-=1
				var token="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+%-./"
				if ch in token:
					var end=cut
					while cut>0 and part[cut-1] in token:cut-=1
					if not cut:cut=end
				cut=maxi(1,cut)
				out.append(part.left(cut).strip_edges())
				part=part.substr(cut)
			part+=ch
		if part.strip_edges():out.append(part.strip_edges())
	if wrapped.size()>512:wrapped.clear()
	wrapped[key]=out
	return out

func paragraph(s,x,y,w,row_height=15,size=10,color=INK):
	var text=lines(s,w,size)
	for i in text.size():fit(text[i],x,y+i*row_height,w,size,color)
	return text.size()*row_height
