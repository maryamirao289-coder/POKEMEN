extends SceneTree
# Collect version-matched attribution from the local Godot binary for the
# standalone Windows distribution. No access to player data is required.
func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].is_absolute_path():
		printerr("Specify an absolute output filename after --")
		quit(1)
		return
	var output=FileAccess.open(args[0],FileAccess.WRITE)
	if not output:
		quit(1)
		return
	output.store_string("Godot Engine  "+Engine.get_version_info().string+"\n\n")
	output.store_string(Engine.get_license_text()+"\n\n")
	output.store_string("Third-party components\n======================\n\n")
	for component in Engine.get_copyright_info():
		output.store_string(component.name+"\n")
		for part in component.parts:
			output.store_string("  "+str(part.license)+"\n")
			for line in part.copyright:output.store_string("  "+line+"\n")
		output.store_string("\n")
	var licenses=Engine.get_license_info()
	for label in licenses:
		output.store_string("\n"+label+"\n"+licenses[label]+"\n")
	output.flush()
	var ok=output.get_error()==OK
	output.close()
	if ok:print("PASS ATTRIBUTION ",licenses.size()," license texts")
	quit(0 if ok else 1)
