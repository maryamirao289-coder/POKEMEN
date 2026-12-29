extends SceneTree
# Native source importer. Run with --script tools/slice-atlas.gd -- 1 [--write] [--preview].
# Source art is immutable. A connected silhouette determines its own extent,
# not an arbitrary crop at the 25% mark (antennae often cross that mark).
const SIZE=80
const GROUND=71
const PALETTE=20
const FIRST=145
const SHEET="res://art-source/isles/isles-%02d.png"
const OUT="res://assets/spirits/"
const PREVIEWS="res://local-archive/previews/"
const CUT=140
var width
var height
var sheet
var scenery=false
var pixels
var cell_size
var owner=PackedInt32Array()
var threshold
const SCENERY="res://assets/scenery/"
const SIZES={
	129:[[24,24],[23,24],[22,24],[25,23],[24,22],[23,24],[24,22],[22,24],[23,22],[20,24],[21,23],[20,24],[22,24],[22,24],[22,22],[24,21]],
	130:[[51,44],[49,47],[54,47],[48,46],[53,46],[49,47],[52,45],[54,48],[24,29],[32,32],[30,27],[29,28],[27,27],[32,28],[26,31],[24,32]],
	131:[[29,38],[33,35],[39,32],[31,36],[17,22],[21,21],[29,18],[25,22],[23,22],[22,18],[24,29],[23,18],[22,24],[30,26],[28,21],[17,25]],
	132:[[18,26],[25,26],[24,25],[18,19],[25,26],[26,20],[29,25],[20,18],[15,17],[15,18],[15,17],[16,16],[16,15],[16,15],[16,16],[16,18]],
	134:[[17,16],[17,17],[17,15],[17,16],[17,15],[17,16],[17,15],[17,16],[22,19],[23,20],[28,22],[25,23],[24,21],[22,22],[19,28],[21,26]],
	133:[[25,20],[24,19],[24,21],[20,24],[19,22],[21,24],[20,25],[25,22],[29,28],[34,24],[28,29],[33,20],[18,24],[25,28],[23,31],[31,30]],
	89:[[54,46],[50,44],[48,46],[54,48],[56,48],[64,54],[34,29],[37,36],[34,30],[42,36],[36,38],[40,46],[40,38],[54,38],[38,37],[38,33]],
	90:[[32,38],[32,40],[36,37],[33,40],[32,36],[32,40],[32,40],[34,38],[16,16],[16,16],[16,16],[16,16],[16,16],[16,16],[16,16],[16,16]],
	91:[[25,25],[19,28],[26,24],[27,26],[24,26],[27,27],[26,24],[21,22],[15,28],[25,18],[22,27],[22,22],[17,24],[17,30],[30,24],[34,28]],
	87:[[24,24],[24,24],[24,24],[24,24],[24,24],[24,24],[24,24],[24,24],[25,25],[25,25],[24,24],[24,24],[24,24],[24,24],[24,24],[24,24]],
	75:[[24,24],[24,24],[24,24],[24,24],[24,24],[24,24],[24,24],[24,24],[26,28],[26,28],[26,28],[26,28],[24,24],[24,24],[24,24],[24,24]],
	9:[[82,56],[82,56],[82,56],[82,56],[82,56],[82,56],[82,56],[82,56],[92,61],[93,62],[94,62],[94,62],[34,26],[48,34],[54,40],[48,37]],
	10:[[28,43],[28,43],[28,43],[28,43],[28,43],[28,43],[28,43],[28,43],[26,24],[30,28],[27,24],[24,21],[23,29],[32,24],[26,31],[26,29]],
	11:[[29,34],[29,34],[29,34],[29,34],[29,34],[29,34],[29,34],[29,34],[16,16],[16,16],[16,16],[16,16],[16,16],[16,16],[16,16],[16,16]],
	12:[[44,35],[46,42],[46,40],[40,34],[25,19],[23,19],[23,21],[25,23],[20,19],[28,26],[30,27],[14,20],[34,24],[29,26],[26,26],[29,27]],
	50:[[53,43],[48,47],[52,44],[52,46],[50,46],[52,46],[52,46],[48,49],[28,24],[32,19],[17,20],[18,25],[16,15],[18,23],[22,23],[35,28]],
	51:[[35,36],[35,35],[31,35],[34,32],[35,35],[33,29],[30,39],[36,34],[23,16],[27,23],[19,15],[32,25],[23,29],[20,21],[36,23],[23,27]],
	52:[[50,46],[52,43],[52,43],[52,43],[52,44],[52,45],[52,43],[52,46],[28,31],[13,20],[20,24],[24,22],[22,23],[21,22],[24,22],[27,26]],
	53:[[26,26],[25,25],[24,26],[27,22],[24,25],[26,21],[24,26],[26,26],[25,25],[24,25],[22,25],[26,25],[24,25],[25,26],[27,25],[25,26]],
	71:[[60,50],[56,44],[54,52],[55,51],[55,45],[57,43],[53,45],[50,47],[33,30],[30,23],[52,42],[19,24],[28,24],[26,24],[38,31],[22,23]],
	72:[[39,36],[32,41],[35,42],[34,36],[34,35],[39,36],[35,42],[32,38],[19,17],[17,20],[19,17],[17,19],[18,18],[19,19],[16,19],[18,15]],
	73:[[32,32],[32,32],[32,32],[32,32],[32,32],[32,32],[32,32],[32,32],[23,26],[42,29],[29,39],[29,30],[17,21],[18,17],[23,21],[24,21]],
	74:[[48,36],[45,39],[43,33],[41,31],[25,20],[16,30],[29,15],[27,25],[24,19],[16,20],[16,30],[31,24],[28,30],[30,24],[20,26],[22,20]]
}

func find_shapes(count):
	var queue=PackedInt32Array()
	queue.resize(width*height)
	owner.resize(width*height)
	owner.fill(0)
	var group=0
	var blobs=[]
	var dirs=[-1,1,width,-width,width-1,width+1,-width-1,-width+1]
	for start in width*height:
		if owner[start] or pixels[start*4+3]<CUT:continue
		group+=1
		var l=start%width
		var r=l
		var top=start/width
		var bottom=top
		var read=0
		var end=1
		queue[0]=start
		owner[start]=group
		while read<end:
			var at=queue[read]
			read+=1
			var x=at%width
			var y=at/width
			l=mini(l,x)
			r=maxi(r,x)
			bottom=maxi(bottom,y)
			for d in dirs:
				var j=at+d
				if j<0 or j>=width*height or absi(j%width-x)>1:continue
				if owner[j] or pixels[j*4+3]<CUT:continue
				owner[j]=group
				queue[end]=j
				end+=1
		if end<45:continue
		var rect=Rect2i(l,top,r-l+1,bottom-top+1)
		var cell=Vector2i(Vector2(rect.get_center())/cell_size)
		blobs.append({"id":group,"bounds":rect,"area":end,"cell":cell.y*4+cell.x})
	blobs.sort_custom(func(a,b):return a.area>b.area)
	var slots={}
	for b in blobs:
		if b.cell not in slots:
			slots[b.cell]={"bounds":b.bounds,"parts":[b.id],"area":b.area}
			continue
		var main=slots[b.cell]
		if b.area>100 and main.bounds.grow(38).intersects(b.bounds):
			main.parts.append(b.id)
			main.bounds=main.bounds.merge(b.bounds)
			main.area+=b.area
	for i in count:
		if not slots.has(i) or slots[i].area<threshold:
			printerr("Sheet ",sheet," cannot identify cell ",i)
			return {}
	return slots

# A single clustered palette per character retains bright eyes and dark ink.
# Quantising the source colours before clustering removes JPEG-like edge noise.
func palette_for(samples):
	var counts={}
	var input=[]
	for v in samples:
		if v.x<0:continue
		var c=Vector3(roundf(v.x/6)*6,roundf(v.y/6)*6,roundf(v.z/6)*6)
		if c not in counts:
			counts[c]=0
			input.append(c)
		counts[c]+=1
	var result=[Vector3(19,23,52),Vector3(250,248,232)]
	var distances=[]
	distances.resize(input.size())
	distances.fill(300000.0)
	while result.size()<PALETTE:
		var best=-1.0
		var next=Vector3.ZERO
		for i in input.size():
			var c=input[i]
			if result.size()==2:distances[i]=c.distance_squared_to(result[0])
			distances[i]=minf(distances[i],c.distance_squared_to(result[-1]))
			var score=distances[i]*sqrt(counts[c])
			if score>best:
				best=score
				next=c
		if best<64:break
		result.append(next)
	for step in 7:
		var totals=[]
		var weights=[]
		totals.resize(result.size())
		weights.resize(result.size())
		totals.fill(Vector3.ZERO)
		weights.fill(0)
		for c in input:
			var k=nearest(c,result)
			totals[k]+=c*counts[c]
			weights[k]+=counts[c]
		for k in result.size():
			if weights[k]:result[k]=totals[k]/weights[k]
	return result

func nearest(c,palette):
	var best=0
	var distance=INF
	for i in palette.size():
		var d=c.distance_squared_to(palette[i])
		if d<distance:
			distance=d
			best=i
	return best

func sample(area,parts,uv,step):
	var colors=[]
	var center=Vector3.ZERO
	for dx in [-0.30,0,0.30]:
		for dy in [-0.30,0,0.30]:
			var pos=Vector2i(uv+Vector2(dx,dy)*step)
			if not area.has_point(pos):continue
			var j=pos.x+width*pos.y
			if owner[j] not in parts:continue
			var o=j*4
			var c=Vector3(pixels[o],pixels[o+1],pixels[o+2])
			colors.append(c)
			center+=c
	if colors.size()<4:return -Vector3.ONE
	center/=colors.size()
	# Nearest actual sample to the local mean, to keep the edge hard.
	return colors[nearest(center,colors)]

func sprite(blob,i):
	var box=blob.bounds
	var target=68 if i%2 else 52
	var step=float(maxi(box.size.x,box.size.y))/target
	var size=Vector2i((Vector2(box.size)/step).round())
	var origin=Vector2i((SIZE-size.x)/2,GROUND-size.y+1)
	var scale_px=Vector2(step,step)
	if scenery:
		var dimensions=SIZES[sheet][i] if sheet in SIZES else [16,16]
		size=Vector2i(dimensions[0],dimensions[1])
		origin=Vector2i.ZERO
		scale_px=Vector2(box.size)/Vector2(size)
	var raw=[]
	for y in size.y:
		for x in size.x:
			var uv=Vector2(box.position)+Vector2(x+0.5,y+0.5)*scale_px
			raw.append(sample(box,blob.parts,uv,scale_px))
	var palette=palette_for(raw)
	var img=Image.create_empty(size.x if scenery else SIZE,size.y if scenery else SIZE,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	var ink=Vector3(22,25,49)
	for y in size.y:
		for x in size.x:
			var k=y*size.x+x
			if raw[k].x<0:continue
			var color=palette[nearest(raw[k],palette)]
			var outline=x==0 or y==0 or y==size.y-1 or x==size.x-1
			if not outline:
				for j in [k-1,k+1,k-size.x,k+size.x]:
					if raw[j].x<0:outline=true;break
			if outline and color.length()>145:color=ink
			img.set_pixelv(Vector2i(x,y)+origin,Color(color.x/255,color.y/255,color.z/255))
	# Atlas 101 onwards is drawn facing right already.
	if not scenery and sheet<101:img.flip_x()
	return img

func _initialize():
	var args=OS.get_cmdline_user_args()
	if not args.size() or not args[0].is_valid_int():quit(1);return
	sheet=int(args[0])
	if sheet not in range(1,17) and sheet not in range(31,39) and sheet not in range(41,54) and sheet not in range(61,76) and sheet not in range(81,92) and sheet not in range(101,114) and sheet not in range(121,135):quit(1);return
	scenery=sheet in range(9,17) or sheet in range(49,54) or sheet in range(70,76) or sheet in range(87,92) or sheet in range(129,135)
	var path_name=SHEET%sheet
	if sheet>=121:path_name="res://art-source/monsoon/monsoon-%02d.png"%(sheet-120)
	elif sheet>=101:path_name="res://art-source/tower/tower-%02d.png"%(sheet-100)
	elif sheet>=81:path_name="res://art-source/aurora/aurora-%02d.png"%(sheet-80)
	elif sheet>=61:path_name="res://art-source/sand/sand-%02d.png"%(sheet-60)
	elif sheet>=41:path_name="res://art-source/river/river-%02d.png"%(sheet-40)
	elif sheet>=31:path_name="res://art-source/rail/rail-%02d.png"%(sheet-30)
	var source=Image.load_from_file(ProjectSettings.globalize_path(path_name))
	if source==null:quit(1);return
	source.convert(Image.FORMAT_RGBA8)
	width=source.get_width()
	height=source.get_height()
	pixels=source.get_data()
	cell_size=Vector2(width,height)/4.0
	threshold=width*height/500
	# The bottom half of the final atlas contains objects, not creatures.
	var count=8 if sheet==113 else 16
	var cells=find_shapes(count)
	if cells.is_empty():quit(1);return
	var list=FileAccess.open("res://design/spirits.csv",FileAccess.READ)
	list.get_csv_line()
	var names={}
	while not list.eof_reached():
		var row=list.get_csv_line()
		if row.size()>=3:names[int(row[0])]=[row[1],row[2]]
	var start=209+(sheet-31)*8 if sheet>=31 else FIRST+(sheet-1)*8
	if sheet>=121:start=557+(sheet-121)*8
	elif sheet>=101:start=457+(sheet-101)*8
	elif sheet>=81:start=409+(sheet-81)*8
	elif sheet>=61:start=337+(sheet-61)*8
	elif sheet>=41:start=273+(sheet-41)*8
	if "--write" in args and not scenery and not names.has(start+count/2-1):
		printerr("Missing species definitions")
		quit(1)
		return
	if scenery and "--write" in args:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SCENERY))
	var extent=98 if sheet in [9,71,89] else 54 if scenery else SIZE
	var preview=Image.create_empty(4*extent,4*extent,false,Image.FORMAT_RGBA8)
	preview.fill(Color("abcbbf"))
	for i in count:
		var slot=cells[i]
		var img=sprite(slot,i)
		var dest=Vector2i(i%4,i/4)*extent
		var span=Vector2i(extent,extent)
		if i%4>1:preview.fill_rect(Rect2i(dest,span),Color("405269"))
		preview.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),dest+(span-img.get_size())/2)
		if "--write" in args:
			var family=start+i/2
			var path=SCENERY+"tile-%02d-%02d.png"%[sheet,i] if scenery else OUT+"%03d_%s_%s.png"%[family+1,"AB"[i%2],names[family][i%2]]
			if img.save_png(ProjectSettings.globalize_path(path))!=OK:quit(1);return
		print("%02d"%i," ",slot.bounds," ",slot.area)
	if "--write" not in args or "--preview" in args:
		var zoom=2 if sheet in [9,71,89] else 4 if scenery else 3
		preview.resize(extent*4*zoom,extent*4*zoom,Image.INTERPOLATE_NEAREST)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PREVIEWS))
		if preview.save_png(ProjectSettings.globalize_path(PREVIEWS+"sheet%02d.png"%sheet))!=OK:quit(1);return
	print("PASS ATLAS ",sheet)
	quit()
