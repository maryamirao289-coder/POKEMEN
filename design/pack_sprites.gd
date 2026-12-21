extends SceneTree
# Import illustrated originals into a single integer-grid battle art format.
const INK=Color("191a31")
const WHITE=Color("fff6e1")
func pack_sprite(source):
	var src=Image.load_from_file(source)
	if src==null:return null
	src.convert(Image.FORMAT_RGBA8)
	var bounds=src.get_used_rect()
	if not bounds.has_area():return null
	src=src.get_region(bounds)
	var length=64 if "_B_" in source.get_file() else 56
	var factor=float(length)/maxi(src.get_width(),src.get_height())
	var w=maxi(1,roundi(src.get_width()*factor))
	var h=maxi(1,roundi(src.get_height()*factor))
	src.resize(w*4,h*4,Image.INTERPOLATE_NEAREST)
	var img=Image.create(80,80,false,Image.FORMAT_RGBA8)
	var samples={}
	var frequency={}
	for y in h:
		for x in w:
			var total=Color(0,0,0,0)
			var count=0
			var dark=0
			for j in 4:
				for i in 4:
					var c=src.get_pixel(x*4+i,y*4+j)
					if c.a<0.5:continue
					count+=1
					if c.v<0.26:
						dark+=1
					else:total+=c
			if count<7:continue
			var pixel=Vector2i(floori((80-w)/2.0)+x,72-h+y)
			var color=INK
			if dark*2<count:
				color=total/float(count-dark)
				color.a=1
				color=Color(roundf(color.r*16)/16,roundf(color.g*16)/16,roundf(color.b*16)/16)
			samples[pixel]=color
			frequency[color]=frequency.get(color,0)+1
	var palette=[INK,WHITE]
	var keys=frequency.keys()
	var dist={}
	for a in keys:dist[a]=10.0
	for step in 16:
		var best=-1.0
		var next=INK
		var last=palette[step]
		for c in keys:
			var diff=c-last
			var delta=diff.r*diff.r+diff.g*diff.g+diff.b*diff.b
			dist[c]=minf(dist[c],delta)
			var score=dist[c]*pow(frequency[c],0.60)
			if score>best:
				best=score
				next=c
		if step and best>0:palette.append(next)
		elif step:break
	var remap={}
	for c in keys:
		var score=10.0
		for col in palette:
			var delta=c-col
			var d=delta.r*delta.r+delta.g*delta.g+delta.b*delta.b
			if d<score:
				score=d
				remap[c]=col
	for p in samples:
		var edge=false
		var neighbors=0
		for off in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if samples.has(p+off):neighbors+=1
			else:edge=true
		if neighbors==0:continue
		var color=remap[samples[p]]
		if edge:color=INK
		img.set_pixelv(p,color)
	var area=img.get_used_rect()
	var aligned=Image.create(80,80,false,Image.FORMAT_RGBA8)
	aligned.blit_rect(img,area,Vector2i(floori((80-area.size.x)/2.0),72-area.size.y))
	return aligned
func _initialize():
	var args=OS.get_cmdline_user_args()
	var root=args[0]
	var target="res://assets/spirits/"
	var names=DirAccess.get_files_at(root)
	var done=0
	for file in names:
		if not file.ends_with(".png"):continue
		var dest=target+file
		if FileAccess.file_exists(dest) and not args.has("--all"):continue
		var img=pack_sprite(root.path_join(file))
		if img and img.save_png(dest)==OK:done+=1
		else:printerr(file)
	print("Imported ",done)
	quit()
