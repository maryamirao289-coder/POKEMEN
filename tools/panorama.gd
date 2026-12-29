extends SceneTree
# Crop both painted backgrounds, automatically finding the horizontal seam.
# The source stays outside the export. One game pixel maps to one texel.
const ORIGIN="res://art-source/panoramas/vista-%02d.png"
const RUNTIME="res://assets/panoramas/scene-%02d.png"
const SIZE=Vector2i(480,176)
const COUNT=36
func seam(src):
	var width=src.get_width()
	var height=src.get_height()
	var delta=-1.0
	var best=height/2
	for y in range(roundi(height*0.43),roundi(height*0.57)):
		var sum=0.0
		for x in range(5,width-5,5):
			var a=src.get_pixel(x,y+1)
			var b=src.get_pixel(x,y-1)
			sum+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
		if sum>delta:
			delta=sum
			best=y
	return best

func build(src,first,last):
	return quantize(src.get_region(Rect2i(0,first,src.get_width(),last-first)),SIZE)

func opening(theme="river"):
	var src=Image.new()
	if src.load(ProjectSettings.globalize_path("res://art-source/panoramas/title-%s.png"%theme))!=OK:return false
	var size=Vector2i(480,270)
	var h=mini(src.get_height(),roundi(src.get_width()*size.y/float(size.x)))
	var w=mini(src.get_width(),roundi(src.get_height()*size.x/float(size.y)))
	if h<size.y or w<size.x:return false
	var region=Rect2i((src.get_width()-w)/2,(src.get_height()-h)/2,w,h)
	var art=quantize(src.get_region(region),size)
	return art.save_png(ProjectSettings.globalize_path("res://assets/panoramas/title-%s.png"%theme))==OK

func quantize(tile,size):
	tile.convert(Image.FORMAT_RGB8)
	tile.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
	# Reduce stray near-identical shades to a five-bit handheld palette.
	var data=tile.get_data()
	for i in data.size():
		var k=clampi((data[i]+4)>>3,0,31)
		data[i]=(k<<3)|(k>>2)
	return Image.create_from_data(size.x,size.y,false,Image.FORMAT_RGB8,data)

func run(pair):
	var src=Image.new()
	var err=src.load(ProjectSettings.globalize_path(ORIGIN%pair))
	if err!=OK:return false
	var size=src.get_size()
	if size.x<900 or size.y<640:return false
	var middle=seam(src)
	var ratio=float(size.x)/size.y
	if ratio<1.25 or ratio>1.9:return false
	print("PLATE ",pair," ",size," cut ",middle)
	var parts=[build(src,1,middle-4),build(src,middle+4,size.y-1)]
	for i in 2:
		var out=ProjectSettings.globalize_path(RUNTIME%((pair-1)*2+i))
		if parts[i].save_png(out)!=OK:return false
	return true

func _initialize():
	var args=OS.get_cmdline_user_args()
	if args and args[0] in ["title","title-sand","title-aurora","title-monsoon"]:
		if not opening(args[0].trim_prefix("title-") if args[0]!="title" else "river"):push_error("Invalid title");quit(1);return
		print("PASS TITLE")
		quit()
		return
	if args and not args[0].is_valid_int():quit(1);return
	var idx=int(args[0]) if args else 0
	if idx<0 or idx>COUNT:quit(1);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RUNTIME.get_base_dir()))
	for i in range(1,COUNT+1):
		if idx and i!=idx:continue
		if not run(i):push_error("Invalid panorama pair "+str(i));quit(1);return
	if not idx and (not opening() or not opening("sand") or not opening("aurora") or not opening("monsoon")):push_error("Invalid title");quit(1);return
	print("PASS PANORAMA ",idx if idx else COUNT)
	quit()
