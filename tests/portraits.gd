extends "res://tests/harness.gd"
# An optional visual index, arranged in dex order. No player data involved.
func go():
	boot()
	var result=Image.create(960,640,false,Image.FORMAT_RGB8)
	var index=0
	var images=0
	var right=0
	var filenames={}
	var pixels={}
	for row in g.db.dex:
		if not index:result.fill(Color("cad8d2"))
		var tex=g.canvas.sprite(row.family,row.advanced)
		assert(tex,"Missing "+str(row.id))
		var img=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.get_width()==80 and img.get_height() in [72,80])
		var region=img.get_used_rect()
		assert(region.size.x>=15 and region.size.y>=15 and region.end.y<=80)
		assert(g.canvas.footing(tex)==region.end.y)
		assert(g.canvas.mirror_in_battle(row.family,true)!=g.canvas.mirror_in_battle(row.family,false))
		if g.canvas.mirror_in_battle(row.family,true):right+=1
		assert(not filenames.has(tex.resource_path))
		filenames[tex.resource_path]=true
		var pos=Vector2i(index%12*80,index/12*80)
		if (index/12+index)%2:result.fill_rect(Rect2i(pos,Vector2i(80,80)),Color("96aab3"))
		img.convert(Image.FORMAT_RGBA8)
		# New sprites are cut from transparent atlases. Check the imported
		# pixels too so a duplicate slice or a soft edge cannot slip through.
		var rgba=img.get_data()
		assert(not pixels.has(rgba),"Duplicate pixels for "+row.name)
		pixels[rgba]=true
		if row.family>=g.db.d.venues[0].family:
			assert(Rect2i(Vector2i.ZERO,img.get_size()).encloses(region.grow(1)),"Clipped "+row.name)
			for j in range(3,rgba.size(),4):
				assert(rgba[j] in [0,255],"Partial alpha on "+row.name)
		result.convert(Image.FORMAT_RGBA8)
		result.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),pos)
		index+=1
		images+=1
		if index==96 or images==g.db.dex.size():
			var args=OS.get_cmdline_user_args()
			if args:result.save_png(args[0]+"/portrait-"+str(images-index+1)+".png")
			index=0
	var added_right=g.db.dex.filter(func(f):return f.family>=457 and g.db.d.spirits[f.family].faces_right).size()
	assert(images==1210 and right==634+added_right)
	print("PASS PORTRAITS ",images," distinct sprites and binary coast, tower and southern alpha")
	g.free()
	await create_timer(0.2).timeout
	quit()
